<#
.SYNOPSIS
    Tests for scripts/lib/theme-lifecycle-rules.ps1 -- the estate rules behind the live-theme backup,
    its rotation, and the preview sweep (inbound #1965).

.DESCRIPTION
    WHAT THIS SUITE IS ACTUALLY GUARDING, because it is not the ordinary "does the function work"
    case. Two of the three mechanisms these rules serve are DESTRUCTIVE against a real Shopify store,
    and the store they were specified from carries 61 themes of which about 39 belong to other
    people -- a third-party agency, an experimentation tool, an installed app, colleagues' sandboxes.
    A rule that is merely almost right here deletes somebody else's working theme there, and a dry
    run that only counted themes would have looked correct.

    So the asserts below are weighted towards the NEGATIVE cases: the themes that must survive every
    sweep, the states in which rotation must refuse outright, and the copy that looks finished and is
    not. The happy paths are asserted once each; the ways to be wrong are asserted exhaustively.

    THE STORE IS UNREACHABLE FROM HERE AND THAT IS WHY THE RULES ARE PURE. This repo publishes
    plugins and has no theme estate, so nothing in this suite touches a network, a CLI or a
    repo-config -- the same split preview-theme.ps1 made, for the same reason. What CANNOT be
    asserted here is the CLI's own behaviour (that `theme duplicate` fills asynchronously, what
    `theme list --json` returns); those are the consumer's measurements, cited in the lib's header as
    theirs.

    Dependency-free (no Pester), same style as the rest of the suite.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$LibPath  = Join-Path $RepoRoot 'scripts\lib\theme-lifecycle-rules.ps1'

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
function Assert-Throws {
    param([scriptblock]$Action, [string]$Label, [string]$Contains = '')
    try {
        & $Action | Out-Null
        $script:fail++; Write-Host "  [FAIL] $Label (nothing was thrown)" -ForegroundColor Red
    } catch {
        if ($Contains -and -not ([string]$_.Exception.Message).Contains($Contains)) {
            $script:fail++; Write-Host "  [FAIL] $Label (thrown, but the message does not carry '$Contains')`n         got: $($_.Exception.Message)" -ForegroundColor Red
        } else {
            $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green
        }
    }
}

Assert-True (Test-Path -LiteralPath $LibPath) 'theme-lifecycle-rules.ps1 exists at its registered source path'
. $LibPath

$prefix = Get-RepoThemePrefix

# ---------------------------------------------------------------------------------------------------
Write-Host ''
Write-Host 'The reserved namespace -- what this repo owns, and what it must never claim' -ForegroundColor Cyan

Assert-True ([bool]$prefix)                    'the prefix is non-empty -- an empty one would make every theme repo-owned'
Assert-True (-not $prefix.Contains('/'))       'and carries no slash: Shopify refuses a theme name containing one'

Assert-True (Test-RepoOwnedThemeName -Name ($prefix + 'feat-1965-theme-lifecycle')) 'a theme this repo created is owned'
Assert-True (Test-RepoOwnedThemeName -Name ($prefix + 'backup-20260914-013000'))    'so is a backup'

# THE THEMES THAT MUST SURVIVE. Each of these is a real shape from the consumer's store, and each
# would have been destroyed by a role-based sweep.
foreach ($foreign in @(
    'Impact',                                   # the live theme, by name
    'feat-1965-theme-lifecycle',                # OUR OWN LEGACY SHAPE -- see the migration block below
    'theme-vendor/feat/upsell-options',         # a third-party agency's git integration
    'cro-test-branch-4471',                     # an experimentation tool's theme
    'Kopie live 9-7-2021 - DO NOT DELETE',      # a hand-made backup
    'sandbox-colleague',                        # somebody's sandbox: plain hyphenated, indistinguishable in SHAPE from ours
    'backup-20260914-013000',                   # the backup label WITHOUT our prefix -- not ours
    'DKJ-SOMETHING',                            # a near-miss in the other case
    '',
    '   '
)) {
    Assert-True (-not (Test-RepoOwnedThemeName -Name $foreign)) "not owned by this repo: '$foreign'"
}

# THE BARE PREFIX IS NOT A NAME THIS REPO'S COMPOSERS CAN PRODUCE, so it is not owned. A theme called
# exactly that is far more likely to be somebody experimenting than something to delete.
Assert-True (-not (Test-RepoOwnedThemeName -Name $prefix)) "the bare prefix alone is not owned: '$prefix'"

# CASE-SENSITIVE, DELIBERATELY AND UNLIKE Get-ExternalThemeWarning ONE FILE OVER. That function asks
# "might this be a third party's?" and a loose match costs a needless warning; this one asks "may I
# DELETE this?", where a loose match lets somebody else's theme into the delete set.
Assert-True (-not (Test-RepoOwnedThemeName -Name ($prefix.ToUpper() + 'feat-x'))) 'the ownership test is case-SENSITIVE: the destructive question takes the strict reading'

# ---------------------------------------------------------------------------------------------------
Write-Host ''
Write-Host 'Composing the reserved names' -ForegroundColor Cyan

Assert-Equal ($prefix + 'feat-1965-theme-lifecycle') (Get-RepoPreviewThemeName -FlatBranchName 'feat-1965-theme-lifecycle') 'a preview name is the prefix plus the flattened branch name'
Assert-True  (Test-RepoOwnedThemeName -Name (Get-RepoPreviewThemeName -FlatBranchName 'feat-x'))                            '...and what it composes is recognised as ours, which is what makes the sweep able to find it'

# DOUBLE-PREFIXING IS THE FAILURE THAT LEAVES AN ORPHAN. A caller that hands back the name it found
# would otherwise create 'dkj-dkj-feat-x' -- a theme neither the lookup nor the sweep recognises, on a
# store with a finite ceiling.
Assert-Equal ($prefix + 'feat-x') (Get-RepoPreviewThemeName -FlatBranchName ($prefix + 'feat-x')) 'an already-prefixed name is returned unchanged rather than prefixed twice'

Assert-Throws { Get-RepoPreviewThemeName -FlatBranchName 'feat/1965-x' } 'a name still carrying a slash is refused here rather than by an opaque CLI error' -Contains "may not contain '/'"
Assert-Throws { Get-RepoPreviewThemeName -FlatBranchName '   ' }         'a blank branch name is refused'

