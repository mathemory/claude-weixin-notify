[Console]::InputEncoding = [System.Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$ErrorActionPreference = "Stop"

$FlagFile = "$env:USERPROFILE\.claude\hooks\.cc-connect-notify-enabled"

function Get-LastUserMessage {
    param(
        [string]$TranscriptPath
    )

    if ([string]::IsNullOrWhiteSpace($TranscriptPath) -or -not (Test-Path -LiteralPath $TranscriptPath)) {
        return $null
    }

    $lines = Get-Content -LiteralPath $TranscriptPath -Encoding UTF8
    foreach ($line in [Linq.Enumerable]::Reverse([string[]]$lines)) {
        try {
            $obj = $line | ConvertFrom-Json -ErrorAction Stop
            if ($obj.type -ne "user" -or $obj.message.role -ne "user") {
                continue
            }

            $content = $obj.message.content
            if ($content -is [string] -and -not [string]::IsNullOrWhiteSpace($content)) {
                return $content.Trim()
            }

            if ($content -is [array]) {
                $textPart = $content |
                    Where-Object { $_.type -eq "text" -and -not [string]::IsNullOrWhiteSpace($_.text) } |
                    Select-Object -First 1
                if ($textPart) {
                    return $textPart.text.Trim()
                }
            }
        } catch {}
    }

    return $null
}

function Limit-Text {
    param(
        [string]$Text,
        [int]$MaxLength = 80
    )

    if ([string]::IsNullOrWhiteSpace($Text)) {
        return $null
    }

    $singleLine = ($Text -replace "\r?\n", " " -replace "\s+", " ").Trim()
    if ($singleLine.Length -le $MaxLength) {
        return $singleLine
    }

    return $singleLine.Substring(0, $MaxLength) + "..."
}

function Get-ErrorText {
    param(
        $Payload
    )

    $candidates = @(
        $Payload.error,
        $Payload.reason,
        $Payload.failure_kind,
        $Payload.api_error_type,
        $Payload.message
    )

    foreach ($candidate in $candidates) {
        $text = Limit-Text -Text ([string]$candidate) -MaxLength 80
        if ($text) {
            return $text
        }
    }

    return $null
}

try {
    if (-not (Test-Path -LiteralPath $FlagFile)) {
        exit 0
    }

    $ccConnect = Get-Command cc-connect -ErrorAction SilentlyContinue
    if (-not $ccConnect) {
        exit 0
    }

    $stdinRaw = [Console]::In.ReadToEnd()
    $payload = if ([string]::IsNullOrWhiteSpace($stdinRaw)) { @{} } else { $stdinRaw | ConvertFrom-Json -ErrorAction Stop }

    $hookEventName = if (-not [string]::IsNullOrWhiteSpace($payload.hook_event_name)) { [string]$payload.hook_event_name } else { "Stop" }
    $isFailure = $hookEventName -eq "StopFailure"
    $lastMsg = Get-LastUserMessage -TranscriptPath $payload.transcript_path
    $shortMsg = Limit-Text -Text $lastMsg
    $cwd = Limit-Text -Text $payload.cwd -MaxLength 60
    $sessionTitle = Limit-Text -Text $payload.session_title -MaxLength 40
    $errorText = if ($isFailure) { Get-ErrorText -Payload $payload } else { $null }

    $title = if ($isFailure) { "Claude task failed" } else { "Claude task completed" }
    $lines = @($title)
    if ($sessionTitle) {
        $lines += "Session: $sessionTitle"
    }
    if ($shortMsg) {
        $lines += "Prompt: $shortMsg"
    }
    if ($cwd) {
        $lines += "Dir: $cwd"
    }
    if ($errorText) {
        $lines += "Error: $errorText"
    }

    ($lines -join "`n") | cc-connect send --stdin 2>&1 | Out-Null
} catch {
    exit 0
}
