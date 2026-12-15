<#
.SYNOPSIS
    Script-contract check: detects when a consumer's repo-owned workflow libs (scripts/lib/branch-
    info.ps1, scripts/repo-config.ps1) lag behind the function contract that the shared, mirrored
    workflow scripts (issue #81) actually call at runtime (LAYER 1 -- detection only, no fixes).

.DESCRIPTION
    The shared workflow scripts are centralized in the plugin, but dot-source REPO-OWNED libs from
    the consumer: scripts/lib/branch-info.ps1 and scripts/repo-config.ps1. After a plugin update
    these libs can lag the contract the shared scripts expect -- the real incident this check exists
    for (issue #147): after updating the plugin, the first `new-branch` run crashed with
    "The term 'Test-BranchName' is not recognized" because the consumer's branch-info.ps1 predated
    that helper. There was a roster-drift guard (check-roster-sync + roster-sessioncheck) but no
    equivalent guard for the repo-owned SCRIPT CONTRACT. This mirrors that architecture exactly.

    The declared contract (mandatory repo-owned functions per mirrored, consumer-run shared script):
      - new-branch -> branch-info.ps1: Get-BranchInfo
                               repo-config.ps1: Get-EntryTitlePlaceholder, Get-EntryBodyHeading,
                                                Get-EntryBodyPlaceholder, Get-EntryFallbackType
                                                (all OPTIONAL -- see below)
      - new-branch          -> branch-info.ps1: Test-BranchName
      - open-pr             -> branch-info.ps1: Get-BranchInfo
                               repo-config.ps1: Get-RepoName, Get-LintScript
      - fold-changelog-entry -> repo-config.ps1: Get-RepoName
                                repo-config.ps1: Get-ReleaseHistoryPath, Get-ReservedRootMd
                                                 (both OPTIONAL, and a repo needs at most one -- see
                                                 below)
      - check-roster-sync   -> repo-config.ps1: Get-RosterPath, Get-RosterIgnoredIds
      - cut-release skill   -> repo-config.ps1: Get-LiveStage (OPTIONAL -- see below)
      - ship-pr             -> repo-config.ps1: Get-RepoName
                               repo-config.ps1: Get-PrMergeMethod (OPTIONAL -- see below)
      - verify-resolved-issues -> repo-config.ps1: Get-RepoName
      - fix-mojibake        -> repo-config.ps1: Get-MojibakePaths (OPTIONAL -- see below)

    OPTIONAL contract entries are declared with Optional = $true and report [INFO] instead of
    [ERROR] when absent, naming the default that will be used. Get-ChangelogHeading (issue #178) is
    the case this exists for: fold-changelog-entry.ps1 falls back to '## Pull Requests', so a
    consumer without the function is not broken -- but a consumer whose CHANGELOG names its section
    differently DOES need it, and silence would leave them to discover that at fold time.
    Get-LiveStage (issue #177) is the same pattern for the cut-release skill: it falls back to an
    empty string (no separate live stage, Block 2 of the checklist never applies), so a consumer
    without the function is not broken either -- but a repo that DOES have a live stage needs it
    filled in, or the skill would silently never print that block.
    The four Get-Entry* functions (issue #410) are the third instance and the clearest case for
    declaring an optional: nothing crashes without them, so the only signal a consumer would ever get
    is reading English stubs in a repo that is not English -- one branch at a time, indefinitely.

    Note that new-branch.ps1 treats repo-config.ps1 ITSELF as optional (Test-Path + a
    try/catch that degrades to a warning), unlike open-pr/fold, which pre-flight on it. That is
    deliberate: it is the lightest script in the set and every string it reads from there has a working
    default. The contract records above therefore describe wording that CAN be configured, not a
    dependency that must exist.

    Deliberately OUT of the contract entirely: the optional repo-config functions that open-pr.ps1
    guards via Get-Command (Get-PrDescriptionPlaceholder, Get-PrApprovalPattern, Get-PrAssignee,
    Get-PrMilestone, Get-PrOwnerLookPattern, Get-PrNotVisiblePattern) -- those are per-repo taste with no wrong-by-default failure mode, so they are
    never declared here.
    cut-release.ps1 USED TO BE OUT OF SCOPE HERE, described as "genuinely workshop-only... not mirrored
    and not part of the consumer contract" because lockstep across a marketplace's plugins is meaningless
    in a consumer. It became a shared, mirrored script in #417, and the cut-release records below
    are the consumer contract this paragraph said did not exist -- so the paragraph is now the drift it
    was written to prevent, one file over. Corrected here rather than left standing: a reader who takes it
    at face value concludes those records are a mistake.

    What was true in it survives, and it is the reason the sharing worked: the lockstep bump IS
    marketplace-specific. It just did not need the script to be forked -- it needed one seam function
    (Get-ReleasePluginTier), after which a repo with no marketplace manifest simply skips that half.

    Two 'cut-release' things are named in this file and they are NOT the same, which is worth keeping
    straight: the shared cut-release SCRIPT (its repo-config records below) and the shared
    cut-release SKILL (issue #177), a checklist that reads Get-LiveStage to decide whether its Block 2
    applies. The Get-LiveStage record is attributed to 'cut-release skill' for exactly that reason.

    ship-pr.ps1 USED TO BE LISTED HERE and no longer is (issue #411). The stated reason -- "merge policy
    and the CI check name are repo-specific" -- was half right, and the half that was wrong was load-
    bearing: the check name never entered the script's logic at all. Merge policy is real and became
    Get-PrMergeMethod. What the exclusion cost in the meantime was the whole merge + fold sequence being
    retyped by hand in every consumer, on the one flow classified safety-critical precisely because it
    merges to main and then commits directly to main.

    For each repo-owned lib in the contract:
      - lib file MISSING            -> [ERROR] naming the file and every function/shared-script that
                                        depends on it (nothing to dot-source, so nothing more to check
                                        for that lib).
      - lib present but dot-sourcing it THROWS -> [ERROR] naming the lib and the error (e.g. a syntax
                                        error), rather than letting this script crash.
      - lib present, a required function MISSING -> [ERROR] naming the function, the lib it must
                                        live in, and which shared script(s) call it -- the same
                                        information the runtime crash would have surfaced, but before
                                        it happens.
      - lib present, function present -> [OK] (detail visible on a deliberate run, like
                                        check-roster-sync.ps1).

    A repo-config.ps1 that still contains VUL-IN placeholders (an unfilled specialists-init scaffold)
    is not, by itself, a contract violation here -- Get-RepoName/Get-LintScript etc. still exist as
    functions (they just return placeholder text), so open-pr.ps1's own VUL-IN pre-flight catches
    that case. This check's job is narrower and stays that way: function PRESENCE, not content.

    SINCE INBOUND #580 IT ALSO CHECKS REACHABILITY, which is the second half of what a record claims.
    "Get-BranchTypes lives in scripts\lib\branch-info.ps1" is presence; "fold-changelog-entry calls it"
    is whether that lib is ever in scope for that script, and a lib nothing dot-sources is not in scope
    at runtime however present it is. Both halves have to hold or the function is answered by the
    caller's built-in fallback while this check reports [OK] -- which is what happened: a consumer whose
    branch table produces types outside the canonical four had every folded entry read as typeless, and
    then a refused fold, with the contract green throughout.

    THE REACHABILITY FINDING IS ALWAYS [INFO], NEVER [ERROR]. Every function reached this way is probed
    with Get-Command by the lib that wants it, so the fallback is a designed state rather than a breach,
    and for a repo on the shared branch table it is also the right one -- the canonical four ARE that
    table's types, so nothing is lost. What the reader needs is to know which of the two answers they
    are getting, before the fold rather than at it. A consumer closes it by making the lib reachable from
    a file the script already loads (chaining it from scripts\repo-config.ps1 is the shortest route);
    leaving it open is a legitimate choice, not a defect.

    WHERE THE SHARED SCRIPT CANNOT BE LOCATED, NO CLAIM IS MADE. check-roster-sync ships in the core
    plugin rather than this one and 'cut-release skill' is not a script at all, so from the mirror both
    resolve to nothing -- and a file this check cannot find is not evidence that a lib goes unloaded.

    The walk itself (Test-ContractLibReachable) lives in script-contract-lib.ps1 beside the records,
    with the measurement that chose it over a text match written down there.

    AND SINCE ISSUE #2236 IT ALSO ANSWERS A THIRD QUESTION, ABOUT FILES RATHER THAN FUNCTIONS: which
    adopt-* commands place files this tree does not have. The workflow-folder line below is the same
    question one command over and has been here since August 14, 2026; what is added is the rest of
    the adoption inventory (Get-AdoptionInventory, beside the records), because every adopt-* command is
    safe to re-run and correctly finds nothing to do -- so nothing told an already-adopted consumer that
    one of those commands had since GAINED a file. Reported from a consumer whose tree held Part 1's
    entry gate and none of Part 3's three runners, with neither its fold nor its resolves verification
    able to survive a merge its shipping session does not observe.

    IT IS REPORTED AS [UNADOPTED], WHICH COUNTS TOWARD NOTHING. An unbuilt piece of the floor is a
    to-do rather than a breach -- adopt-ci-floor's own exit code says exactly that -- so the token is
    the same non-counting shape as [BOOTSTRAP] here and [ORPHANS] in check-roster-sync, and the exit
    code below still means what it always meant. Two guards keep it from being a nag: it says nothing
    in the repo that PUBLISHES this workflow (every file-placing adopter refuses there) and nothing in a
    repo with no workflow folder (the [ERROR] there already names that state), and a repo that has
    deliberately skipped a part silences it by naming that command in Get-DeclinedAdoptions.

    AND SINCE #4529 A PLACED CI-FLOOR RUNNER IS HELD TO ITS TEMPLATE, reported as [BEHIND], also
    non-counting. adopt-ci-floor never rewrites a runner it finds, so a release that changes one -- the
    #4479 fold retry was the measured case -- reached no consumer that already had it. Each placed runner
    is compared with what Get-CiFloorRunnerDrift (ci-floor-runners-lib.ps1) composes for this tree, its
    shared-scripts pin aside; the line names the file and the first differing line, never its text.
    Silenced, with the rest of the floor's lines, by naming adopt-ci-floor in Get-DeclinedAdoptions.

    AND SINCE #4537 THE TWO GATE CALLERS adopt-workflow-folder PLACES (branch-entry.yml and
    always-on-budget.yml) ARE HELD TO THEIR TEMPLATE THE SAME WAY, through Get-WorkflowFolderCallerDrift
    (workflow-folder-callers-lib.ps1): the same non-counting [BEHIND] line, its release pin aside, silenced
    by naming adopt-workflow-folder in Get-DeclinedAdoptions.

    AND SINCE INBOUND #2555 AN UNANSWERED 'decide' SEAM IS ROLLED UP AS [UNANSWERED], also non-counting.
    Its per-record [INFO] stays as it was; the roll-up names every optional 'decide' function this repo
    has not defined, in one line the session hook forwards -- because a 'decide' fallback is an answer
    nobody chose, and as one [INFO] among the 'copy' seams it was indistinguishable from a harmless one.

    AND SINCE #3886 (Dave, November 7, 2026) IT COMPARES THE BRANCH-PREFIX TABLE, which is the one thing
    here that is a BEHAVIOUR rather than a function's presence: every DKJ repo uses the source's table
    (feat -> feature, fix -> bug, docs -> no label, 'chore/' refused), so a consumer whose
    scripts\lib\branch-info.ps1 answers differently is reported as [ERROR] with the repair. The source's
    table is read from the shipped blueprint and EVALUATED, never matched as text, so a consumer that wrote
    the same table in another shape is silent and one that kept the shape and changed a value is not. It
    runs inside the probe that already loads the lib, so it costs no second load; it is silent in the repo
    that publishes this workflow; the blueprint is parsed only once branch-info.ps1 is there to compare (a
    blueprint that cannot be read is one [INFO] line, never silence and never a verdict); a lib whose
    functions throw degrades to one [INFO] line instead of taking the report down; and a consumer whose
    prefix set cannot be enumerated (its table is not a $script:BranchPrefixTable) is told so rather than
    told it matches. Get-BranchTypes is compared too, in order.

    AND SINCE #3960 (Dave, November 10, 2026) IT HOLDS A CONSUMER'S Get-TriageLabels TO THE CANONICAL SET.
    That seam is 'copy', so its value is the shared set, yet a consumer's copy froze at adoption and went
    on prescribing retired label names. Every canonical label MISSING from the consumer's answer is an
    [ERROR]; extra labels and other colours or descriptions are the consumer's own and stay silent. Same
    guards as the branch table: names evaluated from the blueprint, never matched as text; silent in the
    source repo and where the consumer does not define the function (the built-in fallback IS the set);
    an unreadable blueprint or a throwing function is one [INFO] line.

    Soft/read-only, mirroring check-roster-sync.ps1: this script changes nothing, in any repo.
    [OK]/[INFO]/[ERROR] convention shared via check-report-lib.ps1 (issue #114).

    StrictMode note: this script itself runs under Set-StrictMode -Version Latest, but each
    consumer lib (branch-info.ps1 / repo-config.ps1) is dot-sourced and probed in a child scope with
    StrictMode explicitly OFF. The real runtime callers this check models (open-pr.ps1,
    new-branch.ps1, fold-changelog-entry.ps1) never call Set-StrictMode, and
    both consumer libs are deliberately written on that no-strict-mode assumption (harmless loose
    top-level code is expected there). Do NOT "helpfully" move the dot-source into strict scope --
    that produces false [ERROR]s for legacy-but-working consumer libs that never crash at real
    runtime (see issue tracker: reported by code review).

    Exit code: 0 = no errors, 1 = at least one error.

.PARAMETER ConsumerPathOverride
    (Optional, for tests) Use this path as the consumer repo root instead of the dual-context default.

.PARAMETER BlueprintPathOverride
    (Optional, for tests) Read the source's branch table from this blueprint file instead of the one
    shipped beside the plugin's scripts.

.PARAMETER SkipReachability
    Run the presence half only. Passed by the SessionStart hook, which filters this check's output to
    [ERROR]/[SCOPE] -- so a reachability finding, always [INFO], could never reach the session context,
    while the AST walk behind it measured ~1,470 ms against a ~510 ms check. Off by default, because a
    deliberate run is exactly where those findings are read.

.EXAMPLE
    .\scripts\sync\check-script-contract.ps1
#>
[CmdletBinding()]
param(
    [string]$ConsumerPathOverride = '',
    [switch]$SkipReachability,
    [string]$BlueprintPathOverride = ''
)

# Test-FunctionDefined (issue #1729): the seam probes below read the function table directly rather
# than through Get-Command, which parses the name as a wildcard pattern and pays a full PATH scan on
# every miss -- and a miss is the normal case for an optional seam. $PSScriptRoot-relative, so it
# resolves in the plugin mirror as well as here.
. (Join-Path $PSScriptRoot '..\lib\command-probe-lib.ps1')

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$script:errors = 0
$script:infos  = 0

# Write-Ok/Write-Info/Write-Failure/Write-CheckSummary/Resolve-CheckRoot/Write-CheckScope: shared
# with check-roster-sync.ps1 (single source, issue #114). $PSScriptRoot-relative (NOT $repoRoot --
# this lib is not repo-owned, unlike branch-info.ps1/repo-config.ps1), so it resolves correctly from
# the workshop root or the plugin mirror. Dot-sourced BEFORE the repo-root resolution below, which
# now comes from that same shared lib.
. (Join-Path $PSScriptRoot '..\lib\check-report-lib.ps1')

# Repo-root -- dual-context via the shared Resolve-CheckRoot: a consumer running the plugin mirror
# gets its repo-root from CLAUDE_PROJECT_DIR; in the workshop-root (or outside a session) it falls
# back to the git-root. This keeps the root-copy and the plugin-mirror byte-identical (guarded by the
# shared-scripts drift-lint). -ConsumerPathOverride wins so a fixture can point the check at a
# throwaway consumer. The returned Source/Note travel into the [SCOPE] line below, so a finding
# surfaced by the session hook always names the repo it is about (inbound #203).
$scope = Resolve-CheckRoot -Override $ConsumerPathOverride
if (-not $scope.Path) {
    Write-Host '== check-script-contract ==' -ForegroundColor Cyan
    Write-Failure "no repo root could be resolved ($($scope.Note)) -- nothing was checked."
    Write-CheckSummary
}
$repoRoot = $scope.Path

# The declared contract lives in scripts/lib/script-contract-lib.ps1 (issue #456): three things read it
# now -- this check, build-config-blueprint.ps1 and the test suite -- and a registry with two copies is
# how a new record silently falls out of one of them. $PSScriptRoot-relative like check-report-lib above,
# NOT $repoRoot: this lib is shared machinery, not one of the repo-owned libs the contract is about.
. (Join-Path $PSScriptRoot '..\lib\script-contract-lib.ps1')
$script:Contract = Get-ScriptContract

# Test-IsWorkflowSourceRepo, for the adoption section further down (issue #2236): the file-placing
# adopt-* commands all refuse in the repo that PUBLISHES this workflow, so that is the one tree where
# their artifacts being absent names a gap no command will ever close. Loaded after command-probe-lib
# above, which is seam-lib's own only dependency. It re-dot-sources that lib unconditionally (its own
# stated reason: the same path has to resolve in the plugin mirror), so this costs one further load of a
# file already in scope -- function redefinition and nothing else -- rather than the zero this comment
# claimed until the code review read it.
. (Join-Path $PSScriptRoot '..\lib\seam-lib.ps1')

# The CI-floor runner templates (#4529), for the drift read in the adoption section: a placed runner held
# against what adopt-ci-floor composes today. It loads ref-print-lib and write-target-lib from its own
# directory where they are not in scope yet.
. (Join-Path $PSScriptRoot '..\lib\ci-floor-runners-lib.ps1')

# The two gate callers adopt-workflow-folder places (#4537), held against their template the same way. It
# loads command-probe-lib and check-report-lib from its own directory where they are not in scope yet.
. (Join-Path $PSScriptRoot '..\lib\workflow-folder-callers-lib.ps1')

# An optional record reports [INFO] (with the fallback the caller uses) where a required one reports
# [ERROR]. ContainsKey rather than dot-access on a possibly-absent key: this script runs under
# Set-StrictMode -Version Latest.
function Test-OptionalRecord {
    param([hashtable]$Record)
    return ($Record.ContainsKey('Optional') -and $Record.Optional)
}

function Get-RecordDefault {
    param([hashtable]$Record)
    if ($Record.ContainsKey('Default')) { return $Record.Default }
    return ''
}

function Get-RecordReturns {
    <# The one-line "what it must give back" for a record, as ' It must return <...>.' ready to append
       to a finding -- empty when a record has no Returns yet, so an un-annotated record degrades to the
       old, shorter message instead of printing a dangling sentence. ContainsKey rather than dot-access:
       this script runs under Set-StrictMode -Version Latest. #>
    param([hashtable]$Record)
    if ($Record.ContainsKey('Returns') -and $Record.Returns) { return " It must return $($Record.Returns)." }
    return ''
}

# PRESENT IS NOT THE SAME AS IN SCOPE (inbound #580). A record claims a shared script calls the
# function; a lib that script never dot-sources is not in scope at runtime however present it is, so the
# probe above reports [OK] while the shared script silently runs on its built-in fallback. The measured
# instance: a consumer whose branch table produces types outside the canonical four had every folded
# entry read as typeless and then a refused fold, with this check green throughout.
#
# ALWAYS [INFO], NEVER [ERROR], and that is a deliberate ceiling rather than caution. Every function
# reached this way is probed with Get-Command by the lib that wants it, so the fallback is a designed
# state, not a breach -- and for a repo on the shared branch table it is also the RIGHT state, since
# the canonical four ARE that table's types and nothing is lost. What the reader needs is to
# learn which answer they are getting, before the fold rather than at it.
#
# A SCRIPT THIS CHECK CANNOT LOCATE PRODUCES NO CLAIM AT ALL. check-roster-sync ships in a different
# plugin and 'cut-release skill' is not a script, so both resolve to nothing here -- and a missing file
# is not evidence that a lib is unloaded. Silence is the honest report; guessing would put two false
# findings in every consumer's session, which is how a check gets switched off rather than heeded.
#
# AND IT IS SKIPPED AT SESSION START, WHICH IS THE POINT OF -SkipReachability. Measured when the walk
# was built: it adds ~1,470 ms to a check that ran in ~510 ms, paid at every session in every consumer
# -- and the hook filters the output to '[ERROR]|[SCOPE]', so a finding that is ALWAYS [INFO] can never
# reach the session context anyway. That is 1.5 seconds buying nothing, forever. The walk stays ON by
# default, where it is read: a deliberate run, the adopt-config flow, CI. Surfacing it from the hook
# instead was considered and rejected for the reason this repo already has written down -- a signal a
# healthy repo cannot clear is noise, and a repo that legitimately leaves the seam unreachable would
# get the same line at every session until it stopped reading the check at all.
function Write-ReachabilityGaps {
    param([hashtable]$Record, [string]$LibRel)

    if ($SkipReachability) { return }

    foreach ($scriptName in @($Record.Scripts)) {
        $scriptPath = Resolve-SharedScriptPath -Name $scriptName
        if (-not $scriptPath) { continue }
        if (Test-ContractLibReachable -ScriptPath $scriptPath -RepoRoot $repoRoot -LibRelPath $LibRel) { continue }

        $def = Get-RecordDefault -Record $Record
        $fallback = if ($def) { "'$def'" } else { 'its built-in fallback' }
        Write-Info ("'$($Record.Function)' is present in $LibRel but NOT IN SCOPE for '$scriptName': " +
            "that script never dot-sources $LibRel, directly or through a lib it loads, so it runs on $fallback " +
            "instead of your answer. Nothing crashes -- the caller probes for the function and falls back by " +
            "design -- and if that fallback is right for this repo there is nothing to do. To make your answer " +
            "reachable, dot-source $LibRel from a file the script does load, such as scripts\repo-config.ps1.")
    }
}

# One finding line for a contract record that could not be satisfied: [ERROR] when required, [INFO]
# when optional (the caller has a documented fallback, so it is a signal, not a breach).
function Write-ContractGap {
    param([hashtable]$Record, [string]$Message)
    if (Test-OptionalRecord -Record $Record) {
        $def = Get-RecordDefault -Record $Record
        $suffix = if ($def) { " -- optional; the shared script falls back to '$def'." } else { ' -- optional; the shared script has a built-in fallback.' }
        Write-Info ($Message + $suffix)
    } else {
        Write-Failure $Message
    }
}

# --- The branch-prefix table is the source's in every DKJ repo (#3886) ------------------------------
# Get-BranchBehaviour answers, for whatever branch-info functions are in the CALLER's scope, what the
# table does: the label and type of each prefix it knows, whether 'chore/x' is refused, and the types
# Get-BranchTypes returns. Behaviour, not text, so two spellings of one table compare equal. Prefixes
# tried: the ones given plus the keys of $script:BranchPrefixTable when the lib has one, plus 'chore'
# (the refusal is a rule, not a row). Enumerated = $false when the lib has no such table: its prefix set
# is then only known for the prefixes asked about, and the caller must not call that a match.
function Get-BranchBehaviour {
    param([string[]]$Prefixes = @())
    Set-StrictMode -Off
    $enumerated = $script:BranchPrefixTable -is [System.Collections.IDictionary]
    $keys = @()
    if ($enumerated) { $keys = @($script:BranchPrefixTable.Keys | ForEach-Object { [string]$_ }) }
    $entries = @()
    foreach ($p in @(@($Prefixes) + $keys + 'chore' | Sort-Object -Unique)) {
        $i = Get-BranchInfo -Branch "$p/x"
        if (-not $i.IsKnown) { continue }
        $type = if ($i.Type) { $i.Type } else { $i.ChangelogType }
        $entries += ("$p=" + $i.Label + '|' + $type)
    }
    $chore = 'unknown'
    if (Test-FunctionDefined 'Test-BranchName') {
        $chore = if ((Test-BranchName -Branch 'chore/x').IsValid) { 'allowed' } else { 'refused' }
    }
    $types = $null
    if (Test-FunctionDefined 'Get-BranchTypes') { $types = @(Get-BranchTypes | ForEach-Object { [string]$_ }) }
    return [pscustomobject]@{ Entries = @($entries | Sort-Object); Chore = $chore; Keys = $keys; Enumerated = $enumerated; Types = $types }
}

# The source's behaviour, from the blueprint's own function texts. $null when it cannot be had. The source
# table is evaluated in a child scope, but its '$script:' assignments land in THIS script's scope, so they
# are removed afterwards: left in place, a consumer Get-BranchInfo that never assigns its own table would
# read the source's and be reported as matching it.
function Get-SourceBranchBehaviour {
    $bp = if ($BlueprintPathOverride) { $BlueprintPathOverride } else { Join-Path $PSScriptRoot '..\..\blueprint\config-blueprint.json' }
    if (-not (Test-Path -LiteralPath $bp -PathType Leaf)) { return $null }
    try {
        $want = @('Get-BranchInfo', 'Test-BranchName', 'Get-BranchTypes')
        $recs = @((Get-Content -LiteralPath $bp -Raw -Encoding UTF8 | ConvertFrom-Json).records |
            Where-Object { $_.lib -eq 'scripts\lib\branch-info.ps1' -and $_.function -in $want -and $_.text })
        if ($recs.Count -ne $want.Count) { return $null }
        return (& {
            Set-StrictMode -Off
            # The record texts are self-contained since #3888 -- Get-BranchInfo derives its prefix inline
            # rather than calling Get-BranchPrefix, which no record carries -- so they evaluate as shipped.
            foreach ($r in $recs) { . ([scriptblock]::Create($r.text)) }
            Get-BranchBehaviour
        })
    } catch { return $null } finally {
        Remove-Variable -Name BranchPrefixTable, BranchTypeOrder -Scope Script -ErrorAction SilentlyContinue
    }
}

# --- The canonical triage labels, which a consumer's copied Get-TriageLabels must still carry (#3960) ---
# Get-TriageLabels is a 'copy' seam: its value is the shared set, not the repo's own, yet a consumer's copy
# froze at adoption. Measured in a consumer, November 10, 2026: its copy still named the retired
# 'needs-decision' and 'awaiting-recurrence' and lacked 'awaiting-decision-dev', so adopt-triage-labels and
# its session check told the session to create retired names, and a sweep there would have failed on its
# first park. Dave chose the #3886 shape on #3960: a canonical label MISSING from the consumer's answer is
# an [ERROR]; an extra label, another colour or another description stays the consumer's own (the
# adopt-triage-labels suite, case 6, holds that override). Names only, evaluated rather than matched as
# text. $null when the source's set cannot be had. The record text assigns $script:TriageLabels, which
# lands in THIS script's scope and is removed for the same reason as the branch table above.
function Get-SourceTriageLabelNames {
    $bp = if ($BlueprintPathOverride) { $BlueprintPathOverride } else { Join-Path $PSScriptRoot '..\..\blueprint\config-blueprint.json' }
    if (-not (Test-Path -LiteralPath $bp -PathType Leaf)) { return $null }
    try {
        $rec = @((Get-Content -LiteralPath $bp -Raw -Encoding UTF8 | ConvertFrom-Json).records |
            Where-Object { $_.lib -eq 'scripts\repo-config.ps1' -and $_.function -eq 'Get-TriageLabels' -and $_.text })
        if ($rec.Count -ne 1) { return $null }
        $names = @(& {
            Set-StrictMode -Off
            . ([scriptblock]::Create($rec[0].text))
            @(Get-TriageLabels) | ForEach-Object { [string]$_.Name }
        } | Where-Object { $_ })
        if ($names.Count -eq 0) { return $null }
        return ,$names
    } catch { return $null } finally {
        Remove-Variable -Name TriageLabels -Scope Script -ErrorAction SilentlyContinue
    }
}

Write-Host '== check-script-contract ==' -ForegroundColor Cyan
Write-CheckScope -Scope $scope -CheckName 'check-script-contract'

# --- Is this repo set up at all? (issue #225) -----------------------------------------------------
# When EVERY contract lib is absent, the repo has not been through specialists-init: the scaffolds are
# exactly what the bootstrap puts down. Reporting each required function separately then produces a
# list of errors about files that were never meant to exist yet -- 6 [ERROR] lines on a fresh
# consumer, phrased as "this lib predates the contract", which is the wrong story for a repo that has
# no lib at all. A missing lib is only drift once the repo has been set up.
#
# Strict on purpose: if even one lib is present, this is a set-up repo with a real gap and every
# finding stands. Only the all-absent case is "never bootstrapped".
$contractLibs = @($script:Contract.Lib | Sort-Object -Unique)
$presentLibs = @($contractLibs | Where-Object { Test-Path -LiteralPath (Join-Path $repoRoot $_) -PathType Leaf })

if ($contractLibs.Count -gt 0 -and $presentLibs.Count -eq 0) {
    # Same non-counting shape as the roster check's marker, and for the same reason: nothing is
    # broken, the repo-side setup simply has not happened.
    #
    # NAMES THE COMMAND AND WHO TYPES IT (inbound #1093 / #1096) -- the second of the two SessionStart
    # hooks that told a fresh consumer's model to "run that skill" while disable-model-invocation
    # forbids exactly that. Full reasoning at the twin site in check-roster-sync.ps1's [BOOTSTRAP]
    # marker; the short of it is that the refused model's next move is the absolute path into the
    # plugin cache, and this line is where that temptation is created. The 'adopt-dkj-repo-workflow'
    # imperative further down is NOT the same case and stays as it is: that skill carries no flag.
    Write-Host ("  [BOOTSTRAP] this repo has none of the libs the shared workflow scripts expect (" + ($contractLibs -join ', ') + ") -- it has not been set up yet. Nothing is broken: those files are what /dkj-specialists-developers:specialists-init puts down as scaffolds for you to fill in. That command must be TYPED by the repo owner, because the skill is reserved for explicit user invocation and an agent cannot start it. Until then this check reports nothing further, because every required function would otherwise be listed against a file that does not exist yet.") -ForegroundColor Yellow
    Write-CheckSummary
    exit 0
}

# --- The workflow's own root folder (Dave, August 14, 2026) ---------------------------------------
# dkj-policy/ is where everything portable about the workflow gathers in a consumer: the folder
# docs, the audience releases root, and the branch dossier the shared scripts read. A plugin install
# cannot create it -- an install is a clone into the plugin cache -- so the one signal a consumer gets
# is this line, surfaced at session start by the script-contract hook ([ERROR] is what that hook
# forwards, which is why this is not an [INFO]). EXISTENCE ONLY, deliberately: the folder's contents
# differ legitimately per repo (the source composes its own by hand, and since August 27, 2026 it holds
# more than a consumer's scaffold writes), so anything finer would need the per-repo exemption list this
# repo keeps declining.
# Placed AFTER the bootstrap marker: a repo that has not been through specialists-init already got the
# one message that names its actual state, and this line would be noise on top of it.
# EVERY FOLDER NAME SATISFIES THIS (#886, August 26, 2026; #1437, September 5, 2026). The folder renamed
# 'workflow-davekjohn/' -> 'contributing-davekjohn/' and then -> 'dkj-policy/', and this line is forwarded
# by a SessionStart hook as an [ERROR]. Checking only
# the newest name would greet every unmigrated consumer with "your folder does not exist" about a folder that
# is sitting right there -- the loudest possible way to be wrong. The names are literals rather than a
# read of Get-BranchFilePaths because this script dot-sources only check-report-lib and script-contract-lib;
# adding a third dependency to answer "does a directory exist" costs more than it buys. The previous note
# here said the trade would flip at a fourth name; the third has arrived and it has not, because the list
# is still one line and the dependency is still the whole cost.
# THE NAMES COME FROM workflow-folder-lib.ps1 SINCE #3870, which seam-lib.ps1 above already loads -- the
# trade the note above weighed (a dependency for one line) flipped the day the folder moved under '.dkj/',
# because a fourth copy of the list is exactly what would let this check and the scripts disagree.
# AND SINCE #4209 AN OLDER NAME IS NO LONGER READ (the owner's hard cut, November 17, 2026), so a repo
# still holding one is broken, not merely unmigrated: its gates find no branch document. That is an
# [ERROR] now, naming the old folder and the one move that repairs it -- the loudest signal is the right
# one here, because the scripts will otherwise fail quietly on a folder that is sitting right there.
$workflowFolderNames = @(Get-WorkflowFolderNames)
$currentWorkflowFolder = $workflowFolderNames[0]
$legacyWorkflowFolder = Find-LegacyWorkflowFolder -RepoRoot $repoRoot
# Read by the adoption block below too: only the current folder counts as having one.
$foundWorkflowFolder = if (Test-Path -LiteralPath (Join-Path $repoRoot ($currentWorkflowFolder -replace '/', '\')) -PathType Container) { $currentWorkflowFolder } else { '' }
if ($foundWorkflowFolder) {
    Write-Ok "workflow folder: $currentWorkflowFolder/ exists."
} elseif ($legacyWorkflowFolder) {
    Write-Failure ("the workflow folder is still at its older name '$legacyWorkflowFolder/', which the shared " +
        "scripts no longer read since #4209 -- they read '$currentWorkflowFolder/' only, so the branch " +
        "documents, the changelog and the release roots are invisible to them. Part 1 of the " +
        "'adopt-dkj-repo-workflow' skill moves it in one git mv and repoints the seam paths; commit that on a branch. (auto-repair)")
} else {
    Write-Failure ("the workflow folder '$currentWorkflowFolder/' does not exist in this repo -- the " +
        "changelog, the release roots and the branch documents live there, and the shared scripts read " +
        "only that location. Ask the operator to type /adopt-dkj-repo-workflow to scaffold it (dry-run by default, " +
        "additive, never overwrites).")
}

# --- Which adopt-* commands' files this tree is missing (issue #2236) -----------------------------
#
# THE SIGNAL THIS IS, AND WHY IT IS HERE RATHER THAN IN A COMMAND OF ITS OWN. Every adopt-* command is
# safe to re-run and correctly finds nothing to do, so a consumer whose floor was complete on the day
# they built it is never told that one of those commands has since GAINED a file. Reported from
# BWJ-Development/xoxowildhearts on September 21, 2026 (#2236), where Part 1's entry gate was in place
# and none of Part 3's three runners was -- so neither the fold nor the resolves verification would
# survive a merge the shipping session does not observe, and the only thing that would have said so is
# running the very command a consumer who does not know the step exists will not run. This check is the
# one thing that already runs in every consumer's session at every start, and the workflow-folder block
# above is the precedent: the same question about the same class of file, one adopt-* command over.
#
# A NON-COUNTING TOKEN, SO NOTHING'S EXIT CODE CHANGES. [UNADOPTED] is the same shape as [BOOTSTRAP]
# above and [ORPHANS] in check-roster-sync (inbound #204): an unbuilt floor is a to-do rather than a
# breach -- adopt-ci-floor's own exit code says exactly that -- and promoting it to [ERROR] would put a
# red line and a non-zero exit in every session of a repo that has made a deliberate choice. The session
# hook forwards the token on its own branch instead.
#
# TWO GUARDS, AND THEY ARE WHAT KEEPS THIS FROM BEING THE NAG #2236 EXPLICITLY DID NOT ASK FOR.
# In the repo that PUBLISHES this workflow all three file-placing adopters refuse by design -- the source
# arranges its own runners by hand, and adopt-statusline would have a shim resolve an install record to
# find the very payload it is the source of -- so every finding here would name a gap no command will
# ever close. And a repo with no workflow folder has just been told the one thing that describes its
# actual state, by the [ERROR] above; three more lines about the floor on top of it is the noise that
# block's own comment refuses. So this speaks only to a repo that demonstrably RUNS this workflow.
#
# NOTHING FOREIGN IS PRINTED. Every path and every command name in these lines comes from
# Get-AdoptionInventory, i.e. from this plugin's own table -- the consumer's Get-DeclinedAdoptions answer
# is read and MATCHED against that table, never echoed -- so this site does not join the foreign-text
# print registry, and a repo that answers the seam with a terminal escape silences a command at most.
if (-not $foundWorkflowFolder) {
    # NOTE THE WORDING: this message must not SPELL a report marker, because every hook and suite in
    # this family counts a marker over the whole output (Select-CheckMarkerLine, #2142) and a marker
    # inside a message is indistinguishable from one the check wrote. Found by this check's own suite,
    # where the first draft of this line put a second error in the count of a scenario about one.
    Write-Skip "adoption: not asked -- this repo has no workflow folder, and the finding above already names that state."
} elseif (Test-IsWorkflowSourceRepo -RepoRoot $repoRoot) {
    Write-Skip "adoption: not asked -- this is the repo that publishes this workflow, where every file-placing adopt-* command refuses by design."
} else {
    # The consumer's own opt-out, read through the same child-scope, StrictMode-off dot-source the lib
    # probe below uses, and for the same two reasons: repo-config.ps1 is written on the no-strict-mode
    # assumption, and nothing it defines may leak into this script's own strict scope.
    #
    # THE INVOCATION IS INSIDE THE TRY, NOT JUST THE LOAD, AND THAT IS THE WHOLE POINT OF THIS BLOCK'S
    # SHAPE. This is the first place this check CALLS a consumer-defined function rather than probing for
    # one -- the loop below only ever asks Test-FunctionDefined -- and the check runs IN-PROCESS inside a
    # SessionStart hook under $ErrorActionPreference = 'Stop', which the child scope inherits. So a
    # consumer whose Get-DeclinedAdoptions throws took down the WHOLE check, function-contract drift
    # report and all, and the session saw only "script-contract-sessioncheck skipped due to an error".
    # Measured on this branch before the repair, by the code review: an advisory nobody has to act on
    # was able to cost a consumer the one report this check exists to give.
    #
    # THE TWO OUTCOMES ARE KEPT APART because they are different facts with different owners. A lib that
    # fails to LOAD is reported per record by the loop below, loudly, so saying it again here is noise.
    # A seam that THROWS is reported nowhere else at all -- presence probing cannot see it -- so it gets
    # its own line, and silence there would read as "nothing declined" when the truth is "nothing known".
    #
    # AND THE EXCEPTION MESSAGE IS NOT PRINTED. It is text this repo did not write, so repeating it would
    # make this a foreign-text print site -- the class with its own registry in new-branch's page -- for
    # a string that adds nothing the reader cannot get by running the function themselves.
    $declinedAdoptions = @()
    $declinedSeamThrew = $false
    $repoConfigPath = Join-Path $repoRoot 'scripts\repo-config.ps1'
    if (Test-Path -LiteralPath $repoConfigPath -PathType Leaf) {
        $seam = & {
            Set-StrictMode -Off
            try { . $args[0] } catch { return [pscustomobject]@{ Threw = $false; Value = @() } }
            try {
                # Get-SeamValue rather than a private Test-FunctionDefined-then-invoke: it is the shared
                # probe this repo tells callers to use instead of rolling their own, and seam-lib is
                # loaded here anyway. The cast is inside the try too, so a seam answering with something
                # that will not convert degrades like any other throw instead of failing at the call below.
                return [pscustomobject]@{ Threw = $false
                    Value = @(@(Get-SeamValue -Name 'Get-DeclinedAdoptions' -Default @()) | ForEach-Object { [string]$_ }) }
            } catch {
                return [pscustomobject]@{ Threw = $true; Value = @() }
            }
        } $repoConfigPath
        $declinedAdoptions = @($seam.Value)
        $declinedSeamThrew = $seam.Threw
    }
    if ($declinedSeamThrew) {
        Write-Skip ("adoption: Get-DeclinedAdoptions raised an error in scripts\repo-config.ps1, so nothing is " +
            "treated as declined and every command below is reported. Its message is not repeated here -- it is " +
            "text this repo did not write -- so call the function yourself to see it.")
    }

    foreach ($f in @(Get-AdoptionFindings -RepoRoot $repoRoot -Declined $declinedAdoptions)) {
        $who   = "$($f.Command) ($($f.Part) of the '$($f.Skill)' skill)"
        $files = if ($f.Places.Count -eq 1) { '1 file' } else { "$($f.Places.Count) files" }
        switch ($f.Status) {
            'complete' {
                $all = if ($f.Places.Count -eq 1) { 'the only file it places is here' } else { "every one of the $files it places is here" }
                Write-Ok "adoption: $who -- $all."
            }
            'declined' { Write-Ok "adoption: $who -- declined in Get-DeclinedAdoptions, so no missing-file advisory follows." }
            'partial'  {
                # THE ONE STATE THAT IS UNAMBIGUOUS: the command HAS been run here, so a file it places
                # and this tree lacks is a step the command GAINED afterwards rather than a choice
                # anybody made. The note goes INSIDE this line rather than under it, because the session
                # hook forwards a line by its MARKER (Select-CheckMarkerLine, #2142) -- a continuation
                # carrying no marker is dropped, and this note is the whole sentence #2236 exists to
                # deliver. The per-FILE 'Gained' note is preferred over the per-COMMAND 'Why': here the
                # rest of the command is already in place, so the reason the command exists is the wrong
                # sentence -- it would argue for a file this tree already has.
                # THE HEADLINE FOLLOWS THE EVIDENCE, and the two halves are not interchangeable.
                # A dated note means this file demonstrably joined the command after it shipped, which is
                # the sentence #2236 exists to deliver. Without one, all that is known is that the command
                # was run and is now short of a file -- so saying it GAINED that file would date a change
                # nothing in this table records, and a wrong sentence carrying a citation is worse here
                # than a vague true one. Reachable today: adopt-workflow-folder's branch-entry.yml has no
                # note, having been there since the command existed.
                $lead = if ($f.Gained.Count -gt 0) { 'has been run here and has since GAINED a file' }
                        else { 'has been run here and is now short of a file it places' }
                $note = if ($f.Gained.Count -gt 0) { 'Where it came from: ' + ($f.Gained -join ' | ') + '.' }
                        else { "Why it matters: $($f.Why)." }
                Write-Host ("  [UNADOPTED] $who $lead`: $($f.Present.Count) of " +
                    "$($f.Places.Count) present, missing $($f.Missing -join ', '). $note Re-run that part -- it is " +
                    "dry-run by default, strictly additive, and leaves every file you already have untouched.") -ForegroundColor Yellow
            }
            'absent'   {
                $lacks = if ($f.Places.Count -eq 1) { 'does not have it' } else { 'has none of them' }
                Write-Host ("  [UNADOPTED] $who places $files and this tree $lacks`: $($f.Missing -join ', '). It covers " +
                    "$($f.What). Why it matters: $($f.Why). If that is deliberate, name '$($f.Command)' in " +
                    "Get-DeclinedAdoptions in scripts\repo-config.ps1 and this line goes away.") -ForegroundColor Yellow
            }
        }
    }

    # A PLACED CI-FLOOR RUNNER BEHIND ITS TEMPLATE (#4529). adopt-ci-floor never rewrites a runner it finds,
    # so a release that changes one -- the #4479 fold retry was the measured case -- reaches a consumer only
    # if somebody re-runs that command and reads one of its per-gap probes. Measured in a consumer on
    # November 27, 2026: a fold-on-merge.yml from v7.0.0 stood down on a moved trunk and stranded five
    # entries, while this session start said nothing. So every placed runner is held to the template this
    # plugin version composes, its shared-scripts pin aside (that line is adopt-ci-floor's own pin verdict).
    #
    # [BEHIND] IS NON-COUNTING, the [UNADOPTED] shape, and for its reason: a runner behind its template is a
    # to-do the consumer takes when they choose, not a breach of the function contract this exit code
    # speaks for -- and every release that touches a runner would otherwise turn this check red in every
    # consumer at once. The session hook forwards it on a branch of its own.
    #
    # NOTHING FOREIGN IS PRINTED: the path comes from this plugin's own table and the line is a number. The
    # trunk is read through Get-SeamValue in a child scope like the opt-out above, and a seam that throws
    # leaves the template on 'main', where the worst outcome is a runner reported behind that is not.
    if ($declinedAdoptions -notcontains 'adopt-ci-floor') {
        $driftTrunk = 'main'
        if (Test-Path -LiteralPath $repoConfigPath -PathType Leaf) {
            $driftTrunk = & {
                Set-StrictMode -Off
                try { . $args[0] | Out-Null; return [string](@(Get-SeamValue -Name 'Get-TrunkBranchName' -Default 'main')[-1]) } catch { return 'main' }
            } $repoConfigPath
        }
        try { $drift = @(Get-CiFloorRunnerDrift -RepoRoot $repoRoot -Trunk $driftTrunk) }
        catch { $drift = @(); Write-Skip 'ci-floor runners: the placed runners could not be compared with their templates -- run adopt-ci-floor.ps1 to read them.' }
        foreach ($d in $drift) {
            if ($d.Stale) {
                Write-Host ("  [BEHIND] $($d.Rel) differs from the runner adopt-ci-floor.ps1 (Part 3 of the 'adopt-dkj-repo-workflow' " +
                    "skill) composes in this plugin version, its shared-scripts pin aside -- first at line $($d.Line). A release " +
                    "changed this runner after it was placed, or (merge-on-green.yml) this repo's pull_request workflows changed " +
                    "since, and adopt-ci-floor never rewrites a file it finds. To take the " +
                    "change: delete the file, re-run adopt-ci-floor.ps1 -Apply, and read git diff before committing -- it shows " +
                    "what the template changed and any edit of your own to carry back.") -ForegroundColor Yellow
            } else {
                Write-Ok "ci-floor runner: $($d.Rel) matches the template this plugin version composes, its pin aside."
            }
        }
    }

    # A PLACED GATE CALLER BEHIND ITS TEMPLATE (#4537), the same treatment for the two callers
    # adopt-workflow-folder places (branch-entry.yml and always-on-budget.yml). Same non-counting [BEHIND]
    # shape and the same forwarding by marker, and silenced by naming ITS command in Get-DeclinedAdoptions.
    # A caller's pin is the one thing it is expected to differ on, and adopt-workflow-folder's own [pin]
    # advice reads that; the live branch is resolved from this repo's own scripts\repo-config.ps1, exactly
    # as that command resolves it, so a caller that predates a declared live branch reads behind (#4374).
    # NOTHING FOREIGN IS PRINTED: the path comes from the lib's own table and the line is a number.
    if ($declinedAdoptions -notcontains 'adopt-workflow-folder') {
        try { $callerDrift = @(Get-WorkflowFolderCallerDrift -RepoRoot $repoRoot) }
        catch { $callerDrift = @(); Write-Skip 'workflow-folder callers: the placed callers could not be compared with their templates -- run adopt-workflow-folder.ps1 to read them.' }
        foreach ($d in $callerDrift) {
            if ($d.Stale) {
                Write-Host ("  [BEHIND] $($d.Rel) differs from the caller adopt-workflow-folder.ps1 (Part 1 of the 'adopt-dkj-repo-workflow' " +
                    "skill) composes in this plugin version, its release pin aside -- first at line $($d.Line). A release " +
                    "changed this caller after it was placed, or this repo has since declared a live branch " +
                    "(Get-ShopifyLiveDeployBranch), and adopt-workflow-folder never rewrites a file it finds. To take the " +
                    "change: delete the file, re-run adopt-workflow-folder.ps1 -Apply, and read git diff before committing -- it shows " +
                    "what the template changed and any edit of your own to carry back.") -ForegroundColor Yellow
            } else {
                Write-Ok "workflow-folder caller: $($d.Rel) matches the template this plugin version composes, its pin aside."
            }
        }
    }
}

$unansweredDecide = [System.Collections.Generic.List[string]]::new()
# Silent in the repo that publishes the workflow: its own table IS the source's.
$isSourceRepo = Test-IsWorkflowSourceRepo -RepoRoot $repoRoot

foreach ($libRel in $contractLibs) {
    $allRecords = @($script:Contract | Where-Object { $_.Lib -eq $libRel })
    # A record with AppliesWhen (#4623) is judged only where its function is defined. Until the lib has loaded
    # none can be known to apply, so a missing or unloadable lib reports the unconditional records only.
    $records = @($allRecords | Where-Object { -not $_.ContainsKey('AppliesWhen') })
    $libPath = Join-Path $repoRoot $libRel

    Write-Host "`n-- lib: $libRel" -ForegroundColor Cyan

    if (-not (Test-Path -LiteralPath $libPath -PathType Leaf)) {
        foreach ($r in $records) {
            $scriptList = $r.Scripts -join ', '
            Write-ContractGap -Record $r -Message "'$libRel' not found -- '$($r.Function)' (required by: $scriptList) cannot be checked; the shared script(s) will crash on first use."
        }
        continue
    }

    # The source's table is parsed here, and only here: the consumer's branch-info.ps1 exists (the missing-lib
    # case continued above) and is about to be loaded, so the ~85 ms of parsing is paid only by a repo
    # that has something to compare.
    $comparing = ($libRel -eq 'scripts\lib\branch-info.ps1' -and -not $isSourceRepo)
    $sourceBranch = if ($comparing) { Get-SourceBranchBehaviour } else { $null }
    # The same for the triage labels (#3960): only for repo-config.ps1, only outside the source repo.
    $comparingTriage = ($libRel -eq 'scripts\repo-config.ps1' -and -not $isSourceRepo)
    $sourceTriage = if ($comparingTriage) { Get-SourceTriageLabelNames } else { $null }

    # Dot-source + probe the consumer lib in a CHILD scope with StrictMode explicitly OFF -- the real
    # runtime callers this check models (open-pr.ps1, new-branch.ps1,
    # fold-changelog-entry.ps1) never call Set-StrictMode, and branch-info.ps1/repo-config.ps1 are
    # written on that no-strict-mode assumption (harmless loose top-level code is expected). Probing
    # inside the same block keeps the dot-sourced functions visible to Get-Command while nothing
    # leaks into this script's own strict scope.
    $probe = & {
        Set-StrictMode -Off
        $result = [pscustomobject]@{ Loaded = $true; Error = $null; Present = @{}; Table = $null; TableThrew = $false; Triage = $null; TriageThrew = $false }
        # Nothing of the source's table may be in scope when the consumer's lib loads (see
        # Get-SourceBranchBehaviour): a consumer that does not assign its own would read it.
        Remove-Variable -Name BranchPrefixTable, BranchTypeOrder, TriageLabels -Scope Script -ErrorAction SilentlyContinue
        try {
            . $args[0]
        } catch {
            $result.Loaded = $false
            $result.Error = $_.Exception.Message
            return $result
        }
        foreach ($fn in $args[1]) {
            $result.Present[$fn] = [bool](Test-FunctionDefined $fn)
        }
        # The prefix table (#3886): only for branch-info.ps1, only where the source's own answer exists, and
        # inside its own try -- these are consumer functions CALLED, not probed, and a throw must cost one
        # line rather than the report.
        if ($args[2] -and $result.Present['Get-BranchInfo']) {
            try { $result.Table = Get-BranchBehaviour -Prefixes @($args[2].Entries | ForEach-Object { ($_ -split '=')[0] }) }
            catch { $result.TableThrew = $true }
        }
        # The triage labels (#3960), the same way: a consumer function called, inside its own try.
        if ($args[3] -and $result.Present['Get-TriageLabels']) {
            try { $result.Triage = @(@(Get-TriageLabels) | ForEach-Object { [string]$_.Name }) }
            catch { $result.TriageThrew = $true }
        }
        return $result
    } $libPath (@($allRecords.Function) + @($allRecords | Where-Object { $_.ContainsKey('AnsweredBy') } | ForEach-Object { $_.AnsweredBy }) + @($allRecords | Where-Object { $_.ContainsKey('AppliesWhen') } | ForEach-Object { $_.AppliesWhen })) $sourceBranch $sourceTriage

    if (-not $probe.Loaded) {
        foreach ($r in $records) {
            $scriptList = $r.Scripts -join ', '
            Write-ContractGap -Record $r -Message "'$libRel' failed to load ($($probe.Error)) -- '$($r.Function)' (required by: $scriptList) cannot be checked."
        }
        continue
    }

    if ($comparing -and $null -eq $sourceBranch) {
        Write-Info "the branch-prefix table in $libRel was not compared with the source's: the blueprint that carries the source's table is missing or unreadable here, so nothing is claimed either way."
    } elseif ($comparing -and $probe.TableThrew) {
        Write-Info "the branch-prefix table in $libRel could not be compared with the source's: a function in it raised an error. Its message is not repeated here -- it is text this repo did not write."
    } elseif ($comparing -and $null -ne $probe.Table) {
        $mine = $probe.Table
        $diff = @()
        $missing = @($sourceBranch.Entries | Where-Object { $mine.Entries -notcontains $_ } | ForEach-Object { ($_ -split '=')[0] })
        if ($missing.Count -gt 0) { $diff += "missing or different: $($missing -join ', ')" }
        $extra = @($mine.Entries | Where-Object { $sourceBranch.Entries -notcontains $_ } | ForEach-Object { ($_ -split '=')[0] } | Where-Object { $missing -notcontains $_ })
        if ($extra.Count -gt 0) {
            # Prefix names are the consumer's text: only a plain word is echoed, the rest is counted.
            $plain = @($extra | Where-Object { $_ -cmatch '^[a-z0-9-]{1,24}\z' } | Select-Object -First 8)
            $names = if ($plain.Count -gt 0) { ' ' + ($plain -join ', ') } else { '' }
            $diff += "prefixes the source does not have:$names ($($extra.Count) in all)"
        }
        if ($mine.Chore -eq 'allowed') { $diff += "'chore/' is allowed" }
        if ($null -ne $mine.Types -and (($mine.Types -join ',') -cne ($sourceBranch.Types -join ','))) {
            $diff += "Get-BranchTypes returns a different list than the source's ($($sourceBranch.Types -join ', '))"
        }
        if ($diff.Count -gt 0) {
            Write-Failure ("the branch-prefix table in $libRel differs from the one every DKJ repo uses (the source's: " +
                (($sourceBranch.Entries | Where-Object { $_ -notlike 'chore=*' }) -join ', ') + "; 'chore/' refused) -- " + ($diff -join '; ') + ". " +
                "This is a defect, not a local choice (#3886). Repair: replace the prefix table and the Get-BranchInfo, Test-BranchName and " +
                "Get-BranchTypes functions in that file with the text of those three records in the plugin's blueprint " +
                "(blueprint/config-blueprint.json; adopt-config places a record only where its function is absent, so it will not overwrite yours), " +
                "and fold any pending changelog entry under a type the shared table does not have before you switch. (auto-repair)")
        } elseif (-not $mine.Enumerated) {
            Write-Info ("the branch-prefix table in $libRel agrees with the source's for the source's prefixes, but its own prefix set could " +
                "not be listed -- it keeps no `$script:BranchPrefixTable -- so a prefix the source does not have would go unseen. Nothing is claimed beyond that.")
        } else {
            Write-Ok "the branch-prefix table in $libRel matches the source's."
        }
    }

    # Only where the consumer answers the seam: an absent Get-TriageLabels runs on the built-in fallback,
    # which IS the canonical set, and its per-record [INFO] below already says so.
    if ($comparingTriage -and $probe.Present['Get-TriageLabels']) {
        if ($null -eq $sourceTriage) {
            Write-Info "the triage labels in $libRel were not compared with the canonical set: the blueprint that carries it is missing or unreadable here, so nothing is claimed either way."
        } elseif ($probe.TriageThrew) {
            Write-Info "the triage labels in $libRel could not be compared with the canonical set: Get-TriageLabels raised an error. Its message is not repeated here -- it is text this repo did not write."
        } else {
            # Every name echoed comes from the source's set, never from the consumer's answer.
            $missingTriage = @($sourceTriage | Where-Object { @($probe.Triage) -notcontains $_ })
            if ($missingTriage.Count -gt 0) {
                Write-Failure ("Get-TriageLabels in $libRel lacks $($missingTriage.Count) of the $($sourceTriage.Count) canonical triage labels: " +
                    ($missingTriage -join ', ') + ". It is a 'copy' seam, so the shared set is its whole point, and this copy has fallen behind it: " +
                    "adopt-triage-labels and its session check read it and prescribe this repo's stale names, while the sweeps park with the canonical ones (#3960). " +
                    "Repair: replace the function with the text of its record in the plugin's blueprint (blueprint/config-blueprint.json; adopt-config " +
                    "places a record only where its function is absent, so it will not overwrite yours), or delete it and let the built-in fallback answer. " +
                    "Labels of your own beside the canonical ones, and your own colours and descriptions, are fine and stay. (auto-repair)")
            } else {
                Write-Ok "Get-TriageLabels in $libRel carries every canonical triage label."
            }
        }
    }

    foreach ($r in $allRecords) {
        # APPLIES ONLY WHERE ITS CONDITION IS DEFINED (#4623): skipped without a line, never a gap or a roll-up entry.
        if ($r.ContainsKey('AppliesWhen') -and -not $probe.Present[$r.AppliesWhen]) { continue }
        $scriptList = $r.Scripts -join ', '
        $needed = if (Test-OptionalRecord -Record $r) { 'used by' } else { 'required by' }
        if ($probe.Present[$r.Function]) {
            Write-Ok "'$($r.Function)' present in $libRel"
            Write-ReachabilityGaps -Record $r -LibRel $libRel
        } elseif ((Test-OptionalRecord -Record $r) -and $r.ContainsKey('AnsweredBy') -and $probe.Present[$r.AnsweredBy]) {
            # ANSWERED BY ANOTHER SEAM (#4610): an OPTIONAL record can name the function whose presence settles
            # its question -- a BWJ store's Get-BwjPagesConfig for Get-ReleasePageWorkerName. Not asked again.
            # Never a required one: a presence-only stub must not stand in for a function a script calls.
            Write-Ok "'$($r.Function)' not needed in $libRel -- '$($r.AnsweredBy)' answers the same question there"
        } else {
            Write-ContractGap -Record $r -Message "'$($r.Function)' missing from $libRel ($needed`: $scriptList) -- this lib predates the contract the shared script(s) call; add the function.$(Get-RecordReturns -Record $r)"
            if ((Test-OptionalRecord -Record $r) -and $r.Adopt -eq 'decide') { $unansweredDecide.Add($r.Function) }
        }
    }
}

# --- The 'decide' seams this repo never answered (inbound #2555) ----------------------------------
#
# AN UNANSWERED 'decide' IS A QUESTION NOBODY WAS ASKED, NOT A HARMLESS OPTIONAL. Both kinds of optional
# record print the same [INFO] above, and for a 'copy' seam that is right: its fallback IS the shared way
# of working. A 'decide' seam states what this repo IS, so its fallback is an answer nobody here chose --
# and several records (Get-ReleaseAudienceTier the sharpest) keep a safe-but-costly default precisely
# because "the LOUD channel is the contract instead". Measured in the consumer that filed #2555: that
# channel was one [INFO] among 25, the session hook summarised it as "in sync", and 19 changelog entries
# each carried two empty tier sections nothing had told the repo it could switch off.
#
# ONE ROLL-UP LINE, NON-COUNTING, the [ORPHANS]/[UNADOPTED] shape: nothing is broken, so the exit code and
# the tallies keep meaning what they meant, and the per-record lines above already carry each fallback.
# What this adds is the one sentence the session hook can forward -- names only, so a consumer with a
# dozen unanswered seams pays one line per session rather than a dozen. It is clearable by design: ANY
# definition answers the question, the fallback's own value included, which is how this repo answers the
# ones whose default is already its answer.
#
# Every name here comes from the contract table, never from the consumer's files, so this is not a
# foreign-text print site.
if ($unansweredDecide.Count -gt 0) {
    $seams = if ($unansweredDecide.Count -eq 1) { "1 'decide' seam has" } else { "$($unansweredDecide.Count) 'decide' seams have" }
    Write-Host ("`n  [UNANSWERED] $seams no answer in this repo: $($unansweredDecide -join ', '). Each states what this " +
        "repo IS rather than a way of working, so the shared scripts are running on a fallback nobody chose here -- the " +
        "per-function line above names that fallback and the file the function belongs in. Define each with the value " +
        "this repo means; where the fallback IS that value, defining it to return the fallback answers the question too.") -ForegroundColor Yellow
}

Write-CheckSummary
