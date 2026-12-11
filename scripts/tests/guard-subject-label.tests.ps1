<#
.SYNOPSIS
    Tests for plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/hooks/guard-subject-label.ps1 and
    its lib, scripts/lib/subject-label-rules.ps1 -- the PreToolUse hook that refuses a gh issue create on
    the source repo whose title names dkj-repo-workflow-bwj without the label bwj (#5068).

.DESCRIPTION
    THREE GROUPS.
      1. THE LIB, in-process: the parser's Title/TitleDynamic and Get-SubjectLabelVerdict's answer.
      2. THE HOOK, as a process, on every path that makes no network call: every create names --repo.
      3. THE REGISTRATION: hooks.json runs the file on the shell tools behind a gh issue create pre-filter.

    THE TEST GAP, NAMED. A create with no --repo is judged on the checkout's repo, which needs gh to
    answer, so that path is not run here -- this suite runs in CI without tracker credentials.

    Pure ASCII (repo convention for .ps1).
#>
$ErrorActionPreference = 'Continue'
$RepoRoot   = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$PluginRoot = Join-Path $RepoRoot 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj'
$Hook       = Join-Path $PluginRoot 'hooks\guard-subject-label.ps1'
$HooksJson  = Join-Path $PluginRoot 'hooks\hooks.json'

. (Join-Path $PluginRoot 'scripts\lib\subject-label-rules.ps1')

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
    else            { $script:fail++; Write-Host "  [FAIL] $Name" -ForegroundColor Red }
}
function Get-Verdict {
    param([string]$Command, [string]$Repo = 'DKJ-Solutions/dkj-marketplace', [string]$Body = '')
    (Get-SubjectLabelVerdict -Call @(Get-GhIssueLabelCall -Command $Command)[0] -Repo $Repo -BodyText $Body).Verdict
}

Write-Host '== 1. the lib =='
$c = @(Get-GhIssueLabelCall -Command "gh issue create --title 'dkj-repo-workflow-bwj: x' -l feature --body y")
Assert-Equal 'dkj-repo-workflow-bwj: x' $c[0].Title 'the parser reads --title/-t'
Assert-True (-not $c[0].TitleDynamic) 'a literal title is not dynamic'
Assert-Equal '' @(Get-GhIssueLabelCall -Command "gh issue create --body y")[0].Title 'no title reads as empty'
Assert-True @(Get-GhIssueLabelCall -Command 'gh issue create --title "$t" --body y')[0].TitleDynamic 'a title with $ is dynamic'
Assert-True @(Get-GhIssueLabelCall -Command 'gh issue create --title (Get-Date) --body y')[0].TitleDynamic 'a title opening with ( is dynamic'
Assert-Equal 'bug' (@(Get-GhIssueLabelCall -Command "gh issue create -t x --label bug")[0].Labels -join ',') 'existing fields are unchanged'

Assert-Equal 'refuse'    (Get-Verdict "gh issue create --title 'dkj-repo-workflow-bwj: fix' --label feature --body x") 'the measured case: title names it, no bwj'
Assert-Equal 'refuse'    (Get-Verdict "gh issue create --title 'DKJ-Repo-Workflow-BWJ: fix' --body x") 'the title match ignores case'
Assert-Equal 'pass'      (Get-Verdict "gh issue create --title 'dkj-repo-workflow-bwj: fix' --label bwj --body x") 'with --label bwj it passes'
Assert-Equal 'pass'      (Get-Verdict "gh issue create -t 'dkj-repo-workflow-bwj: fix' -l feature,bwj --body x") 'with -l feature,bwj it passes'
Assert-Equal 'refuse'    (Get-Verdict "gh issue create --title 'dkj-repo-workflow-bwj: fix' --body x" 'DKJ-Solutions/dkj-claude-plugins') 'the retired name is judged too'
Assert-Equal 'pass'      (Get-Verdict "gh issue create --title 'dkj-repo-workflow-bwj: fix' --body x" 'BWJ-Development/smartwatchbanden') 'a store repo has no token and is not judged'
Assert-Equal 'warn'      (Get-Verdict "gh issue create --title 'something' --body x" 'DKJ-Solutions/dkj-marketplace' 'touches dkj-repo-workflow-bwj') 'a body-only mention warns'
Assert-Equal 'pass'      (Get-Verdict "gh issue create --title 'something' --body x" 'DKJ-Solutions/dkj-marketplace' 'nothing here') 'no mention passes'
Assert-Equal 'pass'      (Get-Verdict "gh issue create --title 'something' --body x --label bwj" 'DKJ-Solutions/dkj-marketplace' 'dkj-repo-workflow-bwj') 'a body mention with the label passes silently'
Assert-Equal 'unchecked' (Get-Verdict 'gh issue create --title "$t" --body x') 'a title built at run time is not judged'
Assert-Equal 'unchecked' (Get-Verdict 'gh issue create --title "dkj-repo-workflow-bwj: x" --label $l --body x') 'labels built at run time under a naming title are not judged'
Assert-Equal 'unchecked' (Get-Verdict 'gh issue create --web') 'a browser create is not judged'
Assert-Equal 'pass'      (Get-Verdict "gh issue edit 5 --title 'dkj-repo-workflow-bwj: x'") 'an edit is not judged'
Assert-Equal 0 @(Get-GhIssueLabelCall -Command "cat <<'EOF'`ngh issue create --title 'dkj-repo-workflow-bwj: x'`nEOF").Count 'a heredoc-quoted create is not a call'

