<#
.SYNOPSIS
    Print a complete Asana comment, header included, for a session to pass verbatim to the Asana MCP.

.DESCRIPTION
    Every comment the Claude Code automation posts on an Asana task opens with one fixed header line,
    composed by Get-AsanaAutomationHeader in scripts/lib/asana-task-lib.ps1, the one source (#5353). A
    session that types that line itself can mistype it, and the Asana MCP cannot edit or delete a comment,
    so this script prints the whole comment instead: the header (with ' by <login>, <login>' when
    -Assignees is given), a blank line, then -Body. Nothing is posted and nothing is read from the network.

    Plain text (the default): header + blank line + -Body, for the MCP's text field.

    -Html: the html_text form, '<body>' + header + two newlines + -Body + '</body>'. -Body is already
    html here and is not escaped again; the header is plain text and carries no markup of its own.

    -Robot started|finished: the robot's claim and result comments (#5353, step 2), the body composed by
    Get-AsanaRobotCommentBody instead of -Body: 'Robot started on <machine>', or 'Robot finished on
    <machine>: <-Status>' with each -Link on a line of its own. -Machine defaults to this computer's name.
    Plain text only: -Html and -Body are refused beside it.

    -Form created|waiting|closed with -IssueRef <owner>/<repo>#<n>: THE way to write the three fixed
    forms (#5363). The body is composed by Get-AsanaIssueFormBody from the data, so no attribute quote
    ever crosses a command line. Works with and without -Html and with -Assignees; -Body and -Robot are
    refused beside it. -Html -Body stays for free-form html, but an attribute quote in -Body does not
    survive Windows PowerShell 5.1's native command line (#5363), so a body with an attribute is
    passed through -Form.

    Usage:
        asana-comment-text.ps1 -Html -Form closed -IssueRef o/r#1
        asana-comment-text.ps1 -Html -Form created -IssueRef o/r#1 -Assignees dev-a,dev-b
        asana-comment-text.ps1 -Body 'GitHub issue o/r#1 is created: this Asana task is now in progress.'
        asana-comment-text.ps1 -Html -Body 'GitHub issue <strong>x</strong> is free-form html without an attribute.'
        asana-comment-text.ps1 -Assignees dev-a,dev-b -Body '...'
        asana-comment-text.ps1 -Robot started -Assignees robot-login
        asana-comment-text.ps1 -Robot finished -Assignees robot-login -Status 'parked for review' -Link 'https://store.example/?preview_theme_id=9'

    Pure ASCII (repo convention for .ps1); the header's non-ASCII characters are composed from code points.
#>
[CmdletBinding()]
param(
    [string]$Body = '',
    [string[]]$Assignees = @(),
    [switch]$Html,
    [ValidateSet('started', 'finished')][string]$Robot = '',
    [string]$Machine = $env:COMPUTERNAME,
    [string]$Status = '',
    [string[]]$Link = @(),
    [ValidateSet('created', 'waiting', 'closed')][string]$Form = '',
    [string]$IssueRef = ''
)

$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot '..\lib\asana-task-lib.ps1')

if ($Form) {
    if ($Body) { throw 'asana-comment-text: -Form composes its own body; drop -Body.' }
    if ($Robot) { throw 'asana-comment-text: -Form and -Robot are separate forms; give one.' }
    if (-not $IssueRef) { throw 'asana-comment-text: -Form needs -IssueRef <owner>/<repo>#<n>.' }
    if ($IssueRef -notmatch '^[^/\s]+/[^#\s]+#\d+$') { throw "asana-comment-text: -IssueRef '$IssueRef' is not <owner>/<repo>#<n>." }
    $Body = Get-AsanaIssueFormBody -Form $Form -IssueRef $IssueRef -Html:$Html
} elseif ($IssueRef) {
    throw 'asana-comment-text: -IssueRef belongs to -Form.'
} elseif ($Robot) {
    if ($Html -or $Body) { throw 'asana-comment-text: -Robot composes its own plain-text body; drop -Body and -Html.' }
    $Body = Get-AsanaRobotCommentBody -Kind $Robot -Machine $Machine -Status $Status -Links $Link
} else {
    if ([string]::IsNullOrWhiteSpace($Body)) { throw 'asana-comment-text: give -Body, or -Robot started|finished.' }
    if ($Status -or $Link.Count) { throw 'asana-comment-text: -Status and -Link belong to -Robot finished.' }
}

$header = Get-AsanaAutomationHeader -Assignees $Assignees
$comment = if ($Html) { "<body>$header`n`n$Body</body>" } else { "$header`n`n$Body" }

# THE BYTES ARE UTF-8 WHATEVER THE CONSOLE'S CODE PAGE IS (#5460). Run as the skill runs it, powershell -File
# with its output captured, PowerShell encodes with that code page, and on ibm850 the header came out as
# '- Claude Code automation ??', on a comment nobody can edit afterwards. The bytes are written straight to
# stdout instead. NOT by setting [Console]::OutputEncoding: that changes the console for every process on it
# (.claude/rules/script-encoding.md). One call-stack frame means this script IS the process; called from
# another script or a prompt it stays on the pipeline, where no encoding happens.
if (@(Get-PSCallStack).Count -eq 1 -and [Console]::IsOutputRedirected) {
    $bytes = (New-Object System.Text.UTF8Encoding $false).GetBytes("$comment`n")
    $stdout = [Console]::OpenStandardOutput()
    $stdout.Write($bytes, 0, $bytes.Length)
    $stdout.Flush()
} else {
    Write-Output $comment
}