# --- SHOPIFY'S 50-CHARACTER CEILING (inbound #2055) ------------------------------------------------
#
# THE LITERAL 50 IS ASSERTED ON PURPOSE rather than read back from the lib: it is the VENDOR's number,
# and a test that reads the same constant the function reads would agree with any value somebody put
# there. This is the one assert in the file whose subject is not this repo's own convention.
#
# THE MEASURED CASE, from the consumer that filed it: branch
# 'liquid/477-continue-browsing-below-model-picker' composes to 51 characters, one over, and the
# creating push was refused by the platform with 'Name is too long (maximum is 50 characters)'.
$overLongFlat = 'liquid-477-continue-browsing-below-model-picker'
$bounded      = Get-RepoPreviewThemeName -FlatBranchName $overLongFlat
Assert-True (($prefix + $overLongFlat).Length -gt 50)      'the measured branch name really does compose over the ceiling -- otherwise the asserts below prove nothing'
Assert-True ($bounded.Length -le 50)                       'an over-long preview name is shortened to the 50-character ceiling instead of being refused by the platform'
Assert-True ($bounded.StartsWith($prefix))                 '...keeping the reserved prefix, which is the only key the sweep has'
Assert-True (Test-RepoOwnedThemeName -Name $bounded)       '...so a shortened preview is still recognised as ours'

# A NAME THAT FITS IS UNTOUCHED. This is what keeps every preview created before the ceiling landed
# findable by the lookup and sparable by the sweep -- a rewrite here would orphan all of them at once.
Assert-Equal ($prefix + 'feat-x') (Get-RepoPreviewThemeName -FlatBranchName 'feat-x') 'a name that fits is returned unchanged, so existing previews keep their names'

# IDEMPOTENT ON ITS OWN OUTPUT, which the already-prefixed path depends on: the lookup hands back the
# name it found, and a second truncate-and-hash would compose a theme nobody created.
Assert-Equal $bounded (Get-RepoPreviewThemeName -FlatBranchName $bounded) 'a shortened name handed back is returned unchanged rather than shortened twice'

# THE DISCRIMINATOR IS THE WHOLE REASON THIS IS NOT PLAIN TRUNCATION. Two branches sharing a long
# enough head would otherwise map onto ONE theme and push over each other -- a wrong preview reviewed
# as if it were the right one, which is worse than the failed push this repairs.
$sharedHeadA = Get-RepoPreviewThemeName -FlatBranchName ($overLongFlat + '-variant-a')
$sharedHeadB = Get-RepoPreviewThemeName -FlatBranchName ($overLongFlat + '-variant-b')
Assert-True ($sharedHeadA -ne $sharedHeadB) 'two long branch names sharing a head compose to DIFFERENT theme names'
Assert-Equal $sharedHeadA (Get-RepoPreviewThemeName -FlatBranchName ($overLongFlat + '-variant-a')) '...and the shortened name is deterministic, which is what lets three call sites agree on it'

# THE CEILING IS A PARAMETER so a consumer can pin it if Shopify moves the number.
Assert-True ((Get-RepoPreviewThemeName -FlatBranchName $overLongFlat -MaxLength 30).Length -le 30) '-MaxLength pins the ceiling'

# AND A CEILING IT CANNOT HONOUR IS REFUSED rather than quietly exceeded: under the prefix plus the
# discriminator there is no room left for a label, and an unlabelled name is not one this repo's
# composers can ever produce.
Assert-Throws { Get-RepoPreviewThemeName -FlatBranchName $overLongFlat -MaxLength 8 } 'a ceiling too small for the prefix plus the discriminator is refused' -Contains 'smallest workable ceiling'

$stamp = [datetime]::new(2026, 9, 14, 1, 30, 0)
Assert-Equal ($prefix + 'backup-20260914-013000') (Get-BackupThemeName -Timestamp $stamp) 'a backup name carries a sortable timestamp'
Assert-True  (Test-BackupThemeName -Name (Get-BackupThemeName -Timestamp $stamp))         '...and is recognised as a backup'
Assert-True  (Test-RepoOwnedThemeName -Name (Get-BackupThemeName -Timestamp $stamp))      '...and as ours'

# SORTABLE IS THE POINT: rotation orders candidates without parsing a date out of a name.
$older = Get-BackupThemeName -Timestamp ([datetime]::new(2026, 9, 13, 23, 59, 59))
$newer = Get-BackupThemeName -Timestamp ([datetime]::new(2026, 9, 14, 0,  0,  1))
Assert-True ($older -lt $newer) 'backup names sort lexically in time order'

# A PREVIEW IS NOT A BACKUP. If it were, the sweep and rotation would both claim it.
Assert-True (-not (Test-BackupThemeName -Name (Get-RepoPreviewThemeName -FlatBranchName 'feat-x'))) 'a repo-owned PREVIEW is not a backup, so rotation can never take one'
Assert-True (-not (Test-BackupThemeName -Name 'backup-20260914-013000'))                            'and an unprefixed theme called backup-... is not ours to rotate'

# A FULL STORE IS REFUSED BEFORE THE DUPLICATE (#4157). Measured: 20 themes, the duplicate failed, and the
# runbook swept previews only after the push the missing backup blocked.
$slotFull = Get-ThemeSlotVerdict -Count 20
Assert-True $slotFull.Full 'at Shopify''s 20-theme limit the store has no slot for a backup'
Assert-True ($slotFull.Message -match '20/20' -and $slotFull.Message -match 'sweep-preview-themes') 'and the refusal names the count and the sweep that frees a slot'
Assert-True (-not (Get-ThemeSlotVerdict -Count 19).Full) 'one below the limit there is room'
Assert-Equal '' (Get-ThemeSlotVerdict -Count 19).Message 'and nothing is said'
Assert-True (Get-ThemeSlotVerdict -Count 5 -Limit 5).Full 'the limit is a parameter, so a changed number is one argument'
# A COUNT ABOVE THE LIMIT PROVES THE LIMIT IS WRONG (#4388): not Full, so nothing is refused.
$slotOver = Get-ThemeSlotVerdict -Count 43 -Limit 20
Assert-True ($slotOver.LimitExceeded -and -not $slotOver.Full) '43 themes against a limit of 20: LimitExceeded and not Full'
Assert-True ($slotOver.Message -match 'Get-ShopifyThemeLimit' -and $slotOver.Message -match '100') '...the message names the seam to answer and the Shopify Plus number'
Assert-True (-not (Get-ThemeSlotVerdict -Count 43 -Limit 100).Full -and -not (Get-ThemeSlotVerdict -Count 43 -Limit 100).LimitExceeded) '43 themes against a limit of 100: room'
Assert-True ((Get-ThemeSlotVerdict -Count 20 -Limit 20).Full -and -not (Get-ThemeSlotVerdict -Count 20 -Limit 20).LimitExceeded) '20/20 is still Full'
$backupSrc = [System.IO.File]::ReadAllText((Join-Path $RepoRoot 'scripts\task\backup-live-theme.ps1'))
Assert-True ($backupSrc.Contains('Resolve-ShopifyThemeLimit -Answer $seam.ThemeLimit')) 'backup-live-theme passes the store''s limit, read through the one helper'
$slotAt = $backupSrc.IndexOf('Get-ThemeSlotVerdict -Count')
$dupAt  = $backupSrc.IndexOf('Invoke-ShopifyCli -Arguments $dupArgs')
Assert-True ($slotAt -gt 0 -and $dupAt -gt $slotAt) 'backup-live-theme asks for a slot before it runs the duplicate'
Assert-True ($backupSrc -notmatch 'The duplicate was created but') 'and never again claims a duplicate it cannot find was created'

