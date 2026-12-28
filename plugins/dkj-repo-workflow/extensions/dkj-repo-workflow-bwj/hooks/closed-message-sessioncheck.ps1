<#
.SYNOPSIS
    SessionStart hook of dkj-repo-workflow-bwj: in a store repo (and in phone-factory, for asana-closed-message
    alone -- #3518), says when the asana-closed-message or the
    asana-prio-label workflow (#2945) is missing, differs from the template this plugin ships, or has no
    ASANA_PAT secret to run with -- and when scripts/repo-config.ps1 states no Get-ResolvesExemptMatchers,
    so a merge can close an Asana-linked issue before its go-live block is on it (#2959).

.DESCRIPTION
    OUTPUT WRAPPED (#4942): its hooks.json entry pipes this script's output through sessioncheck-summary.ps1,
    which keeps the text as additionalContext and adds a one-line [ERROR] count the person sees (a plain
    hook's stdout reaches the model only).

    WHY THIS EXISTS (inbound #2871, October 7, 2026). The closed and reopened messages on the Asana task
    are posted by a CI workflow the store COPIES from templates/ (adopt-dkj-repo-workflow-bwj step 1), because
    GitHub runs a workflow only from the repo's own .github/. Since #4351 only the workflow is copied: the
    script it runs is fetched from a SHA-pinned dkj-marketplace checkout. A copy is the one delivery a plugin update
    cannot make: measured in BWJ-Development/smartwatchbanden, the two files had never been copied and
    the repo had no ASANA_PAT, so from the retirement of asana-mirror (#2804) onwards neither message
    posted there, and nothing said so until a reopen went unanswered. The same gap opens again after
    every template change (#2870) for a store that does not re-copy.

    WHAT IT CHECKS, in the repos adopt-dkj-repo-workflow-bwj copies a workflow into (matched on the origin's
    repo NAME for the reason report-issue gives, the repos are not in one organisation): the two Shopify
    stores (smartwatchbanden, xoxowildhearts) take both workflows, and phone-factory takes
    asana-closed-message alone (#3518, adopted there by its owner in phone-factory#15 on October 26, 2026;
    asana-prio-label was not decided there):
      1. .github/workflows/asana-closed-message.yml exists, and, in the two stores, so does
         asana-prio-label.yml beside it (#2945), and in smartwatchbanden asana-open-section.yml (#4056),
         each reported on its own line with what its absence costs;
      2. each is identical to its template, line endings and the shared-scripts 'ref:' pin aside -- git
         may check a file out with CRLF, and the pin names the release it was placed from (#4351). Beside
         it, a .github/scripts/asana-*.ps1 copy the pre-#4351 workflow ran is reported as left behind. In a
         consumer, a copy that differs from the installed template is then held to the template AT ITS OWN
         PIN (#5137): the installed copy can be ahead of the release its folder is named for, and a copy
         matching its pinned release is exact. Measured in xoxowildhearts, December 15, 2026: the v8.14.0
         template verbatim read as drift against an install carrying #5093, and taking it would have passed
         'linked' to the v8.14.0 script, which rejects it. Read from the marketplace clone, else with one gh
         call; a template it cannot read keeps the finding;
      2b. the pin itself names no release older than this plugin's own version (#4829). Measured in
         smartwatchbanden, December 4, 2026: all three workflows still pinned v7.3.0 under plugin v8.5.0,
         so the renamed automation header never reached its closed messages. Dependabot does not move a
         'with: ref:' input, and the comparison above ignores the pin by design, so nothing said so. A
         pin naming no release ('main', a SHA without its '# vX.Y.Z') is not judged. The pin's
         definition is scripts/lib/scripts-pin-rules.ps1, shared with move-scripts-pin, which moves it;
      3. an ASANA_PAT secret is visible to the repo, as a repo secret or an organisation secret;
      4. scripts/repo-config.ps1 defines Get-ResolvesExemptMatchers (#2959) -- the seam dkj-repo-workflow's
         resolves gate reads to refuse `Closes #<n>` on an Asana-linked issue (#2120). Without it a merge
         closes such an issue before its go-live block is on it, and the closed message reaches the task
         without one: measured in xoxowildhearts (#417 / PR #422, October 13, 2026), the one store that
         had never stated it. The seam is proposed rather than placed by adopt-dkj-repo-workflow-bwj, so its
         absence was silent. A repo with no scripts/repo-config.ps1 at all is left out: there is nothing
         to read, and the other session checks already report that.
      5. no Asana-linked issue is still OPEN after the -NoResolves pull request its branch was named after
         merged (#3945). Such an issue ships with -NoResolves, so GitHub does not close it, and the hand
         close was carried by memory alone. Measured on smartwatchbanden#1126 / PR #1144, November 9,
         2026: merged and folded, and the session wrote that the issue "stays open" until the live push.
         The owner's rule is that an issue closes when its PR lands, always. Read from the last 30
         merged PRs whose body carries the -NoResolves declaration and were merged in the last 14 days,
         the issue their head branch is named after ('<prefix>/<n>-<name>'), and the open issues; an
         issue that an OPEN PR's branch is also named after is left out, because a further step is still
         changing code for it (#3059). An issue reopened after that merge is left out too (#5439): it is
         in a new round, measured in xoxowildhearts on December 28, 2026, where a rejection round's reopen
         was reported as a forgotten close. Three gh reads, plus one timeline read per issue it would
         report; any failed read leaves the finding out.
      6. no OPEN issue carries the reach label (Get-ReachLabel, default 'minor') without linking an Asana
         task (#4053). report-issue step 2 gives every such issue a card, and guard-asana-mirror holds
         only the other direction (no card without the label, #2482), so a session that filed with a
         plain `gh issue create`, or dropped step 2 when Asana was out of reach, left nothing behind to
         say so. Measured in smartwatchbanden, November 13, 2026: 34 of 35 reach-labelled issues filed
         since November 1 had no card, and the colleagues the label marks them for never saw them.
         build-backlog-page already lists these, but only when somebody runs it. An issue whose body
         names an Asana task in any form Resolve-AsanaTaskRef reads (one task or several) has a card and
         is left out. Read from finding 5's open-issue list, so it costs no gh call of its own. It also
         reads the issues closed in the last 14 days (one more gh read, #4726) and reports those on a
         second line: an issue filed and closed inside one session is never open at a session start.
         Beside it (#4230), the same issues are held to the OTHER half of the label's contract: a body
         with no 'Why <reach label>' section, as reach-reason-rules.ps1's Test-ReachReasonSection judges
         it. guard-reach-reason (#4057) refuses such a call at creation, but it fails open by design (a
         body built at run time, a body on stdin, gh slow or absent, an older install on the filing
         machine), and nothing said so afterwards. Measured in smartwatchbanden, November 17, 2026:
         #1398 and #1404 were filed with 'minor' and no section after the guard shipped, and only the
         missing card was reported. The two lines are separate, because their repairs are.
      7. every OPEN issue carries exactly one of the kind labels 'bug', 'feature' or 'research' (#4219).
         guard-kind-label (#4197) holds the rule at creation, but it fails open by design (a label built at
         run time, a template, an editor) and a checkout that has not updated carries no guard at all, so
         a kind-less issue that slipped past it was never caught afterwards. Measured in smartwatchbanden,
         November 17, 2026: #1390, #1391 and #1394 were filed with no labels the morning after the guard
         shipped, and their timelines show none added since. This turns the guard's fail-open direction
         into a delay rather than a loss. The kinds and the repos are kind-label-rules.ps1's, the
         definitions the guard itself runs, and an issue read without a labels field is left out, as in
         finding 6. Read from the same open-issue list, so it costs no gh call either.
      8. no CLOSED issue carries Get-ResultOwedLabel ('result-owed', #4267). asana-closed-message puts it on
         an issue closed as completed without a go-live block, whose closed message told the requester
         'the result message for this round follows'; the task's assignee owes that message, and the run
         log used to be the debt's only record. Measured on smartwatchbanden#1212, closed November 17,
         2026 with the GitHub close button: the requester asked a day later what went wrong.
         build-golive-block -ByHand -Post takes the label off once the message is on the task. One gh
         read beside finding 5's three; a repo without the label answers an empty list.
    In dkj-marketplace (#4665) it checks what phone-factory gets: asana-closed-message alone. Anywhere else it is silent.

    IT READS THE TREE AFTER THE TRUNK SYNC, NOT BESIDE IT (inbound #4041, November 13, 2026). This hook is
    its own SessionStart entry, so the harness runs it beside dkj-repo-workflow's sessioncheck-dispatch.ps1, whose
    trunk-sync-sessionprep fast-forwards the trunk. Measured in xoxowildhearts: this check reported the prio
    pair and Get-ResolvesExemptMatchers missing, and the same session start then fast-forwarded main by 34
    commits that brought both in. So in a repo it checks, it first waits (at most -PrepWaitSeconds) for the
    dispatcher's prep-done mark in the session cache, as dev-preview-sessionstart.ps1 does for the product
    server (#3657). No session id, no cache library in this plugin's payload, or no mark in time: it checks
    the tree as it stands, as before. Silent repos are left before the wait, so they pay nothing.

    A SECRET IT CANNOT READ IS NOT A MISSING SECRET. Listing secrets needs more than read access, and
    gh may be absent or offline. Any failed read leaves finding 3 out, rather than reporting a gap
    that may not exist.

    IT NEVER BLOCKS. Always exit 0, and silent when everything is in place, like every session check in
    this family. A finding is an [ERROR] line because that is what the family forwards to the transcript.

    Read-only: it reads up to three workflows, their templates (and, for a copy that differs, that template
    at the copy's pin), this plugin's own plugin.json, three retired script paths, scripts/repo-config.ps1 as TEXT for finding 4, the
    origin URL and (through gh) two secret NAME lists, two pull-request lists and the open issues. The one
    exception to reading the config as text is finding 6's reach label, read through asana-mirror-gate's
    Get-ProjectMirrorLabel (Get-AsanaMirrorLabel, else Get-ReachLabel, #4665) -- the definition guard-asana-mirror and asana-link-pickupcheck already run on
    the same file -- so the three hooks cannot read two names for one label.
    It prints an issue's and a PR's NUMBER, never a title or a body.

.PARAMETER RepoRootOverride
    (For tests) The repo root to check instead of CLAUDE_PROJECT_DIR or the working directory.

.PARAMETER TemplateRootOverride
    (For tests) The folder holding the workflow templates instead of ${CLAUDE_PLUGIN_ROOT}/templates, or, in
    the plugin's own source repo, instead of the tree's templates folder (#4979).

.PARAMETER RepoSlugOverride
    (For tests) 'owner/name' instead of the one read from the origin URL.

.PARAMETER SecretNamesOverride
    (For tests) The secret names visible to the repo, instead of asking gh. Pass the single value
    '<unreadable>' to stand for a read that failed.

.PARAMETER PullDataOverride
    (For tests) A JSON file standing for finding 5's three gh reads, instead of asking gh:
    { "merged": [ {number, headRefName, body, mergedAt} ], "open": [ {headRefName} ],
      "issues": [ {number, body} ], "reopened": { "<n>": ["<reopened-at>", ...] } }, 'reopened' optional
    and standing for the per-issue timeline read (#5439); a stamp that does not parse stands for a failed
    read. The path '<unreadable>' stands for a read that failed.
    That file is parsed as one object, so it never takes the live path's per-list parse; the suite
    reaches that path through a stand-in gh on PATH instead (#3996).

.PARAMETER PrepWaitSeconds
    How long to wait for the trunk sync's prep-done mark (#4041); 0 checks at once and reads no stdin.
    Default 20, the dev-preview hook's own cap, well inside this hook's 60 s timeout.

.PARAMETER SessionIdOverride
    (For tests) The session id instead of the one in the hook's stdin payload.

.PARAMETER SessionCacheRootOverride
    (For tests) The session cache folder instead of the per-user one.

.PARAMETER PluginVersionOverride
    (For tests) This plugin's version ('X.Y.Z') instead of the one in its own plugin.json (#4829).

.PARAMETER PinnedTemplateRootOverride
    (For tests) A folder whose '<template>.yml' stands for that template at whatever ref a placed copy
    pins (#5137), instead of reading it from the marketplace clone or GitHub. '<unreadable>' stands for a
    read that failed.

    Pure ASCII (repo convention for .ps1).
#>
[CmdletBinding()]
param(
    [string]$RepoRootOverride = '',
    [string]$TemplateRootOverride = '',
    [string]$RepoSlugOverride = '',
    [string[]]$SecretNamesOverride = $null,
    [string]$PullDataOverride = '',
    [ValidateRange(0, 50)][int]$PrepWaitSeconds = 20,
    [string]$SessionIdOverride = '',
    [string]$SessionCacheRootOverride = '',
    [string]$PluginVersionOverride = '',
    [string]$PinnedTemplateRootOverride = ''
)

Set-StrictMode -Version Latest

$StoreRepos = @('smartwatchbanden', 'xoxowildhearts')
# dkj-marketplace takes asana-closed-message alone since #4665 (owner, December 1, 2026): its 'bwj' issues get a card.
$ClosedMessageRepos = $StoreRepos + @('phone-factory', 'dkj-marketplace')
# asana-open-section (#4056) was asked for in smartwatchbanden alone; xoxowildhearts did not decide it.
$OpenSectionRepos = @('smartwatchbanden')
$Unreadable = '<unreadable>'
# Finding 6 also reads issues closed within this many days (#4726).
$RecentClosedDays = 14

function Get-OriginSlug {
    param([string]$Root)
    # Captured whole, never piped into Select-Object -First: that stops the pipeline, which can end git
    # before it exits and leave a non-zero $LASTEXITCODE beside a good URL. Measured in this hook's own
    # suite, where the store went unrecognised on one run in two.
    $out = @(& git -C $Root remote get-url origin 2>$null)
    if ($LASTEXITCODE -ne 0 -or $out.Count -lt 1) { return '' }
    $url = [string]$out[0]
    $m = [regex]::Match([string]$url, 'github\.com[:/]([A-Za-z0-9-]+)/([A-Za-z0-9._-]+?)(\.git)?/?$')
    if (-not $m.Success) { return '' }
    return "$($m.Groups[1].Value)/$($m.Groups[2].Value)"
}

function Get-VisibleSecretNames {
    <# Repo secrets plus the organisation secrets shared with the repo, or $null when either read fails. #>
    param([string]$Slug)
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { return $null }
    $names = @()
    foreach ($path in @("repos/$Slug/actions/secrets", "repos/$Slug/actions/organization-secrets")) {
        $out = & gh api $path --jq '.secrets[].name' 2>$null
        if ($LASTEXITCODE -ne 0) { return $null }
        $names += @($out | Where-Object { $_ })
    }
    return , $names
}

function Get-NormalizedText {
    param([string]$Path)
    return ([System.IO.File]::ReadAllText($Path) -replace "`r`n", "`n")
}

function Get-RunningPluginVersion {
    <# This plugin's own version from its manifest, as a [version], or $null where it cannot be read (#4829). #>
    param([string]$Override)
    try {
        $raw = if ($Override) { $Override }
               else { ([System.IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\.claude-plugin\plugin.json')) | ConvertFrom-Json).version }
        $m = [regex]::Match([string]$raw, '^\s*(\d+\.\d+\.\d+)\s*$')
        if ($m.Success) { return [version]$m.Groups[1].Value }
    } catch { }
    return $null
}

function Get-TemplateAtPin {
    <#
        A template's text at the ref a placed copy pins, LF line endings, or $null where it cannot be read
        (#5137). The local marketplace clone first, which costs no network but is often shallow, then the
        GitHub contents API. The ref is a 40-hex SHA or a 'vX.Y.Z' tag (Get-ScriptsPinRef), so it is never
        an option or a path.
    #>
    param([string]$Ref, [string]$Template, [string]$Override)
    if ($Override) {
        if ($Override -eq $Unreadable) { return $null }
        $file = Join-Path $Override $Template
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { return $null }
        return (Get-NormalizedText $file)
    }
    if ($Ref -notmatch '^(?:[0-9a-f]{40}|v\d+\.\d+\.\d+)$' -or $Template -notmatch '^[a-z-]+\.yml$') { return $null }
    $path = "plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/templates/$Template"
    $userHome = if ($env:USERPROFILE) { $env:USERPROFILE } else { $HOME }
    $clone = Join-Path $userHome '.claude\plugins\marketplaces\dkj-marketplace'
    if (Test-Path -LiteralPath (Join-Path $clone '.git')) {
        $out = @(& git -C $clone show "$($Ref):$path" 2>$null)
        if ($LASTEXITCODE -eq 0 -and $out.Count -gt 0) { return (($out -join "`n") + "`n") }
    }
    if (Get-Command gh -ErrorAction SilentlyContinue) {
        $out = @(& gh api -H 'Accept: application/vnd.github.raw+json' "repos/DKJ-Solutions/dkj-marketplace/contents/$($path)?ref=$Ref" 2>$null)
        if ($LASTEXITCODE -eq 0 -and $out.Count -gt 0) { return (($out -join "`n") + "`n") }
    }
    return $null
}

function Wait-TrunkSyncPrep {
    <#
        Waits until dkj-repo-workflow's dispatcher marks its prep steps (the trunk fast-forward) done for this
        session, or -Seconds pass (#4041). Advisory, like the mark itself: a missing lib, an unreadable
        payload or no mark in time ends the wait, never the check.
    #>
    param([int]$Seconds, [string]$SessionId, [string]$CacheRoot)
    if ($Seconds -le 0) { return }
    try {
        . (Join-Path $PSScriptRoot '..\scripts\lib\session-cache-lib.ps1')
        if (-not $SessionId) { $SessionId = Get-HookSessionId }
        if (-not $SessionId) { return }
        $until = (Get-Date).AddSeconds($Seconds)
        while (-not (Test-SessionPrepDone -SessionId $SessionId -Root $CacheRoot)) {
            if ((Get-Date) -ge $until) { return }
            Start-Sleep -Milliseconds 250
        }
    } catch { }
}

function Get-PullData {
    <#
        Findings 5-8's five reads as @{ merged; open; issues; owed; recent }, or $null when any of them
        fails. An override file without 'owed' (written before #4267) reads as no owed issues, and one
        without 'recent' (#4726) as no recently closed issues.
    #>
    param([string]$Slug, [string]$Override)
    if ($Override) {
        if ($Override -eq $Unreadable) { return $null }
        $fixture = [System.IO.File]::ReadAllText($Override) | ConvertFrom-Json
        if (-not ($fixture.PSObject.Properties.Name -contains 'owed')) { $fixture | Add-Member -NotePropertyName owed -NotePropertyValue @() }
        if (-not ($fixture.PSObject.Properties.Name -contains 'recent')) { $fixture | Add-Member -NotePropertyName recent -NotePropertyValue @() }
        # And one without 'reopened' (#5439) as no issue ever reopened -- present either way, so a fixture
        # never sends Get-LastReopenedAt to gh.
        if (-not ($fixture.PSObject.Properties.Name -contains 'reopened')) { $fixture | Add-Member -NotePropertyName reopened -NotePropertyValue ([pscustomobject]@{}) }
        return $fixture
    }
    $since = (Get-Date).ToUniversalTime().AddDays(-$RecentClosedDays).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { return $null }
    $reads = [ordered]@{
        merged = @('pr', 'list', '--repo', $Slug, '--state', 'merged', '--limit', '30', '--json', 'number,headRefName,body,mergedAt')
        open   = @('pr', 'list', '--repo', $Slug, '--state', 'open', '--limit', '100', '--json', 'headRefName')
        issues = @('issue', 'list', '--repo', $Slug, '--state', 'open', '--limit', '300', '--json', 'number,body,labels')
        # Finding 8 (#4267). A label the repo does not have yet answers an empty list with exit 0.
        owed   = @('issue', 'list', '--repo', $Slug, '--state', 'closed', '--label', 'result-owed', '--limit', '50', '--json', 'number')
        # Finding 6 over recently closed issues (#4726): one filed and closed inside a session is never seen open.
        # The range form, not 'closed:>=': a '>' is a redirection to cmd.exe wherever gh is a .cmd shim.
        recent = @('issue', 'list', '--repo', $Slug, '--state', 'closed', '--search', "closed:$since..*", '--limit', '100', '--json', 'number,body,labels')
    }
    $data = @{}
    foreach ($k in $reads.Keys) {
        $a = $reads[$k]
        $out = & gh @a 2>$null
        if ($LASTEXITCODE -ne 0) { return $null }
        # Into a variable FIRST, then wrapped (#3996). Windows PowerShell 5.1's ConvertFrom-Json emits a
        # JSON array as ONE Object[] rather than enumerating it, so @(... | ConvertFrom-Json) is a
        # one-element array holding the whole list: $i.number then member-enumerates every number and
        # the [int] cast throws, on every session start in a store. Assigned first, @() unrolls it.
        $parsed = ($out -join "`n") | ConvertFrom-Json
        $data[$k] = @($parsed)
    }
    return [pscustomobject]$data
}

function Get-OpenAfterMergeFindings {
    <#
        Pure (#3945): the Asana-linked issues still open after the -NoResolves PR named for them merged,
        as @{ Issue; Pull; MergedAt }. -Now and -Days bound the window, so a finding ages out rather than
        repeating forever on an issue somebody deliberately keeps.
    #>
    param($Data, [datetime]$Now, [int]$Days = 14)
    $branchIssue = { param($ref) if ([string]$ref -match '^[^/]+/(\d{1,9})-') { [int]$Matches[1] } else { 0 } }
    $stillBuilding = @{}
    foreach ($p in @($Data.open)) { if ($p) { $n = & $branchIssue $p.headRefName; if ($n) { $stillBuilding[$n] = $true } } }
    $openLinked = @{}
    foreach ($i in @($Data.issues)) {
        if ($i -and (Resolve-AsanaTaskRef -IssueBody ([string]$i.body)).Gid) { $openLinked[[int]$i.number] = $true }
    }
    $found = @{}
    foreach ($p in @($Data.merged)) {
        if (-not $p -or [string]$p.body -notmatch '<!--\s*resolves:\s*none\s*-->') { continue }
        $merged = [datetime]::MinValue
        if (-not [datetime]::TryParse([string]$p.mergedAt, [Globalization.CultureInfo]::InvariantCulture,
                [Globalization.DateTimeStyles]::AdjustToUniversal, [ref]$merged)) { continue }
        if ($merged -lt $Now.ToUniversalTime().AddDays(-$Days)) { continue }
        $n = & $branchIssue $p.headRefName
        if (-not $n -or -not $openLinked.ContainsKey($n) -or $stillBuilding.ContainsKey($n) -or $found.ContainsKey($n)) { continue }
        $found[$n] = [pscustomobject]@{ Issue = $n; Pull = [int]$p.number; MergedAt = $merged }
    }
    return @($found.Values | Sort-Object Issue)
}

function Get-LastReopenedAt {
    <#
        Finding 5's reopen read (#5439): the issue's latest 'reopened' event as a UTC [datetime],
        [datetime]::MinValue when it was never reopened, or $null when the read failed. Read only for the
        few issues finding 5 would report, so it costs one gh call per candidate and none on a quiet start.
        Where $Data carries 'reopened' (the -PullDataOverride fixture) it answers from that map, keyed by
        issue number, and never calls gh.
    #>
    param([string]$Slug, [int]$Issue, $Data)
    $stamps = @()
    if ($Data.PSObject.Properties.Name -contains 'reopened') {
        # The indexer, not .Properties.Name: under strict mode that enumeration throws on a map with no entries.
        $entry = if ($Data.reopened) { $Data.reopened.PSObject.Properties[[string]$Issue] } else { $null }
        if ($entry) { $stamps = @($entry.Value) }
    } else {
        if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { return $null }
        # '.[]' alone, one event per line, and the filter in PowerShell: a jq filter needs '|' and '"', and
        # Windows PowerShell 5.1 drops an embedded '"' from a native argument while a gh.cmd shim reads '|' as
        # a pipe -- either way the read would fail on every start and silence the finding.
        $a = @('api', "repos/$Slug/issues/$Issue/events", '--paginate', '--jq', '.[]')
        $out = & gh @a 2>$null
        if ($LASTEXITCODE -ne 0) { return $null }
        try {
            $stamps = @($out | Where-Object { "$_".Trim() } | ForEach-Object { $_ | ConvertFrom-Json } |
                Where-Object { [string]$_.event -eq 'reopened' } | ForEach-Object { [string]$_.created_at })
        } catch { return $null }
    }
    $last = [datetime]::MinValue
    foreach ($s in $stamps) {
        $t = [datetime]::MinValue
        if (-not [datetime]::TryParse(([string]$s).Trim(), [Globalization.CultureInfo]::InvariantCulture,
                [Globalization.DateTimeStyles]::AdjustToUniversal, [ref]$t)) { return $null }
        if ($t -gt $last) { $last = $t }
    }
    return $last
}

function Get-IssueLabelNames {
    <# An issue's label names, trimmed; $null when the issue was read without a labels field (#4053, #4219). #>
    param($Issue)
    $prop = $Issue.PSObject.Properties['labels']
    if (-not $prop -or $null -eq $prop.Value) { return $null }
    return , @(@($prop.Value) | ForEach-Object { if ($_ -is [string]) { $_ } elseif ($_) { [string]$_.name } } |
        Where-Object { $_ } | ForEach-Object { $_.Trim() })
}

function Format-IssueNumbers {
    <# '#a, #b' for the first fifteen numbers, and ' and N more' for the rest. #>
    param([int[]]$Numbers)
    $shown = @($Numbers | Select-Object -First 15 | ForEach-Object { "#$_" })
    $more = if ($Numbers.Count -gt $shown.Count) { " and $($Numbers.Count - $shown.Count) more" } else { '' }
    return "$($shown -join ', ')$more"
}

function Get-KindLabelFindings {
    <#
        Pure (#4219): the open issues carrying none of -Kinds (None) and more than one (Several), each as
        ascending numbers, the labels matched case-insensitively. An issue read without a labels field is
        never a finding: its labels are unknown, not absent.
    #>
    param($Issues, [string[]]$Kinds)
    $none = @(); $several = @()
    foreach ($i in @($Issues)) {
        if (-not $i) { continue }
        $names = Get-IssueLabelNames -Issue $i
        if ($null -eq $names) { continue }
        $count = @($Kinds | Where-Object { $k = $_; @($names | Where-Object { $_ -ieq $k }).Count }).Count
        if ($count -eq 0) { $none += [int]$i.number } elseif ($count -gt 1) { $several += [int]$i.number }
    }
    return [pscustomobject]@{ None = @($none | Sort-Object); Several = @($several | Sort-Object) }
}

function Get-ReachWithoutCardFindings {
    <#
        Pure (#4053): the numbers of the issues it is handed (open, or recently closed, #4726) that carry
        -ReachLabel and name no Asana task at all, ascending. An issue read without a labels field carries
        no label, so it is never a finding.
    #>
    param($Issues, [string]$ReachLabel)
    $found = @()
    foreach ($i in @($Issues)) {
        if (-not $i) { continue }
        $names = Get-IssueLabelNames -Issue $i
        if ($null -eq $names) { continue }
        if (-not (@($names | Where-Object { $_ -ieq $ReachLabel }).Count)) { continue }
        if ((Resolve-AsanaTaskRef -IssueBody ([string]$i.body)).Source -ne 'none') { continue }
        $found += [int]$i.number
    }
    return @($found | Sort-Object)
}

function Get-ReachWithoutReasonFindings {
    <#
        Pure (#4230): the numbers of the open issues that carry -ReachLabel and whose body has no
        'Why <reach label>' section, ascending -- the section judged by reach-reason-rules.ps1's
        Test-ReachReasonSection, the definition guard-reach-reason itself runs. An issue read without a
        labels field carries no label, so it is never a finding.
    #>
    param($Issues, [string]$ReachLabel)
    $found = @()
    foreach ($i in @($Issues)) {
        if (-not $i) { continue }
        $names = Get-IssueLabelNames -Issue $i
        if ($null -eq $names) { continue }
        if (-not (@($names | Where-Object { $_ -ieq $ReachLabel }).Count)) { continue }
        if (Test-ReachReasonSection -Body ([string]$i.body) -ReachLabel $ReachLabel) { continue }
        $found += [int]$i.number
    }
    return @($found | Sort-Object)
}

try {
    $root = if ($RepoRootOverride) { $RepoRootOverride }
            elseif ($env:CLAUDE_PROJECT_DIR) { $env:CLAUDE_PROJECT_DIR }
            else { (Get-Location).Path }
    # In the plugin's own source repo the tree's templates are the truth (#4979): the installed copy is the
    # last release, so a template fixed since then would read as drift, and the remedy would revert the fix.
    $treeTemplates = Join-Path $root 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\templates'
    $isSourceRepo = Test-Path -LiteralPath $treeTemplates -PathType Container
    $templates = if ($TemplateRootOverride) { $TemplateRootOverride }
                 elseif ($isSourceRepo) { $treeTemplates }
                 elseif ($env:CLAUDE_PLUGIN_ROOT) { Join-Path $env:CLAUDE_PLUGIN_ROOT 'templates' }
                 else { Join-Path $PSScriptRoot '..\templates' }

    $slug = if ($RepoSlugOverride) { $RepoSlugOverride } else { Get-OriginSlug -Root $root }
    if (-not $slug) { exit 0 }
    $name = ($slug -split '/')[-1].ToLowerInvariant()
    if ($ClosedMessageRepos -notcontains $name) { exit 0 }

    Wait-TrunkSyncPrep -Seconds $PrepWaitSeconds -SessionId $SessionIdOverride -CacheRoot $SessionCacheRootOverride

    $remedy = "Run the 'adopt-dkj-repo-workflow-bwj' skill"
    # The pin's one definition, shared with move-scripts-pin (#4829).
    . (Join-Path $PSScriptRoot '..\scripts\lib\scripts-pin-rules.ps1')
    $running = Get-RunningPluginVersion -Override $PluginVersionOverride
    $behind = @()
    # One group per workflow, so a finding names the files of ONE workflow and says what that workflow's
    # absence costs (#2945 added the second). Repos is the workflow's reach (#3518).
    $groups = @(@(
        @{ Name = 'asana-closed-message'; Repos = $ClosedMessageRepos
           Effect = 'closing or reopening an issue posts nothing on its Asana task'
           StaleEffect = 'the Asana task gets an outdated closed, on-hold or reopened message'
           Pairs = @(
               @{ Repo = '.github/workflows/asana-closed-message.yml'; Template = 'asana-closed-message.yml' })
           Retired = '.github/scripts/asana-closed-message.ps1' },
        @{ Name = 'asana-prio-label'; Repos = $StoreRepos
           Effect = "an issue's prio label is never set from its Asana task's Prio-Score"
           StaleEffect = "an issue's prio label may be set from its Asana task's Prio-Score by outdated rules"
           Pairs = @(
               @{ Repo = '.github/workflows/asana-prio-label.yml'; Template = 'asana-prio-label.yml' })
           Retired = '.github/scripts/asana-prio-label.ps1' },
        @{ Name = 'asana-open-section'; Repos = $OpenSectionRepos
           Effect = "an open issue's Asana card dragged back before the Filed section is never put back"
           StaleEffect = "an open issue's Asana card may be moved by outdated rules"
           Pairs = @(
               @{ Repo = '.github/workflows/asana-open-section.yml'; Template = 'asana-open-section.yml' })
           Retired = '.github/scripts/asana-open-section.ps1' }
    ) | Where-Object { $_.Repos -contains $name })
    foreach ($g in $groups) {
        $missing = @()
        $stale = @()
        foreach ($p in $g.Pairs) {
            $repoFile = Join-Path $root $p.Repo
            $templateFile = Join-Path $templates $p.Template
            if (-not (Test-Path -LiteralPath $repoFile -PathType Leaf)) { $missing += $p.Repo; continue }
            # A template missing from the plugin install is that install's problem, not this repo's: no
            # comparison, and no line blaming the store for it.
            if (-not (Test-Path -LiteralPath $templateFile -PathType Leaf)) { continue }
            # The pin line is the store's own (#4351): the template cannot know which release it was placed from.
            $placed = Get-NormalizedText $repoFile
            $differs = (Get-PinNeutralText $placed) -cne (Get-PinNeutralText (Get-NormalizedText $templateFile))
            # In a consumer the installed template can be ahead of the release whose number it carries, and a
            # placed copy runs the scripts of the release it PINS (#5137). So a copy that matches the template at
            # its own pin is not stale: taking the installed one would hand that release's script an input it
            # does not know. A pin older than the plugin is finding 2b's, and moving it brings the drift back
            # here against the new pin. The source repo keeps its tree's templates (#4979).
            if ($differs -and -not $isSourceRepo) {
                $pinRef = Get-ScriptsPinRef -Text $placed
                if ($pinRef) {
                    $atPin = Get-TemplateAtPin -Ref $pinRef -Template $p.Template -Override $PinnedTemplateRootOverride
                    if ($null -ne $atPin -and (Get-PinNeutralText $placed) -ceq (Get-PinNeutralText $atPin)) { $differs = $false }
                }
            }
            if ($differs) { $stale += $p.Repo }
            # FINDING 2b (#4829): the pin itself. Nothing else moves it, so a pin older than this plugin means
            # the store's CI still runs the scripts of that older release. A pin naming no release is not judged.
            $pinned = Get-ScriptsPinVersion -Text $placed
            if ($running -and $pinned -and $pinned -lt $running) { $behind += "$($p.Repo) (v$pinned)" }
        }

        # The script the workflow used to run from the store's own tree (#4351). A placed workflow fetches it
        # from the plugin's source repo instead, so a copy left behind is run by nothing -- or, beside a
        # workflow not yet migrated, it is the outdated copy that workflow still runs.
        if (Test-Path -LiteralPath (Join-Path $root $g.Retired) -PathType Leaf) {
            Write-Host ("[ERROR] dkj-repo-workflow-bwj: $slug still has $($g.Retired), a copy the $($g.Name) workflow " +
                "no longer runs -- it fetches the script from a pinned dkj-marketplace checkout. " +
                "$remedy (step 1 replaces the workflow and removes the copy).")
        }

        if ($missing.Count -gt 0) {
            Write-Host ("[ERROR] dkj-repo-workflow-bwj: $slug has no $($missing -join ' and '), so $($g.Effect). " +
                "$remedy (step 1 places the workflow).")
        }
        if ($stale.Count -gt 0) {
            Write-Host ("[ERROR] dkj-repo-workflow-bwj: $($stale -join ' and ') in $slug differs from the template " +
                "this plugin version ships, so $($g.StaleEffect). " +
                "$remedy (step 1 diffs an existing copy against the template, and taking the difference is " +
                "the maintainer's call).")
        }
    }
    if ($behind.Count -gt 0) {
        Write-Host ("[ERROR] dkj-repo-workflow-bwj: $slug pins the shared Asana scripts to an older release than this " +
            "plugin (v$running): $($behind -join ', '). Its CI still runs that release's scripts, so a fix or a " +
            "changed colleague-facing message since then has not reached it, and Dependabot does not move a " +
            "'with: ref:' pin. Run /update-plugins on the trunk, which moves it and ships the PR itself (#4941); " +
            "by hand, run this plugin's scripts/task/move-scripts-pin.ps1 on a branch, which moves the ref: " +
            "line to v$running (documented in step 1 of /adopt-dkj-repo-workflow-bwj).")
    }

    $secrets = if ($null -ne $SecretNamesOverride) { , @($SecretNamesOverride) } else { Get-VisibleSecretNames -Slug $slug }
    $readable = ($null -ne $secrets) -and -not (@($secrets) -contains $Unreadable)
    if ($readable -and -not (@($secrets) -contains 'ASANA_PAT')) {
        $cost = 'the asana-closed-message workflow cannot post on the Asana task'
        if (@($groups | ForEach-Object { $_.Name }) -contains 'asana-prio-label') { $cost += ' and asana-prio-label cannot read its score' }
        if (@($groups | ForEach-Object { $_.Name }) -contains 'asana-open-section') { $cost += ', and asana-open-section cannot move a card' }
        Write-Host ("[ERROR] dkj-repo-workflow-bwj: $slug has no ASANA_PAT secret, so $cost. The repo's maintainer " +
            "sets it -- see step 3 of the 'adopt-dkj-repo-workflow-bwj' skill.")
    }

    # FINDING 4 (#2959): read as text and matched on a definition at the start of a line, so a '#'-commented
    # function does not count as stated and nothing in the store's config is executed by this hook. A scope
    # prefix (global:) counts; a longer name (Get-ResolvesExemptMatchers-Old) does not. A definition inside a
    # <# #> block still reads as stated -- a missed reminder, never a false alarm, and the gate is open-pr's.
    $configFile = Join-Path $root 'scripts\repo-config.ps1'
    if (Test-Path -LiteralPath $configFile -PathType Leaf) {
        if ((Get-NormalizedText $configFile) -notmatch '(?m)^[ \t]*function[ \t]+(?:[a-z]+:)?Get-ResolvesExemptMatchers(?![\w-])') {
            Write-Host ("[ERROR] dkj-repo-workflow-bwj: $slug states no Get-ResolvesExemptMatchers in " +
                "scripts/repo-config.ps1, so open-pr lets a pull request close an Asana-linked issue: the merge " +
                "closes it before its go-live block is on it, and the closed message reaches the task without " +
                "one. $remedy (step 2 proposes the two matchers).")
        }
    }

    # FINDING 5 (#3945): an issue closes when its PR lands, always -- "open until live" is not a state, and
    # going live is told afterwards by notify-live. Loaded here, inside the try, so a lib that fails to
    # load is this check's error line rather than a session-start crash.
    . (Join-Path $PSScriptRoot '..\scripts\lib\asana-task-lib.ps1')
    $pullData = Get-PullData -Slug $slug -Override $PullDataOverride
    if ($null -ne $pullData) {
        foreach ($f in @(Get-OpenAfterMergeFindings -Data $pullData -Now (Get-Date))) {
            # REOPENED AFTER THE MERGE IS A NEW ROUND, NOT A FORGOTTEN CLOSE (#5439): measured in a store, an issue
            # reopened for a rejection round a week after its -NoResolves PR merged was reported as 'close it'
            # with the auto-repair tail, and following it would have told the requester their rejected work was
            # in review again. An unread timeline leaves the finding out too: an auto-repair closes an issue, so it
            # fires only on a state that was read.
            $reopened = Get-LastReopenedAt -Slug $slug -Issue $f.Issue -Data $pullData
            if ($null -eq $reopened -or $reopened -gt $f.MergedAt) { continue }
            Write-Host ("[ERROR] dkj-repo-workflow-bwj: $slug#$($f.Issue) links an Asana task and is still open, though " +
                "PR #$($f.Pull), shipped with -NoResolves, merged on $($f.MergedAt.ToString('yyyy-MM-dd')). An issue " +
                "closes when its PR lands -- 'open until live' is not a state. Post its go-live block if it has " +
                "none (the 'golive-block' skill), then close it as completed; notify-live tells the task once it " +
                "is live. Only another PR that still changes code for it keeps it open. (auto-repair)")
        }

        # FINDING 6 (#4053): the label -> card direction. A config that cannot be read leaves it out, since
        # the label's name is then unknown and a default would blame issues under the wrong name.
        . (Join-Path $PSScriptRoot '..\scripts\lib\asana-mirror-gate.ps1')
        $reach = Get-ProjectMirrorLabel -ProjectDir $root
        if (-not $reach.ReadFailed) {
            $bare = @(Get-ReachWithoutCardFindings -Issues $pullData.issues -ReachLabel $reach.Label)
            if ($bare.Count -gt 0) {
                Write-Host ("[ERROR] dkj-repo-workflow-bwj: $slug has $($bare.Count) open issue(s) carrying the reach label " +
                    "'$($reach.Label)' with no Asana task linked: $(Format-IssueNumbers $bare). The label means a colleague " +
                    "follows the issue on the board, and none of these has a card there. Run the 'report-issue' skill's " +
                    "steps 2-3 for each, or take the label off where it was wrong. (auto-repair)")
            }
            $bareClosed = @(Get-ReachWithoutCardFindings -Issues $pullData.recent -ReachLabel $reach.Label)
            if ($bareClosed.Count -gt 0) {
                Write-Host ("[ERROR] dkj-repo-workflow-bwj: $slug has $($bareClosed.Count) issue(s) closed in the last $RecentClosedDays days " +
                    "that carried the reach label '$($reach.Label)' with no Asana task linked: $(Format-IssueNumbers $bareClosed). " +
                    "Closed before any session start saw them open (#4726), so the colleague who follows the label never got " +
                    "a card. Run the 'report-issue' skill's steps 2-3 for each, or take the label off where it was wrong. (auto-repair)")
            }

            # FINDING 6b (#4230): the label -> reason direction, after the fact. guard-reach-reason (#4057)
            # judges the call as it is made and fails open by design; this catches what slipped past it.
            . (Join-Path $PSScriptRoot '..\scripts\lib\reach-reason-rules.ps1')
            $unreasoned = @(Get-ReachWithoutReasonFindings -Issues $pullData.issues -ReachLabel $reach.Label)
            if ($unreasoned.Count -gt 0) {
                Write-Host ("[ERROR] dkj-repo-workflow-bwj: $slug has $($unreasoned.Count) open issue(s) carrying the reach " +
                    "label '$($reach.Label)' with no '## Why $($reach.Label)' section in the body: " +
                    "$(Format-IssueNumbers $unreasoned). The section says why management or the commissioner would " +
                    "notice, so the label can be checked afterwards. Add it to each body ('report-issue' step 1), or " +
                    "take the label off where it was wrong. (auto-repair)")
            }
        }

        # FINDING 7 (#4219): the kind label, after the fact. Its kinds and repos are guard-kind-label's own.
        . (Join-Path $PSScriptRoot '..\scripts\lib\kind-label-rules.ps1')
        if ($script:KindLabelRepos -contains $name) {
            $kinds = Get-KindLabelFindings -Issues $pullData.issues -Kinds $script:KindLabels
            $kindList = "'" + ($script:KindLabels -join "', '") + "'"
            if ($kinds.None.Count -gt 0) {
                Write-Host ("[ERROR] dkj-repo-workflow-bwj: $slug has $($kinds.None.Count) open issue(s) carrying none of the " +
                    "kind labels $($kindList): $(Format-IssueNumbers $kinds.None). Every issue carries exactly one; " +
                    "add it with 'gh issue edit <n> --add-label <kind>'. (auto-repair)")
            }
            if ($kinds.Several.Count -gt 0) {
                Write-Host ("[ERROR] dkj-repo-workflow-bwj: $slug has $($kinds.Several.Count) open issue(s) carrying more than " +
                    "one of the kind labels $($kindList): $(Format-IssueNumbers $kinds.Several). Every issue carries " +
                    "exactly one; take the others off with 'gh issue edit <n> --remove-label <kind>'. (auto-repair)")
            }
        }

        # FINDING 8 (#4267): a result message the requester was promised and never got. asana-closed-message
        # labels a completed close without a block, and the run log used to be the debt's only record
        # (smartwatchbanden#1212, closed November 17, 2026: the requester asked a day later).
        $owedLabel = Get-ResultOwedLabel
        $owed = @(@($pullData.owed) | Where-Object { $null -ne $_ -and $_.PSObject.Properties.Name -contains 'number' } |
            ForEach-Object { [int]$_.number } | Sort-Object -Unique)
        if ($owed.Count -gt 0) {
            Write-Host ("[ERROR] dkj-repo-workflow-bwj: $slug has $($owed.Count) closed issue(s) labelled '$owedLabel': " +
                "$(Format-IssueNumbers $owed). Each closed without a go-live block, so the Asana task was told 'the result " +
                "message for this round follows', and the task's assignee still owes it. Write it on the task, then " +
                "record it with the 'golive-block' skill's -ByHand -Story <gid> -Post, which takes the label off.")
        }
    }
} catch {
    $safe = (((($_.Exception.Message) -replace '\s+', ' ') -replace '\p{C}', '') -replace '\[', '(') -replace '\]', ')'
    Write-Host ('closed-message-sessioncheck skipped due to an error: ' + $safe.Trim())
}
exit 0
