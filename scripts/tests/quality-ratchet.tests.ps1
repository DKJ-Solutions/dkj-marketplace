<#
.SYNOPSIS
    Tests for scripts/lib/quality-ratchet-lib.ps1 and scripts/lint/check-quality-ratchet.ps1 (issue #5115).

.DESCRIPTION
    Dependency-free: no Pester needed, only PowerShell. Exit 0 if everything passes, 1 on a failure.

        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/tests/quality-ratchet.tests.ps1

    A RATCHET FAILS IN TWO OPPOSITE DIRECTIONS, and this suite holds both, as always-on-budget.tests.ps1
    does for its own:
      1. TOO LOOSE -- a rise reads green. So: a file absent from the baseline counts as a rise, an
         unparseable line is an error rather than a skipped one, a command that measured nothing is an
         error rather than "everything fell to zero", a lower-only record never raises a ceiling, and a
         baseline raised by hand against the trunk fails unless it carries a new reason (#5125).
      2. TOO TIGHT -- a repo that declared nothing is refused, or an improvement fails. So: no seam is a
         [SKIP] with exit 0, and a fall passes.

    THIS FILE IS PURE ASCII, like the sources it tests.
#>
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot '..\lib\check-report-lib.ps1')
$RepoRoot = Resolve-RepoRootOrFail -From $PSScriptRoot -ScriptName 'quality-ratchet.tests.ps1'
$Script = Join-Path $RepoRoot 'scripts\lint\check-quality-ratchet.ps1'

. (Join-Path $RepoRoot 'scripts\lib\quality-ratchet-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\fixture-git-lib.ps1')

$script:pass = 0
$script:fail = 0
function Assert-Equal {
    # SCALARS ONLY -- '-eq' against an array filters it rather than comparing it.
    param($Expected, $Actual, [string]$Name)
    if ($Expected -eq $Actual) { $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Name`n         expected: '$Expected'`n         got:      '$Actual'" -ForegroundColor Red }
}
function Assert-True {
    param([bool]$Condition, [string]$Name)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Name" -ForegroundColor Red }
}
function Assert-Exit {
    # A WRONG EXIT CODE PRINTS WHAT THE GATE SAID (#5505): its [ERROR] line names the path that exited, and
    # without it a one-off CI failure leaves nothing to diagnose.
    param([int]$Expected, $Result, [string]$Name)
    Assert-Equal $Expected $Result.Exit $Name
    if ($Expected -ne $Result.Exit) {
        Write-Host '         output of the run:' -ForegroundColor Red
        foreach ($line in ([string]$Result.Out).TrimEnd() -split '\r?\n') { Write-Host "         | $line" }
    }
}

$tab = "`t"

# THE GATE'S OWN READS ASK AGAIN ON A LOST EXIT CODE (#5505). The loss is a rare race no fixture can force from
# outside the child process, so this pins the call: a plain Invoke-NativeCapture here would bring the flake back.
$gateTokens = $null; $gateErrors = $null
$gateAst = [System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path (Join-Path $PSScriptRoot '..\lint\check-quality-ratchet.ps1')).Path, [ref]$gateTokens, [ref]$gateErrors)
$gateCalls = @($gateAst.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() })
Assert-Equal 2 @($gateCalls | Where-Object { $_ -eq 'Invoke-NativeReadCapture' }).Count 'the count command and the git grep go through Invoke-NativeReadCapture (#5505)'
Assert-Equal 0 @($gateCalls | Where-Object { $_ -eq 'Invoke-NativeCapture' }).Count 'and the gate makes no capture that gives up on the first lost exit code'

Write-Host 'ConvertFrom-RatchetOutput' -ForegroundColor Cyan
$p = ConvertFrom-RatchetOutput -Lines @("a.liquid${tab}3", "./b\c.liquid${tab}2", '', "a.liquid${tab}1", "z.liquid${tab}0")
Assert-Equal 4 $p.Counts['a.liquid'] 'a path named twice is summed'
Assert-Equal 2 $p.Counts['b/c.liquid'] "backslashes become '/' and a leading './' is dropped"
Assert-True (-not $p.Counts.ContainsKey('z.liquid')) 'a zero count is kept out'
Assert-Equal 0 @($p.Bad).Count 'blank lines are not bad lines'
$p = ConvertFrom-RatchetOutput -Lines @('no tab here', "x${tab}-1", "${tab}5", "x${tab}1.5", "C:\repo\a.liquid${tab}1", "/abs/a.liquid${tab}1")
Assert-Equal 6 @($p.Bad).Count 'a line without a tab, a negative, a missing path, a fraction and two absolute paths are all bad'
$p = ConvertFrom-RatchetOutput -Lines @("A.liquid${tab}1", "a.liquid${tab}2")
Assert-Equal 2 $p.Counts.Count 'paths differing only in case stay two files (ordinal)'

