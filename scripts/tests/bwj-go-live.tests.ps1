<#
.SYNOPSIS
    Regression tests for go-live's decisions -- plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/
    scripts/lib/go-live-rules.ps1 (#4402) -- and for the shape of go-live.ps1 itself.

.DESCRIPTION
    Dependency-free: no Pester needed, only PowerShell.

        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/tests/bwj-go-live.tests.ps1

    go-live reaches gh, git and a real store at every step, so the script is not driven; what can be
    judged from data is in the lib and asserted here: the step order, the app-deploy switch the owner made
    part of the go-live word, the check states the merge waits on, the paths the live theme is verified on,
    the content-hash comparison, the record rewrite a skipped app deploy makes, and the resume line, which
    carries the app switch and is printed without a marker: the person adds theirs before running it,
    because guard-live-theme rule 6 refuses a go-live line without one (#5345). Read from the script's source: that it prints no marker and never deletes
    the promotion's head branch.

    Pure ASCII (repo convention for .ps1).
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Ext      = Join-Path $RepoRoot 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj'
$LibPath  = Join-Path $Ext 'scripts\lib\go-live-rules.ps1'
$Script   = Join-Path $Ext 'scripts\task\go-live.ps1'

$script:pass = 0
$script:fail = 0
function Assert-Equal {
    param($Expected, $Actual, [string]$Name)
    if ($Expected -eq $Actual) { $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Name`n         expected: '$Expected'`n         got:      '$Actual'" -ForegroundColor Red }
}
function Assert-True {
    param([bool]$Condition, [string]$Name)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Name" -ForegroundColor Red }
}

. $LibPath
. (Join-Path $Ext 'scripts\lib\live-record-lib.ps1')

Write-Host '== bwj-go-live.tests: the go-live decisions (#4402) ==' -ForegroundColor Cyan

Write-Host 'the steps' -ForegroundColor Cyan
Assert-Equal 'preflight,promote,checks,merge,verify,app,cut,notify,sweep' ((Get-GoLiveSteps) -join ',') 'the nine steps, in the order they run'
Assert-Equal 'verify,app,cut,notify,sweep' ((Get-GoLiveResumeSteps) -join ',') 'a resume starts only after the merge'

Write-Host 'the version' -ForegroundColor Cyan
Assert-True (Test-GoLiveVersion '3.2.0') 'X.Y.Z is a version'
Assert-True (Test-GoLiveVersion 'v3.2.0') "a leading 'v' is accepted"
Assert-True (-not (Test-GoLiveVersion '3.2')) 'X.Y is not'
Assert-True (-not (Test-GoLiveVersion ('3.2.' + [char]0x0663))) 'a non-ASCII digit is not'
Assert-True (-not (Test-GoLiveVersion '')) 'empty is not'

Write-Host 'the app-deploy switch on the line' -ForegroundColor Cyan
$d = Get-GoLiveAppDecision -AppRoot 'extensions'
Assert-True (-not $d.Ok) 'an app root and neither switch refuses'
Assert-True ($d.Message -match '-AppDeploy or -SkipAppDeploy') 'and names both switches'
Assert-True (-not (Get-GoLiveAppDecision -AppRoot 'extensions' -AppDeploy -SkipAppDeploy).Ok) 'both switches refuse'
Assert-Equal 'deploy' (Get-GoLiveAppDecision -AppRoot 'extensions' -AppDeploy).Mode '-AppDeploy deploys'
Assert-Equal 'hold' (Get-GoLiveAppDecision -AppRoot 'extensions' -SkipAppDeploy).Mode '-SkipAppDeploy holds'
Assert-Equal 'none' (Get-GoLiveAppDecision -AppRoot 'extensions' -AppDeploy -AppChanged $false).Mode 'no app file in the range: nothing to deploy'
Assert-True (-not (Get-GoLiveAppDecision -AppRoot '' -AppDeploy).Ok) 'no app root and -AppDeploy refuses'
Assert-Equal 'none' (Get-GoLiveAppDecision -AppRoot '').Mode 'no app root and no switch: none'
Assert-Equal 'none' (Get-GoLiveAppDecision -AppRoot '' -SkipAppDeploy).Mode 'no app root and -SkipAppDeploy: none'

Write-Host 'the required checks' -ForegroundColor Cyan
function New-Check([string]$Bucket) { [pscustomobject]@{ name = 'c'; bucket = $Bucket } }
Assert-Equal 'none' (Get-GoLiveCheckState -Checks @()) 'no checks: none'
Assert-Equal 'pass' (Get-GoLiveCheckState -Checks @((New-Check 'pass'), (New-Check 'skipping'))) 'pass and skipping: pass'
Assert-Equal 'pending' (Get-GoLiveCheckState -Checks @((New-Check 'pass'), (New-Check 'pending'))) 'one pending: pending'
Assert-Equal 'fail' (Get-GoLiveCheckState -Checks @((New-Check 'pending'), (New-Check 'fail'))) 'a failure wins over pending'
Assert-Equal 'fail' (Get-GoLiveCheckState -Checks @((New-Check 'cancel'))) 'a cancelled check fails'
Assert-Equal 'pending' (Get-GoLiveCheckState -Checks @((New-Check 'mystery'))) 'an unknown bucket is waited on, never merged over'
Assert-Equal 'pending' (Get-GoLiveCheckState -Checks @() -Required @('Shopify theme check')) 'a required check that has not reported is pending, not none'
Assert-Equal 'pending' (Get-GoLiveCheckState -Checks @((New-Check 'pass')) -Required @('other')) 'a required context missing from the reported checks is pending'
Assert-Equal 'pass' (Get-GoLiveCheckState -Checks @([pscustomobject]@{ name = 'Shopify theme check'; bucket = 'pass' }) -Required @('shopify theme check')) 'a required context that passed (any case) passes'
$rulesJson = '[{"type":"pull_request"},{"type":"required_status_checks","parameters":{"required_status_checks":[{"context":"Shopify theme check"},{"context":"lint"}]}}]'
Assert-Equal 'Shopify theme check,lint' ((Get-GoLiveRequiredContexts -RulesJson $rulesJson) -join ',') 'the required contexts are read off the branch rules'
$noRules = Get-GoLiveRequiredContexts -RulesJson '[]'   # assigned first, as go-live does
Assert-True (($null -ne $noRules) -and (@($noRules).Count -eq 0)) 'no rules: an empty list, not $null'
Assert-True ($null -eq (Get-GoLiveRequiredContexts -RulesJson 'not json')) 'an unreadable answer is $null, never "none required"'

Write-Host 'the verify paths and the comparison' -ForegroundColor Cyan
$v = @(Get-GoLiveVerifyPaths -Live @('sections/a.liquid', 'extensions/fn/src/run.js', 'extensions-old/x.liquid') -AppRoot 'extensions')
Assert-Equal 'sections/a.liquid,extensions-old/x.liquid' ($v -join ',') 'app files are left out, a sibling folder with the same prefix is not'
Assert-Equal 2 @(Get-GoLiveVerifyPaths -Live @('a/b', 'c/d') -AppRoot '').Count 'no app root: every live path'
$exp = @{ 'sections/a.liquid' = 'ABC'; 'snippets/gone.liquid' = '' }
Assert-Equal 0 @(Compare-GoLiveTheme -Expected $exp -Actual @{ 'sections/a.liquid' = 'abc' }).Count 'equal ids (any case) and an expected-absent file absent: no mismatch'
Assert-Equal 'sections/a.liquid' ((Compare-GoLiveTheme -Expected $exp -Actual @{ 'sections/a.liquid' = 'def' }) -join ',') 'a different id is a mismatch'
Assert-Equal 'snippets/gone.liquid' ((Compare-GoLiveTheme -Expected $exp -Actual @{ 'sections/a.liquid' = 'abc'; 'snippets/gone.liquid' = 'abc' }) -join ',') 'a deleted file still on live is a mismatch'
Assert-Equal 'sections/a.liquid' ((Compare-GoLiveTheme -Expected $exp -Actual @{}) -join ',') 'a file missing from the pull is a mismatch'

Assert-True (Test-GoLiveGlobPath 'templates/product.[handle].json') 'a bracketed template name is glob-shaped'
Assert-True (-not (Test-GoLiveGlobPath 'sections/a-b_c.liquid')) 'an ordinary path is not'
$chunks = @(Split-GoLiveChunks -Paths @(1..95 | ForEach-Object { "s/$_.liquid" }) -Size 40)
Assert-Equal '40,40,15' (($chunks | ForEach-Object { @($_.Paths).Count }) -join ',') 'the pull list is split in chunks of 40'
$one = @(Split-GoLiveChunks -Paths @('a/b', 'c/d') -Size 40)
Assert-Equal 1 $one.Count 'two paths are one chunk -- not flattened into two'
Assert-Equal 2 @($one[0].Paths).Count 'and that chunk holds both'

Write-Host 'JSON theme files Shopify rewrote (#4611)' -ForegroundColor Cyan
Assert-True ((Test-GoLiveJsonThemePath 'templates/page.advent.json') -and (Test-GoLiveJsonThemePath 'templates/customers/login.json') -and (Test-GoLiveJsonThemePath 'sections/header-group.json') -and (Test-GoLiveJsonThemePath 'config/settings_data.json')) 'templates, subfolder templates, section groups and settings_data are JSON theme files'
Assert-True (-not ((Test-GoLiveJsonThemePath 'sections/a.liquid') -or (Test-GoLiveJsonThemePath 'assets/templates/a.json') -or (Test-GoLiveJsonThemePath 'sections/x/y.json') -or (Test-GoLiveJsonThemePath 'config/settings_schema.json'))) 'liquid, nested assets, nested sections and settings_schema are not'
$jExp = '{"sections":{"main":{"type":"s1","settings":{"a":1,"b":"x"},"blocks":{"k":{"type":"bt","settings":{"c":true}}},"block_order":["k","m"]}},"order":["main"]}'
$jLive = "/*`n * auto-generated`n */`n{ `"order`": [`"main`"], `"sections`": { `"main`": { `"block_order`": [`"k`",`"m`"], `"blocks`": { `"k`": { `"settings`": { `"c`": true }, `"type`": `"bt`" } }, `"settings`": { `"b`": `"x`", `"a`": 1.0 }, `"type`": `"s1`" } } }"
Assert-True (Compare-GoLiveThemeJson -Path 'templates/x.json' -ExpectedText $jExp -LiveText $jLive).Equal 'reformatted, key-reordered JSON with a leading comment is equal'
Assert-True (-not (Compare-GoLiveThemeJson -Path 'templates/x.json' -ExpectedText $jExp -LiveText ($jLive -replace '"x"', '"y"')).Equal) 'a real value difference is not equal'
Assert-True (-not (Compare-GoLiveThemeJson -Path 'templates/x.json' -ExpectedText $jExp -LiveText ($jLive -replace '\["k",\s*"m"\]', '["m","k"]')).Equal) 'array order matters'
Assert-True (-not (Compare-GoLiveThemeJson -Path 'templates/x.json' -ExpectedText $jExp -LiveText '{ not json').Equal) 'a parse failure is not equal'
Assert-True (-not (Compare-GoLiveThemeJson -Path 'sections/a.liquid' -ExpectedText '{}' -LiveText '{}').Equal) 'a non-JSON path is never compared as JSON'
Assert-Equal '{}' ((ConvertFrom-GoLiveJsonText "/* a */ /* b */ {}").Value | ConvertTo-Json -Compress) 'two leading comment blocks are stripped'

$liquid = "<div></div>`n{% schema %}`n{ `"name`": `"x`", `"settings`": [ { `"id`": `"ann_layout`", `"type`": `"select`", `"default`": `"marquee`" }, { `"id`": `"nodef`", `"type`": `"text`" } ], `"blocks`": [ { `"type`": `"msg`", `"settings`": [ { `"id`": `"bold`", `"type`": `"checkbox`", `"default`": false } ] } ] }`n{% endschema %}"
$defs = Get-GoLiveSchemaDefaults $liquid
Assert-Equal 'marquee' $defs.Settings['ann_layout'] 'the schema default is read'
Assert-True (-not $defs.Settings.ContainsKey('nodef')) 'a setting without a default is not listed'
Assert-Equal 'False' ([string]$defs.Blocks['msg']['bold']) 'a block setting default is read'
Assert-True ($null -eq (Get-GoLiveSchemaDefaults '<p>no schema</p>')) 'no schema tag reads as null'
Assert-True ($null -eq (Get-GoLiveSchemaDefaults '{% schema %} {oops {% endschema %}')) 'an unparsable schema reads as null'
$schemaOf = { param($t) if ($t -eq 'swb-announce-v2') { $defs } else { $null } }
$ann = '{"sections":{"announcement-bar":{"type":"swb-announce-v2","settings":{"ann_layout":"marquee","nodef":"t"},"blocks":{"m1":{"type":"msg","settings":{"bold":false,"other":1}}}}}}'
$annLive = '{"sections":{"announcement-bar":{"type":"swb-announce-v2","settings":{"nodef":"t"},"blocks":{"m1":{"type":"msg","settings":{"other":1}}}}}}'
$r = Compare-GoLiveThemeJson -Path 'sections/header-group.json' -ExpectedText $ann -LiveText $annLive -GetSchema $schemaOf
Assert-True $r.Equal 'a dropped setting equal to its default (section and block level) is equal'
Assert-Equal 'sections.announcement-bar.blocks.m1.settings.bold,sections.announcement-bar.settings.ann_layout' ((@($r.Dropped) | Sort-Object) -join ',') 'and the dropped settings are named'
Assert-True (-not (Compare-GoLiveThemeJson -Path 'sections/header-group.json' -ExpectedText $ann.Replace('"marquee"', '"static"') -LiveText $annLive -GetSchema $schemaOf).Equal) 'a dropped setting that is NOT the default is not equal'
Assert-True (-not (Compare-GoLiveThemeJson -Path 'sections/header-group.json' -ExpectedText $ann -LiveText $annLive).Equal) 'no schema provider: strict'
Assert-True (-not (Compare-GoLiveThemeJson -Path 'sections/header-group.json' -ExpectedText $ann -LiveText $annLive -GetSchema { param($t) $null }).Equal) 'an unreadable schema: strict'
Assert-True (-not (Compare-GoLiveThemeJson -Path 'config/settings_data.json' -ExpectedText $ann -LiveText $annLive -GetSchema $schemaOf).Equal) 'settings_data takes only the plain JSON-equal rule'
Assert-True (-not (Compare-GoLiveThemeJson -Path 'sections/header-group.json' -ExpectedText $ann -LiveText $annLive.Replace('"swb-announce-v2"', '"other"') -GetSchema $schemaOf).Equal) 'a different section type gets no tolerance'

Write-Host 'the record, when the app deploy is skipped' -ForegroundColor Cyan
$rec = "# live-push record`n# promoted abcdef1 to live`nlive sections/a.liquid`nlive extensions/fn/run.js`nhold extensions/fn/old.js`nlive extensions-old/x.liquid`n"
$held = Set-GoLiveRecordAppHold -Text $rec -AppRoot 'extensions'
$parsed = ConvertFrom-LivePushRecord -Text $held
Assert-Equal 'sections/a.liquid,extensions-old/x.liquid' (@($parsed.Live) -join ',') 'only the app lines turn to hold'
Assert-True (@($parsed.Hold) -contains 'extensions/fn/run.js') 'the app file is held'
Assert-Equal 'abcdef1' (Get-LivePushRecordPromotion -Text $held).Sha 'the promotion line survives'
Assert-Equal ($rec -replace 'live extensions/fn/run\.js', 'hold extensions/fn/run.js') $held 'byte for byte apart from that line'

