<#
.SYNOPSIS
    Migrates a consumer repo from the team family's old name 'dkj-subagents' to 'dkj-specialists'
    (#4618 step 3): the enabledPlugins keys, the '@'-imports, the seam folder and the names quoted in the
    roster and lenses. A dry run unless -Apply.

.DESCRIPTION
    WHY. 8.0.0 renamed the specialist plugins 'dkj-subagents-<team>' -> 'dkj-specialists-<team>'. A repo
    that still names the old ones loads no specialists at all: 8.0.0 shipped deprecated stubs that named
    this script, and #4618 step 5 removed them once no registered consumer carried the old names, so the
    old plugin ids and the old Chris import now resolve to nothing, silently. It is runnable straight from
    the marketplace clone, because a repo that has not migrated has not installed the plugin it ships in.

    WHAT IT DOES, in this order. Each step is idempotent, so a second run reports nothing to do:
      1. The seam folder. '.dkj/dkj-subagents/' moves to '.dkj/dkj-specialists/' ('git mv' where it is
         tracked, so history follows). A relative markdown link from outside it into it is repointed
         (#4643, seam-links.ps1 beside this script; link targets only).
         A seam still under the pre-#4607 '.claude/specialists/' is moved by move-seam.ps1 beside this
         script, which this run calls: its target is the new name already.
         A repo holding BOTH '.dkj/' names is refused before anything is written, because merging two trees nobody has compared is not a mechanical act, and the
         imports the next step would rewrite point into whichever tree survives.
      2. The text. 'dkj-subagents' becomes 'dkj-specialists' in exactly these files, on every line --
         prose that records the old name as history included, so read the diff before committing:
           .claude/settings.json            the enabledPlugins keys and any permissions pattern
           CLAUDE.md                        the seam import line and any absolute plugin import
           <seam>/**/*.md                   the roster and every lens: imports, agent and skill names
           .claude/rules/*.md               a rule quoting an agent or skill name
           scripts/repo-config.ps1          CODE lines only: a comment records an earlier value, and
                                            rewriting it claims a value that was never set (#3885)
         .claude/settings.local.json is machine-local and is named, never written.
         Afterwards every TRACKED '*.ps1' and workflow file is scanned (read-only, dry run included) for a
         quoted 'dkj-subagents-<team>' id and for '.claude/specialists' in either slash form; each hit is
         listed as '[REVIEW] <file>:<line>', never rewritten (#4646).
         A settings.json that already names both the old and the new key of one plugin is refused
         before anything is written, rather than given a duplicate key.
      3. The check. Every '@'-import in CLAUDE.md and in the roster is resolved ('~/' against the home
         folder, anything else against the importing file) and each dead one is named, because Claude
         Code skips an unresolvable import SILENTLY. In a dry run the check reads the paths as they will
         read after the move.
      4. The install lines. One 'claude plugin install <new>@<marketplace> --scope project' per renamed
         plugin enabled here, and the uninstall of the old one. Installing is the owner's act.

    It never commits, pushes or touches a branch. Run it on a branch and commit the result there.

    Exit code: 0 on a dry run, a clean migration or nothing to do; 1 when a step was refused or an import
    is still dead after -Apply.

.PARAMETER Apply
    Make the changes. Without it the run only says what it would do.

.PARAMETER ConsumerPathOverride
    (Optional, for tests) Use this path as the repo root instead of CLAUDE_PROJECT_DIR / the git root.

.PARAMETER HomeOverride
    (Optional, for tests) The folder a '~/' import resolves against, instead of the user's home.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME/.claude/plugins/marketplaces/dkj-marketplace/plugins/dkj-specialists/dkj-specialists-developers/skills/sync-roster/migrate-team-family.ps1"
#>
[CmdletBinding()]
param(
    [switch]$Apply,
    [string]$ConsumerPathOverride = '',
    [string]$HomeOverride = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

. (Join-Path $PSScriptRoot '..\..\scripts\lib\repo-root-lib.ps1')
. (Join-Path $PSScriptRoot '..\..\scripts\lib\fence-lib.ps1')
. (Join-Path $PSScriptRoot '..\..\scripts\lib\check-report-lib.ps1')
. (Join-Path $PSScriptRoot 'seam-links.ps1')

$repoRoot = if ($ConsumerPathOverride) { $ConsumerPathOverride }
            elseif ($env:CLAUDE_PROJECT_DIR) { $env:CLAUDE_PROJECT_DIR }
            else { (Get-GitTopLevelPath).Path }
$repoRoot = (Resolve-Path -LiteralPath $repoRoot).Path
$userHome = if ($HomeOverride) { $HomeOverride } elseif ($env:USERPROFILE) { $env:USERPROFILE } else { $env:HOME }

$OldName = 'dkj-subagents'
$NewName = 'dkj-specialists'
$oldSeamRel = ".dkj/$OldName"
$newSeamRel = ".dkj/$NewName"
$oldSeamAbs = Join-Path $repoRoot ".dkj\$OldName"
$newSeamAbs = Join-Path $repoRoot ".dkj\$NewName"
$preSeamAbs = Join-Path $repoRoot '.claude\specialists'

$script:refused = $false
$script:changes = 0

function Write-Step { param([string]$Tag, [string]$Text, [string]$Color = 'Gray') Write-Host ("  {0,-10} {1}" -f $Tag, $Text) -ForegroundColor $Color }
function Get-Verb { param([string]$Done, [string]$Planned) if ($Apply) { return $Done } else { return $Planned } }

function Invoke-NativeQuiet {
    <# A native call whose stderr is folded into its output. EAP is lowered to Continue HERE, because under
       the script's Stop a stderr line from a native command (git outside a repo, say) is a terminating
       NativeCommandError -- the pitfall shared-scripts.tests.ps1 guards repo-wide. #>
    param([string]$FilePath, [string[]]$Arguments)
    $ErrorActionPreference = 'Continue'
    $out = @(& $FilePath @Arguments 2>&1 | ForEach-Object { "$_" })
    return [pscustomobject]@{ Output = $out; ExitCode = $LASTEXITCODE }
}

function Read-TextFile {
    param([string]$Path)
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $bom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
    $offset = if ($bom) { 3 } else { 0 }
    return [pscustomobject]@{ Text = [System.Text.Encoding]::UTF8.GetString($bytes, $offset, $bytes.Length - $offset); Bom = $bom }
}

function Write-TextFile {
    param([string]$Path, [string]$Text, [bool]$Bom)
    $out = $Utf8NoBom.GetBytes($Text)
    if ($Bom) { $out = [byte[]](@(0xEF, 0xBB, 0xBF) + $out) }
    [System.IO.File]::WriteAllBytes($Path, $out)
}

function Convert-Lines {
    <# Replaces the old family name on each line; with -CodeOnly, a line inside a PowerShell comment (a
       '#' line or a block comment) is kept as written. Returns the new text and the count of lines changed. #>
    param([string]$Text, [switch]$CodeOnly)
    $lines = [regex]::Split($Text, '(?<=\n)')
    $inBlock = $false
    $count = 0
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $l = $lines[$i]
        if ($CodeOnly) {
            $t = $l.TrimStart()
            if ($inBlock) { if ($t.Contains('#>')) { $inBlock = $false }; continue }
            if ($t.StartsWith('<#')) { if (-not $t.Contains('#>')) { $inBlock = $true }; continue }
            if ($t.StartsWith('#')) { continue }
        }
        if ($l.Contains($OldName)) { $lines[$i] = $l.Replace($OldName, $NewName); $count++ }
    }
    return [pscustomobject]@{ Text = (-join $lines); Count = $count }
}

Write-Host "== migrate-team-family -- $repoRoot ==" -ForegroundColor Cyan
if (-not $Apply) { Write-Host '   DRY RUN -- nothing will be changed. Re-run with -Apply to act.' -ForegroundColor Yellow }

# --- 0. Refusals that must come before anything is written ----------------------------------------------
# A settings file naming the old AND the new key of one plugin would get a duplicate key. Checked here,
# not in step 2, so a refusal never leaves the seam moved and CLAUDE.md rewritten around an unmigrated
# settings file (Victor's review).
$settingsPath = Join-Path $repoRoot '.claude\settings.json'
if (Test-Path -LiteralPath $settingsPath -PathType Leaf) {
    $settingsText = (Read-TextFile -Path $settingsPath).Text
    $oldKeysPre = @([regex]::Matches($settingsText, '"(' + [regex]::Escape($OldName) + '-[a-z0-9-]+)@([^"]+)"') | ForEach-Object { $_.Groups[1].Value + '@' + $_.Groups[2].Value } | Select-Object -Unique)
    $clash = @($oldKeysPre | Where-Object { $settingsText.Contains('"' + $_.Replace($OldName, $NewName) + '"') })
    if ($clash.Count -gt 0) {
        Write-Step '[REFUSED]' ".claude/settings.json names both the old and the new key for: $($clash -join ', ') -- remove the old key by hand, then re-run. Nothing was written." 'Red'
        exit 1
    }
}

# --- 1. The seam folder --------------------------------------------------------------------------------
$hasOld = Test-Path -LiteralPath $oldSeamAbs -PathType Container
$hasNew = Test-Path -LiteralPath $newSeamAbs -PathType Container
$seamAbs = $null
if ($hasOld -and $hasNew) {
    Write-Step '[REFUSED]' "both $oldSeamRel/ and $newSeamRel/ exist -- merge the two by hand, then remove $oldSeamRel/, and re-run. Nothing was written." 'Red'
    exit 1
} elseif ($hasOld) {
    if ((Get-Item -LiteralPath $oldSeamAbs -Force).Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
        Write-Step '[REFUSED]' "$oldSeamRel/ is a junction or symlink -- move its target by hand, and re-run. Nothing was written." 'Red'
        exit 1
    } else {
        # A link from outside the seam into it names the old folder (#4643); planned before the move,
        # because a link resolves against where its file sits now, and written once the folder has moved.
        $linkPlan = @(Get-SeamLinkPlan -RepoRoot $repoRoot -OldRel $oldSeamRel -NewRel $newSeamRel)
        if ($Apply) {
            $ls = Invoke-NativeQuiet -FilePath 'git' -Arguments @('-C', $repoRoot, 'ls-files', '--', $oldSeamRel)
            $tracked = if ($ls.ExitCode -eq 0) { @($ls.Output | Where-Object { $_ }) } else { @() }
            if ($tracked.Count -gt 0) {
                & git -C $repoRoot mv -- $oldSeamRel $newSeamRel
                if ($LASTEXITCODE -ne 0) { Write-Step '[ERROR]' "git mv $oldSeamRel $newSeamRel exited $LASTEXITCODE -- nothing else was written." 'Red'; exit 1 }
                # Untracked files a tracked move leaves behind follow by hand.
                if (Test-Path -LiteralPath $oldSeamAbs -PathType Container) {
                    foreach ($item in @(Get-ChildItem -LiteralPath $oldSeamAbs -Recurse -File -Force)) {
                        $rel = $item.FullName.Substring($oldSeamAbs.Length).TrimStart('\', '/')
                        $dest = Join-Path $newSeamAbs $rel
                        $destDir = Split-Path -Path $dest -Parent
                        if (-not (Test-Path -LiteralPath $destDir)) { New-Item -ItemType Directory -Force -Path $destDir | Out-Null }
                        if (-not (Test-Path -LiteralPath $dest)) { Move-Item -LiteralPath $item.FullName -Destination $dest }
                    }
                    if (@(Get-ChildItem -LiteralPath $oldSeamAbs -Recurse -File -Force).Count -eq 0) { Remove-Item -LiteralPath $oldSeamAbs -Recurse -Force }
                }
            } else {
                Move-Item -LiteralPath $oldSeamAbs -Destination $newSeamAbs
            }
        }
        Write-Step (Get-Verb '[moved]' '[move]') "$oldSeamRel/ -> $newSeamRel/" $(if ($Apply) { 'Green' } else { 'Yellow' })
        $script:changes++
        if ($linkPlan.Count -gt 0) { [void](Invoke-SeamLinkPlan -Plan $linkPlan -RepoRoot $repoRoot -OldRel $oldSeamRel -NewRel $newSeamRel -Apply:$Apply); $script:changes++ }
        $seamAbs = if ($Apply) { $newSeamAbs } else { $oldSeamAbs }
    }
} elseif ($hasNew) {
    Write-Step '[OK]' "the seam already sits in $newSeamRel/." 'Green'
    $seamAbs = $newSeamAbs
} elseif (Test-Path -LiteralPath $preSeamAbs -PathType Container) {
    # The pre-#4607 seam: move-seam.ps1 beside this script moves it, and it moves it straight to the new
    # name (its target is Get-TeamFamilyNames' Current). One command for the owner instead of two.
    Write-Step '[seam]' "the seam still sits in .claude/specialists/ -- move-seam.ps1 $(if ($Apply) { 'moves' } else { 'would move' }) it to $newSeamRel/:" 'Yellow'
    $msArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $PSScriptRoot 'move-seam.ps1'), '-ConsumerPathOverride', $repoRoot)
    if ($Apply) { $msArgs += '-Apply' }
    $ms = Invoke-NativeQuiet -FilePath 'powershell' -Arguments $msArgs
    $msCode = $ms.ExitCode
    foreach ($line in $ms.Output) { if ("$line" -match '^\s+\[') { Write-Host "    $("$line".Trim())" -ForegroundColor DarkGray } }
    if ($msCode -ne 0) { Write-Step '[REFUSED]' "move-seam.ps1 stopped (exit $msCode) -- see its lines above. Nothing else was written." 'Red'; exit 1 }
    $script:changes++
    $seamAbs = if ($Apply) { $newSeamAbs } else { $preSeamAbs }
} else {
    Write-Step '[skip]' 'no specialists seam in this repo.'
}

# --- 2. The text ---------------------------------------------------------------------------------------
$targets = New-Object System.Collections.Generic.List[object]
$targets.Add([pscustomobject]@{ Path = (Join-Path $repoRoot '.claude\settings.json'); CodeOnly = $false; Json = $true })
$targets.Add([pscustomobject]@{ Path = (Join-Path $repoRoot 'CLAUDE.md'); CodeOnly = $false; Json = $false })
$targets.Add([pscustomobject]@{ Path = (Join-Path $repoRoot 'scripts\repo-config.ps1'); CodeOnly = $true; Json = $false })
$rulesDir = Join-Path $repoRoot '.claude\rules'
if (Test-Path -LiteralPath $rulesDir -PathType Container) {
    foreach ($f in @(Get-ChildItem -LiteralPath $rulesDir -Filter '*.md' -File)) { $targets.Add([pscustomobject]@{ Path = $f.FullName; CodeOnly = $false; Json = $false }) }
}
if ($seamAbs -and (Test-Path -LiteralPath $seamAbs -PathType Container)) {
    foreach ($f in @(Get-ChildItem -LiteralPath $seamAbs -Filter '*.md' -File -Recurse)) { $targets.Add([pscustomobject]@{ Path = $f.FullName; CodeOnly = $false; Json = $false }) }
}

$renamedPlugins = New-Object System.Collections.Generic.List[string]
foreach ($t in $targets) {
    if (-not (Test-Path -LiteralPath $t.Path -PathType Leaf)) { continue }
    $file = Read-TextFile -Path $t.Path
    if (-not $file.Text.Contains($OldName)) { continue }
    $shown = $t.Path.Substring($repoRoot.Length).TrimStart('\', '/') -replace '\\', '/'
    if ($seamAbs -and -not $Apply -and $t.Path.StartsWith($oldSeamAbs + '\')) { $shown = $shown + " (moves to $newSeamRel/)" }

    if ($t.Json) {
        # One key per plugin: an old and a new key side by side would become a duplicate.
        $oldKeys = @([regex]::Matches($file.Text, '"(' + [regex]::Escape($OldName) + '-[a-z0-9-]+)@([^"]+)"') | ForEach-Object { $_.Groups[1].Value + '@' + $_.Groups[2].Value } | Select-Object -Unique)

        foreach ($k in $oldKeys) {
            if ($file.Text -match ('"' + [regex]::Escape($k) + '"\s*:\s*true')) { $renamedPlugins.Add($k) }
        }
    }
    $conv = Convert-Lines -Text $file.Text -CodeOnly:$t.CodeOnly
    if ($conv.Count -eq 0) { continue }
    if ($Apply) { Write-TextFile -Path $t.Path -Text $conv.Text -Bom $file.Bom }
    Write-Step (Get-Verb '[rewrote]' '[rewrite]') "${shown}: $($conv.Count) line(s)" $(if ($Apply) { 'Green' } else { 'Yellow' })
    $script:changes++
}
$local = Join-Path $repoRoot '.claude\settings.local.json'
if ((Test-Path -LiteralPath $local -PathType Leaf) -and (Read-TextFile -Path $local).Text.Contains($OldName)) {
    Write-Step '[NOTE]' ".claude/settings.local.json names $OldName -- it is machine-local, so edit it by hand on each machine." 'Yellow'
}

# --- 2b. The listing: other scripts and workflows that still name the old family (#4646) ----------------
# Read-only, so it runs in a dry run too. LISTED and never rewritten: a check that accepts several ids on
# purpose (a plugin floor) must keep the old ones, and only its owner can tell which hit is which.
$lsTracked = Invoke-NativeQuiet -FilePath 'git' -Arguments @('-C', $repoRoot, 'ls-files', '--', '*.ps1', '.github/workflows/*.yml', '.github/workflows/*.yaml')
if ($lsTracked.ExitCode -ne 0) {
    Write-Step '[skip]' 'not a git checkout -- the scripts and workflows were not scanned for the old family name.'
} else {
    $idPattern = '["'']' + [regex]::Escape($OldName) + '-[a-z0-9-]+|\.claude[\\/]specialists'
    $reviewHits = 0
    foreach ($rel in @($lsTracked.Output | Where-Object { $_ })) {
        $abs = Join-Path $repoRoot ($rel -replace '/', '\')
        if (-not (Test-Path -LiteralPath $abs -PathType Leaf)) { continue }
        $text = (Read-TextFile -Path $abs).Text
        # A dry run reads repo-config.ps1 as step 2 will leave it: its code lines are already rewritten.
        if (-not $Apply -and $rel -eq 'scripts/repo-config.ps1') { $text = (Convert-Lines -Text $text -CodeOnly).Text }
        $n = 0
        foreach ($line in ($text -split "\r?\n")) {
            $n++
            if ($line -match $idPattern) {
                Write-Step '[REVIEW]' ("${rel}:${n}  " + $line.Trim()) 'Yellow'
                $reviewHits++
            }
        }
    }
    if ($reviewHits -gt 0) { Write-Step '[NOTE]' "$reviewHits line(s) above name the old family or the pre-#4607 seam path in a script or workflow. They are listed, never rewritten: a check that accepts several ids on purpose must keep the old ones -- decide each by hand." 'Yellow' }
}

# --- 3. The check: every '@'-import resolves -----------------------------------------------------------
function Resolve-Import {
    param([string]$Import, [string]$BaseDir)
    $p = $Import -replace '/', '\'
    if ($p -match '^~\\') { return (Join-Path $userHome $p.Substring(2)) }
    if ([System.IO.Path]::IsPathRooted($p)) { return $p }
    return (Join-Path $BaseDir $p)
}
function Get-Imports {
    <# Column-0 '@' lines outside fenced code, the shape Claude Code reads as an import. In a dry run the
       text is read as it will be after step 2, so the check answers for the result, not the present. #>
    param([string]$Path)
    $text = (Read-TextFile -Path $Path).Text
    if (-not $Apply) { $text = (Convert-Lines -Text $text).Text }
    $out = @()
    $fence = ''
    foreach ($line in ($text -split "\r?\n")) {
        # The shared CommonMark fence reader (fence-lib, #2534), the same one check-roster-sync reads imports with.
        $was = Resolve-FenceState -Line $line -Fence $fence; $fence = Get-NextFenceState -Line $line -Fence $fence -AnyIndent
        if ($was -or $fence) { continue }
        if ($line -match '^@(\S+)\s*$') { $out += $Matches[1] }
    }
    return $out
}
$importFiles = @()
$claudeMd = Join-Path $repoRoot 'CLAUDE.md'
if (Test-Path -LiteralPath $claudeMd -PathType Leaf) { $importFiles += [pscustomobject]@{ Path = $claudeMd; Base = $repoRoot } }
# The roster's name before #4708 (SPECIALISTS.md) or after it, whichever the seam holds.
$rosterNow = if ($seamAbs) { @('SPECIALISTS.md', "$NewName.md") | ForEach-Object { Join-Path $seamAbs $_ } | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1 } else { $null }
if ($rosterNow -and (Test-Path -LiteralPath $rosterNow -PathType Leaf)) {
    $rosterBase = if (-not $Apply -and $seamAbs -eq $oldSeamAbs) { $newSeamAbs } else { $seamAbs }
    $importFiles += [pscustomobject]@{ Path = $rosterNow; Base = $rosterBase; Actual = $seamAbs }
}
$dead = 0
foreach ($f in $importFiles) {
    foreach ($imp in @(Get-Imports -Path $f.Path)) {
        $target = Resolve-Import -Import $imp -BaseDir $f.Base
        # A dry run's seam has not moved yet: a relative import inside it still resolves where it sits now.
        $exists = Test-Path -LiteralPath $target -PathType Leaf
        if (-not $exists -and $f.PSObject.Properties.Name -contains 'Actual' -and $f.Base -ne $f.Actual -and -not ($imp -match '^~')) {
            $exists = Test-Path -LiteralPath (Resolve-Import -Import $imp -BaseDir $f.Actual) -PathType Leaf
        }
        if (-not $exists -and -not $Apply -and $imp -eq "$newSeamRel/SPECIALISTS.md" -and $hasOld) { $exists = $true }
        if (-not $exists) {
            $dead++
            Write-Step '[DEAD]' "@$imp (in $((Split-Path -Leaf $f.Path))) resolves to nothing -- Claude Code skips it silently. A '~/' import into the marketplace clone needs: claude plugin marketplace update dkj-marketplace" 'Red'
        }
    }
}
if ($dead -eq 0 -and $importFiles.Count -gt 0) { Write-Step '[OK]' "every '@'-import in CLAUDE.md and the roster resolves$(if (-not $Apply) { ' (as it will read after the move)' })." 'Green' }

# --- 4. The install lines ------------------------------------------------------------------------------
if ($renamedPlugins.Count -gt 0) {
    Write-Host '  Then install the new names and remove the old ones (the owner''s act; refresh the clone first):' -ForegroundColor Cyan
    Write-Host '    claude plugin marketplace update dkj-marketplace'
    foreach ($k in $renamedPlugins) {
        Write-Host "    claude plugin install $($k.Replace($OldName, $NewName)) --scope project"
        Write-Host "    claude plugin uninstall $k --scope project"
    }
}

if ($script:changes -eq 0 -and -not $script:refused -and $dead -eq 0) { Write-Step '[OK]' "nothing to migrate -- this repo names no $OldName." 'Green' }
if ($Apply -and $script:changes -gt 0) { Write-Host '  Commit the migration on a branch.' -ForegroundColor Gray }
if ($script:refused -or ($Apply -and $dead -gt 0)) { exit 1 }
exit 0