Write-Host 'Compare-RatchetCounts' -ForegroundColor Cyan
$rows = @(Compare-RatchetCounts -Baseline @{ 'a' = 3; 'b' = 2; 'gone' = 1 } -Current @{ 'a' = 4; 'b' = 1; 'new' = 1 })
Assert-Equal 4 $rows.Count 'one row per changed file, none for unchanged'
Assert-Equal 'rise' ($rows | Where-Object Path -eq 'a').Kind 'above its baseline is a rise'
Assert-Equal 'rise' ($rows | Where-Object Path -eq 'new').Kind 'a file the baseline does not name is a rise (TOO LOOSE guard)'
Assert-Equal 'fall' ($rows | Where-Object Path -eq 'b').Kind 'below its baseline is a fall'
Assert-Equal 'fall' ($rows | Where-Object Path -eq 'gone').Kind 'a file at zero is a fall'
Assert-Equal 0 @(Compare-RatchetCounts -Baseline @{ 'a' = 1 } -Current @{ 'a' = 1 }).Count 'equal counts compare clean'

Write-Host 'Get-RatchetRecordCounts' -ForegroundColor Cyan
$rec = Get-RatchetRecordCounts -Baseline @{ 'a' = 3; 'b' = 2; 'gone' = 1 } -Current @{ 'a' = 4; 'b' = 1; 'new' = 1 }
Assert-Equal 3 $rec['a'] 'a lower-only record keeps the old ceiling of a file that rose'
Assert-Equal 1 $rec['b'] 'a lower-only record takes the new count of a file that fell'
Assert-True (-not $rec.ContainsKey('new')) 'a lower-only record never adds a file'
Assert-True (-not $rec.ContainsKey('gone')) 'a file at zero leaves the baseline'
$rec = Get-RatchetRecordCounts -Baseline @{ 'a' = 3 } -Current @{ 'a' = 4; 'new' = 1 } -Raise
Assert-Equal 4 $rec['a'] '-Raise takes the current count'
Assert-Equal 1 $rec['new'] '-Raise adds a new file'

