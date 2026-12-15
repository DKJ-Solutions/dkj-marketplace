<#
.SYNOPSIS
    Move the shared-scripts pin in a repo's placed Asana workflows to a release of dkj-marketplace --
    by default the one this plugin is (#4829).

.DESCRIPTION
    WHY THIS EXISTS (inbound #4829, December 4, 2026). Since #4351 a placed Asana workflow checks the
    scripts it runs out of DKJ-Solutions/dkj-marketplace at 'ref: <sha> # vX.Y.Z', on the premise that a
    pin bump is one line and Dependabot-shaped. The one-line half holds; the Dependabot half does not:
    Dependabot updates 'uses:' references, and the pin is a 'with: ref:' input to actions/checkout. So
    nothing moved it. Measured in smartwatchbanden: all three workflows still pinned v7.3.0 under plugin
    v8.5.0, and the renamed automation header (#4664) never reached a closed message there.

    WHAT IT DOES, in .github/workflows/ of the repo it runs in, for each of asana-closed-message,
    asana-prio-label and asana-open-section that is placed there:
      - where the file equals its template apart from the pin, it rewrites the pin line(s) to
        'ref: <commit> # v<Version>' and nothing else;
      - where the rest of the file differs from the template too, it leaves the file alone and says so,
        because a release can change what the job fetches (#4366) and taking that difference is the
        maintainer's call -- unless -TakeTemplate, which writes the template with the new pin over it;
      - a workflow that is not placed is not placed here: that is adopt-dkj-repo-workflow-bwj step 1;
      - in the plugin's own source repo, a copy pinned to 'main' is left alone (#5139): that repo holds
        its copy to the tree's template, so only its trunk carries the script that template was written
        for. Anywhere else 'main' is the fallback for an unread release and is moved like any other pin.
    The file keeps its own line endings. It never commits, pushes or switches branch: run it on a branch,
    and the change ships through the ordinary PR.

    THE COMMIT, NOT THE TAG. The job holds ASANA_PAT, and a tag can be moved where a commit cannot, so the
    pin is the commit the tag points at, read with 'git ls-remote' (the peeled '^{}' line where there is
    one). Where that read fails it stops and writes nothing: a guessed commit is worse than an old pin.

    EXIT CODES: 0 done (or nothing to do), 1 an error and nothing written, 2 at least one workflow was
    left for the maintainer ([LEFT]) while the others moved.

    Pure ASCII (repo convention for .ps1).

.PARAMETER Version
    The release to pin ('X.Y.Z' or 'vX.Y.Z'). Default: this plugin's own version, from its plugin.json.

.PARAMETER Commit
    The 40-hex commit to pin, instead of reading the tag's commit from the remote. For a pin whose
    ls-remote does not answer, and for the tests.

.PARAMETER TakeTemplate
    Also replace a workflow whose rest differs from the template, with the template and the new pin.

.PARAMETER DryRun
    Say what would change, write nothing.

.PARAMETER RepoRoot
    The repo to work in. Default: the git root of the working directory (Resolve-BwjRepoRoot).

.PARAMETER TemplateRootOverride
    (For tests) The folder holding the workflow templates instead of this plugin's templates/.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/move-scripts-pin.ps1"
#>
[CmdletBinding()]
param(
    [string]$Version = '',
    [string]$Commit = '',
    [switch]$TakeTemplate,
    [switch]$DryRun,
    [string]$RepoRoot = '',
    [string]$TemplateRootOverride = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot '..\lib\scripts-pin-rules.ps1')

$SourceRepoUrl = 'https://github.com/DKJ-Solutions/dkj-marketplace.git'
$Workflows = @('asana-closed-message', 'asana-prio-label', 'asana-open-section')

function Resolve-TagCommit {
    <# The commit tag v<Version> points at, read from the source repo, or '' when the read fails. #>
    param([string]$Tag)
    # Under the script's 'Stop', a line git writes on stderr would throw before $LASTEXITCODE is read.
    $ErrorActionPreference = 'Continue'
    $out = @(& git ls-remote $SourceRepoUrl "refs/tags/$Tag" "refs/tags/$Tag^{}" 2>$null)
    if ($LASTEXITCODE -ne 0) { return '' }
    $plain = ''; $peeled = ''
    foreach ($line in $out) {
        $m = [regex]::Match([string]$line, '^([0-9a-f]{40})\s+refs/tags/(\S+)$')
        if (-not $m.Success) { continue }
        if ($m.Groups[2].Value -eq "$Tag^{}") { $peeled = $m.Groups[1].Value } elseif ($m.Groups[2].Value -eq $Tag) { $plain = $m.Groups[1].Value }
    }
    if ($peeled) { return $peeled }
    return $plain
}

. (Join-Path $PSScriptRoot '..\lib\repo-root-lib.ps1')
$RepoRoot = Resolve-BwjRepoRoot -Override $RepoRoot
$templates = if ($TemplateRootOverride) { $TemplateRootOverride } else { Join-Path $PSScriptRoot '..\..\templates' }
# The plugin's own source repo carries the bwj templates in its tree: the test closed-message-sessioncheck
# uses for the same question (#4979).
$isSourceRepo = Test-Path -LiteralPath (Join-Path $RepoRoot 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\templates') -PathType Container

if (-not $Version) {
    $Version = [string](([System.IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\..\.claude-plugin\plugin.json')) | ConvertFrom-Json).version)
}
$Version = $Version.Trim() -replace '^v', ''
if ($Version -notmatch '^\d+\.\d+\.\d+$') {
    Write-Host "[ERROR] move-scripts-pin: '$Version' is not a release version (X.Y.Z)."
    exit 1
}
$target = [version]$Version

if ($Commit) {
    # Case-sensitive and anchored at \z: an uppercase or newline-carrying value would write a pin the
    # pattern no longer reads, or a second YAML line.
    if ($Commit -cnotmatch '^[0-9a-f]{40}\z') { Write-Host '[ERROR] move-scripts-pin: -Commit takes a 40-hex commit.'; exit 1 }
} else {
    $Commit = Resolve-TagCommit -Tag "v$Version"
    if (-not $Commit) {
        Write-Host ("[ERROR] move-scripts-pin: could not read the commit of v$Version from $SourceRepoUrl -- nothing " +
            "was written. Re-run when the remote answers, or pass -Commit with the commit 'git ls-remote' gives.")
        exit 1
    }
}

$moved = 0; $current = 0; $left = 0
foreach ($n in $Workflows) {
    $rel = ".github/workflows/$n.yml"
    $file = Join-Path $RepoRoot $rel
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { continue }
    $templateFile = Join-Path $templates "$n.yml"
    if (-not (Test-Path -LiteralPath $templateFile -PathType Leaf)) {
        Write-Host "  [SKIP]  $rel -- this plugin ships no template for it."
        continue
    }
    $text = [System.IO.File]::ReadAllText($file)
    # THE SOURCE REPO TRACKS ITS OWN TRUNK (#5139). There the copy is held to the TREE's template (#5074),
    # so a template change lands at once while a release pin keeps naming the last cut: a run then hands
    # the released script an input it lacks. 'main' pairs the copy with the script it was written for.
    if ($isSourceRepo -and @([regex]::Matches($text, $script:ScriptsPinPattern) | Where-Object { $_.Groups[2].Value.Trim() -cne 'main' }).Count -eq 0 -and
        [regex]::IsMatch($text, $script:ScriptsPinPattern)) {
        $current++
        Write-Host "  [OK]    $rel -- pinned to main, which the plugin's own source repo tracks (#5139); not moved."
        continue
    }
    $template = [System.IO.File]::ReadAllText($templateFile)
    $was = Get-ScriptsPinVersion -Text $text
    $wasLabel = if ($was) { "v$was" } else { 'a pin naming no single release' }
    $differs = (Get-PinNeutralText $text) -cne (Get-PinNeutralText $template)

    if ($differs -and -not $TakeTemplate) {
        $left++
        Write-Host ("  [LEFT]  $rel -- differs from the template beyond its pin, so it was not touched. Read the " +
            "difference, then re-run with -TakeTemplate to take the template with the new pin.")
        continue
    }
    # Current only when EVERY pin line already reads exactly the new value, so one right pin cannot mask another.
    $pins = @([regex]::Matches($text, $script:ScriptsPinPattern) | ForEach-Object { $_.Groups[2].Value.Trim() })
    if (-not $differs -and $pins.Count -gt 0 -and @($pins | Where-Object { $_ -cne "$Commit # v$Version" }).Count -eq 0) {
        $current++
        Write-Host "  [OK]    $rel -- already pinned to v$Version."
        continue
    }

    $source = if ($differs) { $template } else { $text }
    $new = Set-ScriptsPin -Text $source -Commit $Commit -Version $Version
    # The file's own line endings, so the diff is the pin and nothing else.
    $crlf = $text -match "`r`n"
    $new = $new -replace "`r`n", "`n"
    if ($crlf) { $new = $new -replace "`n", "`r`n" }
    $how = if ($differs) { 'replaced with the template' } else { 'pin moved' }
    if ($DryRun) {
        Write-Host "  [WOULD] $rel -- $how, $wasLabel -> v$Version ($Commit)."
    } else {
        # A BOM the file had is kept, so the diff stays the pin line alone.
        $bytes = [System.IO.File]::ReadAllBytes($file)
        $hadBom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
        [System.IO.File]::WriteAllText($file, $new, (New-Object System.Text.UTF8Encoding($hadBom)))
        Write-Host "  [MOVED] $rel -- $how, $wasLabel -> v$Version ($Commit)."
    }
    $moved++
}

if ($moved + $current + $left -eq 0) {
    Write-Host '[OK] move-scripts-pin: no placed Asana workflow in this repo -- nothing to move.'
    exit 0
}
$verb = if ($DryRun) { 'would move' } else { 'moved' }
Write-Host "[OK] move-scripts-pin: $verb $moved, $current already current, $left left for the maintainer."
if ($moved -gt 0 -and -not $DryRun) { Write-Host '     Commit it on a branch and ship it through the PR, like any other workflow change.' }
if ($left -gt 0) { exit 2 }
exit 0
