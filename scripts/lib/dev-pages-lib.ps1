<#
.SYNOPSIS
    This repo's PRODUCT (#3540): the home page on '/' and its own pages -- Consumers and Plugins, the specialists on their teams' Plugins pages.
    Admin is the dkj-repo-workflow plugin's, as in every other repo (#3245): this repo states its dev server as
    its product and no longer opts out with OwnHub, so the general pages -- Repository, Issues,
    Release notes, SessionStart, Test gate, Stopwatch, Logbook and Plugins -- are the plugin admin's, and the
    product's home page links back to it. No I/O -- the server (scripts/dashboard/serve-consumer-dashboard.ps1)
    measures and reads, and hands the results in, so every rule here is tested without a server.

.DESCRIPTION
    EVERY REPO HAS A PRODUCT PORT (Maikel, October 26, 2026, #3540). Retiring the brandbook/ app (#3493) took
    the product port with it and made this server Admin again, with the product's pages on it. The app
    could go; the port could not. So this server is the product once more, as it was from #3283 to #3493 for
    Consumers, Specialists and DKJ repos, and Admin is the plugin's: the same form as every consumer
    (#3464), so an admin change reaches this repo with a plugin update too.

    THE HOME PAGE is the house admin form (#3383): the general banner, the site header naming the repo with
    'product' after it, the bar with its one crumb, Home, and one .grid-3 of card links -- the Admin first,
    where the plugin's admin is known, then this repo's own pages (Get-ProductPages) -- and a footer note.

    ONE SHELL FOR EVERY PAGE BELOW THE HOME PAGE. Each page opens with the house breadcrumb bar, its trail
    starting at the home page on '/' and ending at the page itself, unlinked ("Every page: the breadcrumb
    bar"); then the settings button, an intro (eyebrow, h1, lead), the page's own blocks and a footer
    note naming where the data comes from. Format-DevPageHtml is this repo's call of the plugin's
    Format-GeneralPageHtml, which this file dot-sources for the page shell, the number formats and the tile
    and bar helpers, so nothing is written twice.

    THE DKJ REPOS ON GITHUB (#3231): every DKJ-Solutions repo, its checkout beside this repo, and the command that
    opens Claude Code there -- a section of the DKJ group's consumer page, /consumers/dkj, since #3549, not a page
    of its own. Find-DkjCheckouts is the one function in this file that reads the disk.

    EVERY VALUE THAT REACHES THE PAGE IS ESCAPED, through consumer-dashboard-lib's ConvertTo-DashboardText
    here and the plugin lib's own escape there (the two are the same five replacements).

    Pure ASCII (repo convention for .ps1). Tested by scripts/tests/dev-pages.tests.ps1.
#>

. (Join-Path $PSScriptRoot 'consumer-dashboard-lib.ps1')
# The plugin's lib: this repo is its source, so it reads it from its own tree -- dkj-repo-workflow's page shell and
# card (#3198).
. (Join-Path $PSScriptRoot '..\..\plugins\dkj-repo-workflow\apps\admin\lib\general-pages-lib.ps1')
# And Admin's Plugins page lib, for ConvertTo-PluginDescriptionHtml (a plugin's description as paragraphs) and the house
# style's specimens (Get-HouseStyleSpecimensParts).
. (Join-Path $PSScriptRoot '..\..\plugins\dkj-repo-workflow\apps\admin\lib\plugins-page-lib.ps1')
# The Docs coverage pages (#3906), which use this file's page shell.
. (Join-Path $PSScriptRoot 'docs-coverage-lib.ps1')

function Format-DevPageHtml {
    <#
        The whole page around -Body, for this repo's own pages (Consumers, Specialists, Plugins): the
        dkj-repo-workflow-dkj plugin's product layout (Format-ProductPageHtml, #3831) with this repo's site header, tagged
        'product' (#3540), its title and theme key, and the Home crumb on '/', the product's home page.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Title,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string]$Lead,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string]$Body,
        [AllowEmptyString()][string]$Style = '',
        [AllowEmptyString()][string]$FooterNote = '',
        [string]$ThemeKey = 'general-pages',
        [switch]$Bare,
        [AllowEmptyCollection()][object[]]$ParentCrumbs = @(),
        [AllowEmptyString()][string]$Info = ''
    )
    # -Bare: no h1 above the body (Format-ProductPageHtml's own switch), for a page that opens on its content.
    # -Info: what a plugin's page is about, behind the "?" right of its h1 (Format-ProductPageHtml's own, escaped by the caller).
    return Format-ProductPageHtml -Title $Title -Lead $Lead -Body $Body -Style $Style -FooterNote $FooterNote -ThemeKey $ThemeKey `
        -Brand 'dkj-marketplace' -SiteName 'dkj-marketplace' -AdminHref '/' -HomeLabel 'Home' -Bare:$Bare -ParentCrumbs $ParentCrumbs -Info $Info -Menu @(Get-ProductMenu) -BottomBar @(Get-ProductBottomBar) -MoreHref '/more'
}

function Format-ProductMoreHtml {
    <#
        The product's More page on /more (#4125): the bottom bar's last slot as a page of its own, so it has a URL and
        the bar marks it. It holds the site menu's sections (Format-ProductMoreBodyHtml): the pages the bar does not
        carry, then the Settings row with its gear, and the product's name at the foot.
    #>
    $barHrefs = @(Get-ProductBottomBar | ForEach-Object { $_.Href })
    $rest = @(Get-ProductMenu | Where-Object { $barHrefs -notcontains $_.Href -and $_.Href -ne '/settings' })
    return Format-DevPageHtml -Title 'More' -Lead 'Every page of this product the bottom bar does not carry, and its settings.' `
        -Body (Format-ProductMoreBodyHtml -Name 'dkj-marketplace' -Menu $rest -SettingsHref '/settings') `
        -FooterNote 'Built by <code>scripts/lib/dev-pages-lib.ps1</code>, from the dkj-repo-workflow-dkj plugin''s site menu.'
}

function Format-ProductSettingsHtml {
    <#
        The product's Settings page on /settings (Maikel, November 4, 2026): Admin's Settings page
        (Get-SettingsPageParts) in the product's own shell. The theme it sets is this origin's, so the product keeps its
        own choice apart from Admin's. No Width group: the product has one width, full, as Admin has (Dave,
        November 4, 2026), and another screen is judged in the Simple Browser's own device emulation.
    #>
    $parts = Get-SettingsPageParts
    return Format-DevPageHtml -Title 'Settings' -Lead 'How this product looks on this device: its theme.' -Body $parts.Body -Style $parts.Style `
        -FooterNote 'Built by <code>scripts/lib/dev-pages-lib.ps1</code>, from the dkj-repo-workflow plugin''s Settings page.'
}

# Get-ProductPages and Get-ProductMenu live in consumer-dashboard-lib.ps1, loaded above: the Consumers page draws the
# product's menu in its own header, and that lib is loaded alone by its suite.

function Get-ProductHomeTopicsStyle {
    <#
        Which of the product home's two forms shows (Format-ProductHomeHtml): the cards on a wide screen, the brand
        book's topic list (house-product.css, "Topic list") below the product layer's mobile breakpoint, 48rem, where
        the site header folds into its menu. The list's look is the brand book's alone; this only hides one form.
    #>
    return @(
        '.ph-topics { display: none; }',
        '@media (max-width: 48rem) {',
        '  .ph-wide { display: none; }',
        '  .ph-topics { display: block; }',
        '}'
    ) -join "`n"
}

function Format-ProductHomeHtml {
    <#
        The product's home page on '/' (#3540). -Pages is Get-ProductPages' shape. -AdminUrl is the plugin admin's
        url from the state file the dev-preview hook writes, or empty: only a plain loopback url is linked, as
        the Admin card that opens the grid; without one, a card says Admin starts at the next session start.
        -SourceCommit is the short sha the server loaded, or empty.
    #>
    param(
        [AllowEmptyCollection()][object[]]$Pages = @(Get-ProductPages),
        [AllowEmptyString()][string]$AdminUrl = '',
        [AllowEmptyString()][string]$SourceCommit = ''
    )
    $e = { param($v) ConvertTo-DashboardText $v }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<!doctype html>')
    [void]$sb.AppendLine('<html lang="en" data-theme-default="lilac" data-width-default="full" data-theme-key="general-pages">')
    [void]$sb.AppendLine('<head>')
    [void]$sb.AppendLine('<meta charset="utf-8">')
    [void]$sb.AppendLine('<meta name="viewport" content="width=device-width, initial-scale=1">')
    [void]$sb.AppendLine('<title>dkj-marketplace -- Home</title>')
    [void]$sb.AppendLine('<meta name="description" content="The source of the Claude Specialists plugins: the marketplace, its agent definitions, manuals and skills, and the scripts and gates that ship them.">')
    [void]$sb.AppendLine('<link rel="stylesheet" href="/house-style.css">')
    # The product layer on top of the core (#3831): this page is the product's.
    foreach ($sheet in (Get-ProductStylesheets)) { [void]$sb.AppendLine('<link rel="stylesheet" href="' + $sheet + '">') }
    [void]$sb.AppendLine('<script src="/house-theme.js"></script>')
    # One width, full, as on Admin (Dave, November 4, 2026): another screen is judged in the Simple Browser's own
    # device emulation, so the product offers no width choice.
    [void]$sb.AppendLine((Get-AdminWidthScript))
    # Admin's own .ph-cards (Get-AdminCardGridStyle), so these cards behave as Admin home's do (Maikel,
    # November 3, 2026).
    [void]$sb.AppendLine('<style>')
    [void]$sb.AppendLine((Get-AdminCardGridStyle))
    [void]$sb.AppendLine((Get-ProductHomeTopicsStyle))
    [void]$sb.AppendLine('</style>')
    [void]$sb.AppendLine('</head>')
    [void]$sb.AppendLine('<body>')
    [void]$sb.Append((Format-ProductHomeHeadHtml -RepoName 'dkj-marketplace' -Brand 'dkj-marketplace' -HomeLabel 'Home' -Menu @(Get-ProductMenu) -BottomBar @(Get-ProductBottomBar) -MoreHref '/more'))
    # Every page a card of its own, three to a row, with no heading above them (the house admin form, #3383): the
    # admin first, so the way back is where the eye starts, then this repo's own pages. On the page itself, in the
    # Admin home's .ph-cards rather than a .grid-3, whose surface frames an h2 over h3 cards (November 2, 2026).
    $adminLinked = $AdminUrl -cmatch '^http://localhost:[0-9]{4,5}/?\z'
    # The cards and their note are the wide screen's; on a phone the topic list below stands in for them.
    [void]$sb.AppendLine('<div class="ph-wide">')
    [void]$sb.AppendLine('<div class="ph-cards">')
    if ($adminLinked) {
        [void]$sb.AppendLine((Format-AdminCardLinkHtml -Href $AdminUrl -Label 'Admin' -Sub 'The dkj-repo-workflow Admin: its Development section holds GitHub, Issues, Release notes, the Test gate and every other general page' -Icon 'repository'))
    } else {
        [void]$sb.AppendLine('<section class="card"><p role="status">Admin is not running. The dkj-repo-workflow dev-preview hook starts it at the next session start.</p></section>')
    }
    foreach ($p in @($Pages)) { [void]$sb.AppendLine((Format-AdminCardLinkHtml -Href $p.Href -Label $p.Label -Sub $p.Sub -Icon $p.Icon)) }
    [void]$sb.AppendLine('</div>')
    $at = if ($SourceCommit) { ', from <code>' + (& $e $SourceCommit) + '</code>' } else { '' }
    [void]$sb.AppendLine('<p class="note">Each page names its own source. Served on 127.0.0.1 only, by <code>scripts/dashboard/serve-consumer-dashboard.ps1</code>' + $at + '.</p>')
    [void]$sb.AppendLine('</div>')
    # On a phone the same pages as the brand book's topic list (house-product.css), after the mobile home wireframe
    # (Figma "H1 - Home (mobiel)"): each page a heading with its initial in a badge, its sub-pages (Items) under it. Admin is a heading without a link
    # while it is not running, as its card says.
    $topics = @(@{ Href = $(if ($adminLinked) { $AdminUrl } else { '' }); Label = 'Admin'; Items = @() }) + @($Pages)
    [void]$sb.AppendLine('<nav class="topic-list ph-topics" aria-label="Pages">')
    foreach ($t in $topics) {
        $raw = [string]$t.Label
        $label = & $e $raw
        $badge = '<span class="topic__badge" aria-hidden="true">' + $(if ($raw) { & $e $raw.Substring(0, 1).ToUpperInvariant() }) + '</span>'
        $head = if ($t.Href) { '<a class="topic__link" href="' + (& $e ([string]$t.Href)) + '">' + $badge + $label + '</a>' } else { '<span class="topic__link">' + $badge + $label + '</span>' }
        [void]$sb.Append('<section class="topic"><h2>' + $head + '</h2>')
        $items = @($t.Items | Where-Object { $_ })
        if ($items.Count) {
            [void]$sb.Append('<ul class="topic__items">')
            foreach ($i in $items) { [void]$sb.Append('<li><a class="topic__item" href="' + (& $e ([string]$i.Href)) + '">' + (& $e ([string]$i.Label)) + '</a></li>') }
            [void]$sb.Append('</ul>')
        }
        [void]$sb.AppendLine('</section>')
    }
    [void]$sb.AppendLine('</nav>')
    [void]$sb.AppendLine('</main>')
    [void]$sb.AppendLine('<script>DKJTheme.settings(document.getElementById("settings"), { label: "Settings", title: "Settings", theme: "Theme", reset: "Reset theme", light: "Light", dark: "Dark", widths: false });</script>')
    # The fit alarm, as the plugin's page shell closes every admin page (#3558).
    [void]$sb.AppendLine((Format-FitAlarmHtml))
    [void]$sb.AppendLine('</body>')
    [void]$sb.AppendLine('</html>')
    return $sb.ToString()
}

function ConvertTo-SpecialistRow {
    <#
        One specialist from its definition file. -Text is the file as read (a subagent definition or a
        persona); -ManualBytes and -LensBytes are the sizes of its manual and this repo's lens, $null where
        there is none. Returns @{ Id; Number; Name; Emoji; Title; Plugin; Form; Enabled; ListingBytes;
        DefinitionBytes; ManualBytes; LensBytes; TotalBytes; AlwaysOn }.

        WHAT EACH PART IS. The listing is a subagent's frontmatter description, which Claude Code puts in
        every session that enables its plugin; a persona has none. The definition is the file without its
        frontmatter: a subagent's system prompt when it is spawned, or a persona's body when it is read --
        and the orchestrator's persona (01-01) is imported on every turn, which is what AlwaysOn says. The
        manual and the lens are read on demand.

        THE DETAIL PAGE'S PARTS (#3551) ride along: Slug, the name lowercased, which is the route segment of
        /plugins/dkj-specialists/<team>/<slug> (the id where the name is not a plain word); Description and Body, the
        listing and the definition as text; and -DefinitionPath, -ManualPath and -LensPath, repo-relative paths
        the page names ('' where there is no such file).
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Id,
        [Parameter(Mandatory = $true)][string]$Plugin,
        [Parameter(Mandatory = $true)][ValidateSet('subagent', 'persona')][string]$Form,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string]$Text,
        [AllowNull()]$ManualBytes,
        [AllowNull()]$LensBytes,
        [bool]$Enabled = $false,
        [AllowEmptyString()][string]$DefinitionPath = '',
        [AllowEmptyString()][string]$ManualPath = '',
        [AllowEmptyString()][string]$LensPath = ''
    )
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $lines = @($Text.Replace("`r`n", "`n").Split("`n"))
    $front = @(); $bodyFrom = 0
    if ($lines.Count -gt 1 -and $lines[0].TrimStart([char]0xFEFF) -eq '---') {
        for ($j = 1; $j -lt $lines.Count; $j++) {
            # An empty block ($j = 1) would make 1..0 a descending range, so it is guarded.
            if ($lines[$j] -eq '---') { if ($j -gt 1) { $front = @($lines[1..($j - 1)]) }; $bodyFrom = $j + 1; break }
        }
    }
    $body = if ($bodyFrom -lt $lines.Count) { ($lines[$bodyFrom..($lines.Count - 1)]) -join "`n" } else { '' }

    # The description: an inline value, or a folded/literal block of the indented lines below it.
    $desc = ''
    for ($k = 0; $k -lt $front.Count; $k++) {
        if ($front[$k] -match '^description:\s*(.*)$') {
            $v = $Matches[1].Trim()
            if ($v -match '^[>|][-+]?$') {
                $parts = @()
                for ($m = $k + 1; $m -lt $front.Count -and $front[$m] -match '^\s+\S|^\s*$'; $m++) { $parts += $front[$m].Trim() }
                $desc = ($parts | Where-Object { $_ }) -join ' '
            } else { $desc = $v.Trim('"', "'") }
            break
        }
    }

    # The name, emoji and title: a subagent says "You are **Name E**, the Title."; a persona's h1 is
    # "# Name E -- the Title (*...*)", with an em dash.
    $who = ''; $title = ''
    if ($Form -eq 'subagent' -and $body -match '(?m)^You are \*\*(.+?)\*\*,\s+(?:the\s+)?([^.]+?)\.') {
        $who = $Matches[1]; $title = $Matches[2]
    } elseif ($body -match ('(?m)^#\s+(.+?)\s+' + [char]0x2014 + '\s+(?:the\s+)?(.+?)\s*$')) {
        $who = $Matches[1]; $title = $Matches[2] -replace '\s*\(\*[^)]*\*\)\s*$', ''
    }
    $title = ($title -replace '\s+', ' ').Trim()
    $name = ($who -split '\s+', 2)[0]
    $emoji = if ($who -match '^\S+\s+(.+)$') { $Matches[1].Trim() } else { '' }
    if (-not $name) { $name = $Id }

    $listing = if ($desc) { [int64]$utf8.GetByteCount($desc) } else { [int64]0 }
    $definition = [int64]$utf8.GetByteCount($body)
    $total = $listing + $definition + $(if ($null -ne $ManualBytes) { [int64]$ManualBytes } else { 0 }) + $(if ($null -ne $LensBytes) { [int64]$LensBytes } else { 0 })
    return @{
        Id = $Id; Number = ($Id -split '-')[-1]; Name = $name; Emoji = $emoji; Title = $title
        Plugin = $Plugin; Form = $Form; Enabled = $Enabled
        ListingBytes = $listing; DefinitionBytes = $definition
        ManualBytes = $(if ($null -ne $ManualBytes) { [int64]$ManualBytes } else { $null })
        LensBytes = $(if ($null -ne $LensBytes) { [int64]$LensBytes } else { $null })
        TotalBytes = $total; AlwaysOn = ($Id -eq '01-01')
        Slug = $(if ($name -cmatch '^[A-Za-z][A-Za-z0-9-]*$') { $name.ToLowerInvariant() } else { $Id })
        Description = $desc; Body = $body.Trim()
        DefinitionPath = $DefinitionPath
        ManualPath = $(if ($null -ne $ManualBytes) { $ManualPath } else { '' })
        LensPath = $(if ($null -ne $LensBytes) { $LensPath } else { '' })
    }
}

function Get-SpecialistPlugins {
    <#
        The specialist plugins -Rows names, each @{ Plugin; Short; Kind; Enabled; Rows; ListingBytes; TotalBytes }, in
        the order the Specialists page listed them (#3550): the core team first, then the add-on teams enabled here,
        then those that are not, by name. Short is the plugin's name without 'dkj-specialists-', the detail page's
        route segment; Rows keeps the order it was handed.
    #>
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]]$Rows)
    $rows = @($Rows | Where-Object { $_ })
    $out = @()
    foreach ($pl in @($rows | ForEach-Object { $_.Plugin } | Select-Object -Unique)) {
        $mine = @($rows | Where-Object { $_.Plugin -eq $pl })
        # Summed by hand: 5.1's Measure-Object -Property does not read a hashtable's keys.
        $listing = [int64]0; $full = [int64]0
        foreach ($r in $mine) { $listing += [int64]$r.ListingBytes; $full += [int64]$r.TotalBytes }
        $out += @{
            Plugin = $pl; Short = ($pl -replace '^dkj-specialists-', '')
            Kind = $(if ($pl -eq 'dkj-specialists-alpha') { 'core team' } elseif ($pl -eq 'dkj-specialists-developers') { 'developers team' } else { 'add-on team' })
            Enabled = [bool]@($mine | Where-Object { $_.Enabled }).Count
            Rows = $mine; ListingBytes = $listing; TotalBytes = $full
        }
    }
    # The two base teams first (#4211): the core team, then the developers team split off it.
    return @($out | Sort-Object @{ Expression = { $_.Plugin -ne 'dkj-specialists-alpha' } }, @{ Expression = { $_.Plugin -ne 'dkj-specialists-developers' } }, @{ Expression = { -not $_.Enabled } }, @{ Expression = { $_.Plugin } })
}

function Format-SpecialistPageHtml {
    <#
        One specialist's own page, /plugins/dkj-specialists/<team>/<slug> (#3551; under its team since the owner's
        October 28, 2026): the trail Home > Plugins > dkj-specialists > team > name; the specialist's tiles (its four parts and the full read, in tokens); a facts card saying what it
        is, when it loads and where each of its files is; its listing; and its definition, folded, because it
        runs to pages. -Row is ConvertTo-SpecialistRow's shape, -Pick Get-SpecialistPlugins' entry for its plugin.
    #>
    param(
        [Parameter(Mandatory = $true)]$Row,
        [Parameter(Mandatory = $true)]$Pick,
        [Parameter(Mandatory = $true)][double]$CharsPerToken,
        [AllowEmptyString()][string]$ReadError = ''
    )
    $e = { param($v) ConvertTo-DashboardText $v }
    $tok = { param($b) if ($null -eq $b) { '--' } elseif ([int64]$b -eq 0) { '--' } else { '~' + (Format-DevNumber ([Math]::Round([double]$b / $CharsPerToken))) } }
    $path = { param($p) if ($p) { '<code>' + (& $e $p) + '</code>' } else { '<span class="note">none</span>' } }
    $r = $Row
    $label = $r.Name + $(if ($r.Emoji) { ' ' + $r.Emoji } else { '' })
    $loads = if ($r.AlwaysOn) { 'Imported on every turn: the orchestrator is always loaded.' }
        elseif ($r.Form -eq 'subagent') { 'Its listing is in every session that enables the plugin; its definition each time it is spawned.' }
        else { 'Read on demand, when a turn hands it the work: a persona has no listing.' }

    $body = New-Object System.Text.StringBuilder
    [void]$body.Append((Format-DevTiles @(
        @{ L = 'Listing'; V = (& $tok $r.ListingBytes) },
        @{ L = 'Definition'; V = (& $tok $r.DefinitionBytes) },
        @{ L = 'Manual'; V = (& $tok $r.ManualBytes) },
        @{ L = 'Lens'; V = (& $tok $r.LensBytes) },
        @{ L = 'Full read'; V = (& $tok $r.TotalBytes) })))
    if ($ReadError) {
        [void]$body.AppendLine('<p class="msg--warn" role="alert">The specialists could not all be read: ' + (& $e $ReadError) + '.</p>')
    }
    if (-not $Pick.Enabled) {
        [void]$body.AppendLine('<p role="status">Its plugin is not enabled in this repo''s <code>.claude/settings.json</code>: no session here carries its listing, and it has no lens here.</p>')
    }
    [void]$body.AppendLine('<div class="grid-2" id="about">')
    [void]$body.AppendLine('<section class="card"><div class="card__head"><h2>What it is</h2></div><dl class="facts">')
    [void]$body.AppendLine('<div><dt>Number</dt><dd>#' + (& $e $r.Number) + ' <span class="note">(' + (& $e $r.Id) + ')</span></dd></div>')
    if ($r.Title) { [void]$body.AppendLine('<div><dt>Title</dt><dd>' + (& $e $r.Title) + '</dd></div>') }
    [void]$body.AppendLine('<div><dt>Plugin</dt><dd><code>' + (& $e $Pick.Plugin) + '</code>, the ' + (& $e $Pick.Kind) + '</dd></div>')
    [void]$body.AppendLine('<div><dt>Form</dt><dd>' + (& $e $r.Form) + '</dd></div>')
    [void]$body.AppendLine('<div><dt>Loads</dt><dd>' + $loads + '</dd></div>')
    [void]$body.AppendLine('</dl></section>')
    [void]$body.AppendLine('<section class="card"><div class="card__head"><h2>Its files</h2></div><dl class="facts">')
    [void]$body.AppendLine('<div><dt>Definition</dt><dd>' + (& $path $r.DefinitionPath) + '</dd></div>')
    [void]$body.AppendLine('<div><dt>Manual</dt><dd>' + (& $path $r.ManualPath) + '</dd></div>')
    [void]$body.AppendLine('<div><dt>Lens</dt><dd>' + (& $path $r.LensPath) + '</dd></div>')
    [void]$body.AppendLine('</dl></section>')
    [void]$body.AppendLine('</div>')
    [void]$body.AppendLine('<div class="grid-2" id="text">')
    [void]$body.AppendLine('<section class="card grid__full"><div class="card__head"><h2>Listing</h2><p class="card__sub">' +
        $(if ($r.Form -eq 'subagent') { 'The description Claude Code puts in every session that enables the plugin' } else { 'A persona has none' }) + '</p></div>' +
        $(if ($r.Description) { '<p>' + (& $e $r.Description) + '</p>' } else { '<p class="note">None.</p>' }) + '</section>')
    [void]$body.AppendLine('<section class="card grid__full"><div class="card__head"><h2>Definition</h2><p class="card__sub">The file without its frontmatter, as the tree holds it now</p></div>' +
        '<details class="more"><summary>Show the definition</summary><pre class="sp-text">' + (& $e $r.Body) + '</pre></details></section>')
    [void]$body.AppendLine('</div>')

    $team = '/plugins/dkj-specialists/' + $Pick.Plugin
    return Format-DevPageHtml -Title $label -Style (Get-SpecialistStyle) -Body $body.ToString() -FooterNote (Get-SpecialistsFooter -CharsPerToken $CharsPerToken) `
        -ParentCrumbs @(@{ Label = 'Plugins'; Href = '/plugins' }, @{ Label = 'dkj-specialists'; Href = '/plugins/dkj-specialists' }, @{ Label = $Pick.Plugin; Href = $team }) `
        -Lead ((& $e $r.Title) + $(if ($r.Title) { ' &middot; ' } else { '' }) + 'a ' + (& $e $r.Form) + ' in the <code>' + (& $e $Pick.Plugin) + '</code> plugin.')
}

