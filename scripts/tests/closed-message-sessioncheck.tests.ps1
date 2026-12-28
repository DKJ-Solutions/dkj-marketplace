<#
.SYNOPSIS
    Tests for plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/hooks/closed-message-sessioncheck.ps1 -- the session check
    that reports a store whose asana-closed-message copy is missing, stale, or has no ASANA_PAT (#2871),
    a store config that states no Get-ResolvesExemptMatchers (#2959), and an Asana-linked issue still open
    after its -NoResolves pull request merged (#3945), and an open issue carrying no kind label or several
    (#4219).

.DESCRIPTION
    What is pinned is WHEN it speaks: only in the two store repos and, for asana-closed-message alone,
    phone-factory (#3518), once per kind of gap, never on a secret
    list it could not read, and never when everything is in place. Each case runs the hook as a child
    process against a scratch fixture, with the repo slug, the secret names and the pull data passed in,
    so nothing here calls gh.

    Pure ASCII (repo convention for .ps1).
#>
$ErrorActionPreference = 'Continue'

$RepoRoot  = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Hook      = Join-Path $RepoRoot 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\hooks\closed-message-sessioncheck.ps1'
$Templates = Join-Path $RepoRoot 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\templates'
# $PID and a guid in the fixture path: the test gate runs suites in parallel.
$Fixture   = Join-Path ([System.IO.Path]::GetTempPath()) "closed-message-sessioncheck-$PID-$([guid]::NewGuid().ToString('n'))"

. (Join-Path $PSScriptRoot '..\lib\fixture-git-lib.ps1')

$script:pass = 0
$script:fail = 0

function Assert-True {
    param([bool]$Condition, [string]$Name)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green }
    else            { $script:fail++; Write-Host "  [FAIL] $Name" -ForegroundColor Red }
}

function New-Store {
    <#
        A store checkout: -Copy places the three workflows with their pin filled in as adopt step 1 does
        (#4351), -Crlf writes them with CRLF, -Stale edits the closed-message workflow, -Pin names the pin,
        and -Legacy also leaves the .github/scripts/ copies the pre-#4351 workflows ran.
    #>
    param([string]$Label, [switch]$Copy, [switch]$Crlf, [switch]$Stale, [switch]$Legacy,
          [string]$Pin = '0123456789abcdef0123456789abcdef01234567 # v7.3.0')
    $root = Join-Path $Fixture $Label
    New-Item -ItemType Directory -Force -Path (Join-Path $root '.github\workflows'), (Join-Path $root '.github\scripts') | Out-Null
    foreach ($n in @('asana-closed-message', 'asana-prio-label', 'asana-open-section')) {
        if ($Copy) {
            $text = ([System.IO.File]::ReadAllText((Join-Path $Templates "$n.yml")) -replace "`r`n", "`n").Replace('@@SCRIPTS_REF@@', $Pin)
            if ($Crlf) { $text = $text -replace "`n", "`r`n" }
            if ($Stale -and $n -eq 'asana-closed-message') { $text += "`n# an older copy`n" }
            [System.IO.File]::WriteAllText((Join-Path $root ".github\workflows\$n.yml"), $text)
        }
        if ($Legacy) { [System.IO.File]::WriteAllText((Join-Path $root ".github\scripts\$n.ps1"), "# the copy a pre-#4351 workflow ran`n") }
    }
    return $root
}

function New-PullData {
    <# Finding 5's three gh reads as a fixture file (#3945). Empty by default, so no case calls gh. #>
    param([string]$Label, $Merged = @(), $Open = @(), $Issues = @(), $Owed = $null, $Recent = $null, $Reopened = $null)
    New-Item -ItemType Directory -Force -Path $Fixture | Out-Null
    $path = Join-Path $Fixture "pulls-$Label.json"
    $data = @{ merged = @($Merged); open = @($Open); issues = @($Issues) }
    # 'owed' only where a case passes it, so the fixtures written before #4267 stay covered too.
    if ($null -ne $Owed) { $data.owed = @($Owed) }
    # Likewise 'recent' (#4726): recently closed issues, read by finding 6 beside the open ones.
    if ($null -ne $Recent) { $data.recent = @($Recent) }
    # And 'reopened' (#5439): issue number -> its reopened stamps, standing for the per-issue timeline read.
    if ($null -ne $Reopened) { $data.reopened = $Reopened }
    $json = ConvertTo-Json -Depth 5 -InputObject $data
    [System.IO.File]::WriteAllText($path, $json)
    return $path
}

function Invoke-Hook {
    <# ONE secret name: -File does not split a comma list into a [string[]], so two names would arrive as one. #>
    # -PluginVersion defaults below every fixture pin, so only the #4829 cases see a pin behind the plugin.
    # -AtPin defaults to an unreadable template-at-pin (#5137), so no case reads the marketplace clone or gh.
    param([string]$Root, [string]$Slug, [string]$Secret, [string]$Pulls = $script:NoPulls, [string]$PluginVersion = '7.0.0',
          [string]$TemplateRoot = $Templates, [string]$AtPin = '<unreadable>')
    $hookArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Hook,
        '-RepoRootOverride', $Root, '-TemplateRootOverride', $TemplateRoot, '-RepoSlugOverride', $Slug,
        '-SecretNamesOverride', $Secret, '-PullDataOverride', $Pulls, '-PrepWaitSeconds', '0',
        '-PluginVersionOverride', $PluginVersion, '-PinnedTemplateRootOverride', $AtPin)
    $out = & powershell @hookArgs 2>&1 | ForEach-Object { "$_" }
    return [pscustomobject]@{ Text = ($out -join "`n"); Code = $LASTEXITCODE }
}

try {
    $script:NoPulls = New-PullData -Label 'none'
    $ok = New-Store -Label 'ok' -Copy
    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT'
    Assert-True ($r.Text.Trim() -eq '') 'a store with both copies and the secret is silent'
    Assert-True ($r.Code -eq 0) 'and exits 0'

    $crlf = New-Store -Label 'crlf' -Copy -Crlf
    $r = Invoke-Hook -Root $crlf -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT'
    Assert-True ($r.Text.Trim() -eq '') 'a copy checked out with CRLF is not stale'

    $none = New-Store -Label 'none'
    $r = Invoke-Hook -Root $none -Slug 'BWJ-Development/smartwatchbanden' -Secret 'CLAUDE_CODE_OATH_TOKEN'
    Assert-True ($r.Text -match '\[ERROR\] dkj-repo-workflow-bwj: BWJ-Development/smartwatchbanden has no \.github/workflows/asana-closed-message\.yml, so') 'the measured case (#2871): a missing workflow is reported'
    Assert-True ($r.Text -notmatch 'has no [^\n]*\.github/scripts/') 'and no script copy is asked for any more (#4351)'
    Assert-True ($r.Text -match 'has no ASANA_PAT secret') 'and the missing secret is its own finding'
    Assert-True ($r.Code -eq 0) 'a finding still exits 0'

    $stale = New-Store -Label 'stale' -Copy -Stale
    $r = Invoke-Hook -Root $stale -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT'
    Assert-True ($r.Text -match '\.github/workflows/asana-closed-message\.yml in BWJ-Development/xoxowildhearts differs from the template') 'a workflow that differs from the template is reported'
    Assert-True ($r.Text -notmatch 'asana-prio-label') 'and only the file that differs is named'

    # THE PIN (#4351): the ref: line names the release a store placed from, and only that line may differ.
    foreach ($pin in @('fedcba9876543210fedcba9876543210fedcba98 # v7.2.0', 'v7.2.0', 'main')) {
        $pinned = New-Store -Label ('pin-' + ($pin -replace '[^a-z0-9]', '')) -Copy -Pin $pin
        $r = Invoke-Hook -Root $pinned -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT'
        Assert-True ($r.Text.Trim() -eq '') "a workflow pinned to '$pin' is not stale"
    }
    $badPin = New-Store -Label 'pin-bad' -Copy -Pin 'some-branch'
    $r = Invoke-Hook -Root $badPin -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT'
    Assert-True ($r.Text -match 'asana-closed-message\.yml in BWJ-Development/smartwatchbanden differs') 'a ref: that is no release pin is not waved through'

    # A PIN BEHIND THE PLUGIN (#4829): the measured case, v7.3.0 placed under plugin v8.5.0.
    $old = New-Store -Label 'pin-behind' -Copy
    $r = Invoke-Hook -Root $old -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -PluginVersion '8.5.0'
    Assert-True ($r.Text -match 'smartwatchbanden pins the shared Asana scripts to an older release than this plugin \(v8\.5\.0\)') 'a pin older than the plugin is reported (#4829)'
    Assert-True ($r.Text -match 'asana-closed-message\.yml \(v7\.3\.0\), \.github/workflows/asana-prio-label\.yml \(v7\.3\.0\), \.github/workflows/asana-open-section\.yml \(v7\.3\.0\)') 'naming every behind workflow with its release'
    Assert-True ($r.Text -match 'move-scripts-pin') 'and the script that moves it'
    Assert-True (@([regex]::Matches($r.Text, 'pins the shared Asana scripts')).Count -eq 1) 'on one line, not one per workflow'
    Assert-True ($r.Text -notmatch 'differs from the template') 'and the pin alone is still no stale copy'
    $r = Invoke-Hook -Root $old -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -PluginVersion '7.3.0'
    Assert-True ($r.Text.Trim() -eq '') 'a pin on the running release is silent'
    $ahead = New-Store -Label 'pin-ahead' -Copy -Pin '0123456789abcdef0123456789abcdef01234567 # v9.0.0'
    $r = Invoke-Hook -Root $ahead -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -PluginVersion '8.5.0'
    Assert-True ($r.Text.Trim() -eq '') 'a pin ahead of the plugin is silent (the store updated first)'
    foreach ($pin in @('main', '0123456789abcdef0123456789abcdef01234567 # ahead of v8.0.0; move to the next release')) {
        $unjudged = New-Store -Label ('pin-unjudged-' + ($pin.Length)) -Copy -Pin $pin
        $r = Invoke-Hook -Root $unjudged -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -PluginVersion '8.5.0'
        Assert-True ($r.Text -notmatch 'pins the shared Asana scripts') "a pin naming no release ('$($pin.Substring(0, [Math]::Min(12, $pin.Length)))...') is not judged"
    }
    $r = Invoke-Hook -Root $old -Slug 'BWJ-Development/phone-factory' -Secret 'ASANA_PAT' -PluginVersion '8.5.0'
    Assert-True ($r.Text -match 'asana-closed-message\.yml \(v7\.3\.0\)\.' -and $r.Text -notmatch 'asana-prio-label\.yml \(v') 'phone-factory is held to its one workflow'

    # THE RETIRED COPIES (#4351): a .github/scripts/ copy left behind is reported per workflow.
    $legacy = New-Store -Label 'legacy' -Copy -Legacy
    $r = Invoke-Hook -Root $legacy -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT'
    foreach ($n in @('asana-closed-message', 'asana-prio-label', 'asana-open-section')) {
        Assert-True ($r.Text -match "still has \.github/scripts/$n\.ps1, a copy the $n workflow no longer runs") "a left-behind $n.ps1 is reported"
    }
    $r = Invoke-Hook -Root $legacy -Slug 'BWJ-Development/phone-factory' -Secret 'ASANA_PAT'
    Assert-True ($r.Text -match 'asana-closed-message\.ps1' -and $r.Text -notmatch 'asana-prio-label|asana-open-section') 'phone-factory is asked only about the closed-message copy'

    # THE PRIO PAIR (#2945): reported on its own line, and the closed-message pair is not blamed for it.
    $noPrio = New-Store -Label 'no-prio' -Copy
    Remove-Item -LiteralPath (Join-Path $noPrio '.github\workflows\asana-prio-label.yml')
    $r = Invoke-Hook -Root $noPrio -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT'
    Assert-True ($r.Text -match '\[ERROR\] dkj-repo-workflow-bwj: BWJ-Development/smartwatchbanden has no \.github/workflows/asana-prio-label\.yml, so') 'a store missing only the prio workflow is reported, naming it'
    Assert-True ($r.Text -notmatch 'asana-closed-message') 'and the closed-message pair, which is in place, is not named'
    Assert-True ($r.Code -eq 0) 'a finding still exits 0'

    $stalePrio = New-Store -Label 'stale-prio' -Copy
    [System.IO.File]::AppendAllText((Join-Path $stalePrio '.github\workflows\asana-prio-label.yml'), "`n# an older copy`n")
    $r = Invoke-Hook -Root $stalePrio -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT'
    Assert-True ($r.Text -match '\.github/workflows/asana-prio-label\.yml in BWJ-Development/xoxowildhearts differs from the template') 'a prio workflow that differs from the template is reported'
    Assert-True ($r.Text -notmatch 'asana-closed-message') 'and only that file is named'

    # THE OPEN-SECTION PAIR (#4056): asked of smartwatchbanden alone.
    $noOs = New-Store -Label 'no-open-section' -Copy
    Remove-Item -LiteralPath (Join-Path $noOs '.github\workflows\asana-open-section.yml')
    $r = Invoke-Hook -Root $noOs -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT'
    Assert-True ($r.Text -match '\[ERROR\] dkj-repo-workflow-bwj: BWJ-Development/smartwatchbanden has no \.github/workflows/asana-open-section\.yml, so') 'smartwatchbanden missing the open-section workflow is reported'
    Assert-True ($r.Text -notmatch 'asana-closed-message|asana-prio-label') 'and the pairs in place are not named'
    $r = Invoke-Hook -Root $noOs -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT'
    Assert-True ($r.Text.Trim() -eq '') 'xoxowildhearts, which did not decide it, is never asked for the open-section pair'
    $r = Invoke-Hook -Root $noOs -Slug 'BWJ-Development/smartwatchbanden' -Secret 'CLAUDE_CODE_OATH_TOKEN'
    Assert-True ($r.Text -match 'and asana-open-section cannot move a card') 'and its missing secret names the open-section sweep too'

    # THE RESOLVES-EXEMPT SEAM (#2959): a store config without Get-ResolvesExemptMatchers is reported; one
    # that defines it, or a store with no repo-config at all (every case above), is not.
    $noSeam = New-Store -Label 'no-seam' -Copy
    New-Item -ItemType Directory -Force -Path (Join-Path $noSeam 'scripts') | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $noSeam 'scripts\repo-config.ps1'),
        "function Get-RepoName { 'BWJ-Development/xoxowildhearts' }`n# function Get-ResolvesExemptMatchers { @() }`n")
    $r = Invoke-Hook -Root $noSeam -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT'
    Assert-True ($r.Text -match '\[ERROR\] dkj-repo-workflow-bwj: BWJ-Development/xoxowildhearts states no Get-ResolvesExemptMatchers') 'the measured case (#2959): a store config without the seam is reported'
    Assert-True ($r.Text -match 'step 2 proposes the two matchers') 'and the finding names the adopt step that proposes it'
    Assert-True (@($r.Text -split "`n" | Where-Object { $_ -match '\[ERROR\]' }).Count -eq 1) 'a commented-out definition does not count, and nothing else is blamed'
    Assert-True ($r.Code -eq 0) 'a finding still exits 0'

    $seam = New-Store -Label 'seam' -Copy
    New-Item -ItemType Directory -Force -Path (Join-Path $seam 'scripts') | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $seam 'scripts\repo-config.ps1'),
        "function Get-RepoName { 'BWJ-Development/smartwatchbanden' }`r`n    function Get-ResolvesExemptMatchers {`r`n    return @()`r`n}`r`n")
    $r = Invoke-Hook -Root $seam -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT'
    Assert-True ($r.Text.Trim() -eq '') 'a store config that defines the seam (indented, CRLF) is silent'

    [System.IO.File]::WriteAllText((Join-Path $seam 'scripts\repo-config.ps1'), "function global:Get-ResolvesExemptMatchers { @() }`n")
    $r = Invoke-Hook -Root $seam -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT'
    Assert-True ($r.Text.Trim() -eq '') 'a scope-prefixed definition counts as stated'

    [System.IO.File]::WriteAllText((Join-Path $seam 'scripts\repo-config.ps1'), "function Get-ResolvesExemptMatchers-Old { @() }`n")
    $r = Invoke-Hook -Root $seam -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT'
    Assert-True ($r.Text -match 'states no Get-ResolvesExemptMatchers') 'a longer name that merely starts with the seam''s does not'

    $r = Invoke-Hook -Root $noSeam -Slug 'someone/else' -Secret 'ASANA_PAT'
    Assert-True ($r.Text.Trim() -eq '') 'and the seam is not asked of a repo that copies no workflow'

    $r = Invoke-Hook -Root $none -Slug 'BWJ-Development/smartwatchbanden' -Secret '<unreadable>'
    Assert-True ($r.Text -notmatch 'ASANA_PAT') 'a secret list it could not read is not reported as a missing secret'

    foreach ($slug in @('someone/else', 'DKJ-Solutions/dkj-recipes')) {
        # A real list without ASANA_PAT, so silence here can only come from the repo name.
        $r = Invoke-Hook -Root $none -Slug $slug -Secret 'CLAUDE_CODE_OATH_TOKEN'
        Assert-True ($r.Text.Trim() -eq '') "silent outside the repos that copy a workflow: $slug"
    }

    # PHONE-FACTORY (#3518): adopted asana-closed-message alone, so that pair, the secret and the seam are
    # checked there, and the prio pair, which was not decided there, never is.
    $r = Invoke-Hook -Root $none -Slug 'BWJ-Development/phone-factory' -Secret 'CLAUDE_CODE_OATH_TOKEN'
    Assert-True ($r.Text -match 'phone-factory has no \.github/workflows/asana-closed-message\.yml, so') 'phone-factory without the closed-message workflow is reported'
    Assert-True ($r.Text -match 'phone-factory has no ASANA_PAT secret, so the asana-closed-message workflow cannot post on the Asana task\.') 'and its missing secret names the closed-message workflow alone'
    Assert-True ($r.Text -notmatch 'asana-prio-label') 'and the prio pair is never asked of it'

    $pf = New-Store -Label 'phone-factory' -Copy
    Remove-Item -LiteralPath (Join-Path $pf '.github\workflows\asana-prio-label.yml')
    $r = Invoke-Hook -Root $pf -Slug 'BWJ-Development/phone-factory' -Secret 'ASANA_PAT'
    Assert-True ($r.Text.Trim() -eq '') 'phone-factory with the closed-message pair and the secret is silent'

    # DKJ-MARKETPLACE (#4665): takes asana-closed-message alone for its 'bwj' issues, as phone-factory does.
    $r = Invoke-Hook -Root $none -Slug 'DKJ-Solutions/dkj-marketplace' -Secret 'CLAUDE_CODE_OATH_TOKEN'
    Assert-True ($r.Text -match 'dkj-marketplace has no \.github/workflows/asana-closed-message\.yml, so') 'dkj-marketplace without the closed-message workflow is reported (#4665)'
    Assert-True ($r.Text -match 'dkj-marketplace has no ASANA_PAT secret') 'and so is its missing secret'
    Assert-True ($r.Text -notmatch 'asana-prio-label|asana-open-section') 'and neither other pair is asked of it'
    $r = Invoke-Hook -Root $pf -Slug 'DKJ-Solutions/dkj-marketplace' -Secret 'ASANA_PAT'
    Assert-True ($r.Text.Trim() -eq '') 'dkj-marketplace with the closed-message pair and the secret is silent'

    $r = Invoke-Hook -Root $noSeam -Slug 'BWJ-Development/phone-factory' -Secret 'ASANA_PAT'
    Assert-True ($r.Text -match 'phone-factory states no Get-ResolvesExemptMatchers') 'and a phone-factory config without the seam is reported'
    Assert-True ($r.Text -notmatch 'asana-prio-label') 'without blaming the prio pair the fixture also holds'

    # OPEN AFTER ITS -NoResolves PR MERGED (#3945): the measured case is smartwatchbanden#1126 / PR #1144.
    $now = (Get-Date).ToUniversalTime()
    $recent = $now.AddDays(-1).ToString('yyyy-MM-ddTHH:mm:ssZ')
    $old = $now.AddDays(-20).ToString('yyyy-MM-ddTHH:mm:ssZ')
    $linked = "Body.`n<!-- asana-task: 1200000000000001 -->"
    $declared = "Ships #1126.`n<!-- resolves: none -->"
    $pulls = New-PullData -Label 'measured' `
        -Merged @(@{ number = 1144; headRefName = 'fix/1126-cart-badge'; body = $declared; mergedAt = $recent }) `
        -Issues @(@{ number = 1126; body = $linked })
    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -Pulls $pulls
    Assert-True ($r.Text -match '\[ERROR\] dkj-repo-workflow-bwj: BWJ-Development/smartwatchbanden#1126 links an Asana task and is still open, though PR #1144') 'the measured case (#3945): an Asana-linked issue open after its -NoResolves PR merged is reported'
    Assert-True ($r.Text -match 'closes when its PR lands') 'and the finding states the rule'
    Assert-True ($r.Text -match '(?m)#1126 links an Asana task[^\r\n]*\(auto-repair\)\r?$') 'and it ends in the (auto-repair) tail, a repair the session makes unprompted (#5138)'
    Assert-True ($r.Text -notmatch 'Ships #1126') 'and prints no PR body'
    Assert-True ($r.Code -eq 0) 'a finding still exits 0'

    $cases = @(
        @{ Name = 'an issue linking no Asana task closes under the ordinary gate, so it is not this finding'
           Merged = @(@{ number = 1144; headRefName = 'fix/1126-x'; body = $declared; mergedAt = $recent }); Open = @()
           Issues = @(@{ number = 1126; body = 'no task here' }) },
        @{ Name = 'a PR without the -NoResolves declaration is not read'
           Merged = @(@{ number = 1144; headRefName = 'fix/1126-x'; body = 'Closes #1126'; mergedAt = $recent }); Open = @()
           Issues = @(@{ number = 1126; body = $linked }) },
        @{ Name = 'an issue another OPEN PR is named for is still being built (#3059)'
           Merged = @(@{ number = 1144; headRefName = 'fix/1126-x'; body = $declared; mergedAt = $recent })
           Open = @(@{ headRefName = 'feat/1126-step-two' }); Issues = @(@{ number = 1126; body = $linked }) },
        @{ Name = 'a merge older than the window ages out'
           Merged = @(@{ number = 1144; headRefName = 'fix/1126-x'; body = $declared; mergedAt = $old }); Open = @()
           Issues = @(@{ number = 1126; body = $linked }) },
        @{ Name = 'an issue already closed is not in the open list, so nothing is said'
           Merged = @(@{ number = 1144; headRefName = 'fix/1126-x'; body = $declared; mergedAt = $recent }); Open = @(); Issues = @() }
    )
    foreach ($c in $cases) {
        $p = New-PullData -Label ([guid]::NewGuid().ToString('n')) -Merged $c.Merged -Open $c.Open -Issues $c.Issues
        $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -Pulls $p
        Assert-True ($r.Text.Trim() -eq '') $c.Name
    }

    # REOPENED AFTER THE MERGE IS A NEW ROUND (#5439): measured in xoxowildhearts, #717 reopened for a rejection
    # round a week after its -NoResolves PR #718 merged, and reported as 'close it' with the auto-repair tail.
    $mergedAt = $now.AddDays(-7)
    $merged718 = @(@{ number = 718; headRefName = 'fix/717-badge'; body = $declared; mergedAt = $mergedAt.ToString('yyyy-MM-ddTHH:mm:ssZ') })
    $issue717 = @(@{ number = 717; body = $linked })
    $p = New-PullData -Label 'reopened-after' -Merged $merged718 -Issues $issue717 `
        -Reopened @{ '717' = @($mergedAt.AddDays(-10).ToString('yyyy-MM-ddTHH:mm:ssZ'), $now.AddHours(-2).ToString('yyyy-MM-ddTHH:mm:ssZ')) }
    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True ($r.Text.Trim() -eq '') 'the measured case (#5439): an issue reopened after its -NoResolves PR merged is in a new round, so it is not reported as a forgotten close'
    $p = New-PullData -Label 'reopened-before' -Merged $merged718 -Issues $issue717 `
        -Reopened @{ '717' = @($mergedAt.AddDays(-3).ToString('yyyy-MM-ddTHH:mm:ssZ')) }
    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True ($r.Text -match 'xoxowildhearts#717 links an Asana task and is still open, though PR #718') 'but a reopen BEFORE the merge is an old round, so the open issue is still reported (#5439)'
    $p = New-PullData -Label 'reopened-unread' -Merged $merged718 -Issues $issue717 -Reopened @{ '717' = @('not a time') }
    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True ($r.Text.Trim() -eq '') 'and a timeline that could not be read leaves the finding out: an auto-repair closes an issue, so it fires only on a state that was read (#5439)'
    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -Pulls '<unreadable>'
    Assert-True ($r.Text.Trim() -eq '') 'a pull or issue list it could not read reports nothing'

    $r = Invoke-Hook -Root $ok -Slug 'someone/else' -Secret 'ASANA_PAT' -Pulls $pulls
    Assert-True ($r.Text.Trim() -eq '') 'and the finding is not asked of a repo outside the reach'

    # A REACH-LABELLED ISSUE WITHOUT A CARD (#4053). The measured case: smartwatchbanden, 34 of 35 reach-labelled
    # issues filed since November 1 named no Asana task; #1224, which came from a ticket, did.
    $reachIssues = @(
        @{ number = 1283; body = 'Belgium pop-up.'; labels = @(@{ name = 'bug' }, @{ name = 'minor' }) },
        @{ number = 1257; body = 'Klarna button.'; labels = @(@{ name = 'Minor' }, @{ name = 'feature' }) },
        @{ number = 1224; body = $linked; labels = @(@{ name = 'minor' }, @{ name = 'bug' }) },
        @{ number = 1300; body = 'Developer-only.'; labels = @(@{ name = 'bug' }) },
        @{ number = 1301; body = 'Two tasks: https://app.asana.com/0/1/1200000000000001 https://app.asana.com/0/1/1200000000000002'; labels = @(@{ name = 'minor' }, @{ name = 'research' }) },
        @{ number = 1302; body = 'Read without labels.' })
    $p = New-PullData -Label 'reach' -Issues $reachIssues
    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True ($r.Text -match "\[ERROR\] dkj-repo-workflow-bwj: BWJ-Development/smartwatchbanden has 2 open issue\(s\) carrying the reach label 'minor' with no Asana task linked: #1257, #1283\.") 'the measured case (#4053): reach-labelled issues with no card are reported, ascending, the label matched case-insensitively'
    $cardLine = @($r.Text -split "`n" | Where-Object { $_ -match 'with no Asana task linked' }) -join "`n"
    Assert-True ($cardLine -notmatch '#1224|#1300|#1301|#1302') 'an issue with a card, without the label, naming several tasks, or read without labels is left out'
    Assert-True ($r.Text -notmatch 'Belgium|Klarna') 'and no issue body is printed'
    Assert-True ($r.Code -eq 0) 'the finding still exits 0'

    # A RECENTLY CLOSED REACH-LABELLED ISSUE WITHOUT A CARD (#4726): filed and closed inside one session, so no
    # session start ever saw it open. #4679 was the measured case.
    $p = New-PullData -Label 'recent' -Recent @(
        @{ number = 4679; body = 'Filed and closed in one session.'; labels = @(@{ name = 'minor' }, @{ name = 'bug' }) },
        @{ number = 4680; body = $linked; labels = @(@{ name = 'minor' }, @{ name = 'bug' }) },
        @{ number = 4681; body = "Has a card.`n<!-- asana-task: 123 -->"; labels = @(@{ name = 'minor' }) },
        @{ number = 4682; body = 'Developer-only.'; labels = @(@{ name = 'bug' }) })
    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True ($r.Text -match "\[ERROR\] dkj-repo-workflow-bwj: BWJ-Development/smartwatchbanden has 1 issue\(s\) closed in the last 14 days that carried the reach label 'minor' with no Asana task linked: #4679\.") 'a recently closed reach-labelled issue with no card is reported on its own line (#4726)'
    Assert-True ($r.Text -notmatch 'open issue\(s\) carrying the reach label') 'and the open-issue line stays absent when no open issue qualifies'
    $closedLine = @($r.Text -split "`n" | Where-Object { $_ -match 'closed in the last 14 days' }) -join "`n"
    Assert-True ($closedLine -notmatch '#4680|#4681|#4682') 'a recently closed issue with a card (either marker form) or without the label is left out'
    Assert-True ($r.Code -eq 0) 'and the closed-issue finding exits 0'

    $seamed = New-Store -Label 'seamed' -Copy
    New-Item -ItemType Directory -Force -Path (Join-Path $seamed 'scripts') | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $seamed 'scripts\repo-config.ps1'),
        "function Get-ResolvesExemptMatchers { @() }`nfunction Get-ReachLabel { 'tier-1' }`n")
    $p = New-PullData -Label 'tier' -Issues @(
        @{ number = 7; body = 'x'; labels = @(@{ name = 'minor' }, @{ name = 'bug' }) },
        @{ number = 8; body = 'y'; labels = @(@{ name = 'tier-1' }, @{ name = 'bug' }) })
    $r = Invoke-Hook -Root $seamed -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True (($r.Text -match "has 1 open issue\(s\) carrying the reach label 'tier-1'[^\n]*: #8\.") -and ($r.Text -notmatch '#7')) 'the label is the one Get-ReachLabel answers, not the default'

    # GET-ASANAMIRRORLABEL GOES FIRST (#4665): in dkj-marketplace 'minor' is the release tier and 'bwj' earns a card.
    [System.IO.File]::WriteAllText((Join-Path $seamed 'scripts\repo-config.ps1'),
        "function Get-ResolvesExemptMatchers { @() }`nfunction Get-AsanaMirrorLabel { 'bwj' }`n")
    $p = New-PullData -Label 'bwj' -Issues @(
        @{ number = 4601; body = 'x'; labels = @(@{ name = 'minor' }, @{ name = 'feature' }) },
        @{ number = 4602; body = 'y'; labels = @(@{ name = 'bwj' }, @{ name = 'feature' }) })
    $r = Invoke-Hook -Root $seamed -Slug 'DKJ-Solutions/dkj-marketplace' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True (($r.Text -match "has 1 open issue\(s\) carrying the reach label 'bwj'[^\n]*: #4602\.") -and ($r.Text -notmatch '#4601')) 'the mirror label, where answered, is the one judged, and minor alone earns no card (#4665)'

    [System.IO.File]::WriteAllText((Join-Path $seamed 'scripts\repo-config.ps1'),
        "function Get-ResolvesExemptMatchers { @() }`nthrow 'broken config'`n")
    $r = Invoke-Hook -Root $seamed -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True (($r.Text -notmatch 'reach label') -and ($r.Text -notmatch 'skipped due to an error')) 'a config that cannot be read leaves the finding out rather than guessing the name'

    $many = @(1..17 | ForEach-Object { @{ number = 2000 + $_; body = 'z'; labels = @(@{ name = 'minor' }, @{ name = 'bug' }) } })
    $p = New-PullData -Label 'many' -Issues $many
    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True (($r.Text -match 'has 17 open issue\(s\)') -and ($r.Text -match '#2015 and 2 more\.') -and ($r.Text -notmatch '#2016')) 'a long list names the first fifteen and counts the rest'

    # A REACH-LABELLED ISSUE WITHOUT ITS REASON (#4230). The measured case: smartwatchbanden #1398 and #1404 were
    # filed with 'minor' and no '## Why minor' section after guard-reach-reason shipped; #1398 had no card either,
    # so both lines name it. A heading with nothing under it is not a reason, and a '###' heading in any case is.
    $why = "Context.`n`n## Why minor`n`nThe commissioner sees the checkout break.`n"
    $reasonIssues = @(
        @{ number = 1404; body = $linked; labels = @(@{ name = 'minor' }, @{ name = 'bug' }) },
        @{ number = 1398; body = 'No reason, no card.'; labels = @(@{ name = 'minor' }, @{ name = 'bug' }) },
        @{ number = 1329; body = "$linked`n`n## Why minor`n`n## Steps`nx"; labels = @(@{ name = 'minor' }, @{ name = 'bug' }) },
        @{ number = 1410; body = "$linked`n`n$why"; labels = @(@{ name = 'minor' }, @{ name = 'feature' }) },
        @{ number = 1411; body = "$linked`n`n### why MINOR`nManagement asked for it."; labels = @(@{ name = 'Minor' }, @{ name = 'bug' }) },
        @{ number = 1412; body = 'Developer-only.'; labels = @(@{ name = 'bug' }) },
        @{ number = 1413; body = 'Read without labels.' })
    $p = New-PullData -Label 'reason' -Issues $reasonIssues
    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -Pulls $p
    $reasonLine = @($r.Text -split "`n" | Where-Object { $_ -match "no '## Why minor' section" }) -join "`n"
    Assert-True ($reasonLine -match "\[ERROR\] dkj-repo-workflow-bwj: BWJ-Development/smartwatchbanden has 3 open issue\(s\) carrying the reach label 'minor' with no '## Why minor' section in the body: #1329, #1398, #1404\.") 'the measured case (#4230): reach-labelled issues with no reason are reported, ascending, an empty section included'
    Assert-True ($reasonLine -notmatch '#1410|#1411|#1412|#1413') 'a written reason (## or ###, any case), no label, or no labels field is left out'
    Assert-True ($r.Text -match "with no Asana task linked: #1398\.") 'and the missing card stays its own line'
    Assert-True ($r.Text -notmatch 'commissioner sees|No reason, no card') 'and no issue body is printed'
    Assert-True ($r.Code -eq 0) 'the finding still exits 0'

    $p = New-PullData -Label 'tier-reason' -Issues @(
        @{ number = 9; body = "$linked`n`n## Why minor`nx"; labels = @(@{ name = 'tier-1' }, @{ name = 'bug' }) },
        @{ number = 10; body = "$linked`n`n## Why tier-1`nx"; labels = @(@{ name = 'tier-1' }, @{ name = 'bug' }) })
    [System.IO.File]::WriteAllText((Join-Path $seamed 'scripts\repo-config.ps1'),
        "function Get-ResolvesExemptMatchers { @() }`nfunction Get-ReachLabel { 'tier-1' }`n")
    $r = Invoke-Hook -Root $seamed -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True (($r.Text -match "no '## Why tier-1' section in the body: #9\.") -and ($r.Text -notmatch '#10')) 'the section is named after the label Get-ReachLabel answers'

    # A KIND-LESS ISSUE, AFTER THE FACT (#4219). The measured case: smartwatchbanden #1390, #1391 and #1394 were
    # filed with no labels at all, the morning after guard-kind-label shipped, and none was added since.
    $kindIssues = @(
        @{ number = 1394; body = 'c'; labels = @() },
        @{ number = 1390; body = 'a'; labels = @() },
        @{ number = 1391; body = 'b'; labels = @(@{ name = 'prio-2' }) },
        @{ number = 1376; body = 'd'; labels = @(@{ name = 'Bug' }) },
        @{ number = 1377; body = 'e'; labels = @(@{ name = 'feature' }, @{ name = 'research' }) },
        @{ number = 1378; body = 'f' })
    $p = New-PullData -Label 'kind' -Issues $kindIssues
    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True ($r.Text -match "\[ERROR\] dkj-repo-workflow-bwj: BWJ-Development/smartwatchbanden has 3 open issue\(s\) carrying none of the kind labels 'bug', 'feature', 'research': #1390, #1391, #1394\.") 'the measured case (#4219): kind-less issues are reported, ascending'
    Assert-True ($r.Text -match "has 1 open issue\(s\) carrying more than one of the kind labels [^\n]*: #1377\.") 'and an issue carrying two kinds is its own finding'
    Assert-True ($r.Text -notmatch '#1376|#1378') 'one kind, matched case-insensitively, is silent, and an issue read without labels is left out'
    Assert-True ($r.Text -match 'gh issue edit <n> --add-label <kind>') 'and the finding prints the repair line'
    Assert-True (@([regex]::Matches($r.Text, '(?m)kind labels[^\r\n]*\(auto-repair\)\r?$')).Count -eq 2) 'and both kind-label findings end in the (auto-repair) tail (#5138)'
    Assert-True ($r.Code -eq 0) 'the finding still exits 0'

    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/phone-factory' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True ($r.Text -match 'phone-factory has 3 open issue\(s\) carrying none of the kind labels') 'phone-factory, which guard-kind-label judges, is checked too'
    $r = Invoke-Hook -Root $ok -Slug 'DKJ-Solutions/dkj-marketplace' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True ($r.Text.Trim() -eq '') 'and the source repo, whose inbound issues carry no kind, is never asked'

    # FINDING 8 (#4267): a closed issue the closed message labelled result-owed. The measured case is
    # smartwatchbanden#1212, closed without a block, whose owed result message nothing tracked.
    $p = New-PullData -Label 'owed' -Owed @(@{ number = 1212 }, @{ number = 1180 })
    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True ($r.Text -match "\[ERROR\] dkj-repo-workflow-bwj: BWJ-Development/smartwatchbanden has 2 closed issue\(s\) labelled 'result-owed': #1180, #1212\.") 'the measured case (#4267): closed result-owed issues are reported, ascending'
    Assert-True ($r.Text -match '-ByHand -Story <gid> -Post, which takes the label off') 'and the finding names the route that settles it'
    Assert-True ($r.Code -eq 0) 'the finding still exits 0'
    $p = New-PullData -Label 'owed-none' -Owed @()
    $r = Invoke-Hook -Root $ok -Slug 'BWJ-Development/smartwatchbanden' -Secret 'ASANA_PAT' -Pulls $p
    Assert-True ($r.Text.Trim() -eq '') 'no owed issue is silent'

    # THE LIVE gh PATH (#3996): -PullDataOverride parses one object, so it never took Get-PullData's
    # per-list parse, where PS 5.1's ConvertFrom-Json wrapped each list as ONE element and the [int] cast
    # threw on every store session start. A stand-in gh.cmd first on PATH serves lists of TWO, the shape
    # that throws; one element would pass either way.
    $fakeGh = Join-Path $Fixture 'fake-gh'
    New-Item -ItemType Directory -Force -Path $fakeGh | Out-Null
    $two = @(
        @{ number = 1144; headRefName = 'fix/1126-cart-badge'; body = $declared; mergedAt = $recent },
        @{ number = 1145; headRefName = 'fix/1127-menu'; body = $declared; mergedAt = $recent })
    [System.IO.File]::WriteAllText((Join-Path $fakeGh 'merged.json'), (ConvertTo-Json -Depth 5 -InputObject $two))
    [System.IO.File]::WriteAllText((Join-Path $fakeGh 'open.json'),
        (ConvertTo-Json -Depth 5 -InputObject @(@{ headRefName = 'feat/9-a' }, @{ headRefName = 'feat/10-b' })))
    [System.IO.File]::WriteAllText((Join-Path $fakeGh 'issues.json'),
        (ConvertTo-Json -Depth 5 -InputObject @(@{ number = 1126; body = $linked; labels = @(@{ name = 'minor' }, @{ name = 'feature' }) },
            @{ number = 1127; body = 'no task'; labels = @(@{ name = 'minor' }, @{ name = 'bug' }) })))
    [System.IO.File]::WriteAllText((Join-Path $fakeGh 'owed.json'), (ConvertTo-Json -Depth 5 -InputObject @(@{ number = 1212 }, @{ number = 1213 })))
    [System.IO.File]::WriteAllText((Join-Path $fakeGh 'gh.cmd'), ("@echo off`r`n" +
        "if `"%1`"==`"api`" exit /b 0`r`n" +
        "if `"%6`"==`"closed`" (type `"%~dp0owed.json`" & exit /b 0)`r`n" +
        "if `"%1`"==`"issue`" (type `"%~dp0issues.json`" & exit /b 0)`r`n" +
        "if `"%6`"==`"merged`" (type `"%~dp0merged.json`" & exit /b 0)`r`n" +
        "type `"%~dp0open.json`"`r`nexit /b 0`r`n"))
    $savedPath = $env:PATH
    try {
        $env:PATH = "$fakeGh;$savedPath"
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Hook -RepoRootOverride $ok `
            -TemplateRootOverride $Templates -RepoSlugOverride 'BWJ-Development/xoxowildhearts' `
            -SecretNamesOverride 'ASANA_PAT' -PrepWaitSeconds 0 2>&1 | ForEach-Object { "$_" }
    } finally { $env:PATH = $savedPath }
    $text = $out -join "`n"
    Assert-True ($text -notmatch 'skipped due to an error') 'the live gh path parses lists of two without throwing (#3996)'
    Assert-True ($text -match 'xoxowildhearts#1126 links') 'and reports the open-after-merge issue it read'
    Assert-True ($text -match "has 1 open issue\(s\) carrying the reach label 'minor' with no Asana task linked: #1127\.") 'and the live path reads each issue''s labels list (#4053)'
    Assert-True ($text -match "has 2 closed issue\(s\) labelled 'result-owed': #1212, #1213\.") 'and the live path reads the closed result-owed issues as their own list (#4267)'

    # THE TREE IS READ AFTER THE TRUNK SYNC (#4041). The measured case: the files arrive in the same session
    # start's fast-forward, which dkj-repo-workflow's dispatcher runs beside this hook and marks done in the session
    # cache. The hook starts on a tree that lacks them; they land, then the mark, and nothing may be blamed.
    . (Join-Path $RepoRoot 'scripts\lib\session-cache-lib.ps1')
    $cacheRoot = Join-Path $Fixture 'session-cache'
    $sid = [guid]::NewGuid().ToString()
    $late = New-Store -Label 'late'
    $hookArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Hook, '-RepoRootOverride', $late,
        '-TemplateRootOverride', $Templates, '-RepoSlugOverride', 'BWJ-Development/xoxowildhearts',
        '-SecretNamesOverride', 'ASANA_PAT', '-PullDataOverride', $script:NoPulls, '-PrepWaitSeconds', '20',
        '-SessionIdOverride', $sid, '-SessionCacheRootOverride', $cacheRoot, '-PluginVersionOverride', '7.0.0')
    $job = Start-Job -ScriptBlock { param($a) & powershell @a 2>&1 | ForEach-Object { "$_" } } -ArgumentList (, $hookArgs)
    Start-Sleep -Seconds 3
    $synced = New-Store -Label 'late' -Copy
    $marked = Set-SessionPrepDone -SessionId $sid -Root $cacheRoot
    $text = (@(Receive-Job -Job $job -Wait -AutoRemoveJob) -join "`n")
    Assert-True $marked 'the fixture wrote the prep-done mark'
    Assert-True ($text.Trim() -eq '') 'the measured case (#4041): files the trunk sync brings in are not reported missing'

    # And the wait is bounded: no mark in time, and the tree is checked as it stands.
    $clock = [System.Diagnostics.Stopwatch]::StartNew()
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Hook -RepoRootOverride $none `
        -TemplateRootOverride $Templates -RepoSlugOverride 'BWJ-Development/xoxowildhearts' -SecretNamesOverride 'ASANA_PAT' `
        -PullDataOverride $script:NoPulls -PrepWaitSeconds 1 -SessionIdOverride ([guid]::NewGuid().ToString()) `
        -SessionCacheRootOverride $cacheRoot 2>&1 | ForEach-Object { "$_" }
    $clock.Stop()
    Assert-True (($out -join "`n") -match 'xoxowildhearts has no \.github/workflows/asana-closed-message\.yml') 'no mark within the wait: the tree is checked as it stands'
    Assert-True ($clock.Elapsed.TotalSeconds -lt 15) "and the wait ends at its cap ($([int]$clock.Elapsed.TotalSeconds) s)"

    # THE REAL ORIGIN READ, no slug override: an ssh origin naming a store is recognised as that store.
    $ssh = New-Store -Label 'ssh'
    Invoke-FixtureGitIn $ssh init -q
    Invoke-FixtureGitIn $ssh remote add origin 'git@github.com:BWJ-Development/smartwatchbanden.git'
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Hook -RepoRootOverride $ssh `
        -TemplateRootOverride $Templates -SecretNamesOverride 'ASANA_PAT' -PullDataOverride $script:NoPulls -PrepWaitSeconds 0 2>&1 | ForEach-Object { "$_" }
    Assert-True (($out -join "`n") -match 'BWJ-Development/smartwatchbanden has no \.github/workflows') 'an ssh origin is read as owner/name and checked as a store'

    # THE SOURCE REPO READS ITS OWN TREE'S TEMPLATES (#4979). The measured case: a template fix merged after
    # the last release, so the workflow and the tree's template agree and the installed template is older.
    $installed = Join-Path $Fixture 'installed'
    New-Item -ItemType Directory -Force -Path (Join-Path $installed 'templates') | Out-Null
    Copy-Item -Path (Join-Path $Templates '*.yml') -Destination (Join-Path $installed 'templates')
    $fix = "`n# fixed since the last release`n"
    $source = New-Store -Label 'source'
    $treeTemplates = Join-Path $source 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\templates'
    New-Item -ItemType Directory -Force -Path $treeTemplates | Out-Null
    $tpl = ([System.IO.File]::ReadAllText((Join-Path $Templates 'asana-closed-message.yml')) -replace "`r`n", "`n") + $fix
    [System.IO.File]::WriteAllText((Join-Path $treeTemplates 'asana-closed-message.yml'), $tpl)
    [System.IO.File]::WriteAllText((Join-Path $source '.github\workflows\asana-closed-message.yml'),
        $tpl.Replace('@@SCRIPTS_REF@@', '0123456789abcdef0123456789abcdef01234567 # v7.3.0'))
    $consumer = New-Store -Label 'consumer-ahead'
    [System.IO.File]::WriteAllText((Join-Path $consumer '.github\workflows\asana-closed-message.yml'),
        $tpl.Replace('@@SCRIPTS_REF@@', '0123456789abcdef0123456789abcdef01234567 # v7.3.0'))
    $savedRoot = $env:CLAUDE_PLUGIN_ROOT
    try {
        $env:CLAUDE_PLUGIN_ROOT = $installed
        $src = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Hook -RepoRootOverride $source `
            -RepoSlugOverride 'DKJ-Solutions/dkj-marketplace' -SecretNamesOverride 'ASANA_PAT' -PullDataOverride $script:NoPulls `
            -PrepWaitSeconds 0 -PluginVersionOverride '7.0.0' 2>&1 | ForEach-Object { "$_" }) -join "`n"
        $con = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Hook -RepoRootOverride $consumer `
            -RepoSlugOverride 'DKJ-Solutions/dkj-marketplace' -SecretNamesOverride 'ASANA_PAT' -PullDataOverride $script:NoPulls `
            -PrepWaitSeconds 0 -PluginVersionOverride '7.0.0' -PinnedTemplateRootOverride '<unreadable>' 2>&1 | ForEach-Object { "$_" }) -join "`n"
    } finally { $env:CLAUDE_PLUGIN_ROOT = $savedRoot }
    Assert-True ($src -notmatch 'differs from the template') 'the measured case (#4979): in the source repo a template fix since the release is no drift'
    Assert-True ($con -match 'asana-closed-message\.yml in DKJ-Solutions/dkj-marketplace differs from the template') 'and a checkout without the tree''s templates still compares against the installed ones'

    # A CONSUMER IS HELD TO THE TEMPLATE AT ITS OWN PIN (#5137). The measured case: xoxowildhearts placed the
    # v8.14.0 template verbatim, the install (folder still '8.14.0') carries a template change since, and
    # taking it would hand the pinned script an event it rejects.
    $ahead = Join-Path $Fixture 'installed-ahead'
    $released = Join-Path $Fixture 'released-at-pin'
    New-Item -ItemType Directory -Force -Path $ahead, $released | Out-Null
    Copy-Item -Path (Join-Path $Templates '*.yml') -Destination $ahead
    Copy-Item -Path (Join-Path $Templates '*.yml') -Destination $released
    [System.IO.File]::AppendAllText((Join-Path $ahead 'asana-closed-message.yml'), "`n# merged since the release, not released yet`n")
    $exact = New-Store -Label 'exact-at-pin' -Copy -Pin '8ec8f578fce4e6488f25726b737414fcd5352227 # v8.14.0'
    $r = Invoke-Hook -Root $exact -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT' -TemplateRoot $ahead -AtPin $released
    Assert-True ($r.Text -notmatch 'differs from the template') 'the measured case (#5137): a copy exact at its own pin is no drift against an install ahead of it'
    $r = Invoke-Hook -Root $exact -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT' -TemplateRoot $ahead
    Assert-True ($r.Text -match 'asana-closed-message\.yml in BWJ-Development/xoxowildhearts differs from the template') 'a template at the pin that cannot be read keeps the finding'
    $edited = New-Store -Label 'edited-at-pin' -Copy -Stale -Pin '8ec8f578fce4e6488f25726b737414fcd5352227 # v8.14.0'
    $r = Invoke-Hook -Root $edited -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT' -TemplateRoot $ahead -AtPin $released
    Assert-True ($r.Text -match 'asana-closed-message\.yml in BWJ-Development/xoxowildhearts differs from the template') 'a copy matching neither the install nor its pin is still stale'
    $onMain = New-Store -Label 'main-at-pin' -Copy -Pin 'main'
    $r = Invoke-Hook -Root $onMain -Slug 'BWJ-Development/xoxowildhearts' -Secret 'ASANA_PAT' -TemplateRoot $ahead -AtPin $released
    Assert-True ($r.Text -match 'asana-closed-message\.yml in BWJ-Development/xoxowildhearts differs from the template') 'a copy pinned to main is held to the install, as it tracks the tree'

    . (Join-Path $RepoRoot 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\scripts\lib\scripts-pin-rules.ps1')
    $sha = '8ec8f578fce4e6488f25726b737414fcd5352227'
    Assert-True ((Get-ScriptsPinRef -Text "  ref: $sha # v8.14.0`n  ref: $sha # v8.14.0`n") -ceq $sha) 'Get-ScriptsPinRef reads the SHA of a commented pin'
    Assert-True ((Get-ScriptsPinRef -Text "  ref: v8.14.0`n") -ceq 'v8.14.0') 'and a bare tag'
    Assert-True ((Get-ScriptsPinRef -Text "  ref: main`n") -ceq '') 'and nothing for main'
    Assert-True ((Get-ScriptsPinRef -Text "  ref: @@SCRIPTS_REF@@`n") -ceq '') 'or the placeholder'
    Assert-True ((Get-ScriptsPinRef -Text "  ref: $sha # v8.14.0`n  ref: v8.13.0`n") -ceq '') 'or pins naming two refs'

    # THIS REPO'S OWN COPY (#5074): every case above reads a fixture, so #5071 merged a template edit with
    # .github/workflows/asana-closed-message.yml left behind, green, and only the next session start said so.
    # The live copy is held to the tree's template by the comparison the session check itself runs, so the
    # PR that changes one without the other fails here.
    $liveCopy = Join-Path $RepoRoot '.github\workflows\asana-closed-message.yml'
    $r = Invoke-Hook -Root $RepoRoot -Slug 'DKJ-Solutions/dkj-marketplace' -Secret 'ASANA_PAT'
    Assert-True (Test-Path -LiteralPath $liveCopy -PathType Leaf) 'this repo carries its own asana-closed-message workflow copy (#5074)'
    Assert-True ($r.Text -notmatch 'asana-closed-message\.yml in DKJ-Solutions/dkj-marketplace differs from the template') 'and that copy matches the tree''s template, pin and line endings aside (#5074)'
    # AND IT RUNS THE SCRIPT OF THAT SAME TREE (#5139): held to the tree's template, a release pin would hand
    # the last cut's script an input only the trunk's knows ('linked', #5093, against v8.14.0's ValidateSet).
    $pins = @([regex]::Matches([System.IO.File]::ReadAllText($liveCopy), '(?m)^[ \t]*ref:[ \t]*(\S+)') | ForEach-Object { $_.Groups[1].Value } | Where-Object { $_ -notmatch '^\$\{\{' })
    Assert-True ($pins.Count -gt 0 -and @($pins | Where-Object { $_ -cne 'main' }).Count -eq 0) "and every scripts pin in that copy is 'main' (#5139)"
} finally {
    if (Test-Path -LiteralPath $Fixture) { Remove-Item -Recurse -Force -LiteralPath $Fixture -ErrorAction SilentlyContinue }
}

Write-Host ''
Write-Host "closed-message-sessioncheck: $script:pass passed, $script:fail failed"
# A BROKEN FIXTURE FAILS THE RUN (#1635): the ssh case reads a repo git init had to build.
$fixtureBroken = Write-FixtureGitSummary -Subject 'closed-message-sessioncheck.ps1'
if ($script:fail -gt 0 -or $fixtureBroken) { exit 1 }
exit 0
