# Install the warden skill into your Claude Code skills directory (Windows).
#
#   .\install.ps1           copy the skill (recommended)
#   .\install.ps1 -Force    overwrite an existing install without prompting
#
# Honors $env:CLAUDE_CONFIG_DIR; defaults to %USERPROFILE%\.claude.
param(
    [switch]$Force
)
$ErrorActionPreference = "Stop"

$SkillName = "warden"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Src       = Join-Path $ScriptDir $SkillName
$ConfigDir = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $env:USERPROFILE ".claude" }
$DestRoot  = Join-Path $ConfigDir "skills"
$Dest      = Join-Path $DestRoot $SkillName

if (-not (Test-Path $Src)) { Write-Error "Can't find skill source at $Src"; exit 1 }
New-Item -ItemType Directory -Force -Path $DestRoot | Out-Null

if (Test-Path $Dest) {
    if (-not $Force) {
        $reply = Read-Host "A skill already exists at $Dest. Overwrite? [y/N]"
        if ($reply -notmatch '^[yY]') { Write-Host "Aborted."; exit 0 }
    }
    $stamp  = Get-Date -Format "yyyyMMddHHmmss"
    $backup = "$Dest.backup.$stamp"
    Move-Item $Dest $backup
    Write-Host "- Backed up existing skill -> $backup"
}

Copy-Item -Recurse $Src $Dest
Write-Host "Installed skill to $Dest"
Write-Host ""
Write-Host "Done. Restart Claude Code, then run:  /$SkillName"
