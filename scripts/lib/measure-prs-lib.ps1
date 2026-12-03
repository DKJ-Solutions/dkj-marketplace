<#
.SYNOPSIS
    The pure half of measure-prs.ps1 (issue #4792): split one merged pull request's life, from open to
    merge, into phases, and total those phases over many pull requests.

.DESCRIPTION
    WHY IT EXISTS. The Stopwatch splits a ship-pr call into its steps, but only inside a session. A pull
    request that the merge-on-green sweep finishes after its session ended is invisible to it, and a
    scratch measurement over 20 merged PRs (#4791) found that waiting for that sweep cost as much as CI
    itself. This lib turns GitHub's own timestamps into the same kind of split, so the whole path is timed
    and not only the half a session sees.

    IT IS A LIB FOR THE SAME REASON measure-skill-lib IS: everything around these functions is a gh
    round-trip a suite cannot run, so the decisions are the half that CAN be pinned
    (scripts/tests/measure-prs.tests.ps1).

    THE TIMELINE IS WALKED IN ORDER AND EVERY MINUTE GOES TO EXACTLY ONE PHASE. A pull request is a line
    from Created to Merged. Each CI round on one of its heads is a segment from the push (the run's
    created_at) to the run's completion; rounds are sorted by push and clamped so they never overlap, and
    what lies between them is a gap. So the phases always sum to the total, which the prototype behind
    #4791 did not manage (it measured the first round from the commit date and double-counted).

    The phases:
      CI           a CI round on a head the author pushed (the first round, and a fix pushed after a red one)
      ForwardLap   a CI round on a head that merged the trunk in -- ship-pr step 3b's forward lap
      WaitInLine   the gap before a forward lap: green, but waiting for its turn after another PR merged
      GreenToMerge after the last completed round, until the merge (the sweep, its settle window, a person)
      Other        every other gap: open before the first push, work between a red round and the fix

    Pure ASCII (repo convention for .ps1).
#>

# The order the phases are reported in, which is also the order a pull request normally meets them.
$script:PrStopwatchPhases = @('CI', 'ForwardLap', 'WaitInLine', 'GreenToMerge', 'Other')

function Get-PrStopwatchPhaseNames {
    <# The phase names, in report order. #>
    return $script:PrStopwatchPhases
}

function Test-PrTrunkMergeMessage {
    <#
    .SYNOPSIS
        Whether a commit message is a merge of the trunk into the branch -- the commit a forward lap pushes.

    .DESCRIPTION
        ship-pr's forward lap is a plain `git merge` of the trunk, so git writes the message itself:
        "Merge branch 'main' into <branch>", or "Merge remote-tracking branch 'origin/main' into <branch>"
        when the trunk was merged from its remote ref. Only the FIRST line is read. Any other merge -- of
        a sibling branch, say -- is not a lap and stays an ordinary CI round.
    #>
    param(
        [AllowEmptyString()][string]$Message,
        [string]$Trunk = 'main'
    )
    if (-not $Message) { return $false }
    $first = ($Message -split "`r?`n")[0]
    $t = [regex]::Escape($Trunk)
    return [bool]($first -match "^Merge (remote-tracking )?branch '(origin/)?$t'")
}

function ConvertTo-PrStopwatchTime {
    <# An ISO-8601 timestamp (GitHub's) as a UTC DateTime, or $null for an empty value. #>
    param($Value)
    if ($null -eq $Value -or "$Value" -eq '') { return $null }
    if ($Value -is [datetime]) { return $Value.ToUniversalTime() }
    return ([datetimeoffset]::Parse("$Value", [Globalization.CultureInfo]::InvariantCulture)).UtcDateTime
}

function Get-PrStopwatchTimeline {
    <#
    .SYNOPSIS
        Split one merged pull request into phases.

    .PARAMETER Created
        When the pull request was opened.

    .PARAMETER Merged
        When it was merged.

    .PARAMETER Rounds
        Its CI rounds: objects with Pushed (the run's created_at), Done (its completion), IsLap (the head
        merged the trunk in) and, optionally, Conclusion and Sha. Rounds without a Done are ignored -- a
        cancelled or still-running round certifies nothing.

    .OUTPUTS
        A pscustomobject with Total, a minutes figure per phase, Rounds (how many counted), Laps, and
        Segments (the ordered timeline: Phase, Start, End, Minutes), for a page that draws the bar.
    #>
    param(
        [Parameter(Mandatory)]$Created,
        [Parameter(Mandatory)]$Merged,
        [object[]]$Rounds = @()
    )
    $start = ConvertTo-PrStopwatchTime $Created
    $end = ConvertTo-PrStopwatchTime $Merged
    if (-not $start -or -not $end -or $end -lt $start) { throw 'Get-PrStopwatchTimeline: Created and Merged must be timestamps with Merged not before Created.' }

    $usable = @($Rounds | Where-Object { $_ -and $_.Pushed -and $_.Done } | ForEach-Object {
            [pscustomobject]@{
                Pushed = ConvertTo-PrStopwatchTime $_.Pushed
                Done   = ConvertTo-PrStopwatchTime $_.Done
                IsLap  = [bool]$_.IsLap
                Red    = ("$($_.Conclusion)" -eq 'failure')
            }
        } | Where-Object { $_.Done -gt $start -and $_.Pushed -lt $end } | Sort-Object Pushed)

    $segments = New-Object System.Collections.Generic.List[object]
    $add = {
        param($phase, $from, $to)
        if ($to -gt $from) {
            $segments.Add([pscustomobject]@{ Phase = $phase; Start = $from; End = $to; Minutes = ($to - $from).TotalMinutes })
        }
    }

    # A TRUNK MERGE IS A LAP ONLY AFTER A GREEN ROUND. Merged in before the first push, or after a red round
    # to settle a conflict, it is the author's own work and its round is CI; only a head that was already
    # green and had to merge the trunk again is step 3b's forward lap, and only the gap before THAT is a wait
    # in line.
    $cursor = $start
    $prev = $null
    $lapCount = 0
    foreach ($r in $usable) {
        $isLap = $r.IsLap -and $prev -and -not $prev.Red
        $roundStart = if ($r.Pushed -gt $cursor) { $r.Pushed } else { $cursor }
        $roundEnd = if ($r.Done -lt $end) { $r.Done } else { $end }
        if ($roundEnd -le $cursor) { continue }   # wholly inside an earlier round: nothing new
        & $add $(if ($isLap) { 'WaitInLine' } else { 'Other' }) $cursor $roundStart
        & $add $(if ($isLap) { 'ForwardLap' } else { 'CI' }) $roundStart $roundEnd
        if ($isLap) { $lapCount++ }
        $cursor = $roundEnd
        $prev = $r
    }
    & $add $(if ($usable.Count) { 'GreenToMerge' } else { 'Other' }) $cursor $end

    $out = [ordered]@{ Total = ($end - $start).TotalMinutes }
    foreach ($p in $script:PrStopwatchPhases) {
        $out[$p] = [double](($segments | Where-Object { $_.Phase -eq $p } | Measure-Object -Property Minutes -Sum).Sum)
    }
    $out.Rounds = $usable.Count
    $out.Laps = $lapCount
    $out.Segments = $segments.ToArray()
    return [pscustomobject]$out
}

function Get-PrStopwatchTotals {
    <#
    .SYNOPSIS
        Total the phases over many timelines: minutes per phase and its share of the whole.
    #>
    param([object[]]$Timelines = @())
    $all = [double](($Timelines | Measure-Object -Property Total -Sum).Sum)
    foreach ($p in $script:PrStopwatchPhases) {
        $sum = [double](($Timelines | Measure-Object -Property $p -Sum).Sum)
        [pscustomobject]@{
            Phase   = $p
            Minutes = $sum
            Share   = $(if ($all -gt 0) { $sum / $all } else { 0 })
        }
    }
}