# ---------------------------------------------------------------------------------------------------
Write-Host ''
Write-Host 'Does the fill wait take another sample? (the still-filling copy refused at a fixed clock, #3732)' -ForegroundColor Cyan

$t0 = [datetime]'2026-11-02T09:12:24'
$soft = $t0.AddMinutes(20)
$hard = $t0.AddMinutes(60)
# THE MEASURED SHAPE, from BWJ-Development/smartwatchbanden (#3729): 661 files at 20 minutes, rising 3-4 per sample.
$rising = @(537, 541, 544, 548, 551, 555, 658, 661)
$w = Get-ThemeFillWaitDecision -Samples @() -Now $t0 -Deadline $soft -HardDeadline $hard
Assert-True ($w.Continue -and -not $w.Extended) 'inside the soft deadline the wait goes on, with no samples at all'
$w = Get-ThemeFillWaitDecision -Samples $rising -Now $soft -Deadline $soft -HardDeadline $hard
Assert-True ($w.Continue -and $w.Extended) 'past the soft deadline a copy still growing is waited on -- the measured case'
Assert-True ($w.Reason.Contains('661')) '...and the reason names the count it reached'
$w = Get-ThemeFillWaitDecision -Samples @(700, 738, 738, 738, 738, 738, 738, 738) -Now $soft -Deadline $soft -HardDeadline $hard
Assert-True (-not $w.Continue) 'a copy flat over the whole growth window ends the wait, and the caller judges it short as before'
$w = Get-ThemeFillWaitDecision -Samples @(700, 701, 701, 701, 701, 701, 701) -Now $soft -Deadline $soft -HardDeadline $hard
Assert-True $w.Continue 'growth anywhere in the window keeps the wait going -- a pause between bursts is not a stall'
$w = Get-ThemeFillWaitDecision -Samples $rising -Now $hard -Deadline $soft -HardDeadline $hard
Assert-True (-not $w.Continue) 'the hard cap ends the wait whatever the count does'
$w = Get-ThemeFillWaitDecision -Samples @(661) -Now $soft -Deadline $soft -HardDeadline $hard
Assert-True (-not $w.Continue) 'one sample past the deadline cannot show growth, so the wait ends'
Assert-Equal 3 $script:ThemeFillHardCapFactor 'the hard cap is three times the wait -- live-preflight bounds its backup run by the same factor'

# #3926: every sample is a full pull, so the pause is never shorter than the pull, and a resume reuses live's count.
Assert-Equal 30 (Get-ThemeFillSleepSeconds -PollSeconds 30 -LastSampleSeconds 12.4) 'a pull quicker than the poll interval leaves the interval as it was'
Assert-Equal 75 (Get-ThemeFillSleepSeconds -PollSeconds 30 -LastSampleSeconds 74.2) 'a pull slower than the interval sets the pause, so the wait spends at most half its time pulling'
Assert-Equal 30 (Get-ThemeFillSleepSeconds -PollSeconds 30) 'without a measured pull the interval holds'
$now = [datetime]::new(2026, 11, 9, 12, 0, 0, [DateTimeKind]::Utc)
$rec = Format-PreviewLiveCountRecord -LiveThemeId '1234' -Count 910 -At $now.AddHours(-1)
Assert-Equal '1234:910:202611091100' $rec 'the live-count record names the live id, the count and when, in UTC'
Assert-Equal 910 (Get-PreviewLiveCountFromRecord -Record $rec -LiveThemeId '1234' -Now $now) 'a resume an hour later reuses the count the first run took'
Assert-Equal -1 (Get-PreviewLiveCountFromRecord -Record $rec -LiveThemeId '5678' -Now $now) '...but not once live has been republished under another id'
Assert-Equal -1 (Get-PreviewLiveCountFromRecord -Record $rec -LiveThemeId '1234' -Now $now.AddHours(30)) '...nor a day later'
Assert-Equal -1 (Get-PreviewLiveCountFromRecord -Record '1234:0:202611091100' -LiveThemeId '1234' -Now $now) '...nor a count of zero'
Assert-Equal -1 (Get-PreviewLiveCountFromRecord -Record 'garbage' -LiveThemeId '1234' -Now $now) '...nor a record that does not parse'
Assert-Equal -1 (Get-PreviewLiveCountFromRecord -Record '' -LiveThemeId '1234' -Now $now) 'no record means live is counted again'

Write-Host ''
Write-Host 'Has the duplicate finished filling? (the silent half-empty backup, #1965 point 3)' -ForegroundColor Cyan

# THE MEASURED SHAPE, from the consumer: 38 -> 538 -> 738 -> 833 files over roughly eight minutes,
# with the CLI having returned long before.
Assert-Equal 'filling'  (Get-ThemeFillVerdict -Samples @(38)                     -SourceFileCount 833).Verdict 'one sample is never settled -- the count is also flat before the copy starts'
Assert-Equal 'filling'  (Get-ThemeFillVerdict -Samples @(38, 538)               -SourceFileCount 833).Verdict 'a moving count is still filling'
Assert-Equal 'filling'  (Get-ThemeFillVerdict -Samples @(538, 738, 833)         -SourceFileCount 833).Verdict 'reaching the source count once is not enough while the count is still moving'
Assert-Equal 'complete' (Get-ThemeFillVerdict -Samples @(538, 833, 833)         -SourceFileCount 833).Verdict 'settled AND matching the source is complete'

# THE REFUSAL THIS FUNCTION EXISTS FOR: stable and BELOW the source. The theme exists, is correctly
# named and has the right role -- nothing looks wrong until somebody needs it.
$short = Get-ThemeFillVerdict -Samples @(738, 738, 738) -SourceFileCount 833
Assert-Equal 'short' $short.Verdict                'a count that settles BELOW the source is short, not complete'
Assert-True  ($short.Reason.Contains('833'))       '...and the reason names what was expected'
Assert-True  ($short.Reason.Contains('738'))       '...and what was found'
Assert-Equal 738 $short.Count                      '...and the settled count is reported'

# AN UNKNOWN SOURCE COUNT IS ANSWERED HONESTLY. A caller that could not read the source has not
# measured anything, and 'complete' there would put this function's name on a guess.
Assert-Equal 'unknown' (Get-ThemeFillVerdict -Samples @(833, 833)).Verdict                      'no source count means the verdict is unknown, never complete'
Assert-Equal 'unknown' (Get-ThemeFillVerdict -Samples @()          -SourceFileCount 833).Verdict 'no samples at all is unknown'

# A COPY LARGER THAN THE SOURCE IS NOT SHORT. It can legitimately happen -- the source is read at a
# different moment than the copy -- and refusing there would block a backup that is demonstrably whole.
Assert-Equal 'complete' (Get-ThemeFillVerdict -Samples @(840, 840) -SourceFileCount 833).Verdict 'a copy at or above the source count is complete'