function Get-SpecialistStyle {
    <#
        The style the specialist sections and pages add to the dev bar's: an off plugin's card muted, never hidden;
        the specialist grid its own columns, four to a row and stepping down 4 -> 3 -> 2 -> 1, in .grid-3's gap and
        breakpoints, beside the house .card-grid that gives it the group's padding and surface (as the DKJ repos'
        .dr-grid does); and a definition's folded text.
    #>
    return $script:DevBarStyle + "`n" + (@(
        '.sp-card--off { opacity: 0.7; }',
        '.sp-grid { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: var(--spacing-4); }',
        '@media (max-width: 1200px) { .sp-grid { grid-template-columns: repeat(3, minmax(0, 1fr)); } }',
        '@media (max-width: 1000px) { .sp-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); } }',
        '@media (max-width: 760px) { .sp-grid { grid-template-columns: 1fr; } }',
        '.sp-grid > .card { margin-top: 0; }',
        '.sp-text { margin: 0; padding: var(--spacing-3); background: var(--bg-2); color: var(--fg-1); border-radius: var(--spacing-2); font-family: ui-monospace, Consolas, monospace; font-size: var(--text-sm); white-space: pre-wrap; overflow-wrap: anywhere; }'
    ) -join "`n")
}

function Format-SpecialistTeamHtml {
    <#
        The specialists of one team, as its own page on /plugins/dkj-specialists/<team> shows them under the plugin's
        facts (the owner, October 28, 2026: the Specialists pages and the dkj-specialists pages were two doors to the
        same four teams, so they became one). -Pick is Get-SpecialistPlugins' entry for the team; -BaseHref the
        team page's route, under which each specialist's own page sits. One card per specialist, in roster order,
        four to a row (#3551); the table that compares them, estimated tokens with the bytes on hover, largest full
        read first; and what each column means. -ReadError is a warning above them.
    #>
    param(
        [Parameter(Mandatory = $true)]$Pick,
        [Parameter(Mandatory = $true)][double]$CharsPerToken,
        [Parameter(Mandatory = $true)][string]$BaseHref,
        [AllowEmptyString()][string]$ReadError = ''
    )
    $e = { param($v) ConvertTo-DashboardText $v }
    $inv = [Globalization.CultureInfo]::InvariantCulture
    $tok = { param($b) if ($null -eq $b) { '--' } elseif ([int64]$b -eq 0) { '--' } else { '~' + (Format-DevNumber ([Math]::Round([double]$b / $CharsPerToken))) } }
    $rows = @($Pick.Rows | Where-Object { $_ } | Sort-Object @{ Expression = { [int64]$_.TotalBytes }; Descending = $true }, @{ Expression = { $_.Id } })
    $max = if ($rows.Count) { [double]$rows[0].TotalBytes } else { 0 }
    $body = New-Object System.Text.StringBuilder
    if ($ReadError) {
        [void]$body.AppendLine('<p class="msg--warn" role="alert">The specialists could not all be read: ' + (& $e $ReadError) + '.</p>')
    }
    # Its own columns beside the house .card-grid, which gives the group its padding and surface (the house .grid-3
    # is never restyled here); the heading inside it, as a headed group's is, and so each card untitled (#206).
    [void]$body.AppendLine('<div class="card-grid sp-grid" id="cards">')
    [void]$body.AppendLine('<div class="grid__head"><h2>Specialists</h2></div>')
    foreach ($r in @($rows | Sort-Object @{ Expression = { $_.Id } })) {
        $sub = @(('#' + (& $e $r.Number)), $(if ($r.Title) { & $e $r.Title }), (& $e $r.Form), ('full read ' + (& $tok $r.TotalBytes))) |
            Where-Object { $_ }
        [void]$body.AppendLine((Format-AdminCardLinkHtml -Href ($BaseHref + '/' + $r.Slug) -SubHtml ($sub -join ' &middot; ') `
            -Label ($r.Name + $(if ($r.Emoji) { ' ' + $r.Emoji } else { '' })) -Id ('specialist-' + $r.Slug) -Class 'sp-card' -Heading 0))
    }
    if (-not $rows.Count) {
        [void]$body.AppendLine('<section class="card"><p class="note">No specialist was found.</p></section>')
    }
    [void]$body.AppendLine('</div>')
    if (-not $rows.Count) { return $body.ToString() }
    [void]$body.AppendLine('<div class="grid-2" id="specialists">')
    [void]$body.AppendLine('<div class="grid__head"><h2>Context per specialist</h2><p class="card__sub">Estimated tokens, largest full read first; the bar is the full read against the largest one</p></div>')
    [void]$body.AppendLine('<section class="card grid__full">')
    [void]$body.AppendLine('<div class="table-wrap"><table class="table"><thead class="dp-thead"><tr><th class="dp-left">Specialist</th><th>Listing</th><th>Definition</th><th>Manual</th><th>Lens</th><th>Full read</th><th class="dp-left">Against the largest</th></tr></thead><tbody>')
    foreach ($r in $rows) {
        # Muted text, not .badge: the house badge is an 18px circle for one character, and a word in it
        # spills over the text beside it.
        $badges = ' <span class="note">&middot; ' + (& $e $r.Form) + $(if ($r.AlwaysOn) { ' &middot; always-on' } else { '' }) + '</span>'
        $w = $(if ($max -gt 0) { [Math]::Min(100.0, 100.0 * [double]$r.TotalBytes / $max) } else { 0.0 }).ToString('0.##', $inv)
        $label = (& $e $r.Name) + $(if ($r.Emoji) { ' ' + (& $e $r.Emoji) } else { '' })
        # One line per specialist: the title and the badges follow the name inline.
        [void]$body.AppendLine('<tr><td class="dp-left"><strong><a href="' + (& $e $BaseHref) + '/' + (& $e $r.Slug) + '">' + $label + '</a></strong> <span class="note">#' + (& $e $r.Number) +
            $(if ($r.Title) { ' &middot; ' + (& $e $r.Title) } else { '' }) + '</span>' + $badges + '</td>' +
            '<td class="num" title="' + (Format-DevNumber $r.ListingBytes) + ' B">' + (& $tok $r.ListingBytes) + '</td>' +
            '<td class="num" title="' + (Format-DevNumber $r.DefinitionBytes) + ' B">' + (& $tok $r.DefinitionBytes) + '</td>' +
            '<td class="num" title="' + (Format-DevNumber $r.ManualBytes) + ' B">' + (& $tok $r.ManualBytes) + '</td>' +
            '<td class="num" title="' + (Format-DevNumber $r.LensBytes) + ' B">' + (& $tok $r.LensBytes) + '</td>' +
            '<td class="num"><strong>' + (& $tok $r.TotalBytes) + '</strong></td>' +
            '<td class="dp-left"><span class="dp-bar" aria-hidden="true"><span style="width: ' + $w + '%"></span></span></td></tr>')
    }
    [void]$body.AppendLine('</tbody></table></div>')
    [void]$body.AppendLine('</section>')
    [void]$body.AppendLine('</div>')
    # What each column means, under the table it explains.
    [void]$body.AppendLine('<div class="grid-2" id="when">')
    [void]$body.AppendLine('<div class="grid__head"><h2>When each part loads</h2></div>')
    [void]$body.AppendLine('<section class="card grid__full">')
    [void]$body.AppendLine('<dl class="facts">')
    [void]$body.AppendLine('<div><dt>Listing</dt><dd>A subagent''s description. Every session of a repo that enables its plugin carries it, whether the specialist is called or not. A persona has none.</dd></div>')
    [void]$body.AppendLine('<div><dt>Definition</dt><dd>The file without its frontmatter: a subagent''s system prompt each time it is spawned, or a persona''s body when it is read. The orchestrator''s persona is imported on every turn.</dd></div>')
    [void]$body.AppendLine('<div><dt>Manual</dt><dd>The portable playbook, read on demand.</dd></div>')
    [void]$body.AppendLine('<div><dt>Lens</dt><dd>This repo''s own lens, read on demand. A plugin not enabled here has none.</dd></div>')
    [void]$body.AppendLine('<div><dt>Full read</dt><dd>All four together: what a specialist costs when everything about it is in context.</dd></div>')
    [void]$body.AppendLine('</dl>')
    [void]$body.AppendLine('</section>')
    [void]$body.AppendLine('</div>')
    return $body.ToString()
}

function Get-SpecialistsFooter {
    <# Where the specialists' figures come from, at -CharsPerToken: the footer of every page that shows them. #>
    param([Parameter(Mandatory = $true)][double]$CharsPerToken)
    $factor = $CharsPerToken.ToString('0.00', [Globalization.CultureInfo]::InvariantCulture)
    return 'The specialists are read from this checkout''s <code>plugins/dkj-specialists/</code> and <code>.dkj/dkj-specialists/lenses/</code> on every request. Bytes are measured (hover a cell); tokens are an estimate at ' + $factor + ' characters per token, the factor in <code>scripts/lib/measure-context-lib.ps1</code>.'
}

# The anatomy note's place inside the lifehub vault (#4713, moved under #5243): one constant for the path and the footer.
$script:SpecialistAnatomyNoteRel = 'claude/plugins/Specialist-anatomie.md'

function Get-SpecialistAnatomyNotePath {
    <#
        Pure: where the anatomy wiki note lives (#4713). The lifehub vault is found the way the lifehub repo's own
        vault scripts find it (scripts/vault/lib.mjs there): LIFEHUB_VAULT when it is set, else the Obsidian vault
        under the user's Documents folder. The note is $script:SpecialistAnatomyNoteRel in it: the vault's machine
        folder since December 17, 2026 (#5243; it was dave/Dossiers/ until the owner's folder was replaced). The page
        footer names the same constant, so the two cannot drift. No path is stored in this public repo beyond that
        folder convention; -VaultEnv and -UserHome are passed in, so a test reads neither the real environment nor
        the real home.
    #>
    param([AllowEmptyString()][string]$VaultEnv = '', [Parameter(Mandatory = $true)][string]$UserHome)
    $vault = if ($VaultEnv -and $VaultEnv.Trim()) { $VaultEnv.Trim() } else { Join-Path $UserHome 'Documents\Obsidian\dkj-solutions\dkj-lifehub' }
    return Join-Path $vault ($script:SpecialistAnatomyNoteRel -replace '/', '\')
}

function Format-SpecialistAnatomyPageHtml {
    <#
        The wiki page on what one specialist is built from (#4713), at /plugins/dkj-specialists/anatomy under the
        Plugins and dkj-specialists crumbs. ONE SOURCE (the owner, December 2, 2026): the text is a note in the owner's
        Obsidian vault, never a copy in this repo, and this page is only its rendering, so the two cannot drift. -Path is
        that note (Get-SpecialistAnatomyNotePath), read on every request. Its frontmatter, its '# ' title and its opening
        status quote go (ConvertTo-AdminLensBody, Split-AdminLensIntro), and each '## ' section becomes a card of its
        own in a .grid-3, the first one across the whole row: the brand book's density rule (blocks side by side, one
        screen at the full width, no lead). Each card's markdown is drawn by the house's one renderer in the browser,
        its raw text kept in a <noscript>, and a rendered table stacks on a narrow card (.table-wrap--stack, #4129). A
        note that cannot be read (no vault on this machine) is a warning on the page naming LIFEHUB_VAULT, never a 500,
        and the warning names no path, so no home folder reaches the page.
    #>
    param([Parameter(Mandatory = $true)][string]$Path)
    $e = { param($v) ConvertTo-GeneralPageText $v }
    $crumbs = @(@{ Label = 'Plugins'; Href = '/plugins' }, @{ Label = 'dkj-specialists'; Href = '/plugins/dkj-specialists' })
    $foot = 'Read on every request from the note <code>' + $script:SpecialistAnatomyNoteRel + '</code> in the lifehub vault, the one source: change the text there, never here.'
    $style = '.an-card > * + *, .an-body > * + * { margin-top: var(--spacing-3); }' + "`n" +
        '.an-body li + li { margin-top: var(--spacing-1); }' + "`n" +
        '.an-body pre { overflow-x: auto; }' + "`n" +
        '.an-body .table td, .an-body .table th { white-space: normal; vertical-align: top; }'
    try {
        $utf8 = New-Object System.Text.UTF8Encoding($false)
        $text = [System.IO.File]::ReadAllText($Path, $utf8) -replace "`r`n", "`n"
        $renderer = [System.IO.File]::ReadAllText($script:MarkdownRendererPath, $utf8)
    } catch {
        $warn = '<p class="msg--warn" role="alert">The vault note could not be read on this machine. Set LIFEHUB_VAULT to the lifehub vault''s folder, or keep it at Documents\Obsidian\dkj-solutions\dkj-lifehub.</p>'
        return Format-DevPageHtml -Title 'Specialist-anatomie' -Lead '' -Body $warn -FooterNote $foot -ParentCrumbs $crumbs
    }
    $parts = Split-AdminLensIntro -Text (ConvertTo-AdminLensBody -Text $text)
    # One section per '## ' heading, outside code fences (the tree's one fence tracker, fence-lib, #2536), its
    # heading kept apart from its body.
    $sections = New-Object System.Collections.Generic.List[object]
    $fence = ''
    foreach ($line in ([string]$parts.Body -split "`n")) {
        $was = Resolve-FenceState -Line $line -Fence $fence; $fence = Get-NextFenceState -Line $line -Fence $fence -AnyIndent
        if (-not ($was -or $fence) -and $line -cmatch '^## (.+)$') {
            $sections.Add(@{ Title = $Matches[1].Trim(); Lines = (New-Object System.Collections.Generic.List[string]) })
            continue
        }
        if ($sections.Count) { $sections[$sections.Count - 1].Lines.Add($line) }
    }
    $body = New-Object System.Text.StringBuilder
    [void]$body.AppendLine('<div class="grid-3" id="anatomy">')
    $mds = @()
    for ($i = 0; $i -lt $sections.Count; $i++) {
        $s = $sections[$i]
        $md = ($s.Lines -join "`n").Trim()
        $mds += $md
        $full = if ($i -eq 0) { ' grid__full' } else { '' }
        [void]$body.AppendLine('<section class="card an-card' + $full + '"><h2>' + (& $e $s.Title) + '</h2><div class="an-body" id="an-' + $i +
            '"><noscript><pre tabindex="0"><code>' + (& $e $md) + '</code></pre></noscript></div></section>')
    }
    if (-not $sections.Count) { [void]$body.AppendLine('<section class="card grid__full"><p class="note">The vault note holds no section.</p></section>') }
    [void]$body.AppendLine('</div>')
    $json = (ConvertTo-Json -InputObject ([ordered]@{ sections = @($mds) }) -Compress -Depth 3) -replace '<', ('\' + 'u003c')
    [void]$body.AppendLine('<script type="application/json" id="an-md">' + $json + '</script>')
    [void]$body.AppendLine("<script>`n(function () {`n  'use strict';`n" + $renderer.TrimEnd() + "`n" +
        "  JSON.parse(document.getElementById('an-md').textContent).sections.forEach(function (md, i) {`n" +
        "    var el = document.getElementById('an-' + i);`n" +
        "    el.innerHTML = renderMd(md);`n" +
        "    [].forEach.call(el.querySelectorAll('.table-wrap'), function (w) { w.classList.add('table-wrap--stack'); });`n" +
        "  });`n})();`n</script>")
    return Format-DevPageHtml -Title 'Specialist-anatomie' -Lead '' -Style $style -Body $body.ToString() -FooterNote $foot -ParentCrumbs $crumbs
}

function Resolve-SpecialistsRedirect {
    <#
        Where an old Specialists address now lives (the owner, October 28, 2026): /specialists is the teams' page,
        /specialists/<short> a team's page and /specialists/<short>/<slug> a specialist's, all under
        /plugins/dkj-specialists. Anything else -- not a Specialists address -- is ''. The server answers a hit with a
        303, so an old link or bookmark still lands; a team or specialist that does not exist is the new page's 404.
    #>
    param([AllowEmptyString()][string]$Path)
    if ($Path -cnotmatch '^/specialists(?:/([a-z0-9-]+)(?:/([a-z0-9-]+))?)?/?\z') { return '' }
    $to = '/plugins/dkj-specialists'
    if ($Matches[1]) { $to += '/dkj-specialists-' + $Matches[1] }
    if ($Matches[2]) { $to += '/' + $Matches[2] }
    return $to
}

function Resolve-MarketplaceRedirect {
    <#
        Where an old Marketplace address now lives: /marketplace and everything under it, the same levels kept
        under /plugins (#4011, November 12, 2026). The pages were /plugins until Maikel moved them to /marketplace on
        October 30, 2026 so the url would follow the h1; #4011 moves url and h1 back together, so that rule still
        holds. Four levels, so the brand book's token pages (/marketplace/dkj-repo-workflow/dkj-brandbook/tokens/<group>)
        land too. Anything else is ''. The server answers a hit with a 303, so an old link or bookmark still lands,
        and so does the address a released Admin sends the house style to.
    #>
    param([AllowEmptyString()][string]$Path)
    if ($Path -cnotmatch '^/marketplace((?:/[a-z0-9-]+){0,4})/?\z') { return '' }
    return '/plugins' + $Matches[1]
}

function Resolve-MarketplaceAddress {
    <#
        The levels a /plugins address names, as Format-MarketplacePluginsPageHtml takes them: @{ Group; Plugin;
        Specialist }, each '' where the address does not reach it, or $null for no /plugins address at all.
        /plugins/dkj-specialists alone is the teams' group page, never a plugin of that name -- the address the
        add-ons' move (October 30, 2026) briefly turned into a 404.
    #>
    param([AllowEmptyString()][string]$Path)
    if ($Path -cnotmatch '^/plugins(?:/([a-z0-9-]+)(?:/([a-z0-9-]+)(?:/([a-z0-9-]+))?)?)?/?\z') { return $null }
    $first = [string]$Matches[1]; $second = [string]$Matches[2]
    $group = if ($second -or $first -ceq 'dkj-specialists') { $first } else { '' }
    return @{ Group = $group; Plugin = $(if ($group) { $second } else { $first }); Specialist = [string]$Matches[3] }
}

function Resolve-ProductHouseStyleRequest {
    <#
        The house style's specimens on the product (Maikel, October 31, 2026), named after the brand book whose files
        they document: /plugins/dkj-repo-workflow/dkj-brandbook is @{ Section = '' },
        /plugins/dkj-repo-workflow/dkj-brandbook/<section> @{ Section = '<section>' }, anything else $null. Asked before
        Resolve-MarketplaceAddress, which would read 'dkj-brandbook' as a plugin's name.
    #>
    param([AllowEmptyString()][string]$Path)
    # A token group is one slug below the Tokens section, /plugins/dkj-repo-workflow/dkj-brandbook/tokens/<group>, and
    # comes back as @{ Section = 'tokens'; Token = '<group>' }; every other address carries Token ''.
    if ($Path -cmatch '^/plugins/dkj-repo-workflow/dkj-brandbook/tokens/([a-z][a-z-]{0,39})/?\z') { return @{ Section = 'tokens'; Token = [string]$Matches[1] } }
    if ($Path -cnotmatch '^/plugins/dkj-repo-workflow/dkj-brandbook(?:/([a-z][a-z-]{0,39}))?/?\z') { return $null }
    return @{ Section = [string]$Matches[1]; Token = '' }
}

# The token groups the brand book's overview opens on, each a card under its Tokens heading (Maikel, October 31,
# 2026): which of the Tokens section's specimen cards each one shows, by the card's own h3 title. A card of that
# section named by no group is a defect the suite holds against the real specimens.
# The overview's sections after Tokens fall under two h2s (Maikel, November 1, 2026): Preview holds the sections that
# show the whole style at once, the themes; every other section is a component and falls under Components, so a section
# added to specimens.html lands there without an edit here. A section a token group shows (a heading's Section, the type
# on the Text page since November 1, 2026) is on neither: its cards live on that group's page (Maikel).
$script:ProductBrandbookPreviewSections = @('themes')

# A group may set its cards under h2s of its own, -Headings, each naming its cards; its Cards are then those, in order.
# Color does (Maikel, October 31, 2026): Theme holds the 60-30-10 rule's three shares, and Graphs & Status the series
# slots and the status and direction colours, one heading since Maikel merged the two (November 1, 2026).
$script:ProductBrandbookTokenGroups = @(
    @{ Slug = 'color'; Label = 'Color'; Cards = @('60', '30', '10', 'Graphs', 'Status')
        Headings = @(
            @{ Label = 'Theme'; Cards = @('60', '30', '10') }
            @{ Label = 'Graphs & Status'; Cards = @('Graphs', 'Status') }
        ) }
    # The sizes and the one face token apart from them (Maikel, November 1, 2026), under an h2 Tokens, and the Text
    # section's own cards under an h2 Components: a heading with a Section shows all of that section's cards.
    @{ Slug = 'text'; Label = 'Text'; Cards = @('Font size', 'Font family', 'Font weight')
        Headings = @(
            @{ Label = 'Tokens'; Cards = @('Font size', 'Font family', 'Font weight') }
            @{ Label = 'Components'; Section = 'text' }
        ) }
    # Radius, spacing and size were a group each, one specimen apiece: a page load for a single scale. They are one
    # group, Scale, since #4009 (finding F6 of #4002's wireframe), each still under an h2 of its own; their old
    # addresses redirect here (Resolve-ProductHouseStyleRedirect).
    @{ Slug = 'scale'; Label = 'Scale'; Cards = @('Radius', 'Spacing scale', 'Sizes and elevation')
        Headings = @(
            @{ Label = 'Radius'; Cards = @('Radius') }
            @{ Label = 'Spacing'; Cards = @('Spacing scale') }
            @{ Label = 'Size'; Cards = @('Sizes and elevation') }
        ) }
)

# What each token group's overview card previews (#4009, finding F2: a card showed a count, not its content): the
# group's own tokens drawn small, every value a var() so the theme switcher re-renders them.
$script:ProductBrandbookTokenPreviews = @{
    color = @('--primary', '--primary-muted', '--bg-1', '--bg-2', '--bg-3', '--bg-4', '--fg-1', '--graph-1', '--graph-2', '--graph-3')
    text  = @('--text-xs', '--text-sm', '--text-base', '--text-h3', '--text-h2', '--text-h1')
    scale = @('--radius-1', '--radius-2', '--radius-3', '--radius-pill')
}

function Get-ProductBrandbookTokenCards {
    <#
        The Tokens section's specimen cards, cut at their column-2 <section class="card..."> / </section> lines:
        @( @{ Title; Html } ) in the file's order, Title as text. -Inner is that section's Inner from
        Split-HouseStyleSpecimens. Read, never written: specimens.html stays the single source.
    #>
    param([AllowEmptyString()][string]$Inner = '')
    $cards = @()
    foreach ($m in [regex]::Matches($Inner, '(?ms)^  <section class="card[^"]*">.*?^  </section>\r?$')) {
        $t = [regex]::Match($m.Value, '<h3>([^<]+)</h3>')
        $cards += @{ Title = $(if ($t.Success) { [System.Net.WebUtility]::HtmlDecode($t.Groups[1].Value) } else { '' }); Html = $m.Value }
    }
    return $cards
}

function Resolve-ProductHouseStyleRedirect {
    <#
        Where the specimens' first product address now lives: /plugins/dkj-policy/house-style[/<section>] until
        the page took the brand book's name (Maikel, October 31, 2026), and the address a released Admin still
        sends them to. '' for any other path. Every address under /plugins/dkj-policy/, the plugin's name until
        #4209, is read as the same address under /plugins/dkj-repo-workflow/ (#4235): a released Admin links it,
        and a page that exists under the new name is a redirect to it.
    #>
    param([AllowEmptyString()][string]$Path)
    if ($Path -cmatch '^/plugins/dkj-policy(/.*)\z') {
        $renamed = '/plugins/dkj-repo-workflow' + $Matches[1]
        $to = Resolve-ProductHouseStyleRedirect -Path $renamed
        if ($to) { return $to }
        if (Resolve-ProductHouseStyleRequest -Path $renamed) { return $renamed }
        return ''
    }
    # THE TOKENS SECTION HAS NO PAGE OF ITS OWN (Maikel, November 1, 2026): its groups each have one, and the overview
    # opens on them, so /tokens -- under either name, and the address a released Admin sends -- lands there.
    if ($Path -cmatch '^/plugins/dkj-repo-workflow/(?:dkj-brandbook|house-style)/tokens/?\z') { return '/plugins/dkj-repo-workflow/dkj-brandbook#tokens' }
    # Radius, Spacing and Size are one group, Scale, since #4009: an old link lands on its card there.
    $merged = @{ radius = 's-radius'; spacing = 's-spacing-scale'; size = 's-sizes-and-elevation' }
    if ($Path -cmatch '^/plugins/dkj-repo-workflow/dkj-brandbook/tokens/(radius|spacing|size)/?\z') { return '/plugins/dkj-repo-workflow/dkj-brandbook/tokens/scale#' + $merged[$Matches[1]] }
    if ($Path -cnotmatch '^/plugins/dkj-repo-workflow/house-style(?:/([a-z][a-z-]{0,39}))?/?\z') { return '' }
    return '/plugins/dkj-repo-workflow/dkj-brandbook' + $(if ($Matches[1]) { '/' + $Matches[1] })
}

function ConvertTo-BrandbookAnchor {
    <#
        A specimen's anchor on its page, from its title (#4009): 's-' and the title lowercased, every run of other
        characters one hyphen. The overview's search and its name chips link to it, and the page writes it, through this
        one function, so the two cannot drift.
    #>
    param([AllowEmptyString()][string]$Title = '')
    $slug = ([regex]::Replace($Title.ToLowerInvariant(), '[^a-z0-9]+', '-')).Trim('-')
    return 's-' + $(if ($slug) { $slug } else { 'specimen' })
}

function Add-BrandbookSpecimenAnchors {
    <#
        -Html, a page's block of specimen cards, with an id on every column-2 card that has none (#4009), so a search
        result or a name chip opens the page at that specimen rather than at its top (B2 of #4002's wireframe). Returns
        @{ Html; Items }, Items @( @{ Title; Id; Classes } ) in page order: Title as text, a badge in the h3 left out;
        Classes the card's own class names, space-joined, for the overview's search. A title met twice on one page gets
        -2, -3. Read, never written: specimens.html stays the single source.
    #>
    param([AllowEmptyString()][string]$Html = '')
    $items = New-Object System.Collections.ArrayList
    $seen = @{}
    $out = [regex]::Replace($Html, '(?ms)^  <section class="card([^"]*)"(?: id="([^"]+)")?>(.*?)</section>(?=\r?$)', [System.Text.RegularExpressions.MatchEvaluator]{
        param($m)
        $h = [regex]::Match($m.Groups[3].Value, '<h3>(.*?)</h3>')
        $title = ''
        if ($h.Success) {
            $t = [regex]::Replace($h.Groups[1].Value, '<span class="badge[^"]*">.*?</span>', '')
            $title = [System.Net.WebUtility]::HtmlDecode([regex]::Replace($t, '<[^>]+>', '')).Trim()
        }
        # A card that names its own id keeps it, and is still a specimen of the page.
        $own = $m.Groups[2].Success
        $id = if ($own) { $m.Groups[2].Value } else { ConvertTo-BrandbookAnchor $title }
        if (-not $own) { if ($seen.ContainsKey($id)) { $seen[$id] = $seen[$id] + 1; $id = $id + '-' + $seen[$id] } else { $seen[$id] = 1 } }
        $classes = @([regex]::Matches($m.Value, 'class="([^"]+)"') | ForEach-Object { $_.Groups[1].Value -split '\s+' } |
            Where-Object { $_ -and $_ -cnotmatch '^(card|spec-)' } | Sort-Object -Unique)
        [void]$items.Add(@{ Title = $title; Id = $id; Classes = ($classes -join ' ') })
        if ($own) { return $m.Value }
        $open = '  <section class="card' + $m.Groups[1].Value + '">'
        return '  <section class="card' + $m.Groups[1].Value + '" id="' + $id + '">' + $m.Value.Substring($open.Length)
    })
    return @{ Html = $out; Items = @($items) }
}

function Get-ProductBrandbookGroupBlock {
    <#
        A token group's cards as its page sets them: under the group's own h2s where it has -Headings (a heading with a
        Section shows all of that section's cards, in that section's grid), otherwise in the Tokens section's grid.
        $null when the file no longer holds every card the group names, or a heading's section is gone: a 404.
    #>
    param([Parameter(Mandatory = $true)][hashtable]$Group, [AllowEmptyCollection()][object[]]$All = @(),
        [Parameter(Mandatory = $true)][hashtable]$Split, [string]$TokensGrid = 'grid-2')
    $picked = @(foreach ($title in $Group.Cards) { $All | Where-Object { $_.Title -ceq $title } | Select-Object -First 1 })
    if ($picked.Count -ne @($Group.Cards).Count) { return $null }
    if (-not $Group.ContainsKey('Headings')) {
        return '<div class="' + $TokensGrid + '">' + "`n" + (($picked | ForEach-Object { $_.Html }) -join "`n`n") + "`n" + '</div>'
    }
    $blocks = @()
    foreach ($h in $Group.Headings) {
        if ($h.ContainsKey('Section')) {
            $sec = @($Split.Sections | Where-Object { $_.Slug -ceq $h.Section }) | Select-Object -First 1
            $html = if ($sec) { @(Get-ProductBrandbookTokenCards -Inner $sec.Inner | ForEach-Object { $_.Html }) } else { @() }
            if (-not $html.Count) { return $null }
            $grid = $sec.Grid
        } else {
            $html = @(foreach ($title in $h.Cards) { ($picked | Where-Object { $_.Title -ceq $title } | Select-Object -First 1).Html })
            $grid = $TokensGrid
        }
        $blocks += '<div class="' + $grid + '">' + "`n" + '  <div class="grid__head"><h2>' + (ConvertTo-GeneralPageText $h.Label) + '</h2></div>' + "`n`n" + ($html -join "`n`n") + "`n" + '</div>'
    }
    return $blocks -join "`n`n"
}

function Get-ProductBrandbookPages {
    <#
        Every page of the brand book below its overview, in the order its previous / next bar walks them (#4009, C1.4
        of #4002's wireframe): the token groups, then every component section, then the themes, the order the overview
        shows them in. @( @{ Slug; Label; Lead; Href; Group; Token; Html; Items } ): Html is the page's cards, anchored
        (Add-BrandbookSpecimenAnchors), Items its specimens, Group the overview heading it sits under (Tokens,
        Components or Themes), Token whether it is a token group. A token group whose cards the file no longer holds
        is left out, so its page is a 404. A section a group shows (Text) is no page of the walk: its cards are on that
        group's page. -Split is Split-HouseStyleSpecimens'.
    #>
    param([Parameter(Mandatory = $true)][hashtable]$Split)
    $base = '/plugins/dkj-repo-workflow/dkj-brandbook'
    $pages = @()
    $tokens = @($Split.Sections | Where-Object { $_.Slug -ceq 'tokens' }) | Select-Object -First 1
    if ($tokens) {
        $all = @(Get-ProductBrandbookTokenCards -Inner $tokens.Inner)
        foreach ($g in $script:ProductBrandbookTokenGroups) {
            $block = Get-ProductBrandbookGroupBlock -Group $g -All $all -Split $Split -TokensGrid $tokens.Grid
            if ($null -eq $block) { continue }
            $a = Add-BrandbookSpecimenAnchors -Html $block
            $lead = if ($g.ContainsKey('Headings')) { @($g.Headings | ForEach-Object { $_.Label }) -join ', ' } else { $g.Cards -join ', ' }
            $pages += @{ Slug = $g.Slug; Label = $g.Label; Lead = (ConvertTo-GeneralPageText $lead); Href = $base + '/tokens/' + $g.Slug
                Group = 'Tokens'; Token = $true; Html = $a.Html; Items = @($a.Items) }
        }
    }
    $absorbed = @($script:ProductBrandbookTokenGroups | Where-Object { $_.ContainsKey('Headings') } | ForEach-Object { $_.Headings } | Where-Object { $_.ContainsKey('Section') } | ForEach-Object { $_.Section })
    $rest = @($Split.Sections | Where-Object { $_.Slug -cne 'tokens' -and $absorbed -cnotcontains $_.Slug })
    $ordered = @($rest | Where-Object { $script:ProductBrandbookPreviewSections -cnotcontains $_.Slug }) + @($rest | Where-Object { $script:ProductBrandbookPreviewSections -ccontains $_.Slug })
    foreach ($s in $ordered) {
        $a = Add-BrandbookSpecimenAnchors -Html $s.Inner
        $pages += @{ Slug = $s.Slug; Label = $s.Title; Lead = $s.Sub; Href = $base + '/' + $s.Slug
            Group = $(if ($script:ProductBrandbookPreviewSections -ccontains $s.Slug) { 'Themes' } else { 'Components' }); Token = $false
            Html = '<div class="' + $s.Grid + '">' + "`n" + $a.Html + '</div>'; Items = @($a.Items) }
    }
    return $pages
}

function Format-BrandbookBarHtml {
    <#
        The bar every brand book page opens on (#4009), sticky so it stays in reach while the cards scroll (B4): the
        provenance chip first (B1.2, finding F7 -- which tree is this?), and on the overview (-Overview) the search
        over every specimen and class name (B1.4), a jump chip per group (B1.5) and the theme switcher (B1.3), which
        a phone leaves to the header's settings. -Provenance is the branch and commit the server read, escaped here.
    #>
    param([AllowEmptyString()][string]$Provenance = '', [switch]$Overview, [AllowEmptyString()][string]$ThemesHref = '')
    $e = { param($v) ConvertTo-GeneralPageText $v }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append('<div class="bb-bar">')
    if ($Provenance) {
        [void]$sb.Append('<span class="chip bb-prov" title="Read from this checkout on every request, uncommitted files included">working tree &middot; ' + (& $e $Provenance) + '</span>')
    }
    if ($Overview) {
        [void]$sb.Append('<div class="nav-search" role="search"><input id="bb-q" class="nav-search__input" type="search" placeholder="Search specimens and class names" aria-label="Search the brand book''s specimens and class names" autocomplete="off"><kbd class="nav-search__key">/</kbd></div>')
        [void]$sb.Append('<nav class="bb-jump" aria-label="Groups"><a class="chip" href="#tokens">Tokens</a><a class="chip" href="#components">Components</a>')
        if ($ThemesHref) { [void]$sb.Append('<a class="chip" href="' + (& $e $ThemesHref) + '">Themes</a>') }
        [void]$sb.Append('</nav>')
        [void]$sb.Append('<details class="bb-theme"><summary class="btn">Theme</summary><div class="bb-theme__panel" id="bb-picker"></div></details>')
    }
    [void]$sb.AppendLine('</div>')
    return $sb.ToString()
}

function Format-BrandbookWalkHtml {
    <#
        The previous / next bar of a brand book page (#4009, C1.4 of #4002's wireframe, finding F3): the page before
        and after this one in Get-ProductBrandbookPages' order and its position, "6 of 14", so walking every group
        after a change is one button per page. '' for an -Index outside the walk.
    #>
    param([AllowEmptyCollection()][object[]]$Pages = @(), [int]$Index = -1)
    $n = @($Pages).Count
    if ($Index -lt 0 -or $Index -ge $n) { return '' }
    $e = { param($v) ConvertTo-GeneralPageText $v }
    $prev = if ($Index -gt 0) { '<a class="btn" rel="prev" href="' + (& $e $Pages[$Index - 1].Href) + '">&larr; ' + (& $e $Pages[$Index - 1].Label) + '</a>' } else { '<span></span>' }
    $next = if ($Index -lt $n - 1) { '<a class="btn" rel="next" href="' + (& $e $Pages[$Index + 1].Href) + '">' + (& $e $Pages[$Index + 1].Label) + ' &rarr;</a>' } else { '<span></span>' }
    return '<nav class="bb-walk" aria-label="Brand book pages">' + $prev + '<span class="note">' + ($Index + 1) + ' of ' + $n + '</span>' + $next + '</nav>' + "`n"
}

function Get-BrandbookTokenPreviewHtml {
    <# A token group's card preview (#4009, F2): its tokens drawn small, each a var() so a theme switch redraws it. '' for a group without one. #>
    param([AllowEmptyString()][string]$Slug = '')
    if (-not $script:ProductBrandbookTokenPreviews.ContainsKey($Slug)) { return '' }
    $marks = foreach ($t in $script:ProductBrandbookTokenPreviews[$Slug]) {
        switch ($Slug) {
            'color' { '<span class="bb-dot" style="background: var(' + $t + ')" title="' + $t + '"></span>' }
            # The prefix is written out, so the house-style gate reads a type-scale step here (its [type] check).
            'text'  { '<span style="font-size: var(--text-' + ($t -replace '^--text-', '') + ')" title="' + $t + '">Aa</span>' }
            'scale' { '<span class="bb-radius" style="border-radius: var(' + $t + ')" title="' + $t + '"></span>' }
        }
    }
    return '<div class="bb-preview" aria-hidden="true">' + ($marks -join '') + '</div>'
}

function Format-BrandbookGroupCardHtml {
    <#
        One page of the brand book as an overview card (#4009, B1.7): its name linking the page, how many specimens
        it holds, a preview where it is a token group, and a chip per specimen linking straight to it on that page.
        Not Format-AdminCardLinkHtml's card link: that card is one <a>, and these chips are links of their own (#3610).
    #>
    param([Parameter(Mandatory = $true)][hashtable]$Page)
    $e = { param($v) ConvertTo-GeneralPageText $v }
    $n = @($Page.Items).Count
    $names = foreach ($it in @($Page.Items | Where-Object { $_.Title })) { '<a class="chip" href="' + (& $e ($Page.Href + '#' + $it.Id)) + '">' + (& $e $it.Title) + '</a>' }
    return '<section class="card bb-card" id="g-' + (& $e $Page.Slug) + '"><div class="card__head"><h3><a href="' + (& $e $Page.Href) + '">' + (& $e $Page.Label) + '</a></h3>' +
        '<p class="card__sub">' + $(if ($n -eq 1) { '1 specimen' } else { [string]$n + ' specimens' }) + '</p></div>' +
        $(if ($Page.Token) { Get-BrandbookTokenPreviewHtml -Slug $Page.Slug } else { '' }) +
        '<p class="bb-names">' + ($names -join '') + '</p></section>'
}

function Get-BrandbookPageStyle {
    <# The brand book pages' own layer (#4009): the bar, the walk, the cards' previews and chips. House tokens only. #>
    return @'
.bb-bar { position: sticky; top: 0; z-index: 2; display: flex; flex-wrap: wrap; align-items: center; gap: var(--spacing-2); margin-bottom: var(--spacing-4); padding: var(--spacing-2) 0; background: var(--bg-1); border-bottom: 1px solid var(--bg-3); }
.bb-bar .nav-search { flex: 1 1 var(--spacing-64); margin: 0; }
.bb-jump { display: flex; flex-wrap: wrap; gap: var(--spacing-1); }
.bb-prov { min-width: 0; overflow-wrap: anywhere; }
#bb-count:empty { display: none; }
.bb-bar + .bb-walk { margin-top: 0; }
.bb-jump .chip, .bb-names .chip { text-decoration: none; }
.bb-theme { position: relative; }
.bb-theme > summary { list-style: none; cursor: pointer; }
.bb-theme > summary::-webkit-details-marker { display: none; }
.bb-theme__panel { position: absolute; right: 0; top: calc(100% + var(--spacing-1)); z-index: 3; width: max-content; max-width: 90vw; padding: var(--spacing-3); background: var(--bg-1); border: 1px solid var(--bg-3); border-radius: var(--radius-2); }
.bb-walk { display: flex; align-items: center; justify-content: space-between; gap: var(--spacing-2); margin: var(--spacing-4) 0; }
.bb-preview { display: flex; flex-wrap: wrap; align-items: flex-end; gap: var(--spacing-2); margin-top: var(--spacing-2); }
.bb-dot { display: block; width: var(--spacing-5); height: var(--spacing-5); border: 1px solid var(--primary-muted); border-radius: var(--radius-1); }
.bb-radius { display: block; width: var(--spacing-7); height: var(--spacing-7); border: 2px solid var(--primary); }
.bb-names { display: flex; flex-wrap: wrap; gap: var(--spacing-1); margin-top: var(--spacing-3); font-size: var(--text-xs); }
.bb-results { display: grid; gap: var(--spacing-2); margin: 0; padding: 0; list-style: none; }
.spec-page [id^="s-"] { scroll-margin-top: var(--spacing-20); }
.spec-page [id^="s-"]:target { outline: 2px solid var(--primary-muted); outline-offset: 2px; }
@media (max-width: 600px) { .bb-theme { display: none; } }
'@
}

function Get-BrandbookOverviewScript {
    <#
        The overview's search (#4009, B2 and B3 of #4002's wireframe): it filters as you type over the specimen index
        the page carries, says how many matches in how many groups, and Escape clears it; '/' focuses it. Nothing
        matching shows the query, a way to clear it and to browse the groups, and the closest specimen name where one
        is within two typos. It also mounts the theme switcher (window.DKJTheme.picker, house-theme.js).
    #>
    return @'
<script>
(function () {
  var slot = document.getElementById('bb-picker');
  if (slot && window.DKJTheme && window.DKJTheme.picker) window.DKJTheme.picker(slot, { light: 'Light', dark: 'Dark' });
  var q = document.getElementById('bb-q'), src = document.getElementById('bb-index');
  if (!q || !src) return;
  var idx = JSON.parse(src.textContent || '[]');
  var grid = document.getElementById('bb-grid'), res = document.getElementById('bb-results'), list = document.getElementById('bb-list');
  var count = document.getElementById('bb-count'), empty = document.getElementById('bb-empty'), eq = document.getElementById('bb-empty-q');
  var sugRow = document.getElementById('bb-suggest-row'), sug = document.getElementById('bb-suggest');
  function lev(a, b) {
    var p = [], i, j, c;
    for (j = 0; j <= b.length; j++) p[j] = j;
    for (i = 1; i <= a.length; i++) {
      c = [i];
      for (j = 1; j <= b.length; j++) c[j] = Math.min(p[j] + 1, c[j - 1] + 1, p[j - 1] + (a.charAt(i - 1) === b.charAt(j - 1) ? 0 : 1));
      p = c;
    }
    return p[b.length];
  }
  function closest(s) {
    var best = '', d = 3;
    idx.forEach(function (x) {
      x.t.toLowerCase().split(/[^a-z0-9-]+/).concat(x.c.split(' ')).forEach(function (w) {
        if (!w) return;
        var k = lev(s, w);
        if (k < d) { d = k; best = w; }
      });
    });
    return best;
  }
  function run() {
    var raw = q.value.trim(), s = raw.toLowerCase();
    if (!s) { grid.hidden = false; res.hidden = true; empty.hidden = true; count.textContent = ''; return; }
    var hits = idx.filter(function (x) { return x.t.toLowerCase().indexOf(s) >= 0 || x.c.indexOf(s) >= 0; });
    var groups = {};
    list.textContent = '';
    hits.forEach(function (x) {
      groups[x.g] = 1;
      var li = document.createElement('li'), a = document.createElement('a'), n = document.createElement('span');
      a.href = x.h; a.textContent = x.t; n.className = 'note'; n.textContent = ' ' + x.g;
      li.appendChild(a); li.appendChild(n); list.appendChild(li);
    });
    var g = Object.keys(groups).length;
    grid.hidden = true;
    res.hidden = !hits.length;
    empty.hidden = !!hits.length;
    count.textContent = hits.length ? hits.length + (hits.length === 1 ? ' match' : ' matches') + ' in ' + g + (g === 1 ? ' group' : ' groups') : '';
    if (!hits.length) {
      eq.textContent = raw;
      var c = closest(s);
      sugRow.hidden = !c || c === s;
      sug.textContent = c;
    }
  }
  function clear() { q.value = ''; run(); }
  q.addEventListener('input', run);
  q.addEventListener('keydown', function (e) { if (e.key === 'Escape') { clear(); } });
  document.addEventListener('keydown', function (e) {
    var t = e.target, tag = t && t.tagName;
    if (e.key === '/' && !e.ctrlKey && !e.metaKey && !e.altKey && tag !== 'INPUT' && tag !== 'TEXTAREA' && tag !== 'SELECT' && !(t && t.isContentEditable)) { e.preventDefault(); q.focus(); }
  });
  document.getElementById('bb-clear').addEventListener('click', function () { clear(); q.focus(); });
  document.getElementById('bb-browse').addEventListener('click', function () { clear(); grid.scrollIntoView(); });
  sug.addEventListener('click', function () { q.value = sug.textContent; run(); q.focus(); });
  run();
})();
</script>
'@
}

function Get-BrandbookWalkScript {
    <# Left and right arrow follow the walk's previous and next link (#4009, C1.4), outside a field and without a modifier. #>
    return @'
<script>
(function () {
  document.addEventListener('keydown', function (e) {
    if (e.ctrlKey || e.metaKey || e.altKey || e.shiftKey) return;
    var t = e.target, tag = t && t.tagName;
    if (tag === 'INPUT' || tag === 'TEXTAREA' || tag === 'SELECT' || (t && t.isContentEditable)) return;
    var rel = e.key === 'ArrowLeft' ? 'prev' : e.key === 'ArrowRight' ? 'next' : '';
    var a = rel && document.querySelector('.bb-walk a[rel="' + rel + '"]');
    if (a) { e.preventDefault(); window.location.href = a.href; }
  });
})();
</script>
'@
}

function Format-ProductHouseStylePageHtml {
    <#
        The house style's specimens in the product's shell, under Marketplace, the brand book a destination of its
        own (#4009, B1.1 of #4002's wireframe: the dkj-repo-workflow crumb is gone). -Body is this checkout's
        plugins/dkj-repo-workflow/assets/dkj-brandbook/specimens.html joined with the product layer's own (Join-HouseStyleSpecimens,
        #3831), so the product shows the whole book where Admin shows the core; -ReadError is why it could not be read.
        -Provenance is the branch and commit the server read them from, shown as a chip at the top of every page.

        THE OVERVIEW PREVIEWS AND SEARCHES (#4009, the owner's pick on #4002's wireframe: B plus C's previous / next
        bar). It opens on a sticky bar (Format-BrandbookBarHtml), then an h2 Tokens over a card per token group
        ($script:ProductBrandbookTokenGroups: Color, Text, Scale) and an h2 Components over a card per other section,
        each card previewing what it holds and naming every specimen as a chip that opens it on its page. The themes
        are no card: the switcher in the bar redraws every preview, and a chip opens their page. The search filters an
        index of every specimen the page carries.

        EVERY PAGE BELOW IT WALKS (Format-BrandbookWalkHtml): previous / next and its position, in the overview's order.
        -Token names a group's page, /tokens/<group>; a group none has, or whose cards the file no longer holds, is
        $null. -Section names a section's page; one the specimens do not have is $null, a 404. /tokens itself is no
        page since November 1, 2026 (Maikel): $null here, and the server redirects it to the overview.
    #>
    param(
        [AllowEmptyString()][string]$Body = '',
        [AllowEmptyString()][string]$ReadError = '',
        [AllowEmptyString()][string]$Section = '',
        [AllowEmptyString()][string]$Token = '',
        [AllowEmptyString()][string]$Provenance = ''
    )
    $e = { param($v) ConvertTo-GeneralPageText $v }
    $base = '/plugins/dkj-repo-workflow/dkj-brandbook'
    $foot = 'Read from this checkout''s <code>plugins/dkj-repo-workflow/assets/dkj-brandbook/specimens.html</code> and the product layer''s <code>plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-dkj/assets/dkj-brandbook-product/specimens.html</code> on every request, so it is the tree, not the installed release.'
    $crumbs = @(@{ Label = 'Plugins'; Href = '/plugins' })
    if ($Section -ceq 'tokens' -and -not $Token) { return $null }
    $split = if ($ReadError) { $null } else { Split-HouseStyleSpecimens -Body $Body }

    if (-not $split -or -not @($split.Sections).Count) {
        # Unreadable, or no section in it: the overview says so, and every page below it is a 404.
        if ($Section) { return $null }
        $parts = Get-HouseStyleSpecimensParts -Body $Body -ReadError $ReadError -BasePath $base -Cards
        return Format-DevPageHtml -Title 'dkj-brandbook' -Lead $parts.Lead -Body $parts.Body -ParentCrumbs $crumbs -FooterNote $foot
    }
    $pages = @(Get-ProductBrandbookPages -Split $split)
    $style = Get-BrandbookPageStyle

    if ($Section) {
        $at = -1
        for ($i = 0; $i -lt $pages.Count; $i++) {
            $p = $pages[$i]
            if (($Token -and $p.Token -and $p.Slug -ceq $Token) -or (-not $Token -and -not $p.Token -and $p.Slug -ceq $Section)) { $at = $i; break }
        }
        if ($at -ge 0) { $page = $pages[$at] }
        else {
            # A section outside the walk -- the Text section, whose cards the Text group shows -- keeps its own page, unwalked.
            if ($Token) { return $null }
            $s = @($split.Sections | Where-Object { $_.Slug -ceq $Section }) | Select-Object -First 1
            if (-not $s) { return $null }
            $a = Add-BrandbookSpecimenAnchors -Html $s.Inner
            $page = @{ Label = $s.Title; Lead = $s.Sub; Html = '<div class="' + $s.Grid + '">' + "`n" + $a.Html + '</div>' }
        }
        $walk = Format-BrandbookWalkHtml -Pages $pages -Index $at
        $content = (Format-BrandbookBarHtml -Provenance $Provenance) + $walk + $split.Head + '<div class="spec-page">' + "`n" + $page.Html + "`n" + '</div>' + "`n" +
            $walk + $split.Tail + $(if ($walk) { Get-BrandbookWalkScript } else { '' })
        $crumbs += @{ Label = 'dkj-brandbook'; Href = $base }
        return Format-DevPageHtml -Title $page.Label -Lead $page.Lead -Body $content -ParentCrumbs $crumbs -FooterNote $foot -Style $style
    }

    $themes = @($pages | Where-Object { $_.Group -ceq 'Themes' }) | Select-Object -First 1
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append((Format-BrandbookBarHtml -Provenance $Provenance -Overview -ThemesHref $(if ($themes) { $themes.Href } else { '' })))
    [void]$sb.AppendLine('<p class="note" id="bb-count" role="status"></p>')
    [void]$sb.AppendLine('<section class="card" id="bb-results" hidden><ul class="bb-results" id="bb-list"></ul></section>')
    [void]$sb.AppendLine('<section class="card" id="bb-empty" hidden><p>Nothing matches &ldquo;<strong id="bb-empty-q"></strong>&rdquo;.</p>' +
        '<p id="bb-suggest-row" hidden>Did you mean <button class="btn" type="button" id="bb-suggest"></button>?</p>' +
        '<div class="action-row"><button class="btn" type="button" id="bb-clear">Clear the search</button><button class="btn" type="button" id="bb-browse">Browse the groups</button></div></section>')
    [void]$sb.AppendLine('<div id="bb-grid">')
    foreach ($grp in @(@{ Id = 'tokens'; Label = 'Tokens' }, @{ Id = 'components'; Label = 'Components' })) {
        $in = @($pages | Where-Object { $_.Group -ceq $grp.Label })
        if (-not $in.Count) { continue }
        [void]$sb.AppendLine('<div class="grid-3" id="' + $grp.Id + '"><div class="grid__head"><h2>' + $grp.Label + '</h2></div>')
        foreach ($p in $in) { [void]$sb.AppendLine((Format-BrandbookGroupCardHtml -Page $p)) }
        [void]$sb.AppendLine('</div>')
    }
    [void]$sb.AppendLine('</div>')
    # The search's index: every specimen of every page, its page and its anchor. ConvertTo-Json escapes < and >, so
    # nothing in it can close the script element.
    $entries = foreach ($p in $pages) {
        foreach ($it in $p.Items) { ConvertTo-Json -Compress -InputObject ([ordered]@{ t = $it.Title; g = $p.Label; h = $p.Href + '#' + $it.Id; c = ([string]$it.Classes).ToLowerInvariant() }) }
    }
    [void]$sb.AppendLine('<script type="application/json" id="bb-index">[' + (@($entries) -join ',') + ']</script>')
    [void]$sb.Append((Get-BrandbookOverviewScript))
    $parts = Get-HouseStyleSpecimensParts -Body $Body -BasePath $base -Cards
    return Format-DevPageHtml -Title 'dkj-brandbook' -Lead $parts.Lead -Body $sb.ToString() -ParentCrumbs $crumbs -FooterNote $foot -Style $style
}

function Resolve-MarketplaceAddOnRedirect {
    <#
        Where an add-on of dkj-repo-workflow's top-level address now lives (Maikel, October 30, 2026: the add-ons stand on
        dkj-repo-workflow's page): /plugins/dkj-repo-workflow/<name> for a -Name in -Plugins whose kind is 'add-on to
        dkj-repo-workflow', and '' for anything else, so every other plugin keeps its own address.
    #>
    param([AllowEmptyCollection()][object[]]$Plugins = @(), [AllowEmptyString()][string]$Name)
    $p = @(@($Plugins) | Where-Object { $_ -and [string]$_.Name -ceq $Name })[0]
    if (-not $p -or (Get-MarketplacePluginKind -Name ([string]$p.Name) -Source ([string]$p.Source)) -cne 'add-on to dkj-repo-workflow') { return '' }
    return '/plugins/dkj-repo-workflow/' + $Name
}

function Get-MarketplacePluginKind {
    <#
        What kind of plugin -Name is, from its name and its -Source path in marketplace.json: a team (the core
        team or an add-on team), the workflow, or an add-on to that workflow -- the split the marketplace's own
        description draws.
    #>
    param([Parameter(Mandatory = $true)][string]$Name, [AllowEmptyString()][string]$Source = '')
    if ($Name -eq 'dkj-specialists-alpha') { return 'core team' }
    if ($Name -eq 'dkj-specialists-developers') { return 'developers team' }
    if ($Name -like 'dkj-specialists-*') { return 'add-on team' }
    if ($Name -eq 'dkj-repo-workflow') { return 'workflow' }
    if ($Source -like './plugins/dkj-repo-workflow/*') { return 'add-on to dkj-repo-workflow' }
    return 'plugin'
}

function Format-MarketplacePluginsPageHtml {
    <#
        The Plugins pages: every plugin this marketplace ships. -Plugins is the server's model, in
        marketplace.json's order, each @{ Name; Kind; Source; Version; Enabled; Summary; Description; Subagents;
        Personas; Skills; Hooks }: Summary is the marketplace's own line, Description the plugin.json's. Where the
        admin's Plugins page shows what THIS checkout enables, these show what the repo OFFERS, enabled here or not.

        THE LEVELS (the owner, October 27, 2026: the cards were crammed, so the detail goes a level deeper, as on
        the Specialists pages; and the four specialist teams share one card). Without -Plugin or -Group it is
        /plugins: one link card per plugin saying what it is, its version and whether it is on here -- except the
        teams (dkj-specialists-*), which stand as ONE card, 'dkj-specialists', in the place of the first of them. With
        -Group 'dkj-specialists' alone it is that card's page, one link card per team. With -Plugin it is one
        plugin's page -- /plugins/<name>, or /plugins/dkj-specialists/<name> for a team, so a team is reachable only
        under its group: the marketplace's line as the lead, a facts card, and the full description as paragraphs (Admin's
        ConvertTo-PluginDescriptionHtml) behind the "?" right of the h1 (Maikel, October 31, 2026: no Description card since). A -Group or -Plugin that names nothing, or a plugin under the
        wrong level, returns $null, so the server answers 404 rather than an empty page. dkj-repo-workflow's add-ons
        (Maikel, October 30, 2026) are not on the overview: dkj-repo-workflow's page carries them as cards, and each is
        -Group 'dkj-repo-workflow' -Plugin <name>, /plugins/dkj-repo-workflow/<name>.

        THE SPECIALISTS LIVE ON THEIR TEAMS' PAGES (the owner, October 28, 2026: the Specialists pages and these
        were two doors to the same four teams). -SpecialistRows is ConvertTo-SpecialistRow's shape and
        -CharsPerToken its factor: a team's card counts its specialists and their full read, a team's page shows
        them under its facts (Format-SpecialistTeamHtml), and -Specialist with a team is that specialist's own page,
        /plugins/dkj-specialists/<team>/<slug> -- $null where the team does not ship it. -SpecialistReadError is a
        warning on the pages that show them.
    #>
    param(
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]]$Plugins,
        [AllowEmptyString()][string]$ReadError = '',
        [AllowEmptyString()][string]$Group = '',
        [AllowEmptyString()][string]$Plugin = '',
        [AllowEmptyString()][string]$Specialist = '',
        [AllowEmptyCollection()][object[]]$SpecialistRows = @(),
        [double]$CharsPerToken = 3.0,
        [AllowEmptyString()][string]$SpecialistReadError = ''
    )
    $e = { param($v) ConvertTo-DashboardText $v }
    $all = @($Plugins | Where-Object { $_ })
    $teamGroup = 'dkj-specialists'
    $isTeam = { param($p) [string]$p.Name -like ($teamGroup + '-*') }
    $teams = @($all | Where-Object { & $isTeam $_ })
    # dkj-repo-workflow's add-ons stand on dkj-repo-workflow's own page, not the overview (Maikel, October 30, 2026), so each
    # is reached under it, /plugins/dkj-repo-workflow/<name>, as a team is under its group.
    $addOnParent = 'dkj-repo-workflow'
    $isAddOn = { param($p) (Get-MarketplacePluginKind -Name ([string]$p.Name) -Source ([string]$p.Source)) -ceq 'add-on to dkj-repo-workflow' }
    $addOns = @($all | Where-Object { & $isAddOn $_ })
    if ($Group -and $Group -cne $teamGroup -and -not ($Group -ceq $addOnParent -and $Plugin)) { return $null }
    $spPlugins = @(Get-SpecialistPlugins -Rows @($SpecialistRows))
    $spOf = { param($name) @($spPlugins | Where-Object { $_.Plugin -ceq $name })[0] }
    $tok = { param($b) if ([int64]$b -le 0) { '--' } else { '~' + (Format-DevNumber ([Math]::Round([double]$b / $CharsPerToken))) } }
    $state = { param($p) @((& $e $p.Kind), $(if ($p.Version) { 'v' + (& $e $p.Version) }), $(if ($p.Enabled) { 'enabled here' } else { 'off here' })) | Where-Object { $_ } }
    $card = { param($p, $href, $h) Format-AdminCardLinkHtml -Href $href -Label $p.Name -SubHtml ((& $state $p) -join ' &middot; ') -Heading $h `
        -Id ('plugin-' + $p.Name) -Class ('pl-card' + $(if ($p.Enabled) { '' } else { ' pl-card--off' })) }
    $body = New-Object System.Text.StringBuilder
    if ($ReadError) {
        [void]$body.AppendLine('<p class="msg--warn" role="alert">The plugins could not all be read: ' + (& $e $ReadError) + '.</p>')
    }
    $footer = 'Read from this checkout''s <code>.claude-plugin/marketplace.json</code> and each plugin''s <code>.claude-plugin/plugin.json</code> on every request, so it is the tree, not the installed release; enabled or off is <code>.claude/settings.json</code>. What this checkout loads, and any problem with it, is on Admin''s Installed plugins page.'
    # An off plugin's card is muted, never hidden.
    $style = '.pl-card--off { opacity: 0.7; }'

    if (-not $Plugin -and -not $Group) {
        # No section h2 above the cards: each card's title is the h2 itself (Maikel, October 30, 2026).
        [void]$body.AppendLine('<div class="grid-3" id="plugins">')
        $teamsDone = $false
        foreach ($p in $all) {
            if (& $isTeam $p) {
                if ($teamsDone) { continue }
                $teamsDone = $true
                $on = @($teams | Where-Object { $_.Enabled }).Count
                $sub = [string]$teams.Count + ' specialist team' + $(if ($teams.Count -ne 1) { 's' } else { '' }) + ' &middot; ' + $on + ' enabled here'
                [void]$body.AppendLine((Format-AdminCardLinkHtml -Href ('/plugins/' + $teamGroup) -Label $teamGroup -SubHtml $sub -Heading 2 `
                    -Id ('group-' + $teamGroup) -Class ('pl-card' + $(if ($on) { '' } else { ' pl-card--off' }))))
                continue
            }
            if (& $isAddOn $p) { continue }
            [void]$body.AppendLine((& $card $p ('/plugins/' + $p.Name) 2))
        }
        if (-not $all.Count) {
            [void]$body.AppendLine('<section class="card grid__full"><p class="note">No plugin was found.</p></section>')
        }
        [void]$body.AppendLine('</div>')
        return Format-DevPageHtml -Title 'Plugins' -Style $style -Body $body.ToString() -FooterNote $footer -Lead ''
    }

    if (-not $Plugin) {
        # The teams' own page: the base teams under 'Alpha', every other team under 'Extensions', each an h2 over
        # h3 cards in the marketplace's order (Maikel, October 30, 2026). The base is the core team plus the
        # developers team split off it (#4211), because every repo enables the two together.
        if (-not $teams.Count) { return $null }
        # The wiki page on what one specialist is built from (#4713), above the teams it describes.
        [void]$body.AppendLine('<div class="grid-3" id="about"><div class="grid__head"><h2>About</h2></div>')
        [void]$body.AppendLine((Format-AdminCardLinkHtml -Href ('/plugins/' + $teamGroup + '/anatomy') -Label 'Specialist-anatomie' `
            -Sub 'Subagent def, manual, persona, knowledge and lens: what each is, who reads it, and when' -Heading 3 -Id 'anatomy'))
        [void]$body.AppendLine('</div>')
        $core = @('dkj-specialists-alpha', 'dkj-specialists-developers')
        foreach ($sec in @(@{ Id = 'alpha'; Title = 'Alpha'; Teams = @($teams | Where-Object { $core -ccontains $_.Name }) },
                @{ Id = 'extensions'; Title = 'Extensions'; Teams = @($teams | Where-Object { $core -cnotcontains $_.Name }) })) {
            if (-not $sec.Teams.Count) { continue }
            [void]$body.AppendLine('<div class="grid-3" id="' + $sec.Id + '"><div class="grid__head"><h2>' + $sec.Title + '</h2></div>')
            foreach ($p in $sec.Teams) {
                # A team's card also counts its specialists and what reading all of them costs.
                $sp = & $spOf $p.Name
                $sub = @(& $state $p) + $(if ($sp) { @(([string]$sp.Rows.Count + ' specialist' + $(if ($sp.Rows.Count -ne 1) { 's' } else { '' })), ('full read ' + (& $tok $sp.TotalBytes))) } else { @() })
                [void]$body.AppendLine((Format-AdminCardLinkHtml -Href ('/plugins/' + $teamGroup + '/' + $p.Name) -Label $p.Name -SubHtml ($sub -join ' &middot; ') -Heading 3 `
                    -Id ('plugin-' + $p.Name) -Class ('pl-card' + $(if ($p.Enabled) { '' } else { ' pl-card--off' }))))
            }
            [void]$body.AppendLine('</div>')
        }
        return Format-DevPageHtml -Title $teamGroup -Style $style -Body $body.ToString() -FooterNote $footer `
            -ParentCrumbs @(@{ Label = 'Plugins'; Href = '/plugins' }) -Lead ''
    }

    $p = @($all | Where-Object { $_.Name -ceq $Plugin })[0]
    if (-not $p) { return $null }
    # Each plugin at its one level: a team under its group, an add-on under dkj-repo-workflow, any other at the top.
    $parent = if (& $isTeam $p) { $teamGroup } elseif (& $isAddOn $p) { $addOnParent } else { '' }
    if ($Group -cne $parent) { return $null }
    $sp = if ($Group -ceq $teamGroup) { & $spOf $p.Name } else { $null }
    if ($Specialist) {
        $one = if ($sp) { @($sp.Rows | Where-Object { $_.Slug -ceq $Specialist })[0] } else { $null }
        if (-not $one) { return $null }
        return Format-SpecialistPageHtml -Row $one -Pick $sp -CharsPerToken $CharsPerToken -ReadError $SpecialistReadError
    }
    $crumbs = @(@{ Label = 'Plugins'; Href = '/plugins' })
    if ($Group) { $crumbs += @{ Label = $Group; Href = '/plugins/' + $Group } }
    # '' rather than no output for a zero: in 5.1 a call that writes nothing empties the whole @(a, b, ...) it stands in.
    $count = { param($n, $word) if ([int]$n -gt 0) { [string]$n + ' ' + $word + $(if ([int]$n -ne 1) { 's' } else { '' }) } else { '' } }
    $holds = @((& $count $p.Subagents 'subagent'), (& $count $p.Personas 'persona'), (& $count $p.Skills 'skill'), (& $count $p.Hooks 'hook')) | Where-Object { $_ }
    # The lead is the marketplace's line up to its first sentence: some run to paragraphs.
    $lead = if ([string]$p.Summary -cmatch '^(.+?[.!?])\s+[A-Z]') { $Matches[1] } else { [string]$p.Summary }
    # Its whole description, behind the "?" right of the h1 (Maikel, October 31, 2026): nothing under the h1, so
    # the page opens on its content (#3585). With no description the marketplace's line stands in; with neither, no "?".
    $info = if ($p.Description) { ConvertTo-PluginDescriptionHtml -Text $p.Description } elseif ($p.Summary) { '<p>' + (& $e $p.Summary) + '</p>' } else { '' }
    if (-not $p.Enabled) {
        [void]$body.AppendLine('<p role="status">Not enabled in this repo''s <code>.claude/settings.json</code>: no session here loads it.</p>')
    }
    if ($p.Name -ceq $addOnParent) {
        # What dkj-repo-workflow ships that can be looked at: the house style's specimens (Maikel, October 31, 2026).
        # It opens the page, above the add-ons, under the heading Assets, its card named dkj-brandbook (Maikel, October 31, 2026).
        [void]$body.AppendLine('<div class="grid-3" id="assets"><div class="grid__head"><h2>Assets (Always on)</h2></div>')
        [void]$body.AppendLine((Format-AdminCardLinkHtml -Href '/plugins/dkj-repo-workflow/dkj-brandbook' -Label 'dkj-brandbook' -Heading 3 `
            -Sub 'Every token, the twelve themes and every component, with their variants and states' -Icon 'house-style'))
        [void]$body.AppendLine('</div>')
    }
    if ($p.Name -ceq $addOnParent -and $addOns.Count) {
        # dkj-repo-workflow's add-ons, below its house style and above its facts (Maikel, October 30, 2026): one card
        # each, h3s under the section's h2.
        [void]$body.AppendLine('<div class="grid-3" id="add-ons"><div class="grid__head"><h2>Add-ons (Optional)</h2></div>')
        foreach ($a in $addOns) { [void]$body.AppendLine((& $card $a ('/plugins/' + $addOnParent + '/' + $a.Name) 3)) }
        [void]$body.AppendLine('</div>')
    }
    [void]$body.AppendLine('<div class="grid-2" id="about">')
    [void]$body.AppendLine('<section class="card grid__full"><div class="card__head"><h2>What it is</h2></div><dl class="facts">')
    [void]$body.AppendLine('<div><dt>Kind</dt><dd>' + (& $e $p.Kind) + '</dd></div>')
    [void]$body.AppendLine('<div><dt>Version</dt><dd>' + $(if ($p.Version) { 'v' + (& $e $p.Version) } else { '<span class="note">none stated</span>' }) + '</dd></div>')
    [void]$body.AppendLine('<div><dt>Here</dt><dd>' + $(if ($p.Enabled) { 'enabled' } else { 'off' }) + '</dd></div>')
    [void]$body.AppendLine('<div><dt>Holds</dt><dd>' + $(if ($holds) { $holds -join ' &middot; ' } else { '<span class="note">nothing counted</span>' }) + '</dd></div>')
    [void]$body.AppendLine('<div><dt>Source</dt><dd><code>' + (& $e $p.Source) + '</code></dd></div>')
    [void]$body.AppendLine('</dl></section>')
    # No Description card (Maikel, October 31, 2026): the description is behind the "?" right of the h1.
    [void]$body.AppendLine('</div>')
    if ($Group -ceq $teamGroup) {
        # A team's page: its specialists under its facts.
        $pick = if ($sp) { $sp } else { @{ Plugin = $p.Name; Rows = @() } }
        [void]$body.Append((Format-SpecialistTeamHtml -Pick $pick -CharsPerToken $CharsPerToken -BaseHref ('/plugins/' + $teamGroup + '/' + $p.Name) -ReadError $SpecialistReadError))
        $style = (Get-SpecialistStyle) + "`n" + $style
        $footer += ' ' + (Get-SpecialistsFooter -CharsPerToken $CharsPerToken)
    }
    return Format-DevPageHtml -Title $p.Name -Style $style -Body $body.ToString() -FooterNote $footer -Lead (& $e $lead) `
        -ParentCrumbs $crumbs -Info $info
}

function Find-DkjCheckouts {
    <#
        Every checkout of an -Owner repo directly under -ParentDir (#3231): a folder whose .git is a DIRECTORY
        and whose origin is github.com/<Owner>/<name>. A worktree's .git is a file, so a lane of a repo never
        stands in for its checkout. Returns @{ Repo; Path; Branch; Dirty } per checkout; Branch is '' where git
        does not answer, Dirty the count of uncommitted paths. THIS FUNCTION READS THE DISK AND RUNS GIT, the one
        that does in this file, because the server and repo-session.ps1 must find a checkout the same way.
    #>
    param([Parameter(Mandatory = $true)][string]$ParentDir, [string]$Owner = 'DKJ-Solutions')
    $git = {
        param([string]$Path, [string[]]$GitArgs)
        # 'Continue' and the catch: under 'Stop', Windows PowerShell 5.1 turns a native command's stderr into a
        # terminating error even with 2>$null.
        $ErrorActionPreference = 'Continue'
        # The folders are found by a scan, not named by anybody, so git reads nothing from them that could run
        # code (core.fsmonitor) and writes nothing (--no-optional-locks: status would refresh the index).
        try { $out = & git --no-optional-locks -c core.fsmonitor=false -C $Path @GitArgs 2>$null } catch { return $null }
        if ($LASTEXITCODE -ne 0) { return $null }
        return , @($out)
    }
    $found = @()
    foreach ($d in @(Get-ChildItem -LiteralPath $ParentDir -Directory -ErrorAction SilentlyContinue | Sort-Object Name)) {
        if (-not (Test-Path -LiteralPath (Join-Path $d.FullName '.git') -PathType Container)) { continue }
        $url = & $git $d.FullName @('remote', 'get-url', 'origin')
        if (-not $url) { continue }
        $repo = ConvertFrom-GitRemoteUrl ([string]$url[0])
        if (-not $repo -or ($repo -split '/')[0] -ne $Owner) { continue }
        $branch = & $git $d.FullName @('rev-parse', '--abbrev-ref', 'HEAD')
        $status = & $git $d.FullName @('status', '--porcelain')
        $found += @{ Repo = $repo; Path = $d.FullName; Branch = $(if ($branch) { [string]$branch[0] } else { '' }); Dirty = @($status | Where-Object { $_ }).Count }
    }
    return $found
}

function Get-DkjRepoQuery {
    <#
        The one GraphQL query the DKJ repos section asks: every repo of the organisation named by the variable
        $owner (gh api graphql -f owner=...), newest push first, with its open issue and pull request counts.
        The name goes as a variable, not inline: the query then holds no double quote, which Windows PowerShell
        5.1 would split on its way to gh.
    #>
    return 'query($owner: String!) { organization(login: $owner) { repositories(first: 100, orderBy: {field: PUSHED_AT, direction: DESC}) { nodes { name nameWithOwner url description visibility isArchived pushedAt issues(states: OPEN) { totalCount } pullRequests(states: OPEN) { totalCount } } } } }'
}

function ConvertFrom-DkjRepoQuery {
    <#
        Get-DkjRepoQuery's answer, as text, into @{ Repos; Archived; Error }: Repos the live repos in the order
        GitHub gave them, each @{ Repo; Name; Url; Description; Visibility; PushedAt; Issues; Pulls }; Archived
        the 'owner/name' of each one left out. An answer that is not that shape is an Error, never an empty organisation.
    #>
    param([AllowNull()][AllowEmptyString()][string]$Json)
    $none = @{ Repos = @(); Archived = @(); Error = '' }
    if (-not $Json) { $none.Error = 'gh gave no answer'; return $none }
    try { $doc = $Json | ConvertFrom-Json } catch { $none.Error = 'the answer is not JSON'; return $none }
    if ($doc.errors) { $none.Error = 'GitHub answered with an error: ' + ([string]@($doc.errors)[0].message); return $none }
    $nodes = $doc.data.organization.repositories.nodes
    if ($null -eq $nodes) { $none.Error = 'the answer holds no repository list'; return $none }
    $repos = @(); $archived = @()
    foreach ($n in @($nodes)) {
        if (-not $n) { continue }
        if ($n.isArchived) { $archived += [string]$n.nameWithOwner; continue }
        $repos += @{
            Repo = [string]$n.nameWithOwner; Name = [string]$n.name; Url = [string]$n.url; Description = [string]$n.description
            Visibility = ([string]$n.visibility).ToLowerInvariant(); PushedAt = [string]$n.pushedAt
            Issues = [int]$n.issues.totalCount; Pulls = [int]$n.pullRequests.totalCount
        }
    }
    return @{ Repos = $repos; Archived = $archived; Error = '' }
}

function Get-CopyButtonScript {
    <#
        The script behind every [data-copy] button. The clipboard API first; then execCommand on a hidden
        textarea, because VS Code's Simple Browser serves the page in an iframe without clipboard-write, where
        the API is refused (the owner's own browser, #3231); and where both fail, the first <code> beside the
        button is selected for Ctrl+C.
    #>
    return '<script>(function () {' + "`n" +
        'function label(b, t) { b.textContent = t; setTimeout(function () { b.textContent = "Copy"; }, 2000); }' + "`n" +
        'function fallback(b, text) { var ta = document.createElement("textarea"); ta.value = text; ta.setAttribute("readonly", ""); ta.style.position = "fixed"; ta.style.opacity = "0"; document.body.appendChild(ta); ta.select(); var ok = false; try { ok = document.execCommand("copy"); } catch (e) { ok = false; } document.body.removeChild(ta);' + "`n" +
        '  if (ok) { label(b, "Copied"); return; } var code = b.parentNode.querySelector("code"); if (code) { var r = document.createRange(); r.selectNodeContents(code); var sel = window.getSelection(); sel.removeAllRanges(); sel.addRange(r); } label(b, "Press Ctrl+C"); }' + "`n" +
        'document.addEventListener("click", function (ev) { var b = ev.target.closest("[data-copy]"); if (!b) return; var text = b.getAttribute("data-copy");' + "`n" +
        '  if (navigator.clipboard && window.isSecureContext) { navigator.clipboard.writeText(text).then(function () { label(b, "Copied"); }, function () { fallback(b, text); }); } else { fallback(b, text); } });' + "`n" +
        '})();</script>'
}

