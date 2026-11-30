<#
.SYNOPSIS
    The release-day route of a BWJ store: after the cut and the committed note, build the release-notes
    page, publish it to the shared pages worker, verify what the URL serves, and close out on that URL
    (#4610).

.DESCRIPTION
    THE OWNER'S EXPECTATION, measured at a store's v1.10.0 (November 30, 2026): every cut session ENDS on
    a release-notes page that can be shared with colleagues straight away. Before this script that took
    four manual steps after the cut -- commit the note, build-release-notes-page (without -Worker),
    publish-page -Kind notes, verify the served bytes -- listed only in prepare-release's runbook, days
    ahead. cut-release now hands a store that answers Get-BwjPagesConfig on to this script, and this
    script is the one line that finishes the job.

    What it runs, in order, stopping at the first that fails:
      1. the seam: Get-BwjPagesConfig must be answered, or this is not the BWJ pages route;
      2. the version: -Version, or the newest 'vX.Y.Z' tag on HEAD's history;
      3. the note: a commit 'release: vX.Y.Z release notes' must be on HEAD's history. The page is built
         FROM that note, so publishing before it would hand everyone holding the link the cut's draft;
      4. the login: publish-page -CheckAuth, so a missing token or login stops before anything is built;
      5. the build: dkj-repo-workflow's build-release-notes-page.ps1, WITHOUT -Worker;
      6. the publish: publish-page.ps1 -Kind notes, which reads KV back and fetches the public URL.

    THE CLOSE-OUT IS THE POINT. A verified publish prints its 'Close-out:' line only after the public URL
    served the uploaded bytes (#4323, #4347); this script reads that URL and LEADS its close-out with it,
    and says the session can be cleared only after it. Any other ending says the page is still OWED, names
    the reason and the command that finishes it, and exits non-zero -- never "cleared".

    Publishing is outward-facing. It is covered here because it is the closing step of a cut that was
    asked for, which the constitution's release rule names up to and including publishing the release
    document. Outside such a cut, the line is typed by a person, as publish-page's own is.

.PARAMETER Version
    The release, 'X.Y.Z' or 'vX.Y.Z'. Defaults to the newest 'v*' tag on HEAD's history.

.PARAMETER All
    Passed to publish-page: upload every page whatever this machine's record says.

.PARAMETER RootOverride
    The repo root, when the run does not start inside the checkout.

.EXAMPLE
    ./publish-release-notes.ps1
    Publishes the notes page for the newest tag, once its 'release: vX.Y.Z release notes' commit exists.
#>
[CmdletBinding()]
param(
    [string]$Version,
    [switch]$All,
    [string]$RootOverride
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot '..\lib\page-publish-rules.ps1')
. (Join-Path $PSScriptRoot '..\lib\repo-root-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\native-command-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\plugin-payload-lib.ps1')

$repoRoot = Resolve-BwjRepoRoot -Override $RootOverride
$self = 'publish-release-notes.ps1'
$retry = "powershell -NoProfile -ExecutionPolicy Bypass -File `"$(Join-Path $PSScriptRoot $self)`""

function Stop-Owed {
    param([string]$Version, [string]$Reason)
    $cmd = if ($Version) { "$retry -Version $Version" } else { $retry }
    Write-Host ""
    foreach ($l in (Format-BwjNotesDayCloseOut -Version $Version -RetryCommand $cmd -Reason $Reason)) { Write-Host $l -ForegroundColor Yellow }
    exit 1
}

function Invoke-ChildScript {
    <# Runs a sibling .ps1 in its own interpreter, stdout AND stderr captured (code review, #4610): those
       scripts report a refusal with `throw`, which lands on stderr, and the owed close-out says "its reason
       is above" -- so the reason has to be there. Continue, so the merged stderr records do not terminate. #>
    param([string]$Path, [string[]]$Arguments)
    $ErrorActionPreference = 'Continue'
    return (Invoke-Native { & powershell -NoProfile -ExecutionPolicy Bypass -File $Path @Arguments 2>&1 })
}

Write-Host ""
Write-Host "== publish-release-notes ==" -ForegroundColor Cyan

# --- 1. The seam ----------------------------------------------------------------------------------
$hasPages = & {
    Set-StrictMode -Off
    $configPath = Join-Path $args[0] 'scripts\repo-config.ps1'
    if (-not (Test-Path -LiteralPath $configPath -PathType Leaf)) { return $false }
    . $configPath
    return [bool](@($ExecutionContext.InvokeCommand.GetCommands('Get-BwjPagesConfig', 'Function', $false)).Count)
} $repoRoot
if (-not $hasPages) {
    Write-Host "This repo does not answer Get-BwjPagesConfig in scripts\repo-config.ps1, so it does not publish" -ForegroundColor Red
    Write-Host "through the shared BWJ pages worker. Nothing was built or published." -ForegroundColor Red
    exit 1
}

# --- 2. The version -------------------------------------------------------------------------------
if ($Version) {
    $Version = $Version.Trim().TrimStart('v')
    if ($Version -notmatch '^\d+\.\d+\.\d+$') { throw "-Version must be X.Y.Z or vX.Y.Z, not '$Version'." }
} else {
    $tag = Invoke-Native -Compact { & git -C $repoRoot describe --tags --abbrev=0 --match 'v[0-9]*' }
    $found = if ($tag.Code -eq 0 -and $tag.Lines.Count -gt 0) { $tag.Lines[0] } else { '' }
    if ($found -notmatch '^v(\d+\.\d+\.\d+)$') { Stop-Owed -Version '' -Reason "no 'vX.Y.Z' tag on HEAD's history -- pass -Version." }
    $Version = $Matches[1]
}
Write-Host "  version  : v$Version" -ForegroundColor DarkGray

# --- 3. The note ----------------------------------------------------------------------------------
$log = Invoke-Native -Compact { & git -C $repoRoot log "v$Version..HEAD" --format=%H%x09%s }
if ($log.Code -ne 0) { Stop-Owed -Version $Version -Reason "the tag v$Version is not on HEAD's history, or git log could not be read (exit $($log.Code))." }
$noteSha = ''
foreach ($l in $log.Lines) {
    $parts = $l -split "`t", 2
    if ($parts.Count -eq 2 -and (Test-BwjNotesCommitted -Subjects @($parts[1]) -Version $Version)) { $noteSha = $parts[0]; break }
}
if (-not $noteSha) {
    Stop-Owed -Version $Version -Reason ("the note is not committed after the tag yet. Brief the note-writer with the cut's draft, commit it as " +
        "'release: v$Version release notes' and push it, then run this again.")
}
# WHAT IS PUBLISHED IS WHAT WAS COMMITTED AND PUSHED (security review, #4610): the builder reads the working
# tree, so an uncommitted edit would reach everyone holding the link, and an unpushed note is one nobody else
# can see the source of.
$dirty = Invoke-Native -Compact { & git -C $repoRoot status --porcelain }
if ($dirty.Code -ne 0 -or $dirty.Lines.Count -gt 0) {
    Stop-Owed -Version $Version -Reason "the working tree is not clean, and the page is built from it. Commit or stash first, so what is published is what was committed."
}
$pushed = Invoke-Native -Compact { & git -C $repoRoot merge-base --is-ancestor $noteSha '@{upstream}' }
if ($pushed.Code -ne 0) { Stop-Owed -Version $Version -Reason "the note commit is not pushed yet (or this branch has no upstream). Push it, then run this again." }
Write-Host "  note     : committed after the tag and pushed ('release: v$Version release notes')" -ForegroundColor DarkGray

# --- 4. The login ---------------------------------------------------------------------------------
$publishPage = Join-Path $PSScriptRoot 'publish-page.ps1'
$auth = Invoke-ChildScript -Path $publishPage -Arguments @('-Kind', 'notes', '-CheckAuth', '-RootOverride', $repoRoot)
$auth.Lines | ForEach-Object { Write-Host $_ }
if ($auth.Code -ne 0) {
    Stop-Owed -Version $Version -Reason ("publish-page -CheckAuth refused (exit $($auth.Code)): no path token, or no CLOUDFLARE_API_TOKEN " +
        "and no wrangler login to the pages account. Its output above names which.")
}

# --- 5. The build ---------------------------------------------------------------------------------
try { $builder = Resolve-PluginScript -Plugin 'dkj-repo-workflow' -RelativePath 'scripts\release\build-release-notes-page.ps1' -RepoRoot $repoRoot }
catch { Stop-Owed -Version $Version -Reason $_.Exception.Message }
$build = Invoke-ChildScript -Path $builder -Arguments @('-RootOverride', $repoRoot)
$build.Lines | ForEach-Object { Write-Host $_ }
if ($build.Code -ne 0) { Stop-Owed -Version $Version -Reason "build-release-notes-page exited $($build.Code) (its reason is above)." }

# --- 6. The publish -------------------------------------------------------------------------------
$pubArgs = @('-Kind', 'notes', '-RootOverride', $repoRoot)
if ($All) { $pubArgs += '-All' }
$pub = Invoke-ChildScript -Path $publishPage -Arguments $pubArgs
$pub.Lines | ForEach-Object { Write-Host $_ }
$url = Get-BwjPublishedNotesUrl -Lines $pub.Lines
if ($pub.Code -ne 0 -or -not $url) {
    Stop-Owed -Version $Version -Reason "publish-page exited $($pub.Code) without a verified URL (its reason is above). Do not send a link yet."
}

Write-Host ""
foreach ($l in (Format-BwjNotesDayCloseOut -Version $Version -Url $url -RetryCommand $retry)) { Write-Host $l -ForegroundColor Green }
exit 0