# THE STABILITY WINDOW IS A PARAMETER, because the measured growth came in BURSTS with pauses between
# them -- two equal samples across one pause is exactly the false 'complete' this guards.
Assert-Equal 'filling'  (Get-ThemeFillVerdict -Samples @(738, 738)      -SourceFileCount 738 -StableSamples 3).Verdict 'a wider stability window is not yet satisfied by two equal samples'
Assert-Equal 'complete' (Get-ThemeFillVerdict -Samples @(738, 738, 738) -SourceFileCount 738 -StableSamples 3).Verdict '...and is satisfied by three'

# ---------------------------------------------------------------------------------------------------
Write-Host ''
Write-Host 'The sweep plan -- every theme gets a row, and only ours may go' -ForegroundColor Cyan

# A MINIATURE OF THE CONSUMER'S STORE. The proportions are what matter: a handful of ours among
# other people's, with live in the middle.
$store = @(
    [pscustomobject]@{ id = '100'; name = 'Impact';                              role = 'main' },
    [pscustomobject]@{ id = '101'; name = ($prefix + 'feat-1900-old');           role = 'unpublished' },
    [pscustomobject]@{ id = '102'; name = ($prefix + 'feat-1965-theme-lifecycle'); role = 'unpublished' },
    [pscustomobject]@{ id = '103'; name = ($prefix + 'backup-20260914-013000');  role = 'unpublished' },
    [pscustomobject]@{ id = '104'; name = 'theme-vendor/feat/upsell-options';    role = 'unpublished' },
    [pscustomobject]@{ id = '105'; name = 'cro-test-branch-4471';                role = 'unpublished' },
    [pscustomobject]@{ id = '106'; name = 'sandbox-colleague';                   role = 'unpublished' },
    [pscustomobject]@{ id = '107'; name = ($prefix + 'feat-1800-dev');           role = 'development' },
    [pscustomobject]@{ id = '108'; name = 'Kopie live 9-7-2021 - DO NOT DELETE'; role = 'unpublished' },
    [pscustomobject]@{ id = '109'; name = ($prefix + 'fix-2032-parked-branch');  role = 'unpublished' }
)

$plan = Get-ThemeSweepPlan -Themes $store -LiveThemeId '100' -KeepNames @($prefix + 'feat-1965-theme-lifecycle') `
    -LivingBranchNames @($prefix + 'fix-2032-parked-branch') -ExternalPrefixes @('theme-vendor/')

Assert-Equal $store.Count $plan.Count 'EVERY theme gets a row, including the ones that stay -- a summary listing only the delete set is unfalsifiable'

function Get-Row { param($Id) @($plan | Where-Object { $_.Id -eq $Id })[0] }

Assert-True ((Get-Row '101').Sweep)      'a spent preview created by this repo is swept'
Assert-True (-not (Get-Row '102').Sweep) 'the CURRENT branch''s own preview is kept'
Assert-True (-not (Get-Row '103').Sweep) 'the backup is kept -- only rotation may remove one'
Assert-True (-not (Get-Row '100').Sweep) 'the live theme is kept'
Assert-True (-not (Get-Row '104').Sweep) 'the agency''s theme is kept'
Assert-True (-not (Get-Row '105').Sweep) 'the experimentation tool''s theme is kept'
Assert-True (-not (Get-Row '106').Sweep) 'a colleague''s sandbox is kept, even though its SHAPE is indistinguishable from ours'
Assert-True (-not (Get-Row '107').Sweep) 'a repo-owned theme in role development is kept -- somebody is running `shopify theme dev` on it'
Assert-True (-not (Get-Row '108').Sweep) 'the hand-made backup is kept'
Assert-True (-not (Get-Row '109').Sweep) 'inbound #2032: a branch that is still alive ELSEWHERE -- not the branch this run stands on -- is kept too'

Assert-Equal 1 (@($plan | Where-Object { $_.Sweep }).Count) 'exactly one theme in this store is sweepable'

# EACH REFUSAL CARRIES ITS OWN REASON, so a dry run reads as "here is what I looked at and why each
# one lives" rather than as a list with one explanation stretched over it.
foreach ($row in @($plan | Where-Object { -not $_.Sweep })) {
    Assert-True ([bool]$row.Reason) "the kept row for '$($row.Name)' says WHY"
}
Assert-True ((Get-Row '104').Reason.Contains($prefix))       'the ownership refusal names the prefix that was missing, so the reader can see what makes a theme ours'
Assert-True ((Get-Row '107').Reason.Contains('development')) 'the role refusal names the role it found'
Assert-True ((Get-Row '103').Reason.Contains('rotate'))      'the backup refusal points at rotation rather than reading as a plain skip'
Assert-True ((Get-Row '102').Reason.Contains('current branch')) 'the kept-name refusal says it is the branch you are standing on'
Assert-True ((Get-Row '109').Reason.Contains('still exists')) 'the living-branch refusal has its OWN reason, distinct from "current branch" -- it is false for every row but one'

# ---------------------------------------------------------------------------------------------------
Write-Host ''
Write-Host 'Inbound #2032 -- a preview is spared only when its branch is actually named as living' -ForegroundColor Cyan

# THE BUG ITSELF, REPRODUCED: sparing only the CURRENT branch's own preview swept a parked branch's
# preview exactly like a merged branch's -- the one round that is not recoverable. Without
# -LivingBranchNames the theme above is offered for the sweep like any other spent preview.
$parkedOnly = @([pscustomobject]@{ id = '110'; name = ($prefix + 'fix-2032-parked-branch'); role = 'unpublished' })
$parkedPlan = Get-ThemeSweepPlan -Themes $parkedOnly -LiveThemeId '100'
Assert-True $parkedPlan[0].Sweep 'without -LivingBranchNames, a parked branch''s preview is swept just like a merged one -- #2032 reproduced'

# ...AND NAMING THE BRANCH AS LIVING IS WHAT SPARES IT.
$parkedFixed = Get-ThemeSweepPlan -Themes $parkedOnly -LiveThemeId '100' -LivingBranchNames @($prefix + 'fix-2032-parked-branch')
Assert-True (-not $parkedFixed[0].Sweep)                     '...and naming it in -LivingBranchNames spares it'
Assert-True ($parkedFixed[0].Reason.Contains('still exists')) '...with its own reason'

# A NAME IN BOTH -KeepNames AND -LivingBranchNames IS KEPT UNDER THE CURRENT-BRANCH REASON, since
# that test runs FIRST -- the order is the thing worth pinning, not merely that both spare it.
$bothPlan = Get-ThemeSweepPlan -Themes @([pscustomobject]@{ id = '111'; name = ($prefix + 'feat-both'); role = 'unpublished' }) `
    -LiveThemeId '100' -KeepNames @($prefix + 'feat-both') -LivingBranchNames @($prefix + 'feat-both')
