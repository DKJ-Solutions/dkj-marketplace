<#
.SYNOPSIS
    Shared helper for the verbatim-shared blocks in the agent defs (build + lint).
.DESCRIPTION
    Some bullets under **Boundaries** are word-for-word identical across many agent defs (e.g. the
    inbound rule: 19/19). To maintain them in ONE place instead of in every agent def, they live as
    the canonical source in plugins/dkj-specialists/specialist-shared/<name>.md and appear
    in an agent def between sentinel comments:

        <!-- BEGIN shared:inbound-behaviour -- GENERATED, do not edit here -->
        - **You do not modify the shared core locally.** ...(canonical content)...
        <!-- END shared:inbound-behaviour -->

    The content really lives in the agent def (always-loaded, self-contained), but is filled in
    from the source by build-agent-defs.ps1 and checked against the source by
    check-plugin-integrity.ps1. A hand-edit inside the sentinels is thus caught as drift.

    THE BEGIN LINE IS OWNED BY THIS FILE TOO, and until August 14, 2026 it was not: Expand-AgentDefShared
    replaced the content between the sentinels and copied the BEGIN line through unchanged, so its wording
    sat hand-maintained in 178 places with nothing holding it. It read
    'GENERATED, edit specialist-shared/<name>.md' -- a relative path that resolves in THIS repo and nowhere
    else, because plugins/dkj-specialists/specialist-shared/ sits outside every plugin root and therefore does not travel in
    the package. Inbound #669 C2 reported that as a dead pointer, which understates it: three lines below it,
    in the same agent def, the inbound-behaviour block says *"You do not modify the shared core locally"*
    and names the issue route. The pointer instructed a consumer to do what the paragraph it introduces
    forbids.

    IT IS REMOVED RATHER THAN REPOINTED, and #669's own two proposals were both weighed and declined.
    Shipping specialist-shared/ in the package hands a consumer a file they may open but which is not the
    source -- exactly the confusion the inbound route exists to remove. Repointing it at this repo would
    add 178 references to a repo the reader cannot write to, straight against C4 on the same report.
    (That reason read "a personal repo" until 2026-09-02, when the repo was transferred from DaveKJohn
    into the DKJ-Solutions org. The account type was never what made the pointer wrong, and the other
    two reasons each carry the decision on their own.)
    And for the one reader who CAN act on it -- a maintainer of this repo -- the pointer
    is redundant: 'shared:<name>' maps to plugins/dkj-specialists/specialist-shared/<name>.md by construction, which is what
    Get-SharedBlockText does one function up. Measured: dropping it takes those 178 lines from 17,332 to
    13,027 bytes.

    Owning the line is what makes the wording single-source: the builder rewrites a drifted sentinel and
    the lint reports it, because both compare the whole file against this function's output. No new check.

    Pure ASCII (repo convention for .ps1). This lib changes nothing; it only supplies the expansion.
#>

Set-StrictMode -Version Latest

function Get-AgentSharedDir {
    param([string]$RepoRoot)
    return (Join-Path $RepoRoot 'plugins\dkj-specialists\specialist-shared')
}

