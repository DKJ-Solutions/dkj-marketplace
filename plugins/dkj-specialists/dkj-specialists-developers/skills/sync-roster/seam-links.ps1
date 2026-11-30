<#
.SYNOPSIS
    Repoints the relative markdown links a seam move breaks (#4643). Dot-sourced by move-seam.ps1 and
    migrate-team-family.ps1 beside it; it defines functions and runs nothing.

.DESCRIPTION
    A seam move keeps the folder's INTERNAL shape, so a link from one lens to another still resolves. Two
    kinds of link do not survive it, both measured in #4618 step 4:

      - a link from OUTSIDE the seam into it ('.claude/rules/this-repo.md' -> '../specialists/...'),
        which still names the old folder;
      - a link from INSIDE the seam out to a sibling of the old folder's parent. '.claude/specialists/'
        and '.dkj/dkj-specialists/' sit at the same depth, so a link to the repo root
        ('../../../scripts/x.ps1') still resolves, but '../../rules/this-repo.md' from
        '.claude/specialists/lenses/' meant '.claude/rules/', and from '.dkj/dkj-specialists/lenses/' it
        must read '../../../.claude/rules/this-repo.md'.

    The repair is one rule for both: resolve each relative link target against where its file sat BEFORE
    the move, map a target inside the old folder to the new one, and re-derive the link from where the file
    sits AFTER it. A link whose answer does not change is not touched, so a lens-to-lens link and a link to
    the repo root are left byte for byte.

    Only link TARGETS are rewritten -- an inline '[text](target)' or a reference definition
    '[label]: target' -- never prose that names the old folder in backticks (#4607's history-link
    precedent). Lines inside a fenced code block are skipped (Get-NextFenceState, fence-lib.ps1), and so is
    any target that is not a relative path: a URL, a 'mailto:', an anchor alone, an absolute path, or one
    in angle brackets. A target that climbs above the repo root is left alone, because there is nothing to
    re-derive it against.

    The caller loads fence-lib.ps1 first.
#>

function ConvertTo-SeamNormalPath {
    <# A repo-relative path with '.' and '..' resolved and forward slashes; $null when it climbs above the
       root. An empty result is the root itself. #>
    param([AllowEmptyString()][string]$Path)
    $stack = New-Object System.Collections.Generic.List[string]
    foreach ($seg in ($Path -replace '\\', '/').Split('/')) {
        if ($seg -eq '' -or $seg -eq '.') { continue }
        if ($seg -eq '..') {
            if ($stack.Count -eq 0) { return $null }
            $stack.RemoveAt($stack.Count - 1)
            continue
        }
        $stack.Add($seg)
    }
    return ($stack -join '/')
}

function Test-SeamPathUnder {
    <# True when $Path is $Folder itself or sits below it. Case-insensitive: the folders are ours and the
       platforms this runs on fold case. #>
    param([AllowEmptyString()][string]$Path, [string]$Folder)
    return ($Path.Equals($Folder, [System.StringComparison]::OrdinalIgnoreCase) -or
            $Path.StartsWith($Folder + '/', [System.StringComparison]::OrdinalIgnoreCase))
}

function Get-SeamRelativeLink {
    <# The relative link from directory $FromDir to path $To, both repo-relative and normalised. #>
    param([AllowEmptyString()][string]$FromDir, [AllowEmptyString()][string]$To)
    $fromSegs = @(if ($FromDir) { $FromDir.Split('/') })
    $toSegs = @(if ($To) { $To.Split('/') })
    $common = 0
    while ($common -lt $fromSegs.Count -and $common -lt $toSegs.Count -and
           $fromSegs[$common].Equals($toSegs[$common], [System.StringComparison]::OrdinalIgnoreCase)) { $common++ }
    $parts = @()
    for ($i = $common; $i -lt $fromSegs.Count; $i++) { $parts += '..' }
    for ($i = $common; $i -lt $toSegs.Count; $i++) { $parts += $toSegs[$i] }
    if ($parts.Count -eq 0) { return '.' }
    return ($parts -join '/')
}

function Get-SeamRepointedTarget {
    <# The new text of one link target, or $null when it does not change. $FileOld/$FileNew are the file's
       repo-relative path before and after the move. #>
    param([string]$Target, [string]$FileOld, [string]$FileNew, [string]$OldRel, [string]$NewRel)
    if (-not $Target -or $Target.StartsWith('#') -or $Target.StartsWith('<') -or
        $Target.StartsWith('/') -or $Target.StartsWith('\') -or $Target.StartsWith('~')) { return $null }
    $cut = $Target.IndexOfAny([char[]]@('#', '?'))
    $pathPart = if ($cut -ge 0) { $Target.Substring(0, $cut) } else { $Target }
    $suffix = if ($cut -ge 0) { $Target.Substring($cut) } else { '' }
    if (-not $pathPart -or $pathPart.Contains(':')) { return $null }   # a scheme, 'mailto:' or a drive letter

    $oldDir = ConvertTo-SeamNormalPath (Split-Path -Path $FileOld -Parent)
    $resolved = ConvertTo-SeamNormalPath ("$oldDir/$pathPart")
    if ($null -eq $resolved -or $resolved -eq '') { return $null }

    $fileInside = Test-SeamPathUnder -Path $FileOld -Folder $OldRel
    $targetInside = Test-SeamPathUnder -Path $resolved -Folder $OldRel
    if ($fileInside -and $targetInside) { return $null }      # moves along with the file: still resolves
    if (-not $fileInside -and -not $targetInside) { return $null }  # neither end moved

    $newResolved = if ($targetInside) { $NewRel + $resolved.Substring($OldRel.Length) } else { $resolved }
    $newDir = ConvertTo-SeamNormalPath (Split-Path -Path $FileNew -Parent)
    $link = Get-SeamRelativeLink -FromDir $newDir -To $newResolved
    if ($pathPart.EndsWith('/') -and -not $link.EndsWith('/')) { $link += '/' }
    if ($link -ceq $pathPart) { return $null }
    return $link + $suffix
}

function Get-SeamLinkRewrite {
    <# The text of one markdown file with its broken seam links repointed. Returns Text, and Changes: one
       object per rewritten link (Line, Old, New). Line endings and everything outside a target are kept. #>
    param([AllowEmptyString()][string]$Text, [string]$FileOld, [string]$FileNew, [string]$OldRel, [string]$NewRel)
    $lines = [regex]::Split($Text, '(?<=\n)')
    $changes = New-Object System.Collections.Generic.List[object]
    $fence = ''
    $inline = [regex]'(?<pre>\]\()(?<t>[^)\s]+)'
    $refDef = [regex]'^(?<pre>[ ]{0,3}\[[^\]]+\]:[ \t]*)(?<t>\S+)'
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        $body = $line.TrimEnd("`r", "`n")
        $wasInFence = $fence -ne ''
        $fence = Get-NextFenceState -Line $body -Fence $fence -AnyIndent
        if ($wasInFence -or $fence -ne '') { continue }
        $lineNo = $i + 1
        $eval = {
            param($m)
            $new = Get-SeamRepointedTarget -Target $m.Groups['t'].Value -FileOld $FileOld -FileNew $FileNew -OldRel $OldRel -NewRel $NewRel
            if ($null -eq $new) { return $m.Value }
            $changes.Add([pscustomobject]@{ Line = $lineNo; Old = $m.Groups['t'].Value; New = $new })
            return $m.Groups['pre'].Value + $new
        }
        $rewritten = $refDef.Replace($body, [System.Text.RegularExpressions.MatchEvaluator]$eval, 1)
        if ($rewritten -ceq $body) { $rewritten = $inline.Replace($body, [System.Text.RegularExpressions.MatchEvaluator]$eval) }
        if ($rewritten -cne $body) { $lines[$i] = $rewritten + $line.Substring($body.Length) }
    }
    return [pscustomobject]@{ Text = (-join $lines); Changes = $changes.ToArray() }
}

function Get-SeamMarkdownFiles {
    <# Every markdown file of the repo, repo-relative with forward slashes: what git tracks or would track
       (ignored files are skipped), or a walk of the tree outside '.git' where git cannot answer. #>
    param([string]$RepoRoot)
    $ErrorActionPreference = 'Continue'
    $out = @(& git -C $RepoRoot ls-files -co --exclude-standard -- '*.md' 2>$null)
    if ($LASTEXITCODE -eq 0) { return @($out | Where-Object { $_ } | ForEach-Object { "$_" -replace '\\', '/' } | Select-Object -Unique) }
    $root = (Resolve-Path -LiteralPath $RepoRoot).Path.TrimEnd('\', '/')
    return @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.md' -Force |
        Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' } |
        ForEach-Object { $_.FullName.Substring($root.Length).TrimStart('\', '/') -replace '\\', '/' })
}

function Get-SeamLinkPlan {
    <# Run BEFORE the move: one entry per markdown file whose links the move from $OldRel to $NewRel breaks.
       Each carries Old (its path now), New (its path after the move), Text (its repaired text) and Changes.
       The caller writes Text to New once the folder has moved. #>
    param([string]$RepoRoot, [string]$OldRel, [string]$NewRel)
    $plan = New-Object System.Collections.Generic.List[object]
    foreach ($rel in (Get-SeamMarkdownFiles -RepoRoot $RepoRoot)) {
        $abs = Join-Path $RepoRoot ($rel -replace '/', '\')
        if (-not (Test-Path -LiteralPath $abs -PathType Leaf)) { continue }
        $newRelPath = if (Test-SeamPathUnder -Path $rel -Folder $OldRel) { $NewRel + $rel.Substring($OldRel.Length) } else { $rel }
        $bytes = [System.IO.File]::ReadAllBytes($abs)
        $bom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
        $offset = if ($bom) { 3 } else { 0 }
        $text = [System.Text.Encoding]::UTF8.GetString($bytes, $offset, $bytes.Length - $offset)
        $r = Get-SeamLinkRewrite -Text $text -FileOld $rel -FileNew $newRelPath -OldRel $OldRel -NewRel $NewRel
        if ($r.Changes.Count -gt 0) {
            $plan.Add([pscustomobject]@{ Old = $rel; New = $newRelPath; Text = $r.Text; Bom = $bom; Changes = $r.Changes })
        }
    }
    return $plan.ToArray()
}

function Invoke-SeamLinkPlan {
    <# Reports the plan and, with -Apply, writes each repaired file at its post-move path. Every path and
       link target printed is the repo's own text, so it goes through Format-SafePathToken
       (check-report-lib.ps1, loaded by the caller). Returns the number of links repointed. #>
    param([object[]]$Plan, [string]$RepoRoot, [switch]$Apply)
    $total = 0
    foreach ($p in $Plan) {
        if ($Apply) {
            $dest = Join-Path $RepoRoot ($p.New -replace '/', '\')
            $out = (New-Object System.Text.UTF8Encoding($false)).GetBytes($p.Text)
            if ($p.Bom) { $out = [byte[]](@(0xEF, 0xBB, 0xBF) + $out) }
            [System.IO.File]::WriteAllBytes($dest, $out)
        }
        $tag = if ($Apply) { '[repointed]' } else { '[repoint] ' }
        Write-Host ("  {0} {1}: {2} link(s)" -f $tag, (Format-SafePathToken $p.New), $p.Changes.Count) -ForegroundColor $(if ($Apply) { 'Green' } else { 'Yellow' })
        foreach ($c in $p.Changes) {
            Write-Host ("              line {0}: {1} -> {2}" -f $c.Line, (Format-SafePathToken $c.Old), (Format-SafePathToken $c.New)) -ForegroundColor DarkGray
        }
        $total += $p.Changes.Count
    }
    return $total
}
