<#
.SYNOPSIS
    Tests for scripts/lib/merge-on-green-lib.ps1 -- issue #2319's pure eligibility verdict, used by
    scripts/ci/pick-merge-on-green.ps1 to decide which armed pull request a sweep hands to ship-pr.ps1.

.DESCRIPTION
    PURE FUNCTIONS ONLY -- no git, no gh, no network. Every branch of Get-MergeOnGreenPrVerdict is
    exercised against already-fetched facts, the same split ci-merge-skip-lib.tests.ps1 is written
    under and for the same reason: the reads drive a live remote no suite can reach.

    FAIL-CLOSED IS THE PROPERTY UNDER TEST. The negative cases outnumber the positive one on purpose.
    This verdict cannot let an unsound merge through -- ship-pr.ps1 re-runs every gate afterwards --
    so the cost of a wrong refusal is one sweep of delay, half an hour at the outside, with the pull
    request untouched. The cost of a wrong ACCEPT is a runner started against a pull request nobody armed,
    which is the one outcome the label exists to prevent, so the arming assert below is the load-
    bearing one.

    AND THE VERDICT IS FED THE REAL Get-MergeBlockVerdict, not only hand-built stand-ins. A pure
    function tested against a shape its caller never produces is tested against nothing, and this one
    reads two fields (Blocked, UnfinishedRequired) of an object defined in another file.

    Dependency-free (no Pester), same style as the rest of the suite. Pure ASCII.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot   = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$LibPath    = Join-Path $RepoRoot 'scripts\lib\merge-on-green-lib.ps1'
$PrLibPath  = Join-Path $RepoRoot 'scripts\lib\pr-issues-lib.ps1'
$ScriptPath = Join-Path $RepoRoot 'scripts\ci\pick-merge-on-green.ps1'
$FlowPath   = Join-Path $RepoRoot '.github\workflows\merge-on-green.yml'
$ShipPath   = Join-Path $RepoRoot 'scripts\release\ship-pr.ps1'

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

Assert-True (Test-Path -LiteralPath $LibPath) 'merge-on-green-lib.ps1 exists at its registered source path'
. $LibPath
. $PrLibPath
# Test-FunctionDefined (issue #1729), NOT a raw Get-Command probe -- section 5's own gate below refuses
# exactly that idiom for a hyphenated function name outside its named exceptions, and this file is not
# one of them.
. (Join-Path $PSScriptRoot '..\lib\command-probe-lib.ps1')

# ---------------------------------------------------------------------------------------------
function New-PrRecord {
    param(
        [int]$Number = 10,
        [string]$Branch = 'feat/1-x',
        [bool]$Draft = $false,
        [string]$Mergeable = 'MERGEABLE',
        [string[]]$Labels = @('merge-when-green'),
        [bool]$CrossRepo = $false,
        # A diff that touches nothing the runner executes -- the ordinary shape of an armed docs PR.
        [string[]]$Files = @('dkj-policy/feat-1-x.md', 'README.md'),
        [int]$ChangedFiles = -1
    )
    return [pscustomobject]@{
        number            = $Number
        headRefName       = $Branch
        isDraft           = $Draft
        mergeable         = $Mergeable
        isCrossRepository = $CrossRepo
        labels            = @($Labels | ForEach-Object { [pscustomobject]@{ name = $_ } })
        files             = @($Files | ForEach-Object { [pscustomobject]@{ path = $_; additions = 1; deletions = 0 } })
        changedFiles      = $(if ($ChangedFiles -ge 0) { $ChangedFiles } else { @($Files).Count })
    }
}
function New-Green { return [pscustomobject]@{ Blocked = $false; Reason = 'ok'; UnfinishedRequired = @() } }

Write-Host ''
Write-Host 'Get-MergeOnGreenArmLabel -- the one spelling of the handshake' -ForegroundColor Cyan

Assert-Equal 'merge-when-green' (Get-MergeOnGreenArmLabel) 'the arming label is the one both halves agree on'

Write-Host ''
Write-Host 'ConvertFrom-MergeOnGreenListJson -- one record per pull request, on 5.1 too (#2381)' -ForegroundColor Cyan

# THE REAL PAYLOAD SHAPE, and the suite runs under whichever edition the gate uses -- on CI that is
# Windows PowerShell 5.1, the edition that wrapped the whole array as one record.
$oneJson   = '[{"headRefName":"fix/1-a","isCrossRepository":false,"isDraft":false,"labels":[{"id":"L1","name":"merge-when-green","description":"","color":"0e8a16"}],"mergeable":"MERGEABLE","number":2345}]'
$threeJson = '[{"number":11,"headRefName":"a/1","labels":[]},{"number":12,"headRefName":"a/2","labels":[]},{"number":13,"headRefName":"a/3","labels":[]}]'

$one = @(ConvertFrom-MergeOnGreenListJson -Json $oneJson)
Assert-Equal 1 $one.Count 'a one-element list yields one record'
Assert-True ($one[0].PSObject.Properties['number'] -and $one[0].number -eq 2345) `
    'and that record IS the pull request, carrying its number -- not an array wrapped around it'
Assert-True (Test-MergeOnGreenArmed -Record $one[0]) 'and it reads as armed through the same verdict path the sweep uses'

$three = @(ConvertFrom-MergeOnGreenListJson -Json $threeJson)
Assert-Equal 3 $three.Count 'a three-element list yields three records'
Assert-Equal '11,12,13' (($three | ForEach-Object { $_.number }) -join ',') 'each one its own pull request, in order'

Assert-Equal 0 @(ConvertFrom-MergeOnGreenListJson -Json '[]').Count 'an empty list yields no records'
Assert-Equal 0 @(ConvertFrom-MergeOnGreenListJson -Json '').Count 'and so does empty text'
$threw = $false
try { $null = ConvertFrom-MergeOnGreenListJson -Json 'not json' } catch { $threw = $true }
Assert-True $threw 'text that is not JSON throws, so the caller keeps its fail-closed "could not be parsed" verdict'

# THE SCRIPT MUST GO THROUGH IT. The defect was one line in the script that no pure test could see, so
# the guard is that the line is gone and the function is called instead.
$pickSrc = Get-Content -LiteralPath $ScriptPath -Raw
Assert-True ($pickSrc -match 'ConvertFrom-MergeOnGreenListJson') 'pick-merge-on-green.ps1 parses the list through the lib'
Assert-True ($pickSrc -notmatch '\|\s*ConvertFrom-Json\)') 'and no longer pipes the payload into ConvertFrom-Json inside @()'
Assert-True ($pickSrc -match '\(skipped\)') 'a skipped record prints a line rather than vanishing'
Assert-True ($pickSrc -match 'none could be evaluated') 'and "armed, but no verdicts" is reported as the contradiction it is'

Write-Host ''
Write-Host 'Test-MergeOnGreenArmed' -ForegroundColor Cyan

Assert-True (Test-MergeOnGreenArmed -Record (New-PrRecord)) 'a record carrying the label is armed'
Assert-True (Test-MergeOnGreenArmed -Record (New-PrRecord -Labels @('prio-3', 'merge-when-green', 'minor'))) `
    'and it is found among other labels'
Assert-True (-not (Test-MergeOnGreenArmed -Record (New-PrRecord -Labels @('prio-3')))) 'a record without it is not armed'
Assert-True (-not (Test-MergeOnGreenArmed -Record (New-PrRecord -Labels @()))) 'nor is one with no labels at all'
Assert-True (-not (Test-MergeOnGreenArmed -Record $null)) 'and neither is $null'
# A field gh was never asked for is ABSENT, not empty -- the guard every payload reader in this tree
# carries, because absent is a throw under Set-StrictMode rather than a $false.
Assert-True (-not (Test-MergeOnGreenArmed -Record ([pscustomobject]@{ number = 1 }))) `
    'a record fetched without the labels field is not armed, rather than throwing'
# CASE MATTERS, like every other label comparison GitHub makes on the query side. A near-match is a
# different label, and treating it as the same one would arm on something nobody wrote.
Assert-True (-not (Test-MergeOnGreenArmed -Record (New-PrRecord -Labels @('Merge-When-Green')))) `
    'a differently-cased label is a different label'

Write-Host ''
Write-Host 'Get-MergeOnGreenPrVerdict -- the one path that answers Eligible=$true' -ForegroundColor Cyan

$ok = Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30
Assert-True $ok.Eligible 'armed, not a draft, MERGEABLE and every required check green -- eligible'
Assert-True ([bool]$ok.Reason) 'and the Reason is set on the accepting path too'

Write-Host ''
Write-Host 'Get-MergeOnGreenPrVerdict -- every refusal' -ForegroundColor Cyan

Assert-True (-not (Get-MergeOnGreenPrVerdict -Record $null -MergeBlockVerdict (New-Green)).Eligible) `
    'no record at all refuses'

$unarmed = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Labels @('prio-3')) -MergeBlockVerdict (New-Green)
Assert-True (-not $unarmed.Eligible) 'a green, mergeable, non-draft pull request NOBODY ARMED is refused'
Assert-True ($unarmed.Reason -match 'not armed') 'and the refusal says so in those words'

Assert-True (-not (Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Draft $true) -MergeBlockVerdict (New-Green)).Eligible) `
    'a draft is refused even when armed and green'

# A FORK'S PULL REQUEST IS REFUSED ON ITS OWN AXIS, not left to fail at the checkout. This repository
# is public, so anybody may open one; the label is out of a stranger's reach today, and "is the head ref
# in this repo" is a second, cheaper fact that does not depend on that staying true.
$fork = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -CrossRepo $true) -MergeBlockVerdict (New-Green)
Assert-True (-not $fork.Eligible) 'a cross-repository pull request is refused even when armed, mergeable and green'
Assert-True ($fork.Reason -match 'fork') 'and the refusal says why'

# A DIFF THAT EDITS A REPO-OWNED SEAM IS LEFT TO A SESSION -- issue #2338, SHRUNK by #2437. Since the
# runner ships from a TRUSTED tree (ship-pr.ps1's own -TrustedRoot), it no longer executes the branch's
# own copy of ship-pr.ps1, its libs, the workflow file or a consumer's plugin checkout at all -- so only
# the two files -TrustedRoot/-SeamRoot still cannot repoint (they are repo-owned, not portable) stay on
# this list.
foreach ($hit in @(
    'scripts/repo-config.ps1',        # Get-RepoName / Get-LintScript / Get-TestCommands / ...
    'scripts/lib/branch-info.ps1'     # the repo-owned branch-prefix table
)) {
    $v = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Files @('README.md', $hit)) -MergeBlockVerdict (New-Green)
    Assert-True (-not $v.Eligible) "a diff touching '$hit' is refused even when armed, mergeable and green"
    Assert-True ($v.Reason -like "*$hit*" -and $v.Reason -match 'session') '...and the refusal names the path and the way through'
}
Assert-True (-not (Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Files @('scripts\repo-config.ps1')) -MergeBlockVerdict (New-Green)).Eligible) `
    'a backslash spelling is the same path'
Assert-True (Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Files @('docs/scripts.md', 'plugins/dkj-repo-workflow/README.md')) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30).Eligible `
    'a path that merely NAMES scripts is not one -- the match is anchored on the directory'

Write-Host ''
Write-Host 'Get-MergeOnGreenExecutedPathHit -- fail-closed on every spelling git or a case-insensitive FS could deliver (Tycho #18, item 3)' -ForegroundColor Cyan

# THE THREAT MODEL: this predicate's own docstring says a PR touching either seam file loses only
# CURRENCY, never safety, because -TrustedRoot already stops either file's branch copy from ever being
# EXECUTED. So a variant this function fails to recognise does not let untrusted code run -- it lets the
# sweep silently merge a PR that should have been left to a session's judgement instead. Still a real
# finding: the function's own header says "FAIL-CLOSED ON AN INCOMPLETE LIST", and a guard whose stated
# posture is fail-closed should be fail-closed on the shape of the path too, not only on its count.
#
# EACH VARIANT BELOW IS SOMETHING THE REAL DATA SOURCE CAN ACTUALLY PRODUCE: `gh pr list --json files`
# reports a path exactly as git committed it, and git is case-SENSITIVE while the runner's own
# filesystem (windows-latest) is not -- so a PR that `git mv`s the seam file to a different case is a
# genuinely different git object carrying the SAME execution target once checked out there. A doubled
# slash or surrounding whitespace is defence in depth for the same reason the count check already fails
# closed: this function does not control what a caller hands it.
foreach ($variant in @(
    'Scripts/Repo-Config.ps1',          # git-legal case rename; same file on the runner's own FS
    'SCRIPTS/REPO-CONFIG.PS1',          # the same, upper-cased throughout
    'scripts//repo-config.ps1',         # a doubled separator
    ' scripts/repo-config.ps1 ',        # surrounding whitespace
    './scripts/repo-config.ps1',        # a leading './'
    '/scripts/repo-config.ps1',         # a leading '/'
    'SCRIPTS\Lib\Branch-Info.PS1',      # the SECOND seam file, backslash AND case together
    'scripts./repo-config.ps1',         # a trailing dot on a segment, which Win32 drops (#2553 review)
    'scripts/repo-config.ps1. '         # trailing dot and space on the leaf
)) {
    $v = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Files @('README.md', $variant)) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30
    Assert-True (-not $v.Eligible) "a diff touching '$variant' is refused -- same seam file, a different spelling"
}
# THE NEGATIVE CONTROLS: normalisation must not become OVER-eager and start matching a path that merely
# resembles the seam file. Anchored on the directory AND the exact filename, not a substring or prefix.
Assert-True (Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Files @('scripts/repo-config2.ps1')) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30).Eligible `
    'a different file that merely shares the stem is NOT a hit'
Assert-True (Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Files @('scripts/repo-config.ps1x')) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30).Eligible `
    'an extra trailing character is NOT a hit'
Assert-True (Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Files @('notscripts/repo-config.ps1')) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30).Eligible `
    'a directory that merely ENDS WITH "scripts" is NOT a hit'
Assert-True (Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Files @('../scripts/repo-config.ps1')) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30).Eligible `
    'a leading ../ is a genuinely different (and, for a repo-relative gh path, unreachable) path -- not stripped, not a hit'