Write-Host 'Format-RatchetBaseline / Read-RatchetBaseline' -ForegroundColor Cyan
$text = Format-RatchetBaseline -Name 'demo' -Counts @{ 'b.liquid' = 2; 'A.liquid' = 1; 'q"x.liquid' = 3; 'zero' = 0 }
Assert-True (-not $text.Contains("`r")) 'the baseline is written with LF line endings'
Assert-True ($text.IndexOf('"A.liquid"') -lt $text.IndexOf('"b.liquid"')) 'keys are sorted ordinally (upper case first)'
Assert-True (-not $text.Contains('zero')) 'a zero count is not written'
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("quality-ratchet-tests-" + [guid]::NewGuid().ToString('n'))
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    $f = Join-Path $tmp 'b.json'
    [System.IO.File]::WriteAllText($f, $text)
    $b = Read-RatchetBaseline -Path $f
    Assert-Equal '' $b.Unreadable 'a written baseline reads back'
    Assert-Equal 3 $b.Counts['q"x.liquid'] 'a quote in a path survives the round trip'
    Assert-True ($null -eq (Read-RatchetBaseline -Path (Join-Path $tmp 'absent.json'))) 'a missing baseline reads as $null'
    [System.IO.File]::WriteAllText($f, '{ "schema": 2, "files": {} }')
    Assert-True ([bool](Read-RatchetBaseline -Path $f).Unreadable) 'a newer schema is unreadable, not empty'
    [System.IO.File]::WriteAllText($f, 'not json')
    Assert-True ([bool](Read-RatchetBaseline -Path $f).Unreadable) 'bad JSON is unreadable, not empty'
    foreach ($case in @(
        @{ Text = ''; Why = 'an empty file' },
        @{ Text = 'null'; Why = 'a literal null' },
        @{ Text = '[1]'; Why = 'a JSON array' },
        @{ Text = '{ "schema": "x" }'; Why = 'a schema that is not a number' },
        @{ Text = '{ "schema": 1, "files": [] }'; Why = "a 'files' array" }
    )) {
        [System.IO.File]::WriteAllText($f, $case.Text)
        $got = $null
        try { $got = Read-RatchetBaseline -Path $f } catch { $got = $null }
        Assert-True ($null -ne $got -and [bool]$got.Unreadable) "$($case.Why) is unreadable, never a throw"
    }
    [System.IO.File]::WriteAllText($f, $text)
    Assert-True ([bool](Read-RatchetBaseline -Path $f -Check 'other').Unreadable) "a baseline written for another check is unreadable"
    Write-Host 'raised / Get-RatchetCeilingVerdict (#5125)' -ForegroundColor Cyan
    Assert-Equal '' (Read-RatchetBaseline -Path $f).Raised 'a baseline with no raise reads Raised as empty'
    $raisedText = Format-RatchetBaseline -Name 'demo' -Counts @{ 'a' = 2 } -Raised 'vendored "x"'
    Assert-Equal 'vendored "x"' (ConvertFrom-RatchetBaselineText -Text $raisedText).Raised 'a raise reason survives the round trip'
    Assert-Equal '' (ConvertFrom-RatchetBaselineText -Text ([string][char]0xFEFF + $raisedText)).Unreadable 'a BOM in front of the text is not a reason to stop reading'
    Assert-True ($raisedText.IndexOf('"raised"') -lt $raisedText.IndexOf('"files"')) 'the reason is written between check and files'
    Assert-True ([bool](ConvertFrom-RatchetBaselineText -Text '{ "schema": 1, "raised": 3, "files": {} }').Unreadable) "a 'raised' that is not a string is unreadable"
    $mk = { param($counts, $why) [pscustomobject]@{ Counts = $counts; Unreadable = ''; Raised = $why } }
    Assert-Equal 'adopted' (Get-RatchetCeilingVerdict -Trunk $null -Working (& $mk @{ 'a' = 9 } '')).Kind 'no trunk baseline: an adoption, not a raise'
    Assert-Equal 'held' (Get-RatchetCeilingVerdict -Trunk (& $mk @{ 'a' = 3 } '') -Working (& $mk @{ 'a' = 2 } '')).Kind 'a lowered ceiling is held'
    $v = Get-RatchetCeilingVerdict -Trunk (& $mk @{ 'a' = 3 } '') -Working (& $mk @{ 'a' = 3; 'b' = 1 } '')
    Assert-Equal 'unrecorded' $v.Kind 'a file added to the baseline by hand is an unrecorded raise (TOO LOOSE guard)'
    Assert-Equal 'unrecorded' (Get-RatchetCeilingVerdict -Trunk (& $mk @{ 'a' = 3 } 'old') -Working (& $mk @{ 'a' = 4 } 'old')).Kind "a raise that reuses the trunk's reason is unrecorded"
    $v = Get-RatchetCeilingVerdict -Trunk (& $mk @{ 'a' = 3 } 'old') -Working (& $mk @{ 'a' = 4 } 'new')
    Assert-Equal 'raised' $v.Kind 'a raise with a new reason passes'
    Assert-Equal 'new' $v.Reason 'and carries that reason'

    Write-Host 'Find-RatchetTrunkCounterpart / Get-RatchetMovedVerdict / Get-RatchetUnclaimedVerdict (#5129)' -ForegroundColor Cyan
    Assert-Equal 'demo' (ConvertFrom-RatchetBaselineText -Text $raisedText).Check 'the parsed baseline carries its check name'
    $tf = { param($path, $check, $why) [pscustomobject]@{ Path = $path; Baseline = [pscustomobject]@{ Counts = @{ 'a' = 1 }; Unreadable = ''; Raised = $why; Check = $check } } }
    $trunkSet = @((& $tf 'q/old.json' 'demo' ''), (& $tf 'q/keep.json' 'keep' ''))
    $decl = { param([string[]]$pairs) @(foreach ($pr in $pairs) { $n, $b = $pr -split '=', 2; [pscustomobject]@{ Name = $n; Baseline = $b } }) }
    $c = Find-RatchetTrunkCounterpart -Name 'demo' -TrunkFiles $trunkSet -Declared (& $decl @('demo=q/new.json', 'keep=q/keep.json'))
    Assert-Equal 'moved' $c.Kind 'a trunk baseline with the same name is where the baseline moved from'
    Assert-Equal 'q/old.json' (@($c.Sources)[0].Path) 'and its path is returned'
    $c = Find-RatchetTrunkCounterpart -Name 'demo' -TrunkFiles $trunkSet -Declared (& $decl @('demo=q/new.json', 'decoy=q/old.json', 'keep=q/keep.json'))
    Assert-Equal 'moved' $c.Kind 'a decoy ratchet declared on the old path does not turn the move into an adoption (security review, #5129)'
    $c = Find-RatchetTrunkCounterpart -Name 'fresh' -TrunkFiles $trunkSet -Declared (& $decl @('fresh=q/new.json', 'keep=q/keep.json'))
    Assert-Equal 'unclaimed' $c.Kind 'an orphan under another name leaves the new baseline unclaimed'
    Assert-Equal 'q/old.json' (@($c.Orphans)[0].Path) 'and names that orphan'
    $c = Find-RatchetTrunkCounterpart -Name 'fresh' -TrunkFiles $trunkSet -Declared (& $decl @('fresh=q/new.json', 'decoy=q/old.json', 'keep=q/keep.json'))
    Assert-Equal 'unclaimed' $c.Kind 'a path declared under another name does not claim a trunk baseline'
    $c = Find-RatchetTrunkCounterpart -Name 'fresh' -TrunkFiles $trunkSet -Declared (& $decl @('fresh=q/new.json', 'demo=q/old.json', 'keep=q/keep.json'))
    Assert-Equal 'adopted' $c.Kind 'with every trunk baseline still read under its own name, a new one is an adoption'
    Assert-Equal 'adopted' (Find-RatchetTrunkCounterpart -Name 'fresh' -TrunkFiles @() -Declared (& $decl @('fresh=q/new.json'))).Kind 'no trunk baselines at all: an adoption'
    $c = Find-RatchetTrunkCounterpart -Name 'fresh' -TrunkFiles $trunkSet -Declared (& $decl @('fresh=q/fresh.json', 'demo=q/new.json', 'keep=q/keep.json'))
    Assert-Equal 'adopted' $c.Kind 'a new check beside a MOVED one is a plain adoption: the moved file is its own source, no orphan (code review, #5129)'
    $two = @((& $tf 'q/a.json' 'demo' ''), (& $tf 'q/b.json' 'demo' ''))
    $two[1].Baseline.Counts = @{ 'a' = 5 }
    Assert-Equal 'unrecorded' (Get-RatchetMovedVerdict -Working (& $mk @{ 'a' = 3 } '') -Sources $two).Kind 'two same-name sources: the strictest one judges'
    Assert-Equal 'held' (Get-RatchetMovedVerdict -Working (& $mk @{ 'a' = 1 } '') -Sources $two).Kind 'and a ceiling under both is held'
    $orph = @(& $tf 'q/old.json' 'demo' 'old why')
    Assert-Equal 'unclaimed' (Get-RatchetUnclaimedVerdict -Working (& $mk @{ 'a' = 1 } '') -Orphans $orph).Kind 'no reason: unclaimed'
    Assert-Equal 'unclaimed' (Get-RatchetUnclaimedVerdict -Working (& $mk @{ 'a' = 1 } 'old why') -Orphans $orph).Kind "the orphan's own reason: unclaimed"
    Assert-Equal 'raised' (Get-RatchetUnclaimedVerdict -Working (& $mk @{ 'a' = 1 } 'split') -Orphans $orph).Kind 'a new reason passes'

    Write-Host 'tombstone / Get-RatchetDroppedVerdict (#5131)' -ForegroundColor Cyan
    $tomb = Format-RatchetBaseline -Name 'demo' -Counts @{ 'a' = 1 } -Dropped 'check retired'
    Assert-Equal 'check retired' (ConvertFrom-RatchetBaselineText -Text $tomb).Dropped 'a drop reason survives the round trip'
    Assert-Equal '' (ConvertFrom-RatchetBaselineText -Text $raisedText).Dropped 'a baseline with no drop reads Dropped as empty'
    Assert-True ($tomb.IndexOf('"check"') -lt $tomb.IndexOf('"dropped"') -and $tomb.IndexOf('"dropped"') -lt $tomb.IndexOf('"files"')) 'the reason is written between check and files'
    Assert-True ([bool](ConvertFrom-RatchetBaselineText -Text '{ "schema": 1, "dropped": 3, "files": {} }').Unreadable) "a 'dropped' that is not a string is unreadable"
    $dOrph = & $tf 'q/old.json' 'demo' 'old why'
    Assert-Equal 'unrecorded' (Get-RatchetDroppedVerdict -Orphan $dOrph -WorkingText $null).Kind 'no file on the branch: unrecorded (TOO LOOSE guard)'
    Assert-Equal 'unrecorded' (Get-RatchetDroppedVerdict -Orphan $dOrph -WorkingText (Format-RatchetBaseline -Name 'demo' -Counts @{ 'a' = 1 })).Kind 'a file with no drop reason: unrecorded'
    Assert-Equal 'unrecorded' (Get-RatchetDroppedVerdict -Orphan $dOrph -WorkingText 'not json').Kind 'an unreadable file: unrecorded'
    Assert-Equal 'unrecorded' (Get-RatchetDroppedVerdict -Orphan $dOrph -WorkingText (Format-RatchetBaseline -Name 'other' -Counts @{ 'a' = 1 } -Dropped 'x')).Kind 'a tombstone for another check: unrecorded'
    Assert-Equal 'unrecorded' (Get-RatchetDroppedVerdict -Orphan $dOrph -WorkingText (Format-RatchetBaseline -Name 'demo' -Counts @{ 'a' = 1 } -Dropped 'old why')).Kind "a drop that reuses the trunk's raised reason: unrecorded"
    $v = Get-RatchetDroppedVerdict -Orphan $dOrph -WorkingText $tomb
    Assert-Equal 'dropped' $v.Kind 'a tombstone with a new reason passes'
    Assert-Equal 'check retired' $v.Reason 'and carries that reason'
    $retired = & $tf 'q/old.json' 'demo' ''
    $retired.Baseline | Add-Member -NotePropertyName Dropped -NotePropertyValue 'gone'
    Assert-Equal 'retired' (Get-RatchetDroppedVerdict -Orphan $retired -WorkingText $null).Kind 'a trunk tombstone is retired, the file deleted on the branch'
    Assert-Equal 'retired' (Get-RatchetDroppedVerdict -Orphan $retired -WorkingText $tomb).Kind 'and kept on the branch alike'
    Assert-Equal 1 @(Get-RatchetOrphans -TrunkFiles $trunkSet -Declared (& $decl @('demo=q/old.json'))).Count 'Get-RatchetOrphans names the baseline no ratchet carries'

    Write-Host 'Get-QualityRatchetSpecs' -ForegroundColor Cyan
    $s = Get-QualityRatchetSpecs
    Assert-Equal 0 @($s.Specs).Count 'no seam: no specs'
    Assert-Equal 0 @($s.Errors).Count 'no seam: no errors'
    function Get-QualityRatchets { @(
        @{ Name = 'ok'; Command = 'x'; Baseline = 'q/ok.json' },
        @{ Name = 'bad name!'; Command = 'x'; Baseline = 'q.json' },
        @{ Name = 'ok'; Command = 'x'; Baseline = 'q2.json' },
        @{ Name = 'out'; Command = 'x'; Baseline = '../out.json' },
        @{ Name = 'nocmd'; Command = ''; Baseline = 'q3.json' },
        @{ Name = 'shared'; Command = 'x'; Baseline = 'q/ok.json' },
        @{ Name = 'codes'; Command = 'x'; Baseline = 'q4.json'; ExitCodes = @('one') }
    ) }
    $s = Get-QualityRatchetSpecs
    Assert-Equal 1 @($s.Specs).Count 'only the valid entry becomes a spec'
    Assert-Equal 6 @($s.Errors).Count 'a bad name, a duplicate, a path outside the repo, a missing command, a shared baseline and bad ExitCodes are each an error'
    Assert-Equal '0' (@($s.Specs)[0].ExitCodes -join ',') 'ExitCodes defaults to 0 alone'
    Remove-Item Function:\Get-QualityRatchets

    Write-Host 'check-quality-ratchet.ps1 end to end' -ForegroundColor Cyan
    $fx = Join-Path $tmp 'repo'
    New-Item -ItemType Directory -Path (Join-Path $fx 'scripts') -Force | Out-Null
    $counts = Join-Path $fx 'counts.txt'
    # THE CHILD SEES NO CI FLAG unless a test sets one: under CI a fixture with no trunk fails closed (#5125),
    # and this suite itself runs in CI.
    $savedCi = $env:CI
    $env:CI = $null
    $run = {
        param([string[]]$Extra = @())
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Script -RootOverride $fx @Extra 2>&1 | Out-String
        return [pscustomobject]@{ Exit = $LASTEXITCODE; Out = $out }
    }

    $r = & $run
    Assert-Exit 0 $r 'no repo-config at all: exit 0 (TOO TIGHT guard)'
    Assert-True ($r.Out -match '\[SKIP\]') 'no repo-config at all: says [SKIP]'

    [System.IO.File]::WriteAllText((Join-Path $fx 'scripts\repo-config.ps1'),
        "function Get-QualityRatchets { @( @{ Name = 'demo'; Command = 'Get-Content counts.txt'; Baseline = '.dkj/quality/demo.json' } ) }`n")
    [System.IO.File]::WriteAllText($counts, "a.liquid${tab}3`nb.liquid${tab}2`n")
    $r = & $run
    Assert-Exit 1 $r 'a declared ratchet with no baseline fails'
    $r = & $run @('-Record')
    Assert-Exit 0 $r '-Record creates the missing baseline'
    Assert-True (Test-Path -LiteralPath (Join-Path $fx '.dkj\quality\demo.json')) 'the baseline file exists, its folder created'
    $r = & $run
    Assert-Exit 0 $r 'unchanged counts pass'
    Assert-True ($r.Out -match '\[NOTE\]') 'no trunk outside CI: a [NOTE], and the counts are still judged'
    $env:CI = 'true'
    $r = & $run
    $env:CI = $null
    Assert-Exit 1 $r 'no trunk in CI fails closed (security review, #5125)'

    [System.IO.File]::WriteAllText($counts, "a.liquid${tab}3`nb.liquid${tab}1`n")
    $r = & $run
    Assert-Exit 0 $r 'a fall passes (TOO TIGHT guard)'
    Assert-True ($r.Out -match '-Record') 'a fall invites a record'

    [System.IO.File]::WriteAllText($counts, "a.liquid${tab}3`nb.liquid${tab}2`nc.liquid${tab}1`n")
    $r = & $run
    Assert-Exit 1 $r 'a rise fails, a new file included'
    Assert-True ($r.Out -match 'c\.liquid') 'the new file is named'
    $r = & $run @('-Record')
    Assert-Exit 1 $r 'a lower-only record over a rise still fails'
    $r = & $run @('-Raise')
    Assert-Exit 1 $r '-Raise without -Reason is refused'
    $r = & $run @('-Raise', '-Reason', 'vendored files')
    Assert-Exit 0 $r '-Raise -Reason writes the current counts'
    $r = & $run
    Assert-Exit 0 $r 'after a raise the same counts pass'

    [System.IO.File]::WriteAllText($counts, "garbage`n")
    $r = & $run
    Assert-Exit 1 $r 'an unparseable line fails rather than being skipped (TOO LOOSE guard)'

    [System.IO.File]::WriteAllText((Join-Path $fx 'scripts\repo-config.ps1'),
        "function Get-QualityRatchets { @( @{ Name = 'demo'; Command = 'exit 3'; Baseline = '.dkj/quality/demo.json' } ) }`n")
    $r = & $run
    Assert-Exit 1 $r 'a command that printed nothing and exited non-zero fails, never reads as all zero'

    [System.IO.File]::WriteAllText((Join-Path $fx 'scripts\repo-config.ps1'),
        "function Get-QualityRatchets { @( @{ Name = 'demo'; Command = ('Get-Content counts.txt' + [char]10 + 'exit 1'); Baseline = '.dkj/quality/demo.json' } ) }`n")
    [System.IO.File]::WriteAllText($counts, "a.liquid${tab}1`n")
    $r = & $run
    Assert-Exit 1 $r 'counts followed by an exit outside ExitCodes fail: a counter that died halfway is not a fall (TOO LOOSE guard)'
    $r = & $run @('-Record')
    Assert-Exit 1 $r '-Record refuses that run too, so a partial run is never written down'
    Assert-Equal 3 (Read-RatchetBaseline -Path (Join-Path $fx '.dkj\quality\demo.json')).Counts['a.liquid'] 'the baseline kept its ceiling'

    [System.IO.File]::WriteAllText((Join-Path $fx 'scripts\repo-config.ps1'),
        "function Get-QualityRatchets { @( @{ Name = 'demo'; Command = ('Get-Content counts.txt' + [char]10 + 'exit 1'); Baseline = '.dkj/quality/demo.json'; ExitCodes = @(0, 1) } ) }`n")
    $r = & $run
    Assert-Exit 0 $r 'a tool that exits 1 BECAUSE it found something passes once ExitCodes names 1'

    [System.IO.File]::WriteAllText((Join-Path $fx 'scripts\repo-config.ps1'), "function Get-QualityRatchets { @() }`n")
    $r = & $run
    Assert-Exit 0 $r 'an empty seam is a skip'
    Write-Host 'check-quality-ratchet.ps1 against the trunk (#5125)' -ForegroundColor Cyan
    $demo = Join-Path $fx '.dkj\quality\demo.json'
    [System.IO.File]::WriteAllText((Join-Path $fx 'scripts\repo-config.ps1'),
        "function Get-QualityRatchets { @( @{ Name = 'demo'; Command = 'Get-Content counts.txt'; Baseline = '.dkj/quality/demo.json' } ) }`n")
    [System.IO.File]::WriteAllText($counts, "a.liquid${tab}3`n")
    [System.IO.File]::WriteAllText($demo, (Format-RatchetBaseline -Name 'demo' -Counts @{ 'a.liquid' = 3 }))
    Invoke-FixtureGitIn $fx init -q -b main
    Invoke-FixtureGitIn $fx config user.email 'tests@example.invalid'
    Invoke-FixtureGitIn $fx config user.name 'tests'
    Invoke-FixtureGitIn $fx config commit.gpgsign false
    Invoke-FixtureGitIn $fx add -A
    Invoke-FixtureGitIn $fx commit -q -m 'trunk'
    Invoke-FixtureGitIn $fx checkout -q -b feat/x
    $r = & $run
    Assert-Exit 0 $r 'a baseline equal to the trunk passes'
    Assert-True ($r.Out -notmatch '\[NOTE\]') 'with a trunk to compare, no [NOTE] is printed'

    [System.IO.File]::WriteAllText($demo, (Format-RatchetBaseline -Name 'demo' -Counts @{ 'a.liquid' = 5 }))
    $r = & $run
    Assert-Exit 1 $r 'a ceiling raised by hand fails, though no count rose (the #5125 hole)'
    Assert-True ($r.Out -match 'higher than on the trunk') 'and says the ceiling is higher than on the trunk'

    [System.IO.File]::WriteAllText($counts, "a.liquid${tab}4`n")
    $r = & $run @('-Raise', '-Reason', 'vendored files')
    Assert-Exit 0 $r '-Raise -Reason writes the baseline'
    Assert-Equal 'vendored files' (Read-RatchetBaseline -Path $demo).Raised 'the reason is in the baseline'
    $r = & $run
    Assert-Exit 0 $r 'a raise that wrote its reason passes'
    Assert-True ($r.Out -match 'raised against the trunk, with the reason: vendored files') 'and the gate prints the reason'
    [System.IO.File]::WriteAllText($counts, "a.liquid${tab}3`n")
    $r = & $run @('-Record')
    Assert-Equal 'vendored files' (Read-RatchetBaseline -Path $demo).Raised 'a lower-only record keeps the reason'

    Invoke-FixtureGitIn $fx add -A
    Invoke-FixtureGitIn $fx commit -q -m 'raise'
    Invoke-FixtureGitIn $fx checkout -q main
    Invoke-FixtureGitIn $fx merge -q --ff-only feat/x
    Invoke-FixtureGitIn $fx checkout -q -b feat/y
    [System.IO.File]::WriteAllText($demo, (Format-RatchetBaseline -Name 'demo' -Counts @{ 'a.liquid' = 9 } -Raised 'vendored files'))
    $r = & $run
    Assert-Exit 1 $r "a later hand edit that keeps the trunk's reason fails"
    [System.IO.File]::WriteAllText($demo, (Format-RatchetBaseline -Name 'renamed' -Counts @{ 'a.liquid' = 9 }))
    [System.IO.File]::WriteAllText((Join-Path $fx 'scripts\repo-config.ps1'),
        "function Get-QualityRatchets { @( @{ Name = 'renamed'; Command = 'Get-Content counts.txt'; Baseline = '.dkj/quality/demo.json' } ) }`n")
    $r = & $run
    Assert-Exit 1 $r 'renaming the check does not get a hand raise past the trunk (security review, #5125)'

    Write-Host 'check-quality-ratchet.ps1: a moved baseline (#5129)' -ForegroundColor Cyan
    # The trunk here: check 'demo' at .dkj/quality/demo.json, a.liquid = 3, raised 'vendored files'.
    Invoke-FixtureGitIn $fx checkout -q -- .
    $moved = Join-Path $fx '.dkj\quality\moved.json'
    $cfg = Join-Path $fx 'scripts\repo-config.ps1'
    $setCfg = { param([string]$Body) [System.IO.File]::WriteAllText($cfg, "function Get-QualityRatchets { @( $Body ) }`n") }
    & $setCfg "@{ Name = 'demo'; Command = 'Get-Content counts.txt'; Baseline = '.dkj/quality/moved.json' }"
    Remove-Item -LiteralPath $demo
    [System.IO.File]::WriteAllText($moved, (Format-RatchetBaseline -Name 'demo' -Counts @{ 'a.liquid' = 9 } -Raised 'vendored files'))
    $r = & $run
    Assert-Exit 1 $r 'a moved path with a hand-raised ceiling fails: not an adoption (the #5129 hole)'
    Assert-True ($r.Out -match 'moved from \.dkj/quality/demo\.json') 'and names the trunk file it moved from'
    [System.IO.File]::WriteAllText($moved, (Format-RatchetBaseline -Name 'demo' -Counts @{ 'a.liquid' = 3 } -Raised 'vendored files'))
    $r = & $run
    Assert-Exit 0 $r 'a moved path with the same ceilings passes (TOO TIGHT guard)'
    Invoke-FixtureGitIn $fx checkout -q -- .dkj/quality/demo.json
    [System.IO.File]::WriteAllText($moved, (Format-RatchetBaseline -Name 'demo' -Counts @{ 'a.liquid' = 9 } -Raised 'vendored files'))
    $r = & $run
    Assert-Exit 1 $r 'keeping the old file beside the new path does not help: nothing reads it any more'
    & $setCfg "@{ Name = 'demo'; Command = 'Get-Content counts.txt'; Baseline = '.dkj/quality/moved.json' }, @{ Name = 'decoy'; Command = 'Write-Output x'; Baseline = '.dkj/quality/demo.json' }"
    [System.IO.File]::WriteAllText($demo, (Format-RatchetBaseline -Name 'decoy' -Counts @{}))
    $r = & $run
    Assert-Exit 1 $r 'a decoy ratchet on the old path does not get the hand raise past the gate (security review, #5129)'
    Assert-True ($r.Out -match 'moved from \.dkj/quality/demo\.json') 'the move is still seen through the decoy'
    Invoke-FixtureGitIn $fx checkout -q -- .dkj/quality/demo.json
    & $setCfg "@{ Name = 'demo'; Command = 'Get-Content counts.txt'; Baseline = '.dkj/quality/moved.json' }"

    & $setCfg "@{ Name = 'other'; Command = 'Get-Content counts.txt'; Baseline = '.dkj/quality/moved.json' }"
    [System.IO.File]::WriteAllText($moved, (Format-RatchetBaseline -Name 'other' -Counts @{ 'a.liquid' = 9 }))
    $r = & $run
    Assert-Exit 1 $r 'moved AND renamed with no reason fails: it cannot be told from a new check'
    Assert-True ($r.Out -match "check 'demo'") 'and names the orphaned trunk baseline'
    [System.IO.File]::WriteAllText($moved, (Format-RatchetBaseline -Name 'other' -Counts @{ 'a.liquid' = 9 } -Raised 'vendored files'))
    $r = & $run
    Assert-Exit 1 $r "reusing the orphan's reason is no reason"
    $r = & $run @('-Raise', '-Reason', 'split the theme check')
    $r = & $run
    Assert-Exit 0 $r 'moved and renamed passes with a new reason'

    & $setCfg "@{ Name = 'demo'; Command = 'Get-Content counts.txt'; Baseline = '.dkj/quality/demo.json' }, @{ Name = 'second'; Command = 'Get-Content counts.txt'; Baseline = '.dkj/quality/moved.json' }"
    [System.IO.File]::WriteAllText($moved, (Format-RatchetBaseline -Name 'second' -Counts @{ 'a.liquid' = 3 }))
    $r = & $run
    Assert-Exit 0 $r 'a new check beside an unchanged one is a plain adoption (TOO TIGHT guard)'
    $r = & $run @('-Check', 'second')
    Assert-Exit 0 $r '-Check still counts the paths of the ratchets it skips, so demo.json is no orphan'

    Write-Host 'check-quality-ratchet.ps1: a dropped ratchet (#5131)' -ForegroundColor Cyan
    $fx = Join-Path $tmp 'repo-drop'
    New-Item -ItemType Directory -Path (Join-Path $fx 'scripts') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $fx 'q') -Force | Out-Null
    $counts = Join-Path $fx 'counts.txt'
    $cfg = Join-Path $fx 'scripts\repo-config.ps1'
    $demoSpec = "@{ Name = 'demo'; Command = 'Get-Content counts.txt'; Baseline = 'q/demo.json' }"
    $keepSpec = "@{ Name = 'keep'; Command = 'Get-Content counts.txt'; Baseline = 'q/keep.json' }"
    $setCfg = { param([string]$Body) [System.IO.File]::WriteAllText($cfg, "function Get-QualityRatchets { @( $Body ) }`n") }
    $demoF = Join-Path $fx 'q\demo.json'
    $keepF = Join-Path $fx 'q\keep.json'
    [System.IO.File]::WriteAllText($counts, "a.liquid${tab}3`n")
    & $setCfg "$demoSpec, $keepSpec"
    [System.IO.File]::WriteAllText($demoF, (Format-RatchetBaseline -Name 'demo' -Counts @{ 'a.liquid' = 3 }))
    [System.IO.File]::WriteAllText($keepF, (Format-RatchetBaseline -Name 'keep' -Counts @{ 'a.liquid' = 3 }))
    Invoke-FixtureGitIn $fx init -q -b main
    Invoke-FixtureGitIn $fx config user.email 'tests@example.invalid'
    Invoke-FixtureGitIn $fx config user.name 'tests'
    Invoke-FixtureGitIn $fx config commit.gpgsign false
    Invoke-FixtureGitIn $fx add -A
    Invoke-FixtureGitIn $fx commit -q -m 'trunk'
    Invoke-FixtureGitIn $fx checkout -q -b feat/d
    $r = & $run
    Assert-Exit 0 $r 'two ratchets matching the trunk pass'

    & $setCfg $keepSpec
    Remove-Item -LiteralPath $demoF
    $r = & $run
    Assert-Exit 1 $r 'a ratchet removed from the seam with its baseline deleted fails (the #5131 hole)'
    Assert-True ($r.Out -match 'q/demo\.json' -and $r.Out -match "check 'demo'") 'and names the baseline and the check'
    $r = & $run @('-Drop')
    Assert-Exit 1 $r '-Drop without -Reason is refused'
    $r = & $run @('-Drop', '-Reason', 'x', '-Record')
    Assert-Exit 1 $r '-Drop cannot be combined with -Record'
    $r = & $run @('-Drop', '-Reason', 'x', '-Raise')
    Assert-Exit 1 $r '-Drop cannot be combined with -Raise'
    Assert-True (-not (Test-Path -LiteralPath $demoF)) 'a refused -Drop writes nothing'
    $r = & $run @('-Drop', '-Reason', 'demo is superseded by keep')
    Assert-Exit 0 $r '-Drop -Reason succeeds'
    Assert-Equal 'demo is superseded by keep' (Read-RatchetBaseline -Path $demoF).Dropped 'the tombstone carries the reason'
    Assert-Equal 3 (Read-RatchetBaseline -Path $demoF).Counts['a.liquid'] 'and the trunk counts'
    Assert-True (-not (Test-Path -LiteralPath $keepF) -or (Read-RatchetBaseline -Path $keepF).Dropped -eq '') 'a declared ratchet is no orphan and is not dropped'
    $r = & $run
    Assert-Exit 0 $r 'after -Drop the bare run passes'
    Assert-True ($r.Out -match 'demo is superseded by keep') 'and prints the reason'

    & $setCfg "$demoSpec, $keepSpec"
    $r = & $run
    Assert-Exit 1 $r 'a declared ratchet whose baseline is a tombstone fails: a live ratchet cannot be one'
    & $setCfg $keepSpec

    & $setCfg ''
    Remove-Item -LiteralPath $keepF
    $r = & $run
    Assert-Exit 1 $r 'the LAST ratchet removed fails instead of [SKIP]'
    Assert-True ($r.Out -notmatch '\[SKIP\]') 'and does not say [SKIP]'
    $r = & $run @('-Drop', '-Reason', 'no counted check is left')
    Assert-Exit 0 $r '-Drop works with no ratchet declared'
    Assert-Equal 'demo is superseded by keep' (Read-RatchetBaseline -Path $demoF).Dropped 'a tombstone this branch already wrote keeps its own reason'
    Assert-Equal 'no counted check is left' (Read-RatchetBaseline -Path $keepF).Dropped 'and the other orphan takes the new one'
    $r = & $run
    Assert-Exit 0 $r 'with every orphan tombstoned the bare run passes with no ratchet declared'
    Assert-True ($r.Out -notmatch '\[SKIP\]') 'by judging the orphans, not by skipping'

    Invoke-FixtureGitIn $fx add -A
    Invoke-FixtureGitIn $fx commit -q -m 'drop'
    Invoke-FixtureGitIn $fx checkout -q main
    Invoke-FixtureGitIn $fx merge -q --ff-only feat/d
    Invoke-FixtureGitIn $fx checkout -q -b feat/e
    Remove-Item -LiteralPath $demoF, $keepF
    $r = & $run
    Assert-Exit 0 $r 'tombstones already on the trunk may be deleted on the branch (TOO TIGHT guard)'
    Assert-True ($r.Out -match '\[SKIP\]') 'and with nothing to judge, no ratchet declared is a [SKIP]'
    $r = & $run @('-Drop', '-Reason', 'z')
    Assert-Exit 0 $r '-Drop with nothing orphaned writes nothing and succeeds'
    Assert-True (-not (Test-Path -LiteralPath $demoF)) 'a retired tombstone is not rewritten'
} finally {
    $env:CI = $savedCi
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

# A BROKEN FIXTURE FAILS THE RUN (issue #1635): the trunk asserts read a repo git had to build.
$fixtureBroken = Write-FixtureGitSummary -Subject 'check-quality-ratchet.ps1'
Write-Host ''
Write-Host "quality-ratchet: $($script:pass) passed, $($script:fail) failed" -ForegroundColor $(if ($script:fail) { 'Red' } else { 'Green' })
if ($script:fail -gt 0) { exit 1 }
if ($fixtureBroken) { exit 1 }
exit 0
