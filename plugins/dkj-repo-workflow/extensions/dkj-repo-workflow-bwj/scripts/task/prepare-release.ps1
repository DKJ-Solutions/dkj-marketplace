<#
.SYNOPSIS
    Stage a store release DAYS ahead of release day, so the day itself is push -> verify -> cut. It
    reads, it reports, and it prints the release-day runbook. It never pushes, cuts, tags, or writes
    the authorisation marker.

.DESCRIPTION
    INBOUND #2509 (from BWJ-Development/smartwatchbanden, September 26, 2026). The chain had tools for
    the MOMENT of release -- live-preflight, the push, cut-release, theme-lifecycle, golive-block -- and
    nothing for "release is on Monday, get me ready now". Answering that on the Friday meant reading
    five lens sections and running the diff by hand, which is the manual sequence coming round a second
    time.

    EIGHT STEPS, EACH A READ:

      1 trunk        on the trunk, clean, level with origin, no branch document left beside the
                     changelog, and the head's check runs green.
      2 scope        every pending entry, the bump the fold's tally names, the version that makes, and
                     whether a minor owes the hand-written audience note.
      3 scores       pending entries whose score is worth a second look (advisory; see the lib).
      4 push list    the range's theme files, by the SAME rules live-preflight uses -- live-push-rules.ps1,
                     mirrored into this plugin -- sync-owned files held back, new files marked. Where
                     Get-ShopifyAppRoot names the store's Shopify app, its changed files too (#3174),
                     which only the app deploy the runbook prints takes live.
      5 early drift  the repo's own drift check over that list, as an array, so a third-party edit is
                     found on Friday and can get a sync/ branch. It runs again, for real, on the day.
      6 obligations  the "once this is live" sentences in the entries' prose, as one checklist.
      7 open work    open pull requests, so what rides along is decided before the weekend.
      8 runbook      the day's sequence with every derived fact filled in; -OutFile also writes it.

    THE GIT-CONNECTED MODE (#2998, #3012). Where Get-ShopifyLiveDeployBranch names a branch -- the seam
    live-preflight reads -- the live theme deploys from that branch, and the day is a promotion PR rather
    than a push. Step 4 still lists the range's theme files, as what goes live with the promotion. Step 5
    replaces the CLI drift check with the back-flow check: the deploy branch against the trunk, by
    Get-LivePromotionStep, so live edits the trunk lacks are found on the Friday and the back-flow PR lands
    first. Step 8's runbook prints the promotion PR where it printed the push.

    ------------------------------------------------------------------------------------------------
    THE BOUNDARIES live-preflight STATES HOLD HERE UNCHANGED, and for the same reasons.

    1. NOTHING HERE WRITES TO THE STORE. No push, no publish, no duplicate, no delete. The live guard is
       a PreToolUse hook reading a COMMAND STRING and cannot see inside a script, so a store write in
       here would be a write nothing guards. The early drift read calls the repo's own drift check,
       which pulls FROM live into a local folder; it is skipped with -SkipDrift.

    2. NOTHING HERE WRITES THE AUTHORISATION MARKER, OR READS IT. The runbook's push command is composed
       by Format-LivePushCommand, which cannot produce one, and the text names the marker's job and never
       the marker.

    3. NOTHING HERE WRITES TO GIT. No commit, no branch, no tag. The one file it can write is -OutFile,
       where the caller names it.
    ------------------------------------------------------------------------------------------------

    A REPORT, SO ITS EXIT CODE IS A SUMMARY RATHER THAN A GATE: 0 where nothing needs attention, 1 where
    something does. A step that could not measure is a 'skip' and is named, never counted as a pass.

    Pure ASCII (repo convention for .ps1).

.PARAMETER Store
    Store domain, overriding Get-ShopifyThemeEstateStore -- the seam live-preflight reads.

.PARAMETER SinceTag
    Derive the push list from this tag instead of the highest vX.Y.Z one.

.PARAMETER DriftCheckPath
    The repo's drift check, relative to the root. Default Get-ShopifyDriftCheckPath, then
    'scripts/theme/live-snapshot.ps1' -- the same default live-preflight uses -- and where that file is
    absent too, the repo's 'scripts/task/sync-main.ps1', whose -Only is the same contract (#4149).

.PARAMETER SkipDrift
    Do not run the early drift read. For a run with no Shopify CLI at hand, or a second run the same day.

.PARAMETER ReleaseDay
    The weekday releases are cut on. Monday, BWJ's cadence -- the same default golive-block uses.

.PARAMETER ObligationPattern
    Regular expressions that mark a go-live obligation in an entry's prose, REPLACING the English
    defaults. For a store whose entries are written in another language.

.PARAMETER OutFile
    Also write the runbook to this path (UTF-8, no BOM). Name a gitignored file, or the branch document.

.PARAMETER RootOverride
    The repo root, when this is not run from inside the checkout -- and the fixture root for a suite.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/prepare-release.ps1"

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/prepare-release.ps1" -SkipDrift -OutFile .release-runbook.md
#>
[CmdletBinding()]
param(
    [string]$Store = '',
    [string]$SinceTag = '',
    [string]$DriftCheckPath = '',
    [switch]$SkipDrift,
    [System.DayOfWeek]$ReleaseDay = [System.DayOfWeek]::Monday,
    [string[]]$ObligationPattern = @(),
    [string]$OutFile = '',
    [string]$RootOverride = ''
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# Captured before the repo's own config is dot-sourced below: repo-config.ps1 is the consumer's, and it
# may bind any name it likes -- the guard build-golive-block.ps1 keeps for the same reason.
$StoreArg = $Store; $SinceTagArg = $SinceTag; $DriftArg = $DriftCheckPath; $SkipDriftArg = [bool]$SkipDrift
$ReleaseDayArg = $ReleaseDay; $PatternArg = @($ObligationPattern); $OutFileArg = $OutFile; $RootArg = $RootOverride

. (Join-Path $PSScriptRoot '..\lib\repo-root-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\live-push-rules.ps1')
. (Join-Path $PSScriptRoot '..\lib\git-porcelain-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\ref-print-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\golive-block-rules.ps1')
. (Join-Path $PSScriptRoot '..\lib\prepare-release-rules.ps1')
# The Shopify CLI wrapper, for the theme count (#4157); a registered mirror (shopify-cli-lib-bwj).
. (Join-Path $PSScriptRoot '..\lib\shopify-cli-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\native-command-lib.ps1')
# The app's npm-install check (#5343); its names are all Get-/Test-GoLive*, none bound by the libs above.
. (Join-Path $PSScriptRoot '..\lib\go-live-rules.ps1')

$repoRoot = Resolve-BwjRepoRoot -Override $RootArg
# gh resolves its repo from the CURRENT directory, so a run started elsewhere -- or through -RootOverride
# -- would otherwise read another repo's pull requests. Measured on the first fixture run.
Set-Location -LiteralPath $repoRoot

# A repo that publishes plugins is this script's SOURCE, not a store -- the one-file test live-preflight
# and push-preview make for the same distinction.
if (-not $RootArg -and (Test-Path -LiteralPath (Join-Path $repoRoot '.claude-plugin\marketplace.json') -PathType Leaf)) {
    Write-Host 'REFUSED: this repo publishes plugins, so it is this script''s source rather than a store.' -ForegroundColor Red
    Write-Host 'There is no theme and no release day here to prepare. Nothing was read or written.'
    exit 1
}

# THE SEAMS, AT SCRIPT SCOPE -- the #2339 lesson build-golive-block.ps1 records: a config dot-sourced
# inside a scriptblock loses every function it defined when that scope ends. StrictMode is off for the
# read only, because repo-config.ps1 is written on the assumption that it is.
# THE EXCEPTION'S TYPE, NEVER ITS MESSAGE, in this warning and the two below (#2509): a message is text the
# consumer's own file wrote, and it would reach session context verbatim.
# THE DOT-SOURCE ITSELF IS PINNED BY A FIXTURE RUN (#2565): the #2509 edit that introduced the comment above
# replaced this line instead of the warning in it, and every seam then read its default without a sound.
$configPath = Join-Path $repoRoot 'scripts\repo-config.ps1'
if (Test-Path -LiteralPath $configPath -PathType Leaf) {
    Set-StrictMode -Off
    $resolvedRoot = $repoRoot
    try { . $configPath } catch { Write-Warning "scripts/repo-config.ps1 threw $($_.Exception.GetType().Name) while being read -- dot-source it directly to see the error." }
    Set-StrictMode -Version Latest
    $repoRoot = $resolvedRoot
}

function Get-Seam {
    <# The answer of an optional seam function, or $Default where the repo has not defined it. The same
       inline probe build-golive-block.ps1 writes: Get-Command on a MISS pays a full PATH scan. #>
    param([Parameter(Mandatory = $true)][string]$Name, $Default = '')
    if (@($ExecutionContext.InvokeCommand.GetCommands($Name, 'Function', $false)).Count -eq 0) { return $Default }
    try { return (& $Name) } catch { Write-Warning "$Name threw $($_.Exception.GetType().Name) -- call it directly to see the error."; return $Default }
}

function Invoke-Git {
    <# git with core.quotePath forced on, so a path above 0x7F crosses the pipe as ASCII and is decoded
       here (Convert-GitQuotedPath) rather than by the console code page -- the class
       .claude/rules/script-encoding.md measured in sync-main. #>
    param([Parameter(Mandatory = $true)][string[]]$Arguments)
    $a = @('-C', $repoRoot, '-c', 'core.quotePath=true') + $Arguments
    return Invoke-Native -Compact { & git @a }
}

$store = ([string]$StoreArg).Trim()
if (-not $store) { $store = ([string](Get-Seam 'Get-ShopifyThemeEstateStore')).Trim() }
if ($store -match 'VUL-IN') { $store = '' }
$liveId = ([string](Get-Seam 'Get-ShopifyLiveThemeId')).Trim()
if ($liveId -notmatch '^\d+$') { $liveId = '' }
$trunk = ([string](Get-Seam 'Get-TrunkBranchName' 'main')).Trim(); if (-not $trunk) { $trunk = 'main' }
$syncPrefix = ([string](Get-Seam 'Get-ShopifySyncBranchPrefix' 'sync/')).Trim(); if (-not $syncPrefix) { $syncPrefix = 'sync/' }
$changelogRel = ([string](Get-Seam 'Get-ChangelogPath' 'CHANGELOG.md')).Trim(); if (-not $changelogRel) { $changelogRel = 'CHANGELOG.md' }
$audience = Get-Seam 'Get-ReleaseAudienceTier' $null
# THE GIT-CONNECTED MODE (#2998, #3012): the seam live-preflight reads, with its VUL-IN guard.
$deployBranch = ([string](Get-Seam 'Get-ShopifyLiveDeployBranch')).Trim()
if ($deployBranch -match 'VUL-IN') { $deployBranch = '' }
$connected = [bool]$deployBranch
# THE APP ROOT (#3174), the seam live-preflight reads: the folder of a Shopify app the store also ships.
$appRoot = ([string](Get-Seam 'Get-ShopifyAppRoot')).Trim()
if ($appRoot -match 'VUL-IN') { $appRoot = '' }

# COUNTED FROM YESTERDAY, so a run ON the release day names today. Get-NextReleaseDate is strictly-after
# on purpose -- work closing on a Monday ships the NEXT Monday -- but a release being prepared that
# morning is this one, and naming next week would put the wrong date on the runbook.
$releaseDate = Format-GoLiveDate -Date (Get-NextReleaseDate -From (Get-Date).AddDays(-1) -ReleaseDay $ReleaseDayArg)

Write-Host "== prepare-release -- $(if ($store) { $store } else { '(no store domain)' }) -- release day $releaseDate ==" -ForegroundColor Cyan
Write-Host '   it reads and reports. It never pushes, cuts, tags, or writes the authorisation marker.'
if ($connected) {
    Write-Host "   Git-connected: the live theme deploys from '$(ConvertTo-ConsoleStrippedText -Text $deployBranch)', so the day is a promotion PR, not a push."
}
Write-Host ''

$steps = @()
function Add-Step {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][ValidateSet('ready', 'attention', 'skip')][string]$State,
        [Parameter(Mandatory = $true)][string]$Detail
    )
    $script:steps += [pscustomobject]@{ Name = $Name; State = $State; Detail = $Detail }
    $colour = switch ($State) { 'ready' { 'Green' } 'attention' { 'Red' } default { 'Yellow' } }
    $label  = switch ($State) { 'ready' { 'READY    ' } 'attention' { 'ATTENTION' } default { 'SKIPPED  ' } }
    Write-Host "  $label $Detail" -ForegroundColor $colour
}