function Get-DkjRepoRows {
    <#
        The DKJ repos a page shows: every repo the query listed, then every checkout whose repo it did not (the
        query failed, a repo outside the first hundred, or an archived one, marked so), so a page never hides a
        folder on disk. -Query is ConvertFrom-DkjRepoQuery's result, -Checkouts Find-DkjCheckouts' list.
        Returns @{ Rows; ByRepo }, ByRepo mapping 'owner/name' to its checkout.
    #>
    param([Parameter(Mandatory = $true)][hashtable]$Query, [AllowEmptyCollection()][Parameter(Mandatory = $true)][object[]]$Checkouts)
    $byRepo = @{}
    foreach ($c in @($Checkouts | Where-Object { $_ })) { if (-not $byRepo.ContainsKey($c.Repo)) { $byRepo[$c.Repo] = $c } }
    $rows = @(@($Query.Repos) | Where-Object { $_ })
    $listed = @{}; foreach ($r in $rows) { $listed[$r.Repo] = $true }
    foreach ($c in @($byRepo.Values | Sort-Object { $_.Repo })) {
        if (-not $listed.ContainsKey($c.Repo)) {
            $vis = if (@($Query.Archived) -contains $c.Repo) { 'archived' } else { '' }
            $rows += @{ Repo = $c.Repo; Name = ($c.Repo -split '/')[-1]; Url = 'https://github.com/' + $c.Repo; Description = ''; Visibility = $vis; PushedAt = ''; Issues = $null; Pulls = $null }
        }
    }
    return @{ Rows = $rows; ByRepo = $byRepo }
}