# THE SHRINK ITSELF, ASSERTED POSITIVELY (issue #2437): every path the OLD four-prefix rule refused and
# the new two-file rule does not, is now ELIGIBLE -- because the runner ships from a trusted tree and no
# longer executes any of these from the branch at all.
foreach ($safeNow in @(
    'scripts/release/ship-pr.ps1',                          # ship-pr now runs from -TrustedRoot, not here
    'scripts/lib/gate-lib.ps1',                              # any other sibling lib, likewise
    'plugins/dkj-repo-workflow/scripts/lib/merge-on-green-lib.ps1', # the plugin mirror of the same code
    '.github/workflows/merge-on-green.yml'                  # workflow_run runs the DEFAULT branch's copy anyway
)) {
    $v = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Files @('README.md', $safeNow)) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30
    Assert-True $v.Eligible "a diff touching '$safeNow' is ELIGIBLE since #2437 -- the runner no longer executes it from the branch"
}

# THE ONE PREFIX THE SHRINK MUST NOT DROP (issue #2553). #2437 asserted '.workflow-scripts/...' ELIGIBLE
# in the loop above, and v5.8.0 shipped that way. But the CONSUMER runner adopt-ci-floor.ps1 scaffolds
# checks the pinned plugin tree out AT that path inside its PAT-bearing workspace and then checks the
# branch out in place, and git overwrites an ignored file on checkout. So a branch committing this path
# replaces the trusted ship-pr.ps1 and runs it with the push token. This is a SAFETY refusal.
foreach ($variant in @(
    '.workflow-scripts/plugins/dkj-repo-workflow/scripts/release/ship-pr.ps1', # the overwrite #2553 reproduced
    '.workflow-scripts/plugins/dkj-repo-workflow/scripts/ci/pick-merge-on-green.ps1',
    '.Workflow-Scripts/x.ps1',                                         # case: same dir on windows-latest
    '.workflow-scripts\plugins\x.ps1',                                 # backslash separators
    './.workflow-scripts/x.ps1',                                       # a leading './'
    '.workflow-scripts',                                               # a FILE of that name
    '.workflow-scripts./plugins/dkj-repo-workflow/scripts/release/ship-pr.ps1', # trailing dot: Win32 drops it (review)
    '.workflow-scripts /x.ps1',                                        # trailing space, same folding
    '.workflow-scripts::$INDEX_ALLOCATION/x.ps1',                      # an NTFS stream suffix on the dir
    'WORKFL~1/plugins/x.ps1'                                           # an 8.3 short name
)) {
    $v = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Files @('README.md', $variant)) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30
    Assert-True (-not $v.Eligible) "a diff touching '$variant' is refused -- the consumer runner's plugin checkout path (#2553)"
    Assert-True ($v.Reason -match 'plugin checkout path') "...and the refusal names the plugin checkout path for '$variant'"
}
foreach ($near in @('.workflow-scripts2/x.ps1', 'docs/.workflow-scripts/x.ps1', 'workflow-scripts/x.ps1',
        'IMG~1.JPG', 'notes~1.txt', 'archive~2020.zip', 'BACKUP~1/x.sql')) {  # a tilde-digit that is not this dir's 8.3 name
    Assert-True (Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Files @($near)) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30).Eligible `
        "'$near' only resembles the plugin checkout path and is NOT a hit"
}
# FAIL-CLOSED ON A LIST THAT DID NOT SHOW THE WHOLE DIFF: gh returns at most 100 files per record.
$truncated = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Files @('README.md') -ChangedFiles 150) -MergeBlockVerdict (New-Green)
Assert-True (-not $truncated.Eligible) 'a file list shorter than changedFiles is refused -- an unseen path is not a cleared one'
Assert-True ($truncated.Reason -match '1 of its changed files') '...and the refusal says how much it saw'
$noFiles = [pscustomobject]@{ number = 4; headRefName = 'feat/4-x'; isDraft = $false; mergeable = 'MERGEABLE'
    isCrossRepository = $false; labels = @([pscustomobject]@{ name = 'merge-when-green' }) }
Assert-True (-not (Get-MergeOnGreenPrVerdict -Record $noFiles -MergeBlockVerdict (New-Green)).Eligible) `
    'a record fetched without the files field is refused rather than cleared'
$ctrl = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Files @("scripts/x$([char]0x1b)[2J.ps1")) -MergeBlockVerdict (New-Green)
Assert-True ($ctrl.Reason -notmatch [char]0x1b) 'a control character in a pushed path never reaches the printed reason'

$conflicting = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Mergeable 'CONFLICTING') -MergeBlockVerdict (New-Green)
Assert-True (-not $conflicting.Eligible) 'CONFLICTING is refused'
Assert-True ($conflicting.Reason -match 'CONFLICTING') 'and the refusal names the state it read'
# UNKNOWN means "GitHub has not finished computing it", i.e. ask again -- which is what the next sweep
# is. Treating it as mergeable would start ship-pr against a branch that may never merge.
Assert-True (-not (Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Mergeable 'UNKNOWN') -MergeBlockVerdict (New-Green)).Eligible) `
    'UNKNOWN mergeability refuses rather than optimistically proceeding'
Assert-True (-not (Get-MergeOnGreenPrVerdict -Record ([pscustomobject]@{ number = 3; labels = @([pscustomobject]@{ name = 'merge-when-green' }) }) -MergeBlockVerdict (New-Green)).Eligible) `
    'a record fetched without the mergeable field refuses, rather than throwing'

Assert-True (-not (Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict $null).Eligible) `
    'an unreadable required-check state refuses'

$blocked = Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict ([pscustomobject]@{
    Blocked = $true; Reason = 'lint-en-tests failed'; UnfinishedRequired = @() })
Assert-True (-not $blocked.Eligible) 'a blocked required check refuses'
Assert-Equal 'lint-en-tests failed' $blocked.Reason 'and the verdict borrows the block reason verbatim rather than restating it'

# NOT BLOCKED IS NOT GREEN -- inbound #1549's hole, one caller over: a required check that has not
# REGISTERED yet fails nothing, so Blocked is $false while the certificate does not exist.
$pending = Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict ([pscustomobject]@{
    Blocked = $false; Reason = 'ok'; UnfinishedRequired = @('lint-en-tests') })
Assert-True (-not $pending.Eligible) 'a required check that has not finished refuses although nothing is blocked'
Assert-True ($pending.Reason -match 'lint-en-tests') 'and it names the check still to come'

Write-Host ''
Write-Host 'Get-MergeOnGreenPrVerdict against the REAL Get-MergeBlockVerdict' -ForegroundColor Cyan

$greenJson = '[{"name":"lint-en-tests","bucket":"pass","state":"SUCCESS","link":"https://x/actions/runs/1"}]'
$failJson  = '[{"name":"lint-en-tests","bucket":"fail","state":"FAILURE","link":"https://x/actions/runs/2"}]'
$pendJson  = '[{"name":"lint-en-tests","bucket":"pending","state":"IN_PROGRESS","link":"https://x/actions/runs/3"}]'

Assert-True (Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (Get-MergeBlockVerdict -RequiredChecksJson $greenJson) -GreenAgeMinutes 30).Eligible `
    'a genuinely green required payload, through the real verdict function, is eligible'
Assert-True (-not (Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (Get-MergeBlockVerdict -RequiredChecksJson $failJson)).Eligible) `
    'a failing one is refused'
Assert-True (-not (Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (Get-MergeBlockVerdict -RequiredChecksJson $pendJson)).Eligible) `
    'a still-running one is refused'
# AN UNREADABLE REQUIRED LIST REFUSES, and this is where the sweep parts company with ship-pr's step
# 3b on purpose: that step warns and ships on, because a repo with no ruleset has no certificate to
# protect. A sweep with nothing named has no green to wait for at all.
Assert-True (-not (Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (Get-MergeBlockVerdict -RequiredChecksJson '')).Eligible) `
    'an unreadable required-check list refuses -- there is no green to wait for'

Write-Host ''
Write-Host 'The settle window -- green is not yet orphaned (#2393)' -ForegroundColor Cyan

# SHIP-PR ARMS BEFORE ITS OWN WAIT, and the sweep is woken by the same CI completion that ends that wait.
# Without the window every ordinary ship would be handed to a second ship-pr while the live one merges.
$settle = Get-MergeOnGreenSettleMinutes
Assert-Equal 10 $settle 'the settle window is ten minutes'
$fresh = Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 2
Assert-True (-not $fresh.Eligible) 'green for two minutes is refused -- a live session is normally merging it'
Assert-True ($fresh.Reason -match 'settle window') 'and the refusal names the window, so the log reads as a wait'
Assert-True (-not (Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (New-Green)).Eligible) `
    'an age that was never passed refuses -- fail-closed, like every other unread fact'
Assert-True (Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (New-Green) -GreenAgeMinutes $settle).Eligible `
    'exactly the window is eligible'
Assert-True (-not (Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (New-Green) -GreenAgeMinutes ([double]::NaN)).Eligible) `
    'NaN refuses -- it compares false against the window and would otherwise read as settled'
Assert-True (-not (Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (New-Green) -GreenAgeMinutes ([double]::PositiveInfinity)).Eligible) `
    'and so does Infinity'
# THE CHEAPER DISQUALIFIERS STILL SPEAK FIRST: a red check must not be reported as a settle wait.
$redFresh = Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict ([pscustomobject]@{
    Blocked = $true; Reason = 'lint-en-tests failed'; UnfinishedRequired = @() }) -GreenAgeMinutes 1
Assert-Equal 'lint-en-tests failed' $redFresh.Reason 'a red check is reported as red, not as a settle wait'

Write-Host ''
Write-Host 'A hand-off skips the settle window (#4791)' -ForegroundColor Cyan

# --- #4791: a hand-off skips the settle window ---
# ship-pr -HandOff exits right after arming, so there is no live ship to race (#2393's reason for the
# window). The hand-off label says so; with it the window is 0, and every other refusal still holds.
$hoLabel = Get-MergeOnGreenHandOffLabel
Assert-Equal 'merge-on-green-handoff' $hoLabel 'the hand-off label is merge-on-green-handoff'

$hoGreen = New-Green
$hoRedReq = [pscustomobject]@{ Blocked = $true; Reason = 'lint-en-tests failed'; UnfinishedRequired = @() }
$hoPendReq = [pscustomobject]@{ Blocked = $false; Reason = 'ok'; UnfinishedRequired = @('lint-en-tests') }

$hoReady = Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $hoGreen -GreenAgeMinutes 1 -HandedOff
Assert-True $hoReady.Ready 'handed off: green for one minute is Ready'
Assert-Equal 0 $hoReady.Settle 'handed off: the settle window is 0'
$hoNot = Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $hoGreen -GreenAgeMinutes 1
Assert-True (-not $hoNot.Ready) 'without -HandedOff one minute is still not Ready'
Assert-True ($hoNot.Reason -match 'settle window') 'and without -HandedOff the Reason still names the window'
Assert-True ($null -ne $hoNot.SettleRemainingMinutes) 'and without -HandedOff SettleRemainingMinutes is still set'
Assert-True (-not (Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $null -GreenAgeMinutes 1 -HandedOff).Ready) `
    'handed off: an unreadable verdict is still not Ready'
Assert-True (-not (Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $hoRedReq -GreenAgeMinutes 1 -HandedOff).Ready) `
    'handed off: a blocked required check is still not Ready'
Assert-True (-not (Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $hoPendReq -GreenAgeMinutes 1 -HandedOff).Ready) `
    'handed off: an unfinished required check is still not Ready'
Assert-True (-not (Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $hoGreen -HandedOff).Ready) `
    'handed off: an age that was never passed is still not Ready'
Assert-True (-not (Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $hoGreen -GreenAgeMinutes ([double]::NaN) -HandedOff).Ready) `
    'handed off: NaN is still not Ready'
Assert-True (-not (Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $hoGreen -GreenAgeMinutes ([double]::PositiveInfinity) -HandedOff).Ready) `
    'handed off: Infinity is still not Ready'

$hoRecord = New-PrRecord -Labels @('merge-when-green', 'merge-on-green-handoff')
$hoVerdict = Get-MergeOnGreenPrVerdict -Record $hoRecord -MergeBlockVerdict $hoGreen -GreenAgeMinutes 1
Assert-True $hoVerdict.Eligible 'an armed + handed-off record green for one minute is Eligible'
Assert-True ($hoVerdict.Reason -match 'handed off') 'and its Reason says it was handed off'
$hoPlain = Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict $hoGreen -GreenAgeMinutes 1
Assert-True (-not $hoPlain.Eligible) 'the same record without the hand-off label is not Eligible'
Assert-True ($hoPlain.Reason -match 'settle window') 'and it is refused with the settle-window reason'
$hoNoArm = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Labels @('merge-on-green-handoff')) -MergeBlockVerdict $hoGreen -GreenAgeMinutes 1
Assert-True (-not $hoNoArm.Eligible) 'a hand-off label without the arm label is not Eligible -- the arm check refuses first'
Assert-True ($hoNoArm.Reason -match 'not armed') 'and the refusal is the not-armed one'
$hoCase = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Labels @('merge-when-green', 'Merge-On-Green-Handoff')) -MergeBlockVerdict $hoGreen -GreenAgeMinutes 1
Assert-True (-not $hoCase.Eligible) 'a wrong-case hand-off label gives no window skip'
Assert-True (-not (Get-MergeOnGreenPrVerdict -Record $hoRecord -MergeBlockVerdict $hoGreen).Eligible) `
    'handed off: an age that was never passed is still refused'
Assert-True (-not (Get-MergeOnGreenPrVerdict -Record $hoRecord -MergeBlockVerdict $hoRedReq -GreenAgeMinutes 1).Eligible) `
    'handed off: a red required check is still refused'

# The stranded verdict passes the same signal through.
$hoStrandFiles = @('README.md', 'scripts/repo-config.ps1')
$hoStrand = New-PrRecord -Labels @('merge-when-green', 'merge-on-green-handoff') -Files $hoStrandFiles
Assert-True (Get-MergeOnGreenStrandedVerdict -Record $hoStrand -MergeBlockVerdict $hoGreen -GreenAgeMinutes 1).Stranded `
    'a handed-off armed record touching an executed path, green for one minute, is stranded'