function Get-ToolRequiredSharedBlocks {
    <#
        Which shared block a TOOL obliges an agent def to carry -- @{ '<tool>' = '<block name>' }.

        WHY THIS EXISTS (issue #1665, September 8, 2026). Every other shared block is placed by craft, and
        a craft circle is a judgement nothing can check. This one is placed by CAPABILITY: the
        working-copy-boundary block goes to every agent def whose 'tools:' line names Bash, because that is
        what makes the failure reachable -- a dispatched subagent running 'git stash' plus
        'git checkout HEAD -- <path>' and discarding the orchestrating session's uncommitted work.

        AND A CAPABILITY CIRCLE IS THE ONE KIND A CHECK CAN KEEP. The gate on the blocks (check 7) compares
        the inside of a sentinel pair against its source; it has never had an opinion about a pair that is
        ABSENT, which is right for a craft block and wrong here. So the circle held only as long as somebody
        remembered: an agent def gaining Bash later -- a new specialist, or one line edited on an existing
        one -- would sit silently outside it, with every gate green. That is the same
        enforced-by-memory failure #1665 itself was, which is why it is a table read by a check rather than
        a sentence in a README.

        Reported by the red-team pass on #1665's own branch, before the block had shipped: prose plus a
        gate on the prose is not the same thing as a gate on the circle.

        The personas are deliberately unaffected and need no exclusion: a persona carries no 'tools:' line
        at all, so it can never name a tool here. That is also why the table is keyed on the tool rather
        than on a list of files -- a file list would be the memory this replaces.
    #>
    return @{
        'Bash' = 'working-copy-boundary'
    }
}

function Get-AgentDefTools {
    <#
        The tools an agent def's frontmatter names, as a string array, or an EMPTY array when it has no
        'tools:' line -- which is the normal state of a persona.

        Read from the frontmatter's single-line 'tools:' form, which is what every agent def in this tree
        uses ('tools: Read, Grep, Glob, Bash, Skill'). A YAML block sequence would need a real parser;
        nothing here writes one, and Get-ToolRequiredSharedBlocks' caller reports what it could not read
        rather than assuming a miss, so an unrecognised shape can never quietly satisfy the requirement.

        Anchored to the FIRST frontmatter block: an agent def's body may quote a 'tools:' line while
        discussing another specialist, and a body match would then answer for the wrong file.
    #>
    param([Parameter(Mandatory = $true)][AllowEmptyString()][string]$Content)

    $normalized = $Content -replace "`r`n", "`n"
    # (?s) is load-bearing: without it '.' does not span newlines, the frontmatter block never matches,
    # and every agent def reads as tool-less -- which the caller's coverage line reported as 'checked 0',
    # a silent pass. Caught before this shipped only because that figure is printed.
    if ($normalized -notmatch '(?s)\A---\n(.*?)\n---(\n|\z)') { return @() }
    $frontmatter = $Matches[1]
    foreach ($line in ($frontmatter -split "`n")) {
        if ($line -match '^tools:\s*(.+)$') {
            return @($Matches[1] -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        }
    }
    return @()
}

function Get-AgentDefDisallowedTools {
    <#
        The tools an agent def's frontmatter REMOVES from what it inherits, as a string array, or an
        EMPTY array when it has no 'disallowedTools:' line.

        WHY THIS EXISTS (issue #4277). A subagent def with a 'tools:' allowlist gets exactly those tools;
        one WITHOUT it inherits every built-in and MCP tool, minus whatever 'disallowedTools:' names. The
        lifehub defs moved from an allowlist to 'disallowedTools:' so that they reach MCP tools (the
        Notion connector), and Get-AgentDefTools then returns an empty array for them -- which would read
        as "holds no tool" and silently drop them out of the Bash -> working-copy-boundary obligation.
        The caller (check 36) therefore treats a tools-less SUBAGENT def as holding every tool that
        this function does not name.

        Same frontmatter-anchored, single-line parsing as Get-AgentDefTools, and for the same reason: a
        body that quotes a 'disallowedTools:' line must not answer for the file.
    #>
    param([Parameter(Mandatory = $true)][AllowEmptyString()][string]$Content)

    $normalized = $Content -replace "`r`n", "`n"
    if ($normalized -notmatch '(?s)\A---\n(.*?)\n---(\n|\z)') { return @() }
    $frontmatter = $Matches[1]
    foreach ($line in ($frontmatter -split "`n")) {
        if ($line -match '^disallowedTools:\s*(.+)$') {
            return @($Matches[1] -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        }
    }
    return @()
}

function Test-AgentDefHoldsTool {
    <#
        Whether a SUBAGENT def holds $Tool: named in its 'tools:' allowlist, or -- with no 'tools:' line --
        inherited, i.e. not named in 'disallowedTools:' (issue #4277). Only call it for subagent defs:
        a persona carries no tools line either, and is not a subagent, so it never inherits anything.
    #>
    param([Parameter(Mandatory = $true)][AllowEmptyString()][string]$Content, [Parameter(Mandatory = $true)][string]$Tool)

    $declared = @(Get-AgentDefTools -Content $Content)
    if ($declared.Count -gt 0) { return ($declared -contains $Tool) }
    return (@(Get-AgentDefDisallowedTools -Content $Content) -notcontains $Tool)
}

function Format-SharedBeginSentinel {
    <#
        The one canonical BEGIN sentinel, so its wording has a single source instead of 178 hand-typed
        copies. $Indent is carried through rather than normalized away: no sentinel in this tree is
        indented today, but a shared block nested in a list would be, and silently unindenting it would
        change the markdown around content this function is not allowed to touch.
    #>
    param([string]$Name, [string]$Indent = '')
    return "$Indent<!-- BEGIN shared:$Name -- GENERATED, do not edit here -->"
}

function Get-SharedBlockText {
    # Canonical content of a shared block (LF, without trailing newline), or $null if the source is missing.
    param([string]$SharedDir, [string]$Name)
    $p = Join-Path $SharedDir "$Name.md"
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { return $null }
    $t = ([System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8)) -replace "`r`n", "`n"
    return $t.TrimEnd("`n")
}

function Expand-AgentDefShared {
    # Fills in every <!-- BEGIN shared:NAME --> ... <!-- END shared:NAME --> region with the canonical
    # source and returns the expected (expanded) content as a string (LF). A BEGIN without an END or
    # an unknown block (missing source) is reported as a problem and the region is left unchanged.
    param(
        [string]$Content,
        [string]$SharedDir,
        [System.Collections.Generic.List[string]]$Problems
    )
    $lines = ($Content -replace "`r`n", "`n") -split "`n"
    $out = New-Object System.Collections.Generic.List[string]
    $i = 0
    while ($i -lt $lines.Count) {
        $line = $lines[$i]
        $m = [regex]::Match($line, '^(?<indent>\s*)<!-- BEGIN shared:(?<name>[A-Za-z0-9-]+)\b')
        if (-not $m.Success) { $out.Add($line); $i++; continue }
        $name = $m.Groups['name'].Value
        $endPat = '^\s*<!-- END shared:' + [regex]::Escape($name) + '\s*-->'
        $j = $i + 1
        while ($j -lt $lines.Count -and $lines[$j] -notmatch $endPat) { $j++ }
        if ($j -ge $lines.Count) {
            if ($null -ne $Problems) { [void]$Problems.Add("BEGIN shared:$name without a matching END sentinel") }
            for ($k = $i; $k -lt $lines.Count; $k++) { $out.Add($lines[$k]) }
            return ($out -join "`n")
        }
        $block = Get-SharedBlockText -SharedDir $SharedDir -Name $name
        if ($null -eq $block) {
            if ($null -ne $Problems) { [void]$Problems.Add("unknown shared block '$name' (source specialist-shared/$name.md missing)") }
            for ($k = $i; $k -le $j; $k++) { $out.Add($lines[$k]) }
            $i = $j + 1
            continue
        }
        # THE BEGIN SENTINEL IS REWRITTEN, not copied through. That is what gives its wording one source:
        # both the builder and the lint compare the whole file against this output, so a drifted sentinel
        # is rebuilt by the one and reported by the other, with no check of its own. Only on the success
        # path -- the two failure branches above deliberately leave their region exactly as they found it.
        $out.Add((Format-SharedBeginSentinel -Name $name -Indent $m.Groups['indent'].Value))
        foreach ($bl in ($block -split "`n")) { $out.Add($bl) }
        $out.Add($lines[$j])                                  # END sentinel unchanged
        $i = $j + 1
    }
    return ($out -join "`n")
}
