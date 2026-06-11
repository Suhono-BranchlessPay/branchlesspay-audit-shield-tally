param([string]$AnchorId)
. (Join-Path $PSScriptRoot "bp_payload.ps1")
$token = (Get-BPConfigFromTdl -ConfigPath (Resolve-BPConfigPath)).token
$r = Invoke-RestMethod -Uri "https://branchlesspay.com/api/v1/anchor/$AnchorId" -Headers @{ Authorization = "Bearer $token" }
$r | ConvertTo-Json -Depth 15
