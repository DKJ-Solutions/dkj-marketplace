<#
.SYNOPSIS
    Tests for plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/hooks/asana-subtask-context.ps1 --
    the context hook that puts a task's subtasks in front of a session after get_tasks and before an
    update_tasks that completes a task (#5172).

.DESCRIPTION
    TWO GROUPS.
      1. THE HOOK, as a process: which payloads get the context, which pass silently, and that it never
         exits non-zero -- it adds context and never blocks.
      2. THE REGISTRATION: hooks.json registers it once under PostToolUse for get_tasks and once under
         PreToolUse for update_tasks, and those matchers leave get_task and the other Asana tools alone.

    Pure ASCII (repo convention for .ps1).
#>
$ErrorActionPreference = 'Continue'
$RepoRoot   = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$PluginRoot = Join-Path $RepoRoot 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj'
$Hook       = Join-Path $PluginRoot 'hooks\asana-subtask-context.ps1'
$HooksJson  = Join-Path $PluginRoot 'hooks\hooks.json'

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

function Invoke-Hook {
    <# Runs the hook with $Payload on stdin; returns @{ Code; Out }. #>
    param([string]$Payload)
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'powershell'
    $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$Hook`""
    $psi.UseShellExecute = $false
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.CreateNoWindow = $true
    $p = [System.Diagnostics.Process]::Start($psi)
    $p.StandardInput.Write($Payload)
    $p.StandardInput.Close()
    $null = $p.StandardError.ReadToEndAsync()
    $out = $p.StandardOutput.ReadToEnd()
    $p.WaitForExit()
    return @{ Code = $p.ExitCode; Out = $out.Trim() }
}
function Get-Context {
    param([string]$Out)
    if (-not $Out) { return $null }
    try { return ($Out | ConvertFrom-Json).hookSpecificOutput } catch { return $null }
}

# --- 1. The hook ------------------------------------------------------------------------------------
Write-Host 'the hook' -ForegroundColor Cyan

$r = Invoke-Hook '{"hook_event_name":"PostToolUse","tool_name":"mcp__claude_ai_Asana__get_tasks","tool_input":{"project":"1"},"tool_response":"[]"}'
$c = Get-Context $r.Out
Assert-Equal 0 $r.Code 'after get_tasks it exits 0'
Assert-Equal 'PostToolUse' $c.hookEventName 'and answers as PostToolUse'
Assert-True ($c.additionalContext -match 'get_tasks lists no subtasks' -and $c.additionalContext -match 'get_task') 'with the context that the listing carries no subtasks and get_task reads them'

$r = Invoke-Hook '{"hook_event_name":"PostToolUse","tool_name":"mcp__claude_ai_Asana__get_task","tool_input":{"task_gid":"1"}}'
Assert-Equal 0 $r.Code 'after get_task it exits 0'
Assert-Equal '' $r.Out 'and says nothing: get_task already returns the subtasks'

$r = Invoke-Hook '{"hook_event_name":"PreToolUse","tool_name":"mcp__claude_ai_Asana__update_tasks","tool_input":{"tasks":[{"task":"1","completed":true}]}}'
$c = Get-Context $r.Out
Assert-Equal 0 $r.Code 'before an update_tasks that completes a task it exits 0 -- it never blocks'
Assert-Equal 'PreToolUse' $c.hookEventName 'and answers as PreToolUse'
Assert-True ($c.additionalContext -match 'stays open') 'with the context that a parent with an open subtask stays open'

$r = Invoke-Hook '{"hook_event_name":"PreToolUse","tool_name":"mcp__claude_ai_Asana__update_tasks","tool_input":{"tasks":[{"task":"1", "completed" : "true"}]}}'
Assert-True ((Get-Context $r.Out).additionalContext -match 'stays open') 'completed as the string "true", spaced oddly, gets the context too'

$r = Invoke-Hook '{"hook_event_name":"PreToolUse","tool_name":"mcp__asana__update_task","tool_input":{"task_gid":"1","completed":true}}'
Assert-True ((Get-Context $r.Out).additionalContext -match 'stays open') 'and so does a single update_task on another Asana server'

$r = Invoke-Hook '{"hook_event_name":"PreToolUse","tool_name":"mcp__claude_ai_Asana__update_tasks","tool_input":{"tasks":[{"task":"1","completed":false}]}}'
Assert-Equal 0 $r.Code 'reopening a task exits 0'
Assert-Equal '' $r.Out 'and says nothing'

$r = Invoke-Hook '{"hook_event_name":"PreToolUse","tool_name":"mcp__claude_ai_Asana__update_tasks","tool_input":{"tasks":[{"task":"1","name":"renamed"}]}}'
Assert-Equal '' $r.Out 'an update that completes nothing says nothing'

$r = Invoke-Hook '{"hook_event_name":"PreToolUse","tool_name":"mcp__claude_ai_Asana__update_tasks","tool_input":{"tasks":[{"task":"1","name":"x"},{"task":"2","completed":true}]}}'
Assert-True ((Get-Context $r.Out).additionalContext -match 'stays open') 'a batch where only one task is completed gets the context'

$r = Invoke-Hook '{"hook_event_name":"PreToolUse","tool_name":"mcp__claude_ai_Asana__update_tasks","tool_input":{"tasks":[{"task":"1","completed":"truex"}]}}'
Assert-Equal '' $r.Out 'a value that only starts with true says nothing'

$r = Invoke-Hook '{"hook_event_name":"PreToolUse","tool_name":"mcp__claude_ai_Asana__update_tasks","tool_input":null}'
Assert-Equal 0 $r.Code 'a null tool_input exits 0'
Assert-Equal '' $r.Out 'and says nothing'
$r = Invoke-Hook 'not json'
Assert-Equal 0 $r.Code 'an unparseable payload exits 0'
Assert-Equal '' $r.Out 'and says nothing'

$r = Invoke-Hook ''
Assert-Equal 0 $r.Code 'an empty payload exits 0'

# --- 2. The registration ----------------------------------------------------------------------------
Write-Host 'hooks.json registration' -ForegroundColor Cyan

$manifest = Get-Content -Raw -LiteralPath $HooksJson | ConvertFrom-Json
foreach ($evt in @('PostToolUse', 'PreToolUse')) {
    $entry = @($manifest.hooks.$evt | Where-Object { @($_.hooks | Where-Object { $_.command -match 'asana-subtask-context\.ps1' }).Count -gt 0 })
    Assert-Equal 1 $entry.Count "asana-subtask-context.ps1 is registered under $evt exactly once"
    $script:matcher = '^(?:' + $entry[0].matcher + ')$'
    if ($evt -eq 'PostToolUse') {
        $hit = @('mcp__claude_ai_Asana__get_tasks', 'mcp__asana__get_tasks')
        $miss = @('mcp__claude_ai_Asana__get_task', 'mcp__claude_ai_Asana__update_tasks', 'Bash')
    } else {
        $hit = @('mcp__claude_ai_Asana__update_tasks', 'mcp__asana__update_task')
        $miss = @('mcp__claude_ai_Asana__get_tasks', 'mcp__claude_ai_Asana__create_tasks', 'Bash')
    }
    foreach ($tool in $hit)  { Assert-True ($tool -match $script:matcher) "the $evt matcher covers $tool" }
    foreach ($tool in $miss) { Assert-True (-not ($tool -match $script:matcher)) "the $evt matcher leaves $tool alone" }
}

Write-Host ""
Write-Host "Summary: $script:pass passed, $script:fail failed" -ForegroundColor $(if ($script:fail -eq 0) { 'Green' } else { 'Red' })
if ($script:fail -gt 0) { exit 1 }
exit 0
