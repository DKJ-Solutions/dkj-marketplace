<#
.SYNOPSIS
    The quality ratchet: a consumer's own counted check, held to a committed per-file baseline that may
    only go down (issue #5115).

.DESCRIPTION
    Dot-source this file:

        . (Join-Path $PSScriptRoot '..\lib\quality-ratchet-lib.ps1')

    WHAT IT IS FOR. The always-on budget (#2037) ratchets one thing this workflow measures about itself.
    Nothing ratcheted a consumer's PRODUCT: a pass/fail check such as theme-check lets warnings pile up
    under a green gate, because a warning is not an error and nothing remembers last week's count. A
    ratchet remembers it. The repo commits how many findings each file has today, and from then on a file
    may hold fewer and never more -- so debt that already exists is allowed to shrink at its own pace, and
    new debt is refused at the PR that writes it.

    THE SEAM. A consumer answers the optional Get-QualityRatchets in scripts/repo-config.ps1 with one
    hashtable per check:

        function Get-QualityRatchets {
            return @(
                @{ Name = 'theme-check'; Command = 'node scripts/count-theme-check.js'; Baseline = '.dkj/quality/theme-check.json' }
            )
        }

      - Name     : a short label, letters, digits, '.', '_' and '-' only. It names the check in the output.
      - Command  : a PowerShell command line, run in a child powershell from the repo root. It prints ONE
                   LINE PER FILE, '<path><TAB><count>' -- a repo-relative path, a tab, a whole number --
                   and nothing else on stdout (stderr is discarded). A file with no findings may be left
                   out.
      - Baseline : the repo-relative path of the committed baseline file this check is held to.
      - ExitCodes: optional, the exit codes that mean "measured". Default @(0). Any other exit is an
                   unmeasured run and fails, counts or no counts -- because a counter that died after
                   printing three of forty files would otherwise read the other thirty-seven as falls,
                   and a -Record after it would write them down as zero (code review, #5115). A tool
                   that exits 1 BECAUSE it found something says so: ExitCodes = @(0, 1).

    THE BASELINE FILE is JSON, written by this lib and nobody else:

        { "schema": 1, "check": "theme-check", "files": { "sections/header.liquid": 4, ... } }

    Keys are sorted ordinally and a file at zero is dropped, so the diff of a lowered baseline shows
    exactly the files that improved, and nothing else moves. A baseline written by -Raise also carries
    "raised": "<the reason>", between "check" and "files"; a lower-only record keeps that line as it is.

    A RAISED CEILING NEEDS A NEW REASON (issue #5125). A rise of the COUNTS is caught against the
    baseline, but the baseline itself is a file on the same branch: a PR that edits it upward by hand
    passed every gate, and nothing recorded why. So the gate also holds each baseline against its own
    version at the branch's merge-base with the trunk (Get-RatchetCeilingVerdict). A ceiling that rose
    there -- a higher count, or a file the trunk's baseline does not name -- passes only when the branch's
    "raised" differs from the trunk's, which -Raise -Reason writes and a quiet hand edit does not. The
    reason is not proof of a good reason; it makes the loosening a line in the diff a reviewer can argue
    with, which is what a raise owes. A baseline the trunk does not have yet is an adoption, not a raise.

    A MOVED BASELINE IS NOT AN ADOPTION (issue #5129). The trunk's version is read at the branch's own
    Baseline path, so a PR that moved the path in Get-QualityRatchets and wrote a raised baseline there
    found nothing on the trunk and read as an adoption. So the gate also finds the trunk's baselines by
    CONTENT (any file that parses as one; the gate script does the reading, and Find-RatchetTrunkCounterpart
    only judges). A trunk baseline with this check's name is where it moved from, wherever it stands, and
    every such file is a comparison: a decoy ratchet declared on the old path changes nothing. The gate
    also sets aside the ORPHANS, the trunk baselines whose check name no ratchet on the branch carries
    any more. Where no file carries this check's name, an orphan may be a move under a renamed check,
    which the tree cannot tell from a new check beside a dropped one, so the new baseline then needs a "raised" reason none of the orphans carries (Get-RatchetUnclaimedVerdict). Only
    with no orphan at all is it an adoption. The trunk's repo-config.ps1 is never run to find the old
    path: reading data is enough, and running the trunk's code inside the gate adds risk without telling
    us anything the data cannot.

    A DROPPED RATCHET NEEDS A REASON (issue #5131). The gate judges only the ratchets the branch declares,
    so a PR that removed an entry from Get-QualityRatchets dropped the check and the trunk's baseline for it
    was simply no longer read -- no raised ceiling, no moved path, nothing in the diff saying why; removing
    the LAST entry made the script print [SKIP]. So the baseline of a dropped ratchet is not deleted: it is
    rewritten as a TOMBSTONE, the trunk's file with "dropped": "<the reason>" between "check"/"raised" and
    "files", which `check-quality-ratchet.ps1 -Drop -Reason '<why>'` writes. The gate holds every ORPHAN (a
    trunk baseline no ratchet on the branch carries by check name, Get-RatchetOrphans) to that bar
    (Get-RatchetDroppedVerdict): the trunk's copy already a tombstone is 'retired' (an accepted drop, kept
    or deleted on the branch alike); a branch file at the orphan's path with the same check name and a
    "dropped" reason the trunk's copy does not carry is 'dropped' (passes, the reason printed); anything
    else is 'unrecorded' and fails. The reason is not proof of a good reason; it makes the loss of the check
    a line in the diff a reviewer can argue with, the bar a raise meets. A tombstone is never a live
    baseline: a declared ratchet whose own file carries "dropped" is an error until it is recorded again.
    One git grep per run reads the trunk's baselines for this, also where no ratchet is declared.

    THE RULES, and which direction each protects:
      - A file above its baseline (or a file absent from it, with any count) is a RISE, and a rise fails.
      - A file below its baseline is a FALL. It passes and the report invites lowering the baseline, so the
        improvement is locked in rather than silently re-spendable by the next branch.
      - A command that exited outside ExitCodes has not measured anything. That is an error, never
        "everything fell to zero": an unmeasured file must not count as a clean one.
      - A line that does not parse is an error too, naming the line, because a ratchet that skips what it
        cannot read is a ratchet that lets that part grow. An absolute path is such a line: it would key
        the baseline to one machine's checkout.
      - Paths compare CASE-SENSITIVELY (ordinal), as git and a Linux CI runner see them; PowerShell's
        default hashtable would fold 'A.liquid' and 'a.liquid' into one key.

    No Set-StrictMode here: dot-sourcing would change the strict mode of the calling script.
    Pure ASCII (repo convention for .ps1).
#>

$script:QualityRatchetSchema = 1

function New-RatchetCountTable {
    # A case-sensitive path -> count table; see "Paths compare CASE-SENSITIVELY" above.
    return (New-Object System.Collections.Hashtable ([System.StringComparer]::Ordinal))
}

function Get-QualityRatchetSpecs {
    <#
        The repo's ratchets, read from the optional Get-QualityRatchets seam (scripts/repo-config.ps1,
        which the CALLER has dot-sourced). Returns a pscustomobject:
          - Specs  : the valid entries, each @{ Name; Command; Baseline }
          - Errors : one sentence per entry that could not be used
        An unanswered seam returns no specs and no errors: a repo that declared no ratchet has none.
    #>
    $specs  = New-Object System.Collections.Generic.List[object]
    $errors = New-Object System.Collections.Generic.List[string]
    if (-not (Get-Command -Name 'Get-QualityRatchets' -CommandType Function -ErrorAction SilentlyContinue)) {
        return [pscustomobject]@{ Specs = @(); Errors = @() }
    }
    $raw = @()
    try { $raw = @(Get-QualityRatchets) } catch {
        $errors.Add("Get-QualityRatchets threw: $($_.Exception.Message)")
        return [pscustomobject]@{ Specs = @(); Errors = $errors.ToArray() }
    }
    $seen = @{}
    $seenBaseline = @{}
    $i = 0
    foreach ($entry in $raw) {
        $i++
        if ($null -eq $entry) { continue }
        $get = {
            param($key)
            if ($entry -is [System.Collections.IDictionary]) { return [string]$entry[$key] }
            $p = $entry.PSObject.Properties[$key]
            if ($p) { return [string]$p.Value }
            return ''
        }
        $name     = (& $get 'Name').Trim()
        $command  = (& $get 'Command').Trim()
        $baseline = (& $get 'Baseline').Trim()
        if (-not $name -or $name -notmatch '^[A-Za-z0-9._-]+$') {
            $errors.Add("entry $i has no usable Name (letters, digits, '.', '_' and '-' only)")
            continue
        }
        if ($seen.ContainsKey($name)) { $errors.Add("'$name' is declared twice"); continue }
        $seen[$name] = $true
        if (-not $command) { $errors.Add("'$name' has no Command"); continue }
        if (-not $baseline) { $errors.Add("'$name' has no Baseline path"); continue }
        if ([System.IO.Path]::IsPathRooted($baseline) -or ($baseline -split '[\\/]') -contains '..') {
            $errors.Add("'$name' names a Baseline outside the repo; it must be a repo-relative path")
            continue
        }
        $baseline = $baseline -replace '\\', '/'
        if ($seenBaseline.ContainsKey($baseline)) {
            $errors.Add("'$name' shares its Baseline with '$($seenBaseline[$baseline])'; each check needs its own file")
            continue
        }
        $seenBaseline[$baseline] = $name
        $exitCodes = @(0)
        $rawCodes = $null
        if ($entry -is [System.Collections.IDictionary]) { $rawCodes = $entry['ExitCodes'] }
        elseif ($entry.PSObject.Properties['ExitCodes']) { $rawCodes = $entry.ExitCodes }
        if ($null -ne $rawCodes) {
            $exitCodes = @()
            $codesOk = $true
            foreach ($c in @($rawCodes)) {
                $n = 0
                if ([int]::TryParse([string]$c, [ref]$n)) { $exitCodes += $n } else { $codesOk = $false }
            }
            if (-not $codesOk -or $exitCodes.Count -eq 0) { $errors.Add("'$name' has ExitCodes that are not whole numbers"); continue }
        }
        $specs.Add([pscustomobject]@{ Name = $name; Command = $command; Baseline = $baseline; ExitCodes = $exitCodes })
    }
    return [pscustomobject]@{ Specs = $specs.ToArray(); Errors = $errors.ToArray() }
}

function ConvertFrom-RatchetOutput {
    <#
        Parse a check command's stdout into per-file counts. Returns a pscustomobject:
          - Counts : hashtable path -> int (paths with '/' separators, a leading './' dropped; a path named
                     twice is summed, so a tool reporting per finding can be fed through unchanged)
          - Bad    : the lines that did not parse, as printed
        Blank lines are skipped. A count of zero is kept out of Counts.
    #>
    param([string[]]$Lines = @())
    $counts = New-RatchetCountTable
    $bad = New-Object System.Collections.Generic.List[string]
    foreach ($line in $Lines) {
        if ($null -eq $line) { continue }
        $text = ([string]$line).TrimEnd("`r", "`n")
        if (-not $text.Trim()) { continue }
        $tab = $text.LastIndexOf("`t")
        if ($tab -le 0) { $bad.Add($text); continue }
        $path  = $text.Substring(0, $tab).Trim() -replace '\\', '/'
        $value = $text.Substring($tab + 1).Trim()
        if ($path.StartsWith('./')) { $path = $path.Substring(2) }
        $n = 0
        if (-not $path -or $path.StartsWith('/') -or $path -match '^[A-Za-z]:' -or $value -notmatch '^\d{1,9}$' -or -not [int]::TryParse($value, [ref]$n)) { $bad.Add($text); continue }
        if ($n -eq 0) { continue }
        if ($counts.ContainsKey($path)) { $counts[$path] += $n } else { $counts[$path] = $n }
    }
    return [pscustomobject]@{ Counts = $counts; Bad = $bad.ToArray() }
}

function Read-RatchetBaseline {
    <#
        Read a baseline file. Returns $null when the file does not exist, and otherwise a pscustomobject:
          - Counts     : hashtable path -> int
          - Unreadable : '' when read, or the reason it could not be (bad JSON, a newer schema, a value
                         that is not a whole number). An unreadable baseline is never overwritten by a
                         record: it is the only memory of where the repo has been.
          - Raised     : the "raised" reason a -Raise wrote, '' when there is none (#5125)
          - Dropped    : the "dropped" reason of a tombstone, '' when there is none (#5131)
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        # The check this baseline belongs to. When given, a file written for another check is unreadable.
        [string]$Check = ''
    )
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    return (ConvertFrom-RatchetBaselineText -Text ([System.IO.File]::ReadAllText($Path)) -Check $Check)
}

function ConvertFrom-RatchetBaselineText {
    <#
        Parse a baseline file's TEXT -- the working copy's, or a git ref's (#5125). Returns the shape
        Read-RatchetBaseline documents, plus Raised: the "raised" reason, '' when there is none, and Check:
        the "check" name the file was written for, '' when it names none (#5129), and Dropped: the "dropped"
        reason of a tombstone, '' when there is none (#5131).
    #>
    param(
        [AllowEmptyString()][string]$Text = '',
        [string]$Check = ''
    )
    $unreadable = { param($why) [pscustomobject]@{ Counts = (New-RatchetCountTable); Unreadable = $why; Raised = ''; Check = ''; Dropped = '' } }
    # EVERY SHAPE A BAD MERGE LEAVES IS A REASON, NEVER A THROW (code review, #5115): an empty file, a literal
    # null, a schema that is not a number, a 'files' that is an array. Under a caller's StrictMode each of
    # those threw past this function and stopped every other ratchet with it.
    try {
        # A BOM is stripped: a git ref hands the bytes back as written, where a file read drops it (#5125).
        $json = $Text.TrimStart([char]0xFEFF) | ConvertFrom-Json
    } catch {
        return (& $unreadable 'it is not valid JSON')
    }
    if ($null -eq $json -or $json -isnot [System.Management.Automation.PSCustomObject]) {
        return (& $unreadable 'it is not a JSON object')
    }
    $schema = 0
    if ($json.PSObject.Properties['schema'] -and -not [int]::TryParse([string]$json.schema, [ref]$schema)) {
        return (& $unreadable 'its schema is not a whole number')
    }
    if ($schema -ne $script:QualityRatchetSchema) {
        return (& $unreadable "it declares schema $schema, and this copy reads schema $($script:QualityRatchetSchema)")
    }
    if ($Check -and $json.PSObject.Properties['check'] -and [string]$json.check -cne $Check) {
        return (& $unreadable "it was written for the check '$([string]$json.check)'")
    }
    $raised = ''
    if ($json.PSObject.Properties['raised'] -and $null -ne $json.raised) {
        if ($json.raised -isnot [string]) { return (& $unreadable "its 'raised' is not a JSON string") }
        $raised = $json.raised.Trim()
    }
    $dropped = ''
    if ($json.PSObject.Properties['dropped'] -and $null -ne $json.dropped) {
        if ($json.dropped -isnot [string]) { return (& $unreadable "its 'dropped' is not a JSON string") }
        $dropped = $json.dropped.Trim()
    }
    $counts = New-RatchetCountTable
    if ($json.PSObject.Properties['files'] -and $null -ne $json.files) {
        if ($json.files -isnot [System.Management.Automation.PSCustomObject]) {
            return (& $unreadable "its 'files' is not a JSON object")
        }
        foreach ($p in $json.files.PSObject.Properties) {
            $n = 0
            if (-not [int]::TryParse([string]$p.Value, [ref]$n) -or $n -lt 0) {
                return (& $unreadable "the count for '$($p.Name)' is not a whole number")
            }
            if ($n -gt 0) { $counts[$p.Name] = $n }
        }
    }
    $checkName = ''
    if ($json.PSObject.Properties['check'] -and $null -ne $json.check) { $checkName = [string]$json.check }
    return [pscustomobject]@{ Counts = $counts; Unreadable = ''; Raised = $raised; Check = $checkName; Dropped = $dropped }
}

function Get-RatchetCeilingVerdict {
    <#
        Hold a baseline against the trunk's version of it (#5125; see "A RAISED CEILING NEEDS A NEW REASON"
        above). -Trunk is the trunk's parsed baseline, $null where the trunk has none; -Working is the
        branch's. Returns a pscustomobject @{ Kind; Rises; Reason }:
          - 'adopted'    the trunk has no baseline yet: creating one is how a check is adopted
          - 'held'       no ceiling rose against the trunk
          - 'raised'     a ceiling rose and the branch wrote a reason the trunk does not carry
          - 'unrecorded' a ceiling rose with no new reason -- the hand edit the gate refuses
        Rises lists the ceilings that rose ('rise' rows of Compare-RatchetCounts, trunk -> branch).
    #>
    param(
        $Trunk,
        [Parameter(Mandatory = $true)]$Working
    )
    if ($null -eq $Trunk) { return [pscustomobject]@{ Kind = 'adopted'; Rises = @(); Reason = '' } }
    $rises = @(Compare-RatchetCounts -Baseline $Trunk.Counts -Current $Working.Counts | Where-Object { $_.Kind -eq 'rise' })
    if ($rises.Count -eq 0) { return [pscustomobject]@{ Kind = 'held'; Rises = @(); Reason = '' } }
    $reason = [string]$Working.Raised
    if ($reason -and $reason -cne [string]$Trunk.Raised) {
        return [pscustomobject]@{ Kind = 'raised'; Rises = $rises; Reason = $reason }
    }
    return [pscustomobject]@{ Kind = 'unrecorded'; Rises = $rises; Reason = '' }
}

function Find-RatchetTrunkCounterpart {
    <#
        Which trunk baseline a branch's ratchet is held against when the trunk has NO file at its Baseline
        path (#5129; see "A MOVED BASELINE IS NOT AN ADOPTION" above). Pure: the caller has read the
        trunk's baselines and passes them.
          -Name       the branch's check name
          -TrunkFiles the trunk's ratchet baselines, each @{ Path; Baseline } (Baseline parsed, readable)
          -Declared   every ratchet the branch's Get-QualityRatchets declares, each @{ Name; Baseline }
        Returns a pscustomobject @{ Kind; Sources; Orphans }:
          - 'moved'     a trunk baseline carries this check's name: Sources lists every such file, and the
                        ratchet is held against each of them (Get-RatchetMovedVerdict)
          - 'unclaimed' orphans exist and none carries this name -- it may be a move under a new name too
          - 'adopted'   no orphan: nothing on the trunk this ratchet could have come from
        A SAME-NAME TRUNK FILE IS A SOURCE WHEREVER IT STANDS, even where another ratchet on the branch
        now declares its path (security review, #5129): otherwise a decoy ratchet declared on the old path
        turned the move back into an adoption.
        An ORPHAN is a trunk baseline whose check name no ratchet on the branch carries any more: its
        ratchet was renamed or dropped. Where the path is declared, it is declared by a ratchet of another
        name, which does not claim it, for the same decoy reason. A trunk file named for a declared ratchet
        is that ratchet's source instead, so moving one check and adopting another in the same PR does not
        make the new one need a reason (code review, #5129). Sources and Orphans are sorted by path.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [AllowEmptyCollection()][object[]]$TrunkFiles = @(),
        [AllowEmptyCollection()][object[]]$Declared = @()
    )
    $byPath = @{ Expression = { [string]$_.Path } }
    $files = @($TrunkFiles | Where-Object { $_ } | Sort-Object -Property $byPath -CaseSensitive)
    $orphans = @(Get-RatchetOrphans -TrunkFiles $files -Declared $Declared)
    $same = @($files | Where-Object { [string]$_.Baseline.Check -ceq $Name })
    if ($same.Count -gt 0) {
        return [pscustomobject]@{ Kind = 'moved'; Sources = $same; Orphans = $orphans }
    }
    if ($orphans.Count -gt 0) {
        return [pscustomobject]@{ Kind = 'unclaimed'; Sources = @(); Orphans = $orphans }
    }
    return [pscustomobject]@{ Kind = 'adopted'; Sources = @(); Orphans = @() }
}

function Get-RatchetOrphans {
    <#
        The trunk baselines whose check name no declared ratchet carries (#5129, #5131), sorted by path.
        Pure. -TrunkFiles each @{ Path; Baseline }; -Declared each @{ Name }.
    #>
    param(
        [AllowEmptyCollection()][object[]]$TrunkFiles = @(),
        [AllowEmptyCollection()][object[]]$Declared = @()
    )
    $names = New-Object System.Collections.Generic.HashSet[string] ([System.StringComparer]::Ordinal)
    foreach ($d in $Declared) { if ($d) { [void]$names.Add([string]$d.Name) } }
    $byPath = @{ Expression = { [string]$_.Path } }
    return @($TrunkFiles | Where-Object { $_ } | Sort-Object -Property $byPath -CaseSensitive | Where-Object { -not $names.Contains([string]$_.Baseline.Check) })
}

function Get-RatchetDroppedVerdict {
    <#
        The verdict on ONE orphaned trunk baseline (#5131; see "A DROPPED RATCHET NEEDS A REASON" above).
        Pure. -Orphan is @{ Path; Baseline } as read from the trunk; -WorkingText is the text of the file at
        the same path on the branch, $null where there is none. Returns @{ Kind; Reason }:
          - 'retired'    the trunk's copy already carries "dropped": an accepted tombstone
          - 'dropped'    the branch holds a tombstone for the same check with a reason the trunk's copy
                         (its "raised" or "dropped") does not carry
          - 'unrecorded' anything else: the ratchet is gone and nothing says why
    #>
    param(
        [Parameter(Mandatory = $true)]$Orphan,
        [AllowNull()][AllowEmptyString()][string]$WorkingText = $null
    )
    if ([string]$Orphan.Baseline.Dropped) { return [pscustomobject]@{ Kind = 'retired'; Reason = [string]$Orphan.Baseline.Dropped } }
    $none = [pscustomobject]@{ Kind = 'unrecorded'; Reason = '' }
    if ($null -eq $WorkingText) { return $none }
    $w = ConvertFrom-RatchetBaselineText -Text $WorkingText
    if ($w.Unreadable -or [string]$w.Check -cne [string]$Orphan.Baseline.Check) { return $none }
    $why = [string]$w.Dropped
    if ($why -and $why -cne [string]$Orphan.Baseline.Raised) { return [pscustomobject]@{ Kind = 'dropped'; Reason = $why } }
    return $none
}

function Get-RatchetMovedVerdict {
    <#
        Hold a moved baseline against EVERY trunk file it may have come from (#5129): the strictest answer
        wins, so a second same-name copy left on the trunk cannot pick the looser ceiling. 'unrecorded'
        from any source is the verdict; otherwise 'raised' if any source saw a rise, else 'held'.
    #>
    param(
        [Parameter(Mandatory = $true)]$Working,
        [AllowEmptyCollection()][object[]]$Sources = @()
    )
    $verdicts = @(foreach ($s in $Sources) { if ($s) { Get-RatchetCeilingVerdict -Trunk $s.Baseline -Working $Working } })
    foreach ($kind in @('unrecorded', 'raised')) {
        $hit = @($verdicts | Where-Object { $_.Kind -eq $kind })
        if ($hit.Count -gt 0) { return $hit[0] }
    }
    return [pscustomobject]@{ Kind = 'held'; Rises = @(); Reason = '' }
}

function Get-RatchetUnclaimedVerdict {
    <#
        The verdict on a baseline that is new on the branch while the trunk holds orphans with other names
        (#5129). It may be an adoption or a ratchet moved AND renamed; nothing in the tree tells the two
        apart, so it passes only with a "raised" reason none of those orphans carries -- the same bar a
        raise meets. Returns the shape Get-RatchetCeilingVerdict does: Kind 'raised' or 'unclaimed'.
    #>
    param(
        [Parameter(Mandatory = $true)]$Working,
        [AllowEmptyCollection()][object[]]$Orphans = @()
    )
    $reason = [string]$Working.Raised
    $reused = @($Orphans | Where-Object { $_ -and [string]$_.Baseline.Raised -ceq $reason })
    if ($reason -and $reused.Count -eq 0) {
        return [pscustomobject]@{ Kind = 'raised'; Rises = @(); Reason = $reason }
    }
    return [pscustomobject]@{ Kind = 'unclaimed'; Rises = @(); Reason = '' }
}

function Compare-RatchetCounts {
    <#
        Hold the current counts against the baseline. Returns one row per file whose count differs,
        sorted by path, each pscustomobject @{ Path; Baseline; Current; Kind } where Kind is
        'rise' (above its baseline, including a file the baseline does not name) or 'fall' (below it,
        including a file that reached zero). Unchanged files produce no row.
    #>
    param(
        [Parameter(Mandatory = $true)][hashtable]$Baseline,
        [Parameter(Mandatory = $true)][hashtable]$Current
    )
    $paths = New-Object System.Collections.Generic.HashSet[string] ([System.StringComparer]::Ordinal)
    foreach ($k in $Baseline.Keys) { [void]$paths.Add([string]$k) }
    foreach ($k in $Current.Keys)  { [void]$paths.Add([string]$k) }
    $sorted = New-Object System.Collections.Generic.List[string]
    foreach ($p in $paths) { $sorted.Add($p) }
    $sorted.Sort([System.StringComparer]::Ordinal)
    $rows = New-Object System.Collections.Generic.List[object]
    foreach ($p in $sorted) {
        $b = 0; if ($Baseline.ContainsKey($p)) { $b = [int]$Baseline[$p] }
        $c = 0; if ($Current.ContainsKey($p))  { $c = [int]$Current[$p] }
        if ($c -gt $b)     { $rows.Add([pscustomobject]@{ Path = $p; Baseline = $b; Current = $c; Kind = 'rise' }) }
        elseif ($c -lt $b) { $rows.Add([pscustomobject]@{ Path = $p; Baseline = $b; Current = $c; Kind = 'fall' }) }
    }
    return $rows.ToArray()
}

function Get-RatchetRecordCounts {
    <#
        The counts a record writes. Without -Raise it LOWERS ONLY: each file takes the smaller of its
        baseline and its current count, so a record can never loosen the ratchet by accident -- a file
        that rose keeps its old ceiling and keeps failing. With -Raise it takes the current counts as they
        are, which is the one deliberate loosening, and its caller demands a reason for it.
    #>
    param(
        [Parameter(Mandatory = $true)][hashtable]$Baseline,
        [Parameter(Mandatory = $true)][hashtable]$Current,
        [switch]$Raise
    )
    $out = New-RatchetCountTable
    if ($Raise) {
        foreach ($k in $Current.Keys) { $out[$k] = [int]$Current[$k] }
        return $out
    }
    foreach ($k in $Baseline.Keys) {
        $c = 0; if ($Current.ContainsKey($k)) { $c = [int]$Current[$k] }
        $n = [Math]::Min([int]$Baseline[$k], $c)
        if ($n -gt 0) { $out[$k] = $n }
    }
    return $out
}

function Format-RatchetBaseline {
    <#
        The baseline file's text: schema, check name, and the files sorted ordinally with zero dropped.
        Hand-written rather than ConvertTo-Json so the key order and the indentation are fixed, and a
        lowered baseline diffs as exactly the lines that improved. LF line endings, trailing newline.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][hashtable]$Counts,
        # The -Raise reason, written as "raised"; '' writes no such line.
        [string]$Raised = '',
        # The -Drop reason, written as "dropped" after "raised": the file is a tombstone (#5131).
        [string]$Dropped = ''
    )
    $keys = New-Object System.Collections.Generic.List[string]
    foreach ($k in $Counts.Keys) { if ([int]$Counts[$k] -gt 0) { $keys.Add([string]$k) } }
    $keys.Sort([System.StringComparer]::Ordinal)
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append("{`n")
    [void]$sb.Append("  `"schema`": $($script:QualityRatchetSchema),`n")
    [void]$sb.Append("  `"check`": $(ConvertTo-RatchetJsonString -Value $Name),`n")
    if ($Raised.Trim()) { [void]$sb.Append("  `"raised`": $(ConvertTo-RatchetJsonString -Value $Raised.Trim()),`n") }
    if ($Dropped.Trim()) { [void]$sb.Append("  `"dropped`": $(ConvertTo-RatchetJsonString -Value $Dropped.Trim()),`n") }
    if ($keys.Count -eq 0) {
        [void]$sb.Append("  `"files`": {}`n")
    } else {
        [void]$sb.Append("  `"files`": {`n")
        for ($i = 0; $i -lt $keys.Count; $i++) {
            $sep = if ($i -lt $keys.Count - 1) { ',' } else { '' }
            [void]$sb.Append("    $(ConvertTo-RatchetJsonString -Value $keys[$i]): $([int]$Counts[$keys[$i]])$sep`n")
        }
        [void]$sb.Append("  }`n")
    }
    [void]$sb.Append("}`n")
    return $sb.ToString()
}

function ConvertTo-RatchetJsonString {
    # A JSON string literal: backslash, quote and control characters escaped, everything else as is.
    param([string]$Value)
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append('"')
    foreach ($ch in $Value.ToCharArray()) {
        $code = [int]$ch
        if ($ch -eq '"')      { [void]$sb.Append('\"') }
        elseif ($ch -eq '\')  { [void]$sb.Append('\\') }
        elseif ($code -lt 32) { [void]$sb.Append(('\u{0:x4}' -f $code)) }
        else                  { [void]$sb.Append($ch) }
    }
    [void]$sb.Append('"')
    return $sb.ToString()
}
