[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$ErrorActionPreference = "Stop"

$flagFile = "$env:USERPROFILE\.claude\hooks\.cc-connect-notify-enabled"
$ccConnect = Get-Command cc-connect -ErrorAction SilentlyContinue

$flagStatus = "OFF"
if (Test-Path -LiteralPath $flagFile) {
    $flagStatus = "ON"
}

$commandStatus = "MISSING"
if ($ccConnect) {
    $commandStatus = "FOUND"
}

Write-Output ("notify flag: {0}" -f $flagStatus)
Write-Output ("cc-connect: {0}" -f $commandStatus)
if ($ccConnect) {
    Write-Output ("path: {0}" -f $ccConnect.Source)
}
