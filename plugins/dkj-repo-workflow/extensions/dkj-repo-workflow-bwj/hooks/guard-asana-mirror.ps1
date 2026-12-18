<#
.SYNOPSIS
    PreToolUse hook on the Asana create-task tools: refuses a task that mirrors a GitHub issue which
    does not carry the reach label.

.DESCRIPTION
    THE RULE IS report-issue's STEP 2, AND UNTIL THIS HOOK NOTHING HELD IT (inbound #2482). "Only an
    issue carrying the reach label gets an Asana task" (#2360) was a sentence a session had to
    remember, and it was missed on the plugin version that carried it: smartwatchbanden#770, filed with
    only `documentation`, got a card -- and that card then stopped the PR fixing it from closing it on
    merge. The judgement is in scripts/lib/asana-mirror-gate.ps1; this file reads the payload, asks the
    tracker, and answers.

    WHAT IT BLOCKS: a create-task call whose tool_input cites a GitHub issue URL on a repo report-issue
    admits, where that issue's labels were READ and the reach label is not among them. Every other call
    passes, silently: a task citing no such issue is not a mirror. The two cases the rule itself leaves
    alone pass by construction -- a ticket that came FROM Asana already has its card and creates none,
    and an issue that gains the label later is mirrored after it has it.

    AND A SECOND TASK FOR AN ISSUE THAT ALREADY HAS ONE (#5280). The same read takes the issue's body, and
    where it carries an '<!-- asana-task: <gid> -->' marker the card exists, so a create whose 'Tracked on
    GitHub:' line names that issue is refused whatever its labels say. An issue the task only cites (a
    'Related:' link) is not held to it (Victor's review). Measured on dkj-marketplace#5275, December 18,
    2026: one issue was mirrored twice, twelve seconds apart, and then build-golive-block and the
    -NoResolves merge refused it.

    AND A MIRROR WITHOUT A PRIO-SCORE (#4054). Where the project's Get-AsanaPrioFieldGid names the
    board's Prio-Score field, a mirror whose custom_fields leaves that field unset is refused too --
    before the tracker is asked, because that check needs no tracker. The owner's rule (Dave, November
    13, 2026): every task report-issue creates carries a score, so its issue gets its prio-N label from
    asana-prio-label the same day. Unset, the seam requires nothing: most boards carry no such field.

    THE LABEL'S NAME is the TARGET repo's, per issue ref, not the session's (#4944): Get-RepoMirrorLabel gives a
    repo in its by-name table its fixed label ('bwj' for dkj-marketplace), else the session project's
    Get-AsanaMirrorLabel, else its Get-ReachLabel (Get-ProjectMirrorLabel, #4665), defaulting to
    'minor' -- the same read, and the same default, report-issue's own "Before you start" prescribes.

    IT FAILS OPEN, and that direction is chosen, not inherited. When gh cannot answer (absent, logged
    out, a timeout, an unparseable reply) the call passes with a warning on stderr naming what was not
    checked. The cost of a wrong card is a card somebody deletes; the cost of a guard that refuses every
    Asana write while the tracker is unreachable is the colleague-facing half of report-issue, which is
    the half its own page says must degrade to a note rather than stop. The same reasoning covers
    PowerShell failing to start, so hooks.json carries no fail-closed wrapper here -- unlike
    guard-working-copy and guard-live-theme, whose subjects cannot be undone.

    WHAT IT PRINTS is its own text plus refs the lib's regex built from GitHub's owner/name character
    classes and the label name from this repo's own config -- no free text from the payload or the
    tracker reaches stderr.

    Exit codes (PreToolUse contract): 2 = block and send stderr to Claude; 0 = allow.

    Pure ASCII (repo convention for .ps1). Tested by scripts/tests/guard-asana-mirror.tests.ps1 in the
    source repo -- change one, run the other.
#>
$ErrorActionPreference = 'Stop'

# READ STDIN ONLY WHERE THERE IS A HANDLE, the guard every hook in this tree carries (#2264): an
# unredirected [Console]::In waits for a Ctrl+Z that never comes when somebody runs this by hand.
$raw = ''
if ([Console]::IsInputRedirected) { $raw = [Console]::In.ReadToEnd() }

# THE CHEAP PRE-GATE. No issue URL in the payload means no mirror, and no lib load or gh call is spent.
# The slashes may arrive JSON-escaped ('\/'), so the pre-gate allows for that. The precise match is
# the lib's, on the DECODED tool_input. This test only has to never miss one (Victor's review, #2482).
if ($raw -notmatch 'github\.com\\?/[^\s"]{1,200}?issues\\?/[0-9]') { exit 0 }

$libPath = Join-Path $PSScriptRoot '..\scripts\lib\asana-mirror-gate.ps1'
if (-not (Test-Path -LiteralPath $libPath -PathType Leaf)) {
    [Console]::Error.WriteLine('guard-asana-mirror: asana-mirror-gate.ps1 not found beside this hook -- the reach-label gate is OFF for this call. Reinstall or update the dkj-repo-workflow-bwj plugin.')
    exit 0
}
. $libPath

# ANY UNEXPECTED THROW FROM HERE ON IS THE DELIBERATE FAIL-OPEN, NOT A CRASH. Without this an exception
# exits 1 -- non-blocking to the harness, so the call still went through -- but with a raw stack trace
# carrying local paths and none of the "not checked" warning this design relies on (#2482's review).
trap {
    [Console]::Error.WriteLine('guard-asana-mirror: an unexpected error stopped the check -- neither the reach-label gate nor the Prio-Score gate judged this call. Confirm by hand that the issue it mirrors carries the reach label and the card a score.')
    exit 0
}

$toolInput = Get-AsanaMirrorToolInputText -Raw $raw
$refs = @(Get-MirroredIssueRefs -Text $toolInput)
if ($refs.Count -eq 0) { exit 0 }

$projectDir = if ($env:CLAUDE_PROJECT_DIR) { $env:CLAUDE_PROJECT_DIR } else { (Get-Location).Path }

# --- The Prio-Score: required where the board names its field (#4054) --------------------------------
# Judged before the tracker is asked, because it needs no tracker: a mirror that leaves the field unset
# is refused whatever its labels say. A board without the field (the seam unset) requires nothing, and a
# custom_fields string that does not parse, or a config that cannot be read, takes the warned fail-open.
$prio = Get-ProjectAsanaPrioFieldGid -ProjectDir $projectDir
if ($prio.ReadFailed) {
    [Console]::Error.WriteLine('guard-asana-mirror: scripts\repo-config.ps1 could not be read -- the Prio-Score gate did NOT check this call.')
} elseif ($prio.Gid) {
    switch (Get-AsanaMirrorFieldState -ToolInputJson $toolInput -FieldGid $prio.Gid) {
        'unknown' {
            [Console]::Error.WriteLine('guard-asana-mirror: custom_fields could not be read -- the Prio-Score gate did NOT check this call. Confirm by hand that the card carries a Prio-Score.')
        }
        'missing' {
            [Console]::Error.WriteLine("BLOCKED (guard-asana-mirror): this task mirrors $(@($refs | ForEach-Object { $_.Ref }) -join ', ') and sets no Prio-Score.")
            [Console]::Error.WriteLine(@(
                '  Every task report-issue creates carries the board''s Prio-Score (report-issue step 2, #4054).',
                '  Set the custom field Get-AsanaPrioFieldGid names on this same call, from the card''s How urgent line:',
                '  blocking a sale 4, visible but not blocking 3, cosmetic 2, not customer-facing 1.'
            ) -join "`n")
            exit 2
        }
    }
}

# --- The reach label's name: the project's own answer, else the prescribed default -----------------
$reach = Get-ProjectMirrorLabel -ProjectDir $projectDir
$reachLabel = $reach.Label
if ($reach.ReadFailed) {
    [Console]::Error.WriteLine("guard-asana-mirror: scripts\repo-config.ps1 could not be read -- judging against the default reach label '$reachLabel'.")
}

# --- Ask the tracker, bounded -----------------------------------------------------------------------
function Get-IssueViewBounded {
    <# The issue's `gh issue view --json labels,body` reply, or $null when gh did not answer within the bound. #>
    param([int]$Number, [string]$Owner, [string]$Repo, [int]$TimeoutMs = 20000)
    try {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = 'gh'
        $psi.Arguments = "issue view $Number --repo $Owner/$Repo --json labels,body"
        $psi.UseShellExecute = $false
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.CreateNoWindow = $true
        $p = [System.Diagnostics.Process]::Start($psi)
        $outTask = $p.StandardOutput.ReadToEndAsync()
        $null = $p.StandardError.ReadToEndAsync()
        if (-not $p.WaitForExit($TimeoutMs)) {
            try { $p.Kill() } catch { }
            return $null
        }
        if ($p.ExitCode -ne 0) { return $null }
        return [string]$outTask.Result
    } catch {
        return $null
    }
}

# ONE BUDGET FOR ALL THE READS, under hooks.json's 30s ceiling. A per-read bound alone lets two slow
# reads outlast the ceiling, and then the harness decides rather than this file (Victor's review, #2482).
# A read the budget can no longer cover is 'unknown', which takes the warned fail-open below.
$deadline = [DateTime]::UtcNow.AddSeconds(25)
$refused = @()
$unknown = @()
$linked = @()
# Only the issue a task MIRRORS -- its 'Tracked on GitHub:' line -- is held to one task; a citation is not (#5280).
$tracked = @(Get-TrackedIssueRefs -Text $toolInput)
foreach ($r in $refs) {
    # The label is the target repo's, not the session's (#4944).
    $refLabel = Get-RepoMirrorLabel -Repo $r.Repo -SessionLabel $reachLabel
    $leftMs = [int]($deadline - [DateTime]::UtcNow).TotalMilliseconds
    $view = if ($leftMs -gt 1000) {
        Get-IssueViewBounded -Number $r.Number -Owner $r.Owner -Repo $r.Repo -TimeoutMs ([Math]::Min(20000, $leftMs))
    } else { $null }
    $labels = ConvertFrom-GhIssueLabels -Json $view
    switch (Get-AsanaMirrorVerdict -Labels $labels -ReachLabel $refLabel) {
        'refuse'  { $refused += "$($r.Ref) ('$refLabel')" }
        'unknown' { $unknown += "$($r.Ref) ('$refLabel')" }
    }
    # ALREADY MIRRORED (#5280): a body that names a task means the card exists. Only GIDs are printed.
    $markers = ConvertFrom-GhIssueTaskMarkers -Json $view
    if ($tracked -contains $r.Ref.ToLowerInvariant() -and $null -ne $markers -and $markers.Count -gt 0) {
        $shown = (@($markers) | Select-Object -First 3) -join ', '
        if ($markers.Count -gt 3) { $shown += " +$($markers.Count - 3) more" }
        $linked += "$($r.Ref) (task $shown)"
    }
}

if ($unknown.Count -gt 0) {
    [Console]::Error.WriteLine("guard-asana-mirror: could not read the labels of $($unknown -join ', ') -- the reach-label gate did NOT check them. Confirm by hand that each carries the label named beside it before this card stays on the board.")
}
if ($linked.Count -gt 0) {
    [Console]::Error.WriteLine("BLOCKED (guard-asana-mirror): $($linked -join ', ') already links an Asana task, so it gets no second one.")
    [Console]::Error.WriteLine(@(
        '  One issue has exactly one card (report-issue step 2, #5280): with two, build-golive-block refuses',
        '  the issue and asana-closed-message carries nothing into Asana at the close. Use the task the',
        '  marker names -- step 2''s writes on an existing task -- and append no second marker in step 3.',
        '  Was that task deleted? Remove its Asana: line and marker from the issue body first, then create',
        '  the task again.'
    ) -join "`n")
    exit 2
}
if ($refused.Count -eq 0) { exit 0 }

[Console]::Error.WriteLine("BLOCKED (guard-asana-mirror): $($refused -join ', ') does not carry the reach label named beside it, so it gets no Asana task.")
[Console]::Error.WriteLine(@(
    '  Only an issue carrying the reach label is mirrored to the board (report-issue step 2, #2360).',
    '  Without it the issue is tier 0 -- developer-only, GitHub-only -- and the absence of a card IS',
    '  the answer: skip steps 2 and 3 of report-issue and say so in step 4.',
    '',
    "  IF A COLLEAGUE WILL GENUINELY NOTICE THIS, the label is what was missing, not the card: add it",
    "  first (gh issue edit <n> --repo <owner>/<repo> --add-label '<the label named beside the ref>') and create the task",
    '  again. Do not add it only to get past this gate -- the label also puts the issue on the',
    '  colleague-facing backlog, and a card on a tier-0 issue blocks its own auto-close at the merge.'
) -join "`n")
exit 2
