<#
.SYNOPSIS
    Wraps a session check's plain-text report in SessionStart JSON and adds a one-line [ERROR] count the
    person sees (issue #4942; the errors are named, #5094, and grouped by finding, #5190). Also a library: Get-SessionErrorSummaryLine, for the dispatcher.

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

    THE (auto-repair) TAIL (#5138). An [ERROR] line that ENDS in the literal '(auto-repair)' names a
    repair the session carries out in its first turn without being asked (the constitution's rule on
    session-check errors); every other [ERROR] needs the person. The prefix stays '[ERROR]', so every
    reader that matches it (Select-CheckMarkerLine, the consumer dashboard, sync-roster) is unaffected.
    The summary counts the two apart and names the ones that need the person first, because those are
    what the person must act on; the tail is stripped from the named phrases. A foreign value can never
    supply the tail: the sanitizers (check-report-lib.ps1, the dispatcher's own) rewrite it to
    '(auto repair)', so only a check's own literal text carries it.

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
    # GROUPS THE ERRORS THAT SHARE ONE FINDING (#5190): eight consumers behind the same release became
    # eight phrases, each cut mid plugin list before it said what was wrong. A phrase shaped
    # '<subject>: <finding>' is keyed on its finding, and two or more with the same finding are named
    # once, with a count and their short subjects. For an (auto-repair) error the remedy after ' -- ' is
    # left out of that key, because the session carries it out.
    param([string]$Text, [string]$Source = 'session check')
    if (-not $Text) { return '' }
    $found = @([regex]::Matches($Text, '(?m)^[ \t]*\[ERROR\][ \t]*(.*)$'))
    $n = $found.Count
    if ($n -eq 0) { return '' }
    # THE (auto-repair) TAIL (#5138): see the docstring. Split first, so the phrases name the errors that
    # need the person before the ones the session repairs.
    $needYou = @(); $auto = @()
    foreach ($m in $found) {
        $t = ([string]$m.Groups[1].Value -replace '\s+', ' ').Trim()
        if ($t -cmatch '\(auto-repair\)$') { $auto += ($t -creplace '\s*\(auto-repair\)$', '') } else { $needYou += $t }
    }
    $groups = [ordered]@{}
    foreach ($e in @(@($needYou | ForEach-Object { @{ T = $_; A = $false } }) + @($auto | ForEach-Object { @{ T = $_; A = $true } }))) {
        $t = [string]$e.T
        $finding = $t; $subject = ''
        $i = $t.IndexOf(': ')
        if ($i -gt 0) { $subject = $t.Substring(0, $i); $finding = $t.Substring($i + 2) }
        if ($e.A) { $j = $finding.IndexOf(' -- '); if ($j -gt 0) { $finding = $finding.Substring(0, $j) } }
        $key = "$($e.A)|$finding"
        if (-not $subject) { $key = "one|$($groups.Count)|$t" }
        if (-not $groups.Contains($key)) { $groups[$key] = @{ Phrase = $t; Finding = $finding; Errors = 0; Subjects = New-Object System.Collections.ArrayList } }
        $g = $groups[$key]; $g.Errors++
        # The short subject: before ' -- ' and ' / ', then the last path segment (owner/repo -> repo).
        $s = (($subject -split ' -- ')[0] -split ' / ')[0].Trim()
        $s = ($s -split '/')[-1]
        if ($s -and -not $g.Subjects.Contains($s)) { [void]$g.Subjects.Add($s) }
    }
    $phrases = @(); $covered = 0
    foreach ($g in @($groups.Values | Select-Object -First 3)) {
        $covered += $g.Errors
        if ($g.Errors -eq 1) { $p = $g.Phrase } else { $p = $g.Finding }
        if ($p.Length -gt 80) { $p = $p.Substring(0, 77).TrimEnd() + '...' }
        if ($g.Errors -gt 1) {
            $names = @($g.Subjects | Select-Object -First 3)
            if ($g.Subjects.Count -gt 3) { $names += "+$($g.Subjects.Count - 3) more" }
            $p += " ($($g.Errors)x: " + ($names -join ', ') + ')'
        }
        if ($p) { $phrases += $p }
    }
    $noun = $(if ($n -eq 1) { 'error' } else { 'errors' })
    $line = "${Source}: $n session-check $noun"
    if ($auto.Count -eq $n) { $line += ', all to be repaired by Claude in its first turn' }
    elseif ($auto.Count -gt 0) { $line += ", $($auto.Count) of them to be repaired by Claude in its first turn" }
    if ($phrases.Count -gt 0) { $line += ' -- ' + ($phrases -join '; ') }
    if ($n -gt $covered) { $line += "; +$($n - $covered) more -- ask Claude for the rest" }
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