Assert-True (-not $bothPlan[0].Sweep)                          'a name in both -KeepNames and -LivingBranchNames is kept'
Assert-True ($bothPlan[0].Reason.Contains('current branch'))   '...under the CURRENT-BRANCH reason, since that test runs first'

# ---------------------------------------------------------------------------------------------------
Write-Host ''
Write-Host '#4613 -- before the push, only a preview an earlier release took live is spent' -ForegroundColor Cyan

# THE CONTRADICTION ITSELF: the live guard calls a theme spent only once its work is live, and before
# the push this release's own preview is merged and not live. Named in -NotYetLiveNames, it is held.
$twoReleases = @(
    [pscustomobject]@{ id = '120'; name = ($prefix + 'feat-earlier-release'); role = 'unpublished' },
    [pscustomobject]@{ id = '121'; name = ($prefix + 'feat-this-release');    role = 'unpublished' }
)
$prePush = Get-ThemeSweepPlan -Themes $twoReleases -LiveThemeId '100' -NotYetLiveNames @($prefix + 'feat-this-release')
Assert-True       (@($prePush | Where-Object { $_.Id -eq '120' })[0].Sweep)  'before the push, an earlier release''s preview is still swept'
$heldRow = @($prePush | Where-Object { $_.Id -eq '121' })[0]
Assert-True (-not $heldRow.Sweep)                                             '...and this release''s own preview is held'
Assert-True $heldRow.HeldForPush                                             '...flagged HeldForPush, which the script counts on'
Assert-True (-not (@($prePush | Where-Object { $_.Id -eq '120' })[0].HeldForPush)) '...and a swept row is not flagged'
Assert-True ($heldRow.Reason.Contains('after the push'))                      '...which says when it may go'

# AFTER THE PUSH NOTHING CHANGES: no -NotYetLiveNames, the aftercare sweep takes both.
$postPush = Get-ThemeSweepPlan -Themes $twoReleases -LiveThemeId '100'
Assert-Equal 2 (@($postPush | Where-Object { $_.Sweep }).Count) 'after the push (no -NotYetLiveNames) both previews are swept, as before'

# THE EARLIER REFUSALS STILL WIN: a living branch's preview keeps the living-branch reason.
$livingFirst = Get-ThemeSweepPlan -Themes $twoReleases -LiveThemeId '100' `
    -LivingBranchNames @($prefix + 'feat-this-release') -NotYetLiveNames @($prefix + 'feat-this-release')
Assert-True (@($livingFirst | Where-Object { $_.Id -eq '121' })[0].Reason.Contains('still exists')) 'a living branch is reported as living, since that test runs first'

# THE MERGED-BRANCH READER: both merge-subject shapes, and nothing guessed out of a squash subject.
$subjects = @(
    'merge: feat/4609-prepare-release-notes-url-summary (#4615)',
    'fold: feat/4609-prepare-release-notes-url-summary changelog (#4615)',
    'Merge pull request #12 from DKJ-Solutions/fix/cart-badge',
    'Fix the cart badge (#13)',
    'merge: feat/4609-prepare-release-notes-url-summary (#4615)',
    $null, ''
)
$merged = @(Get-MergedBranchNamesFromSubjects -Subjects $subjects)
Assert-Equal 2 $merged.Count 'two merged branches are read, once each'
Assert-True ($merged -contains 'feat/4609-prepare-release-notes-url-summary') 'the ship-pr merge subject names its branch'
Assert-True ($merged -contains 'fix/cart-badge')                              'GitHub''s merge-button subject names its branch, owner stripped'
Assert-Equal 0 @(Get-MergedBranchNamesFromSubjects -Subjects @('Fix the cart badge (#13)')).Count 'a squash subject names no branch, and none is guessed'
Assert-Equal 0 @(Get-MergedBranchNamesFromSubjects -Subjects @()).Count 'an empty history names none'

# THE SCRIPT IS WIRED FAIL-CLOSED: unreadable history refuses -BeforePush -Execute, and the plan gets
# every name NOT shown live -- not the names shown unlive, which would let a squash merge through.
$sweepSrc = Get-Content -Raw -LiteralPath (Join-Path $RepoRoot 'scripts\task\sweep-preview-themes.ps1')
Assert-True ($sweepSrc.Contains('$alreadyLivePreviewNames -notcontains $_')) 'sweep-preview-themes hands the plan every name not shown live (fail closed)'
Assert-True ($sweepSrc.Contains('-NotYetLiveNames $notYetLiveNames'))         '...and passes it to the plan'
Assert-True ($sweepSrc.Contains('Where-Object { $_.HeldForPush }'))             '...and counts the held rows by the flag, not by the reason''s wording'
Assert-True ($sweepSrc.IndexOf('REFUSED: $historyWarning') -gt 0)             '...and refuses under -Execute when the tag or history cannot be read'

# ---------------------------------------------------------------------------------------------------
Write-Host ''
Write-Host 'The sweep refuses wholesale in the states where it cannot be sure' -ForegroundColor Cyan

# NO LIVE ID: the one thing standing between a sweep and the live theme is knowing which theme that
# is. Missing, nothing is swept -- not "everything except the one with role main".
$blind = Get-ThemeSweepPlan -Themes $store -LiveThemeId '' -ExternalPrefixes @()
Assert-Equal 0 (@($blind | Where-Object { $_.Sweep }).Count) 'with no live theme id known, NOTHING is swept'
Assert-True  (@($blind | Where-Object { $_.Id -eq '101' })[0].Reason.Contains('no live theme id')) '...and the reason says so rather than looking like an ownership miss'

# THE DOUBLED LIVE CHECK. The id says one theme is live and the STORE says another -- the day they
# disagree is the day one of them is the only guard left.
$moved = @(
    [pscustomobject]@{ id = '200'; name = ($prefix + 'feat-x'); role = 'main' },
    [pscustomobject]@{ id = '201'; name = ($prefix + 'feat-y'); role = 'unpublished' }
)
$movedPlan = Get-ThemeSweepPlan -Themes $moved -LiveThemeId '999'
Assert-True (-not (@($movedPlan | Where-Object { $_.Id -eq '200' })[0].Sweep)) 'a theme the STORE calls live is kept even when repo-config names a different id'
Assert-True  (@($movedPlan | Where-Object { $_.Id -eq '200' })[0].Reason.Contains('role')) '...on the role, which is the half that is current'

# A NAMESPACE COLLISION IS RESOLVED AWAY FROM DELETING.
$collision = @([pscustomobject]@{ id = '300'; name = ($prefix + 'vendorthing'); role = 'unpublished' })
$colPlan = Get-ThemeSweepPlan -Themes $collision -LiveThemeId '100' -ExternalPrefixes @($prefix + 'vendor')
Assert-True (-not $colPlan[0].Sweep)                       'a repo-prefixed name that ALSO matches a third-party prefix is refused'
Assert-True ($colPlan[0].Reason.Contains('collision'))     '...and says it is refusing rather than resolving the collision'

# AN UNNAMEABLE THEME IS NEVER DELETED.
$noId = Get-ThemeSweepPlan -Themes @([pscustomobject]@{ id = ''; name = ($prefix + 'feat-z'); role = 'unpublished' }) -LiveThemeId '100'
Assert-True (-not $noId[0].Sweep) 'a theme with no id is never swept -- nothing that cannot be named can be deleted'

Assert-Equal 0 (Get-ThemeSweepPlan -Themes @() -LiveThemeId '100').Count 'an empty store produces an empty plan rather than an error'

# ---------------------------------------------------------------------------------------------------
Write-Host ''
Write-Host 'Rotation -- exactly one backup, and it refuses rather than emptying the store' -ForegroundColor Cyan

$withBackups = @(
    [pscustomobject]@{ id = '100'; name = 'Impact';                             role = 'main' },
    [pscustomobject]@{ id = '400'; name = ($prefix + 'backup-20260901-120000'); role = 'unpublished' },
    [pscustomobject]@{ id = '401'; name = ($prefix + 'backup-20260914-013000'); role = 'unpublished' },
    [pscustomobject]@{ id = '402'; name = ($prefix + 'feat-x');                 role = 'unpublished' },
    [pscustomobject]@{ id = '403'; name = 'Kopie live 9-7-2021 - DO NOT DELETE'; role = 'unpublished' }
)

$rot = Get-BackupRotationPlan -Themes $withBackups -KeepId '401'
Assert-Equal 2 $rot.Count                                             'rotation''s subject is the backup namespace and nothing else -- two rows, not five'
Assert-True  (-not (@($rot | Where-Object { $_.Id -eq '401' })[0].Delete)) 'the backup just created and verified is retained'
Assert-True  (@($rot | Where-Object { $_.Id -eq '400' })[0].Delete)        'the previous backup rotates out'
Assert-Equal 0 (@($rot | Where-Object { $_.Id -in @('402', '403', '100') }).Count) 'a preview, the hand-made backup and live are not in the plan at all'

# THE TWO REFUSALS. Both are states in which the tempting reading empties the store's only backup.
Assert-Throws { Get-BackupRotationPlan -Themes $withBackups -KeepId '' } `
    'rotation refuses with an empty keep-id -- the signature of a create or verify that did not reach a usable theme' -Contains 'no backup'