Assert-True (-not (Get-MergeOnGreenStrandedVerdict -Record (New-PrRecord -Files $hoStrandFiles) -MergeBlockVerdict $hoGreen -GreenAgeMinutes 1).Stranded) `
    'the same record without the hand-off label is not yet stranded at one minute'

Write-Host ''
Write-Host 'Get-RequiredGreenAgeMinutes -- when the LAST required check finished' -ForegroundColor Cyan

$now = [datetime]::new(2026, 9, 23, 20, 0, 0, [DateTimeKind]::Utc)
$twoJson = '[{"name":"a","bucket":"pass","completedAt":"2026-09-23T19:30:00Z"},{"name":"b","bucket":"pass","completedAt":"2026-09-23T19:45:00Z"}]'
Assert-Equal 15 (Get-RequiredGreenAgeMinutes -RequiredChecksJson $twoJson -Now $now) `
    'the age runs from the slowest required check, not the first'
Assert-Equal 15 (Get-RequiredGreenAgeMinutes -RequiredChecksJson $twoJson -Now $now.ToLocalTime()) `
    'and a local Now gives the same answer -- both sides are compared in UTC'
Assert-Equal $null (Get-RequiredGreenAgeMinutes -RequiredChecksJson '' -Now $now) 'an empty payload is unreadable'
Assert-Equal $null (Get-RequiredGreenAgeMinutes -RequiredChecksJson '[]' -Now $now) 'and so is an empty list'
Assert-Equal $null (Get-RequiredGreenAgeMinutes -RequiredChecksJson 'not json' -Now $now) 'and so is text that is not JSON'
Assert-Equal $null (Get-RequiredGreenAgeMinutes -RequiredChecksJson '[{"name":"a","bucket":"pass"}]' -Now $now) `
    'a payload fetched without completedAt is unreadable, rather than throwing'
# A PENDING CHECK REPORTS THE ZERO DATE, and reading it as a date would make every pending PR look
# two thousand years old -- the most settled pull request on the tracker.
Assert-Equal $null (Get-RequiredGreenAgeMinutes -RequiredChecksJson '[{"name":"a","bucket":"pending","completedAt":"0001-01-01T00:00:00Z"}]' -Now $now) `
    'the zero date of a pending check is unreadable, not ancient'

Write-Host ''
Write-Host 'Select-MergeOnGreenCandidate' -ForegroundColor Cyan

Assert-Equal $null (Select-MergeOnGreenCandidate -Verdicts @()) 'nothing armed yields no candidate'
Assert-Equal $null (Select-MergeOnGreenCandidate -Verdicts @(
    [pscustomobject]@{ Number = 5; Eligible = $false })) 'an armed-but-waiting pull request yields no candidate'
Assert-Equal 5 (Select-MergeOnGreenCandidate -Verdicts @(
    [pscustomobject]@{ Number = 5; Eligible = $true })).Number 'one eligible pull request is the candidate'
# LOWEST NUMBER, not newest -- so the oldest owed merge is never starved by a newer one arriving, and
# the same armed set always yields the same pick.
Assert-Equal 5 (Select-MergeOnGreenCandidate -Verdicts @(
    [pscustomobject]@{ Number = 9; Eligible = $true },
    [pscustomobject]@{ Number = 5; Eligible = $true },
    [pscustomobject]@{ Number = 7; Eligible = $true })).Number 'the lowest-numbered eligible pull request wins'
Assert-Equal 9 (Select-MergeOnGreenCandidate -Verdicts @(
    [pscustomobject]@{ Number = 5; Eligible = $false },
    [pscustomobject]@{ Number = 9; Eligible = $true })).Number 'and an ineligible lower number does not block a higher eligible one'

Write-Host ''
Write-Host 'Get-MergeOnGreenStrandedVerdict -- ready in every way but declined FOREVER on the executed-path reason (#2438)' -ForegroundColor Cyan

# THE ONE POSITIVE CASE: armed, not a draft, not a fork, the diff touches an executed path, the
# required check is green, and the green has stood for the settle window. Get-MergeOnGreenPrVerdict
# returns early on the executed-path check for such a record REGARDLESS of green/settle state (its own
# order, pinned above), so this is the one shape where Stranded can ever be $true.
$strandSettle = Get-MergeOnGreenSettleMinutes
$strandRecord = New-PrRecord -Files @('README.md', 'scripts/repo-config.ps1')
$strandHit = Get-MergeOnGreenExecutedPathHit -Record $strandRecord
Assert-True ([bool]$strandHit) 'sanity: the fixture record really does touch an executed path'

$stranded = Get-MergeOnGreenStrandedVerdict -Record $strandRecord -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30
Assert-True $stranded.Stranded 'armed + executed-path hit + green + settled -- stranded'
# THE REASON IS REUSED, NOT RE-DERIVED (this function's whole point): the exact string
# Get-MergeOnGreenExecutedPathHit composes, so a wording change to that function cannot drift the two
# apart without this failing.
Assert-Equal "$strandHit -- ship it from a session" $stranded.Reason `
    'the Reason is the SAME STRING Get-MergeOnGreenExecutedPathHit composes -- no drift'
Assert-True ($stranded.Reason -like '*scripts/repo-config.ps1*') 'and it carries the path'

# NOT ARMED: the verdict declines with a DIFFERENT Reason ("not armed: ..."), so the identity check
# fails and this is never read as stranded, however ready everything else is.
$notArmed = Get-MergeOnGreenStrandedVerdict -Record (New-PrRecord -Labels @('prio-3') -Files @('README.md', 'scripts/repo-config.ps1')) `
    -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30
Assert-True (-not $notArmed.Stranded) 'not armed -- not stranded, even with an executed-path hit, green and settled'
Assert-Equal '' $notArmed.Reason 'and the Reason is empty on the not-stranded path'

Assert-True (-not (Get-MergeOnGreenStrandedVerdict -Record (New-PrRecord -Draft $true -Files @('README.md', 'scripts/repo-config.ps1')) `
    -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30).Stranded) `
    'a draft is not stranded -- the verdict declines on a different reason'
Assert-True (-not (Get-MergeOnGreenStrandedVerdict -Record (New-PrRecord -CrossRepo $true -Files @('README.md', 'scripts/repo-config.ps1')) `
    -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30).Stranded) `
    'a fork pull request is not stranded -- the verdict declines on a different reason'

# NO EXECUTED-PATH HIT AT ALL: the first gate returns immediately, before the verdict is even asked.
Assert-True (-not (Get-MergeOnGreenStrandedVerdict -Record (New-PrRecord) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30).Stranded) `
    'a diff touching nothing the runner executes is never stranded -- the sweep can take it'

# THE REQUIRED-CHECK STATE: only a genuinely green, finished, settled check strands a pull request --
# anything short of that is a pull request that may still become eligible on its own.
Assert-True (-not (Get-MergeOnGreenStrandedVerdict -Record $strandRecord -MergeBlockVerdict $null -GreenAgeMinutes 30).Stranded) `
    'an unreadable required-check state is not stranded -- fail-closed, same reading as the picker'
$redReq = [pscustomobject]@{ Blocked = $true; Reason = 'lint-en-tests failed'; UnfinishedRequired = @() }
Assert-True (-not (Get-MergeOnGreenStrandedVerdict -Record $strandRecord -MergeBlockVerdict $redReq -GreenAgeMinutes 30).Stranded) `
    'a red required check is not stranded -- it may still turn green on its own'
$pendReq = [pscustomobject]@{ Blocked = $false; Reason = 'ok'; UnfinishedRequired = @('lint-en-tests') }
Assert-True (-not (Get-MergeOnGreenStrandedVerdict -Record $strandRecord -MergeBlockVerdict $pendReq -GreenAgeMinutes 30).Stranded) `
    'a required check that has not finished is not stranded -- it may still go green'

# THE SETTLE WINDOW, INCLUDING ITS BOUNDARY (#2393's own window, asked one caller over): a green that
# has not yet settled may still be a live ship's own merge in progress.
Assert-True (-not (Get-MergeOnGreenStrandedVerdict -Record $strandRecord -MergeBlockVerdict (New-Green)).Stranded) `
    'an age that was never passed is not stranded -- fail-closed, like the picker'
Assert-True (-not (Get-MergeOnGreenStrandedVerdict -Record $strandRecord -MergeBlockVerdict (New-Green) -GreenAgeMinutes ([double]::NaN)).Stranded) `
    'NaN is not stranded'
Assert-True (-not (Get-MergeOnGreenStrandedVerdict -Record $strandRecord -MergeBlockVerdict (New-Green) -GreenAgeMinutes ([double]::PositiveInfinity)).Stranded) `
    'and neither is Infinity'
Assert-True (-not (Get-MergeOnGreenStrandedVerdict -Record $strandRecord -MergeBlockVerdict (New-Green) -GreenAgeMinutes ($strandSettle - 1)).Stranded) `
    'one minute short of the settle window -- not yet stranded, a live ship may still be merging it'
Assert-True (Get-MergeOnGreenStrandedVerdict -Record $strandRecord -MergeBlockVerdict (New-Green) -GreenAgeMinutes $strandSettle).Stranded `
    'exactly the settle window -- stranded'

Write-Host ''
Write-Host 'Test-MergeOnGreenRequiredChecksSettled -- the shared block both verdicts now call (#2438, Victor)' -ForegroundColor Cyan

Assert-True (Test-FunctionDefined 'Test-MergeOnGreenRequiredChecksSettled') `
    'Test-MergeOnGreenRequiredChecksSettled is defined -- the extraction landed'

$rUnread = Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $null -GreenAgeMinutes 30
Assert-True (-not $rUnread.Ready) 'an unreadable required-check state is not Ready'
Assert-Equal 'the required-check state could not be read' $rUnread.Reason `
    'the exact sentence Get-MergeOnGreenPrVerdict printed for this case before the extraction'

$rBlocked = Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $redReq -GreenAgeMinutes 30
Assert-True (-not $rBlocked.Ready) 'a blocked required check is not Ready'
Assert-Equal 'lint-en-tests failed' $rBlocked.Reason 'and it borrows the block Reason verbatim, same as before the extraction'

$rPending = Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $pendReq -GreenAgeMinutes 30
Assert-True (-not $rPending.Ready) 'a required check that has not finished is not Ready'
Assert-True ($rPending.Reason -match 'lint-en-tests') 'and it names the check still to come, same as before the extraction'

$rNoAge = Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict (New-Green)
Assert-True (-not $rNoAge.Ready) 'an age that was never passed is not Ready -- fail-closed'
Assert-Equal 'when the required checks finished could not be read, so it cannot be told from a live ship' $rNoAge.Reason `
    'the exact sentence Get-MergeOnGreenPrVerdict printed for an unreadable age before the extraction'

Assert-True (-not (Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict (New-Green) -GreenAgeMinutes ([double]::NaN)).Ready) `
    'NaN is not Ready -- it compares false against the window and would otherwise read as settled'
Assert-True (-not (Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict (New-Green) -GreenAgeMinutes ([double]::PositiveInfinity)).Ready) `
    'and neither is Infinity'

$rShort = Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict (New-Green) -GreenAgeMinutes ($strandSettle - 1)
Assert-True (-not $rShort.Ready) 'one minute short of the settle window -- not yet Ready'
Assert-True ($rShort.Reason -match 'settle window') 'and the Reason names the window, same wording as before the extraction'

$rExact = Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict (New-Green) -GreenAgeMinutes $strandSettle
Assert-True $rExact.Ready 'exactly the settle window -- Ready'
Assert-Equal '' $rExact.Reason 'and the Reason is empty on the Ready path'
Assert-Equal $strandSettle $rExact.Settle 'and Settle always reports the window, so a caller need not ask Get-MergeOnGreenSettleMinutes a second time'

Write-Host ''
Write-Host "Get-MergeOnGreenPrVerdict's own check order is unchanged by the extraction (#2438)" -ForegroundColor Cyan

# EVERY REASON Get-MergeOnGreenPrVerdict PRINTS FOR THIS BLOCK IS THE SHARED HELPER'S OWN, so the two
# cannot drift apart without one of these failing -- fed the SAME inputs both ways.
Assert-Equal (Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $null).Reason `
    (Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict $null).Reason `
    "unreadable: Get-MergeOnGreenPrVerdict's Reason is exactly Test-MergeOnGreenRequiredChecksSettled's"
Assert-Equal (Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $redReq -GreenAgeMinutes 1).Reason `
    (Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict $redReq -GreenAgeMinutes 1).Reason `
    'blocked: same Reason through both callers'
Assert-Equal (Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict $pendReq -GreenAgeMinutes 1).Reason `
    (Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict $pendReq -GreenAgeMinutes 1).Reason `
    'pending: same Reason through both callers'
Assert-Equal (Test-MergeOnGreenRequiredChecksSettled -MergeBlockVerdict (New-Green) -GreenAgeMinutes ($strandSettle - 1)).Reason `
    (Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (New-Green) -GreenAgeMinutes ($strandSettle - 1)).Reason `
    'not-yet-settled: same Reason through both callers'

# AND THE CHEAPER DISQUALIFIERS -- armed/draft/fork -- STILL RUN BEFORE THIS BLOCK, exactly as pinned
# above: a draft or an unarmed record never reaches Test-MergeOnGreenRequiredChecksSettled at all, so its
# Reason (about the required-check state) is never what a caller sees for one of those. Re-run here,
# against the now-refactored function, to confirm the extraction did not reorder anything.
Assert-True ((Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Draft $true) -MergeBlockVerdict $null).Reason -notmatch 'required-check') `
    'a draft still refuses on being a draft, not on the (unreachable) required-check block'
