<#
.SYNOPSIS
    Context hook on two Asana MCP tools: a task's subtasks are part of its scope, and a listing does not
    show them (#5172).

.DESCRIPTION
    MEASURED (#5172, December 15, 2026). A session listed a board section with get_tasks, took each
    parent's notes as the whole scope, built a task from it and missed one of its four subtasks; asked
    to update the cards, it then completed two parents with update_tasks while five subtasks were still
    open, one of them an undecided question. get_tasks returns no subtasks and says nothing about them,
    and get_task -- which does return them -- was never called.

    TWO EVENTS, ONE FILE, keyed on the payload's hook_event_name:
      * PostToolUse after a get_tasks call: adds the context that the listing carries no subtasks, and
        that a task used as scope or about to be completed is read with get_task first.
      * PreToolUse before an update_tasks call that sets completed to true: adds the context that a
        parent with an open subtask stays open. An update that completes nothing passes silently.

    IT NEVER BLOCKS. It cannot see the subtasks either -- reading them would take an Asana call this hook
    has no credentials for -- so all it can do is put the question in front of the session at the moment
    the answer matters. Every path exits 0, and a payload it cannot read passes silently.

    WHAT IT PRINTS is its own fixed text; nothing from the payload reaches the output.

    Pure ASCII (repo convention for .ps1). Tested by scripts/tests/asana-subtask-context.tests.ps1 in
    the source repo -- change one, run the other.
#>
$ErrorActionPreference = 'Stop'
trap { exit 0 }

# READ STDIN ONLY WHERE THERE IS A HANDLE (#2264).
$raw = ''
if ([Console]::IsInputRedirected) { $raw = [Console]::In.ReadToEnd() }
if (-not $raw) { exit 0 }

# A BOM may arrive ahead of the JSON, as U+FEFF or as its three bytes decoded in the console code page
# (the case guard-asana-mirror's suite pins, #4054), so the payload starts at its first brace.
$start = $raw.IndexOf('{')
if ($start -lt 0) { exit 0 }
$payload = $raw.Substring($start) | ConvertFrom-Json
$hookEvent = [string]$payload.hook_event_name
$tool  = [string]$payload.tool_name

$text = $null
if ($hookEvent -eq 'PostToolUse' -and $tool -match '__get_tasks$') {
    $text = @(
        'ASANA SUBTASKS (asana-subtask-context, #5172): get_tasks lists no subtasks, and its result does not',
        'say whether a task has any. Before a task from this listing is used as the scope of work, or is',
        'completed, read it with get_task: its subtasks are part of its scope.'
    ) -join "`n"
} elseif ($hookEvent -eq 'PreToolUse' -and $tool -match '__update_tasks?$') {
    # completed:true anywhere in tool_input -- a single task or a batch. Re-serialised so the match does
    # not depend on how the harness spaced the JSON.
    $inputJson = if ($null -ne $payload.tool_input) { $payload.tool_input | ConvertTo-Json -Depth 20 -Compress } else { '' }
    if ($inputJson -match '"completed":"?true"?[,}\]]') {
        $text = @(
            'ASANA SUBTASKS (asana-subtask-context, #5172): this call completes a task. Is every subtask of',
            'that task complete? A parent with an open subtask stays open. If you have not read its subtasks',
            'with get_task in this session, read them first; an open one is either finished first or named',
            'to the owner, never closed along with its parent.'
        ) -join "`n"
    }
}

if (-not $text) { exit 0 }
@{ hookSpecificOutput = @{ hookEventName = $hookEvent; additionalContext = $text } } | ConvertTo-Json -Compress
exit 0
