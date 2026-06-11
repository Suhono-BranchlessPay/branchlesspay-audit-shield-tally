# JSON shim for Tally HTTP JSON collection — always returns parseable JSON (no hang on 401)

param(
    [int]$Port = 8787,
    [string]$Upstream = "https://branchlesspay.com/api/v1/anchor"
)

$ErrorActionPreference = "Stop"
$logFile = "C:\TallyTDL\BranchlessPay\shim.log"
$logDir = Split-Path -Parent $logFile
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$prefix = "http://127.0.0.1:$Port/"
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)
$listener.Start()
Write-Host "BranchlessPay JSON shim: $prefix -> $Upstream"

function Write-ShimLog {
    param([string]$Line)
    $ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $logFile -Value "$ts $Line" -ErrorAction SilentlyContinue
}

function Send-Json {
    param(
        [System.Net.HttpListenerResponse]$Response,
        [string]$Json,
        [int]$Code = 200
    )
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($Json)
    $Response.StatusCode = $Code
    $Response.ContentType = "application/json; charset=utf-8"
    $Response.ContentLength64 = $bytes.Length
    $Response.OutputStream.Write($bytes, 0, $bytes.Length)
    $Response.OutputStream.Close()
}

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        if ($request.HttpMethod -ne "POST") {
            Send-Json -Response $response -Json '{"ok":false,"message":"Method not allowed","error":"POST only"}' -Code 405
            continue
        }

        $reader = New-Object System.IO.StreamReader($request.InputStream, $request.ContentEncoding)
        $body = $reader.ReadToEnd()
        $reader.Close()
        Write-ShimLog "POST $($request.Url.PathAndQuery) len=$($body.Length)"

        try {
            $web = [System.Net.HttpWebRequest]::Create($Upstream)
            $web.Method = "POST"
            $web.Timeout = 15000
            $web.ContentType = "application/json"
            if ($request.Headers["Authorization"]) {
                $web.Headers["Authorization"] = $request.Headers["Authorization"]
            }
            $payload = [System.Text.Encoding]::UTF8.GetBytes($body)
            $web.ContentLength = $payload.Length
            $stream = $web.GetRequestStream()
            $stream.Write($payload, 0, $payload.Length)
            $stream.Close()
            $http = $web.GetResponse()
            $respReader = New-Object System.IO.StreamReader($http.GetResponseStream())
            $respBody = $respReader.ReadToEnd()
            $respReader.Close()
            $http.Close()

            $parsed = $respBody | ConvertFrom-Json -ErrorAction SilentlyContinue
            if ($parsed -and $parsed.anchor_id) {
                $anchorId = $parsed.anchor_id
                $status = if ($parsed.status) { $parsed.status } else { "queued" }
                $row = '{"ok":true,"anchor_id":"' + $anchorId + '","status":"' + $status + '","message":"Anchor queued"}'
                Send-Json -Response $response -Json ('[' + $row + ']')
            } else {
                Send-Json -Response $response -Json ('[{"ok":true,"anchor_id":"unknown","status":"queued","message":"' + ($respBody -replace '"','\"') + '"}]')
            }
            Write-ShimLog "OK forwarded"
            Write-Host "OK forwarded"
        } catch [System.Net.WebException] {
            $detail = $_.Exception.Message
            $code = 502
            if ($_.Exception.Response) {
                $code = [int]$_.Exception.Response.StatusCode
                try {
                    $errStream = $_.Exception.Response.GetResponseStream()
                    $errReader = New-Object System.IO.StreamReader($errStream)
                    $detail = $errReader.ReadToEnd()
                    if ([string]::IsNullOrWhiteSpace($detail)) { $detail = $_.Exception.Message }
                    $errReader.Close()
                } catch {}
            }
            $safe = ($detail -replace '\\', '\\\\' -replace '"', '\"' -replace "`r", " " -replace "`n", " ")
            if ($safe.Length -gt 200) { $safe = $safe.Substring(0, 200) }
            Send-Json -Response $response -Json ('[{"ok":false,"message":"HTTP ' + $code + '","error":"' + $safe + '"}]')
            Write-ShimLog "Upstream error $code"
            Write-Host "Upstream error $code : $safe"
        }
    }
} finally {
    $listener.Stop()
}