Write-Host 'the resume line' -ForegroundColor Cyan
$line = Format-GoLiveResumeLine -From 'cut' -RecordPath 'C:\Temp\live-push-record-x.txt' -Version 'v3.2.0' -AppSwitch '-SkipAppDeploy'
Assert-Equal "go-live.ps1 -Version 3.2.0 -ResumeFrom cut -LivePushRecord 'C:\Temp\live-push-record-x.txt' -SkipAppDeploy" $line 'the resume line names step, record, version and switch'
Assert-True ($line -notmatch 'AUTHORIZED') 'and never a marker'
Assert-True ((Format-GoLiveResumeLine -From 'verify' -RecordPath 'C:\Users\DAVEK_~2\AppData\Local\Temp\r.txt') -match [regex]::Escape("-LivePushRecord 'C:\Users\DAVEK_~2\AppData\Local\Temp\r.txt'")) 'an 8.3 TEMP path is kept (Victor''s review)'
Assert-True ((Format-GoLiveResumeLine -From 'cut' -RecordPath 'C:\a$(calc).txt') -match [regex]::Escape("'C:\a`$(calc).txt'")) 'a dollar sign is inert inside the single quotes'
Assert-True ((Format-GoLiveResumeLine -From 'cut' -RecordPath "C:\it's.txt") -match [regex]::Escape("'C:\it''s.txt'")) 'a quote in the path is doubled'
Assert-True ((Format-GoLiveResumeLine -From 'cut' -RecordPath "C:\a`nb.txt") -notmatch 'LivePushRecord') 'a path with a control character is left out'