Write-Host '== 2. the hook =='
function Invoke-Hook {
    param([string]$Command)
    $payload = @{ tool_name = 'Bash'; tool_input = @{ command = $Command } } | ConvertTo-Json -Compress
    $out = $payload | & powershell -NoProfile -ExecutionPolicy Bypass -File $Hook 2>&1 | ForEach-Object { "$_" }
    return [pscustomobject]@{ Text = ($out -join "`n"); Code = $LASTEXITCODE }
}
$src = '--repo DKJ-Solutions/dkj-marketplace'

$r = Invoke-Hook "gh issue create $src --title 'dkj-repo-workflow-bwj: Zebra fix' --label feature --body 'x'"
Assert-Equal 2 $r.Code 'the measured case is refused'
Assert-True ($r.Text -match 'BLOCKED \(guard-subject-label\)') 'with the guard named'
Assert-True ($r.Text -match 'report-issue' -and $r.Text -match '--label bwj') 'pointing at report-issue and at --label bwj'
Assert-True ($r.Text -notmatch 'Zebra') 'and prints no title text'

$r = Invoke-Hook "gh issue create $src --title 'DKJ-REPO-WORKFLOW-BWJ: x' --body 'x'"
Assert-Equal 2 $r.Code 'case-insensitive in the hook too'
$r = Invoke-Hook "gh issue create --repo DKJ-Solutions/dkj-claude-plugins --title 'dkj-repo-workflow-bwj: x' --body 'x'"
Assert-Equal 2 $r.Code 'the retired repo name is refused too'

$r = Invoke-Hook "gh issue create $src --title 'dkj-repo-workflow-bwj: x' --label bwj --body 'x'"
Assert-Equal 0 $r.Code 'with --label bwj it passes'
Assert-True ($r.Text.Trim() -eq '') 'silently'
$r = Invoke-Hook "gh issue create $src --title 'dkj-repo-workflow-bwj: x' -l feature,bwj --body 'x'"
Assert-Equal 0 $r.Code 'with -l feature,bwj it passes'
$r = Invoke-Hook "gh issue create --repo BWJ-Development/smartwatchbanden --title 'dkj-repo-workflow-bwj: x' --body 'x'"
Assert-Equal 0 $r.Code 'a store repo is not judged'

$r = Invoke-Hook "gh issue create $src --title 'Plain title' --body 'Zebra mentions dkj-repo-workflow-bwj here'"
Assert-Equal 0 $r.Code 'a body-only mention passes'
Assert-True ($r.Text -match 'names the BWJ extension' -and $r.Text -match 'report-issue') 'with a warning'
Assert-True ($r.Text -notmatch 'Zebra|Plain title') 'that prints neither title nor body'
$r = Invoke-Hook "gh issue create $src --title 'Plain title' --body 'Nothing relevant'"
Assert-Equal 0 $r.Code 'no mention passes'
Assert-True ($r.Text.Trim() -eq '') 'silently'

$bodyFile = Join-Path ([System.IO.Path]::GetTempPath()) ("guard-subject-label-" + [guid]::NewGuid().ToString('N') + '.md')
Set-Content -LiteralPath $bodyFile -Value 'This concerns dkj-repo-workflow-bwj.' -Encoding ASCII
$r = Invoke-Hook "gh issue create $src --title 'Plain title' --body-file '$bodyFile'"
Remove-Item -LiteralPath $bodyFile -Force -ErrorAction SilentlyContinue
Assert-Equal 0 $r.Code 'a body file naming it passes'
Assert-True ($r.Text -match 'names the BWJ extension') 'with a warning'
$r = Invoke-Hook "gh issue create $src --title 'Plain title' --body-file 'no-such-file-guard-subject.md'"
Assert-Equal 0 $r.Code 'an unreadable body file is not judged'
Assert-True ($r.Text.Trim() -eq '') 'silently'

$r = Invoke-Hook "gh issue create $src --title `"`$t`" --body 'x'"
Assert-Equal 0 $r.Code 'a title built at run time passes'
Assert-True ($r.Text -match 'did NOT judge it') 'with a warning'
$r = Invoke-Hook 'R=DKJ-Solutions/dkj-marketplace; gh issue create -R $R --title "dkj-repo-workflow-bwj: x" --body x'
Assert-Equal 0 $r.Code 'a repo given as a variable passes'
Assert-True ($r.Text -match 'repo given as a variable') 'with a warning'
$r = Invoke-Hook "gh issue edit 12 $src --title 'dkj-repo-workflow-bwj: x'"
Assert-Equal 0 $r.Code 'an edit passes'
$r = Invoke-Hook "cat > b.md <<'EOF'`ngh issue create $src --title 'dkj-repo-workflow-bwj: x'`nEOF"
Assert-Equal 0 $r.Code 'a heredoc-quoted create is not judged'
$r = Invoke-Hook "echo 'gh issue create' > notes.txt"
Assert-Equal 0 $r.Code 'a mention passes'

Write-Host '== 3. the registration =='
$hooks = Get-Content -Raw -LiteralPath $HooksJson | ConvertFrom-Json
$entry = @($hooks.hooks.PreToolUse | Where-Object { @($_.hooks | Where-Object { $_.command -match 'guard-subject-label\.ps1' }).Count -gt 0 })
Assert-Equal 1 $entry.Count 'hooks.json registers the hook once'
Assert-Equal 'Bash|PowerShell' $entry[0].matcher 'on the shell tools'
Assert-True ($entry[0].hooks[0].command -match 'issue\[\[:space:\]\]\+create') 'behind a gh issue create pre-filter'
Assert-Equal 30 $entry[0].hooks[0].timeout 'with the usual timeout'

Write-Host ''
Write-Host "guard-subject-label: $script:pass passed, $script:fail failed"
if ($script:fail -gt 0) { exit 1 }
exit 0