Assert-True ((Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Labels @('prio-3')) -MergeBlockVerdict $null).Reason -match 'not armed') `
    'an unarmed record still refuses on not being armed, not on the (unreachable) required-check block'

Write-Host ''
Write-Host 'The two halves of the handshake name the same label' -ForegroundColor Cyan

# THE WHOLE POINT OF THE CONSTANT. ship-pr.ps1 WRITES the label and pick-merge-on-green.ps1 READS it;
# a second spelling anywhere would produce armed pull requests no sweep can see, and nothing would
# report it. Both must reach it through the lib rather than typing it.
$shipRaw = Get-Content -LiteralPath $ShipPath -Raw
$pickRaw = Get-Content -LiteralPath $ScriptPath -Raw
Assert-True ($shipRaw -match 'Get-MergeOnGreenArmLabel') 'ship-pr.ps1 reaches the label through the lib'
Assert-True ($pickRaw -match 'Get-MergeOnGreenArmLabel') 'pick-merge-on-green.ps1 reaches the label through the lib'
Assert-True ($shipRaw -match [regex]::Escape('..\lib\merge-on-green-lib.ps1')) 'and ship-pr.ps1 dot-sources it'
Assert-True ($pickRaw -match 'completedAt') 'the picker asks gh for completedAt -- without it every pull request reads as unsettled'
Assert-True ($pickRaw -match '-GreenAgeMinutes') 'and hands the age to the verdict'

Write-Host ''
Write-Host "ship-pr arms BEFORE its wait, not only on a CI refusal (#2393)" -ForegroundColor Cyan

# STRUCTURAL, SAID TO BE SO: the arming is inline in ship-pr.ps1 and drives gh. What can be held from
# here is the ORDER -- the arm call precedes step 3's heading, so a process that dies mid-watch or a
# step-3b refusal has already armed -- and that the two judgement gates disarm.
$armAt   = $shipRaw.IndexOf('$script:ShipArmed = Set-ShipMergeOnGreenArm')
$step3At = $shipRaw.IndexOf('# --- Step 3: wait for the required CI check')
Assert-True ($armAt -gt 0 -and $step3At -gt 0 -and $armAt -lt $step3At) 'ship-pr arms before step 3 starts waiting on CI'
Assert-True ($shipRaw -match "(?s)if \(-not \`$NoMerge\) \{\s*\`$armLabel = Get-MergeOnGreenArmLabel\s*.{0,600}?\`$script:ShipArmed = Set-ShipMergeOnGreenArm") `
    'and not under -NoMerge'

Write-Host ''
Write-Host "ship-pr promises the sweep only where the sweep can keep it (#2436)" -ForegroundColor Cyan