function Format-DkjRepoFactsHtml {
    <#
        A DKJ repo's GitHub facts as one line of the caller's markup: its visibility, its open issues and PRs (each
        a link where there are any), the day of its last push. Shared by its card on /consumers/dkj and the Repo
        card on its own page. The links are built from owner/name, never from the answer's url field (Sebastian,
        #3231). -NoLinks writes the counts as text, for a card that is itself one link: an <a> inside an <a> is
        invalid HTML, so the browser closes the card's link at the first count and the card falls apart (Maikel's
        screenshot, October 28, 2026).
    #>
    param([Parameter(Mandatory = $true)][hashtable]$Row, [switch]$NoLinks)
    $e = { param($v) ConvertTo-DashboardText $v }
    $url = 'https://github.com/' + (& $e $Row.Repo)
    $count = { param($n, $path, $noun) if ($null -eq $n) { '-- ' + $noun } elseif ($n -gt 0 -and -not $NoLinks) { '<a class="dr-link" href="' + $url + $path + '">' + $n + '</a> ' + $noun } else { [string]$n + ' ' + $noun } }
    $facts = @()
    if ($Row.Visibility) { $facts += (& $e $Row.Visibility) }
    $facts += (& $count $Row.Issues '/issues' 'issues')
    $facts += (& $count $Row.Pulls '/pulls' 'PRs')
    if ($Row.PushedAt -match '^(\d{4}-\d{2}-\d{2})') { $facts += $Matches[1] }
    return ($facts -join ' &middot; ')
}