Assert-Throws { Get-BackupRotationPlan -Themes $withBackups -KeepId '999' } `
    'rotation refuses when the survivor is not in the list it was given -- caller and store disagree' -Contains 'delete every backup'

# A BACKUP RESTORED TO LIVE KEEPS ITS NAME (#2589), so it sits in the backup namespace with the store's
# live role -- and the next run must not plan it as 'the previous backup'.
$restored = @(
    [pscustomobject]@{ id = '400'; name = ($prefix + 'backup-20260914-013000'); role = 'main' },
    [pscustomobject]@{ id = '401'; name = ($prefix + 'backup-20260915-013000'); role = 'unpublished' }
)
$rr = Get-BackupRotationPlan -Themes $restored -KeepId '401'
Assert-True  (-not (@($rr | Where-Object { $_.Id -eq '400' })[0].Delete)) 'a backup the store reports as role main is the restored live theme, and it is never rotated out'
Assert-True  ((@($rr | Where-Object { $_.Id -eq '400' })[0].Reason) -match 'restored') '...and the row says why'
$rrLive = Get-BackupRotationPlan -Themes @(
    [pscustomobject]@{ id = '400'; name = ($prefix + 'backup-20260914-013000'); role = 'live' },
    [pscustomobject]@{ id = '401'; name = ($prefix + 'backup-20260915-013000'); role = 'unpublished' }
) -KeepId '401'
Assert-True  (-not $rrLive[0].Delete) 'the role spelled live is refused the same way'

# A FIRST-EVER CUT HAS ONE BACKUP AND NOTHING TO ROTATE.
$first = Get-BackupRotationPlan -Themes @([pscustomobject]@{ id = '401'; name = ($prefix + 'backup-20260914-013000'); role = 'unpublished' }) -KeepId '401'
Assert-Equal 1 $first.Count            'the first cut plans one row'
Assert-True  (-not $first[0].Delete)   '...and deletes nothing'

# ---------------------------------------------------------------------------------------------------
Write-Host ''
Write-Host '-VerifyExisting -- adopting a copy a timed-out run left standing (#3733)' -ForegroundColor Cyan

# THE ADOPTED COPY BECOMES ROTATION'S SURVIVOR, so every theme that is not one of our backups is refused.
$ok = Get-ExistingBackupVerdict -Themes $withBackups -ThemeId '400' -LiveId '100'
Assert-True  $ok.Accepted                                  'an existing backup of ours, not live, is adopted'
Assert-Equal ($prefix + 'backup-20260901-120000') $ok.Name '...and its name is read off the theme list'
Assert-Equal '400' (Get-ExistingBackupVerdict -Themes $withBackups -ThemeId ' 400 ' -LiveId '100').Id 'the id is trimmed before it is matched'

Assert-True (-not (Get-ExistingBackupVerdict -Themes $withBackups -ThemeId '' -LiveId '100').Accepted)    'an empty id is refused'
Assert-True (-not (Get-ExistingBackupVerdict -Themes $withBackups -ThemeId '999' -LiveId '100').Accepted) 'an id the store does not hold is refused'
Assert-True (-not (Get-ExistingBackupVerdict -Themes $withBackups -ThemeId '100' -LiveId '100').Accepted) 'the configured live theme is refused -- it is the source, never its own backup'
Assert-True (-not (Get-ExistingBackupVerdict -Themes $withBackups -ThemeId '402' -LiveId '100').Accepted) 'a repo-owned PREVIEW is refused -- it is not a backup'
Assert-True (-not (Get-ExistingBackupVerdict -Themes $withBackups -ThemeId '403' -LiveId '100').Accepted) 'a hand-made theme outside the namespace is refused, whatever its name says'
$restoredVerdict = Get-ExistingBackupVerdict -Themes $restored -ThemeId '400' -LiveId '100'
Assert-True  (-not $restoredVerdict.Accepted)              'a backup the store reports as role main is refused -- a restored backup is live (#2589)'
Assert-True  ($restoredVerdict.Reason -match 'restored')   '...and the reason says why'

# AND ITS ROTATION IS THE ORDINARY ONE: adopted 400 is kept, the newer 401 rotates out.
$adoptRot = Get-BackupRotationPlan -Themes $withBackups -KeepId $ok.Id
Assert-True (-not (@($adoptRot | Where-Object { $_.Id -eq '400' })[0].Delete)) 'the adopted copy is the one retained'
Assert-True (@($adoptRot | Where-Object { $_.Id -eq '401' })[0].Delete)        '...and every other backup of ours rotates out'

# ---------------------------------------------------------------------------------------------------
Write-Host ''
Write-Host 'The cut/push order warning' -ForegroundColor Cyan

Assert-Equal '' (Get-CutOrderWarning -TrunkIsLive $true) 'the documented order (push, then cut) is silent'
$warn = Get-CutOrderWarning -TrunkIsLive $false
Assert-True ([bool]$warn)                             'a cut taken before the push warns'
Assert-True ($warn.Contains('push-then-cut'))         '...naming the order this workflow runs'
Assert-True ($warn.Contains('THEME-LIFECYCLE'))       '...and where the rule is written down'
# A GIT-CONNECTED STORE NEVER PUSHES (#3013): named, the deploy branch turns the line into a promotion.
$conn = Get-CutOrderWarning -TrunkIsLive $false -DeployBranch 'live'
Assert-True ($conn.Contains("promoted into 'live'"))  'a connected store is told the trunk has not been promoted'
Assert-True ($conn.Contains('promote-then-cut'))      '...naming the order it runs'
Assert-True (-not $conn.Contains('pushed'))           '...and never a push it does not make'
Assert-Equal $warn (Get-CutOrderWarning -TrunkIsLive $false -DeployBranch '  ') 'a blank deploy branch is the CLI wording'
Assert-Equal '' (Get-CutOrderWarning -TrunkIsLive $true -DeployBranch 'live') 'a promoted trunk is silent'

# BOTH CALLERS READ 'short' THE SAME WAY (#2350, Dave, September 23, 2026): it ends a wait only once the
# deadline has passed. backup-live-theme used to break on the first 'short' while push-preview waited it
# out, and the loops themselves drive a live store, so no scenario here can run them. What CAN be held is
# the shape that made them disagree: a poll loop that breaks on 'short'.
foreach ($caller in @('scripts\task\backup-live-theme.ps1', 'scripts\task\push-preview.ps1')) {
    $callerText = [System.IO.File]::ReadAllText((Join-Path $RepoRoot $caller))
    Assert-True ($callerText -match "Verdict -eq 'complete'\)\s*\{\s*break\s*\}") "$caller ends its fill wait early on 'complete'"
    Assert-True (-not ($callerText -match "Verdict -eq 'short'\)\s*\{\s*break\s*\}")) "$caller does NOT end its fill wait on 'short' -- that is judged after the deadline"
}

# --- #2568: a copy short on named paths the trunk holds identically ---------------------------------
# The measured case: two duplicates of live each settled at 535 of 539, lacking the same four templates.
$src = @('templates/index.json', 'templates/page.spring.json', 'templates/blog.context.nl.json', 'sections/a.liquid')
$copy = @('sections/a.liquid', 'templates/index.json')
$gone = Get-ThemeShortfallPaths -SourcePaths $src -CopyPaths $copy
Assert-Equal 2 @($gone).Count 'the shortfall names exactly the source paths the copy lacks'
Assert-Equal 'templates/blog.context.nl.json,templates/page.spring.json' ($gone -join ',') '...ordinally sorted'
$caseGone = Get-ThemeShortfallPaths -SourcePaths @('Foo.json') -CopyPaths @('foo.json')
Assert-Equal 'Foo.json' ($caseGone -join ',') 'the comparison is case-sensitive: a theme path is a key on the store'
$noneGone = Get-ThemeShortfallPaths -SourcePaths @() -CopyPaths @('x')
Assert-Equal 0 @($noneGone).Count 'an empty source lacks nothing'

$allIdentical = @{ 'templates/blog.context.nl.json' = 'identical'; 'templates/page.spring.json' = 'identical' }
$v = Get-ThemeShortfallVerdict -MissingPaths $gone -TrunkState $allIdentical
Assert-True $v.Accepted 'every missing path held identically by the trunk -> accepted with exceptions'
Assert-Equal 2 @($v.Rows).Count '...one row per missing path'

foreach ($state in @('differs', 'absent', 'unreadable', 'something-new')) {
    $mixed = @{ 'templates/blog.context.nl.json' = 'identical'; 'templates/page.spring.json' = $state }
    $v = Get-ThemeShortfallVerdict -MissingPaths $gone -TrunkState $mixed
    Assert-True (-not $v.Accepted) "one missing path in state '$state' refuses the whole copy"
}
$v = Get-ThemeShortfallVerdict -MissingPaths $gone -TrunkState @{ 'templates/page.spring.json' = 'identical' }
Assert-True (-not $v.Accepted) 'a missing path the caller gave no state for reads as unreadable and refuses'
Assert-Equal 'unreadable' (@($v.Rows | Where-Object { $_.Path -eq 'templates/blog.context.nl.json' })[0].State) '...and its row says so'

$v = Get-ThemeShortfallVerdict -MissingPaths @() -TrunkState @{}
Assert-True (-not $v.Accepted) 'a short count with no missing path refuses -- the paths do not explain it'

# THE CEILING: trunk-identical alone would admit a copy that stalled at 38 files of a theme the trunk
# holds in full. Past -MaxExceptions the short verdict stands whatever the trunk holds.
$many = @(1..11 | ForEach-Object { "templates/t$_.json" })
$manyState = @{}; foreach ($p in $many) { $manyState[$p] = 'identical' }
$v = Get-ThemeShortfallVerdict -MissingPaths $many -TrunkState $manyState
Assert-True (-not $v.Accepted) 'eleven missing paths exceed the default ceiling of 10, all identical or not'
$v = Get-ThemeShortfallVerdict -MissingPaths @($many[0..9]) -TrunkState $manyState
Assert-True $v.Accepted 'ten, all identical, is inside the ceiling'

# The caller wires it: backup-live-theme judges a 'short' copy by its paths and compares against HEAD.
$backupText = [System.IO.File]::ReadAllText((Join-Path $RepoRoot 'scripts\task\backup-live-theme.ps1'))
Assert-True ($backupText.Contains('Get-ThemeShortfallVerdict -MissingPaths')) 'backup-live-theme judges a short copy with Get-ThemeShortfallVerdict'
Assert-True ($backupText.Contains('Invoke-SyncGitQuiet rev-parse HEAD')) '...against what the trunk stores at HEAD'
# #2589: HEAD is resolved once to a commit id, every compare uses it, and the output names it -- a restore
# reads these paths back later, when HEAD has moved.
Assert-True ($backupText.Contains('Get-GitStoredBlobId -Rev $verifiedAt')) '...pinned to one commit id rather than re-read as HEAD per path'
Assert-True ($backupText.Contains('the repo at $verifiedAt')) '...and the WITH EXCEPTIONS line names that commit'
Assert-True ($backupText.Contains('-KeepAt $livePull')) '...using the live pull it already took, kept rather than thrown away'
Assert-True ($backupText.Contains("Dictionary[string,string]' ([System.StringComparer]::Ordinal)")) '...keyed ordinally, never through a case-insensitive @{} literal'

# TWO PATHS DIFFERING ONLY IN CASE KEEP THEIR OWN STATES. Through a @{} literal the second write would
# overwrite the first and a 'differs' would read as 'identical' -- a refusal passing (review of #2568).
$caseState = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([System.StringComparer]::Ordinal)
$caseState['A.json'] = 'differs'
$caseState['a.json'] = 'identical'
$v = Get-ThemeShortfallVerdict -MissingPaths @('A.json', 'a.json') -TrunkState $caseState
Assert-True (-not $v.Accepted) 'a case-only pair, one of them differing, refuses'
Assert-Equal 'differs' (@($v.Rows | Where-Object { $_.Path -ceq 'A.json' })[0].State) '...and each path keeps its own state'

# THE SENTINEL live-preflight READS OFF THE BACKUP'S OUTPUT is one phrase in two files; a wording edit to
# either would make preflight report 'proven complete' for a backup with exceptions.
$preflightText = [System.IO.File]::ReadAllText((Join-Path $RepoRoot 'scripts\task\live-preflight.ps1'))
Assert-True ($backupText.Contains('verified WITH EXCEPTIONS:')) 'backup-live-theme prints the WITH EXCEPTIONS sentinel'
Assert-True ($preflightText.Contains("-match 'verified WITH EXCEPTIONS'")) '...and live-preflight matches that same phrase'

Write-Host ''
Write-Host 'Set-RepoThemePrefix -- a store names its own themes, and the old prefix stays ours (#3952)' -ForegroundColor Cyan
# THE DEFAULT IS UNCHANGED, so a repo that answers no seam sees nothing new.
Assert-Equal 'dkj-' $prefix 'unanswered, the reserved prefix is still dkj-'
foreach ($bad in @('Smartwatchbanden-', 'smartwatchbanden', 'smart/watch-', '-x-', ('a' * 25 + '-'), 'smart watch-', 'dkj-backup-')) {
    Assert-True ([bool](Get-ThemePrefixRefusal -Prefix $bad)) "a prefix the sweep could not trust is refused: '$bad'"
    Assert-Throws { Set-RepoThemePrefix -Prefix $bad } "...and Set-RepoThemePrefix throws on it: '$bad'" -Contains 'not a usable theme prefix'
}
Assert-Equal 'dkj-' (Get-RepoThemePrefix) 'a refused prefix leaves the current one standing'
Assert-True ([bool](Get-ThemePrefixRefusal -Prefix "abc-`n")) 'a trailing newline is refused by the pure check (\z, not $) -- Set-RepoThemePrefix trims it away first'
Assert-Equal $null (Get-ThemePrefixRefusal -Prefix 'smartwatchbanden-') 'the owner''s choice is a usable prefix'

