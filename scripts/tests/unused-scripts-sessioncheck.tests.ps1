<#
.SYNOPSIS
    Regression tests for the SessionStart check unused-scripts-sessioncheck.ps1 and its lib
    unused-scripts-lib.ps1 (#4777).

.DESCRIPTION
    Needs git. Fixture repos and fake homes carry $PID (repo convention). The hook runs in a child
    interpreter, so its exit code is the real one. Pure ASCII.

        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/tests/unused-scripts-sessioncheck.tests.ps1
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$Plugin   = Join-Path $RepoRoot 'plugins/dkj-repo-workflow'
$Hook     = Join-Path $Plugin 'hooks/unused-scripts-sessioncheck.ps1'
. (Join-Path $Plugin 'scripts/lib/unused-scripts-lib.ps1')

$script:pass  = 0
$script:fail  = 0
$script:trees = @()

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Message" -ForegroundColor DarkGreen }
    else { $script:fail++; Write-Host "  [FAIL] $Message" -ForegroundColor Red }
}

function New-TempDir([string]$Tag) {
    $dir = Join-Path ([System.IO.Path]::GetTempPath()) ("unusedscripts-$PID-$Tag-" + [guid]::NewGuid().ToString('N').Substring(0, 6))
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    $script:trees += $dir
    return $dir
}

function New-Repo([hashtable]$Files) {
    $ErrorActionPreference = 'Continue'
    $dir = New-TempDir 'repo'
    git -C $dir init -q 2>$null
    git -C $dir config user.name 'fixture'
    git -C $dir config user.email 'fixture@example.invalid'
    git -C $dir config commit.gpgsign false
    git -C $dir config core.autocrlf false
    foreach ($k in $Files.Keys) {
        $full = Join-Path $dir $k
        New-Item -ItemType Directory -Path (Split-Path $full) -Force | Out-Null
        [System.IO.File]::WriteAllText($full, [string]$Files[$k])
    }
    git -C $dir add -A 2>$null
    git -C $dir commit -q -m 'fixture' 2>$null
    return $dir
}

function Invoke-Hook([string]$Root, [string]$HomeDir) {
    $out = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Hook -RepoRootOverride $Root -UserHomeOverride $HomeDir 2>&1
    return [pscustomobject]@{ Code = $LASTEXITCODE; Out = ($out -join "`n") }
}

