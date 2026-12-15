<#
.SYNOPSIS
    Regression tests for the secret scan (issue #5116): scripts/lib/secret-scan-lib.ps1, the gate script
    scripts/lint/check-secrets.ps1, and its wiring into Invoke-WorkflowGates, open-pr and ci.yml.

.DESCRIPTION
    Dependency-free: no Pester needed, only PowerShell.

        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/tests/secret-scan.tests.ps1

    OFFLINE BY CONSTRUCTION. Every case that needs gitleaks gets a FAKE one, a .ps1 that writes the
    report a case scripts and exits with the code it scripts, and the fetch is exercised with a
    -DownloadScript and a -Pin over an archive the suite builds itself. So a red here is about this
    code, never about the network or about gitleaks' rule set.

    ONE CASE USES THE REAL BINARY, AND ONLY WHERE IT IS ALREADY CACHED on this machine (a local open-pr
    has fetched it). There it plants a fake AWS key in a scratch repo and asserts the gate refuses it
    without printing the key. Where it is not cached, the case says SKIP rather than passing.

    Pure ASCII (repo convention for .ps1).
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
. (Join-Path $RepoRoot 'scripts\lib\secret-scan-lib.ps1')
$GateScript = Join-Path $RepoRoot 'scripts\lint\check-secrets.ps1'
$Work = Join-Path ([System.IO.Path]::GetTempPath()) "secret-scan-tests-$PID-$([guid]::NewGuid().ToString('n'))"
[void](New-Item -ItemType Directory -Path $Work -Force)

$script:pass = 0
$script:fail = 0
function Assert-True([bool]$Condition, [string]$Message) {
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Message" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Message" -ForegroundColor Red }
}
function Write-Case([string]$Name) { Write-Host "-- $Name" -ForegroundColor Cyan }

function Invoke-Git([string]$Dir, [string[]]$GitArgs) {
    $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = @(& git -C $Dir @GitArgs 2>&1 | ForEach-Object { "$_" }) } finally { $ErrorActionPreference = $old }
    return $o
}
function New-FixtureRepo([string]$Name) {
    $dir = Join-Path $Work $Name
    [void](New-Item -ItemType Directory -Path $dir -Force)
    [void](Invoke-Git $dir @('init', '-q', '-b', 'main'))
    [void](Invoke-Git $dir @('config', 'user.email', 'fixture@example.invalid'))
    [void](Invoke-Git $dir @('config', 'user.name', 'fixture'))
    [void](Invoke-Git $dir @('config', 'core.autocrlf', 'false'))
    [System.IO.File]::WriteAllText((Join-Path $dir 'readme.txt'), "hello`n")
    [void](Invoke-Git $dir @('add', '.'))
    [void](Invoke-Git $dir @('commit', '-q', '-m', 'init'))
    return $dir
}
function Add-FixtureCommit([string]$Dir, [string]$File, [string]$Text) {
    [System.IO.File]::WriteAllText((Join-Path $Dir $File), $Text)
    [void](Invoke-Git $Dir @('add', '.'))
    [void](Invoke-Git $Dir @('commit', '-q', '-m', "add $File"))
}

