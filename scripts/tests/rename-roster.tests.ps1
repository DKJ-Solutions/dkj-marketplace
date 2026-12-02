<#
.SYNOPSIS
    Tests for rename-roster.ps1 (the sync-roster skill): renaming a consumer's roster inclusion from
    SPECIALISTS.md to dkj-specialists.md (#4708), and the roster-sessioncheck line that names it.

.DESCRIPTION
    CLAUDE.md imports the roster by path, so the rename and the import line must move together: a rename
    alone leaves an import that resolves to nothing, and Claude Code skips it silently. What the script may
    touch is the subject: the exact import line, a quoted path on a CODE line of repo-config (never a
    comment, #3885), and link targets to the old file. A dry run changes nothing; a folder holding both
    names, or a seam still under .claude/, is refused.

    Dependency-free (no Pester), same style as move-seam.tests.ps1. The script runs in place against temp git
    repos through -ConsumerPathOverride, so no copy of it can go stale.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Script = Join-Path $RepoRoot 'plugins\dkj-specialists\dkj-specialists-developers\skills\sync-roster\rename-roster.ps1'
$Hook = Join-Path $RepoRoot 'plugins\dkj-specialists\dkj-specialists-developers\hooks\roster-sessioncheck.ps1'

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

function Invoke-Rename {
    param([string]$Root, [switch]$Apply)
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script, '-ConsumerPathOverride', $Root)
    if ($Apply) { $a += '-Apply' }
    $res = Invoke-NativeCapture -FilePath 'powershell' -Arguments $a
    return [pscustomobject]@{ Code = $res.ExitCode; Out = ($res.Output | Out-String) }
}

$Fixture = Join-Path ([System.IO.Path]::GetTempPath()) "rename-roster-test-$PID-$([guid]::NewGuid().ToString('n'))"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function New-RosterConsumer {
    param([string]$Name)
    $root = Join-Path $Fixture $Name
    New-Item -ItemType Directory -Path (Join-Path $root '.dkj\dkj-specialists\lenses') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $root '.claude\rules') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $root 'scripts') -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $root '.dkj\dkj-specialists\SPECIALISTS.md'), "# Roster`n`n@lenses/specialist-01-01-lens.md`n[lens](lenses/specialist-01-01-lens.md)`n", $Utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $root '.dkj\dkj-specialists\lenses\specialist-01-01-lens.md'), "# Chris lens`n`nSee [the roster](../SPECIALISTS.md#routing) and ``SPECIALISTS.md`` in prose.`n", $Utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $root '.claude\rules\facts.md'), "The [roster](../../.dkj/dkj-specialists/SPECIALISTS.md).`n", $Utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $root 'CLAUDE.md'), "# CLAUDE.md`n`n@some/other.md`n@.dkj/dkj-specialists/SPECIALISTS.md`n`nProse naming @.dkj/dkj-specialists/SPECIALISTS.md stays.`n", $Utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $root 'scripts\repo-config.ps1'), "# was '.dkj/dkj-specialists/SPECIALISTS.md' before #4708`n`$script:RosterPath = '.dkj/dkj-specialists/SPECIALISTS.md'`n", $Utf8NoBom)
    Invoke-Git -Root $root -GitArgs @('init', '-q') | Out-Null
    Invoke-Git -Root $root -GitArgs @('-c', 'user.name=t', '-c', 'user.email=t@example.invalid', 'add', '-A') | Out-Null
    Invoke-Git -Root $root -GitArgs @('-c', 'user.name=t', '-c', 'user.email=t@example.invalid', 'commit', '-q', '-m', 'init') | Out-Null
    return $root
}

function Get-Names {
    param([string]$Root)
    return @(Get-ChildItem -LiteralPath (Join-Path $Root '.dkj\dkj-specialists') -File -Force | ForEach-Object { $_.Name })
}