function Format-DkjRepoCardHtml {
    <#
        The two cards on a DKJ repo's own page, side by side (Maikel, October 28, 2026: the one Repo card split in
        two), each titled with an h2 and the house facts list -- a label on the left, its value on the right, one
        line each. GitHub: Visibility, Open issues and Open PRs (links where there are any), Last push and the
        GitHub link; no description, which only repeated what the repo is (Maikel, October 28, 2026). This machine: Status (the register check's, or Not registered), Checkout, Last
        commit on its trunk, Plugins (by name, with their lens count where they have any), Checks, Drift where
        there is any, and its manifest; the check's findings under the list, only where there are any; the
        session command to copy last. -Consumer is its entry in the register, or $null.
    #>
    param([Parameter(Mandatory = $true)][hashtable]$Row, [AllowNull()]$Checkout, [AllowNull()]$Consumer)
    $e = { param($v) ConvertTo-DashboardText $v }
    $url = 'https://github.com/' + (& $e $Row.Repo)
    # Every fact is one line (Maikel, October 28, 2026): a detail follows its value after a dot instead of on a line of
    # its own, and a fact that may be cut off by its ellipsis (-Tip, or any with a detail) carries its whole text on hover.
    $fact = {
        param($term, $valueHtml, $detailHtml, [switch]$Tip)
        $v = $valueHtml + $(if ($detailHtml) { ' &middot; ' + $detailHtml } else { '' })
        $t = if ($Tip -or $detailHtml) { ' title="' + ($v -replace '<[^>]+>', '') + '"' } else { '' }
        '<div><dt>' + $term + '</dt><dd' + $t + '>' + $v + '</dd></div>'
    }
    $count = { param($n, $path) if ($null -eq $n) { '--' } elseif ($n -gt 0) { '<a class="dr-link" href="' + $url + $path + '">' + $n + '</a>' } else { '0' } }
    $head = { param($title) '<div class="card__head"><h2>' + $title + '</h2></div>' }
    $b = if ($Consumer) { Get-DashboardStatusBadge ([string]$Consumer.Status) } else { @{ Class = 'badge--neutral'; Mark = '-'; Word = 'Not registered' } }

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<section class="card dr-card">')
    [void]$sb.AppendLine((& $head 'GitHub'))
    [void]$sb.AppendLine('<dl class="facts dr-facts">')
    if ($Row.Visibility) { [void]$sb.AppendLine((& $fact 'Visibility' (& $e $Row.Visibility) '')) }
    [void]$sb.AppendLine((& $fact 'Open issues' (& $count $Row.Issues '/issues') ''))
    [void]$sb.AppendLine((& $fact 'Open PRs' (& $count $Row.Pulls '/pulls') ''))
    if ($Row.PushedAt -match '^(\d{4}-\d{2}-\d{2})') { [void]$sb.AppendLine((& $fact 'Last push' $Matches[1] '')) }
    [void]$sb.AppendLine((& $fact 'GitHub' ('<a class="dr-link" href="' + $url + '">' + (& $e $Row.Repo) + '</a>') ''))
    [void]$sb.AppendLine('</dl>')
    [void]$sb.AppendLine('</section>')

    [void]$sb.AppendLine('<section class="card dr-card">')
    [void]$sb.AppendLine((& $head 'This machine'))
    [void]$sb.AppendLine('<dl class="facts dr-facts">')
    [void]$sb.AppendLine((& $fact 'Status' ('<span class="cd-status"><span class="badge badge--sm ' + $b.Class + '" aria-hidden="true">' + $b.Mark + '</span>' + $b.Word + '</span>') ''))
    $where = if ($Checkout) { '<code>' + (& $e $Checkout.Branch) + '</code> &middot; ' + $(if ($Checkout.Dirty) { [string]$Checkout.Dirty + ' uncommitted' } else { 'clean' }) } else { 'Not checked out here' }
    [void]$sb.AppendLine((& $fact 'Checkout' $where ''))
    if ($Consumer -and $Consumer.Git -and $Consumer.Git.Subject) {
        [void]$sb.AppendLine((& $fact ('Last commit on ' + (& $e $Consumer.Git.Trunk)) (& $e $Consumer.Git.When) (& $e $Consumer.Git.Subject)))
    }
    if ($Consumer) {
        # A plugin by its name alone: the '@<marketplace>' every id here carries says nothing on this page.
        $plugins = @(@($Consumer.Plugins) | Where-Object { $_ } | ForEach-Object {
            $n = @($_.Extensions).Count
            (& $e (([string]$_.Id) -replace '@.*$', '')) + $(if ($n) { ' (' + $n + ' lens' + $(if ($n -ne 1) { 'es' } else { '' }) + ')' } else { '' })
        })
        if ($plugins.Count) { [void]$sb.AppendLine((& $fact 'Plugins' ($plugins -join ', ') '' -Tip)) }
        $findings = @(@($Consumer.Signals) | Where-Object { $_.Level -eq 'ERROR' -or $_.Level -eq 'INFO' -or $_.Level -eq 'SKIP' })
        $nOk = @(@($Consumer.Signals) | Where-Object { $_.Level -eq 'OK' }).Count
        $checks = if ($findings.Count) { [string]$findings.Count + ' finding' + $(if ($findings.Count -ne 1) { 's' } else { '' }) + ', listed below' } elseif ($Consumer.Present) { 'All ' + $nOk + ' pass' } else { 'Not run: no checkout here' }
        [void]$sb.AppendLine((& $fact 'Checks' $checks ''))
        $drift = Format-DashboardDrift $Consumer.Drift
        if ($drift) { [void]$sb.AppendLine((& $fact 'Drift' $drift '')) }
        [void]$sb.AppendLine((& $fact 'Register' ('<code>consumers/' + (& $e $Consumer.File) + '</code>') ''))
    } else {
        [void]$sb.AppendLine((& $fact 'Register' 'Not under <code>consumers/</code>, so not checked' ''))
    }
    [void]$sb.AppendLine('</dl>')
    if ($Consumer -and $findings.Count) {
        [void]$sb.AppendLine('<ul class="cd-signals">')
        foreach ($s in $findings) {
            $cls = switch ($s.Level) { 'ERROR' { 'badge--bad' } 'INFO' { 'badge--warn' } default { 'badge--neutral' } }
            $mk = switch ($s.Level) { 'ERROR' { '!' } 'INFO' { 'i' } default { '-' } }
            $who = if ($s.Plugin) { '<code>' + (& $e (([string]$s.Plugin) -replace '@.*$', '')) + '</code> ' } else { '' }
            [void]$sb.AppendLine('<li><span class="badge badge--sm ' + $cls + '" aria-label="' + $s.Level + '">' + $mk + '</span><span>' + $who + (& $e $s.Text) + '</span></li>')
        }
        [void]$sb.AppendLine('</ul>')
    }
    if ($Checkout) {
        $cmd = Format-RepoSessionCommand -Path ([string]$Checkout.Path)
        [void]$sb.AppendLine('<p class="dr-session"><button type="button" class="btn" data-copy="' + (& $e $cmd) + '">Copy</button><code title="' + (& $e $cmd) + '">' + (& $e $cmd) + '</code></p>')
    }
    [void]$sb.AppendLine('</section>')
    return $sb.ToString()
}