Set-RepoThemePrefix -Prefix 'smartwatchbanden-'
try {
    Assert-Equal 'smartwatchbanden-main' (Get-RepoPreviewThemeName -FlatBranchName 'main') 'the trunk preview carries the store''s own name -- the case #3952 was filed for'
    Assert-Equal 'smartwatchbanden-fix-x' (Get-RepoPreviewThemeName -FlatBranchName 'fix-x') 'and so does every branch preview'
    Assert-Equal 'smartwatchbanden-backup-20260914-013000' (Get-BackupThemeName -Timestamp $stamp) 'and the backup'
    $names = @(Get-RepoPreviewThemeNames -FlatBranchName 'fix-x')
    Assert-Equal 'smartwatchbanden-fix-x|dkj-fix-x' ($names -join '|') 'a branch''s preview names: the current one first, then the legacy one'
    Assert-Equal 'dkj-fix-x' (Get-RepoPreviewThemeName -FlatBranchName 'dkj-fix-x') 'a legacy name handed back by a lookup is not prefixed a second time'
    # OWNERSHIP SPANS BOTH PREFIXES: themes created before the move are still ours.
    Assert-True (Test-RepoOwnedThemeName -Name 'smartwatchbanden-fix-x') 'a theme under the store prefix is owned'
    Assert-True (Test-RepoOwnedThemeName -Name 'dkj-fix-x')              'a theme under the legacy prefix is still owned'
    Assert-True (-not (Test-RepoOwnedThemeName -Name 'smartwatchbanden-')) 'a bare store prefix is not owned'
    Assert-True (Test-BackupThemeName -Name 'dkj-backup-20260901-000000') 'a legacy backup is still a backup, so rotation retires it'
    Assert-True (Test-BackupThemeName -Name 'smartwatchbanden-backup-20260914-013000') 'and a new one is a backup'
    Assert-True (-not (Test-BackupThemeName -Name 'smartwatchbanden-fix-x')) 'a store-prefixed preview is not a backup'
    # A LONG NAME IS BOUNDED UNDER THE LONGER PREFIX TOO, and the bounded form is still ours.
    $long = Get-RepoPreviewThemeName -FlatBranchName 'liquid-477-continue-browsing-below-model-picker'
    Assert-True ($long.Length -le 50) 'a long branch under the store prefix still fits the 50-character ceiling'
    Assert-True ($long.StartsWith('smartwatchbanden-')) '...and keeps the store prefix'
    Assert-Equal $long (Get-RepoPreviewThemeName -FlatBranchName $long) '...and composing it again returns it unchanged'
    # THE SWEEP: a living branch's legacy-named preview is spared, a dead branch's is swept.
    $moved = @(
        [pscustomobject]@{ id = '100'; name = 'live';               role = 'main' },
        [pscustomobject]@{ id = '201'; name = 'dkj-fix-alive';      role = 'unpublished' },
        [pscustomobject]@{ id = '202'; name = 'dkj-fix-gone';       role = 'unpublished' },
        [pscustomobject]@{ id = '203'; name = 'smartwatchbanden-fix-gone2'; role = 'unpublished' }
    )
    $living = @(Get-RepoPreviewThemeNames -FlatBranchName 'fix-alive')
    $mp = Get-ThemeSweepPlan -Themes $moved -LiveThemeId '100' -LivingBranchNames $living
    Assert-True (-not ($mp | Where-Object Id -eq '201').Sweep) 'sweep: a living branch''s preview under the legacy prefix is spared'
    Assert-True (($mp | Where-Object Id -eq '202').Sweep)      'sweep: a gone branch''s legacy preview is retired'
    Assert-True (($mp | Where-Object Id -eq '203').Sweep)      'sweep: a gone branch''s store-prefixed preview is retired'
} finally {
    Set-RepoThemePrefix -Prefix ''
}
Assert-Equal 'dkj-' (Get-RepoThemePrefix) 'a blank answer restores the default'
Assert-True (-not (Test-RepoOwnedThemeName -Name 'smartwatchbanden-fix-x')) '...and a store prefix is no longer ours once it is unset'

if ($script:fail -eq 0) {
    Write-Host ''
    Write-Host "Result: $($script:pass) pass, 0 fail." -ForegroundColor Green
    exit 0
}
Write-Host ''
Write-Host "Result: $($script:pass) pass, $($script:fail) fail." -ForegroundColor Red
exit 1
