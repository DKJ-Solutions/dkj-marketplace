<#
.SYNOPSIS
    Tests for plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/scripts/task/move-scripts-pin.ps1 (#4829)
    and the pin rules it shares with closed-message-sessioncheck (scripts/lib/scripts-pin-rules.ps1).

.DESCRIPTION
    What is pinned: the pin line moves and nothing else does, line endings included; a workflow that
    differs beyond its pin is left alone unless -TakeTemplate; -DryRun writes nothing; a run that cannot
    read the tag's commit writes nothing. Every case passes -Commit, so nothing here reaches the network.

    Pure ASCII (repo convention for .ps1).
#>
$ErrorActionPreference = 'Continue'

$RepoRoot  = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Bwj       = Join-Path $RepoRoot 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj'
$Script    = Join-Path $Bwj 'scripts\task\move-scripts-pin.ps1'
$Templates = Join-Path $Bwj 'templates'
$Fixture   = Join-Path ([System.IO.Path]::GetTempPath()) "move-scripts-pin-$PID-$([guid]::NewGuid().ToString('n'))"
$OldSha    = '4d137461f8f7e9e20b4af0cc9f44c60071c8578e'
$NewSha    = 'abcdefabcdefabcdefabcdefabcdefabcdefabcd'

. (Join-Path $Bwj 'scripts\lib\scripts-pin-rules.ps1')

$script:pass = 0
$script:fail = 0

function Assert-True {
    param([bool]$Condition, [string]$Name)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green }
    else            { $script:fail++; Write-Host "  [FAIL] $Name" -ForegroundColor Red }
}

function New-Repo {
    <# A repo with the named workflows placed at the old pin, as adopt step 1 places them. #>
    param([string]$Label, [string[]]$Names = @('asana-closed-message', 'asana-prio-label'), [switch]$Crlf, [string]$Extra = '')
    $root = Join-Path $Fixture $Label
    New-Item -ItemType Directory -Force -Path (Join-Path $root '.github\workflows') | Out-Null
    foreach ($n in $Names) {
        $text = ([System.IO.File]::ReadAllText((Join-Path $Templates "$n.yml")) -replace "`r`n", "`n").Replace('@@SCRIPTS_REF@@', "$OldSha # v7.3.0")
        if ($Extra -and $n -eq 'asana-closed-message') { $text += $Extra }
        if ($Crlf) { $text = $text -replace "`n", "`r`n" }
        [System.IO.File]::WriteAllText((Join-Path $root ".github\workflows\$n.yml"), $text)
    }
    return $root
}

function Invoke-Move {
    param([string]$Root, [string[]]$Extra = @())
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script, '-RepoRoot', $Root,
        '-TemplateRootOverride', $Templates, '-Version', '8.5.0', '-Commit', $NewSha) + $Extra
    $out = & powershell @a 2>&1 | ForEach-Object { "$_" }
    return [pscustomobject]@{ Text = ($out -join "`n"); Code = $LASTEXITCODE }
}

function Read-Workflow { param([string]$Root, [string]$Name) [System.IO.File]::ReadAllText((Join-Path $Root ".github\workflows\$Name.yml")) }

