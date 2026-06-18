[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$ErrorActionPreference = "Stop"

$flagFile = "$env:USERPROFILE\.claude\hooks\.cc-connect-notify-enabled"
$dir = Split-Path -Parent $flagFile
if (-not (Test-Path -LiteralPath $dir)) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
}

$payload = @{
    enabled = $true
    enabled_at = (Get-Date).ToString("s")
} | ConvertTo-Json -Depth 3

Set-Content -LiteralPath $flagFile -Value $payload -Encoding UTF8

Write-Output "cc-connect notifications: ON"
Write-Output "Claude Stop / StopFailure hooks will try to send via cc-connect."
Write-Output "If cc-connect is not configured yet, run:"
Write-Output "  cc-connect weixin setup"