# THE SAME PREDICATE ON BOTH SIDES: whatever the picker refuses as executed-path, ship-pr's helper must
# refuse with the identical reason, fed the `gh pr view --json files,changedFiles` shape ship-pr reads.
foreach ($case in @(
    @{ Files = @('README.md', 'scripts/tests/bootstrap-drift.tests.ps1') },   # #2433's shape
    @{ Files = @('.github/workflows/reusable-branch-entry.yml') },            # #2435's shape
    @{ Files = @('README.md', 'dkj-policy/fix-1-x.md') },                     # a docs PR the sweep can ship
    @{ Files = @('README.md'); ChangedFiles = 150 }                           # a list that did not show the whole diff
)) {
    $rec = if ($case.ContainsKey('ChangedFiles')) { New-PrRecord -Files $case.Files -ChangedFiles $case.ChangedFiles } else { New-PrRecord -Files $case.Files }
    $json = [pscustomobject]@{ files = $rec.files; changedFiles = $rec.changedFiles } | ConvertTo-Json -Depth 5 -Compress
    Assert-Equal (Get-MergeOnGreenExecutedPathHit -Record $rec) (Get-MergeOnGreenSweepRefusal -FilesJson $json) `
        "ship-pr's refusal and the picker's agree for [$($case.Files -join ', ')]"
}
Assert-Equal '' (Get-MergeOnGreenSweepRefusal -FilesJson '{"files":[{"path":"README.md"}],"changedFiles":1}') `
    'a diff the runner never executes gets no refusal -- the sweep promise stands'
Assert-True ((Get-MergeOnGreenSweepRefusal -FilesJson '{"files":[{"path":"scripts/repo-config.ps1"}],"changedFiles":1}') -match 'scripts/repo-config\.ps1') `
    'an executed-path diff is refused, naming the path'
# FAIL-CLOSED LIKE THE PICKER: a promise this run could not confirm is the defect being repaired.
Assert-True ((Get-MergeOnGreenSweepRefusal -FilesJson '') -match 'could not be read') 'an unread payload refuses the promise'
Assert-True ((Get-MergeOnGreenSweepRefusal -FilesJson 'not json') -match 'could not be read') 'and so does one that is not JSON'

# STRUCTURAL: both promise sites branch on the refusal, which is read before the arm call.
$refusalAt = $shipRaw.IndexOf('Get-MergeOnGreenSweepRefusal -FilesJson')
Assert-True ($refusalAt -gt 0 -and $refusalAt -lt $armAt) 'ship-pr reads the sweep refusal before it arms'
Assert-True ($shipRaw -match "'--json', 'files,changedFiles(,labels)?'") 'from the same two fields the picker judges'
Assert-True ($shipRaw -match '(?s)if \(\$script:SweepRefusal\) \{[^}]*will NOT finish it[^}]*\} else \{[^}]*the merge-on-green sweep does once') `
    'the arm message promises the sweep only when there is no refusal'
Assert-True ($shipRaw -match '(?s)if \(\$script:SweepRefusal\) \{[^}]*will NOT finish it[^}]*\} else \{[^}]*the merge-on-green sweep finishes it') `
    'and so does the CI-refusal message'
Assert-True ($shipRaw -notmatch [regex]::Escape("'--add-label', `$armLabel")) `
    'the old inline arming in the CI-refusal branch is gone -- the label is written through Set-ShipMergeOnGreenArm only'
Assert-True ($shipRaw -match "Remove-ShipMergeOnGreenArmForJudgement -Gate 'step-list gate'") 'the step-list gate disarms -- only a commit clears it'
Assert-True ($shipRaw -match "Remove-ShipMergeOnGreenArmForJudgement -Gate 'DEPLOY lock'") 'and so does the DEPLOY lock'
Assert-True ($shipRaw -match "Remove-ShipMergeOnGreenArmForJudgement -Gate 'merge refusal from GitHub'") 'and so does a 4xx from gh pr merge'
Assert-True ($shipRaw -match "Remove-ShipMergeOnGreenArmForJudgement -Gate 'stale-CI check") `
    'and so does a required check with no Actions run behind it -- the sweep would re-pick it forever'

Write-Host ''
Write-Host "ship-pr's on-the-trunk resume (#2319's third precondition)" -ForegroundColor Cyan

# STRUCTURAL ASSERTS, AND SAID TO BE SO. The resume is inline in ship-pr.ps1 -- it reads HEAD, the
# tracker and the working tree, and drives `git checkout` -- so there is no pure function here to hand
# a payload to, and a suite that faked one would be asserting on its own stand-in. What CAN be held
# from here is that the three conditions the block is built on are still written into it, and that the
# refusal survived rather than being replaced. The behaviour itself is covered by nothing, which is a
# test gap named rather than papered over.
Assert-True ($shipRaw -match 'resumeCandidates\.Count -eq 1') `
    'the resume acts on exactly ONE candidate -- two is a question this script cannot ask'
Assert-True ($shipRaw -match "'status', '--porcelain'") `
    'and only on a clean tree -- a checkout carries uncommitted work across with it'
Assert-True ($shipRaw -match 'resumeCandidates\[0\]\.Note') `
    'and only for a branch name ref-print-lib will already put on a command line'
# THE REFUSAL IS STILL THERE, now conditional on the resume not having happened. A resume that cannot
# run must leave the message #1620 built, byte for byte.
Assert-True ($shipRaw -match 'You are on main; ship-pr runs from a branch\.\$resumeNote') `
    'the #1620 refusal survives unchanged for every case the resume declines'

Write-Host ''
Write-Host 'The runner, and what it must never do' -ForegroundColor Cyan

Assert-True (Test-Path -LiteralPath $FlowPath) '.github/workflows/merge-on-green.yml exists'
$flowRaw = Get-Content -LiteralPath $FlowPath -Raw
# THE MERGE MUST BE MADE BY THE PAT. A push CAUSED BY the job-scoped GITHUB_TOKEN starts no workflow
# runs, so a GITHUB_TOKEN merge would silence ci.yml on the trunk, fold-on-merge.yml and
# verify-resolved.yml in one go -- the unobserved-merge state those runners exist to close.
Assert-True ($flowRaw -match 'GH_TOKEN:\s*\$\{\{\s*secrets\.FOLD_PUSH_TOKEN\s*\}\}') `
    'the ship step authenticates gh as FOLD_PUSH_TOKEN, so its merge push still triggers the trunk runners'
Assert-True ($flowRaw -match 'ship-pr\.ps1') 'and it ships by running ship-pr.ps1 rather than by re-deriving its gates'
# THE ONE FLAG PAIR THIS JOB MUST NOT OMIT. ship-pr's step 1 calls open-pr.ps1 even for an already-open
# pull request -- it skips only the `gh pr create` -- so without these the runner re-runs the whole
# local suite pool it was started BECAUSE the green certificate already covers. Passed EXPLICITLY here
# even though -TrustedRoot now forces both structurally (issue #2437, condition (c)) -- belt and brace,
# and the explicit flags are what this run used to rely on alone before that force existed.
Assert-True ($flowRaw -match 'ship-pr\.ps1\s+-TrustedRoot\s+\([^)]*\)\s+-SkipLint\s+-SkipTests') `
    'it ships from -TrustedRoot AND skips the local gates, which the green required check has already run on this same commit'
# STEP 3B WALKS FIRST-PARENT HISTORY, so a shallow clone would truncate the walk in the one direction a
# staleness gate must not err in. Cheap sweeps stay shallow; the ship step deepens first.
Assert-True ($flowRaw -match 'fetch --unshallow') 'the ship step deepens the clone before ship-pr walks the trunk'
Assert-True ($flowRaw -match "set-branches origin") 'and widens the refspec first, since actions/checkout narrowed it to one branch'
# THE BRANCH NAME NEVER REACHES A SHELL BODY THROUGH ${{ }}. It is the one attacker-influenced value
# in the file: anyone who can open a pull request chooses it.
Assert-True ($flowRaw -notmatch '(?m)^\s+git checkout \$\{\{') 'the branch is not interpolated into the checkout command line'
Assert-True ($flowRaw -match 'SHIP_BRANCH:') 'it arrives through env: instead'
Assert-True ($flowRaw -match 'cancel-in-progress:\s*false') 'an in-flight sweep is never cancelled -- it merges and folds'

Write-Host ''
Write-Host 'Two separate checkouts, neither carrying a persisted token (issue #2437)' -ForegroundColor Cyan

# TWO actions/checkout STEPS IN THE SHIP JOB, ONE PER TREE -- not one checkout switched in place, which is
# the exact shape #2338 was measured on. Since #4440 the pick and the merged-result check are jobs of their
# own, each with one checkout, so the count is taken on the ship job's block and on the file separately.
$shipJobMatch = [regex]::Match($flowRaw, '(?ms)^  merge-on-green:\s*\n.*?(?=^  [A-Za-z][\w-]*:\s*$|\z)')
Assert-True $shipJobMatch.Success 'the ship job (merge-on-green) is found as its own block'
$shipJob = $shipJobMatch.Value
$checkoutCount = @([regex]::Matches($shipJob, 'uses:\s*actions/checkout@')).Count
Assert-True ($checkoutCount -eq 2) "exactly two actions/checkout steps in the ship job ($checkoutCount found)"
$fileCheckoutCount = @([regex]::Matches($flowRaw, 'uses:\s*actions/checkout@')).Count
Assert-True ($fileCheckoutCount -eq 7) "seven actions/checkout steps in the file: pick, merged-result, the batch job's two (#4789), the sweep-batches job's one (#5040) and the ship job's two ($fileCheckoutCount found)"
Assert-True ($flowRaw -match "path:\s*trusted-main") 'the trunk is checked out into its own directory'
Assert-True ($flowRaw -match "path:\s*pr-branch") 'the PR head is checked out into a SEPARATE directory'
# NEITHER TREE PERSISTS A CREDENTIAL TO DISK -- both checkouts opt out, so a git config on either tree
# never carries a static, on-disk copy of any token. Anchored to the start of the LINE so a comment
# merely discussing "persist-credentials: false" is not counted as a second YAML key.
$persistFalseCount = @([regex]::Matches($flowRaw, '(?m)^\s+persist-credentials:\s*false\s*$')).Count
Assert-True ($persistFalseCount -eq $fileCheckoutCount) "every checkout sets persist-credentials: false ($persistFalseCount of $fileCheckoutCount)"
Assert-True ($flowRaw -notmatch "with:\s*\n\s*ref:\s*main\s*\n\s*token:") `
    'the trusted-trunk checkout does not pair a static FOLD_PUSH_TOKEN with an on-disk persisted credential'
# THE PR'S OWN HEAD IS NAMED BY THE PICKER'S OUTPUT, IN A with: FIELD (a parameter to the checkout
# action, not text folded into a shell body) -- the ${{ }}-in-run: hazard the file's own comments warn
# about does not apply to a `with:` input.
Assert-True ($shipJob -match "ref:\s*\`$\{\{\s*needs\.pick\.outputs\.branch\s*\}\}") `
    'the PR branch checkout''s ref: comes from the picker''s own output'
# THE PUSH CREDENTIAL IS EPHEMERAL (environment-only), not a second persisted one.
Assert-True ($flowRaw -match 'GIT_CONFIG_COUNT') 'the ship step supplies an ephemeral git credential rather than a second persisted one'
Assert-True ($flowRaw -match 'GIT_CONFIG_KEY_0') 'naming the extraheader config key'
Assert-True ($flowRaw -match 'GIT_CONFIG_VALUE_0') 'and its value, built from GH_TOKEN at runtime'
# THE DEPARTURE FROM SEBASTIAN'S LITERAL WORDING IS NAMED IN THE FILE ITSELF, not silently substituted.
Assert-True ($flowRaw -match 'DELIBERATE DEPARTURE') `
    'the choice to apply one ephemeral credential to both trees, rather than a persisted one on trusted-main alone, is named in-file'
Assert-True ($flowRaw -match '-TrustedRoot') 'ship-pr.ps1 is invoked in trusted-tree mode'

Write-Host ''
Write-Host "The 'Ship it' step's GIT_CONFIG_* triplet is internally consistent (Tycho #18, item 1)" -ForegroundColor Cyan

# ISOLATE THE STEP'S run: BODY, so a KEY_n/VALUE_n belonging to some OTHER step (there is none today,
# but nothing stops a future workflow edit from adding one) is never folded into this count. Anchored on
# the step's own name, to the next top-level '- name:' at the same indentation, or the end of the file.
$shipStepMatch = [regex]::Match($flowRaw, '(?ms)^\s{6}- name:\s*Ship it.*?(?=\r?\n\s{6}- name:|\z)')
Assert-True $shipStepMatch.Success "the 'Ship it' step is found as its own block"
$shipStep = $shipStepMatch.Value

# GIT_CONFIG_COUNT IS THE CONTRACT: git reads exactly this many KEY_n/VALUE_n pairs (0..COUNT-1) and
# silently ignores anything past it -- a KEY_1 left behind while COUNT stayed '1' is a no-op, not a
# second credential, and nothing would say so.
$countMatch = [regex]::Match($shipStep, "\`$env:GIT_CONFIG_COUNT\s*=\s*'(\d+)'")
Assert-True $countMatch.Success 'GIT_CONFIG_COUNT is assigned a literal integer'
$declaredCount = [int]$countMatch.Groups[1].Value
Assert-True ($declaredCount -ge 1) 'the declared count is at least one -- a credential this step exists to supply'

$keyIndices = @([regex]::Matches($shipStep, '\$env:GIT_CONFIG_KEY_(\d+)\s*=') | ForEach-Object { [int]$_.Groups[1].Value } | Sort-Object -Unique)
$valueIndices = @([regex]::Matches($shipStep, '\$env:GIT_CONFIG_VALUE_(\d+)\s*=') | ForEach-Object { [int]$_.Groups[1].Value } | Sort-Object -Unique)
$expectedIndices = @(0..($declaredCount - 1))

Assert-Equal ($expectedIndices -join ',') ($keyIndices -join ',') `
    "GIT_CONFIG_KEY_n exists for exactly indices 0..COUNT-1 ($declaredCount declared) -- no gap, no orphan"
Assert-Equal ($expectedIndices -join ',') ($valueIndices -join ',') `
    "GIT_CONFIG_VALUE_n exists for exactly indices 0..COUNT-1 ($declaredCount declared) -- no gap, no orphan"
Assert-Equal $keyIndices.Count $valueIndices.Count 'every KEY_n has a matching VALUE_n and vice versa'

# EVERY KEY NAME HAS THE SHAPE git config ITSELF REQUIRES (section.subsection.key, or section.key) --
# 'not-a-valid-key' is refused by git with "key does not contain a section" (verified locally in the
# honouring test below). A malformed key here would silently configure nothing, so the push credential
# ship-pr's fold needs would simply not be there.
foreach ($m in [regex]::Matches($shipStep, "\`$env:GIT_CONFIG_KEY_\d+\s*=\s*'([^']+)'")) {
    $key = $m.Groups[1].Value
    Assert-True ($key -match '^[A-Za-z][A-Za-z0-9-]*\..+\.[A-Za-z][A-Za-z0-9-]*$') `
        "GIT_CONFIG_KEY '$key' has the section.subsection.key shape git config requires"
}
Assert-True ($shipStep -match "GIT_CONFIG_KEY_0\s*=\s*'http\.https://github\.com/\.extraheader'") `
    'the one key configured today is the documented per-URL extraheader override'

Write-Host ''
Write-Host 'Neither checkout step is handed a token: (Tycho #18, item 1)' -ForegroundColor Cyan

# EVERY actions/checkout STEP'S OWN BLOCK, generically -- not just the two named ones above, so a THIRD
# checkout added later is covered without anyone extending this list.
$checkoutBlocks = @([regex]::Matches($flowRaw, '(?ms)uses:\s*actions/checkout@.*?(?=\r?\n\s{6}- name:|\z)'))
Assert-True ($checkoutBlocks.Count -eq $fileCheckoutCount) "every actions/checkout step is found as a block ($($checkoutBlocks.Count))"
foreach ($cb in $checkoutBlocks) {
    $pathMatch = [regex]::Match($cb.Value, 'path:\s*(\S+)')
    $label = if ($pathMatch.Success) { $pathMatch.Groups[1].Value } else { '(unnamed)' }
    Assert-True ($cb.Value -notmatch '(?m)^\s+token:\s') "the '$label' checkout's with: block carries no token: input"
}

Write-Host ''
Write-Host 'The merged-result job: token-free, docs-only, and read by the ship only as a verdict (issue #4440)' -ForegroundColor Cyan

$mrJobMatch = [regex]::Match($flowRaw, '(?ms)^  merged-result:\s*\n.*?(?=^  [A-Za-z][\w-]*:\s*$|\z)')
Assert-True $mrJobMatch.Success 'the merged-result job is found as its own block'
$mrJob = $mrJobMatch.Value
# A SEPARATE JOB IS A SEPARATE RUNNER: a step beside the ship could rewrite trusted-main on the shared disk.
Assert-True ($shipJob -notmatch 'check-plugin-integrity\.ps1|check-always-on-budget\.ps1') 'the ship job runs neither cross-file check itself'
Assert-True ($mrJob -notmatch 'secrets\.') 'the merged-result job references no secret'
Assert-True ($mrJob -match '(?m)^    permissions:\s*\n\s+contents: read\s*\n\s+outputs:') 'and its token is narrowed to contents: read and nothing else'
Assert-True ($mrJob -match '(?m)^    needs: pick\s*$') 'it runs after the pick'
Assert-True ($mrJob -match 'ref:\s*\$\{\{\s*needs\.pick\.outputs\.sha\s*\}\}') 'it checks out the picked COMMIT, not the branch name'
Assert-True ($mrJob -match 'PICKED_SHA:\s*\$\{\{\s*needs\.pick\.outputs\.sha\s*\}\}' -and $mrJob -notmatch '(?m)^\s+run:.*\$\{\{') 'the SHA reaches the shell through env:, never through ${{ }} in run:'
# NOTHING THE PR WROTE AS CODE RUNS: the non-.md refusal comes before the merge and before either check.
$mdAt = $mrJob.IndexOf("EndsWith('.md'"); $mergeAt = $mrJob.IndexOf('merge --no-edit'); $lintAt = $mrJob.IndexOf('-File scripts/lint/check-plugin-integrity.ps1')
Assert-True ($mdAt -gt 0 -and $mdAt -lt $mergeAt -and $mergeAt -lt $lintAt) 'a PR touching any non-.md path is answered skip before anything is merged or run'
Assert-True ($mrJob -match 'diff --raw -M' -and $mrJob -match "120000\|160000") 'it reads the modes, so a symlink or submodule named *.md is refused too'
Assert-True ($mrJob -match '-File scripts/lint/check-always-on-budget\.ps1') 'and both cross-file checks run on the merged result'
# A BOM ON THE FIRST KEY WOULD TURN EVERY PASS INTO NO VERDICT: Windows PowerShell's Out-File utf8 writes one.
Assert-True ($mrJob -notmatch '\|\s*Out-File' -and $mrJob -match 'UTF8Encoding \$false') 'its outputs are written without a BOM'
Assert-True ($mrJob -match 'verdict=\$Verdict' -and $mrJob -match 'head=\$env:PICKED_SHA' -and $mrJob -match 'main=\$main') 'it hands over the verdict and the SHA pair it was reached on'

Assert-True ($shipJob -match '(?m)^    needs: \[pick, merged-result, batch\]\s*$') 'the ship job waits for all three'
Assert-True ($shipJob -match '(?m)^    if: \$\{\{ !cancelled\(\) && needs\.pick\.result == ''success'' && needs\.pick\.outputs\.picked == ''true'' \}\}\s*$') `
    'and is not held by a failed or skipped merged-result job -- no verdict is a lap, not a stalled merge'
foreach ($k in @('verdict', 'head', 'main')) {
    Assert-True ($shipStep -match ("DKJ_MERGED_RESULT_$($k.ToUpper()):\s*\`$\{\{\s*needs\.merged-result\.outputs\.$k\s*\}\}")) "the Ship it step hands ship-pr the merged-result $k through env:"
}

Write-Host ''
Write-Host 'The batch job: builds from the trusted tree, pushes with an ephemeral PAT, never ships (issue #4789)' -ForegroundColor Cyan

$batchJobMatch = [regex]::Match($flowRaw, '(?ms)^  batch:\s*\n.*?(?=^  [A-Za-z][\w-]*:\s*$|\z)')
Assert-True $batchJobMatch.Success 'the batch job is found as its own block'
$batchJob = $batchJobMatch.Value
Assert-True ($batchJob -match '(?m)^    needs: pick\s*$') 'it runs after the pick'
Assert-True ($batchJob -match 'trusted-main/scripts/ci/build-merge-batch\.ps1') 'it runs the builder out of the trusted trunk'
Assert-True ($batchJob -notmatch 'ship-pr\.ps1') 'and never ships anything itself'
Assert-True ($batchJob -match 'BATCH_CANDIDATES:\s*\$\{\{\s*needs\.pick\.outputs\.batch\s*\}\}' -and $batchJob -notmatch '(?m)^\s+run:.*\$\{\{') 'the candidate list reaches the shell through env:, never through ${{ }} in run:'
Assert-True ($batchJob -match 'BATCH_PUSH_TOKEN:\s*\$\{\{\s*secrets\.FOLD_PUSH_TOKEN\s*\}\}' -and $batchJob -notmatch 'GIT_CONFIG_') 'the PAT reaches the builder by env:, which lays it on for the push alone -- no job-wide credential'
Assert-True ($shipJob -match 'batched:\s*\$\{\{\s*steps\.ship\.outputs\.batched\s*\}\}') 'the ship job exposes a batched merge'
Assert-True ($flowRaw -match 'Get-MergeBatchWakeVerdict') 'and a batched merge wakes the next sweep through its own verdict'
Write-Host ''
Write-Host 'The sweep-batches job: deletes spent batches on every run, whatever the pick found (issue #5040)' -ForegroundColor Cyan

$sweepJobMatch = [regex]::Match($flowRaw, '(?ms)^  sweep-batches:\s*\n.*?(?=^  [A-Za-z][\w-]*:\s*$|\z)')
Assert-True $sweepJobMatch.Success 'the sweep-batches job is found as its own block'
$sweepJob = $sweepJobMatch.Value
Assert-True ($sweepJob -notmatch '(?m)^    needs:' -and $sweepJob -notmatch '(?m)^    if:') 'it has no needs: and no condition, so it runs on every run of the workflow'
Assert-True ($sweepJob -match 'scripts/ci/sweep-merge-batches\.ps1' -and $sweepJob -match 'working-directory:\s*trusted-main') 'it runs the sweep out of the trusted trunk'
Assert-True ($sweepJob -match 'BATCH_PUSH_TOKEN:\s*\$\{\{\s*secrets\.FOLD_PUSH_TOKEN\s*\}\}' -and $sweepJob -notmatch 'GIT_CONFIG_') 'the PAT reaches the sweep by env: alone, which lays it on for the delete only'
Assert-True ($sweepJob -match '(?m)^    permissions:\s*\n\s+contents: read\s*\n') 'and its job token is narrowed to contents: read'
Assert-True ($sweepJob -match '(?m)^\s+timeout-minutes:\s*\d+') 'with a cap of its own'
Assert-True ($shipJob -notmatch 'sweep-batches') 'the ship job neither needs nor waits for it'

Write-Host ''
Write-Host 'Git actually honours the extracted triplet -- local-only, no network (Tycho #18, item 1)' -ForegroundColor Cyan

# THE FOUR LINES ARE TAKEN VERBATIM FROM THE WORKFLOW, not retyped -- so a future edit to the formula
# (a different header name, a different encoding) is caught here too, not only by the textual asserts
# above. Extracted once, from the same $shipStep the triplet asserts above already isolated.
$credLines = [regex]::Match($shipStep, '(?ms)^\s*\$basicAuth\s*=\s*\[Convert\]::ToBase64String.*?\$env:GIT_CONFIG_VALUE_0\s*=\s*"AUTHORIZATION: basic \$basicAuth"\s*$')
Assert-True $credLines.Success 'the four-line credential-construction snippet is found verbatim in the Ship it step'

$gitCmd = Get-Command git -ErrorAction SilentlyContinue
if (-not $gitCmd) {
    Write-Host '  [SKIP] git is not on PATH -- cannot prove the mechanism locally' -ForegroundColor Yellow
} elseif ($credLines.Success) {
    $probeDir = Join-Path ([System.IO.Path]::GetTempPath()) ("mog-gitcred-probe-$PID-$([guid]::NewGuid().ToString('n'))")
    New-Item -ItemType Directory -Path $probeDir -Force | Out-Null
    try {
        $marker = "tycho-marker-$([guid]::NewGuid().ToString('n').Substring(0,12))"
        $probeLines = @(
            "`$ErrorActionPreference = 'Stop'"
            "`$env:GH_TOKEN = '$marker'"
            $credLines.Value.Trim()
            'git config --get $env:GIT_CONFIG_KEY_0'
        )
        $probeFile = Join-Path $probeDir 'probe.ps1'
        [System.IO.File]::WriteAllText($probeFile, ($probeLines -join "`r`n"), (New-Object System.Text.UTF8Encoding $false))

        $prevEap = $ErrorActionPreference
        $prevLoc = (Get-Location).Path
        try {
            $ErrorActionPreference = 'Continue'
            Set-Location -LiteralPath $probeDir
            $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $probeFile 2>&1
            $code = $LASTEXITCODE
        } finally {
            $ErrorActionPreference = $prevEap
            Set-Location -LiteralPath $prevLoc
        }
        $flat = (($out | Out-String) -replace "`r?`n", '').Trim()
        Assert-Equal 0 $code 'the extracted snippet runs cleanly and git accepts the resulting config'
        $expected = 'AUTHORIZATION: basic ' + [Convert]::ToBase64String([System.Text.Encoding]::ASCII.GetBytes("x-access-token:$marker"))
        Assert-True ($flat -like "*$expected*") `
            'git config --get reads back exactly the header the extracted snippet composed -- the env-var triplet is honoured, with nothing written to a .git/config'
    } finally {
        Remove-Item -Recurse -Force -LiteralPath $probeDir -ErrorAction SilentlyContinue
    }
}

Write-Host ''
Write-Host 'Get-MergeOnGreenStuckVerdict -- what a hand-off leaves nobody watching (#4355)' -ForegroundColor Cyan

$stuckNow = [datetime]'2026-11-20T12:00:00Z'
function New-QuietRecord {
    param([double]$HoursAgo, [string]$Mergeable = 'MERGEABLE', [string[]]$Labels = @('merge-when-green'), [string[]]$Files = @('README.md'))
    $r = New-PrRecord -Mergeable $Mergeable -Labels $Labels -Files $Files
    $r | Add-Member -NotePropertyName updatedAt -NotePropertyValue ($stuckNow.ToUniversalTime().AddHours(-$HoursAgo).ToString('yyyy-MM-ddTHH:mm:ssZ'))
    return $r
}
$redVerdict     = [pscustomobject]@{ Blocked = $true; Reason = 'red'; FailedRequired = @('lint-en-tests'); FailedOther = @(); UnfinishedRequired = @() }
$pendingVerdict = [pscustomobject]@{ Blocked = $false; Reason = 'ok'; FailedRequired = @(); FailedOther = @(); UnfinishedRequired = @('lint-en-tests') }

Assert-Equal 2 (Get-MergeOnGreenStuckHours) 'the default quiet window is two hours'

$red = Get-MergeOnGreenStuckVerdict -Record (New-QuietRecord -HoursAgo 0.1) -MergeBlockVerdict $redVerdict -Now $stuckNow
Assert-True $red.Stuck 'a failed required check is stuck AT ONCE -- six minutes of quiet is enough'
Assert-True ($red.Reason -like '*lint-en-tests*') 'and the reason names the failed check'

$conflict = Get-MergeOnGreenStuckVerdict -Record (New-QuietRecord -HoursAgo 0.1 -Mergeable 'CONFLICTING') -MergeBlockVerdict $pendingVerdict -Now $stuckNow
Assert-True $conflict.Stuck 'a conflicting branch is stuck at once too'
Assert-True ($conflict.Reason -like '*conflicts*') 'and the reason says it conflicts'

Assert-True (-not (Get-MergeOnGreenStuckVerdict -Record (New-QuietRecord -HoursAgo 1) -MergeBlockVerdict $pendingVerdict -Now $stuckNow).Stuck) `
    'a pending check one hour after the last activity is a wait, not stuck'
$pendingLong = Get-MergeOnGreenStuckVerdict -Record (New-QuietRecord -HoursAgo 3) -MergeBlockVerdict $pendingVerdict -Now $stuckNow
Assert-True $pendingLong.Stuck 'the same pending check after three quiet hours is stuck'
Assert-True ($pendingLong.Reason -like '*quiet for 3 hour*' -and $pendingLong.Reason -like '*has not finished*') `
    'and the reason carries the quiet hours and the picker''s own reason'

$eligibleLong = Get-MergeOnGreenStuckVerdict -Record (New-QuietRecord -HoursAgo 3) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 170 -Now $stuckNow
Assert-True ($eligibleLong.Stuck -and $eligibleLong.Reason -like '*runner is running*') `
    'a pull request the picker would take, still open after three hours, points at the runner itself'

Assert-True (-not (Get-MergeOnGreenStuckVerdict -Record (New-QuietRecord -HoursAgo 3) -MergeBlockVerdict $pendingVerdict -Now $stuckNow -StuckHours 4).Stuck) `
    '-StuckHours moves the quiet window'

$noUpdated = New-PrRecord
Assert-True (-not (Get-MergeOnGreenStuckVerdict -Record $noUpdated -MergeBlockVerdict $pendingVerdict -Now $stuckNow).Stuck) `
    'no readable updatedAt -- judged on the immediate shapes only, so a pending one is not stuck'
Assert-True ((Get-MergeOnGreenStuckVerdict -Record $noUpdated -MergeBlockVerdict $redVerdict -Now $stuckNow).Stuck) `
    'while a red one without updatedAt still is'

Assert-True (-not (Get-MergeOnGreenStuckVerdict -Record (New-QuietRecord -HoursAgo 5 -Labels @('prio-3')) -MergeBlockVerdict $redVerdict -Now $stuckNow).Stuck) `
    'an unarmed pull request is never stuck -- nobody handed it to the sweep'
Assert-True (-not (Get-MergeOnGreenStuckVerdict -Record (New-QuietRecord -HoursAgo 5 -Files @('README.md', 'scripts/repo-config.ps1')) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30 -Now $stuckNow).Stuck) `
    'a stranded pull request is not ALSO stuck -- one pull request, one headline'

Assert-True ($eligibleLong.Eligible) 'a stuck pull request the picker would take says so, for the queue-ahead note (#4449)'
Assert-True (-not $pendingLong.Eligible) 'and a pending one does not'

Write-Host ''
Write-Host 'A refused head is skipped, so it cannot starve the queue (#4449)' -ForegroundColor Cyan

$sha = 'abcdef0123456789abcdef0123456789abcdef01'
Assert-Equal 'merge-on-green-refused' (Get-MergeOnGreenRefusedLabel) 'the refused label is the one spelling all three halves agree on'
Assert-Equal "<!-- merge-on-green-refused: $sha -->" (Get-MergeOnGreenRefusalMarker -Sha $sha.ToUpperInvariant()) 'the marker names the head, lower-cased'
Assert-Equal '' (Get-MergeOnGreenRefusalMarker -Sha 'abc --> <script>') 'a SHA that is not plain hex yields no marker'
Assert-Equal '' (Get-MergeOnGreenRefusalMarker -Sha '') 'and so does an empty one'

function New-RefusedRecord {
    param([int]$Number = 10, [string]$Head = $sha, [string[]]$Labels = @('merge-when-green', 'merge-on-green-refused'), [string[]]$Bodies = @("x`n<!-- merge-on-green-refused: $sha -->"), [string]$Association = 'MEMBER')
    $r = New-PrRecord -Number $Number -Labels $Labels
    $r | Add-Member -NotePropertyName headRefOid -NotePropertyValue $Head
    $r | Add-Member -NotePropertyName comments -NotePropertyValue @($Bodies | ForEach-Object { [pscustomobject]@{ body = $_; authorAssociation = $Association } })
    return $r
}

