# Local HTTP shim for Tally: forwards JSON to BranchlessPay, returns Tally XML STATUS=1

param(
    [int]$Port = 8787,
    [string]$Upstream = "https://branchlesspay.com/api/v1/anchor"
)

$ErrorActionPreference = "Stop"

$TallyOk = @'
<?xml version="1.0" encoding="UTF-8"?>
<ENVELOPE>
 <HEADER>
  <VERSION>1</VERSION>
  <STATUS>1</STATUS>
 </HEADER>
</ENVELOPE>
'@

$TallyFail = @'
<?xml version="1.0" encoding="UTF-8"?>
<ENVELOPE>
 <HEADER>
  <VERSION>1</VERSION>
  <STATUS>0</STATUS>
 </HEADER>
 <BODY>
  <DESC>
   <STATICVARIABLES>
    <SVERRORMSG>BranchlessPay anchor request failed</SVERRORMSG>
   </STATICVARIABLES>
  </DESC>
 </BODY>
</ENVELOPE>
'@

function Send-TallyResponse {
    param(
        [System.Net.HttpListenerResponse]$Response,
        [string]$Body,
        [int]$Code = 200
    )
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($Body)
    $Response.StatusCode = $Code
    $Response.ContentType = "application/xml; charset=utf-8"
    $Response.ContentLength64 = $bytes.Length
    $Response.OutputStream.Write($bytes, 0, $bytes.Length)
    $Response.OutputStream.Close()
}

$prefix = "http://127.0.0.1:$Port/"
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)
$listener.Start()
Write-Host "BranchlessPay Tally shim listening on $prefix -> $Upstream"

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        if ($request.HttpMethod -ne "POST") {
            Send-TallyResponse -Response $response -Body $TallyFail -Code 405
            continue
        }

        $reader = New-Object System.IO.StreamReader($request.InputStream, $request.ContentEncoding)
        $body = $reader.ReadToEnd()
        $reader.Close()

        try {
            $web = [System.Net.HttpWebRequest]::Create($Upstream)
            $web.Method = "POST"
            $web.Timeout = 30000
            $web.ContentType = $request.ContentType
            if ($request.Headers["Authorization"]) {
                $web.Headers["Authorization"] = $request.Headers["Authorization"]
            }
            $payload = [System.Text.Encoding]::UTF8.GetBytes($body)
            $web.ContentLength = $payload.Length
            $stream = $web.GetRequestStream()
            $stream.Write($payload, 0, $payload.Length)
            $stream.Close()
            $http = $web.GetResponse()
            $http.Close()
            Write-Host "OK forwarded anchor request"
            Send-TallyResponse -Response $response -Body $TallyOk -Code 200
        } catch [System.Net.WebException] {
            $detail = $_.Exception.Message
            if ($_.Exception.Response) {
                try {
                    $errStream = $_.Exception.Response.GetResponseStream()
                    $errReader = New-Object System.IO.StreamReader($errStream)
                    $detail = $errReader.ReadToEnd()
                    $errReader.Close()
                } catch {}
            }
            Write-Host "Upstream failed: $detail"
            Send-TallyResponse -Response $response -Body $TallyFail -Code 502
        }
    }
} finally {
    $listener.Stop()
}
