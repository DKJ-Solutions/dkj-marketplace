<#
.SYNOPSIS
    The judgement behind the consumer dashboard (#2976): read check-consumers.ps1's report into one
    record per connected repo, decide each repo's status, and render the page. No I/O -- the server
    (scripts/dashboard/serve-consumer-dashboard.ps1) reads the manifests, runs the check and asks git,
    and hands the results in, so every rule here is tested without a server.

.DESCRIPTION
    THE REPORT IS PARSED, NOT RE-IMPLEMENTED. check-consumers.ps1 is the one place that knows what a
    consumer's health means, and a second reading of the manifests would drift from it the day a check
    is added. So the dashboard runs it and splits its output on the block headers it already prints:
    '== consumer: <repo>' opens a repo, '-- plugin: <id>' opens a plugin inside it, and a line opening
    with a bracketed tag is a signal. The summary after the last block is not per-repo, so the parse
    stops at it.

    A DRIFT BLOCK BELONGS TO THE REPO ITS HEADER NAMES (#2997). '-- drift-check: <repo>' reopens that
    repo, and its two summary lines become the repo's Drift record: dead copies and drifted agent defs,
    and persona drift with how many were compared. Only an [ERROR] in it -- the check's own verdict on
    agent-def drift -- becomes a signal; the per-file [DRIFTED]/[IDENTICAL] lines carry local paths and
    are already counted in the summary. Persona drift stays informational, as in the check, so it never
    changes a status on its own.

    ANY TAG IS A SIGNAL, NOT A FIXED LIST (#2995). Besides [ERROR], [INFO], [OK] and [SKIP] the check
    prints non-counting markers inside a consumer block -- [INVENTORY], [UNLISTED], [UNREGISTERED],
    [NOT-INSTALLED-HERE] -- and a parser that named four tags dropped them, so such a repo read as in
    sync. Every tag other than ERROR, OK and SKIP is read as INFO: a note, never an error, which is how
    the check itself counts them.

    STATUS, worst first: 'bad' (an [ERROR]), 'warn' (an [INFO]), 'skip' (the checkout is not on this
    machine, so nothing was checked) and 'good'. A skipped repo is not called healthy: nothing was read.

    ONE FUNCTION HERE TOUCHES THE DISK: Resolve-RegisteredCheckout asks whether a candidate folder exists,
    because the server and scripts/dashboard/repo-session.ps1 (#3231) must resolve a checkout the same way.

    EVERY VALUE THAT REACHES THE PAGE IS ESCAPED. Manifest fields and git subjects come from other
    repositories, so they are text, never markup.

    Pure ASCII (repo convention for .ps1). Tested by scripts/tests/consumer-dashboard.tests.ps1 --
    change one, run the other.
#>

# The plugins' page parts: dkj-repo-workflow's shared head and escape, and dkj-repo-workflow-dkj' product layout -- the site header and the
# breadcrumb bar (#3831). This repo is their source, so they are read from its own tree, dkj-repo-workflow's first.
. (Join-Path $PSScriptRoot '..\..\plugins\dkj-repo-workflow\apps\admin\lib\general-pages-lib.ps1')
. (Join-Path $PSScriptRoot '..\..\plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-dkj\scripts\lib\product-pages-lib.ps1')

function Get-ProductPages {
    <#
        The pages the product's home page links, in the order it lists them: each a route on this server, its
        label the page's own name as its breadcrumb reads it, and one line on what it shows. The general pages
        are the plugin admin's, which the home page links as one card (#3540). Specialists is no longer one of
        them: the specialists are the dkj-subagents teams', so they live on those teams' own Plugins pages.
        Here rather than in dev-pages-lib (which loads this lib) because the Consumers page below draws them as its
        header's menu (Get-ProductMenu).
        Items are the sub-pages the home page lists under a page on a phone (Format-ProductHomeHtml), each
        @{ Href; Label }: the owner groups under Consumers, and under Plugins its two top-level entries -- the
        dkj-subagents teams' group and dkj-repo-workflow, which carries the add-ons -- as /plugins lists them.
    #>
    $groups = @(Get-DashboardOwnerGroups | ForEach-Object { @{ Href = '/consumers/' + $_.Key; Label = $_.Label } })
    @(
        @{ Href = '/consumers';  Label = 'Consumers';   Sub = 'Every repo that installs plugins from this marketplace, registered under consumers/ and checked by check-consumers.ps1 on this machine'; Icon = 'consumers'; Items = $groups }
        @{ Href = '/plugins';     Label = 'Plugins'; Sub = 'Every plugin this marketplace ships, its version and what it holds'; Icon = 'marketplace'
            Items = @(@{ Href = '/plugins/dkj-subagents'; Label = 'dkj-subagents' }, @{ Href = '/plugins/dkj-repo-workflow'; Label = 'dkj-repo-workflow' }) }
        # The ten opportunities a comparison of the Claude Code docs against this repo found, one page each (#3906).
        @{ Href = '/docs-coverage'; Label = 'Docs coverage'; Sub = 'Every Claude Code docs page and how this repo stands to it'; Icon = 'claude' }
        # The product's own Settings, last as on Admin (Maikel, November 4, 2026): its theme. No width, which is full
        # here as on Admin (Dave, November 4, 2026).
        @{ Href = '/settings';   Label = 'Settings';    Sub = 'How this product looks on this device: its theme'; Icon = 'settings' }
    )
}

function Get-ProductMenu {
    <#
        The product's site header menu (Format-SiteHeaderHtml -Menu), in the home page's card order: the
        Admin first, then its own pages (Get-ProductPages). Admin links '/admin', this server's 303 to
        the plugin admin, because Admin's port is only known once it answers (Get-GeneralPagesUrl) and a
        menu drawn on every page should not ask it each time.
    #>
    @(@{ Label = 'Admin'; Href = '/admin' }) + @(Get-ProductPages | ForEach-Object { @{ Label = $_.Label; Href = $_.Href } })
}

function Get-ProductBottomBar {
    <#
        The product's bottom bar on a phone (Format-BottomBarHtml, house-product.css "Bottom bar"), after the mobile
        navigation wireframe: Home and the two pages with sections of their own, Consumers and Plugins; More, which
        the bar adds itself, links the /more page with everything else (Admin, Docs coverage, Settings; #4125). Each icon is a
        line drawing at the bar's own size: Home a house, the other two their home-page card's (Admin's icon set).
    #>
    $svg = { param($d) '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">' + $d + '</svg>' }
    @(
        @{ Label = 'Home'; Href = '/'; Icon = (& $svg '<path d="M3 11l9-7 9 7"/><path d="M5 10v10h14V10"/>') }
        @{ Label = 'Consumers'; Href = '/consumers'; Icon = (& $svg '<path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="8.5" cy="7" r="4"/><path d="M17 11l2 2 4-4"/>') }
        @{ Label = 'Plugins'; Href = '/plugins'; Icon = (& $svg '<path d="M4 4h16l1 5H3z"/><path d="M5 9v11h14V9"/><path d="M10 20v-5h4v5"/>') }
    )
}

function ConvertFrom-ConsumerCheckOutput {
    <#
        Splits check-consumers.ps1's text report into @{ <repo> = @{ Signals = list; Drift } }. Each
        signal is @{ Level; Plugin; Text }, with Plugin '' for a repo-level signal and Text stripped of the
        '<repo>: ' or '<repo> / <plugin>: ' prefix the check repeats on every line. Drift is $null, or
        @{ Dead; Drifted; PersonaDrifted; PersonaCompared } from the repo's drift block.
    #>
    param([AllowEmptyCollection()][AllowNull()][string[]]$Lines)
    $result = [ordered]@{}
    $repo = $null
    $plugin = ''
    $inDrift = $false
    foreach ($raw in @($Lines)) {
        if ($null -eq $raw) { continue }
        $line = [string]$raw
        $opens = if ($line -match '^== consumer: (\S+)\s*$') { 'consumer' } elseif ($line -match '^-- drift-check: (\S+)\s*$') { 'drift' } else { '' }
        if ($opens) {
            $repo = $Matches[1]
            $plugin = ''
            $inDrift = ($opens -eq 'drift')
            if (-not $result.Contains($repo)) { $result[$repo] = @{ Signals = New-Object System.Collections.ArrayList; Drift = $null } }
            if ($inDrift) { $result[$repo].Drift = @{ Dead = $null; Drifted = $null; PersonaDrifted = $null; PersonaCompared = $null } }
            continue
        }
        if ($line -match '^Summary:') { $repo = $null; continue }
        if ($null -eq $repo) { continue }
        if ($inDrift) {
            $d = $result[$repo].Drift
            if ($line -match 'Agent-def summary: \d+ missing, (\d+) identical \(dead copies\), (\d+) drifted') {
                $d.Dead = [int]$Matches[1]; $d.Drifted = [int]$Matches[2]; continue
            }
            if ($line -match 'Persona drift is INFORMATIONAL.*: (\d+) drifted of (\d+) compared') {
                $d.PersonaDrifted = [int]$Matches[1]; $d.PersonaCompared = [int]$Matches[2]; continue
            }
            if ($line -notmatch '^\s+\[ERROR\]\s') { continue }
        }
        if ($line -match '^\s+-- plugin: (\S+)\s*$') { $plugin = $Matches[1]; continue }
        if ($line -match '^\s+\[([A-Z][A-Z-]*)\]\s+(.*)$') {
            $level = $Matches[1]
            if ($level -notin @('ERROR', 'OK', 'SKIP')) { $level = 'INFO' }
            $text = $Matches[2].Trim()
            $prefixes = @()
            if ($plugin) { $prefixes += "$repo / $plugin`: " }
            $prefixes += "$repo`: "
            foreach ($p in $prefixes) {
                if ($text.StartsWith($p, [StringComparison]::Ordinal)) { $text = $text.Substring($p.Length); break }
            }
            [void]$result[$repo].Signals.Add(@{ Level = $level; Plugin = $plugin; Text = $text })
        }
    }
    return $result
}

function Get-ConsumerStatus {
    <# 'bad', 'warn', 'skip' or 'good' for one repo's signals, worst first. #>
    param([AllowEmptyCollection()][AllowNull()][object[]]$Signals)
    $levels = @(@($Signals) | Where-Object { $_ } | ForEach-Object { [string]$_.Level })
    if ($levels -contains 'ERROR') { return 'bad' }
    if ($levels -contains 'INFO') { return 'warn' }
    if ($levels -contains 'SKIP') { return 'skip' }
    return 'good'
}

function Get-ConsumerInstalledVersion {
    <#
        The installed plugin version for one repo, read from the check's own per-plugin line ('machine
        record is on the source version (vX)' or 'machine record is on vA, source on vB') -- by its text,
        whatever its tag, so no tag list is hard-coded here (#2996). Returns @{ Version; Plugin; Mixed }
        for the LOWEST version, Mixed when the plugins disagree, or $null when no plugin reported one.
    #>
    param([AllowEmptyCollection()][AllowNull()][object[]]$Signals)
    $found = @()
    foreach ($s in @($Signals | Where-Object { $_ -and $_.Plugin })) {
        if ([string]$s.Text -match 'machine record is on (?:the source version \()?v(\d+(?:\.\d+){1,3})\b') {
            $found += @{ Version = [version]$Matches[1]; Plugin = [string]$s.Plugin }
        }
    }
    if (-not $found.Count) { return $null }
    $lowest = @($found | Sort-Object { $_.Version }, { $_.Plugin })[0]
    $mixed = @($found | ForEach-Object { [string]$_.Version } | Select-Object -Unique).Count -gt 1
    return @{ Version = [string]$lowest.Version; Plugin = $lowest.Plugin; Mixed = $mixed }
}

function Format-DashboardInstalledVersion {
    <# The Overview cell: '-' when the checkout is not here, the version, and the plugin when they differ. #>
    param([AllowNull()]$Consumer)
    if (-not $Consumer.Present) { return '-' }
    $v = Get-ConsumerInstalledVersion $Consumer.Signals
    if ($null -eq $v) { return 'no record' }
    $cell = 'v' + (ConvertTo-DashboardText $v.Version)
    if ($v.Mixed) { $cell += ' <code>' + (ConvertTo-DashboardText $v.Plugin) + '</code>' }
    return $cell
}

function Format-DashboardDrift {
    <#
        One short line for a repo's Drift record (#2997), or '' when it has none: dead copies, drifted
        agent defs, and drifted personas of those compared. A count the check did not print reads '?'.
    #>
    param([AllowNull()]$Drift)
    if ($null -eq $Drift) { return '' }
    $n = { param($v) if ($null -eq $v) { '?' } else { [string][int]$v } }
    return 'Drift: ' + (& $n $Drift.Dead) + ' dead copies &#183; ' + (& $n $Drift.Drifted) + ' drifted agent defs &#183; ' +
        (& $n $Drift.PersonaDrifted) + ' of ' + (& $n $Drift.PersonaCompared) + ' personas drifted (informational)'
}

function Get-ConsumerCheckoutCandidates {
    <# The manifest's localCheckout as a list: one relative path, or several (#1524). #>
    param([AllowNull()]$LocalCheckout)
    return @(@($LocalCheckout) | Where-Object { $_ -and ([string]$_).Trim() } | ForEach-Object { ([string]$_).Trim() })
}

function ConvertTo-DashboardText {
    <# HTML-escapes one value for text or a quoted attribute. #>
    param([AllowNull()][AllowEmptyString()]$Value)
    if ($null -eq $Value) { return '' }
    return ([string]$Value).Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;').Replace("'", '&#39;')
}

function Test-DashboardCheckoutInScope {
    <#
        True when the resolved checkout -Full lies under -ScopeRoot at a path boundary -- the same bound
        check-consumers.ps1 sets (two levels above this repo). A manifest is data from a public repo, and
        the server runs git in the folder it names, so a relative '..\..\..' must not leave that root.
    #>
    param([Parameter(Mandatory = $true)][string]$Full, [Parameter(Mandatory = $true)][string]$ScopeRoot)
    $f = $Full.Replace('/', '\').TrimEnd('\')
    $r = $ScopeRoot.Replace('/', '\').TrimEnd('\')
    if (-not $r) { return $false }
    return $f.StartsWith($r + '\', [StringComparison]::OrdinalIgnoreCase)
}

function Resolve-RegisteredCheckout {
    <#
        The first of a manifest's localCheckout candidates that is a folder on this machine, as a full path, or
        $null. The manifest is data from a public repo and git runs in the folder it names, so a candidate is
        held to check-consumers' own bound: relative to -Root, and resolving under -ScopeRoot.
    #>
    param([Parameter(Mandatory = $true)][string]$Root, [AllowNull()]$LocalCheckout, [Parameter(Mandatory = $true)][string]$ScopeRoot)
    foreach ($cand in @(Get-ConsumerCheckoutCandidates $LocalCheckout)) {
        if ([System.IO.Path]::IsPathRooted($cand)) { continue }
        $full = [System.IO.Path]::GetFullPath((Join-Path $Root $cand))
        if (-not (Test-DashboardCheckoutInScope -Full $full -ScopeRoot $ScopeRoot)) { continue }
        if (Test-Path -LiteralPath $full -PathType Container) { return $full }
    }
    return $null
}

function Resolve-ConsumerRepo {
    <#
        The registered repos a person means by -Name (#3231): the full 'owner/name', the name alone, the name
        without its 'dkj-' prefix, or the manifest's file name -- compared without case and without
        punctuation, so 'lifehub', 'life-hub' and 'dkj-lifehub' all name DKJ-Solutions/dkj-lifehub. Where no
        name matches whole, a name that CONTAINS it does. -Consumers are @{ Repo; File }; returns every match,
        so a caller can refuse an ambiguous one rather than guess.
    #>
    param([AllowEmptyCollection()][Parameter(Mandatory = $true)][object[]]$Consumers, [Parameter(Mandatory = $true)][string]$Name)
    $norm = { param($s) ((([string]$s).ToLowerInvariant() -replace '\.json$', '') -replace '[^a-z0-9]', '') }
    $want = & $norm $Name
    if (-not $want) { return @() }
    $keys = {
        param($c)
        $short = ([string]$c.Repo -split '/')[-1]
        @((& $norm $c.Repo), (& $norm $short), (& $norm ($short -replace '^dkj-', '')), (& $norm $c.File)) | Where-Object { $_ }
    }
    $all = @($Consumers | Where-Object { $_ })
    $exact = @($all | Where-Object { @(& $keys $_) -contains $want })
    if ($exact.Count) { return $exact }
    return @($all | Where-Object { @(& $keys $_ | Where-Object { $_.Contains($want) }).Count })
}

function ConvertTo-PowerShellLiteral {
    <#
        -Value as a single-quoted PowerShell string. PowerShell reads the typographic quotes U+2018 to U+201B as
        single quotes too, so each of them is doubled as well -- a Dutch prompt with "dossier's" written with a
        curly apostrophe would otherwise end the string there and run the rest as code.
    #>
    param([AllowEmptyString()][Parameter(Mandatory = $true)][string]$Value)
    $quotes = "['" + [char]0x2018 + [char]0x2019 + [char]0x201A + [char]0x201B + ']'
    return "'" + ([regex]::Replace($Value, $quotes, { param($m) $m.Value + $m.Value })) + "'"
}

function Format-RepoSessionCommand {
    <#
        The PowerShell line that opens Claude Code in one checkout (#3231), with -Prompt as its first message
        when one is given. The DKJ repos page shows it to copy; repo-session.ps1 runs it in a window of its own.
    #>
    param([Parameter(Mandatory = $true)][string]$Path, [AllowEmptyString()][string]$Prompt = '')
    $line = 'Set-Location -LiteralPath ' + (ConvertTo-PowerShellLiteral $Path) + '; claude'
    if ($Prompt) { $line += ' ' + (ConvertTo-PowerShellLiteral $Prompt) }
    return $line
}

function ConvertFrom-IssueListJson {
    <#
        The issues in `gh issue list --json number,title` output, one array element per issue (#3972).
        Windows PowerShell 5.1's ConvertFrom-Json emits a JSON array as ONE pipeline object, so
        @(... | ConvertFrom-Json) wraps the whole list into a single element: Count reads 1 and .number
        member-enumerates into System.Object[]. Enumerating after the parse unrolls it in both editions.
    #>
    param([AllowNull()][AllowEmptyCollection()][string[]]$Json)
    $text = ($Json -join "`n").Trim()
    if (-not $text) { return , @() }
    $parsed = $text | ConvertFrom-Json
    return , @($parsed | ForEach-Object { $_ })
}

function Get-ConsumerOwnerGroup {
    <#
        The group a repo is shown under, by the owner in its 'owner/name' slug: 'bwj' (BWJ-Development),
        'dkj' (DKJ-Solutions) or 'other' for any other owner, a personal account included. Read from the
        slug so a newly registered repo lands in its group without an edit here.
    #>
    param([AllowNull()][AllowEmptyString()][string]$Repo)
    $owner = if ($Repo -and $Repo.Contains('/')) { $Repo.Split('/')[0].ToLowerInvariant() } else { '' }
    switch ($owner) {
        'bwj-development' { return 'bwj' }
        'dkj-solutions'   { return 'dkj' }
        default           { return 'other' }
    }
}

function Get-DashboardOwnerGroups {
    <#
        The groups in page order (DKJ, BWJ, Other; owner, October 26, 2026): each with its card label on /consumers,
        the heading of its own page at /consumers/<Key>, and whose repos it holds.
    #>
    return @(
        @{ Key = 'dkj';   Label = 'DKJ';   Title = 'DKJ repos';   Owner = 'owned by DKJ-Solutions' },
        @{ Key = 'bwj';   Label = 'BWJ';   Title = 'BWJ repos';   Owner = 'owned by BWJ-Development' },
        @{ Key = 'other'; Label = 'Other'; Title = 'Other repos'; Owner = 'owned by anyone else, a personal account included' })
}

function Format-DashboardGroupSummary {
    <# One line for a group: how many repos, then how many in each status, worst first -- '3 repos &#183; 1 needs action &#183; 2 in sync'. #>
    param([AllowEmptyCollection()][AllowNull()][object[]]$Members)
    $all = @($Members | Where-Object { $_ })
    $parts = @("$($all.Count) repo" + $(if ($all.Count -ne 1) { 's' } else { '' }))
    foreach ($s in @(
            @{ Key = 'bad';  One = 'needs action';        Many = 'need action' },
            @{ Key = 'warn'; One = 'has notes';           Many = 'have notes' },
            @{ Key = 'skip'; One = 'not on this machine'; Many = 'not on this machine' },
            @{ Key = 'good'; One = 'in sync';             Many = 'in sync' })) {
        $n = @($all | Where-Object { $(if ([string]$_.Status -in @('bad', 'warn', 'skip')) { [string]$_.Status } else { 'good' }) -eq $s.Key }).Count
        if ($n) { $parts += "$n " + $(if ($n -eq 1) { $s.One } else { $s.Many }) }
    }
    return ($parts -join ' &#183; ')
}

function Get-DashboardStatusBadge {
    <# The house-style badge and the word for a status. #>
    param([string]$Status)
    switch ($Status) {
        'bad'  { return @{ Class = 'badge--bad';     Mark = '!'; Word = 'Needs action' } }
        'warn' { return @{ Class = 'badge--warn';    Mark = 'i'; Word = 'Has notes' } }
        'skip' { return @{ Class = 'badge--neutral'; Mark = '-'; Word = 'Not on this machine' } }
        default { return @{ Class = 'badge--good';   Mark = '&#10003;'; Word = 'In sync' } }
    }
}

function Test-LensFilled {
    <#
        True when a repo lens says something beyond its scaffold: a line is left once the frontmatter, the HTML
        comments, the headings, the blockquotes and the blank lines are taken away. The VUL-IN marker cannot
        answer this, because a lens that has been filled in still carries it now and then (measured October 28,
        2026: xoxowildhearts' 05-06 lens holds 13 KB under a 'Specific to this repo (VUL-IN)' heading).
    #>
    param([AllowNull()][AllowEmptyString()][string]$Text)
    if (-not $Text) { return $false }
    $body = ($Text -replace '(?s)\A---\r?\n.*?\r?\n---\r?\n', '') -replace '(?s)<!--.*?-->', ''
    return [bool](@($body -split '\r?\n' | Where-Object { $_.Trim() -and $_ -notmatch '^\s*[#>]' }).Count)
}

function Format-DashboardBytes {
    <# A size as the page prints it: bytes under 1 KB, else whole KB. #>
    param([int64]$Bytes)
    if ($Bytes -lt 1024) { return "$Bytes B" }
    return ([math]::Round($Bytes / 1024)).ToString([Globalization.CultureInfo]::InvariantCulture) + ' KB'
}

function Get-CheckoutLenses {
    <#
        A DKJ repo page's Lenses (Maikel, October 28, 2026): each specialist-<id>-lens.md in -Path's
        .dkj/dkj-subagents/lenses/ (or the pre-#4607 .claude/specialists/lenses/) with its size, whether it is filled in (Test-LensFilled) and whether it still
        carries VUL-IN; $null where -Path is empty or holds no lens folder. A lens that cannot be read counts as a
        scaffold. The server reads it on every request -- one folder of small files -- and hands the answer to
        Format-RepoLensesCardHtml. THIS FUNCTION READS THE DISK, unlike the formatters beside it.
    #>
    param([AllowEmptyString()][string]$Path)
    if (-not $Path) { return $null }
    $dir = Join-Path $Path '.dkj\dkj-subagents\lenses'
    # The seam's pre-#4607 home, for a consumer checkout not yet moved.
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) { $dir = Join-Path $Path '.claude\specialists\lenses' }
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) { return $null }
    $lenses = @()
    foreach ($f in @(Get-ChildItem -LiteralPath $dir -File -Filter 'specialist-*-lens.md' -ErrorAction SilentlyContinue | Sort-Object Name)) {
        if ($f.Name -notmatch '^specialist-(\d\d-\d\d)-lens\.md\z') { continue }
        $id = $Matches[1]
        $text = ''
        try { $text = [System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::UTF8) } catch { $text = '' }
        $lenses += @{ Id = $id; Bytes = [int64]$f.Length; Filled = (Test-LensFilled $text); Marked = $text.Contains('VUL-IN') }
    }
    # The comma keeps an empty folder an empty list rather than $null, which would read as no folder at all.
    return , $lenses
}

function Format-RepoLensesCardHtml {
    <#
        The Lenses card on a DKJ repo's own page, /consumers/dkj/<name> (Maikel, October 28, 2026): what the
        checkout's .dkj/dkj-subagents/lenses/ holds. -Lenses is a list of @{ Id; Bytes; Filled; Marked }, or
        $null where there is no checkout here or it has no lens folder; -Names maps an id to its specialist's
        name, and an id it lacks is shown bare. The filled-in lenses (Test-LensFilled) are the house facts list in columns, big to
        small (Maikel, the same day), and a lens filled in yet still marked VUL-IN is tagged; the scaffolds
        are one line under it. Returns @{ Html; Style }, the server reading the disk so this stays a pure
        function.
    #>
    param(
        [AllowNull()][AllowEmptyCollection()][object[]]$Lenses,
        [hashtable]$Names = @{}
    )
    $e = { param($v) ConvertTo-DashboardText $v }
    $nameOf = { param($id) if ($Names.ContainsKey($id) -and $Names[$id]) { [string]$Names[$id] } else { '' } }
    $all = @($Lenses | Where-Object { $_ })
    $filled = @($all | Where-Object { $_.Filled } | Sort-Object @{ Expression = { [int64]$_.Bytes }; Descending = $true }, @{ Expression = { [string]$_.Id } })
    $scaffolds = @($all | Where-Object { -not $_.Filled } | Sort-Object @{ Expression = { [string]$_.Id } })
    # Summed by hand: Measure-Object -Property reads no hashtable key in Windows PowerShell 5.1.
    $bytes = [int64]0; foreach ($l in $filled) { $bytes += [int64]$l.Bytes }
    $summary = if ($null -eq $Lenses) { 'Not read on this machine' }
               else { "$($all.Count) lens" + $(if ($all.Count -ne 1) { 'es' } else { '' }) + " &#183; $($filled.Count) filled in" + $(if ($filled.Count) { ' &#183; ' + (Format-DashboardBytes $bytes) } else { '' }) }

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<div class="grid-2" id="lenses">')
    [void]$sb.AppendLine('<div class="grid__head"><h2>Lenses</h2><p class="card__sub">' + $summary + '</p></div>')
    [void]$sb.AppendLine('<section class="card grid__full">')
    [void]$sb.AppendLine('<div>')
    if ($null -eq $Lenses) {
        [void]$sb.AppendLine('<p class="note">No checkout of this repo on this machine holds <code>.dkj/dkj-subagents/lenses/</code>.</p>')
    } elseif (-not $all.Count) {
        [void]$sb.AppendLine('<p class="note">Its <code>.dkj/dkj-subagents/lenses/</code> holds no lens.</p>')
    } else {
        if ($filled.Count) {
            [void]$sb.AppendLine('<dl class="facts cd-lenses">')
            foreach ($l in $filled) {
                $mark = if ($l.Marked) { ' <span class="tag tag--warn" title="Filled in, and still marked VUL-IN">VUL-IN</span>' } else { '' }
                [void]$sb.AppendLine('<div><dt><code>' + (& $e $l.Id) + '</code>' + $(if ($n = & $nameOf ([string]$l.Id)) { ' ' + (& $e $n) } else { '' }) + $mark + '</dt><dd>' + (Format-DashboardBytes ([int64]$l.Bytes)) + '</dd></div>')
            }
            [void]$sb.AppendLine('</dl>')
        } else {
            [void]$sb.AppendLine('<p class="note">Every lens is still its scaffold.</p>')
        }
        if ($filled.Count -and $scaffolds.Count) {
            $list = ($scaffolds | ForEach-Object { $n = & $nameOf ([string]$_.Id); '<code>' + (& $e $_.Id) + '</code>' + $(if ($n) { ' ' + (& $e $n) } else { '' }) }) -join ', '
            [void]$sb.AppendLine('<p class="meta cd-scaffolds">Scaffolds only (' + $scaffolds.Count + '): ' + $list + '</p>')
        }
    }
    [void]$sb.AppendLine('</div>')
    [void]$sb.AppendLine('</section>')
    [void]$sb.AppendLine('</div>')

    $style = @(
        # Columns of at least 240px, filled top to bottom, so big to small reads down each column and the card stays short.
        '.cd-lenses { columns: 240px; column-gap: var(--spacing-8); }',
        '.cd-lenses > div { break-inside: avoid; }',
        '.cd-lenses dt code { font-size: var(--text-xs); }',
        '.cd-scaffolds { white-space: normal; margin-top: var(--spacing-3); }') -join "`r`n"
    return @{ Html = $sb.ToString(); Style = $style }
}

function Format-ConsumerPageStart {
    <#
        A consumer page up to and including its h1: the head with the repo layer's style (-Style added to it),
        Admin's banner, the site header, the trail from Home through -Trail (a list of @{ Href; Label }) to
        -PageName, and the intro holding the h1. Format-ConsumerPageEnd closes it.
    #>
    param([Parameter(Mandatory = $true)][string]$PageName, [AllowEmptyCollection()][object[]]$Trail = @(), [AllowEmptyString()][string]$Style = '')
    $e = { param($v) ConvertTo-DashboardText $v }
    $name = & $e $PageName
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<!doctype html>')
    [void]$sb.AppendLine('<html lang="en" data-theme-default="lilac" data-width-default="full" data-theme-key="general-pages">')
    [void]$sb.AppendLine('<head>')
    [void]$sb.AppendLine('<meta charset="utf-8">')
    [void]$sb.AppendLine('<meta name="viewport" content="width=device-width, initial-scale=1">')
    [void]$sb.AppendLine('<title>dkj-marketplace -- ' + $name + '</title>')
    [void]$sb.AppendLine('<link rel="stylesheet" href="/house-style.css">')
    # The product layer on top of the core (#3831): this page is the product's.
    foreach ($sheet in (Get-ProductStylesheets)) { [void]$sb.AppendLine('<link rel="stylesheet" href="' + $sheet + '">') }
    [void]$sb.AppendLine('<script src="/house-theme.js"></script>')
    # One width, full, as on Admin (Dave, November 4, 2026): another screen is judged in the Simple Browser's own
    # device emulation, so the product offers no width choice.
    [void]$sb.AppendLine((Get-AdminWidthScript))
    # The repo layer: only names the house file does not define (.cd-*), spaced from the house scale.
    # The page keeps Admin's frame (breadcrumb bar, settings button, intro, page column; #3066), so
    # this layer styles only what is inside its cards, never the blocks the house style fixes.
    [void]$sb.AppendLine('<style>')
    # The links take the house highlight (--primary), the tinted head and the lines --bg-3, and the notes --primary-muted.
    [void]$sb.AppendLine('.cd-link { color: var(--primary); text-underline-offset: 2px; }')
    # A repo's card on its own page: its paths and plugin ids wrap rather than run past it on a phone (#4113).
    [void]$sb.AppendLine('.cd-card { overflow-wrap: anywhere; }')
    [void]$sb.AppendLine('.cd-group-summary { margin: 0 0 var(--spacing-3); }')
    [void]$sb.AppendLine('.cd-repo { display: flex; align-items: center; gap: var(--spacing-2); }')
    [void]$sb.AppendLine('.cd-repo__name { margin: 0; font-weight: var(--font-weight-bold); }')
    [void]$sb.AppendLine('.cd-signals { display: flex; flex-direction: column; gap: var(--spacing-0-5); list-style: none; padding: 0; margin: var(--spacing-2) 0 0; }')
    [void]$sb.AppendLine('.cd-signals li { display: flex; gap: var(--spacing-2); align-items: flex-start; padding: var(--spacing-1-5) var(--spacing-2); background: var(--bg-3); font-size: var(--text-sm); }')
    [void]$sb.AppendLine('.cd-signals li .badge { margin-top: 1px; }')
    [void]$sb.AppendLine('.cd-signals code, .cd-plugins code { font-size: var(--text-xs); }')
    [void]$sb.AppendLine('.cd-plugins { display: flex; flex-wrap: wrap; gap: var(--spacing-1-5) var(--spacing-4); margin-top: var(--spacing-2); font-size: var(--text-sm); color: var(--primary-muted); }')
    [void]$sb.AppendLine('.cd-status { display: inline-flex; align-items: center; gap: var(--spacing-1-5); }')
    if ($Style) { [void]$sb.AppendLine($Style) }
    [void]$sb.AppendLine('</style>')
    [void]$sb.AppendLine('</head>')
    [void]$sb.AppendLine('<body>')
    # No general banner: it is Admin's alone, never a product page's (Dave, November 4, 2026).
    # The house site header, holding the settings button, then the breadcrumb bar under it: its trail from Home to this page.
    # Tagged 'product': this page is the product's, beside the plugin's admin (#3540).
    # The menu is the product's pages (Get-ProductMenu), the Consumers page marked.
    # On a phone the header carries a back cell and the page's name instead of the bar (#4048).
    [void]$sb.Append((Format-SiteHeaderHtml -Name 'dkj-marketplace' -Href '/' -Tag 'product' -Menu @(Get-ProductMenu) -Current '/consumers' `
        -Back (Get-SiteHeaderBack -Trail @($Trail | Where-Object { $_ })) -PageTitle $PageName -NoMenuToggle -NoMenuDialog))
    [void]$sb.Append((Format-ProductBreadcrumbBarHtml -Trail @($Trail | Where-Object { $_ }) -Current $PageName))
    # On a phone the product's bottom bar, Consumers current; its More is the /more page (#4125), so the header has no
    # toggle and draws no menu dialog.
    [void]$sb.Append((Format-BottomBarHtml -Items @(Get-ProductBottomBar) -Current '/consumers' -MoreHref '/more'))
    [void]$sb.AppendLine('<main class="page-column">')

    # The intro is a <div>, never a <header>, which the house style lays out as a flex row.
    [void]$sb.AppendLine('<div>')
    # The h1 alone: no lead and no tiles, on the overview or a group's page (owner, October 26, 2026). The cards and
    # the group summary lines carry the counts.
    [void]$sb.AppendLine('<h1>' + $name + '</h1>')
    [void]$sb.AppendLine('</div>')
    return $sb.ToString()
}

function Format-ConsumerPageEnd {
    <# A consumer page's closing lines, after Format-ConsumerPageStart: -FooterHtml (the caller's own markup) as its footer note. #>
    param([AllowEmptyString()][string]$FooterHtml = '')
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<p class="note">' + $FooterHtml + '</p>')
    [void]$sb.AppendLine('</main>')
    [void]$sb.AppendLine('<script>DKJTheme.settings(document.getElementById("settings"), { label: "Settings", title: "Settings", theme: "Theme", reset: "Reset theme", light: "Light", dark: "Dark", widths: false });</script>')
    # The fit alarm, as the plugin's page shell closes every admin page (#3558).
    [void]$sb.AppendLine((Format-FitAlarmHtml))
    [void]$sb.AppendLine('</body>')
    [void]$sb.AppendLine('</html>')
    return $sb.ToString()
}

function Get-ConsumerRepoSlug {
    <#
        The last segment of a registered repo's own page, /consumers/<group>/<slug> (#4113): its name, or
        'owner--name' where another repo of -Members (its group's) has the same name, which only Other can hold, its
        repos having many owners. Neither a GitHub owner nor a repo name can hold a '/', and an owner no '--'.
    #>
    param([Parameter(Mandatory = $true)][string]$Repo, [AllowEmptyCollection()][object[]]$Members = @())
    $name = $Repo -replace '^.*/', ''
    $twins = @($Members | Where-Object { $_ -and ((([string]$_.Repo) -replace '^.*/', '') -ieq $name) -and ([string]$_.Repo) -ine $Repo }).Count
    if ($twins) { return ($Repo -replace '/', '--') }
    return $name
}

function Format-ConsumerRepoCardLinkHtml {
    <#
        A registered repo's card, opening its own page (/consumers/<group>/<slug>; a DKJ repo's is Format-DkjRepoPageHtml's,
        a BWJ or Other repo's Format-ConsumerRepoPageHtml's, #4113): its name without its owner, its status mark after the
        name, and a line of visibility, plugins and installed version. -Members is its group's repos, for the slug;
        -Heading the card's heading level. Its id is the anchor the group page's details once had, so an old link still
        lands on its card.
    #>
    param([Parameter(Mandatory = $true)][hashtable]$Consumer, [AllowEmptyCollection()][object[]]$Members = @(), [ValidateSet(2, 3)][int]$Heading = 3)
    $e = { param($v) ConvertTo-DashboardText $v }
    $c = $Consumer
    $b = Get-DashboardStatusBadge ([string]$c.Status)
    $badge = '<span class="badge badge--sm ' + $b.Class + '" title="' + $b.Word + '" aria-label="' + $b.Word + '">' + $b.Mark + '</span>'
    $n = @($c.Plugins).Count
    $sub = (& $e $c.Visibility) + ' &#183; ' + $n + ' plugin' + $(if ($n -ne 1) { 's' } else { '' }) + ' &#183; ' + (Format-DashboardInstalledVersion $c)
    $href = '/consumers/' + (Get-ConsumerOwnerGroup ([string]$c.Repo)) + '/' + (& $e (Get-ConsumerRepoSlug -Repo ([string]$c.Repo) -Members $Members))
    $id = 'repo-' + (([string]$c.Repo) -replace '[^A-Za-z0-9]+', '-').ToLowerInvariant()
    return (Format-AdminCardLinkHtml -Href $href -Label (([string]$c.Repo) -replace '^.*/', '') -SubHtml $sub -TitleBadgeHtml $badge -Heading $Heading -Id $id)
}

function Format-ConsumerRepoPageHtml {
    <#
        A BWJ or Other repo's own page, /consumers/<group>/<slug> (#4113): the trail Home > Consumers > its group's
        page > the repo, then its card (Format-ConsumerRepoCardHtml). The group's page is a card per repo opening this
        one, as the DKJ group's is, so on a phone the group reads as compact rows and a repo's report has a page of its
        own. -Members is its group's repos (for the slug), -Meta Format-ConsumerDashboardHtml's.
    #>
    param(
        [Parameter(Mandatory = $true)][hashtable]$Consumer,
        [AllowEmptyCollection()][object[]]$Members = @(),
        [Parameter(Mandatory = $true)][hashtable]$Meta
    )
    $e = { param($v) ConvertTo-DashboardText $v }
    $key = Get-ConsumerOwnerGroup ([string]$Consumer.Repo)
    $g = @(Get-DashboardOwnerGroups | Where-Object { $_.Key -eq $key })[0]
    $slug = Get-ConsumerRepoSlug -Repo ([string]$Consumer.Repo) -Members $Members
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append((Format-ConsumerPageStart -PageName (([string]$Consumer.Repo) -replace '^.*/', '') -Trail @(@{ Href = '/consumers'; Label = 'Consumers' }, @{ Href = '/consumers/' + $key; Label = $g.Title })))
    if ($Meta.CheckFailed) {
        [void]$sb.AppendLine('<p class="msg--warn" role="alert">check-consumers.ps1 could not be run: ' + (& $e $Meta.CheckFailed) + '. The register is shown without its signals.</p>')
    }
    [void]$sb.AppendLine('<div class="grid-2" id="repo">')
    [void]$sb.Append((Format-ConsumerRepoCardHtml -Consumer $Consumer))
    [void]$sb.AppendLine('</div>')
    $secs = if ($null -ne $Meta.Seconds) { ' in ' + ([double]$Meta.Seconds).ToString('0.0', [Globalization.CultureInfo]::InvariantCulture) + 's' } else { '' }
    [void]$sb.Append((Format-ConsumerPageEnd -FooterHtml ('Read from <code>check-consumers.ps1</code>, checked ' + (& $e $Meta.GeneratedAt) + $secs + ' (<a class="cd-link" href="/refresh?page=consumers/' + $key + '/' + (& $e $slug) + '">re-run the check</a>). Served on 127.0.0.1 only, by <code>scripts/dashboard/serve-consumer-dashboard.ps1</code>.')))
    return $sb.ToString()
}

function Format-ConsumerRepoCardHtml {
    <#
        One registered repo's details as a house card headed This machine, on its own page (Format-ConsumerRepoPageHtml,
        #4113): its full name and status, its visibility, checkout, GitHub link and manifest, and what the check says
        about it (Format-ConsumerRepoDetailsHtml). Its long paths and plugin ids wrap rather than run past the card on a
        phone (.cd-card). -Consumer is one of Format-ConsumerDashboardHtml's -Consumers.
    #>
    param([Parameter(Mandatory = $true)][hashtable]$Consumer)
    $e = { param($v) ConvertTo-DashboardText $v }
    $c = $Consumer
    $sb = New-Object System.Text.StringBuilder
    $b = Get-DashboardStatusBadge ([string]$c.Status)
    $anchor = 'repo-' + (([string]$c.Repo) -replace '[^A-Za-z0-9]+', '-').ToLowerInvariant()
    [void]$sb.AppendLine('<section class="card grid__full cd-card" id="' + $anchor + '">')
    [void]$sb.AppendLine('<div class="card__head"><h2>This machine</h2></div>')
    [void]$sb.AppendLine('<div class="cd-repo"><span class="badge ' + $b.Class + '" aria-hidden="true">' + $b.Mark + '</span><p class="cd-repo__name">' + (& $e $c.Repo) + '</p></div>')
    $where = (@(Get-ConsumerCheckoutCandidates $c.Checkout) | ForEach-Object { '<code>' + (& $e $_) + '</code>' }) -join ' or '
    $ghUrl = 'https://github.com/' + (& $e $c.Repo)
    [void]$sb.AppendLine('<p class="note">' + $b.Word + ' &#183; ' + (& $e $c.Visibility) + ' &#183; checkout ' + $where +
        ' &#183; <a class="cd-link" href="' + $ghUrl + '">GitHub</a> &#183; <code>consumers/' + (& $e $c.File) + '</code></p>')
    [void]$sb.Append((Format-ConsumerRepoDetailsHtml -Consumer $c))
    [void]$sb.AppendLine('</section>')
    return $sb.ToString()
}

function Format-ConsumerRepoDetailsHtml {
    <#
        What the register's check says about one repo, under the line that names it: its trunk's last commit, its
        plugins with their lens counts, the drift, and the check's findings (or that every check passes). The register's
        notes are not shown: they are the register's own log, for whoever keeps it (consumers/README.md), and run to
        tens of kilobytes a repo (Maikel, October 28, 2026). A BWJ or Other repo's card (Format-ConsumerRepoCardHtml) holds it; a DKJ repo's own Repo
        card lays the same facts out as a facts list of its own (Format-DkjRepoCardHtml).
    #>
    param([Parameter(Mandatory = $true)][hashtable]$Consumer)
    $e = { param($v) ConvertTo-DashboardText $v }
    $c = $Consumer
    $sb = New-Object System.Text.StringBuilder
    if ($c.Git -and $c.Git.Subject) {
        [void]$sb.AppendLine('<p class="meta" style="white-space: normal">Last commit on ' + (& $e $c.Git.Trunk) + ' ' + (& $e $c.Git.When) + ': ' + (& $e $c.Git.Subject) + '</p>')
    }
    [void]$sb.AppendLine('<div class="cd-plugins">')
    foreach ($p in @($c.Plugins)) {
        $n = @($p.Extensions).Count
        [void]$sb.AppendLine('<span><code>' + (& $e $p.Id) + '</code> &#183; ' + $n + ' lens' + $(if ($n -ne 1) { 'es' } else { '' }) + '</span>')
    }
    [void]$sb.AppendLine('</div>')
    $drift = Format-DashboardDrift $c.Drift
    if ($drift) { [void]$sb.AppendLine('<p class="meta" style="white-space: normal">' + $drift + '</p>') }
    $shown =@($c.Signals | Where-Object { $_.Level -eq 'ERROR' -or $_.Level -eq 'INFO' -or $_.Level -eq 'SKIP' })
    if ($shown.Count) {
        [void]$sb.AppendLine('<ul class="cd-signals">')
        foreach ($s in $shown) {
            $cls = switch ($s.Level) { 'ERROR' { 'badge--bad' } 'INFO' { 'badge--warn' } default { 'badge--neutral' } }
            $mk = switch ($s.Level) { 'ERROR' { '!' } 'INFO' { 'i' } default { '-' } }
            $who = if ($s.Plugin) { '<code>' + (& $e $s.Plugin) + '</code> ' } else { '' }
            [void]$sb.AppendLine('<li><span class="badge badge--sm ' + $cls + '" aria-label="' + $s.Level + '">' + $mk + '</span><span>' + $who + (& $e $s.Text) + '</span></li>')
        }
        [void]$sb.AppendLine('</ul>')
    } elseif ($c.Present) {
        $nOk = @($c.Signals | Where-Object { $_.Level -eq 'OK' }).Count
        [void]$sb.AppendLine('<p class="note">All ' + $nOk + ' checks pass.</p>')
    }
    return $sb.ToString()
}

function Format-ConsumerDashboardHtml {
    <#
        The whole page. -Consumers is a list of @{ Repo; Visibility; File; Checkout; Present; Plugins
        (list of @{ Id; Extensions }); Signals; Drift (see ConvertFrom-ConsumerCheckOutput, or $null); Status; Git (@{ Branch; Trunk; Subject; When }
        or $null) }. -Meta is @{ GeneratedAt; Seconds; CheckFailed }.
        It is the Consumers page under Admin on '/' (#3097): a two-crumb trail and its own h1. The
        facts card belongs to Admin, so this page ends on its footer note.

        -Group splits it in two (owner, October 26, 2026). Empty, it is /consumers: a section per owner group
        (Get-DashboardOwnerGroups) holding that group's repo cards, the DKJ ones handed in as -DkjCardsHtml with their
        -Style and any warning about reading them as -NoticeHtml (Maikel, October 30, 2026). A group's Key, it is
        /consumers/<Key>: a three-crumb trail, that group's summary line and its repo cards.

        The server serves the DKJ group its own page instead (Format-DkjReposPageHtml, Maikel, October 28, 2026):
        a card per DKJ repo, each opening that repo's page. -Group 'dkj' still renders here, as any group does.
        The frame -- head, banner, header, trail, h1 and the closing lines -- is Format-ConsumerPageStart and
        Format-ConsumerPageEnd, which the DKJ pages share.

        A group's page is its summary line and a card per repo, each opening that repo's own page (#4113): the DKJ
        group's form, so on a phone the house rule draws a group as one card of compact rows, where its table and its
        report of every repo ran past the screen. A repo's card is Format-ConsumerRepoCardLinkHtml, its page
        Format-ConsumerRepoPageHtml.
    #>
    param(
        [AllowEmptyCollection()][Parameter(Mandatory = $true)][object[]]$Consumers,
        [Parameter(Mandatory = $true)][hashtable]$Meta,
        [ValidateSet('', 'dkj', 'bwj', 'other')][AllowEmptyString()][string]$Group = '',
        [AllowEmptyString()][string]$DkjCardsHtml = '',
        [AllowEmptyString()][string]$Style = '',
        [AllowEmptyString()][string]$NoticeHtml = ''
    )
    $groupDef = if ($Group) { @(Get-DashboardOwnerGroups | Where-Object { $_.Key -eq $Group })[0] } else { $null }
    $pageName = if ($groupDef) { $groupDef.Title } else { 'Consumers' }
    $e = { param($v) ConvertTo-DashboardText $v }
    $everyone = @($Consumers | Where-Object { $_ })
    $all = if ($groupDef) { @($everyone | Where-Object { (Get-ConsumerOwnerGroup ([string]$_.Repo)) -eq $Group }) } else { $everyone }

    $sb = New-Object System.Text.StringBuilder
    $trail = if ($groupDef) { @(@{ Href = '/consumers'; Label = 'Consumers' }) } else { @() }
    [void]$sb.Append((Format-ConsumerPageStart -PageName $pageName -Trail $trail -Style $Style))
    if ($NoticeHtml) { [void]$sb.AppendLine($NoticeHtml) }

    # The warning that the signals could not be read.
    if ($Meta.CheckFailed) {
        [void]$sb.AppendLine('<p class="msg--warn" role="alert">check-consumers.ps1 could not be run: ' + (& $e $Meta.CheckFailed) + '. The register is shown without its signals.</p>')
    }

    # /consumers: a section per owner group headed by an h2 naming the group, and under
    # it that group's repo cards one level up from that page, each an h3 (Maikel, October 30, 2026). The DKJ cards
    # are the DKJ page's own (-DkjCardsHtml, Format-DkjRepoCardsHtml) in its four-to-a-row grid; without them, and
    # for BWJ and Other, a card per registered repo, opening its details on the group's page. An empty group keeps
    # its section and says so.
    if (-not $groupDef) {
        $rank = @{ bad = 0; warn = 1; skip = 2; good = 3 }
        foreach ($g in @(Get-DashboardOwnerGroups)) {
            $members = @($all | Where-Object { (Get-ConsumerOwnerGroup ([string]$_.Repo)) -eq $g.Key } | Sort-Object @{ Expression = { $rank[[string]$_.Status] } }, @{ Expression = { [string]$_.Repo } })
            $dkjCards = $g.Key -eq 'dkj' -and $DkjCardsHtml
            [void]$sb.AppendLine('<div class="' + $(if ($dkjCards) { 'card-grid dr-repos' } else { 'grid-3' }) + '" id="group-' + $g.Key + '">')
            # The h2 alone, with no sub line and no button under it (Maikel, October 30, 2026).
            [void]$sb.AppendLine('<div class="grid__head"><h2>' + $g.Label + '</h2></div>')
            if ($dkjCards) {
                [void]$sb.Append($DkjCardsHtml)
            } elseif (-not $members.Count) {
                [void]$sb.AppendLine('<p class="note grid__full">No repo ' + $g.Owner + ' is registered under <code>consumers/</code>.</p>')
            } else {
                foreach ($c in $members) { [void]$sb.AppendLine((Format-ConsumerRepoCardLinkHtml -Consumer $c -Members $members -Heading 3)) }
            }
            [void]$sb.AppendLine('</div>')
        }
    } else {
        # A group's page: worst first, then by name.
        $rank = @{ bad = 0; warn = 1; skip = 2; good = 3 }
        $members = @($all | Sort-Object @{ Expression = { $rank[[string]$_.Status] } }, @{ Expression = { [string]$_.Repo } })
        $g = $groupDef

        # The group's summary line, then a card per repo opening its own page, an h2 each under the page's h1 (#4113).
        # No table and no report of every repo: each repo's report is its own page.
        if (-not $members.Count) {
            [void]$sb.AppendLine('<p class="note">No repo ' + $g.Owner + ' is registered under <code>consumers/</code>.</p>')
        } else {
            [void]$sb.AppendLine('<p class="note cd-group-summary">' + (Format-DashboardGroupSummary $members) + '</p>')
            [void]$sb.AppendLine('<div class="card-grid" id="group-' + $g.Key + '">')
            foreach ($c in $members) { [void]$sb.AppendLine((Format-ConsumerRepoCardLinkHtml -Consumer $c -Members $members -Heading 2)) }
            [void]$sb.AppendLine('</div>')
        }
    }

    # Where the data comes from, with the way to read it again: the refresh comes back to this same page.
    $secs = if ($null -ne $Meta.Seconds) { ' in ' + ([double]$Meta.Seconds).ToString('0.0', [Globalization.CultureInfo]::InvariantCulture) + 's' } else { '' }
    $back = if ($groupDef) { 'consumers/' + $Group } else { 'consumers' }
    [void]$sb.Append((Format-ConsumerPageEnd -FooterHtml ('Read from <code>check-consumers.ps1</code>, checked ' + (& $e $Meta.GeneratedAt) + $secs + ' (<a class="cd-link" href="/refresh?page=' + $back + '">re-run the check</a>). Served on 127.0.0.1 only, by <code>scripts/dashboard/serve-consumer-dashboard.ps1</code>.')))
    return $sb.ToString()
}
