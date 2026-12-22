# Keep Disguise for The Saboteur (GOG Saboteur.exe, SHA-256 628cdbb6...68e4ef).
#
# When suspicion escalates on a disguised player, the suspicion manager's "disguise blown" routine
# (VA 0x898590: sets flag +0x1255 |= 4, plays "nazi_whistle") ends with
#     0x89866f  E8 EC A4 D0 FF   call 0x5a2b60   ; player -> start lose-disguise (0.35 s flash, then strip)
# This patch replaces that call with 5 NOPs. The alarm, escalation and "blown" flag are untouched;
# Sean just keeps the uniform. Taking the disguise off yourself uses a different call (0x49e255) and still works.
#
# usage:  powershell -ExecutionPolicy Bypass -File KeepDisguise.ps1 install|uninstall|status [-Game "<game folder>"]
param(
    [Parameter(Mandatory)][ValidateSet("install", "uninstall", "status")][string]$Action,
    [string]$Game = ""
)
$ErrorActionPreference = "Stop"
if (-not $Game) {
    foreach ($c in @($PSScriptRoot, (Split-Path $PSScriptRoot -Parent))) {
        if (Test-Path (Join-Path $c "Saboteur.exe")) { $Game = $c; break }
    }
}
if (-not $Game -or -not (Test-Path (Join-Path $Game "Saboteur.exe"))) {
    throw "Saboteur.exe not found. Put this folder in the game folder, or run with -Game ""<game folder>""."
}
$exe = Join-Path $Game "Saboteur.exe"
$backup = Join-Path $Game "Saboteur.exe.keepdisguise-orig"
$offset = 0x49786f
$orig = [byte[]](0xE8, 0xEC, 0xA4, 0xD0, 0xFF)
$patch = [byte[]](0x90, 0x90, 0x90, 0x90, 0x90)
$origHash = "628CDBB64A5317FEF66D3C2FE87AB063B0C659DFC92F5882B85828F90568E4EF"

if (Get-Process -Name Saboteur -ErrorAction SilentlyContinue) { throw "Close the game first." }

function Read-At([string]$path) {
    $fs = [System.IO.File]::OpenRead($path)
    try { $fs.Position = $offset; $b = New-Object byte[] 5; [void]$fs.Read($b, 0, 5); return ,$b } finally { $fs.Close() }
}
function Write-At([string]$path, [byte[]]$bytes) {
    $fs = [System.IO.File]::OpenWrite($path)
    try { $fs.Position = $offset; $fs.Write($bytes, 0, 5) } finally { $fs.Close() }
}
function Same([byte[]]$a, [byte[]]$b) { return (($a -join ",") -eq ($b -join ",")) }

$now = Read-At $exe
switch ($Action) {
    "status" {
        if (Same $now $patch) { "Keep Disguise: INSTALLED" }
        elseif (Same $now $orig) { "Keep Disguise: not installed" }
        else { "Unexpected bytes: $([BitConverter]::ToString($now))" }
    }
    "install" {
        if (Same $now $patch) { "Already installed."; break }
        if (-not (Same $now $orig)) { throw "Unexpected bytes at 0x49786f ($([BitConverter]::ToString($now))): not the expected Saboteur.exe; nothing changed." }
        if ((Get-FileHash $exe -Algorithm SHA256).Hash -ne $origHash) { throw "Saboteur.exe is not the unmodified GOG build this patch was made for; nothing changed." }
        if (-not (Test-Path $backup)) { Copy-Item $exe $backup }
        Write-At $exe $patch
        if (-not (Same (Read-At $exe) $patch)) { Copy-Item $backup $exe -Force; throw "Write check failed; original restored." }
        "Keep Disguise installed. Backup of the original exe: $backup"
    }
    "uninstall" {
        # Only the 5 patched bytes are put back, so other exe changes made after install are kept.
        if (Same $now $patch) { Write-At $exe $orig; "Keep Disguise removed (original bytes restored)." }
        else { "Not installed." }
    }
}
