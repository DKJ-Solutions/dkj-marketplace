<#
.SYNOPSIS
    A stopwatch for pull requests (issue #4792): times each recently merged pull request from GitHub's own
    data and reports where its minutes went -- CI, forward laps, waiting in line, green to merge. Read-only.

.DESCRIPTION
    WHY IT EXISTS. The Stopwatch times a session, and splits a ship-pr call into its steps, but a pull
    request the merge-on-green sweep finishes after its session ended is invisible to it. A scratch
    measurement over 20 merged PRs found that the wait for that sweep cost as much as CI itself (#4791),
    which no session-side instrument could have shown. This reads the same story off GitHub instead, so it
    covers every PR however it was merged, and it needs only `gh` -- it works in a private repo as well.

    WHAT IT READS, per merged pull request: the PR (opened, merged), its commits (which head merged the
    trunk in: a forward lap), and the runs of the CI workflow on each head (pushed = the run's created_at,
    done = its updated_at once completed). The split itself is Get-PrStopwatchTimeline in
    measure-prs-lib.ps1, where every minute goes to exactly one phase.

    WHAT IT REFUSES TO DO. It writes nothing and reaches no verdict. A PR whose data does not read is
    reported as skipped with the reason, never silently left out of the totals.

    COST. One gh call for the PR list and two per PR (its commits, its branch's runs), so -Limit 20 is 41
    calls. A re-run CI round keeps its original created_at, so it reads as one long round; the clamp to the
    merge bounds it.

    Pure ASCII (repo convention for .ps1).

.PARAMETER Limit
    How many of the most recently merged pull requests to time. Default 20.

.PARAMETER Repo
    owner/name. Defaults to the repo's Get-RepoName seam, else gh's own resolution of the checkout.

.PARAMETER Workflow
    The name of the CI workflow whose runs count as a CI round. Default 'CI'. A head with no run of that
    name counts no round.

.PARAMETER Json
    Emit the timelines and totals as JSON on stdout instead of the report.

.PARAMETER RepoRoot
    The checkout whose scripts/repo-config.ps1 is read for the seams. Defaults to CLAUDE_PROJECT_DIR, else
    the git root of the working directory.
#>
[CmdletBinding()]
param(
    [int]$Limit = 20,
    [string]$Repo,
    [string]$Workflow = 'CI',
    [switch]$Json,
    [string]$RepoRoot
)
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot '..\lib\native-capture-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\repo-root-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\command-probe-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\measure-prs-lib.ps1')

if (-not $RepoRoot) {
    # DUAL-CONTEXT: the plugin mirror runs from the plugin cache, so in a session the repo is
    # CLAUDE_PROJECT_DIR rather than wherever the process stands.
    if ($env:CLAUDE_PROJECT_DIR) { $RepoRoot = $env:CLAUDE_PROJECT_DIR }
    else { $RepoRoot = (Get-GitTopLevelPath).Path }
    if (-not $RepoRoot) { throw 'Not in a git repository - pass -RepoRoot.' }
}
$RepoRoot = (Resolve-Path -LiteralPath $RepoRoot).Path

$guardLib = Join-Path $PSScriptRoot '..\lib\source-repo-guard-lib.ps1'
if (Test-Path -LiteralPath $guardLib -PathType Leaf) { . $guardLib; Assert-OwnCopy -ScriptPath $PSCommandPath }

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { throw 'The gh CLI is required - install it and run gh auth login.' }

# The seams, read defensively: a repo without them still measures, on gh's resolution and 'main'.
$trunk = 'main'
$configPath = Join-Path $RepoRoot 'scripts\repo-config.ps1'
if (Test-Path -LiteralPath $configPath -PathType Leaf) {
    try { . $configPath } catch { Write-Verbose "repo-config.ps1 did not load: $($_.Exception.Message)" }
    if (-not $Repo -and (Test-FunctionDefined 'Get-RepoName')) { try { $Repo = Get-RepoName } catch { $Repo = '' } }
    if (Test-FunctionDefined 'Get-TrunkBranchName') { try { $t = Get-TrunkBranchName; if ($t) { $trunk = $t } } catch { Write-Verbose 'Get-TrunkBranchName did not answer; using main.' } }
}

# A PR title is free text anybody can write on a public tracker, so control characters (a terminal escape
# sequence among them) are stripped before it is printed or put in the JSON.
function Remove-PrStopwatchControlChars([string]$Text) { return ($Text -replace '[\x00-\x08\x0B-\x1F\x7F]', '') }

function Invoke-PrStopwatchGh {
    param([string[]]$GhArgs)
    Push-Location -LiteralPath $RepoRoot
    try { $res = Invoke-NativeCapture -FilePath 'gh' -Arguments $GhArgs -DiscardStderr -Utf8 -TimeoutSeconds 120 }
    finally { Pop-Location }
    if ($res.TimedOut) { throw "gh $($GhArgs[0]) timed out" }
    # Asked BEFORE the number is read (#2081): an unmeasured exit is not a failure of gh, and says so.
    if (-not (Test-NativeExitMeasured $res) -or $res.ExitCode -ne 0) { throw "gh $($GhArgs[0]) failed ($(Get-NativeExitLabel $res))" }
    $text = (@($res.Output) -join "`n").Trim()
    if (-not $text) { return $null }
    # Windows PowerShell 5.1 emits a JSON array as ONE Object[] down the pipeline; enumerate it here so a
    # caller's @(...) gets the elements, not a single array-valued item.
    $parsed = $text | ConvertFrom-Json
    $parsed | ForEach-Object { $_ }
}

# -Repo goes into API paths, so it is held to the owner/name shape: a '/..' or a '?' would redirect the call.
if ($Repo -and $Repo -notmatch '^[\w.-]+/[\w.-]+$') { throw "-Repo '$Repo' is not of the form owner/name." }
$repoArgs = @(); if ($Repo) { $repoArgs = @('--repo', $Repo) }
$prs = @(@(Invoke-PrStopwatchGh -GhArgs (@('pr', 'list', '--state', 'merged', '--limit', "$Limit", '--json', 'number,title,createdAt,mergedAt,headRefName') + $repoArgs)) | Where-Object { $_ })
# gh lists merged PRs newest-CREATED first; the report reads most-recently-MERGED first, so re-sort.
$prs = @($prs | Sort-Object { [datetime]$_.mergedAt } -Descending)
if (-not $Repo) {
    $view = Invoke-PrStopwatchGh -GhArgs @('repo', 'view', '--json', 'nameWithOwner')
    $Repo = $view.nameWithOwner
}

$timelines = New-Object System.Collections.Generic.List[object]
$skipped = New-Object System.Collections.Generic.List[object]
foreach ($pr in $prs) {
    try {
        # TWO CALLS PER PR, NOT ONE PER COMMIT: the commits (for which head merged the trunk in) and the
        # branch's pull_request runs once, matched by head_sha. Both read one page of 100, which holds every
        # PR this workflow ships; a PR past that loses its oldest commits or runs, not its newest.
        $commits = @(@(Invoke-PrStopwatchGh -GhArgs @('api', "repos/$Repo/pulls/$($pr.number)/commits?per_page=100")) | Where-Object { $_ })
        $message = @{}
        foreach ($c in $commits) { $message[$c.sha] = $c.commit.message }
        $branch = [uri]::EscapeDataString("$($pr.headRefName)")
        $runs = Invoke-PrStopwatchGh -GhArgs @('api', "repos/$Repo/actions/runs?branch=$branch&event=pull_request&per_page=100")
        $rounds = foreach ($run in @($runs.workflow_runs)) {
            if (-not $run -or $run.name -ne $Workflow -or $run.status -ne 'completed' -or $run.conclusion -notin @('success', 'failure')) { continue }
            if (-not $message.ContainsKey($run.head_sha)) { continue }   # a run on a head this PR no longer carries
            [pscustomobject]@{
                Sha        = $run.head_sha
                Pushed     = $run.created_at
                Done       = $run.updated_at
                Conclusion = $run.conclusion
                IsLap      = (Test-PrTrunkMergeMessage -Message $message[$run.head_sha] -Trunk $trunk)
            }
        }
        $tl = Get-PrStopwatchTimeline -Created $pr.createdAt -Merged $pr.mergedAt -Rounds @($rounds)
        $tl | Add-Member -NotePropertyName Number -NotePropertyValue $pr.number
        $tl | Add-Member -NotePropertyName Branch -NotePropertyValue (Remove-PrStopwatchControlChars $pr.headRefName)
        $tl | Add-Member -NotePropertyName Title -NotePropertyValue (Remove-PrStopwatchControlChars $pr.title)
        $tl | Add-Member -NotePropertyName MergedAt -NotePropertyValue $pr.mergedAt
        $timelines.Add($tl)
    } catch {
        $skipped.Add([pscustomobject]@{ Number = $pr.number; Reason = $_.Exception.Message })
    }
}
$totals = @(Get-PrStopwatchTotals -Timelines $timelines.ToArray())

if ($Json) {
    # One date format on both PowerShells: 5.1 would write a DateTime as "\/Date(...)\/", 7 as ISO.
    foreach ($t in $timelines) {
        $t.Segments = @($t.Segments | ForEach-Object {
                [pscustomobject]@{ Phase = $_.Phase; Start = $_.Start.ToString('o'); End = $_.End.ToString('o'); Minutes = $_.Minutes }
            })
    }
    [pscustomobject]@{
        Repo      = $Repo
        Workflow  = $Workflow
        Timelines = $timelines.ToArray()
        Totals    = $totals
        Skipped   = $skipped.ToArray()
    } | ConvertTo-Json -Depth 6
    exit 0
}

# Invariant formatting: every figure here is meant to be quoted, and a comma decimal would not paste back.
$inv = [Globalization.CultureInfo]::InvariantCulture
function Format-PrMin([double]$m) { return $m.ToString('0.0', $inv) }

Write-Host "measure-prs: $($timelines.Count) merged PR(s) of $Repo, CI workflow '$Workflow', minutes" -ForegroundColor Cyan
Write-Host ''
$head = '{0,-7} {1,-36} {2,7} {3,6} {4,5} {5,7} {6,7} {7,7} {8,6}' -f 'PR', 'branch', 'total', 'CI', '#laps', 'fwdlap', 'wait', 'green', 'other'
Write-Host $head
foreach ($t in $timelines) {
    $b = "$($t.Branch)"; if ($b.Length -gt 36) { $b = $b.Substring(0, 35) + '~' }
    Write-Host ('{0,-7} {1,-36} {2,7} {3,6} {4,5} {5,7} {6,7} {7,7} {8,6}' -f "#$($t.Number)", $b, (Format-PrMin $t.Total), (Format-PrMin $t.CI), $t.Laps, (Format-PrMin $t.ForwardLap), (Format-PrMin $t.WaitInLine), (Format-PrMin $t.GreenToMerge), (Format-PrMin $t.Other))
}
Write-Host ''
Write-Host 'Where the minutes went (all PRs together):' -ForegroundColor Cyan
foreach ($row in $totals) {
    $bar = '#' * [int][math]::Round(40 * $row.Share)
    Write-Host ('  {0,-13} {1,8} min {2,6}%  {3}' -f $row.Phase, (Format-PrMin $row.Minutes), ($row.Share * 100).ToString('0.0', $inv), $bar)
}
if ($skipped.Count) {
    Write-Host ''
    Write-Host "Skipped $($skipped.Count) PR(s), their data did not read:" -ForegroundColor Yellow
    foreach ($s in $skipped) { Write-Host "  #$($s.Number) -- $($s.Reason)" }
}
exit 0
