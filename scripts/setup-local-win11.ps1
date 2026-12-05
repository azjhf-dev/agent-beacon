# Beacon local-only setup for Windows 11 (user mode, no admin, no account).
# Fork branch: local-only, pinned to upstream v1.3.76. See PIN.md and LOCAL-ONLY.md first.
# Run in a normal (non-elevated) PowerShell window.

$ErrorActionPreference = 'Stop'
$rel  = 'https://github.com/Asymptote-Labs/agent-beacon/releases/download/v1.3.76'
$want = 'E6F9E751391D38CBD737DDE6A442EBDD2E7F894FFB3A26F29ED02AA321CDE795'
$dir  = "$env:LOCALAPPDATA\Programs\beacon"
$zip  = "$env:TEMP\beacon_1.3.76_windows_amd64.zip"

Write-Host '==> Downloading v1.3.76 windows_amd64.zip'
Invoke-WebRequest "$rel/beacon_1.3.76_windows_amd64.zip" -OutFile $zip

Write-Host '==> Verifying SHA-256 against the value from the signed checksums.txt'
$got = (Get-FileHash $zip -Algorithm SHA256).Hash
if ($got -ne $want) { Remove-Item $zip -Force; throw "Hash mismatch: got $got. Deleted the download; stopping." }
Write-Host "    OK: $got"

Write-Host "==> Installing to $dir"
New-Item -ItemType Directory -Force $dir | Out-Null
Expand-Archive $zip -DestinationPath $dir -Force

Write-Host '==> Disabling telemetry, update checks and the onboarding wizard for this user'
setx BEACON_TELEMETRY 0    | Out-Null
setx BEACON_UPDATE_CHECK 0 | Out-Null
setx DO_NOT_TRACK 1        | Out-Null
setx BEACON_ONBOARDING 0   | Out-Null
$env:BEACON_TELEMETRY='0'; $env:BEACON_UPDATE_CHECK='0'; $env:DO_NOT_TRACK='1'; $env:BEACON_ONBOARDING='0'

Write-Host '==> Adding Beacon to the user PATH (new terminals only)'
$userPath = [Environment]::GetEnvironmentVariable('Path','User')
if ($userPath -notlike "*$dir*") { [Environment]::SetEnvironmentVariable('Path', "$userPath;$dir", 'User') }
$env:Path = "$env:Path;$dir"

Write-Host '==> Installing endpoints for dsh and Codex (user mode, local destination)'
beacon version
beacon endpoint discover --json
beacon endpoint install --harness dsh --harness codex
beacon endpoint doctor
beacon endpoint test-event
beacon endpoint status

Write-Host ''
Write-Host 'Done. Open the local dashboard with: beacon endpoint dashboard --open'
Write-Host 'If a full-screen wizard appears at any point: choose Local, skip sign-in, decline Cloud MCP and agent skills.'
Write-Host 'Never run: beacon login / beacon endpoint connect / beacon share / beacon feedback'