try {
    # THE RULES: which release a pin names.
    Assert-True ((Get-ScriptsPinVersion -Text "      ref: $OldSha # v7.3.0`n") -eq [version]'7.3.0') 'a SHA pin with its tag comment names that release'
    Assert-True ((Get-ScriptsPinVersion -Text "      ref: v8.1.0`r`n") -eq [version]'8.1.0') 'a bare tag pin names its release, CRLF too'
    Assert-True ($null -eq (Get-ScriptsPinVersion -Text "      ref: main`n")) "'main' names no release"
    Assert-True ($null -eq (Get-ScriptsPinVersion -Text "      ref: $OldSha # ahead of v8.0.0; move on`n")) 'a note that only mentions a release names none'
    Assert-True ($null -eq (Get-ScriptsPinVersion -Text "      ref: $OldSha # v7.3.0`n      ref: $OldSha # v7.2.0`n")) 'two pins naming different releases name none'
    Assert-True ($null -eq (Get-ScriptsPinVersion -Text "      ref: some-branch`n")) 'a ref that is no pin names none'

    # THE MEASURED CASE: an exact copy at v7.3.0 moves to v8.5.0, the pin line and nothing else.
    $plain = New-Repo -Label 'plain'
    $before = Read-Workflow $plain 'asana-closed-message'
    $r = Invoke-Move -Root $plain
    $after = Read-Workflow $plain 'asana-closed-message'
    Assert-True ($r.Code -eq 0) 'a clean move exits 0'
    Assert-True ($after -match "ref: $NewSha # v8\.5\.0") 'the pin names the new commit and release'
    Assert-True ($after.Replace("$NewSha # v8.5.0", "$OldSha # v7.3.0") -ceq $before) 'and nothing else in the file changed'
    Assert-True ((Read-Workflow $plain 'asana-prio-label') -match "ref: $NewSha # v8\.5\.0") 'every placed workflow is moved'
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $plain '.github\workflows\asana-open-section.yml'))) 'and one that was never placed is not placed here'
    Assert-True ($r.Text -match 'moved 2, 0 already current, 0 left') 'the summary counts both'

    $r = Invoke-Move -Root $plain
    Assert-True ($r.Text -match 'already pinned to v8\.5\.0' -and $r.Text -match 'moved 0, 2 already current') 'a second run finds them current'

    # LINE ENDINGS: a CRLF checkout stays CRLF.
    $crlf = New-Repo -Label 'crlf' -Crlf
    $null = Invoke-Move -Root $crlf
    $t = Read-Workflow $crlf 'asana-closed-message'
    Assert-True ($t -match "ref: $NewSha # v8\.5\.0`r`n" -and $t -notmatch "[^`r]`n") 'a CRLF file keeps CRLF on every line'

    # DRY RUN writes nothing.
    $dry = New-Repo -Label 'dry'
    $before = Read-Workflow $dry 'asana-closed-message'
    $r = Invoke-Move -Root $dry -Extra @('-DryRun')
    Assert-True ($r.Text -match '\[WOULD\]' -and (Read-Workflow $dry 'asana-closed-message') -ceq $before) '-DryRun says what it would move and writes nothing'

    # A COPY THAT DIFFERS beyond its pin is the maintainer's call.
    $diff = New-Repo -Label 'diff' -Extra "`n# a local edit`n"
    $before = Read-Workflow $diff 'asana-closed-message'
    $r = Invoke-Move -Root $diff
    Assert-True ($r.Code -eq 2) 'a copy left for the maintainer exits 2'
    Assert-True ($r.Text -match '\[LEFT\]\s+\.github/workflows/asana-closed-message\.yml' -and (Read-Workflow $diff 'asana-closed-message') -ceq $before) 'and is named and left untouched'
    Assert-True ((Read-Workflow $diff 'asana-prio-label') -match "ref: $NewSha # v8\.5\.0") 'while the clean one beside it still moves'
    $r = Invoke-Move -Root $diff -Extra @('-TakeTemplate')
    $taken = Read-Workflow $diff 'asana-closed-message'
    Assert-True ($r.Code -eq 0 -and $taken -notmatch 'a local edit' -and $taken -match "ref: $NewSha # v8\.5\.0") '-TakeTemplate writes the template with the new pin'

    # THE SOURCE REPO'S 'main' PIN (#5139): there the copy tracks the trunk and is not moved; anywhere else
    # 'main' is the fallback for an unread release and moves like any other pin.
    $consumerMain = New-Repo -Label 'consumer-main' -Names @('asana-closed-message')
    $p = Join-Path $consumerMain '.github\workflows\asana-closed-message.yml'
    [System.IO.File]::WriteAllText($p, ([System.IO.File]::ReadAllText($p)).Replace("$OldSha # v7.3.0", 'main'))
    $r = Invoke-Move -Root $consumerMain
    Assert-True ($r.Code -eq 0 -and (Read-Workflow $consumerMain 'asana-closed-message') -match "ref: $NewSha # v8\.5\.0") "a consumer's 'main' pin is moved to the release (#5139)"
    $sourceMain = New-Repo -Label 'source-main' -Names @('asana-closed-message') -Extra "`n# fixed since the last release`n"
    New-Item -ItemType Directory -Force -Path (Join-Path $sourceMain 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\templates') | Out-Null
    $p = Join-Path $sourceMain '.github\workflows\asana-closed-message.yml'
    [System.IO.File]::WriteAllText($p, ([System.IO.File]::ReadAllText($p)).Replace("$OldSha # v7.3.0", 'main'))
    $before = Read-Workflow $sourceMain 'asana-closed-message'
    $r = Invoke-Move -Root $sourceMain
    Assert-True ($r.Code -eq 0 -and (Read-Workflow $sourceMain 'asana-closed-message') -ceq $before) "the source repo's 'main' pin is left alone, even ahead of the installed template (#5139)"
    Assert-True ($r.Text -match 'pinned to main, which the plugin''s own source repo tracks' -and $r.Text -match '0 left') 'and it is counted current, not left for the maintainer'
    [System.IO.File]::WriteAllText($p, $before.Replace('ref: main', "ref: $OldSha # v7.3.0"))
    $r = Invoke-Move -Root $sourceMain -Extra @('-TakeTemplate')
    Assert-True ((Read-Workflow $sourceMain 'asana-closed-message') -match "ref: $NewSha # v8\.5\.0") 'while a release pin in the source repo still moves'

    # NOTHING PLACED, and BAD INPUT.
    $empty = Join-Path $Fixture 'empty'
    New-Item -ItemType Directory -Force -Path $empty | Out-Null
    $r = Invoke-Move -Root $empty
    Assert-True ($r.Code -eq 0 -and $r.Text -match 'no placed Asana workflow') 'a repo with no placed workflow is told so'
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script, '-RepoRoot', $plain, '-TemplateRootOverride', $Templates, '-Version', '8.5', '-Commit', $NewSha)
    $null = & powershell @a 2>&1
    Assert-True ($LASTEXITCODE -eq 1) 'a version that is not X.Y.Z is refused'
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script, '-RepoRoot', $plain, '-TemplateRootOverride', $Templates, '-Version', '8.5.0', '-Commit', 'v8.5.0')
    $null = & powershell @a 2>&1
    Assert-True ($LASTEXITCODE -eq 1) 'a -Commit that is not a 40-hex commit is refused'
} finally {
    if (Test-Path -LiteralPath $Fixture) { Remove-Item -Recurse -Force -LiteralPath $Fixture -ErrorAction SilentlyContinue }
}

Write-Host ''
Write-Host "move-scripts-pin: $script:pass passed, $script:fail failed"
if ($script:fail -gt 0) { exit 1 }
exit 0