# === 1/8 -- the trunk ==============================================================================
Write-Host '[1/8] trunk -- clean, level with origin, nothing unfolded, checks green' -ForegroundColor Cyan

$branch = @((Invoke-Git @('rev-parse', '--abbrev-ref', 'HEAD')).Lines) | Select-Object -First 1
$problems = @()
if ("$branch" -ne $trunk) { $problems += "on '$branch', not on the trunk '$trunk'" }
$dirty = @((Invoke-Git @('status', '--porcelain')).Lines)
if ($dirty.Count -gt 0) {
    # LINE ENDINGS ARE NAMED APART (#4143): a file committed with CRLF under 'eol=lf' reads as modified on
    # every checkout and `git checkout --` cannot clean it, so 'uncommitted' points at a remedy that fails.
    $split = if (Get-Command Get-GitEolOnlySplit -ErrorAction SilentlyContinue) { Get-GitEolOnlySplit -RepoRoot $repoRoot } else { $null }
    if ($split -and $split.Known -and $split.EolOnly.Count -gt 0) {
        $problems += "EOL-ONLY: $($split.EolOnly.Count) file(s) committed with CRLF despite eol=lf ($(@($split.EolOnly) -join ', ')) -- a checkout cannot clean them; renormalize on a branch: git add --renormalize $(@($split.EolOnly) -join ' ')"
        if ($split.Other.Count -gt 0) { $problems += "$($split.Other.Count) uncommitted change(s)" }
    } else {
        $problems += "$($dirty.Count) uncommitted change(s)"
    }
}
$fetch = Invoke-Git @('fetch', 'origin', $trunk)
$counts = Invoke-Git @('rev-list', '--left-right', '--count', "origin/$trunk...$trunk")
$countLine = @($counts.Lines) | Select-Object -First 1
if ($counts.Code -eq 0 -and "$countLine" -match '^(\d+)\s+(\d+)$') {
    $behind = [int]$Matches[1]; $ahead = [int]$Matches[2]
    if ($behind -ne 0 -or $ahead -ne 0) { $problems += "'$trunk' is $behind behind and $ahead ahead of origin/$trunk" }
} else {
    $problems += "could not compare '$trunk' with origin/$trunk"
}
if ($fetch.Code -ne 0) { $problems += "the fetch of origin/$trunk failed, so 'level' is judged against the last fetch" }

