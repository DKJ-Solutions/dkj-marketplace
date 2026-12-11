<#
.SYNOPSIS
    PreToolUse hook on the shell tools: refuses a 'gh issue create' on the plugin's source repo whose
    TITLE names dkj-repo-workflow-bwj while its labels lack 'bwj' (#5068).

.DESCRIPTION
    THE RULE: an issue concerning BWJ carries 'bwj' and is filed through report-issue, which gives it a
    card on BWJ's Asana board (#4665). Measured on 2026-12-11: two sessions (#5046, #5058) ran a plain
    'gh issue create' titled 'dkj-repo-workflow-bwj: ...' without the label, and the card was born
    after the work. The verdict, the measurement and the subject-token table are in
    scripts/lib/subject-label-rules.ps1 and asana-mirror-gate.ps1; this file reads the payload, names
    the repo, and answers.

    A title that names the subject is refused; a body that only names it passes with a warning (2 of 9
    such bodies measured were not BWJ issues).

    IT FAILS OPEN, with a warning, the direction guard-kind-label chose: labels or a title built at run
    time, a template/browser/editor/--recover, a repo given as a variable or one it cannot name, a
    missing lib and any unexpected error pass with a line on stderr.

    WHAT IT PRINTS is its own text and refs built from GitHub's owner/name character classes -- never a
    title or a body.

    Exit codes (PreToolUse contract): 2 = block and send stderr to Claude; 0 = allow.

    Pure ASCII (repo convention for .ps1). Tested by scripts/tests/guard-subject-label.tests.ps1 in the
    source repo -- change one, run the other.
#>
$ErrorActionPreference = 'Stop'

# READ STDIN ONLY WHERE THERE IS A HANDLE, the guard every hook in this tree carries (#2264).
$raw = ''
if ([Console]::IsInputRedirected) { $raw = [Console]::In.ReadToEnd() }

# THE CHEAP PRE-GATE, the same test hooks.json makes in shell first.
if ($raw -notmatch 'gh(\.exe)?\s+issue\s+create') { exit 0 }

foreach ($lib in @('asana-task-lib.ps1', 'subject-label-rules.ps1')) {
    $libPath = Join-Path $PSScriptRoot "..\scripts\lib\$lib"
    if (-not (Test-Path -LiteralPath $libPath -PathType Leaf)) {
        [Console]::Error.WriteLine("guard-subject-label: $lib not found beside this hook -- the subject-label check is OFF for this call. Reinstall or update the dkj-repo-workflow-bwj plugin.")
        exit 0
    }
    . $libPath
}

trap {
    [Console]::Error.WriteLine('guard-subject-label: an unexpected error stopped the check -- it did NOT judge this call. Confirm by hand that an issue concerning BWJ carries the label bwj and was filed through report-issue.')
    exit 0
}

# A BYTE-ORDER MARK IS NOT PART OF THE PAYLOAD (see guard-stale-paste-block.ps1).
$jsonText = [string]$raw
$brace = $jsonText.IndexOf('{')
if ($brace -gt 0) { $jsonText = $jsonText.Substring($brace) }
$command = ''
try { $command = [string](($jsonText | ConvertFrom-Json).tool_input.command) } catch { exit 0 }

$calls = @(Get-GhIssueLabelCall -Command $command | Where-Object { $_.Kind -ceq 'create' })
if ($calls.Count -eq 0) { exit 0 }

$projectDir = if ($env:CLAUDE_PROJECT_DIR) { $env:CLAUDE_PROJECT_DIR } else { (Get-Location).Path }
$currentRepo = $null
$refused = @()
$warned = @()
$unchecked = @()
foreach ($c in $calls) {
    $nwo = [string]$c.Repo
    # A --repo given as a variable names a repo this hook cannot read: unknown, never the checkout's (#4293).
    if ($c.RepoUnknown) { $unchecked += 'a new issue (repo given as a variable)'; continue }
    if (-not $nwo) {
        if ($null -eq $currentRepo) {
            $currentRepo = ''
            $run = Invoke-AsanaGhBounded -Arguments 'repo view --json nameWithOwner -q .nameWithOwner' -TimeoutMs 8000 -WorkingDirectory $projectDir
            if ($run.Started -and -not $run.TimedOut -and $run.ExitCode -eq 0) { $currentRepo = ([string]$run.Out).Trim() }
        }
        $nwo = $currentRepo
    }
    if ($nwo -notmatch '\A[A-Za-z0-9][A-Za-z0-9-]*/([A-Za-z0-9._-]+)\z') { $unchecked += 'a new issue (repo unknown)'; continue }
    if (-not $script:AsanaMirrorSubjectTokens.ContainsKey($Matches[1].ToLowerInvariant())) { continue }

    # The body the call carries, where it can be read: inline text, or a file under about 1 MB.
    $bodyText = ''
    if ($c.BodySource -eq 'inline') { $bodyText = [string]$c.Body }
    elseif ($c.BodySource -eq 'file' -and $c.BodyFile) {
        $path = if ([System.IO.Path]::IsPathRooted($c.BodyFile)) { $c.BodyFile } else { Join-Path $projectDir $c.BodyFile }
        if ((Test-Path -LiteralPath $path -PathType Leaf) -and ((Get-Item -LiteralPath $path).Length -lt 1MB)) {
            try { $bodyText = [System.IO.File]::ReadAllText($path) } catch { $bodyText = '' }
        }
    }

    $v = Get-SubjectLabelVerdict -Call $c -Repo $nwo -BodyText $bodyText
    switch ($v.Verdict) {
        'refuse'    { $refused += [pscustomobject]@{ Repo = $nwo; Label = $v.Label } }
        'warn'      { $warned += [pscustomobject]@{ Repo = $nwo; Label = $v.Label } }
        'unchecked' { $unchecked += "a new issue on $nwo (title or labels built at run time, or set in a template, the browser or an editor)" }
    }
}

if ($unchecked.Count -gt 0) {
    [Console]::Error.WriteLine("guard-subject-label: could not read the title or labels of $($unchecked -join ', ') -- the subject check did NOT judge it. Confirm by hand that an issue concerning dkj-repo-workflow-bwj carries the label bwj.")
}
foreach ($w in $warned) {
    [Console]::Error.WriteLine("guard-subject-label: the body of a new issue on $($w.Repo) names the BWJ extension (dkj-repo-workflow-bwj). An issue concerning BWJ carries the label $($w.Label) and is filed through the report-issue skill; add --label $($w.Label) to this create if it does (#5068).")
}
if ($refused.Count -eq 0) { exit 0 }

$what = ($refused | ForEach-Object { "a new issue on $($_.Repo) names dkj-repo-workflow-bwj in its title and lacks the label $($_.Label)" }) -join '; '
[Console]::Error.WriteLine("BLOCKED (guard-subject-label): an issue concerning BWJ carries the label bwj, which is what gives it a card on BWJ's Asana board -- $what.")
[Console]::Error.WriteLine(@(
    '  Either (#5068):',
    '    - file it through the report-issue skill, which labels it and creates the card, or',
    '    - add --label bwj to this same gh issue create.'
) -join "`n")
exit 2
