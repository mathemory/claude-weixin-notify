[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$ErrorActionPreference = "Stop"

$flagFile = "$env:USERPROFILE\.claude\hooks\.cc-connect-notify-enabled"
if (Test-Path -LiteralPath $flagFile) {
    Remove-Item -LiteralPath $flagFile -Force
}

Write-Output "cc-connect notifications: OFF"