Assert-Equal $sha (Get-MergeOnGreenRefusedHead -Record (New-RefusedRecord)) 'label plus a marker for the current head: the refusal stands'
Assert-Equal '' (Get-MergeOnGreenRefusedHead -Record (New-RefusedRecord -Head ('1' * 40))) 'a new push moves the head past the marker'
Assert-Equal '' (Get-MergeOnGreenRefusedHead -Record (New-RefusedRecord -Labels @('merge-when-green'))) 'without the label a planted marker comment skips nothing'
Assert-Equal '' (Get-MergeOnGreenRefusedHead -Record (New-RefusedRecord -Bodies @('no marker here'))) 'the label without a marker for this head skips nothing either'
Assert-Equal '' (Get-MergeOnGreenRefusedHead -Record (New-RefusedRecord -Association 'NONE')) 'a marker from somebody without write access counts for nothing, label or not (Sebastian #23)'
Assert-Equal '' (Get-MergeOnGreenRefusedHead -Record (New-RefusedRecord -Association '')) 'nor does one whose association could not be read'
Assert-Equal $sha (Get-MergeOnGreenRefusedHead -Record (New-RefusedRecord -Association 'OWNER')) 'an owner''s marker counts'
Assert-Equal '' (Get-MergeOnGreenRefusedHead -Record (New-PrRecord)) 'a record with no comments field is not refused'
Assert-Equal '' (Get-MergeOnGreenRefusedHead -Record $null) 'nor is no record at all'

$refusedVerdict = Get-MergeOnGreenPrVerdict -Record (New-RefusedRecord -Number 583) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 60
Assert-True (-not $refusedVerdict.Eligible) 'a refused head is not eligible, however green'
Assert-True ($refusedVerdict.Reason -like '*already refused this head*' -and $refusedVerdict.RefusedHead -eq $sha) 'and the reason says why, with the head'
$newer = New-RefusedRecord -Number 587 -Labels @('merge-when-green') -Bodies @()
$newerVerdict = Get-MergeOnGreenPrVerdict -Record $newer -MergeBlockVerdict (New-Green) -GreenAgeMinutes 60
$pickedNow = Select-MergeOnGreenCandidate -Verdicts @(
    [pscustomobject]@{ Number = 583; Eligible = $refusedVerdict.Eligible },
    [pscustomobject]@{ Number = 587; Eligible = $newerVerdict.Eligible })
Assert-Equal 587 $pickedNow.Number 'the measured case: #583 refused, so the sweep takes #587 instead of starving it'

$runUrl = 'https://github.com/o/r/actions/runs/123'
$comment = Get-MergeOnGreenRefusalComment -Sha $sha -ExitCode '1' -RunUrl $runUrl
Assert-True ($comment.Contains((Get-MergeOnGreenRefusalMarker -Sha $sha)) -and $comment.Contains($runUrl)) 'the comment carries the marker and the log link'
Assert-True ($comment -like '*merge-on-green-refused*' -and $comment -like '*new push*') 'and says how it clears'
Assert-Equal '' (Get-MergeOnGreenRefusalComment -Sha $sha -ExitCode '1; rm' -RunUrl $runUrl) 'an exit code that is not digits yields no comment'
Assert-Equal '' (Get-MergeOnGreenRefusalComment -Sha $sha -ExitCode '1' -RunUrl 'javascript:alert(1)') 'nor does a run URL outside the actions shape'
Assert-Equal '' (Get-MergeOnGreenRefusalComment -Sha 'zz' -ExitCode '1' -RunUrl $runUrl) 'nor a bad SHA'

Assert-Equal '' (Get-MergeOnGreenQueueAheadNote -Number 587 -EligibleNumbers @(587, 600)) 'no lower eligible number: nothing ahead in the queue'
Assert-True ((Get-MergeOnGreenQueueAheadNote -Number 587 -EligibleNumbers @(600, 583, 590)) -like '*takes #583 first*') 'the lowest eligible number below it is the one named'
Assert-Equal '' (Get-MergeOnGreenQueueAheadNote -Number 587 -EligibleNumbers @()) 'an empty set names nothing'

$flowText = (Get-Content -LiteralPath $FlowPath -Raw) -replace "`r`n", "`n"
$refuseStep = [regex]::Match($flowText, '(?s)- name: Refused -- record the head.*?(?=\n\s*\n|\z)').Value
Assert-True ($refuseStep -ne '') 'the runner has a refusal step'
Assert-True ($refuseStep -match "steps\.ship\.outputs\.ran == 'true'" -and $refuseStep -match "steps\.ship\.outputs\.held != 'true'") 'it fires only after ship-pr ran, and never on a held merge'
Assert-True ($refuseStep -match 'working-directory: trusted-main' -and $refuseStep -match 'Get-MergeOnGreenRefusalComment') 'it runs the trusted trunk''s lib'
Assert-True ([regex]::Match($refuseStep, '(?s)run: \|.*\z').Value -notmatch '\$\{\{') 'no expression is spliced into its run:'
Assert-True ($flowText -match "'ran=true'" -and $flowText -match '"exit=\$shipExit"') 'the ship step writes ran and exit for it'
Assert-True ($pickRaw -match 'changedFiles,comments') 'the picker reads comments in its one list call'
Assert-True ((Get-Content -LiteralPath $ShipPath -Raw) -match 'Get-MergeOnGreenRefusedLabel') 'ship-pr lifts the refused label when it arms again'

Write-Host ''
Write-Host 'Get-UnshippedPrVerdict -- green, settled, and handed to no sweep (#2525)' -ForegroundColor Cyan

# THE CASE #2525 MEASURED: PR #2515, never armed, green for hours. Unarmed is the ordinary shape here,
# so the fixture carries no arming label.
$unarmed = New-PrRecord -Labels @('bug')
Assert-True (Get-UnshippedPrVerdict -Record $unarmed -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30 -SweepExists $true).Unshipped `
    'unarmed + green + settled, with a sweep present -- unshipped'
Assert-True (Get-UnshippedPrVerdict -Record $unarmed -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30 -SweepExists $false).Unshipped `
    'and the same without a sweep -- unshipped'

# ARMED IS THE SWEEP'S QUESTION ONLY WHERE A SWEEP EXISTS.
$armedRec = New-PrRecord
$armedVerdict = Get-UnshippedPrVerdict -Record $armedRec -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30 -SweepExists $true
Assert-True (-not $armedVerdict.Unshipped) 'armed, with merge-on-green.yml present -- not reported, the sweep (or check-stranded-sweep) owns it'
Assert-True ($armedVerdict.Reason -like '*sweep owns it*') 'and the Reason says why'
Assert-True (Get-UnshippedPrVerdict -Record $armedRec -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30 -SweepExists $false).Unshipped `
    'armed, with NO sweep in this repo -- the label is inert, so it is unshipped all the same'

Assert-True (-not (Get-UnshippedPrVerdict -Record (New-PrRecord -Labels @() -Draft $true) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30).Unshipped) `
    'a draft is never unshipped -- nobody said it was ready'
Assert-True (-not (Get-UnshippedPrVerdict -Record (New-PrRecord -Labels @() -CrossRepo $true) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30).Unshipped) `
    'a fork pull request is never unshipped -- ship-pr cannot run from its head'
Assert-True (-not (Get-UnshippedPrVerdict -Record $null -MergeBlockVerdict (New-Green) -GreenAgeMinutes 30).Unshipped) `
    'a null record is never unshipped'

# THE REQUIRED-CHECK STATE AND THE SETTLE WINDOW -- the shared block, so the boundary is the picker's.
Assert-True (-not (Get-UnshippedPrVerdict -Record $unarmed -MergeBlockVerdict $null -GreenAgeMinutes 30).Unshipped) `
    'an unreadable required-check state is not unshipped -- fail closed'
Assert-True (-not (Get-UnshippedPrVerdict -Record $unarmed -MergeBlockVerdict ([pscustomobject]@{ Blocked = $true; Reason = 'red'; UnfinishedRequired = @() }) -GreenAgeMinutes 30).Unshipped) `
    'a red required check is not unshipped -- it is owed a fix, not a merge'