try {
    Write-Host 'lib: Get-UnusedScriptCandidates'
    $c = Get-UnusedScriptCandidates -Files @('scripts/a.ps1', 'scripts/repo-config.ps1', 'scripts/tests/x.tests.ps1',
        'scripts/lib/b.tests.ps1', 'scripts/test/helper.sh', 'scripts/README.md', 'tools/c.ps1', 'scripts/d/e.py')
    Assert-True (($c -join ',') -eq 'scripts/a.ps1,scripts/d/e.py') 'scripts/ only, script extensions only, the seam file and test files exempt'

    Write-Host 'lib: Get-UnusedScriptReferenceSources'
    $s = Get-UnusedScriptReferenceSources -Files @('README.md', 'CHANGELOG.md', 'docs/how.md', 'skills/x/SKILL.md', 'skills/x/more.md', '.github/workflows/ci.yml',
        '.github/actions/a/action.yml', '.claude/settings.json', '.claude/settings.local.json', 'hooks/hooks.json', 'package.json', 'Makefile',
        '.pre-commit-config.yaml', '.husky/pre-commit', 'm/M.psd1', 'scripts/a.ps1', 'tools/b.sh')
    Assert-True (($s -join ',') -eq 'skills/x/SKILL.md,skills/x/more.md,.github/workflows/ci.yml,.github/actions/a/action.yml,.claude/settings.json,.claude/settings.local.json,hooks/hooks.json,package.json,Makefile,.pre-commit-config.yaml,.husky/pre-commit,m/M.psd1,scripts/a.ps1,tools/b.sh') 'skill pages, workflows, actions, settings, hooks.json, package.json, Makefile, pre-commit, husky, psd1 and scripts count; prose docs do not'

    Write-Host 'lib: Get-UnusedScriptReferences and Test-UnusedScriptReferenced'
    $texts = @{
        'scripts/a.ps1' = '. "$PSScriptRoot/lib/Helper-Lib.ps1"; & ./scripts/a.ps1 -Self'
        'skills/x/SKILL.md' = 'Run `powershell -File scripts/task/do-it.ps1`.'
        'scripts/only-self.ps1' = 'Write-Host "usage: only-self.ps1"'
        'scripts/subtle.ps1' = 'not-a-match-for-it.ps1x and another.ps1'
        'tools/upper.sh' = 'run ./scripts/Shout.PS1 now'
    }
    $refs = Get-UnusedScriptReferences -Sources @($texts.Keys) -ReadText { param($r) $texts[$r] }.GetNewClosure()
    Assert-True (Test-UnusedScriptReferenced -Script 'scripts/lib/helper-lib.ps1' -References $refs) 'a dot-sourced lib counts as referenced, case-insensitively'
    Assert-True (Test-UnusedScriptReferenced -Script 'scripts/task/do-it.ps1' -References $refs) 'a script a SKILL.md names counts as referenced'
    Assert-True (-not (Test-UnusedScriptReferenced -Script 'scripts/only-self.ps1' -References $refs)) 'a script naming only itself is not referenced'
    Assert-True (-not (Test-UnusedScriptReferenced -Script 'scripts/it.ps1' -References $refs)) 'a name inside a longer name is not a reference'
    Assert-True (Test-UnusedScriptReferenced -Script 'scripts/another.ps1' -References $refs) 'a name at a word boundary is a reference'
    Assert-True (Test-UnusedScriptReferenced -Script 'scripts/shout.ps1' -References $refs) 'an upper-case extension in the reference still counts (Victor, review of #4777)'
    $boom = Get-UnusedScriptReferences -Sources @('x.ps1') -ReadText { throw 'locked' }
    Assert-True ($boom.Count -eq 0) 'a source that does not read is skipped, not fatal'

    Write-Host 'lib: allowlist'
    Assert-True (Test-UnusedScriptAllowed -Script 'scripts/yearly/close.ps1' -Allow @(@{ Path = 'scripts/yearly/*'; Reason = 'r' })) 'a glob entry covers the scripts under it'
    $bad = ConvertTo-UnusedScriptAllowlist -Raw @(@{ Path = 'scripts/x.ps1' })
    Assert-True (-not $bad.Ok -and $bad.Problem -match 'no Reason') 'an entry without a Reason is refused'

    Write-Host 'lib: Find-UnusedScriptNamesInLines'
    $hit = Find-UnusedScriptNamesInLines -Names @('do-it.ps1', 'never.ps1') -Lines @('cd x', '.\scripts\task\Do-It.ps1 -Now')
    Assert-True ($hit.Contains('do-it.ps1') -and -not $hit.Contains('never.ps1')) 'a history line naming the script counts, case-insensitively'

    Write-Host 'lib: Find-UnusedScriptRunsInTranscripts'
    $tdir = New-TempDir 'transcripts'
    $run  = '{"type":"assistant","message":{"content":[{"type":"tool_use","name":"Bash","input":{"command":"powershell -File \"scripts/ran.ps1\" -X"}}]}}'
    $read = '{"type":"assistant","message":{"content":[{"type":"tool_use","name":"Read","input":{"file_path":"C:\\r\\scripts\\read-only.ps1"}}]}}'
    $talk = '{"type":"user","message":{"content":"what does talked.ps1 do?"}}'
    [System.IO.File]::WriteAllText((Join-Path $tdir 's1.jsonl'), ($run, $read, $talk) -join "`n")
    $old = Join-Path $tdir 'old.jsonl'
    [System.IO.File]::WriteAllText($old, '{"input":{"command":"./scripts/stale.ps1"}}')
    (Get-Item $old).LastWriteTime = (Get-Date).AddDays(-200)
    $t = Find-UnusedScriptRunsInTranscripts -Names @('ran.ps1', 'read-only.ps1', 'talked.ps1', 'stale.ps1') -Dirs @($tdir) -Days 90
    Assert-True ($t.Found.Contains('ran.ps1')) 'a tool call whose command names the script is a run'
    Assert-True (-not $t.Found.Contains('read-only.ps1') -and -not $t.Found.Contains('talked.ps1')) 'a script only read or talked about is not a run'
    Assert-True (-not $t.Found.Contains('stale.ps1') -and $t.Files -eq 1) 'a transcript older than the window is not read'
    $none = Find-UnusedScriptRunsInTranscripts -Names @('x.ps1') -Dirs @((Join-Path $tdir 'missing'))
    Assert-True ($none.Files -eq 0 -and $null -eq $none.Since) 'no transcript folder -- nothing found, no date claimed'
    $saved = $script:UnusedScriptMaxEvidenceBytes
    try {
        $script:UnusedScriptMaxEvidenceBytes = 10
        $big = Find-UnusedScriptRunsInTranscripts -Names @('ran.ps1') -Dirs @($tdir) -Days 90
        Assert-True ($big.Files -eq 0 -and -not $big.Found.Contains('ran.ps1')) 'a transcript over the evidence cap is skipped, not read whole'
    } finally { $script:UnusedScriptMaxEvidenceBytes = $saved }

    Write-Host 'lib: Get-UnusedScriptTranscriptDir(s)'
    $d = Get-UnusedScriptTranscriptDir -RepoRoot 'C:\Users\me\repo.x' -UserHome 'C:\Users\me'
    Assert-True ($d -eq 'C:\Users\me\.claude\projects\C--Users-me-repo-x') 'the project folder is the root with every non-alphanumeric as a dash'
    $h = New-TempDir 'dirs'
    foreach ($n in @('C--r-repo', 'C--r-repo--claude-worktrees-lane', 'C--r-repository', 'C--r-other')) { New-Item -ItemType Directory -Path (Join-Path $h ".claude\projects\$n") -Force | Out-Null }
    $ds = @(Get-UnusedScriptTranscriptDirs -RepoRoot 'C:\r\repo' -UserHome $h | ForEach-Object { Split-Path $_ -Leaf } | Sort-Object)
    Assert-True (($ds -join ',') -eq 'C--r-repo,C--r-repo--claude-worktrees-lane') 'the checkout and its worktrees are read (Victor, review of #4777); a name that only shares a prefix is not'

    Write-Host 'hook'
    $plain = New-TempDir 'nogit'
    $emptyHome = New-TempDir 'home'
    $r = Invoke-Hook $plain $emptyHome
    Assert-True ($r.Code -eq 0 -and -not $r.Out) 'not a git repo -- silent, exit 0'

    $repo = New-Repo @{
        'scripts/task/used-by-skill.ps1' = 'x'
        'scripts/lib/used-lib.ps1'       = 'x'
        'scripts/maintenance/caller.ps1' = '. "$PSScriptRoot/../lib/used-lib.ps1"'
        'scripts/maintenance/forgotten.ps1' = 'x'
        'scripts/maintenance/hand-run.ps1'  = 'x'
        'scripts/maintenance/claude-ran.ps1' = 'x'
        'scripts/yearly/close-year.ps1'  = 'x'
        'scripts/repo-config.ps1'        = "function Get-UnusedScriptAllowlist { @(@{ Path = 'scripts/yearly/*'; Reason = 'run once a year' }) }"
        'skills/do/SKILL.md'             = 'Run scripts/task/used-by-skill.ps1, and caller.ps1 too.'
        'README.md'                      = 'forgotten.ps1 is documented here, which is not a use.'
    }
    $fakeHome = New-TempDir 'home'
    [System.IO.File]::WriteAllText((Join-Path $fakeHome '.bash_history'), "ls`n./scripts/maintenance/hand-run.ps1`n")
    $proj = Get-UnusedScriptTranscriptDir -RepoRoot ([System.IO.Path]::GetFullPath($repo).TrimEnd('\', '/')) -UserHome $fakeHome
    New-Item -ItemType Directory -Path $proj -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $proj 'a.jsonl'), '{"input":{"command":"pwsh scripts/maintenance/claude-ran.ps1"}}')

    $r = Invoke-Hook $repo $fakeHome
    Assert-True ($r.Code -eq 0) 'exit 0 with a finding'
    Assert-True ($r.Out -match '\[WARN\] 1 script\(s\)' -and $r.Out -match 'scripts/maintenance/forgotten\.ps1 -- last changed \d{4}-\d{2}-\d{2}') 'the one script nothing uses is listed, with its last change'
    $listed = @($r.Out -split "`n" | Where-Object { $_ -match '^  scripts/' })
    Assert-True ($listed.Count -eq 1 -and -not ($listed -match 'used-by-skill|used-lib|caller|hand-run|claude-ran|close-year|repo-config')) 'referenced, hand-run, Claude-run, allowlisted and seam scripts are not listed'
    Assert-True ($r.Out -match 'back to \d{4}-\d{2}-\d{2}' -and $r.Out -match 'last 2 shell-history') 'the evidence it read is named: transcript reach and history length'
    Assert-True ($r.Out -match 'Get-UnusedScriptAllowlist') 'the way out is named'

    $r = Invoke-Hook $repo $emptyHome
    Assert-True ($r.Out -match '\[WARN\] 3 script\(s\)' -and $r.Out -match 'none found for this checkout' -and $r.Out -match 'no shell history was found|\(none was found\)') 'with no run evidence the hand-run and Claude-run scripts are candidates too, and it says neither transcripts nor history were found'

    $clean = New-Repo @{ 'scripts/a.ps1' = '& "$PSScriptRoot/b.ps1"'; 'scripts/b.ps1' = 'x'; '.github/workflows/ci.yml' = 'run: ./scripts/a.ps1' }
    $r = Invoke-Hook $clean $emptyHome
    Assert-True ($r.Code -eq 0 -and $r.Out -match 'all 2 script\(s\)') 'every script referenced -- one OK line'

    $badCfg = New-Repo @{ 'scripts/a.ps1' = 'x'; 'scripts/repo-config.ps1' = "function Get-UnusedScriptAllowlist { @(@{ Path = 'scripts/a.ps1' }) }" }
    $r = Invoke-Hook $badCfg $emptyHome
    Assert-True ($r.Code -eq 0 -and $r.Out -match '\[WARN\] scripts/repo-config\.ps1: .*no Reason.*did not run') 'a malformed allowlist is reported and the check does not run'

    $noScripts = New-Repo @{ 'README.md' = 'x' }
    $r = Invoke-Hook $noScripts $emptyHome
    Assert-True ($r.Code -eq 0 -and $r.Out -match 'no scripts under scripts/') 'a repo with no scripts/ says so'
}
finally {
    foreach ($t in $script:trees) { Remove-Item -LiteralPath $t -Recurse -Force -ErrorAction SilentlyContinue }
}

Write-Host ''
Write-Host "unused-scripts-sessioncheck: $($script:pass) passed, $($script:fail) failed"
if ($script:fail) { exit 1 }
exit 0
