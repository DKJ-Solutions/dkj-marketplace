<#
.SYNOPSIS
    Tests for move-seam.ps1 (the sync-roster skill): moving a consumer's specialists seam from
    .claude/specialists/ to .dkj/dkj-specialists/ (#4607).

.DESCRIPTION
    The move rewrites two files a person owns -- CLAUDE.md and scripts/repo-config.ps1 -- so what it may
    touch is the whole subject: the exact import line, a quoted path on a CODE line, and nothing in a
    comment (#3885's measurement: a rewritten comment claims a value that was never set). A dry run must
    change nothing, and a repo holding both folders must be refused rather than merged.

    Dependency-free (no Pester), same style as the rest of the suite. The script runs in place against a
    temp git repo through -ConsumerPathOverride, so no copy of it can go stale.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Script = Join-Path $RepoRoot 'plugins\dkj-specialists\dkj-specialists-developers\skills\sync-roster\move-seam.ps1'

$script:pass = 0
$script:fail = 0
function Assert-True {
    param([bool]$Condition, [string]$Label)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label" -ForegroundColor Red }
}
function Assert-Equal {
    param($Expected, $Actual, [string]$Label)
    if ("$Expected" -eq "$Actual") { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label`n         expected: '$Expected'`n         got:      '$Actual'" -ForegroundColor Red }
}

. (Join-Path $RepoRoot 'scripts\lib\native-capture-lib.ps1')

function Invoke-Git {
    param([string]$Root, [string[]]$GitArgs)
    $res = Invoke-NativeCapture -FilePath 'git' -Arguments (@('-C', $Root, '-c', 'core.autocrlf=false') + $GitArgs)
    if ($res.ExitCode -ne 0) { throw "git $($GitArgs -join ' ') failed: $($res.Output | Out-String)" }
    return @($res.Output)
}

function Invoke-MoveSeam {
    param([string]$Root, [switch]$Apply)
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script, '-ConsumerPathOverride', $Root)
    if ($Apply) { $a += '-Apply' }
    $res = Invoke-NativeCapture -FilePath 'powershell' -Arguments $a
    return [pscustomobject]@{ Code = $res.ExitCode; Out = ($res.Output | Out-String) }
}

$Fixture = Join-Path ([System.IO.Path]::GetTempPath()) "move-seam-test-$PID-$([guid]::NewGuid().ToString('n'))"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function New-SeamConsumer {
    param([string]$Name)
    $root = Join-Path $Fixture $Name
    New-Item -ItemType Directory -Path (Join-Path $root '.claude\specialists\lenses') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $root 'scripts') -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $root '.claude\specialists\SPECIALISTS.md'), "# Roster`n`n@lenses/specialist-01-01-lens.md`n", $Utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $root '.claude\specialists\lenses\specialist-01-01-lens.md'), "# Chris lens`n", $Utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $root 'CLAUDE.md'), "# CLAUDE.md`n`n@some/other.md`n@.claude/specialists/SPECIALISTS.md`n`nProse naming @.claude/specialists/SPECIALISTS.md stays.`n", $Utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $root 'scripts\repo-config.ps1'), "# was '.claude/specialists/SPECIALISTS.md' before #4607`n`$script:RosterPath = '.claude/specialists/SPECIALISTS.md'`n", $Utf8NoBom)
    Invoke-Git -Root $root -GitArgs @('init', '-q') | Out-Null
    Invoke-Git -Root $root -GitArgs @('-c', 'user.name=t', '-c', 'user.email=t@example.invalid', 'add', '-A') | Out-Null
    Invoke-Git -Root $root -GitArgs @('-c', 'user.name=t', '-c', 'user.email=t@example.invalid', 'commit', '-q', '-m', 'init') | Out-Null
    return $root
}