Assert-True (-not (Get-UnshippedPrVerdict -Record $unarmed -MergeBlockVerdict ([pscustomobject]@{ Blocked = $false; Reason = 'ok'; UnfinishedRequired = @('lint-en-tests') }) -GreenAgeMinutes 30).Unshipped) `
    'a required check still running is not unshipped'
$settleMin = Get-MergeOnGreenSettleMinutes
Assert-True (-not (Get-UnshippedPrVerdict -Record $unarmed -MergeBlockVerdict (New-Green) -GreenAgeMinutes ($settleMin - 1)).Unshipped) `
    'green for less than the settle window is not unshipped -- a live ship-pr may still be merging it'
Assert-True (Get-UnshippedPrVerdict -Record $unarmed -MergeBlockVerdict (New-Green) -GreenAgeMinutes $settleMin).Unshipped `
    'green for exactly the settle window is unshipped -- the same boundary the picker uses'
Assert-True (-not (Get-UnshippedPrVerdict -Record $unarmed -MergeBlockVerdict (New-Green)).Unshipped) `
    'no green age passed -- not unshipped, fail closed'

Write-Host ''
Write-Host 'Get-ShipClearanceVerdict -- may the session be cleared during the CI wait? (issue #3442)' -ForegroundColor Cyan

# THE ONE CLEARABLE SHAPE: every fact holds. Each negative case below breaks exactly one of them, so a
# verdict that ignored any single fact would hand out a clearance here.
$clearArgs = @{ Pr = 41; Armed = $true; SweepRunnerPresent = $true; SweepRefusal = ''; TreeOnTrunk = $true }
$clearOk = Get-ShipClearanceVerdict @clearArgs
Assert-True $clearOk.Clearable 'armed, a sweep runner, no sweep refusal, on the trunk -- clearable'
Assert-True ($clearOk.Line -like 'Session can be cleared: PR #41 *') 'and the line says so positively, naming the PR'
Assert-True ($clearOk.Line -like '*merge-on-green sweep merges and folds it*') 'and names what finishes the ship if this run dies'

$clearCases = @(
    @{ Over = @{ NoMerge = $true };             Expect = '*-NoMerge*';                Label = '-NoMerge' }
    @{ Over = @{ Armed = $false };              Expect = '*could not be armed*';      Label = 'arming failed' }
    @{ Over = @{ SweepRunnerPresent = $false }; Expect = '*no .github/workflows/merge-on-green.yml*'; Label = 'no sweep runner in this repo' }
    @{ Over = @{ SweepRefusal = 'touches a seam' }; Expect = '*sweep will not finish*'; Label = 'the sweep refuses this PR' }
    @{ Over = @{ TreeOnTrunk = $false };        Expect = '*not back on the trunk*';   Label = 'the checkout stayed on the branch' }
)
foreach ($c in $clearCases) {
    $a = $clearArgs.Clone()
    foreach ($k in $c.Over.Keys) { $a[$k] = $c.Over[$k] }
    $v = Get-ShipClearanceVerdict @a
    Assert-True (-not $v.Clearable) "$($c.Label) -- NOT clearable"
    Assert-True ($v.Line -like 'Session can NOT be cleared yet: *' -and $v.Line -like $c.Expect) "$($c.Label) -- and the line names that as what holds it"
}

# WIRED, NOT ONLY DEFINED: ship-pr prints the verdict in the wait block, and the second-terminal lines
# (which would contradict a clearance) only where it was withheld.
Assert-True ($shipRaw -match 'Get-ShipClearanceVerdict -Pr \$pr') 'ship-pr.ps1 asks Get-ShipClearanceVerdict before the wait'
Assert-True ($shipRaw -match '(?s)if \(-not \$clearance\.Clearable\) \{\s*Write-Host "  So leave this one running and carry on in a SECOND terminal') `
    'ship-pr.ps1 prints the second-terminal advice only where the clearance was withheld'
# -HandOff (issue #4355): a Clearable verdict exits 0 BEFORE the CI watch; a withheld one never exits.
Assert-True ($shipRaw -match '\[switch\]\$HandOff') 'ship-pr.ps1 declares -HandOff'
$handOffAt = $shipRaw.IndexOf('if ($HandOff -and $clearance.Clearable) {')
$handOffEnd = if ($handOffAt -ge 0) { $shipRaw.IndexOf('if ($HandOff) {', $handOffAt) } else { -1 }
$handOffBlock = if ($handOffEnd -gt $handOffAt) { $shipRaw.Substring($handOffAt, $handOffEnd - $handOffAt) } else { '' }
Assert-True ($handOffBlock -match 'exit 0') 'ship-pr.ps1 -HandOff with a clearable verdict exits 0'
Assert-True ($handOffAt -ge 0 -and $handOffAt -lt $shipRaw.IndexOf('gh pr checks', $handOffAt)) 'ship-pr.ps1 -HandOff exits before the CI watch'
$notHandingBlock = if ($handOffEnd -ge 0) { $shipRaw.Substring($handOffEnd, 400) } else { '' }
Assert-True ($notHandingBlock -match 'NOT handing off' -and $notHandingBlock -notmatch 'exit') 'ship-pr.ps1 -HandOff with a withheld clearance says so and does not exit'

# --- #4791: a hand-off skips the settle window (the ship-pr half) ---
Assert-True ($shipRaw -match 'function Set-ShipMergeOnGreenHandOff') 'ship-pr.ps1 defines Set-ShipMergeOnGreenHandOff'
$hoCallAt = $handOffBlock.IndexOf('Set-ShipMergeOnGreenHandOff')
$hoExitAt = $handOffBlock.IndexOf('exit 0')
Assert-True ($hoCallAt -ge 0 -and $hoExitAt -gt $hoCallAt) 'ship-pr.ps1 -HandOff labels the PR before it exits 0'
Assert-True ($notHandingBlock -notmatch 'Set-ShipMergeOnGreenHandOff') 'the NOT handing off block does not apply the hand-off label'
Assert-True ($shipRaw -match 'Get-MergeOnGreenHandOffLabel') 'ship-pr.ps1 reaches the hand-off label through the lib'
Assert-True ($shipRaw -match [regex]::Escape('Set-ShipMergeOnGreenHandOff -Remove')) 'the arming block lifts a stale hand-off label'
$liftAt = $shipRaw.IndexOf('Set-ShipMergeOnGreenHandOff -Remove')
Assert-True ($liftAt -ge 0 -and $liftAt -lt $handOffAt) 'the lift comes before the hand-off write, so one run never lifts what it set'
Assert-True ($shipRaw -match [regex]::Escape('$null -eq $filesRecord -or (Test-MergeOnGreenArmed -Record $filesRecord -Label $handOffLabel)')) 'an unreadable payload still lifts the hand-off label'

Write-Host ''
Write-Host 'Get-ShipClearanceForecast -- will the run become clearable, said before the gates? (issue #3554)' -ForegroundColor Cyan

$fcArgs = @{ Files = @('scripts/lib/merge-on-green-lib.ps1', 'dkj-policy/x.md'); SweepRunnerPresent = $true }
$fcOk = Get-ShipClearanceForecast @fcArgs
Assert-True $fcOk.Clearable 'a sweep runner and no seam file in the diff -- forecast clearable'
Assert-True ($fcOk.Line -like "*'Session can be cleared' says when*") 'and the line points at the later verdict rather than clearing now'
Assert-True ($fcOk.CloseOut -like 'Nothing waits on you.*Leave this window open until*') 'and the close-out opens with what the owner may do'
foreach ($f in @($fcOk, (Get-ShipClearanceForecast -Files @('scripts/repo-config.ps1') -SweepRunnerPresent $true))) {
    Assert-True ($f.CloseOut -notmatch "(?i)I'm waiting|waiting for") 'and no close-out form says anything is being waited for'
}

$fcCases = @(
    @{ Over = @{ Files = @('scripts/repo-config.ps1') }; Expect = "*repo-owned seam*"; Label = 'the diff touches a repo-owned seam (#3553)' }
    @{ Over = @{ NoMerge = $true };                      Expect = '*-NoMerge*';        Label = '-NoMerge' }
    @{ Over = @{ SweepRunnerPresent = $false };          Expect = '*no .github/workflows/merge-on-green.yml*'; Label = 'no sweep runner' }
    @{ Over = @{ FilesRead = $false };                   Expect = '*could not be read*'; Label = 'the diff could not be read -- fail closed' }
)
foreach ($c in $fcCases) {
    $a = $fcArgs.Clone()
    foreach ($k in $c.Over.Keys) { $a[$k] = $c.Over[$k] }
    $v = Get-ShipClearanceForecast @a
    Assert-True (-not $v.Clearable) "$($c.Label) -- forecast NOT clearable"
    Assert-True ($v.Line -like '*stays needed to the END*' -and $v.Line -like $c.Expect) "$($c.Label) -- and the line names why"
    Assert-True ($v.CloseOut -like '*second one.' -and $v.CloseOut -like $c.Expect) "$($c.Label) -- and the close-out carries the reason"
}

# WIRED BEFORE THE GATES: the forecast is printed ahead of step 1, which runs open-pr's gate.
$fcAt = $shipRaw.IndexOf('Get-ShipClearanceForecast -NoMerge')
$step1At = $shipRaw.IndexOf('# --- Step 1: open the PR')
Assert-True ($fcAt -gt 0 -and $step1At -gt $fcAt) 'ship-pr.ps1 prints the forecast before step 1 runs the gates'

Write-Host ''
Write-Host 'Waiting out the settle window -- the last green pull request (#3807)' -ForegroundColor Cyan

# THE WINDOW REFUSAL CARRIES WHAT IS LEFT OF IT, and no other refusal does: it is the only one that
# clears by the clock alone, so it is the only one a sweep may wait for.
$inWindow = Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 3
Assert-True ($inWindow.PSObject.Properties['SettleRemainingMinutes'] -and [double]$inWindow.SettleRemainingMinutes -eq 7) `
    'a refusal by the settle window carries the remaining minutes (10 - 3 = 7)'
$noAge = Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (New-Green)
Assert-True (-not $noAge.PSObject.Properties['SettleRemainingMinutes']) 'an unreadable age carries none -- nothing to wait out'
$settledOk = Get-MergeOnGreenPrVerdict -Record (New-PrRecord) -MergeBlockVerdict (New-Green) -GreenAgeMinutes 12
Assert-True (-not $settledOk.PSObject.Properties['SettleRemainingMinutes']) 'an eligible verdict carries none'

$w = @{ Eligible = $false; Reason = 'window' }
$waitOne = [pscustomobject]($w + @{ SettleRemainingMinutes = 7.0; Number = '1' })
$waitTwo = [pscustomobject]($w + @{ SettleRemainingMinutes = 2.5; Number = '2' })
$redOne  = [pscustomobject]@{ Eligible = $false; Reason = 'red'; Number = '3' }
$okOne   = [pscustomobject]@{ Eligible = $true; Reason = 'ok'; Number = '4' }

Assert-Equal 450 (Get-MergeOnGreenSettleWaitSeconds -Verdicts @($waitOne) -CapSeconds 660) `
    'seven minutes left waits 420 s plus the 30 s margin'
Assert-Equal 450 (Get-MergeOnGreenSettleWaitSeconds -Verdicts @($waitTwo, $waitOne, $redOne) -CapSeconds 660) `
    'several in the window: the LONGEST remainder, so all of them have cleared at the second look'
Assert-Equal 300 (Get-MergeOnGreenSettleWaitSeconds -Verdicts @($waitOne) -CapSeconds 300) 'and never longer than the cap'
Assert-Equal 0 (Get-MergeOnGreenSettleWaitSeconds -Verdicts @($waitOne) -CapSeconds 0) `
    'cap 0 (the script default) never waits -- a local or test run returns at once'
Assert-Equal 0 (Get-MergeOnGreenSettleWaitSeconds -Verdicts @($waitOne, $okOne) -CapSeconds 660) `
    'something already eligible is handed over now, not waited behind'
Assert-Equal 0 (Get-MergeOnGreenSettleWaitSeconds -Verdicts @($redOne) -CapSeconds 660) `
    'a refusal that is not the window is not waited for -- a red check or a conflict waits on CI or a person'
Assert-Equal 0 (Get-MergeOnGreenSettleWaitSeconds -Verdicts @() -CapSeconds 660) 'nothing armed waits for nothing'
$nanOne = [pscustomobject]($w + @{ SettleRemainingMinutes = [double]::NaN; Number = '5' })
Assert-Equal 0 (Get-MergeOnGreenSettleWaitSeconds -Verdicts @($nanOne) -CapSeconds 660) 'a NaN remainder is no reason to wait'

# WIRED: the runner passes a cap, and the picker waits once and then judges a fresh pass.
Assert-True ($flowRaw -match 'pick-merge-on-green\.ps1 -WaitForSettleSeconds \d+') 'merge-on-green.yml passes the picker a settle-wait cap'
Assert-True ($pickRaw -match 'Get-MergeOnGreenSettleWaitSeconds' -and ([regex]::Matches($pickRaw, '\$verdicts = @\(Invoke-PickPass\)')).Count -eq 3) `
    'the picker asks the lib how long to wait and re-reads the tracker for its second look (settle and unknown, one each)'

Write-Host ''
Write-Host 'Re-reading once while GitHub computes mergeability (#4427)' -ForegroundColor Cyan

# ONLY UNKNOWN CARRIES THE MARKER: it is the one mergeable answer that clears by itself in seconds.
$unk = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Mergeable 'UNKNOWN') -MergeBlockVerdict (New-Green) -GreenAgeMinutes 12
Assert-True ($unk.PSObject.Properties['MergeableUnknown'] -and $unk.MergeableUnknown) 'mergeable UNKNOWN carries MergeableUnknown'
Assert-Equal "mergeable is 'UNKNOWN', not 'MERGEABLE'" $unk.Reason 'and the Reason a sweep prints is unchanged'
$conf = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Mergeable 'CONFLICTING') -MergeBlockVerdict (New-Green) -GreenAgeMinutes 12
Assert-True (-not $conf.PSObject.Properties['MergeableUnknown']) 'CONFLICTING carries none -- a conflict waits on a person'
$blank = Get-MergeOnGreenPrVerdict -Record (New-PrRecord -Mergeable '') -MergeBlockVerdict (New-Green) -GreenAgeMinutes 12
Assert-True (-not $blank.PSObject.Properties['MergeableUnknown']) 'an unreadable mergeable carries none'

