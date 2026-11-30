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

    # --- 4c. Relative links the move breaks are repointed; the ones it does not are left byte for byte (#4643) ---
    # The shapes measured in #4618 step 4: a rule linking into the seam, a deeper README linking into it, and
    # (the BWJ stores) a lens linking out to .claude/rules/. A lens-to-lens link, a link to the repo root, a
    # URL, an anchor, a fenced example and prose in backticks must not change.
    $l = Join-Path $Fixture 'links'
    New-Item -ItemType Directory -Path (Join-Path $l '.claude\specialists\lenses') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $l '.claude\rules') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $l 'scripts\vault') -Force | Out-Null
    # CLAUDE.md carries the import line (step 2) AND a link (step 4): the link write must not undo step 2
    # (Victor's and Sebastian's review: the plan once wrote its pre-move snapshot back over it).
    [System.IO.File]::WriteAllText((Join-Path $l 'CLAUDE.md'), "@.claude/specialists/SPECIALISTS.md`n`nSee [the roster](.claude/specialists/SPECIALISTS.md).`n", $Utf8NoBom)
    # A Latin-1 file with a link into the seam: not UTF-8, so it is skipped rather than corrupted.
    [System.IO.File]::WriteAllBytes((Join-Path $l 'latin1.md'), [byte[]](@(0x63, 0x61, 0x66, 0xE9, 0x20) + [System.Text.Encoding]::ASCII.GetBytes("[r](.claude/specialists/SPECIALISTS.md)`n")))
    [System.IO.File]::WriteAllText((Join-Path $l '.claude\specialists\SPECIALISTS.md'), "# Roster`n`n@lenses/a-lens.md`n[a](lenses/a-lens.md)`n", $Utf8NoBom)
    $lensText = "# Lens`r`n" +
        "See [the facts](../../rules/this-repo.md#language) and [b](b-lens.md).`r`n" +
        "Root: [x](../../../scripts/x.ps1), [web](https://example.invalid/a), [top](#lens).`r`n" +
        "[facts]: ../../rules/this-repo.md`r`n" +
        "``````text`r`n[fenced](../../rules/this-repo.md)`r`n```````r`n"
    [System.IO.File]::WriteAllText((Join-Path $l '.claude\specialists\lenses\a-lens.md'), $lensText, $Utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $l '.claude\specialists\lenses\b-lens.md'), "# B`n", $Utf8NoBom)
    $ruleText = "# Facts`n`nRoster: [roster](../specialists/SPECIALISTS.md), lens [a](../specialists/lenses/a-lens.md#top).`n" +
        "Prose: ``CLAUDE.md imports .claude/specialists/SPECIALISTS.md`` stays.`n"
    [System.IO.File]::WriteAllText((Join-Path $l '.claude\rules\this-repo.md'), $ruleText, $Utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $l 'scripts\vault\README.md'), "[lens](../../.claude/specialists/lenses/a-lens.md)`n", $Utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $l '.gitignore'), "!.claude/specialists/`n", $Utf8NoBom)
    Invoke-Git -Root $l -GitArgs @('init', '-q') | Out-Null
    Invoke-Git -Root $l -GitArgs @('-c', 'user.name=t', '-c', 'user.email=t@example.invalid', 'add', '-A') | Out-Null
    Invoke-Git -Root $l -GitArgs @('-c', 'user.name=t', '-c', 'user.email=t@example.invalid', 'commit', '-q', '-m', 'init') | Out-Null

    $ruleBefore = [System.IO.File]::ReadAllText((Join-Path $l '.claude\rules\this-repo.md'))
    $ld = Invoke-MoveSeam -Root $l
    Assert-True ($ld.Out -match '\[repoint\]' -and $ld.Out -match 'this-repo\.md: 2 link') 'links dry run: names the rule and its two links'
    Assert-Equal $ruleBefore ([System.IO.File]::ReadAllText((Join-Path $l '.claude\rules\this-repo.md'))) 'links dry run: the rule is untouched'

    $la = Invoke-MoveSeam -Root $l -Apply
    Assert-Equal 0 $la.Code 'links apply: exit 0'
    Assert-Equal "@.dkj/dkj-specialists/SPECIALISTS.md`n`nSee [the roster](.dkj/dkj-specialists/SPECIALISTS.md).`n" ([System.IO.File]::ReadAllText((Join-Path $l 'CLAUDE.md'))) 'links apply: CLAUDE.md keeps the repointed import AND gets its link repointed'
    $latin = [System.IO.File]::ReadAllBytes((Join-Path $l 'latin1.md'))
    Assert-True ($latin[3] -eq 0xE9 -and [System.Text.Encoding]::ASCII.GetString($latin, 5, $latin.Length - 5).Contains('.claude/specialists/')) 'links apply: a non-UTF-8 file is left byte for byte, not corrupted'
    $rule = [System.IO.File]::ReadAllText((Join-Path $l '.claude\rules\this-repo.md'))
    Assert-True ($rule.Contains('[roster](../../.dkj/dkj-specialists/SPECIALISTS.md)')) 'links apply: a rule link into the seam names the new folder'
    Assert-True ($rule.Contains('[a](../../.dkj/dkj-specialists/lenses/a-lens.md#top)')) 'links apply: the anchor survives the repoint'
    Assert-True ($rule.Contains('`CLAUDE.md imports .claude/specialists/SPECIALISTS.md` stays.')) 'links apply: prose naming the old folder is left alone'
    $readme = [System.IO.File]::ReadAllText((Join-Path $l 'scripts\vault\README.md'))
    Assert-Equal "[lens](../../.dkj/dkj-specialists/lenses/a-lens.md)`n" $readme 'links apply: a deeper file outside the seam is repointed too'
    $lens = [System.IO.File]::ReadAllText((Join-Path $l '.dkj\dkj-specialists\lenses\a-lens.md'))
    Assert-True ($lens.Contains('[the facts](../../../.claude/rules/this-repo.md#language)')) 'links apply: a lens link out to .claude/rules/ gains the climb and the .claude/ segment'
    Assert-True ($lens.Contains("[facts]: ../../../.claude/rules/this-repo.md" + [char]13)) 'links apply: a reference definition is repointed, CRLF kept'
    Assert-True ($lens.Contains('[b](b-lens.md)')) 'links apply: a lens-to-lens link is left alone'
    Assert-True ($lens.Contains('[x](../../../scripts/x.ps1)')) 'links apply: a link to the repo root is left alone'
    Assert-True ($lens.Contains('[web](https://example.invalid/a)') -and $lens.Contains('[top](#lens)')) 'links apply: a URL and a bare anchor are left alone'
    Assert-True ($lens.Contains("[fenced](../../rules/this-repo.md)")) 'links apply: a link inside a code fence is left alone'
    Assert-Equal "# Roster`n`n@lenses/a-lens.md`n[a](lenses/a-lens.md)`n" ([System.IO.File]::ReadAllText((Join-Path $l '.dkj\dkj-specialists\SPECIALISTS.md'))) 'links apply: the roster, all links internal, is byte for byte unchanged'
    Assert-True ($la.Out -match '\[note\]\s+\.gitignore still names') 'links apply: a .gitignore line naming the old folder is named, not written'
    Assert-Equal "!.claude/specialists/`n" ([System.IO.File]::ReadAllText((Join-Path $l '.gitignore'))) 'links apply: the .gitignore is untouched'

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