try {
    Write-Host "== rename-roster.tests: SPECIALISTS.md -> dkj-specialists.md (#4708) ==" -ForegroundColor Cyan
    New-Item -ItemType Directory -Path $Fixture -Force | Out-Null

    # --- 1. A dry run reports every change and makes none of them --------------------------------
    $r = New-RosterConsumer -Name 'dry'
    $claudeBefore = [System.IO.File]::ReadAllText((Join-Path $r 'CLAUDE.md'))
    $d = Invoke-Rename -Root $r
    Assert-Equal 0 $d.Code 'dry run: exit 0'
    Assert-True ($d.Out -match 'DRY RUN') 'dry run: says so'
    Assert-True ($d.Out -match '\[rename\]' -and $d.Out -match 'CLAUDE\.md' -and $d.Out -match 'repo-config' -and $d.Out -match '\[repoint\]') 'dry run: names the file, the import, the roster path and the links'
    Assert-True ((Get-Names $r) -ccontains 'SPECIALISTS.md') 'dry run: the old file is still there'
    Assert-True (-not ((Get-Names $r) -ccontains 'dkj-specialists.md')) 'dry run: no new file was made'
    Assert-Equal $claudeBefore ([System.IO.File]::ReadAllText((Join-Path $r 'CLAUDE.md'))) 'dry run: CLAUDE.md is untouched'

    # --- 2. -Apply renames with git and repoints exactly the addresses -----------------------------
    $a = Invoke-Rename -Root $r -Apply
    Assert-Equal 0 $a.Code 'apply: exit 0'
    $names = Get-Names $r
    Assert-True (($names -ccontains 'dkj-specialists.md') -and -not ($names -ccontains 'SPECIALISTS.md')) 'apply: the file carries the new name only'
    $status = @(Invoke-Git -Root $r -GitArgs @('status', '--porcelain'))
    Assert-True (@($status | Where-Object { "$_" -match '^R  \.dkj/dkj-specialists/SPECIALISTS\.md -> \.dkj/dkj-specialists/dkj-specialists\.md' }).Count -eq 1) 'apply: the rename is staged as a git rename, so history follows'
    $claude = [System.IO.File]::ReadAllText((Join-Path $r 'CLAUDE.md'))
    Assert-True ($claude -match '(?m)^@\.dkj/dkj-specialists/dkj-specialists\.md$') 'apply: the import line names the new file'
    Assert-True ($claude -match '(?m)^@some/other\.md$') 'apply: another import is left alone'
    Assert-True ($claude.Contains('Prose naming @.dkj/dkj-specialists/SPECIALISTS.md stays.')) 'apply: prose mentioning the old line is left alone'
    Assert-True ($claude.EndsWith("stays.`n")) 'apply: CLAUDE.md keeps its trailing newline and its LF endings'
    $cfg = [System.IO.File]::ReadAllText((Join-Path $r 'scripts\repo-config.ps1'))
    Assert-True ($cfg.Contains("`$script:RosterPath = '.dkj/dkj-specialists/dkj-specialists.md'")) 'apply: the roster path on a code line is repointed'
    Assert-True ($cfg.Contains("# was '.dkj/dkj-specialists/SPECIALISTS.md' before #4708")) 'apply: the same path in a comment is history and is left alone (#3885)'
    $lens = [System.IO.File]::ReadAllText((Join-Path $r '.dkj\dkj-specialists\lenses\specialist-01-01-lens.md'))
    Assert-True ($lens.Contains('[the roster](../dkj-specialists.md#routing)')) 'apply: a link from a lens is repointed, its anchor kept'
    Assert-True ($lens.Contains('`SPECIALISTS.md` in prose')) 'apply: the old name in prose is left alone'
    Assert-True ([System.IO.File]::ReadAllText((Join-Path $r '.claude\rules\facts.md')).Contains('(../../.dkj/dkj-specialists/dkj-specialists.md)')) 'apply: a link from outside the seam is repointed'
    Assert-Equal "# Roster`n`n@lenses/specialist-01-01-lens.md`n[lens](lenses/specialist-01-01-lens.md)`n" ([System.IO.File]::ReadAllText((Join-Path $r '.dkj\dkj-specialists\dkj-specialists.md'))) 'apply: the roster itself is byte for byte unchanged'

    # --- 3. The shared reader follows: the roster is found under its new name ----------------------
    . (Join-Path $RepoRoot 'scripts\lib\check-report-lib.ps1')
    Assert-Equal '@.dkj/dkj-specialists/dkj-specialists.md' (Get-SeamPaths -RepoRoot $r).ImportLine 'reader: Get-SeamPaths names the renamed file'

    # --- 4. A second run finds nothing to do --------------------------------------------------------
    $again = Invoke-Rename -Root $r -Apply
    Assert-Equal 0 $again.Code 'rerun: exit 0'
    Assert-True ($again.Out -match 'already \.dkj/dkj-specialists/dkj-specialists\.md') 'rerun: says the roster is already renamed'

    # --- 5. Both names present: refused, nothing written -------------------------------------------
    $b = New-RosterConsumer -Name 'both'
    [System.IO.File]::WriteAllText((Join-Path $b '.dkj\dkj-specialists\dkj-specialists.md'), "# other`n", $Utf8NoBom)
    $bc = Invoke-Rename -Root $b -Apply
    Assert-Equal 1 $bc.Code 'both names: exit 1'
    Assert-True ($bc.Out -match 'REFUSED') 'both names: refused'
    Assert-True ([System.IO.File]::ReadAllText((Join-Path $b 'CLAUDE.md')).Contains("`n@.dkj/dkj-specialists/SPECIALISTS.md`n")) 'both names: CLAUDE.md is untouched'

    # --- 6. A seam still under .claude/: refused, move-seam first ------------------------------------
    $l = Join-Path $Fixture 'legacy'
    New-Item -ItemType Directory -Path (Join-Path $l '.claude\specialists') -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $l '.claude\specialists\SPECIALISTS.md'), "# Roster`n", $Utf8NoBom)
    $lc = Invoke-Rename -Root $l -Apply
    Assert-Equal 1 $lc.Code 'pre-#4607 seam: exit 1'
    Assert-True ($lc.Out -match 'move-seam') 'pre-#4607 seam: names move-seam as the first step'
    Assert-True (Test-Path -LiteralPath (Join-Path $l '.claude\specialists\SPECIALISTS.md')) 'pre-#4607 seam: nothing was renamed'

    # --- 7. No seam at all: nothing to do -----------------------------------------------------------
    $n = Join-Path $Fixture 'none'
    New-Item -ItemType Directory -Path $n -Force | Out-Null
    $nc = Invoke-Rename -Root $n -Apply
    Assert-Equal 0 $nc.Code 'no seam: exit 0'
    Assert-True ($nc.Out -match 'nothing to rename') 'no seam: says there is nothing to rename'

    # --- 8. roster-sessioncheck names the rename while the old name is the only one ----------------
    $h = New-RosterConsumer -Name 'hook'
    # A stub roster check: the [RENAME] line is independent of the roster verdict, so any clean check will do.
    $stub = Join-Path $Fixture 'stub-check.ps1'
    [System.IO.File]::WriteAllText($stub, "param([string]`$ConsumerPathOverride = '')`nWrite-Host '[OK] roster in sync'`nexit 0`n", $Utf8NoBom)
    $hr = Invoke-NativeCapture -FilePath 'powershell' -Arguments @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Hook, '-ConsumerPathOverride', $h, '-CheckScriptOverride', $stub)
    $hOut = ($hr.Output | Out-String)
    Assert-Equal 0 $hr.ExitCode 'hook: exit 0, never a block'
    Assert-True ($hOut -match '\[RENAME\].*SPECIALISTS\.md') 'hook: an unrenamed roster gets the [RENAME] line'
    Assert-True ($hOut -match 'rename-roster\.ps1.*-Apply') 'hook: the line names the command'
    [void](Invoke-Rename -Root $h -Apply)
    $hr2 = Invoke-NativeCapture -FilePath 'powershell' -Arguments @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Hook, '-ConsumerPathOverride', $h, '-CheckScriptOverride', $stub)
    Assert-True (-not (($hr2.Output | Out-String) -match '\[RENAME\]')) 'hook: a renamed roster gets no [RENAME] line'
}
finally {
    if (Test-Path -LiteralPath $Fixture) { Remove-Item -Recurse -Force -LiteralPath $Fixture -ErrorAction SilentlyContinue }
}

Write-Host ""
Write-Host "Result: $($script:pass) passed, $($script:fail) failed" -ForegroundColor $(if ($script:fail -eq 0) { 'Green' } else { 'Red' })
if ($script:fail -gt 0) { exit 1 }
exit 0