Assert-True ((Format-GoLiveResumeLine -From 'sweep' -RecordPath 'C:\Temp\r.txt') -match '-ResumeFrom sweep') 'a resume from the sweep names it (#5085)'

Write-Host 'where steps 7-9 run (#5426)' -ForegroundColor Cyan
$p = Get-GoLiveCutPlace -Head 'main' -Trunk 'main'
Assert-True ($p.Mode -eq 'here' -and $p.Message -eq '') 'on the trunk: in place, no message'
$p = Get-GoLiveCutPlace -Head 'feat/x' -Trunk 'main'
Assert-True ($p.Mode -eq 'worktree' -and $p.Message -match "'feat/x'" -and $p.Message -match "'main'") 'on another branch: a worktree, naming that branch'
foreach ($none in @('', '  ', $null)) {
    $p = Get-GoLiveCutPlace -Head $none -Trunk 'main'
    Assert-True ($p.Mode -eq 'worktree' -and $p.Message -match 'detached HEAD') 'an empty head is detached: a worktree naming a detached HEAD'
}
$p = Get-GoLiveCutPlace -Head 'Main' -Trunk 'main'
Assert-True ($p.Mode -eq 'worktree') 'a head differing only in case is not the trunk'

Write-Host 'the script' -ForegroundColor Cyan
$src =[System.IO.File]::ReadAllText($Script)
Assert-True ($src -notmatch '(?i)LIVE-PUSH-AUTHORIZED[''"]') 'go-live composes no marker string'
Assert-True ($src -notmatch 'Get-ShopifyLivePushMarker') 'go-live never reads the marker seam'
Assert-True ($src -notmatch 'gh pr merge[^\r\n]*--delete-branch') 'the promotion merge never deletes its head branch'
Assert-True ($src -match 'gh pr merge \$pr --merge --admin --match-head-commit \$promotedSha') 'the promotion merges as a merge commit, only at the preflight''s commit'
Assert-True ($src -match 'isCrossRepository == false') 'a fork''s PR is never reused'
$iNotify = $src.IndexOf('# === 8 notify'); $iSweep = $src.IndexOf('# === 9 sweep')
Assert-True ($iNotify -ge 0 -and $iSweep -gt $iNotify) 'the sweep step comes after the notify step (#5085)'
$sweepBlock = if ($iSweep -ge 0) { $src.Substring($iSweep) } else { '' }
Assert-True ($sweepBlock -match "-Plugin 'dkj-specialists-shopify' -RelativePath 'scripts\\task\\sweep-preview-themes\.ps1'") 'the sweep resolves sweep-preview-themes.ps1 from dkj-specialists-shopify'
Assert-True ($sweepBlock -match '-File \$sweep -Execute') 'the sweep passes -Execute'
Assert-True ($sweepBlock -notmatch '(?m)^[^#\r\n]*-BeforePush') 'the sweep does not pass -BeforePush (the after-push sweep)'
Write-Host 'the Asana token (#5344)' -ForegroundColor Cyan
foreach ($none in @('', '   ', 'VUL-IN: board gid')) {
    $s = Get-GoLiveAsanaTokenState -ProjectGid $none -Pat ''
    Assert-True ($s.Ok -and $s.State -eq 'none') "no board ('$none') owes nothing, token or not"
}
$s = Get-GoLiveAsanaTokenState -ProjectGid '12345' -Pat 'secret-value-xyz'
Assert-True ($s.Ok -and $s.State -eq 'present') 'a board and a token is present'
Assert-True ($s.Message -notmatch 'secret-value-xyz') 'the present message never echoes the token'
foreach ($blank in @('', '  ')) {
    $s = Get-GoLiveAsanaTokenState -ProjectGid '12345' -Pat $blank
    Assert-True (-not $s.Ok -and $s.State -eq 'missing') "a board and an empty token ('$blank') is missing"
}
Assert-True ($s.Message -match 'ASANA_PAT' -and $s.Message -match '#5344' -and $s.Message -match 'secrets-env-sessioncheck' -and $s.Message -match 'Bash tool') 'the missing message names ASANA_PAT, the secrets route and #5344'
$prepSrc = [System.IO.File]::ReadAllText((Join-Path (Split-Path -Parent $Script) 'prepare-release.ps1'))
Assert-True ($src -match 'Get-GoLiveAsanaTokenState') 'go-live checks the Asana token before the promotion'
Assert-True ($src -match 'Get-AsanaProjectGid') 'go-live reads the Asana board seam'
Assert-True ($prepSrc -match "-Name 'asana token'" -and $prepSrc -match 'BLOCKER: \$\(\$asanaState\.Message\)') 'prepare-release has an asana token step that is a BLOCKER'

