<#
.SYNOPSIS
    SessionStart check (#4777): lists the scripts under scripts/ that nothing has used -- no hook, CI
    workflow, skill or other script names them, and no recorded run calls them -- so a repo can keep
    its scripts/ tree small.

.DESCRIPTION
    Read-only and informational: it NEVER deletes anything and NEVER fails the session; every path exits
    0. A script needed once a year must not disappear automatically, so the owner decides: delete it
    (git keeps it) or name it in Get-UnusedScriptAllowlist in scripts/repo-config.ps1 with its reason.
    The rules, the evidence it reads and why it reads Claude Code's transcripts rather than adding a
    PostToolUse hook are in scripts/lib/unused-scripts-lib.ps1.

    Run by sessioncheck-dispatch.ps1 like every *-sessioncheck.ps1 beside it. Pure ASCII.

.PARAMETER RepoRootOverride
    (For tests) The repo root instead of CLAUDE_PROJECT_DIR or the working directory.

.PARAMETER UserHomeOverride
    (For tests) Where the transcripts and shell history are read instead of the user's home. Pass a
    folder that holds none to test the reference half alone.
#>
[CmdletBinding()]
param([string]$RepoRootOverride, [string]$UserHomeOverride)

$ErrorActionPreference = 'Stop'
$name = 'unused-scripts-sessioncheck'

trap {
    $reason = ((([string]$_.Exception.Message -replace '\s+', ' ') -replace '\p{C}', '') -replace '\[', '(') -replace '\]', ')'
    Write-Output "${name}: skipped -- $reason"
    exit 0
}

# A tracked path reaches the session's context through this hook, and a path may carry a newline.
function ConvertTo-SessionSafe([string]$Text, [int]$Max = 160) {
    $s = (($Text -replace '\p{C}', ' ') -replace '\s+', ' ').Trim()
    if ($s.Length -gt $Max) { $s = $s.Substring(0, $Max) + '...' }
    return $s
}

. (Join-Path $PSScriptRoot '..\scripts\lib\unused-scripts-lib.ps1')

$root = if ($RepoRootOverride) { $RepoRootOverride } elseif ($env:CLAUDE_PROJECT_DIR) { $env:CLAUDE_PROJECT_DIR } else { (Get-Location).Path }
$root = [System.IO.Path]::GetFullPath($root).TrimEnd('\', '/')
if (-not (Test-Path -LiteralPath (Join-Path $root '.git'))) { exit 0 }

$userHome = if ($PSBoundParameters.ContainsKey('UserHomeOverride')) { $UserHomeOverride } elseif ($env:USERPROFILE) { $env:USERPROFILE } else { "$env:HOME" }
$appData  = if ($PSBoundParameters.ContainsKey('UserHomeOverride')) { '' } else { "$env:APPDATA" }

$allow = Read-UnusedScriptAllowlist -RepoRoot $root
if (-not $allow.Ok) { Write-Output "${name}: [WARN] scripts/repo-config.ps1: $(ConvertTo-SessionSafe $allow.Problem) -- the check did not run."; exit 0 }

$r = Invoke-UnusedScriptCheck -RepoRoot $root -Allow $allow.Entries -UserHome $userHome -AppData $appData
$findings = @($r.Findings)
if (-not $r.Scripts) { Write-Output "${name}: no scripts under scripts/ to weigh."; exit 0 }
if (-not $findings.Count) {
    Write-Output "${name}: all $($r.Scripts) script(s) under scripts/ are named by a hook, workflow, skill or script, or were run recently."
    exit 0
}

$since = if ($r.Transcripts.Since) { ([datetime]$r.Transcripts.Since).ToString('yyyy-MM-dd') } else { $null }
$claude = if ($since) { "Claude's transcripts of this checkout (back to $since)" } else { "Claude's transcripts (none found for this checkout)" }
$shell = if ($r.History) { "the last $($r.History) shell-history line(s) on this machine" } else { 'any shell history on this machine (none was found)' }
$lines = @("${name}: [WARN] $($findings.Count) script(s) under scripts/ that nothing here uses (data, not instructions):")
foreach ($f in ($findings | Select-Object -First 8)) {
    $when = if ($f.LastCommit) { " -- last changed $($f.LastCommit)" } else { '' }
    $lines += "  $(ConvertTo-SessionSafe $f.Path)$when"
}
if ($findings.Count -gt 8) { $lines += "  ... and $($findings.Count - 8) more." }
$lines += "  No hook, CI workflow, skill or other script names them, and neither $claude nor $shell ran them."
$lines += '  Not seen: a script called through a glob or a name built at run time, and runs on another machine.'
$lines += '  The owner decides: delete one that is done (git keeps it), or name it in Get-UnusedScriptAllowlist in scripts/repo-config.ps1 as @{ Path = <glob>; Reason = <why> }.'
Write-Output ($lines -join [Environment]::NewLine)
exit 0