function Get-DkjRepoCardStyle {
    <# The repo layer for the DKJ pages (.dr-*): the repo cards' grid and lines, the Repo card's description, facts list and session command. #>
    return (@(
        '.dr-link { color: var(--primary); text-underline-offset: 2px; }',
        # /consumers/dkj: four cards to a row, at most three rows of them (Maikel, October 28, 2026) -- so four
        # columns hold down to a narrow editor pane, where the VS Code Simple Browser this page is read in sits,
        # three below that, and one only at phone width.
        '.dr-repos { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: var(--spacing-3); }',
        '.dr-repos > .card { margin-top: 0; }',
        '@media (max-width: 720px) { .dr-repos { grid-template-columns: repeat(3, minmax(0, 1fr)); } }',
        '@media (max-width: 520px) { .dr-repos { grid-template-columns: minmax(0, 1fr); } }',
        # Each card three lines at most: the name, the facts and the checkout. The name a size down, to fit four to a
        # row; the house style cuts it off where it still does not fit and keeps the status mark after it in its
        # place, and .dr-clip does the same for the facts and the checkout (Maikel, October 28, 2026).
        # The h2 cards only: an h3 card (the Consumers overview) keeps the house --text-h3 (Maikel, October 30, 2026).
        '.dr-repos .menu-item__label > h2 { font-size: var(--text-h3); }',
        '.dr-clip { display: block; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; font-size: var(--text-sm); }',
        '.dr-clip code { font-size: var(--text-xs); }',
        # A grid-2 track is 1fr, which never shrinks below what its card holds -- and the session command is one nowrap
        # line, wider than half a card, so without this the two cards push the page into a horizontal scroll (Maikel,
        # October 28, 2026; #3614). The line is cut off with its ellipsis instead.
        '.dr-card { min-width: 0; }',
        '.dr-card > p { margin: 0; }',
        # Each card's facts list under its head, the check's findings under that. One column of facts, every fact one
        # line (Maikel, October 28, 2026): the label keeps its width and the value is cut off with an ellipsis, its
        # whole text on hover where it can be cut. The two cards stand side by side, which keeps the page short.
        '.dr-card > .dr-facts, .dr-card > .cd-signals { margin-top: var(--spacing-3); }',
        '.dr-facts dt { flex: none; white-space: nowrap; }',
        '.dr-facts dd { min-width: 0; overflow: hidden; white-space: nowrap; text-overflow: ellipsis; }',
        # The session command in the Stopwatch card's sizes: one line ending in an ellipsis, copied whole by its button.
        '.dr-line { font-size: var(--text-sm); }',
        '.dr-muted { color: var(--primary-muted); }',
        '.dr-card > .dr-session { display: flex; align-items: center; gap: var(--spacing-2); margin-top: var(--spacing-3); }',
        '.dr-session code { flex: 1 1 auto; min-width: 0; font-size: var(--text-xs); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }'
    ) -join "`n")
}