try {
    Write-Host "== move-seam.tests: the seam move out of .claude/ (#4607) ==" -ForegroundColor Cyan
    New-Item -ItemType Directory -Path $Fixture -Force | Out-Null

    # --- 1. A dry run reports the three changes and makes none of them ---------------------------
    $r = New-SeamConsumer -Name 'dry'
    $claudeBefore = [System.IO.File]::ReadAllText((Join-Path $r 'CLAUDE.md'))
    $d = Invoke-MoveSeam -Root $r
    Assert-Equal 0 $d.Code 'dry run: exit 0'
    Assert-True ($d.Out -match 'DRY RUN') 'dry run: says so'
    Assert-True ($d.Out -match '\[move\]' -and $d.Out -match 'CLAUDE\.md' -and $d.Out -match 'repo-config') 'dry run: names the folder, the import and the roster path'
    Assert-True (Test-Path -LiteralPath (Join-Path $r '.claude\specialists\SPECIALISTS.md')) 'dry run: the old folder is still there'
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $r '.dkj'))) 'dry run: no new folder was made'
    Assert-Equal $claudeBefore ([System.IO.File]::ReadAllText((Join-Path $r 'CLAUDE.md'))) 'dry run: CLAUDE.md is untouched'

    # --- 2. -Apply moves the folder with git, and repoints exactly the two addresses ---------------
    $a = Invoke-MoveSeam -Root $r -Apply
    Assert-Equal 0 $a.Code 'apply: exit 0'
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $r '.claude\specialists'))) 'apply: the old folder is gone'
    Assert-True (Test-Path -LiteralPath (Join-Path $r '.dkj\dkj-specialists\lenses\specialist-01-01-lens.md')) 'apply: the lens sits in the new folder'
    $status = @(Invoke-Git -Root $r -GitArgs @('status', '--porcelain'))
    Assert-True (@($status | Where-Object { "$_" -match '^R  \.claude/specialists/SPECIALISTS\.md -> \.dkj/dkj-specialists/SPECIALISTS\.md' }).Count -eq 1) 'apply: the move is staged as a git rename, so history follows'
    $claude = [System.IO.File]::ReadAllText((Join-Path $r 'CLAUDE.md'))
    Assert-True ($claude -match '(?m)^@\.dkj/dkj-specialists/SPECIALISTS\.md$') 'apply: the import line names the new folder'
    Assert-True ($claude -match '(?m)^@some/other\.md$') 'apply: another import is left alone'
    Assert-True ($claude.Contains('Prose naming @.claude/specialists/SPECIALISTS.md stays.')) 'apply: prose mentioning the old line is left alone'
    $cfg = [System.IO.File]::ReadAllText((Join-Path $r 'scripts\repo-config.ps1'))
    Assert-True ($cfg.Contains("`$script:RosterPath = '.dkj/dkj-specialists/SPECIALISTS.md'")) 'apply: the roster path on a code line is repointed'
    Assert-True ($cfg.Contains("# was '.claude/specialists/SPECIALISTS.md' before #4607")) 'apply: the same path in a comment is history and is left alone (#3885)'
    Assert-True ($claude.EndsWith("stays.`n")) 'apply: CLAUDE.md keeps its trailing newline and its LF endings'

    # --- 3. A second run finds nothing to do --------------------------------------------------------
    $again = Invoke-MoveSeam -Root $r -Apply
    Assert-Equal 0 $again.Code 'rerun: exit 0'
    Assert-True ($again.Out -match 'already sits in \.dkj/dkj-specialists/') 'rerun: says the seam has already moved'

    # --- 4. Both folders present: refused, nothing written -----------------------------------------
    $b = New-SeamConsumer -Name 'both'
    New-Item -ItemType Directory -Path (Join-Path $b '.dkj\dkj-specialists') -Force | Out-Null
    $bc = Invoke-MoveSeam -Root $b -Apply
    Assert-Equal 1 $bc.Code 'both folders: exit 1'
    Assert-True ($bc.Out -match 'REFUSED') 'both folders: refused, not merged'
    Assert-True ([System.IO.File]::ReadAllText((Join-Path $b 'CLAUDE.md')).Contains("`n@.claude/specialists/SPECIALISTS.md`n")) 'both folders: CLAUDE.md is untouched'

    # --- 4b. The old folder is a junction: refused, the target untouched (the bootstrap's #2540 guard) ---
    $j = Join-Path $Fixture 'junction'
    $jOut = Join-Path $Fixture 'junction-outside'
    New-Item -ItemType Directory -Path (Join-Path $j '.claude') -Force | Out-Null
    New-Item -ItemType Directory -Path $jOut -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $jOut 'SPECIALISTS.md'), "# outside`n", $Utf8NoBom)
    $mk = Invoke-NativeCapture -FilePath 'cmd' -Arguments @('/c', 'mklink', '/J', (Join-Path $j '.claude\specialists'), $jOut)
    if ($mk.ExitCode -ne 0) { throw "mklink failed: $($mk.Output | Out-String)" }
    try {
        $jc = Invoke-MoveSeam -Root $j -Apply
        Assert-Equal 1 $jc.Code 'junction: exit 1'
        Assert-True ($jc.Out -match 'junction or symlink') 'junction: refused, naming why'
        Assert-True ((Test-Path -LiteralPath (Join-Path $jOut 'SPECIALISTS.md')) -and -not (Test-Path -LiteralPath (Join-Path $j '.dkj'))) 'junction: the target is untouched and nothing was moved'
    } finally {
        # rmdir on the junction itself, never recursively, or the delete would empty its target.
        $rm = Invoke-NativeCapture -FilePath 'cmd' -Arguments @('/c', 'rmdir', (Join-Path $j '.claude\specialists'))
        if ($rm.ExitCode -ne 0) { Write-Host "  [NOTE] could not remove the junction: $($rm.Output | Out-String)" -ForegroundColor Yellow }
    }

    # --- 5. No seam at all: nothing to do -----------------------------------------------------------
    $n = Join-Path $Fixture 'none'
    New-Item -ItemType Directory -Path $n -Force | Out-Null
    $nc = Invoke-MoveSeam -Root $n -Apply
    Assert-Equal 0 $nc.Code 'no seam: exit 0'
    Assert-True ($nc.Out -match 'nothing to move') 'no seam: says there is nothing to move'
}
finally {
    if (Test-Path -LiteralPath $Fixture) { Remove-Item -Recurse -Force -LiteralPath $Fixture -ErrorAction SilentlyContinue }
}

Write-Host ""
Write-Host "Result: $($script:pass) passed, $($script:fail) failed" -ForegroundColor $(if ($script:fail -eq 0) { 'Green' } else { 'Red' })
if ($script:fail -gt 0) { exit 1 }
exit 0
