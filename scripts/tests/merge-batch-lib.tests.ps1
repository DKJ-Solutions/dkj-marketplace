<#
.SYNOPSIS
    Tests for scripts/lib/merge-batch-lib.ps1 and scripts/ci/build-merge-batch.ps1 and scripts/ci/sweep-merge-batches.ps1 -- issue #4789's batch
    lap: one CI run certifying several armed pull requests, and the test that decides which merges it covers.

.DESCRIPTION
    TWO HALVES. The pure functions are asserted on hand-built input. The certificate itself is asserted
    against REAL git, in a throwaway bare origin and clone, because what it rests on -- `git merge-tree
    --write-tree` against a batch commit's tree -- is git's behaviour, not this file's, and a stand-in would
    test nothing. Three shapes the issue names are covered there: a green batch whose members land in order,
    a red batch (the check state), and a member that leaves the batch mid-run. No network and no gh: the
    builder is run with -NoPush against the local origin.

    Dependency-free (no Pester), same style as the rest of the suite. Pure ASCII.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$script:pass = 0
$script:fail = 0

function Assert-Equal {
    param($Expected, $Actual, [string]$Label)
    if ("$Expected" -eq "$Actual") { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label`n         expected: '$Expected'`n         got:      '$Actual'" -ForegroundColor Red }
}
function Assert-True {
    param([bool]$Condition, [string]$Label)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label" -ForegroundColor Red }
}

. (Join-Path $RepoRoot 'scripts\lib\native-capture-lib.ps1')
. (Join-Path $RepoRoot 'scripts\lib\seam-lib.ps1')
. (Join-Path $RepoRoot 'scripts\lib\entry-scaffold-lib.ps1')
. (Join-Path $RepoRoot 'scripts\lib\merge-on-green-lib.ps1')
. (Join-Path $RepoRoot 'scripts\lib\merge-batch-lib.ps1')

$sha = { param([char]$c) ([string]$c) * 40 }

Write-Host 'The candidate list the picker hands over' -ForegroundColor Cyan
$v = @(
    [pscustomobject]@{ Number = '12'; Branch = 'feat/12-b'; Sha = (& $sha 'b'); Eligible = $true; Files = @([pscustomobject]@{ path = 'scripts/b.ps1' }) },
    [pscustomobject]@{ Number = '9'; Branch = 'fix/9-a'; Sha = (& $sha 'a'); Eligible = $true; Files = @([pscustomobject]@{ path = 'a.md' }) },
    [pscustomobject]@{ Number = '15'; Branch = 'feat/15-c'; Sha = (& $sha 'c'); Eligible = $false },
    [pscustomobject]@{ Number = '20'; Branch = '-evil'; Sha = (& $sha 'd'); Eligible = $true; Files = @() }
)
$text = ConvertTo-MergeBatchCandidateText -Verdicts $v
Assert-Equal "9:$(& $sha 'a'),12:$(& $sha 'b')" $text 'eligible only, lowest number first, a non-plain branch left out'
Assert-Equal '' (ConvertTo-MergeBatchCandidateText -Verdicts @($v[0])) 'one eligible pull request is no batch'
$wf = @($v[0], $v[1], [pscustomobject]@{ Number = '30'; Branch = 'fix/30-ci'; Sha = (& $sha 'c'); Eligible = $true; Files = @([pscustomobject]@{ path = '.github/workflows/ci.yml' }) })
Assert-Equal "9:$(& $sha 'a'),12:$(& $sha 'b')" (ConvertTo-MergeBatchCandidateText -Verdicts $wf) 'a pull request changing .github/ stays out of the batch -- it would decide what certifies it'
Assert-Equal '' (ConvertTo-MergeBatchCandidateText -Verdicts @([pscustomobject]@{ Number = '1'; Branch = 'a/b'; Sha = (& $sha 'a'); Eligible = $true }, [pscustomobject]@{ Number = '2'; Branch = 'a/c'; Sha = (& $sha 'b'); Eligible = $true })) 'a record whose file list was not read counts as touching it'
$back = @(ConvertFrom-MergeBatchCandidateText -Text $text)
Assert-Equal '9,12' (($back | ForEach-Object { $_.Number }) -join ',') 'and it reads back in the same order'
Assert-Equal 0 @(ConvertFrom-MergeBatchCandidateText -Text "9:$(& $sha 'a'),12:abc").Count 'a malformed pair refuses the whole list'
Assert-Equal 0 @(ConvertFrom-MergeBatchCandidateText -Text "9:$(& $sha 'a')`n12:$(& $sha 'b')").Count 'so does a newline, which would add an output key'
Assert-Equal 0 @(ConvertFrom-MergeBatchCandidateText -Text "9:$(& $sha 'a'),9:$(& $sha 'b')").Count 'and a number listed twice'
$many = @(1..12 | ForEach-Object { [pscustomobject]@{ Number = "$_"; Branch = "feat/$_-x"; Sha = (& $sha 'e'); Eligible = $true; Files = @('x.md') } })
Assert-Equal (Get-MergeBatchMaxMembers) @((ConvertTo-MergeBatchCandidateText -Verdicts $many) -split ',').Count 'the list is capped at the batch bound'

Write-Host ''
Write-Host 'The chain walk' -ForegroundColor Cyan
$lines = @(
    "$(& $sha '3') $(& $sha '2') $(& $sha 'b')`tbatch: #12",
    "$(& $sha '2') $(& $sha '1') $(& $sha 'a')`tbatch: #9",
    "$(& $sha '1') $(& $sha '0') $(& $sha 'f')`tmerge: feat/x (#7)"
)
$chain = @(ConvertFrom-MergeBatchChainLines -Lines $lines)
Assert-Equal 2 $chain.Count 'the walk stops at the first commit that is not a batch commit'
Assert-Equal "$(& $sha 'a')|$(& $sha 'b')" (($chain | ForEach-Object { $_.Head }) -join '|') 'and returns the members in batch order'
Assert-Equal '9' $chain[0].Pr 'reading the number off the subject'
Assert-Equal 0 @(ConvertFrom-MergeBatchChainLines -Lines @("$(& $sha '3') $(& $sha '2')`tbatch: #1")).Count 'a one-parent commit is no member'

Write-Host ''
Write-Host 'Which tree differences a fold explains' -ForegroundColor Cyan
$seamArgs = @{ ChangelogPath = '.dkj/dkj-repo-workflow/CHANGELOG.md'; EntryDirectory = '.dkj/dkj-repo-workflow'; ReservedNames = @('README.md', 'CONTRIBUTING.md', 'CHANGELOG.md') }
Assert-True (Test-MergeBatchFoldOnlyTreeDiff -NameStatusLines @() @seamArgs) 'identical trees pass'
Assert-True (Test-MergeBatchFoldOnlyTreeDiff -NameStatusLines @("M`t.dkj/dkj-repo-workflow/CHANGELOG.md", "D`t.dkj/dkj-repo-workflow/feat-1-x.md", "A`t.dkj/dkj-repo-workflow/feat-2-y.md") @seamArgs) 'the changelog and branch documents, either direction, pass'
Assert-True (-not (Test-MergeBatchFoldOnlyTreeDiff -NameStatusLines @("M`tscripts/a.ps1") @seamArgs)) 'any other path fails'
Assert-True (-not (Test-MergeBatchFoldOnlyTreeDiff -NameStatusLines @("M`t.dkj/dkj-repo-workflow/README.md") @seamArgs)) 'a reserved page of the folder fails'
Assert-True (-not (Test-MergeBatchFoldOnlyTreeDiff -NameStatusLines @("A`t.dkj/dkj-repo-workflow/sub/x.md") @seamArgs)) 'a nested path fails'
Assert-True (-not (Test-MergeBatchFoldOnlyTreeDiff -NameStatusLines @("T`t.dkj/dkj-repo-workflow/feat-1-x.md") @seamArgs)) 'a type change (a document turned symlink) fails'
Assert-True (-not (Test-MergeBatchFoldOnlyTreeDiff -NameStatusLines @("R100`t.dkj/dkj-repo-workflow/a.md`tscripts/b.ps1") @seamArgs)) 'a rename line fails'
Assert-True (-not (Test-MergeBatchFoldOnlyTreeDiff -NameStatusLines @() -ChangelogPath '' -EntryDirectory 'x')) 'a missing seam fails'

Write-Host ''
Write-Host 'The batch CI state: green, red, pending' -ForegroundColor Cyan
function New-RunsJson { param([object[]]$Runs) (@{ total_count = $Runs.Count; check_runs = $Runs } | ConvertTo-Json -Depth 5) }
$gha = @{ slug = 'github-actions' }
$ok = New-RunsJson @(@{ id = 1; name = 'lint-en-tests'; status = 'completed'; conclusion = 'success'; app = $gha })
Assert-Equal 'green' (Get-MergeBatchCheckState -CheckRunsJson $ok -RequiredNames @('lint-en-tests')) 'a completed success is green'
$red = New-RunsJson @(@{ id = 1; name = 'lint-en-tests'; status = 'completed'; conclusion = 'failure'; app = $gha })
Assert-Equal 'red' (Get-MergeBatchCheckState -CheckRunsJson $red -RequiredNames @('lint-en-tests')) 'a failure is red -- the fallback to the lap'
$rerun = New-RunsJson @(@{ id = 1; name = 'lint-en-tests'; status = 'completed'; conclusion = 'failure'; app = $gha }, @{ id = 2; name = 'lint-en-tests'; status = 'completed'; conclusion = 'success'; app = $gha })
Assert-Equal 'green' (Get-MergeBatchCheckState -CheckRunsJson $rerun -RequiredNames @('lint-en-tests')) 'the newest run decides, so a green re-run counts'
$running = New-RunsJson @(@{ id = 3; name = 'lint-en-tests'; status = 'in_progress'; conclusion = $null; app = $gha })
Assert-Equal 'pending' (Get-MergeBatchCheckState -CheckRunsJson $running -RequiredNames @('lint-en-tests')) 'a running check is pending'
Assert-Equal 'absent' (Get-MergeBatchCheckState -CheckRunsJson (New-RunsJson @()) -RequiredNames @('lint-en-tests')) 'a check not yet registered is absent -- pending only while the tip is young'
$foreign = New-RunsJson @(@{ id = 9; name = 'lint-en-tests'; status = 'completed'; conclusion = 'success'; app = @{ slug = 'someone-else' } })
Assert-Equal 'absent' (Get-MergeBatchCheckState -CheckRunsJson $foreign -RequiredNames @('lint-en-tests')) 'a success posted by another app is not the CI run'
$noApp = New-RunsJson @(@{ id = 1; name = 'lint-en-tests'; status = 'completed'; conclusion = 'failure'; app = $gha }, @{ id = 5; name = 'lint-en-tests'; status = 'completed'; conclusion = 'success'; app = $null })
Assert-Equal 'red' (Get-MergeBatchCheckState -CheckRunsJson $noApp -RequiredNames @('lint-en-tests')) 'a newer success naming no app does not outrank the CI run''s failure'
Assert-Equal 'red' (Get-MergeBatchCheckState -CheckRunsJson 'not json' -RequiredNames @('lint-en-tests')) 'unreadable JSON is red'
Assert-Equal 'red' (Get-MergeBatchCheckState -CheckRunsJson $ok -RequiredNames @()) 'no required name is red'

Write-Host ''
Write-Host 'CI still at work while the required aggregator has not registered (#5444)' -ForegroundColor Cyan
# 1800000000 is 2027-01-15T08:00:00Z; the stamps below are written relative to it.
$nowA = 1800000000L
$stamp = { param([long]$secondsBefore) [DateTimeOffset]::FromUnixTimeSeconds($nowA - $secondsBefore).UtcDateTime.ToString('yyyy-MM-ddTHH:mm:ssZ') }
$shardsRunning = New-RunsJson @(
    @{ id = 1; name = 'suites (5)'; status = 'in_progress'; conclusion = $null; completed_at = $null; app = $gha },
    @{ id = 2; name = 'suites (6)'; status = 'completed'; conclusion = 'success'; completed_at = (& $stamp 300); app = $gha })
Assert-Equal 'running' (Get-MergeBatchCiActivity -CheckRunsJson $shardsRunning -NowEpoch $nowA) 'a shard still running is CI at work -- the 80b8bd16 shape at 11:12:18'
$queued = New-RunsJson @(@{ id = 1; name = 'suites (1)'; status = 'queued'; conclusion = $null; completed_at = $null; app = $gha })
Assert-Equal 'running' (Get-MergeBatchCiActivity -CheckRunsJson $queued -NowEpoch $nowA) 'a queued job is at work too'
$justDone = New-RunsJson @(
    @{ id = 1; name = 'suites (5)'; status = 'completed'; conclusion = 'success'; completed_at = (& $stamp 6); app = $gha },
    @{ id = 2; name = 'lint'; status = 'completed'; conclusion = 'success'; completed_at = (& $stamp 600); app = $gha })
Assert-Equal 'settling' (Get-MergeBatchCiActivity -CheckRunsJson $justDone -NowEpoch $nowA) 'every job done seconds ago is the gap before the aggregator is queued'
$longDone = New-RunsJson @(@{ id = 1; name = 'suites (5)'; status = 'completed'; conclusion = 'success'; completed_at = (& $stamp 301); app = $gha })
Assert-Equal 'idle' (Get-MergeBatchCiActivity -CheckRunsJson $longDone -NowEpoch $nowA) 'every job done past the settle window is idle -- the age rule decides'
Assert-Equal 'settling' (Get-MergeBatchCiActivity -CheckRunsJson $longDone -NowEpoch $nowA -SettleSeconds 400) 'the settle window is a parameter'
$foreignRunning = New-RunsJson @(@{ id = 1; name = 'other'; status = 'in_progress'; conclusion = $null; completed_at = $null; app = @{ slug = 'someone-else' } })
Assert-Equal 'idle' (Get-MergeBatchCiActivity -CheckRunsJson $foreignRunning -NowEpoch $nowA) 'a run of another app is not this CI and holds nothing'
$noAppRunning = New-RunsJson @(@{ id = 1; name = 'other'; status = 'in_progress'; conclusion = $null; completed_at = $null; app = $null })
Assert-Equal 'idle' (Get-MergeBatchCiActivity -CheckRunsJson $noAppRunning -NowEpoch $nowA) 'a run naming no app holds nothing either'
Assert-Equal 'idle' (Get-MergeBatchCiActivity -CheckRunsJson (New-RunsJson @()) -NowEpoch $nowA) 'no run at all is idle -- a push that started no CI'
Assert-Equal 'idle' (Get-MergeBatchCiActivity -CheckRunsJson 'not json' -NowEpoch $nowA) 'unreadable JSON is idle -- the age rule decides, as before'
$noStamp = New-RunsJson @(@{ id = 1; name = 'suites (1)'; status = 'completed'; conclusion = 'success'; completed_at = $null; app = $gha })
Assert-Equal 'idle' (Get-MergeBatchCiActivity -CheckRunsJson $noStamp -NowEpoch $nowA) 'a completed run with no stamp proves no recent finish'

Write-Host ''
Write-Host 'A red batch is pending while its one re-run is due or under way (#5449)' -ForegroundColor Cyan
$runUrl = 'https://github.com/o/r/actions/runs/52292679140/job/1'
$redRuns = @(([pscustomobject]@{ id = 1; name = 'lint-en-tests'; status = 'completed'; conclusion = 'failure'; details_url = $runUrl; app = [pscustomobject]@{ slug = 'github-actions' } }))
Assert-Equal '52292679140' ((Get-MergeBatchRedRunIds -CheckRuns $redRuns -RequiredNames @('lint-en-tests')) -join ',') 'the run id is read off the red check'
$greenAfter = $redRuns + @([pscustomobject]@{ id = 2; name = 'lint-en-tests'; status = 'completed'; conclusion = 'success'; details_url = $runUrl; app = [pscustomobject]@{ slug = 'github-actions' } })
Assert-Equal 0 @(Get-MergeBatchRedRunIds -CheckRuns $greenAfter -RequiredNames @('lint-en-tests')).Count 'a newer green names no red run'
$noUrl = @([pscustomobject]@{ id = 1; name = 'lint-en-tests'; status = 'completed'; conclusion = 'failure'; app = [pscustomobject]@{ slug = 'github-actions' } })
$noUrlIds = @(Get-MergeBatchRedRunIds -CheckRuns $noUrl -RequiredNames @('lint-en-tests'))
Assert-True ($noUrlIds.Count -eq 1 -and $noUrlIds[0] -eq '') 'a red check with no run url is still reported, as an empty id'
function New-RunJson { param($Status, $Conclusion, $Attempt, [long]$Ago) (@{ id = 5; status = $Status; conclusion = $Conclusion; run_attempt = $Attempt; updated_at = (& $stamp $Ago) } | ConvertTo-Json) }
Assert-True (Test-MergeBatchRerunPending -RunJson (New-RunJson 'completed' 'failure' 1 20) -NowEpoch $nowA) 'a first attempt that just failed waits for its re-run'
Assert-True (Test-MergeBatchRerunPending -RunJson (New-RunJson 'completed' 'timed_out' 1 20) -NowEpoch $nowA) 'so does one that timed out'
Assert-True (-not (Test-MergeBatchRerunPending -RunJson (New-RunJson 'completed' 'failure' 1 301) -NowEpoch $nowA)) 'past the grace no re-run is coming -- red'
Assert-True (Test-MergeBatchRerunPending -RunJson (New-RunJson 'in_progress' $null 2 900) -NowEpoch $nowA) 'a second attempt at work is pending, however old'
Assert-True (Test-MergeBatchRerunPending -RunJson (New-RunJson 'queued' $null 2 0) -NowEpoch $nowA) 'and so is one still queued'
Assert-True (-not (Test-MergeBatchRerunPending -RunJson (New-RunJson 'completed' 'failure' 2 5) -NowEpoch $nowA)) 'red twice is red at once'
Assert-True (-not (Test-MergeBatchRerunPending -RunJson (New-RunJson 'completed' 'cancelled' 1 5) -NowEpoch $nowA)) 'a cancelled run is not re-run, so it is red'
Assert-True (-not (Test-MergeBatchRerunPending -RunJson 'not json' -NowEpoch $nowA)) 'unreadable JSON is red'
Assert-True (-not (Test-MergeBatchRerunPending -RunJson '' -NowEpoch $nowA)) 'and so is an empty answer'

# THE IMPURE READER, with gh replaced by canned answers in a child scope.
function Get-StateWithFakeGh {
    param([string]$CheckJson, [string]$RunJson, [int]$RunExit = 0)
    function Invoke-NativeCapture {
        param($FilePath, $Arguments, [switch]$DiscardStderr)
        if ("$($Arguments[-1])" -match '/actions/runs/') { return [pscustomobject]@{ ExitCode = $RunExit; Output = @($RunJson) } }
        return [pscustomobject]@{ ExitCode = 0; Output = @($CheckJson) }
    }
    Get-MergeBatchCheckStateFor -Repo 'o/r' -Sha ('a' * 40) -RequiredNames @('lint-en-tests')
}
$redJson = New-RunsJson @(@{ id = 1; name = 'lint-en-tests'; status = 'completed'; conclusion = 'failure'; details_url = $runUrl; app = $gha })
Assert-Equal 'pending' (Get-StateWithFakeGh -CheckJson $redJson -RunJson (New-RunJson 'in_progress' $null 2 0)) 'the reader calls a batch being re-run pending'
Assert-Equal 'red' (Get-StateWithFakeGh -CheckJson $redJson -RunJson (New-RunJson 'completed' 'failure' 2 0)) 'and one red twice red'
Assert-Equal 'red' (Get-StateWithFakeGh -CheckJson $redJson -RunJson '' -RunExit 1) 'a run that cannot be read leaves it red'

Write-Host ''
Write-Host 'Which batch tips are spent (#5040)' -ForegroundColor Cyan
$nowE = 1800000000L
$maxS = (Get-MergeBatchMaxAgeHours) * 3600
Assert-True (Test-MergeBatchExpired -CommitEpoch ($nowE - $maxS - 1) -NowEpoch $nowE) 'a tip one second past the bound is expired'
Assert-True (Test-MergeBatchExpired -CommitEpoch ($nowE - 2 * 86400) -NowEpoch $nowE) 'a tip two days old is expired'
Assert-True (-not (Test-MergeBatchExpired -CommitEpoch ($nowE - $maxS) -NowEpoch $nowE)) 'a tip exactly at the bound is not expired -- only strictly older is'
Assert-True (-not (Test-MergeBatchExpired -CommitEpoch ($nowE - 60) -NowEpoch $nowE)) 'a fresh tip is not expired'
Assert-True (-not (Test-MergeBatchExpired -CommitEpoch 0 -NowEpoch $nowE)) 'an unreadable commit date (epoch 0) is never expired -- no delete on a guess'
Assert-True (-not (Test-MergeBatchExpired -CommitEpoch -5 -NowEpoch $nowE)) 'nor is a negative one'
Assert-True (Test-MergeBatchExpired -CommitEpoch ($nowE - 7200) -NowEpoch $nowE -MaxAgeHours 1) 'the bound is a parameter, so a tighter one expires sooner'
Assert-True (-not (Test-MergeBatchExpired -CommitEpoch ($nowE - 7200) -NowEpoch $nowE)) 'and the default is the 6 hour bound'
Write-Host ''
Write-Host 'Waking the next sweep after a batched merge' -ForegroundColor Cyan
$w = Get-MergeBatchWakeVerdict -WorkflowRef 'DKJ-Solutions/dkj-marketplace/.github/workflows/merge-on-green.yml@refs/heads/main'
Assert-True ($w.Redispatch -and $w.DelaySeconds -eq 0 -and $w.Next -eq 0) 'at once, with the retry counter left at 0'
Assert-Equal 'merge-on-green.yml' $w.Workflow 'the workflow file is read off GITHUB_WORKFLOW_REF'
Assert-True (-not (Get-MergeBatchWakeVerdict -WorkflowRef 'bogus').Redispatch) 'and a ref outside the shape wakes nothing'

Write-Host ''
Write-Host 'The certificate against real git (merge-tree --write-tree)' -ForegroundColor Cyan

$gitOk = $false
try { $mtProbe = & git merge-tree -h 2>&1 | Out-String; $gitOk = ($mtProbe -match 'write-tree') } catch { $gitOk = $false }
if (-not $gitOk) {
    Write-Host '  [SKIP] this git has no merge-tree --write-tree (needs 2.38) -- the certificate then never holds, which is the lap' -ForegroundColor Yellow
} else {
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("merge-batch-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
    $origin = Join-Path $tmp 'origin.git'
    $work = Join-Path $tmp 'work'
    $priorDir = Get-Location
    $priorProject = $env:CLAUDE_PROJECT_DIR
    try {
        New-Item -ItemType Directory -Force $tmp | Out-Null
        function G { $a = @($args); $ErrorActionPreference = 'Continue'; $o = & git -C $work -c core.autocrlf=false @a 2>&1; if ($LASTEXITCODE -ne 0) { throw "git $($a -join ' ') failed: $o" }; return $o }
        $ErrorActionPreference = 'Continue'
        & git init --quiet --bare $origin 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'git init --bare failed' }
        & git init --quiet -b main $work 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'git init failed' }
        G config user.name t | Out-Null; G config user.email t@example.invalid | Out-Null; G config commit.gpgsign false | Out-Null
        G remote add origin $origin | Out-Null
        $doc = Join-Path $work '.dkj\dkj-repo-workflow'
        New-Item -ItemType Directory -Force $doc | Out-Null
        Set-Content -LiteralPath (Join-Path $doc 'CHANGELOG.md') -Value "# Changelog`n" -Encoding ascii
        Set-Content -LiteralPath (Join-Path $work 'a.txt') -Value "one`ntwo`nthree" -Encoding ascii
        G add -A | Out-Null; G commit --quiet -m base | Out-Null; G push --quiet origin main | Out-Null
        $baseSha = "$(G rev-parse HEAD)".Trim()

        $mkBranch = {
            param($name, $file, $content)
            G checkout --quiet -b $name main | Out-Null
            Set-Content -LiteralPath (Join-Path $work $file) -Value $content -Encoding ascii
            Set-Content -LiteralPath (Join-Path $doc "$($name -replace '/', '-').md") -Value "# $name" -Encoding ascii
            G add -A | Out-Null; G commit --quiet -m $name | Out-Null
            "$(G rev-parse HEAD)".Trim()
        }
        $h1 = & $mkBranch 'feat/1-one' 'f1.txt' 'one'
        $h2 = & $mkBranch 'feat/2-two' 'f2.txt' 'two'
        $h3 = & $mkBranch 'feat/3-three' 'a.txt' "ONE`ntwo`nthree"
        G push --quiet origin "$($h1):refs/pull/1/head" "$($h2):refs/pull/2/head" "$($h3):refs/pull/3/head" | Out-Null

        # THE BUILDER, -NoPush, as the batch job runs it: from the trusted tree, against this checkout.
        G checkout --quiet main | Out-Null
        $env:CLAUDE_PROJECT_DIR = $work
        Set-Location $work
        $builder = Join-Path $RepoRoot 'scripts\ci\build-merge-batch.ps1'
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $builder -Candidates "1:$h1,2:$h2" -RunId 't1' -NoPush 2>&1 | Out-String
        Assert-True ($out -match 'merge-batch: built -- #1, #2') "the builder chains both members onto the trunk ($(($out -split "`n" | Where-Object { $_ -match 'merge-batch:' }) -join ' '))"
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $builder -Candidates "1:$h1,2:$(& $sha '9')" -RunId 't2' -NoPush 2>&1 | Out-String
        Assert-True ($out -match 'merge-batch: none') 'a member whose head moved since the pick is left out, and one member is no batch'

        # The batch the builder would push, built here the same way so the test can push it locally.
        G checkout --quiet --detach main | Out-Null
        G merge --quiet --no-ff --no-edit -m 'batch: #1' $h1 | Out-Null
        G merge --quiet --no-ff --no-edit -m 'batch: #2' $h2 | Out-Null
        $tipSha = "$(G rev-parse HEAD)".Trim()
        G push --quiet origin "HEAD:refs/heads/merge-batch/t1" | Out-Null
        G checkout --quiet main | Out-Null
        G fetch --quiet origin | Out-Null

        $tips = @(Get-MergeBatchTips -Remote 'origin')
        Assert-Equal 1 $tips.Count 'the batch branch is listed off the remote'
        Assert-Equal $tipSha $tips[0].Sha 'at its tip'

        $c1 = Get-MergeBatchCover -HeadSha $h1 -MainRef 'origin/main' -RepoRoot $work
        Assert-True ($c1.Covered -and $c1.Position -eq 1 -and $c1.Size -eq 2) "member 1 is covered on the untouched trunk ($($c1.Reason))"
        $c2 = Get-MergeBatchCover -HeadSha $h2 -MainRef 'origin/main' -RepoRoot $work
        Assert-True (-not $c2.Covered) 'member 2 is NOT covered before member 1 has landed -- that tree was never the batch prefix'
        $c3 = Get-MergeBatchCover -HeadSha $h3 -MainRef 'origin/main' -RepoRoot $work
        Assert-True (-not $c3.Covered) 'a pull request outside the batch is not covered'

        # Member 1 lands, then its fold: the changelog written, its branch document removed.
        G merge --quiet --no-ff --no-edit -m 'merge: feat/1-one (#1)' $h1 | Out-Null
        Add-Content -LiteralPath (Join-Path $doc 'CHANGELOG.md') -Value '- one' -Encoding ascii
        G rm --quiet '.dkj/dkj-repo-workflow/feat-1-one.md' | Out-Null
        G add -A | Out-Null; G commit --quiet -m 'fold: feat/1-one changelog (#1)' | Out-Null
        G push --quiet origin main | Out-Null
        G fetch --quiet origin | Out-Null
        $c2 = Get-MergeBatchCover -HeadSha $h2 -MainRef 'origin/main' -RepoRoot $work
        Assert-True ($c2.Covered -and $c2.Position -eq 2) "after member 1 and its fold, member 2 is covered -- the green batch's members land in order ($($c2.Reason))"

        # The merge-commit certificate's question (#2303): is this tree the batch tip's tree, folds aside?
        $seams = Get-MergeBatchFoldSeams -RepoRoot $work
        Assert-True (-not (Test-MergeBatchTreesFoldEqual -Left 'HEAD^{tree}' -Right "$tipSha^{tree}" -Seams $seams)) 'after member 1 alone the trunk is not the tested tree, so its suites still run'
        G merge --quiet --no-ff --no-edit -m 'merge: feat/2-two (#2)' $h2 | Out-Null
        Assert-True (Test-MergeBatchTreesFoldEqual -Left 'HEAD^{tree}' -Right "$tipSha^{tree}" -Seams $seams) 'after the last member it is, folds aside, so its suites may be skipped'
        G reset --quiet --hard origin/main | Out-Null

        # A MEMBER LEAVES THE BATCH MID-RUN: pushed again, its new head is in no batch.
        G checkout --quiet feat/2-two | Out-Null
        Set-Content -LiteralPath (Join-Path $work 'f2.txt') -Value 'two, again' -Encoding ascii
        G add -A | Out-Null; G commit --quiet -m 'more' | Out-Null
        $h2b = "$(G rev-parse HEAD)".Trim()
        G checkout --quiet main | Out-Null
        Assert-True (-not (Get-MergeBatchCover -HeadSha $h2b -MainRef 'origin/main' -RepoRoot $work).Covered) 'a member pushed again is no longer covered -- it laps'

        # A NON-MEMBER COMMIT LANDS between the members: the prefix no longer matches.
        Set-Content -LiteralPath (Join-Path $work 'x.txt') -Value 'x' -Encoding ascii
        G add -A | Out-Null; G commit --quiet -m 'unrelated' | Out-Null
        G push --quiet origin main | Out-Null
        G fetch --quiet origin | Out-Null
        $c2 = Get-MergeBatchCover -HeadSha $h2 -MainRef 'origin/main' -RepoRoot $work
        Assert-True (-not $c2.Covered) 'a non-member commit on the trunk voids the batch for the members after it'
        Assert-True ($c2.Reason -match 'prefix') 'and says why'

        # A CHAIN COMMIT CARRYING MORE THAN ITS MERGE certifies nothing for its member.
        G checkout --quiet --detach $baseSha | Out-Null
        G merge --quiet --no-ff --no-commit $h1 2>&1 | Out-Null
        Set-Content -LiteralPath (Join-Path $work 'extra.txt') -Value 'smuggled' -Encoding ascii
        G add -A | Out-Null; G commit --quiet -m 'batch: #1' | Out-Null
        G push --quiet origin "HEAD:refs/heads/merge-batch/evil" | Out-Null
        G checkout --quiet main | Out-Null
        G reset --quiet --hard $baseSha | Out-Null
        G push --quiet --force origin main | Out-Null
        G fetch --quiet origin | Out-Null
        $evilOnly = @(Get-MergeBatchTips -Remote 'origin' | Where-Object { $_.Ref -like '*evil' })
        $ce = Get-MergeBatchCover -HeadSha $h1 -MainRef 'origin/main' -RepoRoot $work -Tips $evilOnly
        Assert-True (-not $ce.Covered) 'a batch commit with content beyond its merge does not cover its member'

        # THE SWEEP (#5040), against the same local origin: a batch two days old goes, a fresh one stays.
        $oldDate = ([DateTimeOffset]::UtcNow.AddDays(-2)).ToString('yyyy-MM-ddTHH:mm:ssZ')
        G checkout --quiet --detach $baseSha | Out-Null
        $env:GIT_AUTHOR_DATE = $oldDate; $env:GIT_COMMITTER_DATE = $oldDate
        G commit --quiet --allow-empty -m 'batch: #9' | Out-Null
        Remove-Item Env:GIT_AUTHOR_DATE, Env:GIT_COMMITTER_DATE -ErrorAction SilentlyContinue
        G push --quiet origin "HEAD:refs/heads/merge-batch/old" | Out-Null
        G checkout --quiet main | Out-Null
        $sweeper = Join-Path $RepoRoot 'scripts\ci\sweep-merge-batches.ps1'
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $sweeper -NoPush 2>&1 | Out-String
        Assert-True ($out -match 'merge-batch/old: older than 6h -- would be deleted' -and $out -notmatch 'merge-batch/evil: older') "the sweep with -NoPush names the spent batch and not the fresh one ($($out.Trim() -replace '\s+', ' '))"
        Assert-True (@(Get-MergeBatchTips -Remote 'origin' | Where-Object { $_.Ref -like '*/old' }).Count -eq 1) 'and -NoPush deletes nothing'
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $sweeper 2>&1 | Out-String
        Assert-True ($out -match 'merge-batch/old: older than 6h -- deleted') "the sweep deletes the spent batch ($($out.Trim() -replace '\s+', ' '))"
        $left = @(Get-MergeBatchTips -Remote 'origin' | ForEach-Object { $_.Ref })
        Assert-True (($left -notcontains 'refs/heads/merge-batch/old') -and ($left -contains 'refs/heads/merge-batch/evil')) 'the spent batch is gone from the remote and the fresh one stands'
    } catch {
        $script:fail++
        Write-Host "  [FAIL] the git scenario threw: $_" -ForegroundColor Red
    } finally {
        Set-Location $priorDir
        $env:CLAUDE_PROJECT_DIR = $priorProject
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Write-Host ''
Write-Host 'The wiring: picker, ship-pr, merge-commit certificate, CI trigger' -ForegroundColor Cyan
$ship = Get-Content -LiteralPath (Join-Path $RepoRoot 'scripts\release\ship-pr.ps1') -Raw
Assert-True ($ship -match "lib\\merge-batch-lib\.ps1") 'ship-pr loads the batch lib'
$batchAt = $ship.IndexOf('Get-ShipBatchCertificate -Pr')
$docsAt = $ship.IndexOf('$docsElig = Get-DisjointDocsVerdict')
$lapAt = $ship.IndexOf('$lap = Get-ForwardLapDecision -LapsUsed $forwardLapsUsed -MaxLaps $MaxForwardLaps -Situation $forwardSituation')
Assert-True ($batchAt -gt 0 -and $batchAt -lt $docsAt -and $docsAt -lt $lapAt) 'step 3b reads the batch certificate before the docs discount and the lap'
Assert-True ($ship -match 'batched=true') 'and an unattended run reports a batched merge to the runner'
$pick = Get-Content -LiteralPath (Join-Path $RepoRoot 'scripts\ci\pick-merge-on-green.ps1') -Raw
Assert-True ($pick -match 'ConvertTo-MergeBatchCandidateText' -and $pick -match '"batch=\$Batch"') 'the picker hands the eligible list on as batch='
$skip = Get-Content -LiteralPath (Join-Path $RepoRoot 'scripts\ci\get-merge-suite-skip.ps1') -Raw
Assert-True ($skip -match 'Get-BatchSuiteSkip' -and $skip -match 'Test-MergeBatchTreesFoldEqual') 'the merge-commit certificate accepts a batch tip whose tree this is'
$ci = Get-Content -LiteralPath (Join-Path $RepoRoot '.github\workflows\ci.yml') -Raw
Assert-True ($ci -match "(?m)^\s+branches: \[main, 'merge-batch/\*\*'\]") 'ci.yml runs on a push to merge-batch/**'
Assert-True ($ci -match "'merge-batch-lib'") 'and this suite runs on the Linux runner-path leg, where the sweep runs'
$rerunYml = Get-Content -LiteralPath (Join-Path $RepoRoot '.github\workflows\rerun-red-batch.yml') -Raw
Assert-True ($rerunYml -match 'run_attempt == 1' -and $rerunYml -match "startsWith\(github\.event\.workflow_run\.head_branch, 'merge-batch/'\)" -and $rerunYml -match "event == 'push'") 'rerun-red-batch.yml re-runs a pushed merge-batch/** run, once'
Assert-True ($rerunYml -match 'gh run rerun \$env:RUN_ID --failed' -and $rerunYml -notmatch 'actions/checkout@' -and $rerunYml -notmatch 'secrets\.') 'only its failed jobs, with no checkout and no standing secret'
$ciName = [regex]::Match($ci, '(?m)^name: (.+?)\r?$').Groups[1].Value
Assert-True ($rerunYml -match "(?m)^    workflows: \[$([regex]::Escape($ciName))\]") 'and it listens to the workflow ci.yml names itself'
$lib = Get-Content -LiteralPath (Join-Path $RepoRoot 'scripts\lib\merge-batch-lib.ps1') -Raw
Assert-True (-not ($lib -cmatch '[^\x00-\x7F]')) 'merge-batch-lib.ps1 is pure ASCII'

Write-Host ''
Write-Host "merge-batch-lib: $script:pass passed, $script:fail failed" -ForegroundColor $(if ($script:fail -eq 0) { 'Green' } else { 'Red' })
if ($script:fail -gt 0) { exit 1 }
exit 0
