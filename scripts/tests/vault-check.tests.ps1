<#
.SYNOPSIS
    Tests for the lifehub vault-check script (#4773).

.DESCRIPTION
    A dead link is a wikilink whose target file does not exist; an orphan is a node with no live strong
    link, in or out. The script reads and never writes. Temp vault per case; dependency-free (no
    Pester), exit 1 on any failure.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Checker  = Join-Path $RepoRoot 'plugins\dkj-specialists\dkj-specialists-lifehub\skills\vault-check\check-links.ps1'

$script:pass = 0
$script:fail = 0
function Assert-Equal {
    param($Expected, $Actual, [string]$Label)
    if ("$Expected" -eq "$Actual") { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label`n         expected: '$Expected'`n         got:      '$Actual'" -ForegroundColor Red }
}
$utf8 = New-Object System.Text.UTF8Encoding($false)
function New-Vault {
    $v = Join-Path ([System.IO.Path]::GetTempPath()) "vault-check-$PID-$([guid]::NewGuid().ToString('n'))"
    New-Item -ItemType Directory -Path $v -Force | Out-Null
    return $v
}
function Write-Note {
    param($Vault, $Rel, $Text)
    $p = Join-Path $Vault ($Rel -replace '/', '\')
    New-Item -ItemType Directory -Path (Split-Path -Parent $p) -Force | Out-Null
    [System.IO.File]::WriteAllText($p, $Text, $utf8)
}
function Invoke-Checker {
    param([string[]]$CheckerArgs)
    $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Checker @CheckerArgs 2>&1)
    return [pscustomobject]@{ Code = $LASTEXITCODE; Lines = @($out | ForEach-Object { "$_" }) }
}
function Get-Found {
    param($Result, [string]$Kind)
    return (@($Result.Lines | Where-Object { $_.StartsWith("${Kind}: ") }) -join ' | ')
}
function Get-Snapshot {
    param($Vault)
    return (@(Get-ChildItem -LiteralPath $Vault -Recurse -File -Force | Sort-Object FullName | ForEach-Object {
                "$($_.FullName)=$([System.IO.File]::ReadAllText($_.FullName))" }) -join "`n")
}

Write-Host "== vault-check ==" -ForegroundColor Cyan
$made = @()
try {
    # A small brain: A and B strongly linked both ways, C only via a weak link, D linked INTO by A.
    $v = New-Vault; $made += $v
    Write-Note $v 'Brein/Dossiers/A.md' "---`r`nSterke links:`r`n  - `"[[Brein/Dossiers/B|B]]`"`r`n  - `"[[Brein/Dossiers/D]]`"`r`nZwakke links: [`"[[Brein/Dossiers/C]]`", `"[[Brein/Dossiers/Gone]]`"]`r`n---`r`n# A`r`nbody [[Nowhere]]`r`n"
    Write-Note $v 'Brein/Dossiers/B.md' "---`nSterke links: `"[[Brein/Dossiers/A|A]]`"`ntitle: B`n---`n# B`n"
    Write-Note $v 'Brein/Dossiers/C.md' "---`nSterke links: `"[[Brein/Dossiers/Missing#Heading|M]]`"`nZwakke links: `"[[A]]`"`n---`n"
    Write-Note $v 'Brein/Dossiers/D.md' "# D, no frontmatter`n"
    Write-Note $v 'Brein/Dossiers/E.md' "---`nSterke links: `"[[Brein/Dossiers/E]]`"`n---`n"
    Write-Note $v 'Brein/Dossiers/_rules.md' "# schema`n"
    Write-Note $v 'Agenda/2026-12-03.md' "# day`n"
    Write-Note $v '.obsidian/x.md' "---`nSterke links: `"[[Ghost]]`"`n---`n"
    $before = Get-Snapshot $v

    $r = Invoke-Checker @('-VaultRoot', $v, '-NodeFolder', 'Brein/Dossiers')
    Assert-Equal 0 $r.Code 'a read with findings exits 0'
    Assert-Equal 'dead: Brein/Dossiers/A -> [[Brein/Dossiers/Gone]] (Zwakke links) | dead: Brein/Dossiers/C -> [[Brein/Dossiers/Missing]] (Sterke links)' (Get-Found $r 'dead') 'dead links in both properties, inline and list forms, heading stripped; body and dot-folder ignored'
    Assert-Equal 'orphan: Brein/Dossiers/C | orphan: Brein/Dossiers/E' (Get-Found $r 'orphan') 'orphans: a weak-only node, a dead strong link and a self-link do not count; an in-link does; _rules.md and non-node folders are not nodes'
    Assert-Equal 'summary: 2 dead link(s), 2 orphan(s)' (@($r.Lines)[-1]) 'summary line'
    Assert-Equal $before (Get-Snapshot $v) 'nothing in the vault is changed'

    $r = Invoke-Checker @('-VaultRoot', $v, '-NodeFolder', 'Brein/Dossiers', '-AllLinks')
    Assert-Equal $true ((Get-Found $r 'dead') -like '*Brein/Dossiers/A -> `[`[Nowhere`]`] (body)*') '-AllLinks also reports a dead body link'

    $r = Invoke-Checker @('-VaultRoot', $v)
    Assert-Equal $true ((Get-Found $r 'orphan') -like '*orphan: Agenda/2026-12-03*') 'without -NodeFolder every note is a node'
    Assert-Equal $false ((Get-Found $r 'orphan') -like '*_rules*') 'a _rules.md is never a node'

    # A database's folder note (<folder>/<folder>.md directly in a named node folder) is its page, not a
    # node (#4818); a branch's folder note deeper down is still a node.
    $v = New-Vault; $made += $v
    Write-Note $v 'Brein/Dossiers/Dossiers.md' "# the database page`n"
    Write-Note $v 'Brein/Dossiers/Body/Body.md' "# a branch`n"
    $r = Invoke-Checker @('-VaultRoot', $v, '-NodeFolder', 'Brein/Dossiers')
    Assert-Equal 'orphan: Brein/Dossiers/Body/Body' (Get-Found $r 'orphan') 'a database folder note is never a node; a branch folder note deeper down is'
    $r = Invoke-Checker @('-VaultRoot', $v, '-NodeFolder', 'Brein,Brein/Dossiers')
    Assert-Equal 'orphan: Brein/Dossiers/Body/Body' (Get-Found $r 'orphan') 'the exemption holds whatever the order of overlapping node folders'

    # Resolution the way the vault resolves: bare name, path suffix, .md suffix, case, attachments.
    $v = New-Vault; $made += $v
    Write-Note $v 'Brein/X/Deep.md' "---`nSterke links: [`"[[Y]]`", `"[[x/deep]]`", `"[[Brein/Y.md]]`", `"[[img.png]]`"]`n---`n"
    Write-Note $v 'Brein/Y.md' "# Y`n"
    Write-Note $v 'Files/img.png' 'png'
    $r = Invoke-Checker @('-VaultRoot', $v, '-NodeFolder', 'Brein')
    Assert-Equal '' (Get-Found $r 'dead') 'bare name, path suffix, explicit .md, any case and an attachment all resolve'
    Assert-Equal '' (Get-Found $r 'orphan') 'Y is reached by a strong link from Deep'

    # An ambiguous bare name goes to the shortest path; the escaped pipe; the body scan skips the
    # frontmatter and fenced code; a control character in vault text never reaches the output.
    $v = New-Vault; $made += $v
    Write-Note $v 'Foo.md' "# root Foo`n"
    Write-Note $v 'Deep/Er/Foo.md' "# deep Foo`n"
    Write-Note $v 'Hub.md' "---`nSterke links: `"[[Foo]]`"`nZwakke links: `"[[Hub\|H]]`"`nother: `"[[NotBody]]`"`n---`n``````n[[InCode]]`n```````n| [[Gone$([char]0x1B)x\|g]] |`n"
    $r = Invoke-Checker @('-VaultRoot', $v, '-AllLinks')
    Assert-Equal 'orphan: Deep/Er/Foo' (Get-Found $r 'orphan') 'an ambiguous bare name resolves to the shortest path, deterministically'
    Assert-Equal 'dead: Hub -> [[Gone?x]] (body)' (Get-Found $r 'dead') 'escaped pipe resolves; frontmatter and code fences are not body; control character replaced'

    # Refusals
    $r = Invoke-Checker @('-VaultRoot', 'relative\path')
    Assert-Equal 1 $r.Code 'a relative vault root is refused'
    $r = Invoke-Checker @('-VaultRoot', $v, '-NodeFolder', 'Nope')
    Assert-Equal 1 $r.Code 'a node folder missing from the vault is refused'
    $r = Invoke-Checker @('-VaultRoot', $v, '-NodeFolder', '../outside')
    Assert-Equal 1 $r.Code 'a node folder leaving the vault is refused'

    # Custom property names, and a comma list of node folders
    $v = New-Vault; $made += $v
    Write-Note $v 'N1/P.md' "---`nStrong: `"[[N2/Q]]`"`n---`n"
    Write-Note $v 'N2/Q.md' "# Q`n"
    Write-Note $v 'N2/R.md' "# R`n"
    $r = Invoke-Checker @('-VaultRoot', $v, '-NodeFolder', 'N1,N2', '-StrongProperty', 'Strong')
    Assert-Equal 'orphan: N2/R' (Get-Found $r 'orphan') '-StrongProperty and a comma list of node folders'

    # A flat hub's endpoint folders (#4955): a folder under the flat root with no subfolder of its own
    # owes a view of the shared .base named after it on its folder note, and a line in the snippet.
    $v = New-Vault; $made += $v
    Write-Note $v 'Mine/Mine.md' "# Which area?`n"
    Write-Note $v 'Mine/Mine.base' "views: []`n"
    Write-Note $v 'Mine/Plans/Plans.md' "# Which kind of plan?`n"
    Write-Note $v 'Mine/Plans/Tasks/Tasks.md' "---`ntitle: Tasks`n---`n# None`n![[Mine/Mine.base#Tasks]]`n"
    Write-Note $v 'Mine/Plans/Tasks/T1.md' "# a task`n"
    Write-Note $v 'Mine/Plans/Ideas/Ideas.md' "# None`n## Idea one`n``````n![[Mine/Mine.base#Ideas]]`n```````n"
    Write-Note $v 'Mine/Log/Log.md' "# None`n![[Mine.base#Other]] ![[Gone.base#Log]]`n"
    New-Item -ItemType Directory -Path (Join-Path $v 'Mine\Plans\Empty') -Force | Out-Null
    Write-Note $v 'Mine/.hidden/x.md' "# not walked`n"
    Write-Note $v '.obsidian/snippets/endpoints.css' ":is(.nav-folder-title, .tree-item-self):is([data-path=`"Mine/Plans/Tasks`"], [data-path=`"Mine/log`"], [data-path=`"Mine/Log`"], [data-path='Mine/Old'])`n/* [data-path=`"Mine/Plans/Ideas`"] */`n  +:is(.nav-folder-children, .tree-item-children) { display: none; }`n"
    $before = Get-Snapshot $v

    $r = Invoke-Checker @('-VaultRoot', $v)
    Assert-Equal '' (Get-Found $r 'endpoint-view') 'without -FlatRoot no endpoint check runs'
    Assert-Equal 'summary: 0 dead link(s), 6 orphan(s)' (@($r.Lines)[-1]) 'without -FlatRoot the summary is unchanged'

    $r = Invoke-Checker @('-VaultRoot', $v, '-FlatRoot', 'Mine')
    Assert-Equal 0 $r.Code 'the endpoint check exits 0 with findings'
    Assert-Equal 'endpoint-view: Mine/Log | endpoint-view: Mine/Plans/Empty | endpoint-view: Mine/Plans/Ideas' (Get-Found $r 'endpoint-view') 'a wrong view name, a dead .base, no folder note and a view inside a code fence each lack a view; the Tasks embed counts; folders with subfolders and dot-folders are no endpoints'
    Assert-Equal '' (Get-Found $r 'endpoint-snippet-missing') 'no snippet check without -EndpointSnippet'
    Assert-Equal 'summary: 0 dead link(s), 6 orphan(s), 4 endpoint folder(s), 3 without a view' (@($r.Lines)[-1]) 'the summary counts endpoints and missing views'

    $r = Invoke-Checker @('-VaultRoot', $v, '-FlatRoot', 'Mine', '-EndpointSnippet', '.obsidian/snippets/endpoints.css')
    Assert-Equal 'endpoint-snippet-missing: Mine/Plans/Empty | endpoint-snippet-missing: Mine/Plans/Ideas' (Get-Found $r 'endpoint-snippet-missing') 'an endpoint absent from the snippet is missing; a commented-out line does not count'
    Assert-Equal 'endpoint-snippet-stale: Mine/log | endpoint-snippet-stale: Mine/Old' (Get-Found $r 'endpoint-snippet-stale') 'a listed path that is no endpoint folder is stale, in either quote style; a case variant beside the right path is kept apart'
    Assert-Equal 'endpoint-snippet-mixed: Mine' (Get-Found $r 'endpoint-snippet-mixed') 'Mine holds the endpoint Log beside the non-endpoint Plans and lists only one: reported once, as a mixed group'

    # Mixed sibling groups (#5430): judged as a whole, outside the vault root.
    $mixCases = @(
        @{ Name = 'all listed'; Css = '[data-path="Mx/A/E"], [data-path="Mx/A/N"], [data-path="Mx/A/N/Sub"]'; Mixed = ''; Missing = '' },
        @{ Name = 'none listed'; Css = '[data-path="Mx/A/N/Sub"]'; Mixed = ''; Missing = '' },
        @{ Name = 'partly listed'; Css = '[data-path="Mx/A/E"], [data-path="Mx/A/N/Sub"]'; Mixed = 'endpoint-snippet-mixed: Mx/A'; Missing = '' }
    )
    foreach ($c in $mixCases) {
        $v2 = New-Vault; $made += $v2
        Write-Note $v2 'Mx/Mx.md' "# Mx`n"
        Write-Note $v2 'Mx/A/E/E.md' "# None`n"
        Write-Note $v2 'Mx/A/N/N.md' "# sub`n"
        Write-Note $v2 'Mx/A/N/Sub/Sub.md' "# leaf`n"
        Write-Note $v2 '.obsidian/snippets/endpoints.css' "$($c.Css) { display: none; }`n"
        $r = Invoke-Checker @('-VaultRoot', $v2, '-FlatRoot', 'Mx', '-EndpointSnippet', '.obsidian/snippets/endpoints.css')
        Assert-Equal $c.Mixed (Get-Found $r 'endpoint-snippet-mixed') "mixed group, $($c.Name): mixed line"
        Assert-Equal '' (Get-Found $r 'endpoint-snippet-missing') "mixed group, $($c.Name): no missing for its members"
    }

    # The vault root's own children may mix: the endpoint stays owed to the snippet.
    $v2 = New-Vault; $made += $v2
    Write-Note $v2 'Rt/Rt.md' "# Rt`n"
    Write-Note $v2 'Rt/Sub/Sub.md' "# x`n"
    Write-Note $v2 'Other/Other.md' "# x`n"
    Write-Note $v2 '.obsidian/snippets/endpoints.css' "/* none */`n"
    $r = Invoke-Checker @('-VaultRoot', $v2, '-FlatRoot', 'Other,Rt/Sub', '-EndpointSnippet', '.obsidian/snippets/endpoints.css')
    Assert-Equal 'endpoint-snippet-missing: Other | endpoint-snippet-missing: Rt/Sub' (Get-Found $r 'endpoint-snippet-missing') 'a mix among the vault root children keeps the old missing rule'
    Assert-Equal '' (Get-Found $r 'endpoint-snippet-mixed') 'no mixed line for the vault root'

    $r = Invoke-Checker @('-VaultRoot', $v, '-FlatRoot', 'Mine/Plans/Tasks,Mine/Log')
    Assert-Equal 'endpoint-view: Mine/Log' (Get-Found $r 'endpoint-view') 'a comma list of flat roots, each a leaf folder and so an endpoint itself'
    Assert-Equal $before (Get-Snapshot $v) 'the endpoint check changes nothing'

    $r = Invoke-Checker @('-VaultRoot', $v, '-EndpointSnippet', '.obsidian/snippets/endpoints.css')
    Assert-Equal 1 $r.Code 'a snippet without a flat root is refused'
    $r = Invoke-Checker @('-VaultRoot', $v, '-FlatRoot', 'Nope')
    Assert-Equal 1 $r.Code 'a flat root missing from the vault is refused'
    $r = Invoke-Checker @('-VaultRoot', $v, '-FlatRoot', 'Mine', '-EndpointSnippet', '.obsidian/snippets/none.css')
    Assert-Equal 1 $r.Code 'a snippet that is not a file in the vault is refused'

    # The Logbook (#4980, #4989): every note names its subject in About (#4986), and only there.
    $v = New-Vault; $made += $v
    Write-Note $v 'Log/Log.md' "# the Logbook page, never a note`n"
    Write-Note $v 'Log/_rules.md' "# schema`n"
    Write-Note $v 'Log/2026/a-about.md' "---`nAbout: `"[[Dossiers/Story]]`"`n---`n# ok`n"
    Write-Note $v 'Log/2026/b-weak.md' "---`nZwakke links: `"[[Dossiers/Story]]`"`n---`n# weak only`n"
    Write-Note $v 'Log/2026/c-body.md' "---`nAbout:`n---`n# body only [[Dossiers/Story]]`n"
    Write-Note $v 'Log/2026/d-folder.md' "---`nFolder: [`"[[Dossiers]]`"]`n---`n"
    Write-Note $v 'Log/2026/e-strong.md' "---`nSterke links:`n  - `"[[Dossiers/Story]]`"`n---`n"
    Write-Note $v 'Log/2026/f-issue.md' "---`nAbout: `"[[Issues/I1]]`"`n---`n"
    Write-Note $v 'Log/2026/g-base.md' "---`nAbout: `"[[Issues/Issues.base]]`"`n---`n"
    Write-Note $v 'Log/2026/h-inbody.md' "---`ntitle: h`n---`nwas seen in [[Issues/I1]]`n"
    Write-Note $v 'Log/2026/j-retired.md' "---`nAbout: `"[[Dossiers/Story]]`"`nDossier: `"[[Dossiers/Story]]`"`n---`n"
    Write-Note $v 'Log/2026/k-retired.md' "---`nAbout:`n  - `"[[Dossiers/Story]]`"`nIssue:`nPerson: x`n---`n"
    Write-Note $v 'Log/2026/l-foldernote.md' "---`nAbout: [`"[[Dossiers/Dossiers]]`"]`n---`n"
    Write-Note $v 'Log/2026/m-rules.md' "---`nAbout: `"[[Dossiers/_rules]]`"`n---`n"
    Write-Note $v 'Log/2026/n-dead.md' "---`nAbout: `"[[Issues/Gone]]`"`n---`n"
    Write-Note $v 'Log/2026/o-store.md' "---`nAbout: `"[[Issues/Issues]]`"`n---`n"
    Write-Note $v 'Log/.hidden/i.md' "# not walked`n"
    Write-Note $v 'Dossiers/Story.md' "# Story`n"
    Write-Note $v 'Dossiers/Dossiers.md' "# Dossiers`n"
    Write-Note $v 'Dossiers/_rules.md' "# schema`n"
    Write-Note $v 'Issues/I1.md' "# Issue one`n"
    Write-Note $v 'Issues/Issues.md' "# Issues`n"
    Write-Note $v 'Issues/Issues.base' "views: []`n"
    $before = Get-Snapshot $v

    $r = Invoke-Checker @('-VaultRoot', $v)
    Assert-Equal '' (Get-Found $r 'logbook-no-subject') 'without -LogbookFolder no logbook check runs'
    Assert-Equal '' (Get-Found $r 'logbook-retired') 'without -LogbookFolder no retired-property check runs'
    Assert-Equal 'summary: 0 dead link(s), 17 orphan(s)' (@($r.Lines)[-1]) 'without -LogbookFolder the summary is unchanged'

    $r = Invoke-Checker @('-VaultRoot', $v, '-LogbookFolder', 'Log')
    Assert-Equal 0 $r.Code 'the logbook check exits 0 with findings'
    Assert-Equal 'logbook-no-subject: Log/2026/b-weak | logbook-no-subject: Log/2026/c-body | logbook-no-subject: Log/2026/d-folder | logbook-no-subject: Log/2026/e-strong | logbook-no-subject: Log/2026/h-inbody' (Get-Found $r 'logbook-no-subject') 'only About is a subject: Folder, a strong link, a weak link, a body link and an empty About are reported; the folder note, _rules.md and dot-folders are no notes'
    Assert-Equal 'logbook-about-not-note: Log/2026/g-base -> [[Issues/Issues.base]] (.base) | logbook-about-not-note: Log/2026/l-foldernote -> [[Dossiers/Dossiers]] (folder note) | logbook-about-not-note: Log/2026/m-rules -> [[Dossiers/_rules]] (_rules.md) | logbook-about-not-note: Log/2026/n-dead -> [[Issues/Gone]] (dead) | logbook-about-not-note: Log/2026/o-store -> [[Issues/Issues]] (folder note)' (Get-Found $r 'logbook-about-not-note') 'an About link to a .base, a folder note, a _rules.md or nothing is no note; one to a story or an issue note is silent'
    Assert-Equal 'logbook-retired: Log/2026/j-retired (Dossier) | logbook-retired: Log/2026/k-retired (Issue, Person)' (Get-Found $r 'logbook-retired') 'a retired Dossier, Issue or Person is reported, an empty one too'
    Assert-Equal '' (Get-Found $r 'logbook-issue-outside') 'without -IssuesFolder no issue-outside check runs'
    Assert-Equal '' (Get-Found $r 'logbook-issue-in-body') 'without -IssuesFolder no issue-in-body check runs'
    Assert-Equal 'summary: 0 dead link(s), 17 orphan(s), 14 logbook note(s), 5 without a subject' (@($r.Lines)[-1]) 'the summary counts logbook notes and the ones without a subject'

    $r = Invoke-Checker @('-VaultRoot', $v, '-LogbookFolder', 'Log', '-IssuesFolder', 'Issues')
    Assert-Equal 'logbook-issue-outside: Log/2026/g-base -> [[Issues/Issues.base]] (About) | logbook-issue-outside: Log/2026/n-dead -> [[Issues/Gone]] (About) | logbook-issue-outside: Log/2026/o-store -> [[Issues/Issues]] (About)' (Get-Found $r 'logbook-issue-outside') 'an About link into the issues folder must be an issue note: the .base, the store page and a dead one are outside; a link to a story is no issue link'
    Assert-Equal 'logbook-issue-in-body: Log/2026/h-inbody -> [[Issues/I1]]' (Get-Found $r 'logbook-issue-in-body') 'a subject-less note linking an issue in its body is named; one with an About is not'

    $r = Invoke-Checker @('-VaultRoot', $v, '-LogbookFolder', 'Log', '-AboutProperty', 'Subject')
    Assert-Equal 'summary: 0 dead link(s), 17 orphan(s), 14 logbook note(s), 14 without a subject' (@($r.Lines)[-1]) '-AboutProperty names the subject property; About itself then counts for nothing'
    $r = Invoke-Checker @('-VaultRoot', $v, '-LogbookFolder', 'Log', '-RetiredProperty', 'Person')
    Assert-Equal 'logbook-retired: Log/2026/k-retired (Person)' (Get-Found $r 'logbook-retired') '-RetiredProperty replaces the default list'
    $r = Invoke-Checker @('-VaultRoot', $v, '-LogbookFolder', 'Log', '-AboutProperty', ' ')
    Assert-Equal 1 $r.Code 'an empty -AboutProperty is refused'
    Assert-Equal $before (Get-Snapshot $v) 'the logbook check changes nothing'

    $r = Invoke-Checker @('-VaultRoot', $v, '-LogbookFolder', '../outside')
    Assert-Equal 1 $r.Code 'a logbook folder leaving the vault is refused'
    $r = Invoke-Checker @('-VaultRoot', $v, '-LogbookFolder', 'Nope')
    Assert-Equal 1 $r.Code 'a logbook folder missing from the vault is refused'
    $r = Invoke-Checker @('-VaultRoot', $v, '-LogbookFolder', 'Log', '-IssuesFolder', 'Nope')
    Assert-Equal 1 $r.Code 'an issues folder missing from the vault is refused'

    # A folder note without the hub's folder-note class (#5229, the #5216 rule): opt-in, every folder note.
    $v = New-Vault; $made += $v
    Write-Note $v 'Home/Home.md' "---`ncssclasses: folder-note`n---`n# Home`n"
    Write-Note $v 'Home/Trips/Trips.md' "---`ncssclasses: [wide, `"Folder-Note`"]`n---`n"
    Write-Note $v 'Home/Cars/Cars.md' "---`ncssclasses:`n  - wide`n  - folder-note`n---`n"
    Write-Note $v 'Home/Bare/Bare.md' "# no frontmatter`n"
    Write-Note $v 'Home/Other/Other.md' "---`ncssclasses: [wide]`nSubtitle: folder-note`n---`n"
    Write-Note $v 'Home/Listed/Listed.md' "---`ncssclasses:`n  - wide`ntitle: x`n---`n"
    Write-Note $v 'Home/Trips/Paris.md' "# a row, no folder note`n"
    Write-Note $v '.obsidian/x/x.md' "# not walked`n"
    $before = Get-Snapshot $v

    $r = Invoke-Checker @('-VaultRoot', $v)
    Assert-Equal '' (Get-Found $r 'folder-note-class-missing') 'without -FolderNoteClass no folder-note-class check runs'
    $r = Invoke-Checker @('-VaultRoot', $v, '-FolderNoteClass', 'folder-note')
    Assert-Equal 0 $r.Code 'the folder-note-class check exits 0 with findings'
    Assert-Equal 'folder-note-class-missing: Home/Bare/Bare | folder-note-class-missing: Home/Listed/Listed | folder-note-class-missing: Home/Other/Other' (Get-Found $r 'folder-note-class-missing') 'a folder note lacking the class in cssclasses is named (inline, list and case-insensitive forms pass; another property holding the value does not count); a row and a dot-folder are no folder notes'
    Assert-Equal $true ((@($r.Lines)[-1]) -like '*, 6 folder note(s), 3 without the class') 'the summary counts folder notes and the ones without the class'
    Assert-Equal $before (Get-Snapshot $v) 'the folder-note-class check changes nothing'
    # The See-also section stands in for the strong property in a chapter folder (#5324).
    $v = New-Vault; $made += $v
    Write-Note $v 'Mine/Linked.md' "# Linked`n## See also`n- [[Mine/Target]]`n`n## Other`n"
    Write-Note $v 'Mine/Target.md' "# Target`n"
    Write-Note $v 'Mine/Lonely.md' "# Lonely`n## See also`n`n## Notes`n[[Mine/Target]] only outside the section`n"
    Write-Note $v 'Mine/Deep.md' "# Deep`n### See also`n[[Mine/Target]] and [[Mine/Gone]]`n#### Sub`n[[Mine/Sub]]`n### Next`n[[Mine/Nope]]`n"
    Write-Note $v 'Mine/Sub.md' "# Sub`n"
    Write-Note $v 'Mine/Fence.md' "# Fence`n## See also`n```````n# not a heading`n```````n[[Mine/Target]]`n"
    Write-Note $v 'Mine/Zie.md' "# Zie`n## Zie ook`n[[Mine/Target]]`n"
    Write-Note $v 'Other/Props.md' "---`nSterke links: `"[[Mine/Target]]`"`n---`n"
    Write-Note $v 'Other/Bare.md' "# Bare`n## See also`n[[Mine/Target]]`n"
    $before = Get-Snapshot $v

    $r = Invoke-Checker @('-VaultRoot', $v)
    Assert-Equal 'orphan: Mine/Deep | orphan: Mine/Fence | orphan: Mine/Linked | orphan: Mine/Lonely | orphan: Mine/Sub | orphan: Mine/Zie | orphan: Other/Bare' (Get-Found $r 'orphan') 'without -SeeAlsoFolder a See-also section counts for nothing: only the property link in Other/Props makes Target a non-orphan (baseline)'
    $r = Invoke-Checker @('-VaultRoot', $v, '-SeeAlsoFolder', 'Mine')
    Assert-Equal 0 $r.Code 'the see-also check exits 0 with findings'
    Assert-Equal 'orphan: Mine/Lonely | orphan: Mine/Zie | orphan: Other/Bare' (Get-Found $r 'orphan') 'a chapter note linked only under See also is no orphan, in or out; one with no See-also link is; a note outside the folder is still judged by its properties; a link below a deeper heading counts, one under the next same-level heading and a link outside the section do not'
    Assert-Equal 'dead: Mine/Deep -> [[Mine/Gone]] (See also)' (Get-Found $r 'dead') 'a dead target under See also is reported with the heading; one under the next heading is not read; the heading inside a fence did not end the section'
    $r = Invoke-Checker @('-VaultRoot', $v, '-SeeAlsoFolder', 'Mine', '-SeeAlsoHeading', 'Zie ook')
    Assert-Equal 'orphan: Mine/Deep | orphan: Mine/Fence | orphan: Mine/Linked | orphan: Mine/Lonely | orphan: Mine/Sub | orphan: Other/Bare' (Get-Found $r 'orphan') 'a custom heading (Zie ook) is the one read; the default one no longer is'
    Assert-Equal $before (Get-Snapshot $v) 'the see-also check changes nothing'
    $r = Invoke-Checker @('-VaultRoot', $v, '-SeeAlsoFolder', 'Nope')
    Assert-Equal 1 $r.Code 'a see-also folder missing from the vault is refused'
    $r = Invoke-Checker @('-VaultRoot', $v, '-SeeAlsoFolder', 'Mine', '-SeeAlsoHeading', ' ')
    Assert-Equal 1 $r.Code 'an empty -SeeAlsoHeading is refused'
    # A chapter layer whose links stand in the prose (#5392).
    $v = New-Vault; $made += $v
    Write-Note $v 'Mine/Prose.md' "# Prose`n> - [[#Part|Part]]`nIt met [[Mine/Target#Part|the target]] and [[Mine/Gone]].`n## Part`ntext`n## Log`n- 2026-12-01 [[Logs/L|log]]`n"
    Write-Note $v 'Mine/Target.md' "# Target`n"
    Write-Note $v 'Mine/OnlyLog.md' "# OnlyLog`n> - [[#Log|Log]]`n## Log`n- [[Logs/L|log]]`n### Older`n[[Logs/L]]`n"
    Write-Note $v 'Mine/AfterLog.md' "# AfterLog`n## Logbook`n- [[Logs/L]]`n## Part`n[[Mine/Target]]`n"
    Write-Note $v 'Mine/Fence.md' "# Fence`n```````n[[Mine/Target]]`n```````n"
    Write-Note $v 'Mine/Sample.md' "# Sample`nsee ``[[Mine/Nowhere]]`` and ````[[Mine/Target]]```` %%[[Mine/Target]]`n[[Mine/Target]]%%`n"
    Write-Note $v 'Wiki/Item.md' "# Item`n[[Mine/Target]]`n## See also`n- [[Wiki/Other]]`n"
    Write-Note $v 'Wiki/Other.md' "# Other`n[[Mine/Target]]`n"
    Write-Note $v 'Wiki/Bare.md' "# Bare`n[[Mine/Target]]`n"
    Write-Note $v 'Logs/L.md' "# L`n"
    $nodes = @('-VaultRoot', $v, '-NodeFolder', 'Mine,Wiki')
    $before = Get-Snapshot $v
    $r = Invoke-Checker ($nodes + @('-BodyLinkFolder', 'Mine', '-SeeAlsoFolder', 'Mine,Wiki'))
    Assert-Equal 0 $r.Code 'the body-link check exits 0 with findings'
    Assert-Equal 'orphan: Mine/Fence | orphan: Mine/OnlyLog | orphan: Mine/Sample | orphan: Wiki/Bare' (Get-Found $r 'orphan') 'a chapter is connected by a link in its prose, in or out; its log trail, a contents line and a link in a fence, inline code or a comment do not count; a See-also folder beside it is still judged by its section, and a folder named in both is read by its body'
    Assert-Equal 'dead: Mine/Prose -> [[Mine/Gone]] (body)' (Get-Found $r 'dead') 'a dead link in the prose is reported as (body); a link to a heading of the same note is not dead'
    $r = Invoke-Checker ($nodes + @('-BodyLinkFolder', 'Mine', '-LogHeading', 'Trail'))
    Assert-Equal $false ((Get-Found $r 'orphan') -like '*Mine/OnlyLog*') '-LogHeading names the section that is left out'
    $r = Invoke-Checker ($nodes + @('-BodyLinkFolder', 'Mine', '-AllLinks'))
    Assert-Equal 'dead: Mine/Prose -> [[Mine/Gone]] (body)' (Get-Found $r 'dead') '-AllLinks reports the same dead link once, and no heading link of the note itself'
    Assert-Equal $before (Get-Snapshot $v) 'the body-link check changes nothing'
    $r = Invoke-Checker @('-VaultRoot', $v, '-BodyLinkFolder', 'Nope')
    Assert-Equal 1 $r.Code 'a body-link folder missing from the vault is refused'
}
finally {
    foreach ($m in $made) { if (Test-Path -LiteralPath $m) { Remove-Item -LiteralPath $m -Recurse -Force } }
}

Write-Host ''
Write-Host "vault-check: $script:pass passed, $script:fail failed"
if ($script:fail -gt 0) { exit 1 }
exit 0