$unkOne = [pscustomobject]@{ Eligible = $false; Reason = 'unknown'; MergeableUnknown = $true; Number = '6' }
Assert-Equal 60 (Get-MergeOnGreenUnknownWaitSeconds -Verdicts @($unkOne, $redOne) -CapSeconds 60) 'one UNKNOWN among refusals waits the cap'
Assert-Equal 0 (Get-MergeOnGreenUnknownWaitSeconds -Verdicts @($unkOne, $okOne) -CapSeconds 60) `
    'something already eligible is handed over now, not waited behind'
Assert-Equal 0 (Get-MergeOnGreenUnknownWaitSeconds -Verdicts @($redOne, $waitOne) -CapSeconds 60) 'no UNKNOWN, no wait'
Assert-Equal 0 (Get-MergeOnGreenUnknownWaitSeconds -Verdicts @($unkOne) -CapSeconds 0) 'cap 0 switches it off'
Assert-Equal 0 (Get-MergeOnGreenUnknownWaitSeconds -Verdicts @() -CapSeconds 60) 'nothing armed waits for nothing'

# WIRED: the picker rebuilds each verdict into an entry of its own, so the marker must be copied across,
# exactly as SettleRemainingMinutes is -- measured in review: without the copy the re-read never fired.
Assert-True ($pickRaw -match "verdict\.PSObject\.Properties\['MergeableUnknown'\]" -and $pickRaw -match 'NotePropertyName MergeableUnknown') `
    'the picker copies MergeableUnknown from the verdict onto the entry it hands the wait function'
# WIRED: the re-read is on by default and comes before the settle wait.
Assert-True ($pickRaw -match '\[int\]\$WaitForUnknownSeconds = 60') 'the picker re-reads on UNKNOWN by default'
Assert-True ($pickRaw.IndexOf('Get-MergeOnGreenUnknownWaitSeconds -Verdicts') -lt $pickRaw.IndexOf('Get-MergeOnGreenSettleWaitSeconds -Verdicts')) `
    'the UNKNOWN re-read runs before the settle wait, so a PR it clears can still be waited out'

Write-Host ''
Write-Host 'A held merge wakes the next sweep itself (#4198)' -ForegroundColor Cyan

$wfRef = 'DKJ-Solutions/dkj-marketplace/.github/workflows/merge-on-green.yml@refs/heads/main'
Assert-Equal 75 (Get-MergeHeldExitCode) 'the held-merge exit code is EX_TEMPFAIL, 75'

$v0 = Get-MergeOnGreenRedispatchVerdict -Retry '' -WorkflowRef $wfRef
Assert-True $v0.Redispatch 'a first held merge (no counter: workflow_run or schedule) re-dispatches'
Assert-Equal 1 $v0.Next 'as retry 1'
Assert-Equal 300 $v0.DelaySeconds 'after 5 minutes'
Assert-Equal 'merge-on-green.yml' $v0.Workflow 'the workflow file is read off GITHUB_WORKFLOW_REF'
Assert-Equal 'main' $v0.Ref 'and so is the branch to dispatch on'
$v2 = Get-MergeOnGreenRedispatchVerdict -Retry '2' -WorkflowRef $wfRef
Assert-True ($v2.Redispatch -and $v2.Next -eq 3 -and $v2.DelaySeconds -eq 900) 'retry 2 dispatches retry 3 after 15 minutes'
$v3 = Get-MergeOnGreenRedispatchVerdict -Retry '3' -WorkflowRef $wfRef
Assert-True (-not $v3.Redispatch) 'retry 3 is the bound: no fourth dispatch'
Assert-True ($v3.Reason -like '*stays armed*') 'and the refusal says the pull request stays armed'
$renamed = Get-MergeOnGreenRedispatchVerdict -Retry '0' -WorkflowRef 'acme/shop/.github/workflows/sweep.yaml@refs/heads/trunk'
Assert-True ($renamed.Redispatch -and $renamed.Workflow -eq 'sweep.yaml' -and $renamed.Ref -eq 'trunk') 'a renamed runner on another trunk is dispatched by its own name'
foreach ($bad in @('-1', '1; rm -rf /', 'abc', '100', ' 1e3')) {
    Assert-True (-not (Get-MergeOnGreenRedispatchVerdict -Retry $bad -WorkflowRef $wfRef).Redispatch) "a hand-typed counter '$bad' is refused, never read as zero"
}
foreach ($badRef in @('', 'acme/shop/.github/workflows/sweep.yml@refs/tags/v1', 'acme/shop/.github/workflows/a b.yml@refs/heads/main', 'acme/shop/.github/workflows/x.yml@refs/heads/main;echo')) {
    Assert-True (-not (Get-MergeOnGreenRedispatchVerdict -Retry '0' -WorkflowRef $badRef).Redispatch) "a workflow ref outside the plain shape ('$badRef') dispatches nothing"
}

foreach ($inj in @("x`nredispatch=true", "1`nx")) {
    $vi = Get-MergeOnGreenRedispatchVerdict -Retry $inj -WorkflowRef $wfRef
    Assert-True (-not $vi.Redispatch -and $vi.Reason -notmatch '[\r\n]') 'a counter carrying a newline is refused, and the reason echoes none of it into GITHUB_OUTPUT'
}
$vr = Get-MergeOnGreenRedispatchVerdict -Retry '0' -WorkflowRef "$wfRef`nredispatch=true"
Assert-True (-not $vr.Redispatch -and $vr.Reason -notmatch '[\r\n]') 'a workflow ref carrying a newline is refused the same way'
foreach ($dotRef in @('acme/shop/.github/workflows/x.yml@refs/heads/a/../b', 'acme/shop/.github/workflows/x.yml@refs/heads/a/')) {
    Assert-True (-not (Get-MergeOnGreenRedispatchVerdict -Retry '0' -WorkflowRef $dotRef).Redispatch) "a branch that is not plain ('$dotRef') dispatches nothing"
}

# WIRED THROUGH THE TRAP (Victor #19). Under ship-pr's 'Stop', the held refusal's Write-Error ends the run
# in the script-scope trap, so an exit written beneath it is dead code; the code has to reach the trap.
$shipRaw = Get-Content -LiteralPath $ShipPath -Raw
Assert-True ($shipRaw -match '(?s)\$shipExitCode = Get-MergeHeldExitCode\s*\n\s*Write-Error @"\s*\n\$mergeHeldLead') 'the held refusal sets its code BEFORE the Write-Error that ends the run'
Assert-Equal 1 ([regex]::Matches($shipRaw, '\$shipExitCode = Get-MergeHeldExitCode')).Count 'and only that refusal sets it'
# EXECUTED, not only read: ship-pr's own trap text, run under 'Stop' with a terminating Write-Error.
$trapText = [regex]::Match($shipRaw, '(?ms)^trap \{.*?^\}').Value
Assert-True ($trapText -match 'exit \$shipExitCode') 'the trap exits with the code the refusal set'
$trapDir = Join-Path ([System.IO.Path]::GetTempPath()) ("mog-trap-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $trapDir | Out-Null
try {
    foreach ($case in @(@{ Code = 75; Label = 'a held merge exits 75 through the trap' }, @{ Code = 1; Label = 'every other refusal still exits 1' })) {
        $probe = Join-Path $trapDir "probe-$($case.Code).ps1"
        $body = "`$ErrorActionPreference = 'Stop'`n`$shipMergeLanded = `$false`n`$shipExitCode = $($case.Code)`n$trapText`nWrite-Error 'held'`nexit 99`n"
        [System.IO.File]::WriteAllText($probe, $body)
        # 'Continue' in a child scope: under the suite's 'Stop', Windows PowerShell 5.1 turns the probe's
        # stderr line into a terminating error of THIS script, which is the probe working, not failing.
        & { $ErrorActionPreference = 'Continue'; $null = & powershell -NoProfile -ExecutionPolicy Bypass -File $probe 2>&1 }
        Assert-Equal $case.Code $LASTEXITCODE $case.Label
    }
} finally { Remove-Item -LiteralPath $trapDir -Recurse -Force -ErrorAction SilentlyContinue }
Assert-True ($flowRaw -match ('\$shipExit -eq ' + (Get-MergeHeldExitCode) + '\b')) 'merge-on-green.yml reads the same code ship-pr writes'
Assert-True ($flowRaw -match '(?m)^\s+id: ship\s*$' -and $flowRaw -match '(?m)^\s+held: \$\{\{ steps\.ship\.outputs\.held \}\}\s*$') 'the ship step''s held output is the job''s output'
Assert-True ($flowRaw -match '(?m)^  redispatch:\s*$' -and $flowRaw -match "needs\.merge-on-green\.outputs\.held == 'true'") 'a redispatch job runs on held alone'
Assert-Equal 1 ([regex]::Matches($flowRaw, '(?m)^\s+actions: write\s*$')).Count 'actions: write appears once -- in the redispatch job, not the ship job'
Assert-True ($flowRaw -match '(?ms)^  redispatch:.*?permissions:\s*\n\s+actions: write\s*\n\s+steps:') 'and it is that job''s own permissions block, holding nothing else'
$redispatchJob = [regex]::Match($flowRaw, '(?ms)^  redispatch:.*\z').Value
Assert-True ($redispatchJob -notmatch 'actions/checkout@') 'the redispatch job checks nothing out -- it acts on the plan step''s outputs alone'
Assert-True ($flowRaw -match '(?ms)id: plan.*?working-directory: trusted-main.*?\. \./scripts/lib/merge-on-green-lib\.ps1') 'the plan step reads the verdict out of the trusted trunk'
Assert-True ($flowRaw -match 'SWEEP_RETRY: \$\{\{ inputs\.retry \}\}' -and $flowRaw -notmatch 'run:[^\n]*inputs\.retry') 'the counter reaches the script through env:, never spliced into run:'
Assert-True ([regex]::Match($redispatchJob, '(?s)run: \|.*\z').Value -notmatch '\$\{\{') 'and no plan output is spliced into the redispatch job''s run: either'
Assert-True ($flowRaw -match '(?m)^\s+retry:\s*$') 'workflow_dispatch declares the retry input'

Write-Host ''
Write-Host 'The lib, the script and the runner are ASCII' -ForegroundColor Cyan

$rawLib = Get-Content -LiteralPath $LibPath -Raw
Assert-True (-not ($rawLib -cmatch '[^\x00-\x7F]')) 'merge-on-green-lib.ps1 is pure ASCII'
Assert-True (Test-Path -LiteralPath $ScriptPath) 'scripts/ci/pick-merge-on-green.ps1 exists'
Assert-True (-not ($pickRaw -cmatch '[^\x00-\x7F]')) 'pick-merge-on-green.ps1 is pure ASCII'
Assert-True (-not ($flowRaw -cmatch '[^\x00-\x7F]')) 'merge-on-green.yml is pure ASCII'

# MIRRORED, UNLIKE ci-merge-skip-lib -- and the difference is one fact: ship-pr.ps1 dot-sources this
# one, unguarded, and ship-pr.ps1 travels to every consumer. A payload carrying the script without the
# lib would fail at LOAD there, which is the one failure a mirror exists to prevent.
Assert-True ((Get-Content -LiteralPath (Join-Path $RepoRoot 'scripts\lib\shared-scripts-lib.ps1') -Raw) -match 'merge-on-green-lib') `
    'merge-on-green-lib is registered as a shared script -- ship-pr.ps1 dot-sources it'

# THE DISARM RUNS BEFORE THE REFUSAL, NEVER AFTER IT (#5070). ship-pr.ps1 runs under
# $ErrorActionPreference = 'Stop', so every Write-Error ends the run in its trap, and a
# Remove-ShipMergeOnGreenArmForJudgement written later in the same block never runs: the PR stays
# armed and starves every armed PR above it. Four refusals carried it that way until #5070. Read
# through the parser: within one statement block, no disarm may follow a Write-Error.
$shipAst = [System.Management.Automation.Language.Parser]::ParseFile($ShipPath, [ref]$null, [ref]$null)
$deadDisarms = @()
$blocks = $shipAst.FindAll({ param($n) $n -is [System.Management.Automation.Language.StatementBlockAst] -or $n -is [System.Management.Automation.Language.NamedBlockAst] }, $true)
foreach ($b in $blocks) {
    $seenError = $false
    foreach ($st in @($b.Statements)) {
        $cmd = $null
        if ($st -is [System.Management.Automation.Language.PipelineAst] -and $st.PipelineElements.Count -ge 1 -and
            $st.PipelineElements[0] -is [System.Management.Automation.Language.CommandAst]) {
            $cmd = $st.PipelineElements[0].GetCommandName()
        }
        if ($cmd -eq 'Write-Error') { $seenError = $true; continue }
        if ($seenError -and $cmd -eq 'Remove-ShipMergeOnGreenArmForJudgement') {
            $deadDisarms += "line $($st.Extent.StartLineNumber)"
        }
    }
}
Assert-Equal '' ($deadDisarms -join ', ') 'no Remove-ShipMergeOnGreenArmForJudgement follows a Write-Error in its own block of ship-pr.ps1 -- under Stop it would never run (#5070)'
$disarmCalls = @($shipAst.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and $n.GetCommandName() -eq 'Remove-ShipMergeOnGreenArmForJudgement' }, $true))
Assert-True ($disarmCalls.Count -ge 4) "...and the walk found the disarm calls it guards ($($disarmCalls.Count)), so the assert above is not vacuous"

Write-Host ''
Write-Host "Result: $script:pass pass, $script:fail fail." -ForegroundColor $(if ($script:fail -eq 0) { 'Green' } else { 'Red' })
if ($script:fail -gt 0) { exit 1 }
exit 0