foreach ($f in @($LibPath, $Script)) {
    $bytes = [System.IO.File]::ReadAllBytes($f)
    Assert-True (-not ($bytes | Where-Object { $_ -gt 127 })) "$(Split-Path -Leaf $f) is pure ASCII"
}

Write-Host 'the app npm install (#5343)' -ForegroundColor Cyan
$tmpApp = Join-Path ([System.IO.Path]::GetTempPath()) ("bwj-app-install-" + [guid]::NewGuid().ToString('N'))
try {
    New-Item -ItemType Directory -Path $tmpApp | Out-Null
    $r = Get-GoLiveAppInstallState -AppDir $tmpApp -AppRoot 'extensions'
    Assert-True ($r.Ok -and $r.State -eq 'none') 'no package.json: nothing to install, ok'
    Set-Content -LiteralPath (Join-Path $tmpApp 'package.json') -Value '{}'
    Set-Content -LiteralPath (Join-Path $tmpApp 'package-lock.json') -Value '{}'
    $r = Get-GoLiveAppInstallState -AppDir $tmpApp -AppRoot 'extensions'
    Assert-True ((-not $r.Ok) -and $r.State -eq 'missing') 'package.json and no node_modules: missing'
    Assert-True ($r.Message -match 'npm ci' -and $r.Message -match 'extensions/' -and $r.Message -match '#5343') 'the message names npm ci, the app root and the issue'
    $nm = Join-Path $tmpApp 'node_modules'
    New-Item -ItemType Directory -Path $nm | Out-Null
    $r = Get-GoLiveAppInstallState -AppDir $tmpApp -AppRoot 'extensions'
    Assert-True ((-not $r.Ok) -and $r.State -eq 'stale') 'a lock file and no node_modules record: stale'
    $rec = Join-Path $nm '.package-lock.json'
    Set-Content -LiteralPath $rec -Value '{}'
    (Get-Item -LiteralPath (Join-Path $tmpApp 'package-lock.json')).LastWriteTimeUtc = [datetime]::UtcNow.AddHours(1)
    (Get-Item -LiteralPath $rec).LastWriteTimeUtc = [datetime]::UtcNow
    $r = Get-GoLiveAppInstallState -AppDir $tmpApp -AppRoot 'extensions'
    Assert-True ((-not $r.Ok) -and $r.State -eq 'stale') 'the record older than the lock file: stale'
    (Get-Item -LiteralPath $rec).LastWriteTimeUtc = [datetime]::UtcNow.AddHours(2)
    $r = Get-GoLiveAppInstallState -AppDir $tmpApp -AppRoot 'extensions'
    Assert-True ($r.Ok -and $r.State -eq 'ok') 'the record newer than the lock file: ok'
} finally {
    if (Test-Path -LiteralPath $tmpApp) { Remove-Item -LiteralPath $tmpApp -Recurse -Force }
}
$goSrc = Get-Content -LiteralPath $Script -Raw
Assert-True ($goSrc -match 'Get-GoLiveAppInstallState') 'go-live.ps1 checks the app install before the promotion'
$prSrc = Get-Content -LiteralPath (Join-Path $Ext 'scripts\task\prepare-release.ps1') -Raw
Assert-True ($prSrc -match "'app dependencies'" -and $prSrc -match 'BLOCKER:') 'prepare-release.ps1 reports a missing install as a BLOCKER'
Write-Host ''
Write-Host "Result: $script:pass pass, $script:fail fail." -ForegroundColor $(if ($script:fail -eq 0) { 'Green' } else { 'Red' })
if ($script:fail -gt 0) { exit 1 }
exit 0