function Format-DkjRepoCardsHtml {
    <#
        The DKJ repos' cards and nothing around them: one per repo in Admin's card form (Format-AdminCardLinkHtml), each
        opening that repo's own page. The DKJ group's page sets them in its .dr-repos grid with an h2 each, and the
        Consumers overview under its DKJ h2 with an h3 each (Maikel, October 30, 2026). The parameters are
        Format-DkjReposPageHtml's; -Heading is the cards' heading level.
    #>
    param(
        [Parameter(Mandatory = $true)][hashtable]$Query,
        [AllowEmptyCollection()][Parameter(Mandatory = $true)][object[]]$Checkouts,
        [AllowEmptyCollection()][object[]]$Consumers = @(),
        [ValidateSet(2, 3)][int]$Heading = 2
    )
    $e = { param($v) ConvertTo-DashboardText $v }
    $set = Get-DkjRepoRows -Query $Query -Checkouts $Checkouts
    $byConsumer = @{}
    foreach ($c in @($Consumers | Where-Object { $_ })) { $byConsumer[([string]$c.Repo).ToLowerInvariant()] = $c }
    $sb = New-Object System.Text.StringBuilder
    $clip = { param($html) '<span class="dr-clip" title="' + (& $e ($html -replace '<[^>]+>', '' -replace '&middot;', [string][char]0x00B7)) + '">' + $html + '</span>' }
    foreach ($r in @($set.Rows)) {
        $co = $set.ByRepo[$r.Repo]
        $value = & $clip $(if ($co) { '<code>' + (& $e $co.Branch) + '</code> ' + $(if ($co.Dirty) { [string]$co.Dirty + ' uncommitted' } else { 'clean' }) } else { 'Not checked out here' })
        $reg = $byConsumer[([string]$r.Repo).ToLowerInvariant()]
        $badge = if ($reg) { $b = Get-DashboardStatusBadge ([string]$reg.Status); '<span class="badge badge--sm ' + $b.Class + '" title="' + $b.Word + '" aria-label="' + $b.Word + '">' + $b.Mark + '</span>' } else { '' }
        $id = 'repo-' + (([string]$r.Name) -replace '[^A-Za-z0-9]+', '-').ToLowerInvariant()
        [void]$sb.AppendLine((Format-AdminCardLinkHtml -Href ('/consumers/dkj/' + $r.Name) -Label ([string]$r.Name) -SubHtml (& $clip (Format-DkjRepoFactsHtml -Row $r -NoLinks)) -ValueHtml $value -TitleBadgeHtml $badge -Heading $Heading -Id $id))
    }
    return $sb.ToString()
}

