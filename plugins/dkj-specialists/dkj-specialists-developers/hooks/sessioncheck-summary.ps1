<#
.SYNOPSIS
    Wraps a session check's plain-text report in SessionStart JSON and adds a one-line [ERROR] count the
    person sees (issue #4942; the errors are named, #5094). Also a library: Get-SessionErrorSummaryLine, for the dispatcher.

.DESCRIPTION
    WHY THIS EXISTS. A SessionStart hook's plain stdout is additionalContext: the model sees it, the
    person does not. A consumer's three [ERROR] lines about stale workflows sat among ~20 check lines and
    nobody noticed (#4942, December 8, 2026). The owner's decision: the session checks add a one-line
    systemMessage summary of their [ERROR] count, covering every session-check ERROR. The full text stays
    in additionalContext exactly as it was. With zero [ERROR] lines no systemMessage is added.

    TWO WAYS IN.
      - As a script, in a hooks.json pipe: `<check>.ps1 | sessioncheck-summary.ps1 -Source <plugin>`. It
        reads all of stdin; blank stdin writes nothing. Otherwise ONE SessionStart JSON object goes to
        stdout: hookSpecificOutput.additionalContext is the text as read, and systemMessage is present
        only when the summary line is non-empty.
      - Dot-sourced with -LibraryOnly, for the function alone (sessioncheck-dispatch.ps1 does this).

    ALWAYS exit 0, and if anything throws, the raw text is written as received, so a check's report is
    never lost to its own wrapper. A text that is already a JSON object is passed through untouched: it
    is a check answering in SessionStart JSON itself, and wrapping it would bury its fields in a string.

    NOT NAMED *-sessioncheck.ps1 ON PURPOSE: the dispatcher runs every file with that pattern as a check.

    ONE COPY PER PLUGIN. Each plugin is installed separately and ${CLAUDE_PLUGIN_ROOT} is its own root,
    so every plugin whose hook pipes into this ships its own copy, held byte-identical by
    sessioncheck-dispatch.tests.ps1.

.PARAMETER Source
    Whose report this is (a plugin name); it leads the summary line.

.PARAMETER LibraryOnly
    Define the function and return; read nothing, write nothing.
#>
[CmdletBinding()]
param(
    [string]$Source = 'session check',
    [switch]$LibraryOnly
)

Set-StrictMode -Version Latest

function Get-SessionErrorSummaryLine {
    # NAMES THE ERRORS (#5094): the bare count made the person ask Claude what had failed. Each phrase is
    # the text after [ERROR], whitespace-collapsed and cut to 80 characters; at most 3 are shown, then
    # '+K more'. One line per plugin is all that is possible: each plugin's hook is its own process.
    param([string]$Text, [string]$Source = 'session check')
    if (-not $Text) { return '' }
    $found = @([regex]::Matches($Text, '(?m)^[ \t]*\[ERROR\][ \t]*(.*)$'))
    $n = $found.Count
    if ($n -eq 0) { return '' }
    $phrases = @()
    foreach ($m in @($found | Select-Object -First 3)) {
        $p = ([string]$m.Groups[1].Value -replace '\s+', ' ').Trim()
        if ($p.Length -gt 80) { $p = $p.Substring(0, 77).TrimEnd() + '...' }
        if ($p) { $phrases += $p }
    }
    $noun = $(if ($n -eq 1) { 'error' } else { 'errors' })
    $line = "${Source}: $n session-check $noun"
    if ($phrases.Count -gt 0) { $line += ' -- ' + ($phrases -join '; ') }
    if ($n -gt 3) { $line += "; +$($n - 3) more -- ask Claude for the rest" }
    return $line
}

if ($LibraryOnly) { return }

$raw = ''
try {
    if ([Console]::IsInputRedirected) { $raw = [Console]::In.ReadToEnd() }
    if (-not $raw -or -not $raw.Trim()) { exit 0 }
    if ($raw.TrimStart().StartsWith('{')) {
        [Console]::Out.Write($raw)
        [Console]::Out.Flush()
        exit 0
    }
    $text = $raw.TrimEnd()
    $payload = [ordered]@{}
    $line = Get-SessionErrorSummaryLine -Text $text -Source $Source
    if ($line) { $payload['systemMessage'] = $line }
    $payload['hookSpecificOutput'] = [ordered]@{
        hookEventName     = 'SessionStart'
        additionalContext = $text
    }
    [Console]::Out.WriteLine(($payload | ConvertTo-Json -Depth 4 -Compress))
    [Console]::Out.Flush()
} catch {
    # The report is never lost to its own wrapper: hand the text over as received.
    try { if ($raw) { [Console]::Out.Write($raw); [Console]::Out.Flush() } } catch { }
}
exit 0