# A BRANCH DOCUMENT LEFT BESIDE THE CHANGELOG is a merge whose fold never ran: its entry is not in the
# changelog, so it would be missing from this release's scope and from the cut. Only the changelog's own
# folder is read, and only its direct children -- a release archive beside it is not a branch document.
$changelogFull = Join-Path $repoRoot ($changelogRel -replace '/', '\')
$changelogDir = Split-Path -Parent $changelogFull
if ($changelogDir -and (Test-Path -LiteralPath $changelogDir -PathType Container) -and ($changelogDir -ne $repoRoot)) {
    $strays = @(Get-ChildItem -LiteralPath $changelogDir -Filter '*.md' -File |
        Where-Object { $_.FullName -ne $changelogFull -and $_.Name -notmatch '^(?i)(README|SYNC-LOG)\.md$' })
    if ($strays.Count -gt 0) { $problems += "unfolded branch document(s) beside the changelog: $(@($strays | ForEach-Object { $_.Name }) -join ', ')" }
}

# THE HEAD'S CHECK RUNS. The required check is a branch-protection fact this script cannot read without
# admin rights, so it reads every check run on the head and asks for all of them to have succeeded.
$repoName = ([string](Get-Seam 'Get-RepoName')).Trim()
if (-not $repoName) { $repoName = @((Invoke-Native -Compact { gh repo view --json nameWithOwner -q .nameWithOwner }).Lines) | Select-Object -First 1 }
$headSha = @((Invoke-Git @('rev-parse', 'HEAD')).Lines) | Select-Object -First 1
$checkNote = ''
if (-not $repoName -or -not $headSha) {
    $checkNote = 'check runs not read (no repo name or no head)'
} else {
    # THE JQ FILTER CARRIES NO DOUBLE QUOTE, DELIBERATELY (inbound #3144). Windows PowerShell 5.1 strips an
    # embedded '"' from a native argument, so '(.conclusion // "")' reached gh split into three arguments and
    # every run on 5.1 read as "gh missing". @tsv already renders a null conclusion as an empty field.
    $runs = Invoke-Native -Compact { gh api "repos/$repoName/commits/$headSha/check-runs" --jq '.check_runs[] | [.name, .status, .conclusion] | @tsv' }
    if ($runs.Code -eq -1) {
        $checkNote = 'check runs could not be read (gh is not installed, or not on PATH)'
    } elseif ($runs.Code -ne 0) {
        $checkNote = "check runs could not be read (gh exited $($runs.Code) -- logged out, offline, or refused; run 'gh api repos/$repoName/commits/$headSha/check-runs' to see why)"
    } elseif ($runs.Lines.Count -eq 0) {
        $problems += 'the head carries no check runs at all -- nothing has proved this trunk'
    } else {
        $bad = @($runs.Lines | Where-Object { $f = $_ -split "`t"; -not ($f.Count -ge 3 -and $f[1] -eq 'completed' -and $f[2] -in @('success', 'skipped', 'neutral')) })
        if ($bad.Count -gt 0) { $problems += "check run(s) not green on the head: $(@($bad | ForEach-Object { ($_ -split "`t")[0] }) -join ', ')" }
    }
}

if ($problems.Count -gt 0) {
    Add-Step -Name 'trunk' -State 'attention' -Detail ($problems -join '; ')
} else {
    Add-Step -Name 'trunk' -State 'ready' -Detail "on '$trunk', clean, level with origin, nothing unfolded$(if ($checkNote) { "; $checkNote" } else { ', every check run green' })."
}

# === 2/8 -- the release scope ======================================================================
Write-Host ''
Write-Host '[2/8] scope -- what is pending, and the version it makes' -ForegroundColor Cyan

$entries = @()
$bump = $null
$sinceTag = ([string]$SinceTagArg).Trim()
if (-not $sinceTag) { $sinceTag = Get-HighestReleaseTag -Tags (Invoke-Git @('tag', '--list')).Lines }
# The same seam cut-release reads to draft the audience note as solved tasks (Get-ReleaseNoteTaskLink, #2586).
$taskForm = $null -ne (Get-Seam 'Get-ReleaseNoteTaskLink' -Default $null)
$targetVersion = ''
if (-not (Test-Path -LiteralPath $changelogFull -PathType Leaf)) {
    Add-Step -Name 'scope' -State 'skip' -Detail "no changelog at '$changelogRel', so nothing pending could be read."
} else {
    $changelogText = [System.IO.File]::ReadAllText($changelogFull)
    $entries = @(Get-PendingChangelogEntries -Changelog $changelogText)
    $bump = Get-PendingBumpFromTally -Changelog $changelogText
    foreach ($e in $entries) { Write-Host "    $(ConvertTo-ConsoleStrippedText -Text $e.Branch)" -ForegroundColor DarkGray }
    if ($sinceTag -and $bump) { $targetVersion = Step-SemVer -Current ($sinceTag -replace '^v', '') -Bump $bump }
    if ($entries.Count -eq 0) {
        Add-Step -Name 'scope' -State 'attention' -Detail "nothing is pending in '$changelogRel' -- there is no release to prepare."
    } elseif (-not $bump) {
        Add-Step -Name 'scope' -State 'attention' -Detail "$($entries.Count) pending entr(y/ies), and the pending tally could not be read -- so the bump is unknown. The fold writes that tally; run it."
    } else {
        # A TASK-FORM REPO IS NOT ASKED TO WRITE ITS NOTE AHEAD (#4156): there cut-release drafts the audience note itself,
        # from the live-push record, and a note written before the day would list work before anyone knows it went live.
        $owed = if ($bump -ne 'minor') { '' } elseif ($taskForm) { ' A minor owes the audience note, and in this repo the cut drafts it from the live-push record -- review it after the cut.' } else { ' A minor owes the hand-written audience note -- draft it before the day.' }
        Add-Step -Name 'scope' -State 'ready' -Detail "$($entries.Count) pending entr(y/ies): a $bump$(if ($targetVersion) { ", $sinceTag -> v$targetVersion" }).$owed"
    }
}

# === 3/8 -- the scores =============================================================================
Write-Host ''
Write-Host '[3/8] scores -- entries worth a second look before the cut' -ForegroundColor Cyan

if ($entries.Count -eq 0) {
    Add-Step -Name 'scores' -State 'skip' -Detail 'no pending entries to read.'
} elseif ("$audience" -ne '1') {
    Add-Step -Name 'scores' -State 'skip' -Detail "the check applies at audience tier 1 and this repo answers '$audience' -- see Get-EntryScoreNotes."
} else {
    $notes = @(Get-EntryScoreNotes -Entries $entries -AudienceTier $audience)
    foreach ($n in $notes) { Write-Host "    $(ConvertTo-ConsoleStrippedText -Text $n.Branch): $(ConvertTo-ConsoleStrippedText -Text $n.Note)" -ForegroundColor Yellow }
    if ($notes.Count -gt 0) { Add-Step -Name 'scores' -State 'attention' -Detail "$($notes.Count) entr(y/ies) to confirm -- advisory; the cut's tier gate decides." }
    else { Add-Step -Name 'scores' -State 'ready' -Detail 'no score looks out of place.' }
}

# === 4/8 -- the push list ==========================================================================
Write-Host ''
Write-Host '[4/8] push list -- derived by the rules live-preflight uses' -ForegroundColor Cyan

$pushFiles = @()
$appFiles = @()
if (-not $sinceTag) {
    Add-Step -Name 'push list' -State 'attention' -Detail 'no vX.Y.Z tag, so there is no previous release to diff against. Pass -SinceTag.'
} else {
    # --no-renames IN EVERY READ, as live-preflight reads it (#2566): a renamed theme file's old path is
    # still on live, and only a split rename lists it -- as a deletion -- and its new path as NEW.
    $range = Invoke-Git @('diff', '--no-renames', '--name-only', "$sinceTag..HEAD")
    $deletedRead = Invoke-Git @('diff', '--no-renames', '--name-only', '--diff-filter=D', "$sinceTag..HEAD")
    if ($range.Code -ne 0) {
        Add-Step -Name 'push list' -State 'attention' -Detail "could not diff $sinceTag..HEAD -- is the tag fetched? Try 'git fetch --tags'."
    } elseif ($deletedRead.Code -ne 0) {
        Add-Step -Name 'push list' -State 'attention' -Detail "could not read the deletions in $sinceTag..HEAD, so a deleted file could not be told from a changed one."
    } else {
        $changed = @($range.Lines | ForEach-Object { Convert-GitQuotedPath -Path $_ })
        $deleted = @($deletedRead.Lines | ForEach-Object { Convert-GitQuotedPath -Path $_ })
        $added = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
        foreach ($p in (Invoke-Git @('diff', '--no-renames', '--name-only', '--diff-filter=A', "$sinceTag..HEAD")).Lines) { [void]$added.Add(((Convert-GitQuotedPath -Path $p) -replace '\\', '/')) }

        # SYNC PROVENANCE, by the two lib rules live-preflight calls -- so a file held back on Friday is
        # the file held back on Monday. Heads on the trunk's first-parent line only (#2912).
        $syncCommits = @()
        foreach ($h in @(Get-SyncMergeCommits -SyncPrefix $syncPrefix -LogLines (Invoke-Git @('log', '--first-parent', '--no-renames', '--format=%H%x09%P%x09%s', "$sinceTag..HEAD")).Lines)) {
            if ($h.IsMerge) { $syncCommits += @((Invoke-Git @('rev-list', "$($h.FirstParent)..$($h.Sha)")).Lines) }
            else            { $syncCommits += $h.Sha }
        }
        $syncOwned = @()
        if ($syncCommits.Count -gt 0) {
            $walk = Invoke-Git @('log', '--no-renames', '--format=COMMIT%x09%H', '--name-only', "$sinceTag..HEAD")
            $syncOwned = @(Get-SyncOwnedPaths -WalkLines @($walk.Lines | ForEach-Object { Convert-GitQuotedPath -Path $_ }) -SyncCommits $syncCommits)
        }

        $rows = @(Get-LivePushRows -ChangedPaths $changed -SyncOwnedPaths $syncOwned -DeletedPaths $deleted)
        $pushFiles = @($rows | Where-Object { $_.Push } | ForEach-Object { $_.Path })
        $stillOnLive = @($rows | Where-Object { $_.Kind -eq 'deleted' })
        Write-Host "  $sinceTag..HEAD changed $($changed.Count) file(s)."
        foreach ($r in @($rows | Where-Object { $_.Push })) {
            $new = if ($added.Contains(($r.Path -replace '\\', '/'))) { '  (NEW on the theme)' } else { '' }
            Write-Host "    push  $(ConvertTo-ConsoleStrippedText -Text $r.Path)$new" -ForegroundColor Green
        }
        foreach ($g in @($rows | Where-Object { -not $_.Push } | Group-Object -Property Kind)) {
            Write-Host "    held  $($g.Count) file(s): $($g.Group[0].Reason)" -ForegroundColor DarkGray
        }
        # THE APP'S FILES (#3174), by the lib rule live-preflight lists them with. Held above with the rest
        # that no theme carries, and named here because the app deploy takes them live.
        $appFiles = @(Get-ShopifyAppDeployPaths -ChangedPaths $changed -AppRoot $appRoot)
        foreach ($p in $appFiles) { Write-Host "    app   $(ConvertTo-ConsoleStrippedText -Text $p)" -ForegroundColor Cyan }
        if ($appRoot) {
            if (-not (Test-ShopifyAppRoot -AppRoot $appRoot)) {
                Add-Step -Name 'app deploy' -State 'attention' -Detail "Get-ShopifyAppRoot answers '$(ConvertTo-ConsoleStrippedText -Text $appRoot)', which is not a relative path of letters, digits, '.', '_', '/' and '-' without a '..' segment, so no app deploy can be printed. live-preflight refuses it on the day."
            } elseif ($appFiles.Count -gt 0) {
                Add-Step -Name 'app deploy' -State 'ready' -Detail "$($appFiles.Count) file(s) under '$appRoot/' changed -- no theme push carries them, so the runbook prints the app deploy for a person to run."
                # go-live refuses a missing or stale npm install BEFORE the promotion (#5343), so it is found days ahead.
                $install = Get-GoLiveAppInstallState -AppDir (Join-Path $repoRoot $appRoot) -AppRoot $appRoot
                if (-not $install.Ok) {
                    Add-Step -Name 'app dependencies' -State 'attention' -Detail "BLOCKER: $($install.Message) go-live refuses before the promotion until it is fixed on the machine that runs the day."
                }
            } else {
                Add-Step -Name 'app deploy' -State 'ready' -Detail "nothing under '$appRoot/' changed, so there is no app deploy to make."
            }
        }
        $newCount = @($pushFiles | Where-Object { $added.Contains(($_ -replace '\\', '/')) }).Count
        # A PATH THAT IS NOT PASTE-SAFE STOPS THE RUNBOOK COMPOSING A COMMAND AROUND IT (see
        # Format-ReleaseRunbook), and it is named here so the reason is not only in the runbook.
        $unsafe = @($pushFiles | Where-Object { -not (Test-PathPasteSafe -Path $_) })
        # DELETIONS ARE THEIR OWN DECISION, found days ahead so the day does not have to make it (#2566).
        # They ARE carriable: an --only push of a path missing from the checkout removes it from live
        # (#2641), and live-preflight prints that as its own, separately named deletion command.
        # CONNECTED, THE PROMOTION CARRIES THE WHOLE TREE (#3012): deletions go live with the merge, and no
        # theme path is printed in the promotion command -- only the verification pull still names them.
        if ($connected) {
            if ($stillOnLive.Count -gt 0) {
                Add-Step -Name 'deletions' -State 'attention' -Detail "$($stillOnLive.Count) theme file(s) are deleted on the trunk and are still on live. The promotion merge removes them from the deploy branch, and so from live -- decide before the day that it should."
            }
            if ($unsafe.Count -gt 0) {
                Add-Step -Name 'push list' -State 'attention' -Detail "$($unsafe.Count) of $($pushFiles.Count) theme path(s) cannot be pasted safely into a command line, so the runbook composes no verification pull. Read them: $(@($unsafe | ForEach-Object { ConvertTo-ConsoleStrippedText -Text $_ }) -join ', ')"
            } elseif ($pushFiles.Count -eq 0) {
                Add-Step -Name 'push list' -State 'ready' -Detail "nothing in $sinceTag..HEAD is a theme file to go live$(if ($stillOnLive.Count -gt 0) { ' beside the deletions' }) -- step 5 measures whether the deploy branch still differs from the trunk."
            } else {
                Add-Step -Name 'push list' -State 'ready' -Detail "$($pushFiles.Count) theme file(s) go live with the promotion, $newCount of them new on the theme, out of $($changed.Count) changed."
            }
        } else {
            if ($stillOnLive.Count -gt 0) {
                Add-Step -Name 'deletions' -State 'attention' -Detail "$($stillOnLive.Count) theme file(s) are deleted on the trunk and are still on live. On the day, live-preflight prints a separate deletion command that removes them (an --only push of a path missing locally deletes it) -- decide before the day whether that command runs."
            }
            if ($unsafe.Count -gt 0) {
                Add-Step -Name 'push list' -State 'attention' -Detail "$($unsafe.Count) of $($pushFiles.Count) theme path(s) cannot be pasted safely into a command line, so the runbook composes no push or pull. Read them: $(@($unsafe | ForEach-Object { ConvertTo-ConsoleStrippedText -Text $_ }) -join ', ')"
            } elseif ($pushFiles.Count -eq 0) {
                if ($stillOnLive.Count -gt 0) {
                    Add-Step -Name 'push list' -State 'ready' -Detail "nothing in $sinceTag..HEAD is a theme file to upload -- its only theme changes are deletions, so the live push is the deletion command alone."
                } elseif ($appFiles.Count -gt 0) {
                    Add-Step -Name 'push list' -State 'ready' -Detail "nothing in $sinceTag..HEAD is a theme file to push -- this release goes live through the app deploy alone."
                } else {
                    Add-Step -Name 'push list' -State 'ready' -Detail "nothing in $sinceTag..HEAD is a theme file to push -- this release is code and docs only, with no live push."
                }
            } else {
                Add-Step -Name 'push list' -State 'ready' -Detail "$($pushFiles.Count) theme file(s) to push, $newCount of them new on the theme, out of $($changed.Count) changed."
            }
        }

        # AN UNRECONCILED sync-main BASE, found days ahead (#3145). Step 5's drift check reads such a path
        # as safe while the trunk still lacks live's content; live-preflight refuses it on the day, by the
        # same lib rule, so the reconciliation commit is cheaper now than then.
        if ($pushFiles.Count -gt 0) {
            $recWalk = Invoke-Git @('log', '--no-merges', '--topo-order', '--no-renames', '--format=COMMIT%x09%H%x09%s', '--name-only', "$sinceTag..HEAD")
            $owedRec = @(Get-ReconciliationOwedPaths -WalkLines @($recWalk.Lines | ForEach-Object { Convert-GitQuotedPath -Path $_ }) -Paths $pushFiles)
            if ($owedRec.Count -gt 0) {
                Add-Step -Name 'reconciliation' -State 'attention' -Detail "$($owedRec.Count) path(s) end on a sync-main reconciliation base nobody has reconciled since, so the drift check reads them as safe while the trunk lacks live's content: $(@($owedRec | ForEach-Object { ConvertTo-ConsoleStrippedText -Text $_ }) -join ', '). Where live's content should win, reconcile the path in an ordinary commit before the day. Where the trunk's version is meant to win, there is nothing to commit: once those are the only paths left here, pass -AcceptOwedReconciliation to live-preflight on the day, which accepts every path still listed. Otherwise live-preflight refuses them."
            }
        }
    }
}

# === 5/8 -- early drift ============================================================================
Write-Host ''
Write-Host '[5/8] early drift -- third-party edits on live, found before the day' -ForegroundColor Cyan

$driftRel = ([string]$DriftArg).Trim()
$driftSeam = ([string](Get-Seam 'Get-ShopifyDriftCheckPath')).Trim()
if (-not $driftRel) { $driftRel = $driftSeam }
if (-not $driftRel) { $driftRel = 'scripts/theme/live-snapshot.ps1' }
$driftFull = Join-Path $repoRoot ($driftRel -replace '/', '\')
# THE FALLBACK IS THE REPO'S OWN sync-main (inbound #4149). Measured in a consumer whose only drift check
# was 'sync-main -DryRun': this step skipped for want of live-snapshot.ps1, while that dry run found 12
# conflicted paths, 9 on the push list -- the real blocker of the release. sync-main -Only is the
# drift-check contract, so where nothing is answered and the repo carries scripts/task/sync-main.ps1 it
# stands in. Not the shopify plugin's copy reached across: a cross-plugin path breaks silently on a
# version mismatch, which is why live-push-rules.ps1 is mirrored here rather than reached.
if (-not ([string]$DriftArg).Trim() -and -not $driftSeam -and
    -not (Test-Path -LiteralPath $driftFull -PathType Leaf)) {
    $syncMainRel = 'scripts/task/sync-main.ps1'
    $syncMainFull = Join-Path $repoRoot ($syncMainRel -replace '/', '\')
    if (Test-Path -LiteralPath $syncMainFull -PathType Leaf) { $driftRel = $syncMainRel; $driftFull = $syncMainFull }
}

if ($connected) {
    # THE BACK-FLOW CHECK REPLACES THE CLI DRIFT CHECK (#3012). Connected, a third-party edit on live is a
    # commit the Shopify bot made on the deploy branch, so git can see it and no theme pull is needed.
    # The same two reads and the same verdict live-preflight's step 6 makes (Get-LivePromotionStep), run
    # on the Friday so the back-flow PR (deploy branch into the trunk, sync-main) lands before the day.
    # What the rule-suite log says about REJECTED write-backs is read on the day, by live-preflight.
    if (-not (Test-LivePromotionRef $deployBranch) -or -not (Test-LivePromotionRef $trunk)) {
        $s = Get-LivePromotionStep -Trunk $trunk -DeployBranch $deployBranch
        Add-Step -Name 'back-flow' -State 'attention' -Detail $s.Detail
    } else {
        $fetchDeploy = Invoke-Git @('fetch', 'origin', $deployBranch)
        $backRead = Invoke-Git @('diff', '--no-renames', '--name-only', "HEAD...origin/$deployBranch")
        $promRead = Invoke-Git @('diff', '--no-renames', '--name-only', "origin/$deployBranch", 'HEAD')
        if ($fetchDeploy.Code -ne 0 -or $backRead.Code -ne 0 -or $promRead.Code -ne 0) {
            Add-Step -Name 'back-flow' -State 'skip' -Detail "could not read origin/$deployBranch against the trunk, so neither an owed back-flow nor what the promotion carries is known. live-preflight measures both on the day."
        } else {
            $s = Get-LivePromotionStep -Trunk $trunk -DeployBranch $deployBranch `
                -PromotionPaths @($promRead.Lines | ForEach-Object { Convert-GitQuotedPath -Path $_ }) `
                -BackflowPaths @($backRead.Lines | ForEach-Object { Convert-GitQuotedPath -Path $_ })
            Add-Step -Name 'back-flow' -State $(if ($s.State -eq 'pass') { 'ready' } else { 'attention' }) -Detail "$($s.Detail). live-preflight measures it again on the day."
        }
    }
} elseif ($SkipDriftArg) {
    Add-Step -Name 'drift' -State 'skip' -Detail '-SkipDrift was passed. Drift is still checked for real by live-preflight on the day.'
} elseif ($pushFiles.Count -eq 0) {
    Add-Step -Name 'drift' -State 'skip' -Detail 'there is no push list to check.'
} elseif (-not (Test-Path -LiteralPath $driftFull -PathType Leaf)) {
    Add-Step -Name 'drift' -State 'skip' -Detail "no drift check at '$driftRel', and no scripts/task/sync-main.ps1 to stand in. Pass -DriftCheckPath, or answer Get-ShopifyDriftCheckPath -- a repo whose drift check is sync-main answers it with its sync-main forwarder, which takes -Only."
} else {
    # IN THIS PROCESS, WITH A REAL ARRAY -- the measured #2228 failure was this list crossing a
    # `powershell -File` boundary as one string, and the check reading zero files as "safe to push".
    Write-Host "  $driftRel -Only <$($pushFiles.Count) paths, as an array>"
    $driftExit = 0
    try {
        $global:LASTEXITCODE = 0
        & $driftFull -Only $pushFiles
        $driftExit = if ($null -eq $LASTEXITCODE) { 0 } else { [int]$LASTEXITCODE }
    } catch {
        $driftExit = -1
        Write-Warning "the drift check threw $($_.Exception.GetType().Name) -- run it directly to see the error."
    }
    if ($driftExit -eq 0) {
        Add-Step -Name 'drift' -State 'ready' -Detail "no drift on the $($pushFiles.Count) file(s) today. It runs again, for real, on the day."
    } else {
        Add-Step -Name 'drift' -State 'attention' -Detail "the drift check exited $driftExit -- something on live differs from this repo. A sync/ branch now is cheaper than a surprise on the day."
    }
}

# === 6/8 -- go-live obligations ====================================================================
Write-Host ''
Write-Host '[6/8] obligations -- what must happen once this is live' -ForegroundColor Cyan

$obligations = @(Get-GoLiveObligations -Entries $entries -Patterns $PatternArg)
foreach ($o in $obligations) { Write-Host "    - $(ConvertTo-ConsoleStrippedText -Text $o.Branch): $(ConvertTo-ConsoleStrippedText -Text $o.Sentence)" }
if ($entries.Count -eq 0) {
    Add-Step -Name 'obligations' -State 'skip' -Detail 'no pending entries to read.'
} else {
    Add-Step -Name 'obligations' -State 'ready' -Detail "$($obligations.Count) candidate(s) in $($entries.Count) entr(y/ies) -- matched by phrase, so read the entries before trusting a short list."
}

# === 7/8 -- open visible work ======================================================================
Write-Host ''
Write-Host '[7/8] open work -- pull requests that could still ride along' -ForegroundColor Cyan

$prArgs = @('pr', 'list', '--state', 'open', '--base', $trunk, '--json', 'number,title,headRefName,isDraft',
            '--jq', '.[] | [.number, .headRefName, .isDraft, .title] | @tsv')
if ($repoName) { $prArgs += @('--repo', $repoName) }
$prs = Invoke-Native -Compact { & gh @prArgs }
if ($prs.Code -ne 0) {
    Add-Step -Name 'open work' -State 'skip' -Detail 'open pull requests could not be read (gh missing, logged out, or offline).'
} else {
    foreach ($l in $prs.Lines) {
        $f = $l -split "`t", 4
        if ($f.Count -ge 4) { Write-Host "    #$($f[0])  $(ConvertTo-ConsoleStrippedText -Text $f[1])$(if ($f[2] -eq 'true') { '  (draft)' })  -- $(ConvertTo-ConsoleStrippedText -Text $f[3])" }
    }
    if ($prs.Lines.Count -eq 0) { Add-Step -Name 'open work' -State 'ready' -Detail "no open pull request against '$trunk'." }
    else { Add-Step -Name 'open work' -State 'attention' -Detail "$($prs.Lines.Count) open pull request(s) -- decide now whether each rides along; one merged after this run is not in the list above." }
}

# === 8/8 -- the runbook ============================================================================
Write-Host ''
Write-Host '[8/8] runbook -- the day, in order' -ForegroundColor Cyan

# THE RELEASE-NOTES PAGE'S LINK AND LOGIN, DAYS AHEAD (#4155). Measured at a consumer's v3.1.0: the publish
# refused on release day for want of a Cloudflare login, and the close-out shared the GitHub Release
# because nothing had printed the page's shareable link. publish-page -CheckAuth answers both with the
# publish's own check and writes nothing. Only where this repo publishes the page at all.
$notesUrl = ''
$notesPublished = $false
$notesAuthFailed = $false
$notesLoginBlocks = $false
if (@($ExecutionContext.InvokeCommand.GetCommands('Get-BwjPagesConfig', 'Function', $false)).Count -gt 0) {
    $notesPublished = $true
    $publishPage = Join-Path $PSScriptRoot 'publish-page.ps1'
    $chk = Invoke-Native -Compact { & powershell -NoProfile -ExecutionPolicy Bypass -File $publishPage -Kind notes -CheckAuth -RootOverride $repoRoot }
    foreach ($l in $chk.Lines) { if ($l -match '^url\s*:\s*(https://\S+)$') { $notesUrl = $Matches[1] } }
    if ($chk.Code -eq 0) {
        Add-Step -Name 'release-notes page' -State 'ready' -Detail "the page can be published, and its shareable link is $(if ($notesUrl) { ConvertTo-ConsoleStrippedText -Text $notesUrl } else { '(not printed)' })."
    } else {
        $notesAuthFailed = $true
        # A LINK PRINTED MEANS THE TOKEN IS THERE, SO THE LOGIN IS WHAT REFUSED (#4612): -CheckAuth prints the url
        # before it proves the route. Only then does the cut refuse; without a token it steps aside with a warning.
        $notesLoginBlocks = [bool]$notesUrl
        if ($notesLoginBlocks) {
            Add-Step -Name 'release-notes page' -State 'attention' -Detail "BLOCKER: publish-page -Kind notes -CheckAuth refused (exit $($chk.Code)) -- no CLOUDFLARE_API_TOKEN and no wrangler login to the pages account. The cut will refuse until this is fixed (#4612): set CLOUDFLARE_API_TOKEN, or run ! npx wrangler login (a login expires, so the cut checks it again on the day). It writes nothing."
        } else {
            Add-Step -Name 'release-notes page' -State 'attention' -Detail "publish-page -Kind notes -CheckAuth refused (exit $($chk.Code)) -- no path token for the notes page, so no link could be derived. Run it to see the way back; it writes nothing."
        }
    }
}

# THE ASANA TOKEN notify-live NEEDS AT STEP 8 (#5344): it refuses only after the release is live and cut, so the
# day's blocker is named here, days ahead. Presence only; the value is never printed.
$asanaState = Get-GoLiveAsanaTokenState -ProjectGid ([string](Get-Seam 'Get-AsanaProjectGid')) -Pat $env:ASANA_PAT
if ($asanaState.State -eq 'present') {
    Add-Step -Name 'asana token' -State 'ready' -Detail $asanaState.Message
} elseif ($asanaState.State -eq 'missing') {
    Add-Step -Name 'asana token' -State 'attention' -Detail "BLOCKER: $($asanaState.Message)"
}

# THE STORE'S THEME COUNT, SO THE RUNBOOK PUTS THE SWEEP WHERE IT CAN STILL HELP (#4157). At or near
# Shopify's limit the preflight's backup has no slot to duplicate into, so a sweep printed after the push
# deadlocks the day. A read only (theme list), skipped with -SkipDrift like the other CLI read. Connected
# stores are read too: their preflight takes the same backup.
#
# BOUNDED, AND THE LOGIN NAMED (#4384). With an expired CLI login this read prints a device-code login to
# stderr and waits for it; unbounded and with stderr discarded, the run sat silent ~11 minutes. 60 s
# covers a real read, and a timeout or the login diagnostic becomes a skip that says what to do.
$themeCount = -1
$themeCountNote = ''
if (-not $SkipDriftArg -and $store) {
    $list = $null
    try { $list = Invoke-ShopifyCli -Arguments @('theme', 'list', '--store', $store, '--json') -Quiet -DiscardStderr -TimeoutSeconds 60 } catch { $list = $null }
    if ($null -ne $list -and ($list.TimedOut -or $list.LoginRequired)) {
        $themeCountNote = if ($list.TimedOut -and -not $list.LoginRequired) {
            "the Shopify CLI timed out after 60 s (an expired login is the usual cause) -- run 'shopify theme list --store $store' once to log in."
        } else {
            "Shopify CLI not logged in -- run 'shopify theme list --store $store' once to log in."
        }
        $list = $null
    }
    if ($null -ne $list -and $list.ExitCode -eq 0) {
        # The CLI can print a hint line beside the JSON, so only the JSON span is parsed.
        $text = ($list.Output | Out-String)
        $start = $text.IndexOfAny([char[]]'[{')
        try {
            $parsed = if ($start -ge 0) { $text.Substring($start) | ConvertFrom-Json } else { $null }
            if ($null -ne $parsed) {
                $themeCount = if ($parsed -isnot [System.Array] -and $parsed.PSObject.Properties.Name -contains 'themes') { @($parsed.themes).Count } else { @($parsed).Count }
            }
        } catch { $themeCount = -1 }
    }
}
$sweepOrder = Get-ThemeSweepOrder -Count $themeCount -Limit (Resolve-ShopifyThemeLimit -Answer (Get-Seam 'Get-ShopifyThemeLimit' $null))
if ($SkipDriftArg -or -not $store) {
    Add-Step -Name 'theme slots' -State 'skip' -Detail "the store's theme count was not read$(if ($SkipDriftArg) { ' (-SkipDrift)' } else { ' (no store domain)' }), so the runbook keeps the sweep after the push. live-preflight counts again on the day."
} elseif ($themeCount -lt 0) {
    Add-Step -Name 'theme slots' -State 'skip' -Detail "$(if ($themeCountNote) { "$themeCountNote " })$($sweepOrder.Message) live-preflight counts again on the day."
} elseif ($sweepOrder.LimitExceeded) {
    Add-Step -Name 'theme slots' -State 'attention' -Detail "$($sweepOrder.Message) live-preflight counts again on the day."
} elseif ($sweepOrder.SweepFirst) {
    Add-Step -Name 'theme slots' -State 'attention' -Detail "$($sweepOrder.Message) The runbook puts the sweep first."
} else {
    Add-Step -Name 'theme slots' -State 'ready' -Detail $sweepOrder.Message
}
Write-Host ''

$runbook = @(Format-ReleaseRunbook -Store $store -LiveThemeId $liveId -PushFiles $pushFiles -Bump "$bump" `
    -TargetVersion $targetVersion -ReleaseDate $releaseDate -Obligations $obligations -DeployBranch $deployBranch -Trunk $trunk -AppRoot $appRoot -AppFiles $appFiles -NotesUrl $notesUrl -TaskForm:$taskForm `
    -SweepFirst:$sweepOrder.SweepFirst -SweepReason $(if ($sweepOrder.SweepFirst) { $sweepOrder.Message } else { '' }))
foreach ($l in $runbook) { Write-Host "  $l" }
if ($OutFileArg) {
    $outFull = if ([System.IO.Path]::IsPathRooted($OutFileArg)) { $OutFileArg } else { Join-Path $repoRoot $OutFileArg }
    [System.IO.File]::WriteAllText($outFull, (($runbook -join "`n") + "`n"), (New-Object System.Text.UTF8Encoding $false))
    Write-Host ''
    Write-Host "  written to $outFull" -ForegroundColor DarkGray
}

# === the summary ===================================================================================
$attention = @($steps | Where-Object { $_.State -eq 'attention' })
$skipped   = @($steps | Where-Object { $_.State -eq 'skip' })
Write-Host ''
Write-Host '== summary ==' -ForegroundColor Cyan
# THE AUDIENCE NOTES LINK, ON A LINE OF ITS OWN, WHATEVER ELSE THE RUN REPORTS (#4609). Measured at a
# consumer's preparation: the link was printed only under runbook step 9, and the close-out -- built from
# this block -- went out without it. So it leads the summary, and a refused login stands beside it
# rather than hiding it; the close-out relays this line as the cut's does (#4347).
if ($notesPublished) {
    $notesShown = if ($notesUrl) { ConvertTo-ConsoleStrippedText -Text $notesUrl } else { '(not derived -- run publish-page -Kind notes -ShowUrl)' }
    $notesNote  = if ($notesLoginBlocks) { '  -- not publishable from this machine yet: the login check refused, and the cut will refuse too (see BLOCKER below)' } elseif ($notesAuthFailed) { '  -- not publishable: no path token (see ATTENTION below)' } else { '' }
    Write-Host "  NOTES URL  $notesShown$notesNote" -ForegroundColor $(if ($notesAuthFailed -or -not $notesUrl) { 'Yellow' } else { 'Green' })
}
# A REFUSED LOGIN IS A BLOCKER FOR THE DAY, NOT AN ADVISORY (#4612): cut-release proves the same route before
# its gates and refuses without it, so it gets a line of its own beside the link. A wrangler login expires,
# which is why the cut checks it again on the day.
if ($notesLoginBlocks) { Write-Host "  BLOCKER    release-notes login: the cut will refuse until this is fixed -- set CLOUDFLARE_API_TOKEN (Workers KV Storage: Edit) or run ! npx wrangler login; a login expires, so the cut checks it again on the day (#4612)" -ForegroundColor Red }
foreach ($s in $attention) { Write-Host "  ATTENTION  $($s.Name): $($s.Detail)" -ForegroundColor Red }
foreach ($s in $skipped)   { Write-Host "  SKIPPED    $($s.Name): $($s.Detail)" -ForegroundColor Yellow }
Write-Host ''
if ($attention.Count -gt 0) {
    Write-Host "$($attention.Count) step(s) need attention before the day. Nothing was pushed, cut or authorised." -ForegroundColor Red
    exit 1
}
Write-Host "Ready for $releaseDate$(if ($skipped.Count -gt 0) { ", with $($skipped.Count) step(s) not measured" }). Nothing was pushed, cut or authorised." -ForegroundColor Green
exit 0
