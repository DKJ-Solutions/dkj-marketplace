<#
.SYNOPSIS
    ship-pr.ps1's two halves of the -NoResolves rule (#5350): the hold BEFORE a merge that closes no issue
    while the issue its branch is cut for still lacks its go-live block, and the receipt that does not say
    "Session can be cleared" when that issue is still open afterwards.

.DESCRIPTION
    THE RULE ITSELF IS THE EXTENSION'S (#5122, #5350). Whether an issue carries a go-live block for this round
    is dkj-repo-workflow-bwj's judgement (Get-NoResolvesMergeHold in its asana-task-lib.ps1, which asks
    Get-AsanaPasteBlockVerdict, the one block predicate of #2968). Core keeps no Asana logic of its own: where
    the repo enables that extension, this file only FINDS the extension's lib in the payload this script ships
    in, loads it, and asks. Until #5350 the rule lived only in the extension's PreToolUse hook, so a run that
    loads no plugin hook (a robot task in another folder, a terminal, CI) merged unchecked.

    THE DIRECTION OF EVERY FAILURE IS OPEN, as the hook's is: a lib that cannot be found or loaded, an
    unreadable issue, an unparseable answer. Each says so in a warning ("NOT checked"); the
    asana-closed-message workflow stays the backstop at the close.

    Pure where it can be (the branch number, the enabled test, the lib search, the receipt reason); the one
    impure function (Invoke-NoResolvesMergeHoldCheck) loads the extension lib and returns its answer.

    Pure ASCII (repo convention for .ps1). Tested by scripts/tests/no-resolves-hold.tests.ps1.
#>

function Get-BranchIssueNumber {
    <# The issue a branch is cut for: the n of '<prefix>/<n>-<name>', the number closed-message-sessioncheck
       judges by. 0 where the name has none. #>
    param([AllowEmptyString()][string]$Branch)
    if (([string]$Branch).Trim() -match '\A[^/\s]+/(\d{1,9})-') { return [int]$Matches[1] }
    return 0
}

function Test-BwjExtensionEnabled {
    <# Does the repo's .claude/settings.json enable dkj-repo-workflow-bwj? An enabledPlugins key that starts
       'dkj-repo-workflow-bwj@' with the value true. Missing or unparseable settings answer $false. #>
    param([Parameter(Mandatory = $true)][string]$RepoRoot)
    $path = Join-Path $RepoRoot '.claude\settings.json'
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return $false }
    try {
        $settings = [System.IO.File]::ReadAllText($path) | ConvertFrom-Json
        if ($null -eq $settings.enabledPlugins) { return $false }
        foreach ($p in $settings.enabledPlugins.PSObject.Properties) {
            if ($p.Name.StartsWith('dkj-repo-workflow-bwj@') -and $p.Value -eq $true) { return $true }
        }
    } catch { return $false }
    return $false
}

function Find-BwjExtensionLibDir {
    <# The extension's scripts\lib folder, found from the folder ship-pr.ps1 runs in (-ReleaseDir): in the plugin
       payload the extension is a sibling of scripts\ (..\..\extensions\), in the source repo's root mirror it
       sits under plugins\dkj-repo-workflow\. First that holds asana-task-lib.ps1 wins; $null where none does. #>
    param([Parameter(Mandatory = $true)][string]$ReleaseDir)
    foreach ($rel in @('..\..\extensions\dkj-repo-workflow-bwj\scripts\lib', '..\..\plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\scripts\lib')) {
        $dir = Join-Path $ReleaseDir $rel
        if (Test-Path -LiteralPath (Join-Path $dir 'asana-task-lib.ps1') -PathType Leaf) { return $dir }
    }
    return $null
}

function Invoke-NoResolvesMergeHoldCheck {
    <#
        Ask the extension's predicate whether this -NoResolves merge is held. Returns Verdict ('skip' where
        nothing applies and no call was made, else the predicate's 'pass' / 'hold' / 'unknown'), Headline,
        Fix (lines) and Warning. Not bwj-enabled, or a branch cut for no issue: 'skip', no gh call. A lib
        that is not found, fails to load, or throws: 'unknown' with the warning that the block was NOT
        checked. -LibDir overrides the search (tests).
    #>
    param(
        [Parameter(Mandatory = $true)][string]$RepoRoot,
        [Parameter(Mandatory = $true)][string]$ReleaseDir,
        [AllowEmptyString()][string]$Branch,
        [AllowEmptyString()][string]$RepoName,
        [int]$TimeoutMs = 20000,
        [string]$LibDir = ''
    )
    $out = { param($v, $h, $f, $w) [pscustomobject]@{ Verdict = $v; Number = $number; Headline = $h; Fix = @($f); Warning = $w } }
    $number = Get-BranchIssueNumber -Branch $Branch
    if ($number -le 0) { return (& $out 'skip' '' @() '') }
    if (-not (Test-BwjExtensionEnabled -RepoRoot $RepoRoot)) { return (& $out 'skip' '' @() '') }

    $notChecked = "the go-live block of #$number was NOT checked before this -NoResolves merge. Confirm by hand that it carries one for this round (the asana-closed-message workflow is the backstop)."
    if (-not $LibDir) { $LibDir = Find-BwjExtensionLibDir -ReleaseDir $ReleaseDir }
    if (-not $LibDir) { return (& $out 'unknown' '' @() "this repo enables dkj-repo-workflow-bwj but its scripts\lib was not found beside this script -- $notChecked") }
    if (([string]$RepoName) -notmatch '\A([A-Za-z0-9][A-Za-z0-9-]*)/([A-Za-z0-9._-]+)\z') {
        return (& $out 'unknown' '' @() "could not tell which repo this is -- $notChecked")
    }
    $owner = $Matches[1]
    $name  = $Matches[2]
    try {
        . (Join-Path $LibDir 'asana-task-lib.ps1')
        $hold = Get-NoResolvesMergeHold -Owner $owner -Repo $name -Number $number -TimeoutMs $TimeoutMs -WorkingDirectory $RepoRoot
        return [pscustomobject]@{ Verdict = [string]$hold.Verdict; Number = $number; Headline = [string]$hold.Headline; Fix = @($hold.Fix); Warning = [string]$hold.Warning }
    } catch {
        return (& $out 'unknown' '' @() "the dkj-repo-workflow-bwj lib failed to load or run -- $notChecked")
    }
}

function Get-NoResolvesReceiptHold {
    <#
        The receipt's hold reason after a MERGED -NoResolves ship (#5350): '' where nothing is owed, else the
        text for Write-CloseOutReceipt -HoldReason ('Do not clear: <reason>.'). -BranchNumber is the issue the
        branch is cut for (0: none, nothing to say). -State is what gh answered after the merge: 'OPEN',
        'CLOSED', or '' where it could not be read. -Bwj says the repo enables the extension, whose workflow
        then closes the issue once its go-live block is there. An unreadable state is said, never read as
        clearance.
    #>
    param([int]$BranchNumber, [AllowEmptyString()][string]$State, [switch]$Bwj)
    if ($BranchNumber -le 0) { return '' }
    $s = ([string]$State).Trim().ToUpperInvariant()
    if ($s -eq 'CLOSED') { return '' }
    if ($s -ne 'OPEN') { return "#$BranchNumber's state could not be read after this -NoResolves merge, so whether the issue is still open is unknown: check it before clearing" }
    $why = "#$BranchNumber is still open: this -NoResolves merge closed no issue"
    if ($Bwj) { $why += '; the asana-closed-message workflow closes it once its go-live block is there' }
    return $why
}
