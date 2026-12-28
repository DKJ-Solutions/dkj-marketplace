<#
.SYNOPSIS
    The batch lap (issue #4789): one CI run that certifies several armed pull requests at once, so a
    burst of PRs that go green together merges in one or two CI cycles instead of one cycle each.

.DESCRIPTION
    WHAT IT COST BEFORE. ship-pr's step 3b refuses a certificate that 'main' has outrun and forward-laps
    the branch: merge the trunk in, push, wait a full CI cycle. Every merge outruns every other armed
    pull request's certificate, so N armed PRs that went green together merged one CI cycle apart.
    Measured December 3, 2026: ten PRs opened between 10:38 and 10:59 UTC merged between 10:40 and 13:06.
    #4432 discounts a docs-only PR, and most of that batch were feat/ and fix/ branches.

    WHAT A BATCH IS. The merge-on-green sweep (scripts/ci/build-merge-batch.ps1) merges every eligible
    armed PR head, in the picker's order, onto the trunk tip as a chain of two-parent commits whose
    subjects start 'batch: ', and pushes the chain to refs/heads/merge-batch/<run>. ci.yml runs on that
    push, once. In effect a merge queue built from parts the repo already has: GitHub's own queue needs
    Enterprise Cloud on a private repo, and this workflow serves private consumers.

    WHAT IT CERTIFIES, AND HOW A MERGE PROVES IT IS COVERED. Write the chain as B_1 .. B_n, B_k being the
    trunk plus the first k members. CI tested B_n. Member k may merge without its own forward lap when:

      1. B_n's required check(s) concluded success (Get-MergeBatchCheckState);
      2. the PR's CURRENT head is the second parent of some B_k on that chain; and
      3. the tree the merge would produce -- `git merge-tree --write-tree <trunk tip> <head>` -- equals
         B_k's tree, apart from the changelog and branch documents (Test-MergeBatchFoldOnlyTreeDiff).

    The third test is what makes the certificate independent of HOW the trunk got where it is. It holds
    exactly when the trunk now carries members 1..k-1 and nothing else (folds aside): a non-member commit
    on the trunk, a member merged out of order, a member that dropped out, a member re-pushed, or a chain
    commit carrying anything but its merge all make the trees differ, and the certificate does not hold.
    No subject, ref name or commit message is trusted: the subject only delimits the walk.

    WHAT IT DOES NOT CERTIFY, NAMED. B_k for k < n was never run on its own -- only the whole batch was.
    That is the semantics of every batching merge queue, GitHub's included: the batch is green, so its
    members land in order. The LAST member's merge produces B_n's tree exactly (folds aside), which is
    also what lets the merge-commit certificate (#2303) skip the suites on that push.

    ONE RE-RUN BEFORE RED (#5449). One flaky suite used to cost every member its own lap, so
    .github/workflows/rerun-red-batch.yml re-runs a red batch's failed jobs once, and
    Get-MergeBatchCheckStateFor calls the batch pending until that second attempt has its answer.

    THE RED FALLBACK. A batch still red after that certifies nothing, and every member falls back to today's
    one-at-a-time forward lap. The builder does not batch a head that was already in a red batch until
    that head moves, so a red member cannot cost a second batch.

    WHO CAN FORGE A BATCH: only somebody with write access. merge-batch/* is outside the main ruleset, and
    a check run can be posted by a workflow holding checks: write -- both need write access, which already
    reaches the trunk through a pull request. A fork can neither arm a pull request nor push a batch.

    TWO HALVES IN ONE FILE. The functions above the IMPURE banner are pure and asserted without git; the
    ones below it read git and gh. Both are here so ship-pr.ps1, get-merge-suite-skip.ps1 and the builder
    load one definition of the certificate rather than three.
#>

$script:MergeBatchBranchPrefix = 'merge-batch/'
$script:MergeBatchSubjectPrefix = 'batch: '

function Get-MergeBatchBranchPrefix {
    <#
    .SYNOPSIS
        The branch-name prefix every batch is pushed under -- 'merge-batch/'. A handshake between the
        builder, ci.yml's push trigger and the certificate readers, so it is a constant, not a seam.
    #>
    return $script:MergeBatchBranchPrefix
}

function Get-MergeBatchSubjectPrefix {
    <#
    .SYNOPSIS
        The subject prefix of a chain commit -- 'batch: '. It only delimits the walk down the chain; the
        certificate never trusts it (see the file header).
    #>
    return $script:MergeBatchSubjectPrefix
}

function Get-MergeBatchMaxMembers {
    <#
    .SYNOPSIS
        The most pull requests one batch carries -- 8. A wider batch is one CI run for more merges, but a
        red one sends every member back to a lap, so the bound keeps the cost of one bad member finite.
    #>
    return 8
}

function Get-MergeBatchMaxAgeHours {
    <#
    .SYNOPSIS
        How old a batch branch may get before it is spent -- 6 hours. A batch is spent within a few
        sweeps; one older than this certifies nothing a fresh batch would not. The builder treats an older
        tip as not live, and scripts/ci/sweep-merge-batches.ps1 is the one place that deletes it.
    #>
    return 6
}

function Test-MergeBatchExpired {
    <#
    .SYNOPSIS
        Whether a batch tip is spent: its commit is older than the age bound. PURE.

    .DESCRIPTION
        THE ONE DEFINITION OF "SPENT", read by the builder (which skips such a tip as not live) and by the
        sweep (which deletes it). An epoch that is zero or negative -- the commit date could not be read --
        is NOT expired: a branch this cannot date is left standing rather than deleted on a guess. A tip
        exactly at the bound is not expired either; only strictly older is.
    #>
    param(
        [long]$CommitEpoch,
        [long]$NowEpoch,
        [int]$MaxAgeHours = (Get-MergeBatchMaxAgeHours)
    )

    if ($CommitEpoch -le 0) { return $false }
    return (($NowEpoch - $CommitEpoch) -gt ($MaxAgeHours * 3600))
}

function ConvertTo-MergeBatchCandidateText {
    <#
    .SYNOPSIS
        The picker's eligible pull requests as 'number:sha,number:sha', lowest number first, capped at
        Get-MergeBatchMaxMembers. Empty when fewer than two qualify. PURE.

    .DESCRIPTION
        THE PICKER'S OWN ORDER, so member 1 of a batch is the pull request the same sweep ships first.
        Only an eligible record with a 40-hex head and a plain branch name qualifies -- the two guards
        pick-merge-on-green.ps1 puts on the one pull request it hands over, applied to every member.
        AND NO MEMBER CHANGES .github/ (Sebastian #23): the batch run executes the batch tip's own ci.yml,
        so a member that edited it would decide what certifies the whole batch. Such a pull request still
        ships, one at a time, on its own PR run.
    #>
    param($Verdicts)

    $ok = @(@($Verdicts) | Where-Object {
            $_ -and $_.PSObject.Properties['Eligible'] -and $_.Eligible -and
            $_.PSObject.Properties['Number'] -and "$($_.Number)" -match '\A\d{1,7}\z' -and
            $_.PSObject.Properties['Sha'] -and "$($_.Sha)" -cmatch '\A[0-9a-f]{40}\z' -and
            $_.PSObject.Properties['Branch'] -and "$($_.Branch)" -cmatch '\A[A-Za-z0-9][A-Za-z0-9._/-]*\z' -and
            -not (Test-MergeBatchTouchesWorkflows -Record $_)
        } | Sort-Object { [int]$_.Number } | Select-Object -First (Get-MergeBatchMaxMembers))
    if ($ok.Count -lt 2) { return '' }
    return (@($ok | ForEach-Object { "$($_.Number):$($_.Sha)" }) -join ',')
}

function Test-MergeBatchTouchesWorkflows {
    <#
    .SYNOPSIS
        Whether a picker record's Files name any path under .github/. A record whose file list was not
        read counts as touching it -- fail closed, out of the batch. PURE.
    #>
    param($Record)

    if ($null -eq $Record -or -not $Record.PSObject.Properties['Files'] -or $null -eq $Record.Files) { return $true }
    foreach ($f in @($Record.Files)) {
        $path = if ($f -is [string]) { $f } elseif ($f -and $f.PSObject.Properties['path']) { "$($f.path)" } else { '' }
        if (-not $path) { return $true }
        if (($path -replace '\\', '/').TrimStart('/').StartsWith('.github/', [System.StringComparison]::OrdinalIgnoreCase)) { return $true }
    }
    return $false
}

function ConvertFrom-MergeBatchCandidateText {
    <#
    .SYNOPSIS
        The reverse of ConvertTo-MergeBatchCandidateText: records with Number and Sha. Anything that is
        not exactly that shape refuses the whole list (returns none), because the text crosses a job
        boundary as a workflow output. PURE.
    #>
    param([AllowEmptyString()][AllowNull()][string]$Text)

    $t = "$Text".Trim()
    if (-not $t) { return @() }
    if ($t -cnotmatch '\A\d{1,7}:[0-9a-f]{40}(,\d{1,7}:[0-9a-f]{40})*\z') { return @() }
    $out = @()
    foreach ($pair in ($t -split ',')) {
        $n, $s = $pair -split ':'
        $out += [pscustomobject]@{ Number = $n; Sha = $s }
    }
    if (@($out | Select-Object -ExpandProperty Number -Unique).Count -ne $out.Count) { return @() }
    if ($out.Count -gt (Get-MergeBatchMaxMembers)) { return @() }
    return $out
}

function ConvertFrom-MergeBatchChainLines {
    <#
    .SYNOPSIS
        The members of a batch, read off `git log --first-parent --format='%H %P%x09%s' <tip>` lines,
        newest first. Returns the chain in BATCH order (member 1 first): Commit, Base, Head, Pr. PURE.

    .DESCRIPTION
        The walk takes commits while each has exactly two parents and a subject starting 'batch: ', and
        stops at the first that does not -- the trunk tip the batch was built on. A chain with no member
        is empty. The subject delimits; the tree comparison is what the certificate rests on.
    #>
    param([AllowEmptyCollection()][string[]]$Lines = @())

    $chain = @()
    foreach ($line in @($Lines)) {
        $l = "$line".TrimEnd("`r", "`n")
        if (-not $l.Trim()) { continue }
        $tab = $l.IndexOf("`t")
        if ($tab -lt 0) { break }
        $ids = @($l.Substring(0, $tab).Trim() -split '\s+' | Where-Object { $_ })
        $subject = $l.Substring($tab + 1)
        if ($ids.Count -ne 3 -or -not $subject.StartsWith((Get-MergeBatchSubjectPrefix), [System.StringComparison]::Ordinal)) { break }
        if (@($ids | Where-Object { $_ -cnotmatch '\A[0-9a-f]{40}\z' }).Count -gt 0) { break }
        $pr = ''
        if ($subject -match '#(\d{1,7})') { $pr = $Matches[1] }
        $chain += [pscustomobject]@{ Commit = $ids[0]; Base = $ids[1]; Head = $ids[2]; Pr = $pr }
    }
    [array]::Reverse($chain)
    return $chain
}

function Test-MergeBatchFoldOnlyTreeDiff {
    <#
    .SYNOPSIS
        Whether two trees differ only in the changelog and in branch documents -- the two things a fold
        writes. `git diff --no-renames --name-status <treeA> <treeB>` lines in. PURE.

    .DESCRIPTION
        The batch carries every member's branch document and the changelog as it stood when the batch was
        built; the trunk folds each member as it lands, which writes the changelog and removes that
        document. So the merge the trunk is about to make and the batch commit it is checked against
        legitimately differ there, and nowhere else. The bound is the one Test-IsFoldOnlyCommit holds a
        fold commit to (#1592), read here in either direction: the changelog, or a markdown leaf directly
        inside the branch-document folder that is not one of its permanent pages. An empty diff is the
        identical tree and passes. Fails closed: a line that is not exactly status plus one path, any
        other path, or a missing seam returns $false.
    #>
    param(
        [AllowEmptyCollection()][string[]]$NameStatusLines = @(),
        [string]$ChangelogPath = '',
        [string]$EntryDirectory = '',
        [string[]]$ReservedNames = @()
    )

    $changelog = (([string]$ChangelogPath) -replace '\\', '/').Trim().Trim('/')
    $entryDir = (([string]$EntryDirectory) -replace '\\', '/').Trim().Trim('/')
    if (-not $changelog -or -not $entryDir) { return $false }
    $reserved = @($ReservedNames | Where-Object { $_ } | ForEach-Object { ([string]$_).Trim() })

    foreach ($line in @($NameStatusLines)) {
        if (-not $line -or -not ([string]$line).Trim()) { continue }
        $fields = @((([string]$line).TrimEnd("`r", "`n") -split "`t") | Where-Object { $_ -ne '' })
        if ($fields.Count -ne 2) { return $false }
        # A, M OR D ONLY: a type change (T) could turn a branch document into a symlink pointing elsewhere.
        if ($fields[0].Trim() -cnotmatch '\A[AMD]\z') { return $false }
        $path = ($fields[1] -replace '\\', '/').Trim().Trim('/')
        if (-not $path) { return $false }
        if ($path -ieq $changelog) { continue }
        if (-not $path.StartsWith("$entryDir/", [System.StringComparison]::OrdinalIgnoreCase)) { return $false }
        $leaf = $path.Substring($entryDir.Length + 1)
        if (-not $leaf -or $leaf.Contains('/') -or $leaf -notmatch '(?i)\.md$') { return $false }
        if (@($reserved | Where-Object { $_ -ieq $leaf }).Count -gt 0) { return $false }
    }
    return $true
}

function Get-MergeBatchCheckState {
    <#
    .SYNOPSIS
        'green', 'red' or 'pending' for a batch tip, from `gh api repos/<r>/commits/<sha>/check-runs`
        JSON and the repo's required check names. PURE.

    .DESCRIPTION
        Per required name, the newest check run (highest id) whose app is GitHub Actions decides -- a run naming no app counts as none: not yet
        completed is pending, completed 'success' is green, any other conclusion is red. A required name
        with no run yet is pending -- CI may not have registered. Any red makes the batch red; otherwise
        any pending makes it pending, and a required name with no run at all makes it 'absent' -- CI has not
        registered yet, or never will; Get-MergeBatchCheckStateFor turns that into pending while CI is
        still at work on the tip (#5444), and otherwise into pending or red by the tip's age. No required name, or unreadable JSON, is red: there is nothing a certificate could rest
        on, and red is the state that falls back to the lap.
    #>
    param(
        [AllowEmptyString()][AllowNull()][string]$CheckRunsJson,
        [AllowEmptyCollection()][string[]]$RequiredNames = @()
    )

    $names = @($RequiredNames | Where-Object { $_ -and "$_".Trim() } | ForEach-Object { "$_".Trim() } | Select-Object -Unique)
    if ($names.Count -eq 0) { return 'red' }
    $runs = @()
    try {
        $parsed = "$CheckRunsJson" | ConvertFrom-Json
        if ($null -eq $parsed -or -not $parsed.PSObject.Properties['check_runs']) { return 'red' }
        $runs = @($parsed.check_runs)
    } catch { return 'red' }

    $pending = $false
    $absent = $false
    foreach ($name in $names) {
        $mine = @($runs | Where-Object {
                $_ -and "$($_.name)" -ceq $name -and
                $_.PSObject.Properties['app'] -and $null -ne $_.app -and "$($_.app.slug)" -ceq 'github-actions'
            } | Sort-Object { [long]$_.id } -Descending)
        if ($mine.Count -eq 0) { $absent = $true; continue }
        $newest = $mine[0]
        if ("$($newest.status)" -ne 'completed') { $pending = $true; continue }
        if ("$($newest.conclusion)" -ne 'success') { return 'red' }
    }
    if ($pending) { return 'pending' }
    if ($absent) { return 'absent' }
    return 'green'
}

function Get-MergeBatchWakeVerdict {
    <#
    .SYNOPSIS
        Whether a sweep whose merge a batch certificate carried may wake the next sweep at once, and how.
        The same shape as Get-MergeOnGreenRedispatchVerdict (merge-on-green-lib.ps1), with no wait and the
        retry counter left at 0. PURE.

    .DESCRIPTION
        The next batch member is already certified, so the only thing between it and its merge is the next
        sweep -- which would otherwise be woken by the CI run of the fold push, a few minutes later. Waking
        at once is what turns a green batch into merges a sweep apart. The counter stays 0 so the woken
        sweep keeps its whole held-merge retry budget (#4198). The workflow file and ref are parsed by the
        held-merge verdict, so both refusals read identically.
    #>
    param([AllowEmptyString()][AllowNull()][string]$WorkflowRef)

    $parsed = Get-MergeOnGreenRedispatchVerdict -Retry '0' -WorkflowRef $WorkflowRef
    if (-not $parsed.Redispatch) { return $parsed }
    return [pscustomobject]@{
        Redispatch   = $true
        Next         = 0
        DelaySeconds = 0
        Workflow     = $parsed.Workflow
        Ref          = $parsed.Ref
        Reason       = 'a batch certificate carried this merge, so the next member is already certified (#4789)'
    }
}

# ===================================================================================================
# IMPURE: everything below reads git or gh. The caller has dot-sourced native-capture-lib.ps1.
# ===================================================================================================

function Get-MergeBatchTips {
    <#
    .SYNOPSIS
        Every batch branch on the remote: Ref and Sha, from one `git ls-remote`. Empty when there is none
        or the read failed -- no batch is the fail-closed answer.
    #>
    param([string]$Remote = 'origin')

    $read = Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @('ls-remote', $Remote, "refs/heads/$(Get-MergeBatchBranchPrefix)*")
    if ($read.ExitCode -ne 0) { return @() }
    $tips = @()
    foreach ($line in @($read.Output)) {
        $f = @("$line".Trim() -split '\s+')
        if ($f.Count -ne 2 -or $f[0] -cnotmatch '\A[0-9a-f]{40}\z') { continue }
        if (-not $f[1].StartsWith("refs/heads/$(Get-MergeBatchBranchPrefix)", [System.StringComparison]::Ordinal)) { continue }
        $tips += [pscustomobject]@{ Ref = $f[1]; Sha = $f[0] }
    }
    return $tips
}

function Get-MergeBatchTipEpoch {
    <#
    .SYNOPSIS
        The commit time (unix seconds) of one batch tip, after fetching it. 0 when the fetch or the read
        failed -- Test-MergeBatchExpired reads 0 as "cannot tell", never as expired.
    #>
    param([Parameter(Mandatory = $true)]$Tip, [string]$Remote = 'origin')

    [void](Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @('fetch', '--quiet', '--no-tags', $Remote, $Tip.Ref))
    $ct = Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @('log', '-1', '--format=%ct', $Tip.Sha)
    $epoch = 0L
    [void][long]::TryParse("$(@($ct.Output) | Select-Object -First 1)".Trim(), [ref]$epoch)
    return $epoch
}

function Invoke-PushWithToken {
    <#
    .SYNOPSIS
        One git call that writes to the remote, with the PAT laid on as an environment-only extraheader for
        that call alone -- never written to a .git/config. Returns the Invoke-NativeCapture result.

    .DESCRIPTION
        SHARED BY THE BUILDER (the push) AND THE SWEEP (the delete), so the credential handling is one
        definition. The caller reads BATCH_PUSH_TOKEN once, removes it from its environment, and passes it
        here as -Token; an empty token runs the call without a header (a local look). The three GIT_CONFIG_*
        variables are put back exactly as they were found.
    #>
    param([string[]]$Arguments, [AllowEmptyString()][string]$Token = '')

    $saved = @{}
    foreach ($k in 'GIT_CONFIG_COUNT', 'GIT_CONFIG_KEY_0', 'GIT_CONFIG_VALUE_0') { $saved[$k] = [Environment]::GetEnvironmentVariable($k) }
    try {
        if ($Token) {
            $basicAuth = [Convert]::ToBase64String([System.Text.Encoding]::ASCII.GetBytes("x-access-token:$Token"))
            $env:GIT_CONFIG_COUNT = '1'
            $env:GIT_CONFIG_KEY_0 = 'http.https://github.com/.extraheader'
            $env:GIT_CONFIG_VALUE_0 = "AUTHORIZATION: basic $basicAuth"
        }
        return (Invoke-NativeCapture -FilePath 'git' -Arguments $Arguments)
    } finally {
        foreach ($k in $saved.Keys) { [Environment]::SetEnvironmentVariable($k, $saved[$k]) }
    }
}

function Get-MergeBatchChain {
    <#
    .SYNOPSIS
        Fetch one batch tip and read its chain (ConvertFrom-MergeBatchChainLines). Empty on any failure.
    #>
    param([Parameter(Mandatory = $true)]$Tip, [string]$Remote = 'origin')

    $fetch = Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @('fetch', '--quiet', '--no-tags', $Remote, "+$($Tip.Ref):refs/remotes/$Remote/$($Tip.Ref.Substring('refs/heads/'.Length))")
    if ($fetch.ExitCode -ne 0) { return @() }
    $log = Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @(
        'log', '--first-parent', "--max-count=$((Get-MergeBatchMaxMembers) + 1)", '--format=%H %P%x09%s', $Tip.Sha)
    if ($log.ExitCode -ne 0) { return @() }
    return @(ConvertFrom-MergeBatchChainLines -Lines @($log.Output))
}

function Get-MergeBatchFoldSeams {
    <#
    .SYNOPSIS
        The changelog path and the branch-document folder, as this repo's seams answer them -- the two
        things Test-MergeBatchFoldOnlyTreeDiff allows a difference in. $null when either does not resolve.
    #>
    param([Parameter(Mandatory = $true)][string]$RepoRoot)

    try {
        $changelog = Get-SeamValue -Name 'Get-ChangelogPath' -Default (Get-DefaultChangelogPath -RepoRoot $RepoRoot)
        $paths = Get-BranchFilePaths -RepoRoot $RepoRoot
        if (-not $changelog -or -not $paths.Directory) { return $null }
        return [pscustomobject]@{ Changelog = $changelog; Directory = $paths.Directory; Reserved = @($paths.ReservedNames) }
    } catch { return $null }
}

function Test-MergeBatchTreesFoldEqual {
    <#
    .SYNOPSIS
        Whether two tree-ish objects differ only where a fold writes. $false on any read failure.
    #>
    param([Parameter(Mandatory = $true)][string]$Left, [Parameter(Mandatory = $true)][string]$Right, [Parameter(Mandatory = $true)]$Seams)

    $diff = Invoke-NativeCapture -Utf8 -FilePath 'git' -DiscardStderr -Arguments @('-c', 'core.quotePath=false', 'diff', '--no-renames', '--name-status', $Left, $Right)
    if (-not (Test-NativeExitMeasured -Capture $diff) -or $diff.ExitCode -ne 0) { return $false }
    return (Test-MergeBatchFoldOnlyTreeDiff -NameStatusLines @($diff.Output) -ChangelogPath $Seams.Changelog `
            -EntryDirectory $Seams.Directory -ReservedNames $Seams.Reserved)
}

function Get-MergeBatchCover {
    <#
    .SYNOPSIS
        Which batch, if any, covers merging HeadSha onto MainRef now: the three-part test in the file
        header, minus the CI state (Get-MergeBatchCheckStateFor reads that). Returns Covered, Tip, Ref,
        Position, Size and Reason. Reads git only.

    .PARAMETER HeadSha
        The pull request head about to merge; it must already be present locally.

    .PARAMETER MainRef
        The trunk as just fetched (origin/main).
    #>
    param(
        [Parameter(Mandatory = $true)][string]$HeadSha,
        [Parameter(Mandatory = $true)][string]$MainRef,
        [Parameter(Mandatory = $true)][string]$RepoRoot,
        [AllowEmptyCollection()]$Tips = $null,
        [string]$Remote = 'origin'
    )

    $no = { param($why) [pscustomobject]@{ Covered = $false; Tip = ''; Ref = ''; Position = 0; Size = 0; Reason = $why } }
    if ($HeadSha -cnotmatch '\A[0-9a-f]{40}\z') { return (& $no 'the head is not a full SHA') }
    if ($null -eq $Tips) { $Tips = @(Get-MergeBatchTips -Remote $Remote) }
    if (@($Tips).Count -eq 0) { return (& $no 'no merge-batch branch exists') }
    $seams = Get-MergeBatchFoldSeams -RepoRoot $RepoRoot
    if ($null -eq $seams) { return (& $no 'the changelog or branch-document seam did not resolve') }

    $projected = $null
    $reason = 'no batch carries this head'
    foreach ($tip in @($Tips)) {
        $chain = @(Get-MergeBatchChain -Tip $tip -Remote $Remote)
        $k = 0
        $entry = $null
        foreach ($c in $chain) { $k++; if ($c.Head -ceq $HeadSha) { $entry = $c; break } }
        if ($null -eq $entry) { continue }
        if ($null -eq $projected) {
            # --write-tree prints the merged tree's id on its first line and exits 1 on a conflict.
            $mt = Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @('merge-tree', '--write-tree', $MainRef, $HeadSha)
            $first = "$(@($mt.Output | Where-Object { $_ -and "$_".Trim() }) | Select-Object -First 1)".Trim()
            if ($mt.ExitCode -ne 0 -or $first -cnotmatch '\A[0-9a-f]{40}\z') { return (& $no 'the trunk and this head do not merge cleanly (or git merge-tree --write-tree is unavailable)') }
            $projected = $first
        }
        if (Test-MergeBatchTreesFoldEqual -Left $projected -Right "$($entry.Commit)^{tree}" -Seams $seams) {
            return [pscustomobject]@{ Covered = $true; Tip = $tip.Sha; Ref = $tip.Ref; Position = $k; Size = $chain.Count; Reason = '' }
        }
        $reason = "a batch carries this head, but the trunk is not that batch's prefix (member $k of $($chain.Count)) -- a non-member commit landed, or a member left the batch"
    }
    return (& $no $reason)
}

function ConvertTo-MergeBatchEpoch {
    <#
    .SYNOPSIS
        A GitHub API timestamp as Unix seconds, or 0 when it is missing or unreadable. PURE.
    #>
    param([AllowNull()][object]$Stamp)
    if ($null -eq $Stamp -or "$Stamp" -eq '') { return 0L }
    # pwsh 7's ConvertFrom-Json turns an ISO stamp into a DateTime; Windows PowerShell 5.1 leaves a string.
    try {
        $dto = if ($Stamp -is [datetime]) { [DateTimeOffset]$Stamp } else { [DateTimeOffset]::Parse("$Stamp", [Globalization.CultureInfo]::InvariantCulture) }
        return $dto.ToUnixTimeSeconds()
    } catch { return 0L }
}

function Get-MergeBatchRedRunIds {
    <#
    .SYNOPSIS
        The workflow-run ids behind the required checks that are red on a batch tip, read off each check run's
        details_url. An id that cannot be read comes back as '', which the caller treats as red. PURE.
    #>
    param(
        [AllowEmptyCollection()][AllowNull()][object[]]$CheckRuns,
        [AllowEmptyCollection()][string[]]$RequiredNames = @()
    )
    $ids = @()
    foreach ($name in @($RequiredNames | Where-Object { $_ -and "$_".Trim() } | ForEach-Object { "$_".Trim() } | Select-Object -Unique)) {
        $newest = @($CheckRuns | Where-Object {
                $_ -and "$($_.name)" -ceq $name -and
                $_.PSObject.Properties['app'] -and $null -ne $_.app -and "$($_.app.slug)" -ceq 'github-actions'
            } | Sort-Object { [long]$_.id } -Descending) | Select-Object -First 1
        if ($null -eq $newest -or "$($newest.status)" -ne 'completed' -or "$($newest.conclusion)" -eq 'success') { continue }
        $url = if ($newest.PSObject.Properties['details_url']) { "$($newest.details_url)" } else { '' }
        $ids += $(if ($url -match '/actions/runs/([0-9]+)(/|\z)') { $Matches[1] } else { '' })
    }
    return @($ids | Select-Object -Unique)
}

function Test-MergeBatchRerunPending {
    <#
    .SYNOPSIS
        Is a red batch's CI run still owed an answer by its one re-run (#5449)? From
        `gh api repos/<r>/actions/runs/<id>` JSON. PURE (the clock is a parameter).

    .DESCRIPTION
        rerun-red-batch.yml re-runs the failed jobs of a batch's FIRST attempt. The old red check run stays the
        newest one until the aggregator runs again, so the check alone cannot tell "red" from "being re-run":

          true   -- the run is not completed (the second attempt is at work, or the first is closing), or the
                    first attempt failed within -GraceSeconds and the re-run is still to be started.
          false  -- a later attempt completed, the grace ran out with no re-run (a repo without that workflow),
                    any other conclusion such as a cancel, or unreadable JSON: the batch is red.
    #>
    param(
        [AllowEmptyString()][AllowNull()][string]$RunJson,
        [Parameter(Mandatory = $true)][long]$NowEpoch,
        [int]$GraceSeconds = 300
    )
    try { $run = "$RunJson" | ConvertFrom-Json } catch { return $false }
    if ($null -eq $run -or -not $run.PSObject.Properties['status'] -or -not "$($run.status)") { return $false }
    if ("$($run.status)" -ne 'completed') { return $true }
    if ("$($run.run_attempt)" -ne '1' -or @('failure', 'timed_out') -notcontains "$($run.conclusion)") { return $false }
    $done = ConvertTo-MergeBatchEpoch -Stamp $run.updated_at
    return ($done -gt 0 -and ($NowEpoch - $done) -le $GraceSeconds)
}

function Get-MergeBatchCiActivity {
    <#
    .SYNOPSIS
        Is CI still at work on a batch tip whose required check has not registered yet? 'running', 'settling'
        or 'idle', from `gh api repos/<r>/commits/<sha>/check-runs` JSON. PURE (the clock is a parameter).

    .DESCRIPTION
        Issue #5444. A required check can be an AGGREGATOR job that GitHub creates only once the jobs it needs
        have finished -- this repo's lint-en-tests needs every suite shard, so it registers 10-20 minutes after
        the push. Until then the required name has no run at all, and the commit-age grace alone judged every
        batch whose CI outlasted it red while each suite was still running: all five batches of December 28,
        2026, four of which then went green. So before the age decides, the tip's OTHER check runs are asked:

          running  -- a GitHub Actions run on the tip is not completed: CI is at work, and the required check
                      is still to come.
          settling -- every GitHub Actions run on the tip is completed, the newest within -SettleSeconds of
                      -NowEpoch: the dependencies just finished and the aggregator is being queued (measured
                      on batch 80b8bd16: the last shard completed 11:13:20, lint-en-tests started 11:13:26).
          idle     -- no GitHub Actions run at all, every run completed longer ago than that, or unreadable
                      JSON: nothing is coming, and the age rule stands as it was.

        Only runs whose app is GitHub Actions count, as in Get-MergeBatchCheckState: a run posted by another
        app is not this CI and must not hold a sweep.
    #>
    param(
        [AllowEmptyString()][AllowNull()][string]$CheckRunsJson,
        [Parameter(Mandatory = $true)][long]$NowEpoch,
        [int]$SettleSeconds = 300
    )

    try {
        $parsed = "$CheckRunsJson" | ConvertFrom-Json
        if ($null -eq $parsed -or -not $parsed.PSObject.Properties['check_runs']) { return 'idle' }
        $runs = @($parsed.check_runs | Where-Object {
                $_ -and $_.PSObject.Properties['app'] -and $null -ne $_.app -and "$($_.app.slug)" -ceq 'github-actions'
            })
    } catch { return 'idle' }
    if ($runs.Count -eq 0) { return 'idle' }
    if (@($runs | Where-Object { "$($_.status)" -ne 'completed' }).Count -gt 0) { return 'running' }

    $newest = 0L
    foreach ($r in $runs) {
        $epoch = ConvertTo-MergeBatchEpoch -Stamp $r.completed_at
        if ($epoch -gt $newest) { $newest = $epoch }
    }
    if ($newest -gt 0 -and ($NowEpoch - $newest) -le $SettleSeconds) { return 'settling' }
    return 'idle'
}

function Get-MergeBatchCheckStateFor {
    <#
    .SYNOPSIS
        Get-MergeBatchCheckState for one batch tip, read through `gh api`: 'green', 'pending' or 'red', never
        'absent' -- that is pending while CI is still at work on the tip (Get-MergeBatchCiActivity, #5444),
        and otherwise resolved by the tip's commit age against -RegisterGraceSeconds. A red check is pending
        too while its one re-run is under way or due (Test-MergeBatchRerunPending, #5449). 'red' when a read
        fails.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Repo,
        [Parameter(Mandatory = $true)][string]$Sha,
        [AllowEmptyCollection()][string[]]$RequiredNames = @(),
        [int]$RegisterGraceSeconds = 600
    )

    if ($Sha -cnotmatch '\A[0-9a-f]{40}\z') { return 'red' }
    # ONE READ PER NAME, FILTERED BY GITHUB (check_name, and filter=latest by default), so a tip with more
    # than a page of check runs cannot hide the newest one on a page this read never fetched.
    $runs = @()
    foreach ($name in @($RequiredNames | Where-Object { $_ })) {
        $read = Invoke-NativeCapture -FilePath 'gh' -DiscardStderr -Arguments @('api', "repos/$Repo/commits/$Sha/check-runs?check_name=$([uri]::EscapeDataString($name))&per_page=100")
        if ($read.ExitCode -ne 0) { return 'red' }
        try { $runs += @((($read.Output -join "`n") | ConvertFrom-Json).check_runs) } catch { return 'red' }
    }
    $json = ConvertTo-Json -InputObject @{ check_runs = @($runs) } -Depth 6
    $state = Get-MergeBatchCheckState -CheckRunsJson $json -RequiredNames $RequiredNames
    if ($state -eq 'red') {
        # RED IS FINAL ONLY AFTER THE ONE RE-RUN (#5449). Every red check's run must still be owed an answer; one
        # that is not, or cannot be read, makes the batch red as before.
        $runIds = @(Get-MergeBatchRedRunIds -CheckRuns $runs -RequiredNames $RequiredNames)
        if ($runIds.Count -eq 0) { return 'red' }
        foreach ($runId in $runIds) {
            if (-not $runId) { return 'red' }
            $runRead = Invoke-NativeCapture -FilePath 'gh' -DiscardStderr -Arguments @('api', "repos/$Repo/actions/runs/$runId")
            if ($runRead.ExitCode -ne 0) { return 'red' }
            if (-not (Test-MergeBatchRerunPending -RunJson ($runRead.Output -join "`n") -NowEpoch ([DateTimeOffset]::UtcNow.ToUnixTimeSeconds()))) { return 'red' }
        }
        return 'pending'
    }
    if ($state -ne 'absent') { return $state }
    # THE REQUIRED CHECK HAS NO RUN YET -- BUT CI MAY STILL BE AT WORK (#5444): an aggregator registers only
    # once the jobs it needs are done. One read of the tip's runs, newest per name; a failed read falls
    # through to the age rule below, which is where this function stood before.
    $all = Invoke-NativeCapture -FilePath 'gh' -DiscardStderr -Arguments @('api', "repos/$Repo/commits/$Sha/check-runs?filter=latest&per_page=100")
    if ($all.ExitCode -eq 0) {
        $activity = Get-MergeBatchCiActivity -CheckRunsJson ($all.Output -join "`n") -NowEpoch ([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())
        if ($activity -ne 'idle') { return 'pending' }
    }
    # NO RUN AT ALL: pending while the tip is young enough for CI to be still registering, red after --
    # a push that started no run must not hold a sweep for the whole wait (Victor #19).
    $ct = Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @('log', '-1', '--format=%ct', $Sha)
    $epoch = 0L
    if ($ct.ExitCode -ne 0 -or -not [long]::TryParse("$(@($ct.Output) | Select-Object -First 1)".Trim(), [ref]$epoch)) { return 'red' }
    if (([DateTimeOffset]::UtcNow.ToUnixTimeSeconds() - $epoch) -gt $RegisterGraceSeconds) { return 'red' }
    return 'pending'
}