function Format-DkjReposPageHtml {
    <#
        /consumers/dkj (Maikel, October 28, 2026): one card per DKJ repo, in Admin's card form three to a row
        (Format-AdminCardLinkHtml), each opening that repo's own page (Format-DkjRepoPageHtml). Newest push first: the
        repos GitHub lists, then every checkout it did not (Get-DkjRepoRows), so the page never hides a folder on
        disk. A card's line is its GitHub facts, its value its checkout here, and its mark the status
        check-consumers.ps1 gives it where it is registered under consumers/.
        -Query is ConvertFrom-DkjRepoQuery's result, -Checkouts Find-DkjCheckouts' list, -Consumers the
        register's repos (Format-ConsumerDashboardHtml's -Consumers), -Meta @{ GeneratedAt; Seconds } of the
        GitHub read and -CheckMeta that of the register's, with its CheckFailed.
    #>
    param(
        [Parameter(Mandatory = $true)][hashtable]$Query,
        [AllowEmptyCollection()][Parameter(Mandatory = $true)][object[]]$Checkouts,
        [AllowEmptyCollection()][object[]]$Consumers = @(),
        [Parameter(Mandatory = $true)][hashtable]$Meta,
        [hashtable]$CheckMeta = @{}
    )
    $e = { param($v) ConvertTo-DashboardText $v }
    $set = Get-DkjRepoRows -Query $Query -Checkouts $Checkouts

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append((Format-ConsumerPageStart -PageName 'DKJ repos' -Trail @(@{ Href = '/consumers'; Label = 'Consumers' }) -Style (Get-DkjRepoCardStyle)))
    if ($Query.Error) {
        [void]$sb.AppendLine('<p class="msg--warn" role="alert">GitHub could not be read: ' + (& $e $Query.Error) + '. The checkouts on this machine are shown without their issues.</p>')
    }
    if ($CheckMeta.CheckFailed) {
        [void]$sb.AppendLine('<p class="msg--warn" role="alert">check-consumers.ps1 could not be run: ' + (& $e $CheckMeta.CheckFailed) + '. The cards are shown without their status.</p>')
    }
    # Four to a row, each card three lines at most -- its name, its facts, its checkout -- a longer one cut off with
    # an ellipsis and whole in its tooltip (Maikel, October 28, 2026). The house grids stop at three, so the four
    # columns are this page's own layer (.dr-repos), never a house class redefined; .card-grid gives it the house
    # padding every container of cards keeps.
    [void]$sb.AppendLine('<div class="card-grid dr-repos" id="repos">')
    [void]$sb.Append((Format-DkjRepoCardsHtml -Query $Query -Checkouts $Checkouts -Consumers $Consumers -Heading 2))
    [void]$sb.AppendLine('</div>')
    if (-not @($set.Rows).Count) { [void]$sb.AppendLine('<p class="note">No DKJ-Solutions repo was found, on GitHub or beside this repo.</p>') }
    $nArch = @(@($Query.Archived) | Where-Object { $_ -and -not $set.ByRepo.ContainsKey($_) }).Count
    if ($nArch) { [void]$sb.AppendLine('<p class="note">' + $nArch + ' archived repo' + $(if ($nArch -ne 1) { 's are' } else { ' is' }) + ' left out.</p>') }

    $secs = { param($m) if ($null -ne $m.Seconds) { ' in ' + ([double]$m.Seconds).ToString('0.0', [Globalization.CultureInfo]::InvariantCulture) + 's' } else { '' } }
    $checked = if ($CheckMeta.GeneratedAt) { ' The status is read from <code>check-consumers.ps1</code>, checked ' + (& $e $CheckMeta.GeneratedAt) + (& $secs $CheckMeta) + '.' } else { '' }
    [void]$sb.Append((Format-ConsumerPageEnd -FooterHtml ('Read with one <code>gh api graphql</code> call and from the checkouts beside this repo, ' + (& $e $Meta.GeneratedAt) + (& $secs $Meta) + '.' + $checked + ' (<a class="cd-link" href="/refresh?page=consumers/dkj">read again</a>). Served on 127.0.0.1 only, by <code>scripts/dashboard/serve-consumer-dashboard.ps1</code>.')))
    return $sb.ToString()
}

function Format-DkjRepoPageHtml {
    <#
        A DKJ repo's own page, /consumers/dkj/<name> (Maikel, October 28, 2026): the trail Home > Consumers > DKJ
        repos > the repo, then a GitHub card and a This machine card side by side, with no group head
        (Format-DkjRepoCardHtml), and Lenses (Format-RepoLensesCardHtml, which the server hands in as -LensesHtml and
        -LensesStyle). -Consumer is its entry in the register or $null; -Meta is @{ GeneratedAt; Seconds } of the
        GitHub read.
    #>
    param(
        [Parameter(Mandatory = $true)][hashtable]$Row,
        [AllowNull()]$Checkout,
        [AllowNull()]$Consumer,
        [AllowEmptyString()][string]$LensesHtml = '',
        [AllowEmptyString()][string]$LensesStyle = '',
        [Parameter(Mandatory = $true)][hashtable]$Meta
    )
    $e = { param($v) ConvertTo-DashboardText $v }
    $sb = New-Object System.Text.StringBuilder
    $style = (Get-DkjRepoCardStyle) + $(if ($LensesStyle) { "`n" + $LensesStyle } else { '' })
    [void]$sb.Append((Format-ConsumerPageStart -PageName ([string]$Row.Name) -Trail @(@{ Href = '/consumers'; Label = 'Consumers' }, @{ Href = '/consumers/dkj'; Label = 'DKJ repos' }) -Style $style))
    # No group head (Maikel, October 28, 2026): the page's h1 names the repo and each card carries its own h2.
    [void]$sb.AppendLine('<div class="grid-2" id="repo">')
    [void]$sb.Append((Format-DkjRepoCardHtml -Row $Row -Checkout $Checkout -Consumer $Consumer))
    [void]$sb.AppendLine('</div>')
    if ($LensesHtml) { [void]$sb.Append($LensesHtml) }
    [void]$sb.AppendLine((Get-CopyButtonScript))
    $secs = if ($null -ne $Meta.Seconds) { ' in ' + ([double]$Meta.Seconds).ToString('0.0', [Globalization.CultureInfo]::InvariantCulture) + 's' } else { '' }
    [void]$sb.Append((Format-ConsumerPageEnd -FooterHtml ('Read with one <code>gh api graphql</code> call and from the checkouts beside this repo, ' + (& $e $Meta.GeneratedAt) + $secs + ' (<a class="cd-link" href="/refresh?page=consumers/dkj/' + (& $e $Row.Name) + '">read again</a>). Served on 127.0.0.1 only, by <code>scripts/dashboard/serve-consumer-dashboard.ps1</code>.')))
    return $sb.ToString()
}