# A fake gitleaks: records its arguments, writes the report the case put in FAKE_GITLEAKS_REPORT to the
# --report-path it was given, and exits FAKE_GITLEAKS_EXIT.
$FakeGitleaks = Join-Path $Work 'fake-gitleaks.ps1'
[System.IO.File]::WriteAllText($FakeGitleaks, @'
$argsFile = $env:FAKE_GITLEAKS_ARGS
if ($argsFile) { [System.IO.File]::WriteAllText($argsFile, ($args -join "`n")) }
for ($i = 0; $i -lt $args.Count; $i++) {
    if ($args[$i] -eq '--report-path' -and $env:FAKE_GITLEAKS_REPORT) {
        [System.IO.File]::WriteAllText($args[$i + 1], $env:FAKE_GITLEAKS_REPORT)
    }
}
exit ([int]$env:FAKE_GITLEAKS_EXIT)
'@)
$FakeArgs = Join-Path $Work 'fake-args.txt'
$env:FAKE_GITLEAKS_ARGS = $FakeArgs

$findingJson = '[{"RuleID":"aws-access-token","File":"cfg.txt","StartLine":1,"Commit":"0123456789abcdef0123456789abcdef01234567","Fingerprint":"0123456789abcdef0123456789abcdef01234567:cfg.txt:aws-access-token:1","Secret":"AKIATOPSECRETVALUE01","Match":"aws_key = AKIATOPSECRETVALUE01"}]'

try {
    Write-Case 'the pin: one version, an archive per platform, each with a 64-hex SHA-256 naming that version'
    $pin = Get-GitleaksPin
    Assert-True ($pin.Version -match '^\d+\.\d+\.\d+$') "the version is a plain x.y.z ($($pin.Version))"
    Assert-True (@($pin.Assets.Keys).Count -ge 3) 'it covers more than one platform'
    foreach ($k in @($pin.Assets.Keys)) {
        $a = $pin.Assets[$k]
        Assert-True ($a.Sha256 -match '^[0-9a-f]{64}$') "$k carries a lowercase 64-hex SHA-256"
        Assert-True ($a.Name -like "gitleaks_$($pin.Version)_*") "$k names an archive of the pinned version"
    }
    Assert-True ($pin.Assets.Contains('windows-x64') -and $pin.Assets.Contains('linux-x64')) 'both CI platforms are pinned'
    $key = Get-GitleaksPlatformKey
    Assert-True ($key -ne '' -and $pin.Assets.Contains($key)) "this machine resolves to a pinned platform ($key)"

    Write-Case 'the fetch: an archive that does not hash to the pin is refused, deleted and never opened'
    $cache = Join-Path $Work 'cache-bad'
    $r = Resolve-GitleaksBinary -CacheDir $cache -PlatformKey 'windows-x64' -DownloadScript { param($u, $p) [System.IO.File]::WriteAllText($p, 'not the archive') }
    Assert-True (-not $r.Path) 'no binary is returned'
    Assert-True ($r.Error -match 'not the pinned') "the error names the hash mismatch ($($r.Error))"
    Assert-True (@(Get-ChildItem -LiteralPath $cache -File -ErrorAction SilentlyContinue).Count -eq 0) 'the archive is deleted and nothing was extracted'

    Write-Case 'the fetch: a download that throws is an error, not a binary'
    $r = Resolve-GitleaksBinary -CacheDir (Join-Path $Work 'cache-throw') -PlatformKey 'windows-x64' -DownloadScript { throw 'network down' }
    Assert-True (-not $r.Path -and $r.Error -match 'download failed') "the error says the download failed ($($r.Error))"

    Write-Case 'the fetch: an unpinned platform is an error naming the pinned ones'
    $r = Resolve-GitleaksBinary -CacheDir (Join-Path $Work 'cache-plat') -PlatformKey 'plan9-mips'
    Assert-True (-not $r.Path -and $r.Error -match 'windows-x64') "the error lists what is pinned ($($r.Error))"

    Write-Case 'the fetch: a verified archive is extracted, recorded, and then served from the cache'
    $stage = Join-Path $Work 'stage'
    [void](New-Item -ItemType Directory -Path $stage -Force)
    [System.IO.File]::WriteAllText((Join-Path $stage 'gitleaks.exe'), 'fake binary bytes')
    $zipPath = Join-Path $Work 'fake.zip'
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::CreateFromDirectory($stage, $zipPath)
    $testPin = [pscustomobject]@{ Version = '0.0.1'; Assets = [ordered]@{ 'windows-x64' = [pscustomobject]@{ Name = 'fake.zip'; Sha256 = (Get-FileSha256 -Path $zipPath) } } }
    $cache = Join-Path $Work 'cache-good'
    $script:downloads = 0
    $dl = { param($u, $p) $script:downloads++; Copy-Item -LiteralPath $zipPath -Destination $p -Force }
    $r = Resolve-GitleaksBinary -CacheDir $cache -PlatformKey 'windows-x64' -Pin $testPin -DownloadScript $dl
    Assert-True ($r.Path -and (Test-Path -LiteralPath $r.Path) -and $r.Source -eq 'download') "the binary is extracted ($($r.Error))"
    Assert-True (Test-Path -LiteralPath (Join-Path $cache 'gitleaks.sha256')) 'its hash is recorded beside it'
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $cache 'fake.zip'))) 'and the archive is removed'
    $r2 = Resolve-GitleaksBinary -CacheDir $cache -PlatformKey 'windows-x64' -Pin $testPin -DownloadScript $dl
    Assert-True ($r2.Source -eq 'cache' -and $script:downloads -eq 1) 'a second call is served from the cache without a download'
    [System.IO.File]::WriteAllText((Join-Path $cache 'gitleaks.exe'), 'tampered')
    $r3 = Resolve-GitleaksBinary -CacheDir $cache -PlatformKey 'windows-x64' -Pin $testPin -DownloadScript $dl
    Assert-True ($r3.Source -eq 'download' -and $script:downloads -eq 2) 'a cached binary that no longer matches its record is fetched again'

    Write-Case 'the range: merge-base with the trunk, nothing of its own on the trunk, an error with no trunk'
    $repo = New-FixtureRepo 'range'
    $mainSha = "$(Invoke-Git $repo @('rev-parse', 'HEAD'))".Trim()
    $b = Get-SecretScanBase -RepoRoot $repo
    Assert-True ($b.Base -eq $mainSha -and $b.Head -eq $mainSha) 'on the trunk, base equals head'
    [void](Invoke-Git $repo @('checkout', '-q', '-b', 'feat/x'))
    Add-FixtureCommit $repo 'a.txt' "one`n"
    Add-FixtureCommit $repo 'b.txt' "two`n"
    $b = Get-SecretScanBase -RepoRoot $repo
    Assert-True ($b.Base -eq $mainSha -and $b.Trunk -eq 'main') 'a branch scans from its merge-base with the local trunk when there is no origin'
    function Get-TrunkBranchName { 'trunk' }
    $b = Get-SecretScanBase -RepoRoot $repo
    Assert-True (-not $b.Base -and $b.Reason -match "origin/trunk") "a named trunk that does not exist is a reason, not a base ($($b.Reason))"
    Remove-Item Function:\Get-TrunkBranchName

    Write-Case 'Resolve-TrunkMergeBase (trunk-base-lib, #5121): origin first, local fallback, no merge-base is an answer'
    $r = Resolve-TrunkMergeBase -RepoRoot $repo
    Assert-True ($r.TrunkName -eq 'main' -and $r.Base -eq 'main' -and $r.MergeBase -eq $mainSha -and -not $r.Reason) 'the local trunk is the base when there is no origin'
    $remote = Join-Path $Work 'range-remote.git'
    [void](Invoke-Git $Work @('init', '-q', '--bare', $remote))
    [void](Invoke-Git $repo @('remote', 'add', 'origin', $remote))
    [void](Invoke-Git $repo @('push', '-q', 'origin', 'main'))
    [void](Invoke-Git $repo @('fetch', '-q', 'origin'))
    $r = Resolve-TrunkMergeBase -RepoRoot $repo
    Assert-True ($r.Base -eq 'origin/main' -and $r.MergeBase -eq $mainSha) 'origin/<trunk> wins over the local trunk once it exists'
    function Get-TrunkBranchName { 'trunk' }
    $r = Resolve-TrunkMergeBase -RepoRoot $repo
    Assert-True ($r.TrunkName -eq 'trunk' -and -not $r.Base -and -not $r.MergeBase -and $r.Reason -match "origin/trunk' or 'trunk'") "a named trunk that does not exist gives a reason ($($r.Reason))"
    Remove-Item Function:\Get-TrunkBranchName
    $orphan = New-FixtureRepo 'orphan'
    [void](Invoke-Git $orphan @('remote', 'add', 'origin', $remote))
    [void](Invoke-Git $orphan @('fetch', '-q', 'origin'))
    $r = Resolve-TrunkMergeBase -RepoRoot $orphan
    Assert-True ($r.Base -eq 'origin/main' -and -not $r.MergeBase -and $r.Reason -match 'share no merge-base') 'unrelated histories: origin/<trunk> is the base and the lack of a merge-base is the reason, with no fallback to the local trunk'

    Write-Case 'the allowlist seam: validated, and a bad entry makes the scan stricter, never looser'
    $none = Get-SecretScanAllowlistEntries
    Assert-True (@($none.Entries).Count -eq 0 -and @($none.Problems).Count -eq 0) 'no seam, no entries and no problems'
    function Get-SecretScanAllowlist {
        @(
            @{ DisableRule = 'asana-client-id'; Reason = 'gids' },
            @{ Paths = @('^fixtures/'); Rules = @('generic-api-key'); Reason = 'fixtures' },
            @{ DisableRule = 'aws-access-token' },
            @{ Paths = @("it's"); Reason = 'quote' },
            @{ Reason = 'nothing to allow' }
        )
    }
    $v = Get-SecretScanAllowlistEntries
    Assert-True (@($v.Entries).Count -eq 2) 'the two well-formed entries are used'
    Assert-True (@($v.Problems | Where-Object { $_ -match 'no Reason' }).Count -eq 1) 'an entry without a Reason is a problem'
    Assert-True (@($v.Problems | Where-Object { $_ -match 'single quote' }).Count -eq 1) 'a value a TOML literal cannot carry is a problem'
    Assert-True (@($v.Problems | Where-Object { $_ -match 'neither' }).Count -eq 1) 'an entry with no condition is a problem'
    $toml = ConvertTo-GitleaksConfig -Entries $v.Entries
    Assert-True ($toml -match "useDefault = true") 'the config extends the built-in rules'
    Assert-True ($toml -match "disabledRules = \['asana-client-id'\]") 'a DisableRule entry switches that rule off'
    Assert-True ($toml -match "\[\[allowlists\]\]" -and $toml -match "targetRules = \['generic-api-key'\]" -and $toml -match "paths = \['\^fixtures/'\]") 'an allow entry becomes a scoped [[allowlists]] block'
    Assert-True ($toml -notmatch 'aws-access-token') 'the reason-less entry did not switch its rule off'
    function Get-SecretScanAllowlist { throw 'broken seam' }
    $v = Get-SecretScanAllowlistEntries
    Assert-True (@($v.Entries).Count -eq 0 -and @($v.Problems | Where-Object { $_ -match 'threw' }).Count -eq 1) 'a seam that throws is a problem and allows nothing'
    Remove-Item Function:\Get-SecretScanAllowlist

    Write-Case 'the report: findings carry no secret; a missing report is none; an unreadable one throws'
    $rp = Join-Path $Work 'report.json'
    [System.IO.File]::WriteAllText($rp, $findingJson)
    $f = @(Read-GitleaksReport -Path $rp)
    Assert-True ($f.Count -eq 1 -and $f[0].RuleID -eq 'aws-access-token' -and $f[0].StartLine -eq '1') 'the finding is read'
    Assert-True (-not $f[0].PSObject.Properties['Secret'] -and -not $f[0].PSObject.Properties['Match']) 'neither Secret nor Match leaves the reader'
    Assert-True (@(Read-GitleaksReport -Path (Join-Path $Work 'absent.json')).Count -eq 0) 'a missing report is no findings'
    [System.IO.File]::WriteAllText($rp, '{not json')
    $threw = $false; try { [void](Read-GitleaksReport -Path $rp) } catch { $threw = $true }
    Assert-True $threw 'an unparseable report throws rather than reading as clean'

    Write-Case 'the scan: gitleaks exit codes become clean, findings or error, and the call redacts'
    $repo = New-FixtureRepo 'scan'
    $env:FAKE_GITLEAKS_EXIT = '0'; $env:FAKE_GITLEAKS_REPORT = '[]'
    $s = Invoke-SecretScan -RepoRoot $repo -Binary $FakeGitleaks -Base 'HEAD~0' -Head 'HEAD'
    Assert-True ($s.Verdict -eq 'clean') 'exit 0 with an empty report is clean'
    $sent = [System.IO.File]::ReadAllText($FakeArgs)
    Assert-True ($sent -match '(?m)^--redact$' -and $sent -match '(?m)^--log-opts=--text HEAD~0\.\.HEAD$' -and $sent -match '(?m)^--exit-code$') 'gitleaks is called with --redact, the range and an explicit exit code'
    $env:FAKE_GITLEAKS_EXIT = '2'; $env:FAKE_GITLEAKS_REPORT = $findingJson
    $s = Invoke-SecretScan -RepoRoot $repo -Binary $FakeGitleaks -Base 'HEAD' -Head 'HEAD'
    Assert-True ($s.Verdict -eq 'findings' -and @($s.Findings).Count -eq 1) 'exit 2 with a finding is a finding'
    $env:FAKE_GITLEAKS_REPORT = '[]'
    $s = Invoke-SecretScan -RepoRoot $repo -Binary $FakeGitleaks -Base 'HEAD' -Head 'HEAD'
    Assert-True ($s.Verdict -eq 'error') 'exit 2 with an empty report is an error, not clean'
    $env:FAKE_GITLEAKS_EXIT = '1'
    $s = Invoke-SecretScan -RepoRoot $repo -Binary $FakeGitleaks -Base 'HEAD' -Head 'HEAD'
    Assert-True ($s.Verdict -eq 'error' -and $s.Message -match 'exited 1') 'gitleaks failing on its own is an error'

    Write-Case 'a finding line: guarded fields, a short commit, never the secret'
    $line = Format-SecretScanFinding -Finding ([pscustomobject]@{ RuleID = 'aws-access-token'; File = ("cfg" + [char]0x202E + ".txt"); StartLine = '3'; Commit = '0123456789abcdef0123'; Fingerprint = 'fp' })
    Assert-True ($line -notmatch [char]0x202E) 'a format character in a scanned file name is stripped'
    Assert-True ($line -match 'aws-access-token' -and $line -match ':3' -and $line -match 'in 0123456789 ') 'it names rule, line and the short commit'

    Write-Case 'the gate script end to end, with the fake binary'
    $repo = New-FixtureRepo 'gate'
    $env:FAKE_GITLEAKS_EXIT = '0'; $env:FAKE_GITLEAKS_REPORT = '[]'
    $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateScript -RootOverride $repo -BinaryOverride $FakeGitleaks 2>&1 | ForEach-Object { "$_" })
    Assert-True ($LASTEXITCODE -eq 0 -and ($out -join "`n") -match 'nothing to scan') 'on the trunk there is nothing to scan, and no binary is needed to say so'
    [void](Invoke-Git $repo @('checkout', '-q', '-b', 'feat/y'))
    Add-FixtureCommit $repo 'cfg.txt' "x`n"
    $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateScript -RootOverride $repo -BinaryOverride $FakeGitleaks 2>&1 | ForEach-Object { "$_" })
    Assert-True ($LASTEXITCODE -eq 0 -and ($out -join "`n") -match '1 commit\(s\) past main carry no secret') 'a clean branch passes and says what it scanned'
    $env:FAKE_GITLEAKS_EXIT = '2'; $env:FAKE_GITLEAKS_REPORT = $findingJson
    $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateScript -RootOverride $repo -BinaryOverride $FakeGitleaks 2>&1 | ForEach-Object { "$_" })
    $text = $out -join "`n"
    Assert-True ($LASTEXITCODE -eq 1) 'a finding fails the gate'
    Assert-True ($text -match 'aws-access-token' -and $text -match 'cfg\.txt:1') 'and names the rule and the file'
    Assert-True ($text -notmatch 'AKIATOPSECRETVALUE01') 'without ever printing the secret'
    Assert-True ($text -match 'rotate it first' -and $text -match '\.gitleaksignore') 'and says what to do with a real one and with a false one'
    $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateScript -RootOverride $repo -BinaryOverride $FakeGitleaks -Base 'no-such-ref' 2>&1 | ForEach-Object { "$_" })
    Assert-True ($LASTEXITCODE -eq 1 -and ($out -join "`n") -match 'does not name a commit') 'a -Base that names no commit fails rather than scanning nothing'
    [void](Invoke-Git $repo @('branch', '-m', 'main', 'old-trunk'))
    $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateScript -RootOverride $repo -BinaryOverride $FakeGitleaks 2>&1 | ForEach-Object { "$_" })
    Assert-True ($LASTEXITCODE -eq 0 -and ($out -join "`n") -match 'NOT RUN: no trunk ref') 'no trunk ref: a scan that could not run warns and passes locally'
    $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateScript -RootOverride $repo -BinaryOverride $FakeGitleaks -Strict 2>&1 | ForEach-Object { "$_" })
    Assert-True ($LASTEXITCODE -eq 1 -and ($out -join "`n") -match 'could not run has not passed') 'and fails under -Strict'

    Write-Case '-TrustedRoot: the allowlist and .gitleaksignore come from the trusted tree, not the scanned one (#5120)'
    $repo = New-FixtureRepo 'trusted'
    [void](Invoke-Git $repo @('checkout', '-q', '-b', 'feat/loosen'))
    [void](New-Item -ItemType Directory -Path (Join-Path $repo 'scripts') -Force)
    [System.IO.File]::WriteAllText((Join-Path $repo 'scripts\repo-config.ps1'), "function Get-SecretScanAllowlist { @(@{ Paths = @('.*') }) }`n")
    Add-FixtureCommit $repo '.gitleaksignore' "fp-from-the-branch`n"
    $trustedDir = Join-Path $Work 'trusted-base'
    [void](New-Item -ItemType Directory -Path $trustedDir -Force)
    $env:FAKE_GITLEAKS_EXIT = '0'; $env:FAKE_GITLEAKS_REPORT = '[]'
    $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateScript -RootOverride $repo -BinaryOverride $FakeGitleaks 2>&1 | ForEach-Object { "$_" })
    $sent = [System.IO.File]::ReadAllText($FakeArgs)
    Assert-True (($out -join "`n") -match 'entry 1 has no Reason') 'without it, the scanned tree''s own repo-config is read (the control)'
    Assert-True ($sent -match ('(?m)^--gitleaks-ignore-path\n' + [regex]::Escape($repo) + '$')) 'and its own .gitleaksignore'
    $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateScript -RootOverride $repo -BinaryOverride $FakeGitleaks -TrustedRoot $trustedDir 2>&1 | ForEach-Object { "$_" })
    $text = $out -join "`n"
    $sent = [System.IO.File]::ReadAllText($FakeArgs)
    Assert-True ($LASTEXITCODE -eq 0 -and $text -match '1 commit\(s\) past main carry no secret') 'with it, the branch is still the tree scanned'
    Assert-True ($text -notmatch 'entry 1 has no Reason') 'and the branch''s own allowlist is not read'
    Assert-True ($sent -match ('(?m)^--gitleaks-ignore-path\n' + [regex]::Escape($trustedDir) + '$')) 'nor its .gitleaksignore: gitleaks is pointed at the trusted tree'
    $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateScript -RootOverride $repo -BinaryOverride $FakeGitleaks -TrustedRoot (Join-Path $Work 'absent-dir') 2>&1 | ForEach-Object { "$_" })
    Assert-True ($LASTEXITCODE -eq 1 -and ($out -join "`n") -match 'names no directory') 'a -TrustedRoot that names no directory fails rather than falling back'

    Write-Case 'the wiring: the gate runs it, -SeamRoot forces the skip, CI requires it -Strict'
    $gateText = [System.IO.File]::ReadAllText((Join-Path $RepoRoot 'scripts\lib\gate-lib.ps1'))
    Assert-True ($gateText -match '\[switch\]\$SkipSecretScan' -and $gateText -match "'\.\.\\lint\\check-secrets\.ps1'") 'Invoke-WorkflowGates takes -SkipSecretScan and starts ..\lint\check-secrets.ps1'
    $openText = [System.IO.File]::ReadAllText((Join-Path $RepoRoot 'scripts\release\open-pr.ps1'))
    Assert-True ($openText -match '(?s)if \(\$SeamRoot\) \{.*?\$SkipSecretScan = \$true') '-SeamRoot forces -SkipSecretScan in open-pr'
    Assert-True (([regex]::Matches($openText, 'Invoke-WorkflowGates -RepoRoot[^\r\n]*-SkipSecretScan:\$SkipSecretScan')).Count -eq 2) 'both open-pr gate calls pass the switch on'
    $shipText = [System.IO.File]::ReadAllText((Join-Path $RepoRoot 'scripts\release\ship-pr.ps1'))
    Assert-True ($shipText -match '(?s)if \(\$TrustedRoot\) \{.*?\$SkipSecretScan = \$true' -and $shipText -match "openArgs \+= '-SkipSecretScan'") 'ship-pr forwards it and forces it under -TrustedRoot'
    $ci = [System.IO.File]::ReadAllText((Join-Path $RepoRoot '.github\workflows\ci.yml'))
    Assert-True ($ci -match 'needs: \[lint, secrets, suites, linux-runner-path\]') 'the required lint-en-tests check needs the secrets job'
    Assert-True ($ci -match 'check-secrets\.ps1 -Strict' -and $ci -match '(?s)\n  secrets:.*?fetch-depth: 0') 'the secrets job runs -Strict on a full-history checkout'
    Assert-True ($ci -match 'git worktree add --detach --quiet \$base origin/main' -and $ci -match '-File \$trusted -Strict -TrustedRoot \$base') 'and runs the base ref''s own copy, reading its trusted half from there (#5120)'
    Assert-True ($ci -match '\$\{\{ needs\.secrets\.result \}\}" != "success"') 'and its result is compared, not only waited on'

    Write-Case 'the real gitleaks, where it is already cached on this machine'
    $cached = Join-Path (Get-GitleaksCacheDir -Version (Get-GitleaksPin).Version) $(if ($key -like 'windows-*') { 'gitleaks.exe' } else { 'gitleaks' })
    if (Test-Path -LiteralPath $cached) {
        $repo = New-FixtureRepo 'real'
        [void](Invoke-Git $repo @('checkout', '-q', '-b', 'feat/leak'))
        $fakeKey = 'AKIA' + 'QYLPMN5HHHFPZAM2'
        Add-FixtureCommit $repo 'cfg.txt' "aws_key = `"$fakeKey`"`n"
        $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateScript -RootOverride $repo -BinaryOverride $cached 2>&1 | ForEach-Object { "$_" })
        $text = $out -join "`n"
        Assert-True ($LASTEXITCODE -eq 1 -and $text -match 'aws-access-token') 'a planted AWS key is refused by the real scan'
        Assert-True ($text -notmatch $fakeKey) 'and the key is not printed'
        $repo = New-FixtureRepo 'real-attr'
        [void](Invoke-Git $repo @('checkout', '-q', '-b', 'feat/hide'))
        [System.IO.File]::WriteAllText((Join-Path $repo '.gitattributes'), "* -diff`n")
        Add-FixtureCommit $repo 'cfg.txt' "aws_key = `"$fakeKey`"`n"
        $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateScript -RootOverride $repo -BinaryOverride $cached 2>&1 | ForEach-Object { "$_" })
        Assert-True ($LASTEXITCODE -eq 1 -and ($out -join "`n") -match 'aws-access-token') 'a .gitattributes marking it -diff does not hide it (#5120)'
    } else {
        Write-Host "  [SKIP] gitleaks is not cached at $cached on this machine -- the real-binary case did not run" -ForegroundColor Yellow
    }
} finally {
    Remove-Item Env:\FAKE_GITLEAKS_ARGS, Env:\FAKE_GITLEAKS_EXIT, Env:\FAKE_GITLEAKS_REPORT -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $Work -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
Write-Host ("secret-scan: {0} passed, {1} failed" -f $script:pass, $script:fail)
if ($script:fail -gt 0) { exit 1 }
exit 0
