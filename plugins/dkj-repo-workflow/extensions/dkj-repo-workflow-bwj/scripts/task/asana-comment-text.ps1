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

    Usage:
        asana-comment-text.ps1 -Body 'GitHub issue o/r#1 is created: this Asana task is now in progress.'
        asana-comment-text.ps1 -Html -Body 'GitHub issue <a href="https://x/1">o/r#1</a> is <strong>created:</strong> this Asana task is now in progress.'
        asana-comment-text.ps1 -Assignees dev-a,dev-b -Body '...'

    Pure ASCII (repo convention for .ps1); the header's non-ASCII characters are composed from code points.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Body,
    [string[]]$Assignees = @(),
    [switch]$Html
)

$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot '..\lib\asana-task-lib.ps1')

$header = Get-AsanaAutomationHeader -Assignees $Assignees
if ($Html) {
    Write-Output "<body>$header`n`n$Body</body>"
} else {
    Write-Output "$header`n`n$Body"
}
