<#
.SYNOPSIS
    The two decisions claim-issue.ps1 makes -- WHICH account this checkout claims under, and WHETHER
    the issue in front of it may be claimed at all.

.DESCRIPTION
    Dot-source this file:

        . (Join-Path $PSScriptRoot '..\lib\claim-issue-lib.ps1')

    WHY THE DECISIONS ARE HERE AND THE COMMANDS ARE NOT. Everything claim-issue.ps1 does around these
    two functions is a `gh` round-trip, which a suite cannot run: it needs a live tracker, an account
    with write access, and an issue it is allowed to edit. The decisions are pure -- names in, verdict
    out -- so they are the half that CAN be tested, and they are the half that carries every refusal
    this step exists for. A test that could only cover the happy path is what let the split-identity
    hole stand (consumer-check-lib.tests.ps1's own lesson), so the pure half is deliberately as wide
    as it can be made and the impure half as thin.

    No Set-StrictMode here: dot-sourcing would change the strict mode of the calling script.

    Pure ASCII, per this repo's script-layer convention.
#>

$script:ConsoleDeceptiveCategories = @(
    [System.Globalization.UnicodeCategory]::Control,
    [System.Globalization.UnicodeCategory]::Format,
    [System.Globalization.UnicodeCategory]::LineSeparator,
    [System.Globalization.UnicodeCategory]::ParagraphSeparator,
    [System.Globalization.UnicodeCategory]::NonSpacingMark,
    [System.Globalization.UnicodeCategory]::EnclosingMark
)

function ConvertTo-ConsoleStrippedText {
    <#
        .SYNOPSIS
            One line of foreign text, with every character that could make it read as something other
            than what it says replaced by a space -- Cc, Cf, Zl, Zp, Mn and Me, read a CODE POINT AT A
            TIME rather than through a regex character class.

        .DESCRIPTION
            ISSUE #2024'S SECOND HALF. Every caller of this function used to type the class directly, as
            a regex: '[\p{Cc}\p{Cf}\p{Zl}\p{Zp}\p{Mn}\p{Me}]'. On this runtime (Windows PowerShell 5.1 /
            .NET Framework, measured while repairing #2025) that class is silently wrong twice:

              1. U+00AD SOFT HYPHEN is Format (Cf) in the CURRENT Unicode table and Dash Punctuation (Pd)
                 to the REGEX ENGINE, whose category tables predate the Unicode 4.0 reclassification --
                 the only such divergence in the whole BMP, all 65,536 code points compared one by one.
                 [regex]::IsMatch([string][char]0xAD, '[\p{Cf}]') is $false on this runtime.
              2. EVERY FORMAT CHARACTER ABOVE THE BMP is invisible to the class outright, because a .NET
                 character class matches one UTF-16 CODE UNIT and those characters are surrogate PAIRS.
                 That is the U+E0020..U+E007F TAG block -- an invisible-text channel that can carry a
                 whole hidden ASCII message and render as nothing -- plus U+E0001, U+1D173..U+1D17A and
                 U+110BD/U+110CD.

            So the category is read from [CharUnicodeInfo]::GetUnicodeCategory(string, index), which uses
            the CURRENT table and resolves a surrogate pair to the single code point it names. On an
            UNPAIRED surrogate it answers Surrogate, none of the six categories above, so a broken pair
            is copied through rather than silently eaten.

            A SPACE PER UTF-16 CODE UNIT CONSUMED, not one space per code point. Get-DisplayPath
            (ref-print-lib.ps1, #1638) measures its output in .Length to preserve a padded column's
            alignment, and .Length counts UTF-16 units -- so a two-unit surrogate pair becomes two
            spaces, keeping format width and display width in agreement exactly as a one-unit character
            already does. Every other caller collapses and trims afterward and is indifferent to the
            count, so the one convention serves them all.

            SIX CATEGORIES AND NO EXCEPTIONS -- unlike ConvertTo-BacklogVisibleText (#2025,
            dkj-repo-workflow-bwj's backlog-page-rules.ps1), which keeps eight invisible code points an HTML
            page can afford to render (three bidi MARKS, two joiners) because an HTML element can be
            told a text direction and a console line cannot. That is why this is not a reuse of that
            function -- only of its LOOKUP; the policy differs; the code-point walk does not.

            THERE ARE FOUR LIB-INDEPENDENT COPIES -- claim-issue-lib.ps1, pr-issues-lib.ps1,
            ref-print-lib.ps1 and, since #3020, sync-rules.ps1 -- identical byte for byte. The DISAGREE rule
            that used to hold one regex literal in agreement now holds one function definition in
            agreement instead (pr-issues.tests.ps1). ref-print-lib.ps1 defines it once for both
            Get-DisplayRef and Get-DisplayPath, since both live in that file; the other three libs each
            carry their own copy, for the reason their docstrings already give for not sharing a
            dot-source.
    #>
    param([string]$Text)
    if (-not $Text) { return $Text }

    $sb = New-Object System.Text.StringBuilder
    $i  = 0
    while ($i -lt $Text.Length) {
        $category = [System.Globalization.CharUnicodeInfo]::GetUnicodeCategory($Text, $i)
        $paired   = ([char]::IsHighSurrogate($Text[$i]) -and ($i + 1) -lt $Text.Length -and
                     [char]::IsLowSurrogate($Text[$i + 1]))
        $width    = if ($paired) { 2 } else { 1 }

        if ($script:ConsoleDeceptiveCategories -contains $category) {
            [void]$sb.Append(' ' * $width)
        } else {
            [void]$sb.Append($Text.Substring($i, $width))
        }
        $i += $width
    }
    return $sb.ToString()
}

function Format-ForConsole {
    <#
        .SYNOPSIS
            Strip control AND format characters out of tracker-supplied text before it is printed.

        .DESCRIPTION
            An issue title is written by whoever opened the issue, and on a public tracker that is
            anybody. Echoed verbatim it reaches the terminal as control characters -- an ANSI escape
            run can move the cursor, repaint what is already on screen, or hide the lines around it,
            which in THIS script would be repainting a refusal. Display only, never execution, and the
            operator has to point the run at that exact number; the reason to strip anyway is that the
            output of this step is what a session then decides on.

            THE CLASS WAS ASCII-ONLY UNTIL #1858, AND THAT IS THE HALF WORTH RECORDING. It was
            '[\x00-\x1F\x7F]' -- C0 and DEL -- which neutralises an ANSI escape and nothing above
            0x7F. So a Trojan-Source-shaped spoof reached the terminal untouched: U+202E RIGHT-TO-LEFT
            OVERRIDE, the U+2066..U+2069 isolates, a zero-width run. Many terminals render those, and
            a line carrying one visually reorders itself without a single byte below 0x80. It also
            missed C1 (U+0080..U+009F), where some terminals read 0x9B as CSI. Both gaps close at once
            now: Cc is C0, DEL and C1, and Cf is the bidi and zero-width class.

            #2024 WIDENED THE POLICY, THEN THE MECHANISM. U+2028 LINE SEPARATOR and U+2029 PARAGRAPH
            SEPARATOR are category Zl/Zp, not Cc/Cf, and either can make a single printed line read as
            two -- the same harm '\n' (which IS Cc, and was already stripped) exists to prevent. A run
            of stacking combining marks (Mn/Me, "Zalgo text") is not Cc/Cf either, but visually obscures
            the printable text around it, the same "make the line say something other than what it
            says" harm the class already exists to prevent for RTL overrides and zero-width runs. And
            the class stopped being a regex: ConvertTo-ConsoleStrippedText above reads each category
            from the runtime's own Unicode table, because on this runtime the regex form of the class
            silently misses two things it claims to cover -- see that function's docstring.

            A SPACE, NOT A RENDERED CODE POINT, WHICH IS THE QUESTION #1858 LEFT OPEN. Rendering
            U+202E as '<U+202E>' keeps more evidence and was weighed: it loses, because the argument
            already in this function decides it. Each character becomes a space rather than vanishing,
            so a title cannot be made to read as a different sentence by deleting the separator between
            two words -- and a space is equally the answer to a bidi mark, which git forbids in a ref
            and which no title needs in order to be RECOGNISED. The cost is real and is accepted: a
            title written in Arabic or Hebrew loses the marks that order it, and an emoji sequence
            joined by U+200D prints as its parts. Everything printable stays exactly as written,
            because a title is quoted evidence and a mangled one is worse than a blunt one.

            THE SAME WALK THIS REPO ALREADY SHIPS, and this was the THIRD lib to type it (sync-rules.ps1
            became the fourth with #3020) -- see
            ConvertTo-ConsoleStrippedText above for the full account. Neither sibling's own function
            fits this one's contract either: Get-DisplayRef collapses runs of spaces and trims, and a
            title is evidence that must not be re-spaced; Get-DisplayPath answers the all-stripped case
            with '(no printable path)', the wrong noun for an issue title.

            A FOURTH COPY LIVED OUTSIDE THE LIBS until October 5, 2026: the bwj-development template
            asana-mirror.ps1, which shipped standalone into a consumer's .github/scripts/ (#2019) and
            was retired with its workflow. What the remaining copies may not do is DISAGREE, so
            pr-issues.tests.ps1 compares the four in scripts/lib.

            IT IS IN THIS LIB RATHER THAN IN THE SCRIPT so that it can be tested at all: a lib is
            dot-sourceable and claim-issue.ps1 is not. Same reasoning as the two decisions below.
    #>
    param([string]$Text)
    if (-not $Text) { return '' }
    return (ConvertTo-ConsoleStrippedText -Text $Text)
}

function Get-AssigneeLogins {
    <#
        .SYNOPSIS
            The logins in a `gh issue view --json assignees` payload, as a string array. An EMPTY array
            for empty input, unparseable JSON, or a payload carrying no readable login.

        .DESCRIPTION
            THE SAME MOVE AND THE SAME REASONING AS Get-LabelNames in pr-issues-lib.ps1, whose docstring
            names both 5.1 parse traps this hits. The caller drives a live remote and cannot be covered
            by a suite; parsing the answer is a pure function of the JSON text and can be, so it lives
            here.

            A FIELD gh WAS NEVER ASKED FOR IS ABSENT RATHER THAN EMPTY, and under
            Set-StrictMode -Version Latest a dot-read of an absent property THROWS. So every record is
            probed for 'login' before it is read -- an assignee record without one (schema drift, a
            ghost account, a future gh) is skipped rather than crashing the run mid-way, which in this
            script would mean an unhandled exception where a clean refusal belongs.

            EMPTY IS "COULD NOT BE ASKED" AND NOT "UNASSIGNED", which is why the caller checks gh's
            exit code BEFORE it reaches this function. Read the other way round, a failed query would
            present as a free issue and this whole step would hand out claims on other people's work.

            The payload here is an OBJECT with an 'assignees' array, not the bare array Get-LabelNames
            reads -- `gh issue view --json assignees` wraps it -- so the wrapper is unwrapped first and
            probed for exactly the same reason each record is.
    #>
    param([string]$Json)

    if (-not $Json -or -not $Json.Trim()) { return @() }
    try { $parsed = $Json | ConvertFrom-Json } catch { return @() }
    if ($null -eq $parsed) { return @() }
    if (-not $parsed.PSObject.Properties['assignees']) { return @() }

    $logins = New-Object System.Collections.Generic.List[string]
    foreach ($record in @(@($parsed.assignees) | Where-Object { $_ })) {
        if (-not $record.PSObject.Properties['login']) { continue }
        $login = ([string]$record.login).Trim()
        if ($login -and -not $logins.Contains($login)) { $logins.Add($login) | Out-Null }
    }
    return @($logins)
}

function Resolve-ClaimAccount {
    <#
        .SYNOPSIS
            Which GitHub account this checkout should put on an issue.

        .DESCRIPTION
            NOT '@me', AND THAT IS THE WHOLE POINT OF THIS FUNCTION. '@me' resolves through the GitHub
            API, so it binds to whatever gh is authenticated as -- while the branch a second session
            correlates the claim WITH carries the git identity. A machine can hold both (a personal
            login on the tracker, a work account on the commits), and then '@me' claims under one name
            while every commit lands under the other: nothing errors and the claim answers the wrong
            question. Measured on DAVE-KOK-BWJ, September 3, 2026 (issue #1315): gh authenticated as
            DaveKJohn while git config user.name read davekokbwj, so claiming #1314 with the documented
            idiom put the wrong account on it and it had to be corrected by hand.

            check-git-identity.ps1 already REPORTS that state, and its report ends with the instruction
            this function implements: "claim by NAME rather than with @me". So on a split checkout the
            answer is the GIT name -- the tracker is made to agree with the commits, because the commits
            are the half nothing can rewrite afterwards.

            THE LOGIN-SHAPE GUARD IS WHY THIS IS SAFE IN A NORMAL REPO. 'git config user.name' is free
            text and usually holds a display name ("Ada Lovelace"), which is not an account and cannot
            be assigned to anything. A value that fails GitHub's own username rule is therefore no
            evidence of a split at all, and the gh account stands -- the same guard, for the same
            reason, that keeps check-git-identity.ps1 silent in every consumer that spells its name
            normally.

        .PARAMETER GhAccount
            The account gh acts as (Get-ActiveGhAccount). '' when gh is absent or logged out.

        .PARAMETER GitUserName
            'git config user.name' for this checkout (Get-GitUserName). '' when unset.

        .OUTPUTS
            Account     -- the login to claim under, or '' when there is no account to claim as.
            GhAccount   -- as read.
            GitUserName -- as read.
            Split       -- $true when the two are provably different accounts.
            Reason      -- 'none' (nothing to claim as) | 'gh' (the two agree, or git names a person)
                           | 'split' (they differ; Account is the git one).
    #>
    param(
        [string]$GhAccount = '',
        [string]$GitUserName = ''
    )

    $gh  = if ($GhAccount) { $GhAccount.Trim() } else { '' }
    $git = if ($GitUserName) { $GitUserName.Trim() } else { '' }

    if (-not $gh) {
        return [pscustomobject]@{
            Account = ''; GhAccount = ''; GitUserName = $git; Split = $false; Reason = 'none'
        }
    }

    # A name that is not login-shaped names a PERSON, so it is not a second account and there is
    # nothing to be split about. GitHub logins are case-insensitive, so a difference in case is the
    # same account and must not be read as two.
    $split = (Test-GitHubLoginShape -Value $git) -and ($git -ine $gh)

    [pscustomobject]@{
        Account     = if ($split) { $git } else { $gh }
        GhAccount   = $gh
        GitUserName = $git
        Split       = $split
        Reason      = if ($split) { 'split' } else { 'gh' }
    }
}

function Get-ClaimVerdict {
    <#
        .SYNOPSIS
            Whether the issue in front of this checkout may be claimed, and what to do about it.

        .DESCRIPTION
            FOUR THINGS CAN BE WRONG, AND THEY ARE ORDERED BY WHAT THEY COST TO GET WRONG.

              1. NO ACCOUNT. gh is absent or logged out, so there is nobody to claim as. Reported
                 rather than worked around: a step whose whole job is to say who is working cannot
                 proceed anonymously.

              2. THE ISSUE IS CLOSED, and this is the refusal the step was built for. 'gh issue edit
                 <n> --add-assignee' SUCCEEDS SILENTLY on a closed issue -- so the claim rule's own
                 idiom gives a session every signal of having taken ownership of work that is already
                 done. Measured (the block at new-branch.ps1's stale-base refusal): a branch was cut,
                 committed, pushed and PR'd against an issue a second session had closed by a merged PR
                 FOUR MINUTES earlier, and the duplicate was found only when the PR sat without a
                 check suite. That is the most expensive of the four and it is the one nothing else
                 catches, because every gate downstream reads the branch and the branch is fine.

              3. SOMEBODY ELSE HOLDS IT. The tracker is the only thing two sessions share -- the same
                 owner on a second machine, a colleague on the same board -- so an assignee that is
                 not this checkout's own account stops the work. Not a judgement call and the verdict
                 itself has no valve: the way past it is talking to whoever holds it, which a flag
                 cannot do. The one valve is -ApprovedBy (issue #4344), and it records that talk rather
                 than replacing it: Get-ClaimTakeoverMode turns this refusal (and only this one) into a
                 takeover when a person's approval is named, and the takeover then removes the previous
                 assignee in the same step, so two assignees never sit side by side.

                 A CO-ASSIGNMENT STOPS IT TOO, including one this account is part of. Two people on
                 one issue is exactly the duplicate-work hazard the claim rule exists for, and being
                 one of the two is no evidence about what the other is building.

              4. NOTHING IS WRONG AND IT IS ALREADY YOURS. A resume -- a crash, a '--continue', a
                 second run on the same number. The claim is idempotent, so this is a skip rather
                 than an error: re-claiming would be a write that changes nothing, and reporting it
                 as a failure would teach a session to stop reading the output.

            AND THE NUMBER MAY NOT BE AN ISSUE AT ALL (issue #2609). Issues and pull requests share one
            counter, and 'gh issue view <n>' answers for a pull request's number too -- reporting a
            merged one as state MERGED. Measured September 28, 2026: "fix issue 2504" ran this on a
            PR merged three days earlier, and because only CLOSED was refused, MERGED fell through to
            'open-unassigned', printed [OK] and wrote the assignee onto the merged PR. So a number
            whose URL is a pull request's is refused as 'pull-request' ahead of the state, and the
            state refusal now reads 'anything but OPEN' rather than 'CLOSED' -- a state this function
            has never heard of is not evidence that the work is still to do.

        .PARAMETER Account
            The login this checkout claims under (Resolve-ClaimAccount's Account).

        .PARAMETER State
            The issue's state as the tracker reports it -- 'OPEN' or 'CLOSED' for an issue, 'MERGED'
            for a pull request. Compared case-insensitively, because 'gh --json state' and the REST API
            disagree on case. Anything but OPEN refuses as 'closed'.

        .PARAMETER Assignees
            The logins already on the issue. Empty or $null for an unassigned issue.

        .PARAMETER Url
            The number's URL as the tracker reports it (Test-PullRequestUrl). '' when unread.

        .OUTPUTS
            Action -- 'claim' (write it) | 'skip' (already yours, nothing to write) | 'refuse'.
            Code   -- 'open-unassigned' | 'already-yours' | 'no-account' | 'pull-request' | 'closed' |
                      'taken'.
            Others -- the assignees that are not this account, for the message. Always an array.
    #>
    param(
        [string]$Account = '',
        [string]$State = '',
        [AllowNull()][string[]]$Assignees = @(),
        [string]$Url = ''
    )

    $others = @(@($Assignees) | Where-Object { $_ -and ([string]$_).Trim() -and ($_ -ine $Account) })
    $mine   = (@(@($Assignees) | Where-Object { $_ -and ($_ -ieq $Account) }).Count -gt 0)

    if (-not $Account) {
        return [pscustomobject]@{ Action = 'refuse'; Code = 'no-account'; Others = $others }
    }
    if (Test-PullRequestUrl -Url $Url) {
        return [pscustomobject]@{ Action = 'refuse'; Code = 'pull-request'; Others = $others }
    }
    if ($State -ine 'OPEN') {
        return [pscustomobject]@{ Action = 'refuse'; Code = 'closed'; Others = $others }
    }
    if ($others.Count -gt 0) {
        return [pscustomobject]@{ Action = 'refuse'; Code = 'taken'; Others = $others }
    }
    if ($mine) {
        return [pscustomobject]@{ Action = 'skip'; Code = 'already-yours'; Others = $others }
    }
    return [pscustomobject]@{ Action = 'claim'; Code = 'open-unassigned'; Others = $others }
}

function Get-ClaimTakeoverMode {
    <#
        .SYNOPSIS
            What -ApprovedBy does with a Get-ClaimVerdict result (issue #4344): 'takeover', 'claim' or 'refuse'.

        .DESCRIPTION
            THE ONE REFUSAL THAT HAS A PERSON BEHIND IT. The 'taken' verdict says somebody else holds the
            issue and that the way past is a conversation. When that conversation has happened -- the
            holder or an owner said "take it over" -- there was no way to act on it: the claim stayed
            refused, and the session added itself by hand, leaving two assignees and nobody clearly
            holding the work (owner, 2026-09-29: the previous assignee is to be unassigned in the same
            step). So with an approval named, 'taken' alone becomes a takeover.

            EVERY OTHER REFUSAL STAYS ONE. 'closed', 'pull-request' and 'no-account' are not about who
            holds the issue, so no approval of a takeover speaks to them. With no approval the verdict is
            passed through unchanged ('refuse' stays 'refuse'). An already-yours or open-unassigned issue
            has nothing to take over: it proceeds as a normal claim, and the caller says so in one line.

        .PARAMETER Verdict
            Get-ClaimVerdict's result (Action, Code).

        .PARAMETER ApprovedBy
            The record of the approval. Empty or whitespace means none was given.

        .OUTPUTS
            'takeover' | 'claim' | 'refuse' -- 'claim' covers a skip too, as the verdict's own Action says.
    #>
    param([Parameter(Mandatory = $true)][object]$Verdict, [AllowNull()][AllowEmptyString()][string]$ApprovedBy = '')

    $approved = [bool](([string]$ApprovedBy).Trim())
    if ($Verdict.Action -eq 'refuse') {
        if ($approved -and $Verdict.Code -eq 'taken') { return 'takeover' }
        return 'refuse'
    }
    return 'claim'
}

function Format-TakeoverComment {
    <#
        .SYNOPSIS
            The one comment an approved takeover posts (issue #4344): "Taken over from @a, @b by @me --
            approved by <ApprovedBy>."

        .DESCRIPTION
            ONE LINE, AND THE APPROVAL TEXT IS A PERSON'S WORDS. It is whatever the caller typed, so it is
            collapsed to a single line, stripped of control and format characters by Format-ForConsole (the
            same helper everything this script prints from foreign text goes through), cut at 200
            characters, and given a closing full stop where it has none. The logins come from the tracker
            and are prefixed with '@' once.

        .OUTPUTS
            The comment body, a single string.
    #>
    param(
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]]$Previous,
        [Parameter(Mandatory = $true)][string]$Account,
        [Parameter(Mandatory = $true)][string]$ApprovedBy
    )
    $who = (@($Previous) | ForEach-Object { '@' + (([string]$_).Trim() -replace '^@', '') }) -join ', '
    $a = Format-ForConsole -Text (([string]$ApprovedBy -replace '\s+', ' ').Trim())
    if ($a.Length -gt 200) { $a = $a.Substring(0, 200).TrimEnd() }
    $a = $a.TrimEnd('.')
    return "Taken over from $who by @$Account -- approved by $a."
}

function Get-TakeoverRemainders {
    <#
        .SYNOPSIS
            Which of the previous assignees are still on the issue after a takeover's write (issue #4344).

        .DESCRIPTION
            THE READ-BACK'S SECOND HALF. A takeover is complete only when this account is on the issue AND
            the previous ones are gone; GitHub can drop one half of a combined edit without failing the
            command, so the remainders are measured from the read-back, case-insensitively.

        .OUTPUTS
            The previous logins still assigned, as a string array (empty when the takeover is complete).
    #>
    param(
        [AllowNull()][AllowEmptyCollection()][string[]]$Previous = @(),
        [AllowNull()][AllowEmptyCollection()][string[]]$Now = @()
    )
    $nowSet = @(@($Now) | Where-Object { $_ } | ForEach-Object { ([string]$_).ToLowerInvariant() })
    return @(@($Previous) | Where-Object { $_ -and ($nowSet -contains ([string]$_).ToLowerInvariant()) })
}

function Test-PullRequestUrl {
    <#
        .SYNOPSIS
            Whether a number's URL, as 'gh issue view --json url' reports it, is a pull request's.

        .DESCRIPTION
            THE URL IS THE ONE FIELD THAT TELLS THE TWO APART ON THIS READ (issue #2609). 'gh issue view'
            has no isPullRequest field, and its state vocabulary overlaps (an open PR reads OPEN), so
            the path segment is what is left: '/pull/<n>' for a pull request, '/issues/<n>' for an
            issue. Anchored on the resource segment right after owner/repo, so a repo or owner NAMED
            'pull', or a '/pull/<n>' inside a query string, does not read as one.
    #>
    param([string]$Url = '')

    return [bool]($Url -match '^[a-z]+://[^/?#]+/[^/?#]+/[^/?#]+/pull/\d+(?:[/?#]|$)')
}

function Get-ClosingIssueNumbers {
    <#
        .SYNOPSIS
            The issue numbers a pull request closes, from 'gh pr view --json closingIssuesReferences'.

        .DESCRIPTION
            Read so the pull-request refusal (issue #2609) can name the issue that was most likely
            meant: a person who types a PR number where they meant an issue usually has that PR's issue
            in mind. Returns an int array, empty for a payload that does not parse or names none --
            the refusal stands either way, so an unread list only costs the hint.
    #>
    param([string]$Json = '')

    if (-not $Json -or -not $Json.Trim()) { return @() }
    try {
        $parsed = $Json | ConvertFrom-Json
    } catch {
        return @()
    }
    if (-not $parsed -or -not $parsed.PSObject.Properties['closingIssuesReferences']) { return @() }
    return @(@($parsed.closingIssuesReferences) | Where-Object { $_ -and $_.PSObject.Properties['number'] } |
             ForEach-Object { [int]$_.number } | Select-Object -Unique)
}

# --- WHO THE HOLDER IS, WHEN THE HOLDER IS ALSO LOGGED IN HERE (issue #2207) ----------------------
#
# THE 'TAKEN' REFUSAL ABOVE IS CORRECT AND READS AS ONE SENTENCE IT DOES NOT MEAN. "Pick another
# issue, or ask whoever holds it" describes a colleague on another machine, and against a
# same-person/two-accounts setup that framing is the whole of what makes an override feel like
# bookkeeping rather than a rule break. Measured September 20, 2026, picking up #2197: the refusal
# fired correctly, the holder was reassigned away on the reasoning that both accounts belong to the
# one person who had just typed "fix issue 2197", and a CONCURRENT SESSION under that other account
# was live on the same machine -- finishing eight minutes later with a fuller measurement of the same
# issue. Two independent measurements of one issue, overlapping numbers identical.
#
# AND THE SIGNAL WAS IN HAND. `gh auth status` on that machine named BOTH accounts; the script read
# that output at its first line and kept one name. check-git-identity.ps1 does not cover it either --
# it reported "the gh account and the git identity agree", which is true of the ACTIVE account and
# silent about the other one.
#
# SO THIS ADDS A LINE TO A REFUSAL THAT ALREADY FIRES, on a value already read. The verdicts are
# unchanged, nothing new is blocked, and no `gh` call is added anywhere -- Get-GhAuthAccounts is the
# read Get-ActiveGhAccount was making privately, with its other records kept.

function Get-LocalAccountHolders {
    <#
        .SYNOPSIS
            The holders of a taken issue that are ALSO authenticated in gh on this machine, as records
            with Holder and IsActive. An EMPTY array when none is -- which is the ordinary case, a
            colleague elsewhere.

        .DESCRIPTION
            CASE-INSENSITIVE, because GitHub logins are: 'DaveKJohn' and 'davekjohn' are one account,
            and a comparison that missed that would report the commonest spelling of this hazard as a
            stranger. The HOLDER's spelling is what is returned, because that is the name the refusal
            one line above has already printed and a second spelling of one account reads as two.

            IT DOES NOT NARROW TO NON-ACTIVE ACCOUNTS, and that is where this goes further than #2207
            proposed. The report's wording was "a non-active account on this machine", which is the
            shape it measured -- but the decisive fact is that the holder is authenticated HERE, and
            on a SPLIT-IDENTITY checkout the holder can be the ACTIVE gh account while this checkout
            claims under its git name. That is #1315's own configuration, which this workflow already
            knows it has, so narrowing to non-active would go blind on exactly the machines most
            likely to hit this. IsActive is carried instead of filtered on, and the wording says which
            it found.

            A HOLDER EQUAL TO THIS CHECKOUT'S OWN ACCOUNT CANNOT REACH HERE -- Get-ClaimVerdict's
            Others already excludes it -- so nothing is filtered for that, and passing an unfiltered
            assignee list would simply report the account back to itself, which is not a state the
            caller can produce.

        .PARAMETER Holders
            The verdict's Others -- the assignees that are not this checkout's account.

        .PARAMETER LocalAccounts
            ConvertFrom-GhAuthStatus records for this machine (Get-GhAuthAccounts).

        .OUTPUTS
            Holder   -- the login, spelled as the tracker spells it.
            IsActive -- $true where that account is the one gh currently acts as.
    #>
    param(
        [AllowNull()][string[]]$Holders,
        [AllowNull()][object[]]$LocalAccounts
    )

    $local = @(@($LocalAccounts) | Where-Object { $_ -and $_.Account })
    if ($local.Count -eq 0) { return @() }

    # List[psobject] for the reason ConvertFrom-CommitScanLog states below -- @() over a List[object]
    # throws on Windows PowerShell 5.1.
    $found = New-Object 'System.Collections.Generic.List[psobject]'
    foreach ($holder in @(@($Holders) | Where-Object { $_ -and ([string]$_).Trim() })) {
        $name  = ([string]$holder).Trim()
        $match = @($local | Where-Object { ([string]$_.Account).Trim() -ieq $name })
        if ($match.Count -eq 0) { continue }
        if (@($found | Where-Object { $_.Holder -ieq $name }).Count -gt 0) { continue }
        [void]$found.Add([pscustomobject]@{
            Holder   = $name
            IsActive = [bool](@($match | Where-Object { $_.IsActive }).Count -gt 0)
        })
    }
    return @($found)
}

function Format-ConcurrentSessionNote {
    <#
        .SYNOPSIS
            The lines the 'taken' refusal adds when a holder turns out to be authenticated in gh on
            this machine. An EMPTY array when none is, which is what keeps the ordinary refusal
            exactly as it was.

        .DESCRIPTION
            THE WORDING MATTERS MORE THAN THE DETECTION, and that is #2207's own finding rather than a
            flourish. The detection is three lines; what the note has to do is remove the ONE reading
            under which overriding the refusal looks reasonable -- "these are both my accounts, so
            this claim is stale bookkeeping". So it names the concurrent-session reading out loud and
            says, in words, that being the same person is the hazard rather than an exception to it.

            STILL A REFUSAL, NOT A NEW VERDICT. These lines are printed inside a refusal that has
            already fired and already exited 1. Nothing here decides anything, which is why it is a
            formatter and not a rule.

            THE NAMES ARE PROVABLY LOGIN-SHAPED, so they are not run through Format-ForConsole -- and
            that is an argument rather than an omission, since this lib's own header lists every place
            it prints foreign text. A value reaches here only by matching an assignee login the
            tracker returned, and GitHub logins are [A-Za-z0-9-]; a stray token off the `gh auth
            status` walk cannot reach print without first being equal to one of those. The refusal
            line directly above prints the same names the same way.

        .PARAMETER LocalHolders
            Get-LocalAccountHolders's output.

        .PARAMETER Account
            The account this checkout claims under, named only so the split-identity case reads as the
            sentence it is.
    #>
    param(
        [AllowNull()][object[]]$LocalHolders,
        [string]$Account = ''
    )

    $holders = @(@($LocalHolders) | Where-Object { $_ -and $_.Holder })
    if ($holders.Count -eq 0) { return @() }

    $lines = New-Object System.Collections.Generic.List[string]
    $lead  = if ($holders.Count -eq 1) { 'the holder is' } else { 'those holders are' }
    [void]$lines.Add("NOTE: $lead authenticated in gh ON THIS MACHINE:")
    foreach ($h in $holders) {
        $where = if ($h.IsActive) {
            if ($Account) { "the ACTIVE gh account here, while this checkout claims as '$Account'" }
            else          { 'the ACTIVE gh account here' }
        } else {
            'logged in here, not the active account'
        }
        [void]$lines.Add("        '$($h.Holder)' -- $where")
    }
    [void]$lines.Add('      A second authenticated account is how ONE PERSON RUNS TWO SESSIONS, so this is far more')
    [void]$lines.Add('      likely a CONCURRENT SESSION HERE than a colleague elsewhere. Do NOT reassign it to')
    [void]$lines.Add('      yourself on the reasoning that both accounts are yours -- that IS the duplicate-work')
    [void]$lines.Add('      case, not an exception to it. Go and find the other session before you touch this.')
    return @($lines)
}

# --- THE FOURTH PICKUP SIGNAL: A FIX ALREADY PUSHED ON A BRANCH WITH NO PR (issue #1853) ----------
#
# THE THREE SIGNALS ABOVE ALL READ 'UNTOUCHED' IN ONE SHAPE. Get-ClaimVerdict reads the issue's state
# and its assignees; Get-TargetIssueWarnings (pr-issues-lib.ps1) resolves an issue to a PULL REQUEST.
# Measured September 11, 2026: a session claimed #1847 -- OPEN, unassigned, correctly -- read the code,
# wrote the one-line fix, ran the lint gate and committed, and only then did open-pr.ps1's remote-ahead
# gate show that commit f686b0af on origin/feat/1842-unify-prio-labels-bwj had already made the
# identical repair and said so in its own message. Nothing earlier could have seen it: that branch is
# PARKED, so there was no PR for the PR-shaped check to find, and nothing had closed the issue.
#
# SO THE FOURTH SIGNAL IS THE COMMIT MESSAGE, which is where a parked fix announces itself and the only
# place it does. The functions below are the pure half of that read -- the pattern, the two parses, and
# the report -- with the git calls in claim-issue.ps1 for the same reason the gh calls are: a suite
# cannot run them.
#
# ADVISORY BY CONSTRUCTION, like Get-TargetIssueWarnings and for the same reason (#1485): the claim is
# the OPENING of the work, so a false stop here costs the whole assignment. An issue can be legitimately
# named in a commit on a branch that does not fix it -- the same run that produced this measurement saw
# open-pr warn about four such mentions, all correct as context -- so this reports and never refuses.

function Get-IssueMentionPattern {
    <#
        .SYNOPSIS
            The POSIX extended regex that finds a commit message naming this issue, for `git log -E
            --grep=`. '' for a non-positive number, which the caller reads as "nothing to scan".

        .DESCRIPTION
            THREE SPELLINGS, BECAUSE THIS WORKFLOW WRITES ALL THREE and a pattern that knows only one
            misses the commit that matters most. #1853's own proposal was hash-only ('#<n>'), and the
            commit it was measured against is 'fix(1842): apply the parallel review findings', whose
            issue number is in the CONVENTIONAL COMMIT SCOPE with no hash at all -- so hash-only would
            have found that branch's prose and not its subject lines.

              - '#1853'   -- a body reference, which is how one branch cites an issue it is not named for
              - '(1853)'  -- the scope of 'type(scope): subject', which is how it cites the one it is
              - '/1853-'  -- the branch name inside a commit SUBJECT, which is the one shape a PARKED
                             branch always has: new-branch.ps1's own creation commit is
                             'park: fix/1853-parked-fix-scan (the branch files only)', and a branch that
                             never got further than being cut has no other commit to be found by.

            THE TRAILING CLASS IS WHAT KEEPS #18530 OUT. '([^0-9]|$)' requires the number to end where it
            ends, so a longer number that merely starts with these digits does not match -- the trap a
            bare '#1853' walks straight into, and it gets noisier as a tracker grows. There is
            deliberately no LEADING boundary beyond the three characters themselves: each one IS the
            boundary, and demanding another would drop '(#1853)'.

            NOT '\b': git's grep engines are POSIX, where '\b' works under the GNU implementation and is
            undefined elsewhere -- exactly the kind of thing that behaves on the machine it was written
            on. This lib is mirrored into every consumer's plugin cache, so "here" is not the only place
            it runs.

        .PARAMETER Issue
            The issue number. Non-positive -> ''.
    #>
    param([int]$Issue = 0)

    if ($Issue -le 0) { return '' }
    # The backtick escapes '$' for PowerShell's string parser only -- what reaches git is a literal '$',
    # the regex end anchor.
    return "(#|\(|/)$Issue([^0-9]|`$)"
}

function ConvertFrom-CommitScanLog {
    <#
        .SYNOPSIS
            The commits in a 'git log --format=%H%x1f%an%x1f%at%x1f%s' capture, as records with Sha,
            Author, AuthorEpoch and Subject. An EMPTY array for empty input or a capture carrying no
            readable line.

        .DESCRIPTION
            THE UNIT SEPARATOR (0x1F) IS THE FIELD DELIMITER, and that is the whole reason the format
            string is what it is: a commit subject is free text written by anybody with push access, and
            every printable delimiter a reader might reach for -- a tab, a pipe, a colon -- appears in
            real subjects in this repo. 0x1F cannot, because git strips control characters out of the
            subject line it produces.

            FOUR FIELDS SINCE #1878, AND THE TWO NEW ONES CARRY THE JUDGEMENT. The report used to print
            a sha and a subject and leave the reader to decide; the two facts that decision actually
            turns on -- WHO pushed it and HOW LONG AGO -- were one git format field away and neither was
            asked for. Measured September 11, 2026: a 'park:' commit by another account, three minutes
            old, was read for its content, found empty, and dismissed, while its author was mid-flight
            on the same issue. A park commit is empty BY DESIGN, so content is the one thing that cannot
            report that collision.

            A LINE WITHOUT ALL FOUR FIELDS IS SKIPPED rather than guessed at. git writes progress and
            hints to stderr, and a caller that did not discard it would otherwise turn one of those lines
            into a commit with no sha. Same treatment Get-AssigneeLogins gives a record with no login,
            and for the same reason: this runs inside the step that OPENS an assignment, where an
            unhandled parse is a session that never starts.

            THE SUBJECT IS LAST, AND THE EPOCH IS VALIDATED, because two of these four fields are free
            text. The count on the split keeps everything after the third separator in the subject, so a
            subject may hold anything at all. An author NAME may in principle hold a separator too, and
            that is the one shape that would shift the fields -- so the epoch is read only when it is
            digits, and a shifted line therefore reports an age this function declines to state (0)
            rather than a wrong one. The sha is unaffected either way.

            NEITHER FREE FIELD IS STRIPPED HERE. The caller prints them and the caller runs them through
            Format-ForConsole, which keeps the one control-character policy in one place instead of two.

        .PARAMETER Text
            The capture, as one string or as the caller's joined line array.
    #>
    param([string]$Text)

    if (-not $Text -or -not $Text.Trim()) { return @() }

    # [string[]] IS LOAD-BEARING, NOT DECORATION. The overload that takes a count is
    # Split(String[], Int32, StringSplitOptions), and PowerShell's @() builds an Object[] -- which binds
    # to no overload at all. It does not fail at this line either: 5.1 reports it as an ArgumentException
    # at the `return` below, which sends a reader looking at the wrong statement entirely. The [char]
    # overload is not the way out: it takes no count, so a subject containing a further separator would
    # split into an extra field and lose its tail.
    $sep = [string[]]@([string][char]0x1F)
    # List[psobject] AND NOT List[object], WHICH IS A 5.1 TRAP RATHER THAN A PREFERENCE. Windows
    # PowerShell 5.1 throws ArgumentException ("argument types do not match") when the array
    # subexpression @() wraps a List[object] -- whatever the list actually holds, a string included --
    # and it reports the fault at the `return @($records)` line, which sends a reader looking at the
    # wrong statement entirely. List[psobject] and List[string] both wrap cleanly, which is why the
    # three sibling functions in this file never met it. Measured here, 5.1.26100.9444.
    $records = New-Object 'System.Collections.Generic.List[psobject]'
    foreach ($line in ($Text -split "`r?`n")) {
        if (-not $line -or -not $line.Trim()) { continue }
        $parts = $line.Split($sep, 4, [System.StringSplitOptions]::None)
        if ($parts.Count -lt 4) { continue }
        $sha = $parts[0].Trim()
        if (-not $sha) { continue }
        $epochText = $parts[2].Trim()
        # DIGITS OR NOTHING. %at is git's own author date in seconds, so anything else arriving here is
        # a line whose fields have shifted -- and an age printed off a shifted field is exactly the kind
        # of confident wrong fact this report was repaired to stop producing. 0 is the caller's signal
        # to say the age is unknown.
        $epoch = 0L
        if ($epochText -match '^\d+$') { $epoch = [long]$epochText }
        $records.Add([pscustomobject]@{
            Sha         = $sha
            Author      = $parts[1].Trim()
            AuthorEpoch = $epoch
            Subject     = $parts[3].Trim()
        }) | Out-Null
    }
    return @($records)
}

function Format-CommitAge {
    <#
        .SYNOPSIS
            'three minutes ago' for a number of seconds. 'at an unknown time' for a non-positive or
            unreadable one.

        .DESCRIPTION
            THE AGE IS HALF OF WHAT #1878 ADDED, and it is a separate function because it is the half
            with no git in it. A reader deciding whether somebody is mid-flight on their issue reads
            'three minutes ago' and 'four months ago' completely differently, and neither is derivable
            from a sha.

            COARSE ON PURPOSE. One unit, no decimals, largest that fits: the question this answers is
            'is this live?', which nothing finer than a unit ever changes. Days stop at 60 rather than
            running to 'ninety days ago', because past two months the exact count has stopped carrying
            any decision.

            A NEGATIVE AGE IS NOT AN ERROR, and it is the one case worth naming: a commit authored on a
            machine whose clock runs ahead arrives in the future, which is a fact about clocks rather
            than about the commit. It reads as 'just now' -- the honest end of the range, and the one
            that keeps a live collision from printing as something ancient.

        .PARAMETER Seconds
            Seconds elapsed since the commit was authored.
    #>
    param([long]$Seconds = 0)

    if ($Seconds -lt 0) { $Seconds = 0 }
    $unit = $null
    $count = 0
    if ($Seconds -lt 60) { return 'just now' }
    elseif ($Seconds -lt 3600) { $count = [long][math]::Floor($Seconds / 60); $unit = 'minute' }
    elseif ($Seconds -lt 86400) { $count = [long][math]::Floor($Seconds / 3600); $unit = 'hour' }
    elseif ($Seconds -lt 5184000) { $count = [long][math]::Floor($Seconds / 86400); $unit = 'day' }
    elseif ($Seconds -lt 31536000) { $count = [long][math]::Floor($Seconds / 2592000); $unit = 'month' }
    else { $count = [long][math]::Floor($Seconds / 31536000); $unit = 'year' }

    $plural = if ($count -eq 1) { '' } else { 's' }
    return "$count $unit$plural ago"
}

function Test-SelfAuthored {
    <#
        .SYNOPSIS
            $true when a commit's author name is one of the names THIS checkout commits or claims under.

        .DESCRIPTION
            THE COMPARISON IS AGAINST THE GIT AUTHOR NAME, NOT THE GITHUB LOGIN, and that is the whole
            reason this is not a one-line -eq at the call site. What the scan reads is '%an' -- what git
            wrote into somebody's commit -- so the only apples-to-apples question is whether THIS
            checkout would have written the same thing. A repo whose user.name is a display name ('Ada
            Lovelace') never matches its own login, so comparing against the login alone would report
            every one of that person's own parked commits as somebody else's.

            BOTH NAMES ARE ACCEPTED for the same reason in the other direction: on a split checkout
            (#1315) the claim is made under the git name, and on an ordinary one the two agree, so a
            match on either is a match. GitHub logins are case-insensitive and a display name typed
            twice is not reliably cased either, so the comparison is too.

            AN EMPTY SELF IS NOT A MATCH, AND NOT A MISMATCH EITHER. With no name to compare against
            there is no question to answer, so this returns $true -- which is the caller's 'say nothing'
            rather than its 'somebody else'. A check that cannot measure must not print a verdict, which
            is the same rule the scan's closing lines have carried since #1853.

        .PARAMETER Author
            The commit's author name, as git wrote it.

        .PARAMETER SelfNames
            The names this checkout answers to -- normally git config user.name and the claiming login.
    #>
    param(
        [string]$Author = '',
        [AllowNull()][string[]]$SelfNames = @()
    )

    $mine = @(@($SelfNames) | Where-Object { $_ -and ([string]$_).Trim() } | ForEach-Object { ([string]$_).Trim() })
    if ($mine.Count -eq 0) { return $true }
    $them = ([string]$Author).Trim()
    if (-not $them) { return $true }
    foreach ($name in $mine) { if ($them -ieq $name) { return $true } }
    return $false
}

function Get-ContainingBranchNames {
    <#
        .SYNOPSIS
            The branch names in a 'git branch -a --contains <sha>' (or a plain 'git branch -a', same
            output shape -- issue #2018's fifth signal reads every branch off the trunk, not only the
            ones a commit walk resolved) capture, cleaned and with the caller's own refs dropped. An
            EMPTY array when nothing survives.

        .DESCRIPTION
            NAMED FOR ITS FIRST CALLER; SERVES BOTH SHAPES because git prints one branch per line the
            same way whether the command was scoped to a commit or not, and every piece of cleaning
            below (markers, 'remotes/', a symbolic ref, a detached HEAD, the exclusions, the
            local/remote fold) is about the LISTING'S shape, never about how it was scoped. A second
            function repeating this cleaning for the unscoped form would be the exact duplication this
            repo's refactoring rule exists to catch.

            WHAT IT DROPS, AND WHY EACH ONE WOULD BE NOISE:

              - THE MARKERS. '* ' is the checked-out branch and '+ ' is one held by another worktree;
                both are decoration on the name rather than part of it.
              - 'remotes/'. git prints a remote branch as 'remotes/origin/foo' HERE and as 'origin/foo'
                everywhere else in this workflow. The short spelling is the one a reader can paste.
              - A SYMBOLIC REF ('origin/HEAD -> origin/main'). It points at a branch already in the list,
                so keeping it names the same branch twice under a name nobody checks out.
              - A DETACHED HEAD ('(HEAD detached at abc1234)'). Not a branch, and the parenthesis is how
                git says so even where the words inside it are translated.
              - -Exclude, which the caller fills with the trunk and the CURRENT branch. The trunk because
                the log that produced the sha already excluded it, so a match there is not parked work;
                the current branch because on a resume the session's OWN commits name the issue, and
                reporting a session's work back to it as somebody else's is the fastest way to teach it
                to stop reading this warning.
              - A LOCAL BRANCH WHOSE OWN REMOTE-TRACKING TWIN IS ALSO LISTED. `git branch -a --contains`
                names both 'feat/x' and 'origin/feat/x' when a checkout holds a local copy of a parked
                branch, and they are one piece of work, not two -- so counting both would inflate the
                one number this report exists to give ("how many places is this already being worked").
                The REMOTE spelling is the one kept, because it is the address that is true for anybody
                reading over your shoulder; a branch that exists only locally keeps its own name, having
                no twin to fold into.

            SORTED AND DEDUPED, so two runs on one repo print the same line in the same order -- a
            warning a reader cannot diff against the last one is a warning they read once.

        .PARAMETER Text
            The capture, as one string or as the caller's joined line array.

        .PARAMETER Exclude
            Branch names to drop, in the short spelling ('main', 'origin/main', 'fix/x'). Compared
            CASE-SENSITIVELY, because git refs are: 'Main' and 'main' are two branches.
    #>
    param(
        [string]$Text,
        [AllowNull()][string[]]$Exclude = @()
    )

    if (-not $Text -or -not $Text.Trim()) { return @() }
    $drop = @(@($Exclude) | Where-Object { $_ -and ([string]$_).Trim() } | ForEach-Object { ([string]$_).Trim() })

    $names = New-Object System.Collections.Generic.List[string]
    foreach ($line in ($Text -split "`r?`n")) {
        $name = ([string]$line).Trim()
        if (-not $name) { continue }
        $name = ($name -replace '^[*+]\s*', '').Trim()
        if (-not $name) { continue }
        if ($name.StartsWith('(')) { continue }
        if ($name -match '\s->\s') { continue }
        if ($name.StartsWith('remotes/')) { $name = $name.Substring('remotes/'.Length).Trim() }
        if (-not $name) { continue }
        if ($drop -ccontains $name) { continue }
        if (-not $names.Contains($name)) { $names.Add($name) | Out-Null }
    }

    # THE LOCAL/REMOTE FOLD, AFTER the whole list is known -- it cannot be decided one line at a time,
    # because git prints the local copy before the remote one and the twin is not yet in hand. Only a
    # 'remotes/' entry can be a twin, which is why the suffix is matched against the cleaned list rather
    # than against the raw text: 'origin/feat/x' folds 'feat/x' away, and a remote called anything else
    # ('upstream/feat/x') folds nothing, because a local branch tracking a second remote is a case this
    # cannot tell apart from two unrelated branches sharing a name.
    $remoteSuffixes = @{}
    foreach ($n in $names) {
        if ($n -match '^origin/(.+)$') { $remoteSuffixes[$Matches[1]] = $true }
    }
    $folded = @($names | Where-Object { -not $remoteSuffixes.ContainsKey($_) })

    return @($folded | Sort-Object)
}

function Get-ForeignParkedCommit {
    <#
        .SYNOPSIS
            The NEWEST of the scanned commits that this checkout did not write, or $null when every one
            of them is its own (or there is nothing to compare against).

        .DESCRIPTION
            THE VERDICT IS ITS OWN FUNCTION BECAUSE TWO CALLERS ASK IT. Format-ParkedFixReport prints
            the block, and claim-issue.ps1 needs the same answer for its closing line -- a run that
            prints 'ASK THEM BEFORE YOU WRITE ANYTHING' and then 'the work starts here' has told the
            reader both things and settled nothing. Deriving it twice, or scraping it back out of the
            printed lines, is how those two would drift apart.

            NEWEST FIRST IS THE CALLER'S ORDER, NOT AN ASSUMPTION MADE HERE. The findings arrive in git
            log's own order, so the first one that fails the self test is the newest that does. Nothing
            is re-sorted: an epoch is a field this function is told, and a commit can carry any date its
            author's machine claimed.

            A FINDING WITH NO SURVIVING BRANCH IS SKIPPED, the same one Format-ParkedFixReport drops --
            a commit whose every branch was excluded is the session's own work, and the verdict must
            agree with the listing about which commits are even in the report.

        .PARAMETER Findings
            The scan's records, newest first.

        .PARAMETER SelfNames
            The names this checkout commits and claims under. Empty means no verdict -- see
            Test-SelfAuthored.
    #>
    param(
        [AllowNull()][object[]]$Findings = @(),
        [AllowNull()][string[]]$SelfNames = @()
    )

    foreach ($f in @($Findings)) {
        if (-not $f -or -not $f.PSObject.Properties['Branches']) { continue }
        $branches = @(@($f.Branches) | Where-Object { $_ })
        if ($branches.Count -eq 0) { continue }
        $author = if ($f.PSObject.Properties['Author']) { ([string]$f.Author).Trim() } else { '' }
        if (Test-SelfAuthored -Author $author -SelfNames $SelfNames) { continue }
        return [pscustomobject]@{
            Sha         = if ($f.PSObject.Properties['Sha']) { [string]$f.Sha } else { '' }
            Author      = $author
            AuthorEpoch = if ($f.PSObject.Properties['AuthorEpoch']) { [long]$f.AuthorEpoch } else { 0L }
            Branch      = [string]$branches[0]
        }
    }
    return $null
}

function Format-ParkedFixReport {
    <#
        .SYNOPSIS
            The warning lines for the off-trunk commits naming this issue. An EMPTY array when there are
            none, which is the caller's signal to print nothing at all.

        .DESCRIPTION
            GROUPED BY BRANCH, BECAUSE THE BRANCH IS WHAT THE READER ACTS ON. A commit-first listing
            repeats the branch name under every commit and buries the one fact that decides what happens
            next -- how many places this issue is already being worked, and which. A commit appearing on
            two branches is listed under both: that is not duplication, it is the answer to "which of
            these do I look at", and both are true.

            A FINDING WHOSE BRANCHES WERE ALL EXCLUDED is dropped HERE rather than printed as a commit
            floating in no branch. The caller hands in what it measured; the decision about what is worth
            saying stays in the half a suite can hold.

            CAPPED AT -MaxCommitsPerBranch, and the cap is what keeps this a warning rather than a wall.
            A branch cut for this issue writes its number into EVERY commit subject -- 'fix(1853): ...'
            is the convention -- so a week-old branch matches thirty times and would push the closing
            advice off the screen it was written for. The overflow line names the count, so nothing is
            silently hidden; the reader who wants all of them has the branch name and one git command.

            EACH COMMIT CARRIES ITS AUTHOR AND ITS AGE, AHEAD OF ITS SUBJECT (#1878). The order is the
            order the decision is made in: which commit, whose, how fresh, and only then what it says.
            The subject comes last because it is the field that misled -- a 'park:' commit is empty by
            design, so a reader told to judge by content reads a live collision as nothing at all.

            AND WHERE THE NEWEST OF THEM IS NOT THIS CHECKOUT'S OWN, THAT IS SAID AS A VERDICT rather
            than left in the listing for a reader to assemble. Chris's own test for a locked door is a
            different account plus a branch that already exists; the second half is the premise of this
            whole scan, so the first half decides it. The verdict is refusal-SHAPED and refuses nothing,
            which is not a hedge but the precision of the measurement: this scan matches any commit
            NAMING the issue, and a colleague mentioning #N in a commit of their own is both ordinary and
            correct. A block there would be wrong far more often than right, and a claim that blocks
            costs the whole assignment (#1485).

            IT SAYS WHAT IT DOES NOT KNOW, in the closing lines, because this check cannot tell a fix
            from a mention and must not sound as though it can. The reader's next act is to look at the
            branch; the warning's whole job is to make that cost one command instead of a whole
            assignment.

            THE STALENESS NOTE IS NOT HERE, deliberately. "I found nothing" and "I could not refresh the
            refs I looked at" are different sentences, and a failed fetch must not be able to read as a
            clean scan -- so the caller prints that one whether or not this returns anything.

        .PARAMETER Issue
            The issue being claimed, for the lead line.

        .PARAMETER Findings
            Records with Sha, Subject, Branches (a string array) and -- since #1878 -- Author and
            AuthorEpoch. Anything else is ignored, and a record missing the two new fields still prints:
            an age this run could not read is stated as unknown rather than guessed at.

        .PARAMETER MaxCommitsPerBranch
            How many commits to list under one branch before the overflow line. Below 1 is treated as 1:
            a branch worth naming is worth one example, and a cap of zero would print a branch with
            nothing under it.

        .PARAMETER SelfNames
            The names this checkout commits and claims under. Empty means the verdict is not attempted,
            because a comparison with nothing to compare against is not evidence of anything.

        .PARAMETER NowEpoch
            The moment to measure the ages against, in Unix seconds. Defaults to now; a caller passes it
            only to make the output reproducible, which is what lets a suite hold these lines.

        .OUTPUTS
            String[] -- the lines in print order, with no colour and no prefix. The caller writes them.
            The verdict block, when there is one, is the LAST thing in it.
    #>
    param(
        [int]$Issue = 0,
        [AllowNull()][object[]]$Findings = @(),
        [int]$MaxCommitsPerBranch = 3,
        [AllowNull()][string[]]$SelfNames = @(),
        [long]$NowEpoch = 0
    )

    $real = @(@($Findings) | Where-Object {
        $_ -and $_.PSObject.Properties['Branches'] -and (@(@($_.Branches) | Where-Object { $_ }).Count -gt 0)
    })
    if ($real.Count -eq 0) { return @() }
    $cap = if ($MaxCommitsPerBranch -lt 1) { 1 } else { $MaxCommitsPerBranch }
    # THE CALLER'S CLOCK, NOT EACH LINE'S. One reading for the whole report, so two commits a second
    # apart cannot print as two different ages, and so a suite can pin it.
    $now = if ($NowEpoch -gt 0) { $NowEpoch } else { [long][System.DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }

    # ORDERED, not a hashtable: PowerShell's plain @{} has no defined key order, so two runs over the
    # same repo would print the same branches in a different sequence and a reader could not diff one
    # warning against the last.
    $byBranch = [ordered]@{}
    $foreign = Get-ForeignParkedCommit -Findings $real -SelfNames $SelfNames
    foreach ($f in $real) {
        $sha = ([string]$f.Sha)
        $short = if ($sha.Length -gt 8) { $sha.Substring(0, 8) } else { $sha }
        $subject = if ($f.PSObject.Properties['Subject']) { ([string]$f.Subject).Trim() } else { '' }
        $author = if ($f.PSObject.Properties['Author']) { ([string]$f.Author).Trim() } else { '' }
        $epoch = if ($f.PSObject.Properties['AuthorEpoch']) { [long]$f.AuthorEpoch } else { 0L }
        $who = if ($author) { $author } else { 'author unknown' }
        $when = if ($epoch -gt 0) { Format-CommitAge -Seconds ($now - $epoch) } else { 'at an unknown time' }
        foreach ($branch in @(@($f.Branches) | Where-Object { $_ })) {
            $key = [string]$branch
            if (-not $byBranch.Contains($key)) { $byBranch[$key] = (New-Object System.Collections.Generic.List[string]) }
            # ATTRIBUTION AHEAD OF SUBJECT (#1878) -- see the description. Who and when decide what
            # happens next; the subject is the field that read as empty while a colleague was mid-flight.
            $tail = if ($subject) { " -- $subject" } else { '' }
            $byBranch[$key].Add("$short  $who, $when$tail".TrimEnd()) | Out-Null
        }
    }

    $branchNames = @($byBranch.Keys | Sort-Object)
    $lines = New-Object System.Collections.Generic.List[string]
    $commitWord = if ($real.Count -eq 1) { 'commit' } else { 'commits' }
    $branchWord = if ($branchNames.Count -eq 1) { 'branch' } else { 'branches' }
    $lines.Add("parked-fix scan: #$Issue is named by $($real.Count) $commitWord on $($branchNames.Count) $branchWord off the trunk --") | Out-Null
    foreach ($branch in $branchNames) {
        $commits = @($byBranch[$branch])
        $lines.Add("  $branch") | Out-Null
        foreach ($c in @($commits | Select-Object -First $cap)) { $lines.Add("      $c") | Out-Null }
        if ($commits.Count -gt $cap) { $lines.Add("      ... and $($commits.Count - $cap) more naming #$Issue") | Out-Null }
    }
    $lines.Add('  A branch with no pull request is invisible to every other pickup check, so READ THOSE') | Out-Null
    $lines.Add('  COMMITS before you write anything. This cannot tell a fix from a mention and does not') | Out-Null
    $lines.Add('  claim to -- the claim stands either way.') | Out-Null
    if ($foreign) {
        $foreignWhen = if ($foreign.AuthorEpoch -gt 0) { Format-CommitAge -Seconds ($now - [long]$foreign.AuthorEpoch) } else { 'at an unknown time' }
        $lines.Add('') | Out-Null
        $lines.Add("  NOT YOURS: the newest of those commits was written by '$($foreign.Author)', $foreignWhen, on") | Out-Null
        $lines.Add("  $($foreign.Branch)") | Out-Null
        $lines.Add('  That is the locked-door shape -- a different account, and a branch that already exists --') | Out-Null
        $lines.Add('  reaching you through the branch instead of through the assignee field, where nothing would') | Out-Null
        $lines.Add('  have reported it. ASK THEM BEFORE YOU WRITE ANYTHING.') | Out-Null
        # THE ONE KEY THIS DOOR HAS, named where the door is read (#2394), and above the closing warning
        # so the verdict stays the last line. Without it a person resuming their own work from another
        # machine, under another of their accounts, had no route but asking themselves.
        $lines.Add("  If '$($foreign.Author)' is one of YOUR OWN accounts, declare it in DKJ_OWN_ACCOUNTS (your") | Out-Null
        $lines.Add("  ~/.claude/settings.json env block) and resume the branch with: claim-issue.ps1 $Issue -Tag -TakeOver") | Out-Null
        $lines.Add('  Do NOT settle this by reading the commit: a park commit is empty by design, so its') | Out-Null
        $lines.Add('  content is the one thing that cannot tell you whether somebody is mid-flight.') | Out-Null
    }
    return @($lines)
}

# --- THE FIFTH PICKUP SIGNAL: A BRANCH NAMED FOR THE SUBJECT, NOT THE NUMBER (issue #2018) --------
#
# THE FOURTH SIGNAL ABOVE STILL READS 'UNTOUCHED' IN ONE SHAPE: a branch cut for the subject rather
# than the number. new-branch.ps1's own creation commit is 'park: <branch> (the branch files only)',
# which names the BRANCH and nothing else -- so a branch called 'fix/asana-stage-letter-codes' writes
# none of the three spellings Get-IssueMentionPattern looks for, on any commit it ever carries, however
# many more it grows. Measured September 15, 2026: claiming #2016 read clean -- open, unassigned, no
# rival PR, the fourth-signal scan silent -- while origin/fix/asana-stage-letter-codes already carried
# a parked, independent implementation of the same repair. Every one of the four signals above misses
# this by construction, because all four read either the tracker or a commit's CONTENT, and this
# branch's only trace of the issue is its own NAME.
#
# SO THE FIFTH SIGNAL IS THE ISSUE'S OWN TITLE, matched against every branch name off the trunk rather
# than against commit messages naming a number. It is weaker evidence than the fourth signal and is
# worded as such: a shared word is a coincidence a numbered mention cannot be, so this never joins the
# fourth signal's 'NOT YOURS' verdict and never sets $foreignParked -- it prints its own, separately
# hedged block. #2018's own text: "the scan's warn-never-refuse shape is unchanged: a name collision is
# weaker evidence than a number, not stronger."

function Get-SignificantWords {
    <#
        .SYNOPSIS
            The lowercase, deduplicated SIGNIFICANT words in a piece of free text -- an issue title or
            a branch's own slug -- for the title/branch-name overlap check (issue #2018). An EMPTY
            array for text with none.

        .DESCRIPTION
            THREE FILTERS, EACH THERE BECAUSE THE UNFILTERED FORM WAS MEASURED TOO NOISY TO USE
            (below). A word is kept only if it is at least $MinLength characters, is not on the
            built-in stop list of short/structural English words ('with', 'that', 'still', ...), and
            is not purely digits -- an issue number belongs to the fourth signal above, not this one,
            and letting it in here would have this scan rediscover exactly what that scan already
            reports, under a weaker verdict.

            SPLIT ON CAMELCASE TOO, not only on non-alphanumeric runs. An issue title routinely quotes
            an identifier verbatim -- 'Get-StageFromSectionName', 'AsanaStageMap' -- and a branch name
            never does (branch names are kebab-case by convention). Splitting only on punctuation would
            leave 'stagefromsectionname' as one token that can never match the branch words 'stage',
            'from', 'section', 'name' it was built out of; splitting the camelCase boundary first is
            what lets the two sides describe the same word the same way.

            THE THRESHOLD WAS MEASURED, NOT GUESSED (closing #2018's own "not measured" note). Run
            against this repo's branch history -- 21 branches off the trunk, matched against the 21
            issue titles behind them, 462 comparisons in total (scripts/tests/claim-issue.tests.ps1
            pins the corpus) -- with $MinLength at 4 and this stop list:

              MinSharedWords  self-hits (a branch vs. its OWN issue)  other cross-hits
                    1                        19                             27
                    2                        14                              3
                    3                         7                              0 (misses the real case too)

            2 is Get-TitleOverlapBranches' default for exactly this reason: it is the point where the
            three remaining cross-hits are themselves genuinely related work sharing a real word
            ('exit'+'code' between two exit-code issues, 'prio'+'labels' between two priority-label
            issues, 'update'+'plugins' between two update-plugins issues) rather than coincidence, and
            it is the last threshold that still catches the branch #2018 itself was measured against.

        .PARAMETER Text
            The free text to tokenize -- an issue title, or a branch's slug with its separators turned
            to spaces.

        .PARAMETER MinLength
            The shortest word kept, in characters. Below 4, common short words ('the', 'for', 'and')
            stop being filtered by the stop list alone and start matching by coincidence; 4 is what the
            measurement above was run at.
    #>
    param(
        [string]$Text = '',
        [int]$MinLength = 4
    )

    if (-not $Text -or -not $Text.Trim()) { return @() }

    # THE STOP LIST IS SHORT WORDS AND STRUCTURAL ENGLISH, NOT A GENERAL DICTIONARY. It exists to keep
    # sentence glue ('with', 'that', 'still') from being treated as a shared SUBJECT between two titles
    # that happen to both be sentences. It is not a grammar model and does not try to be one; the
    # $MinLength and $MinSharedWords floors below do the rest of the filtering the measurement needed.
    $stop = [System.Collections.Generic.HashSet[string]]::new(
        [string[]]@(
            'this','that','with','from','into','onto','over','under','also','only','both','each',
            'every','once','here','there','than','then','which','whose','does','doesnt','have',
            'about','off','again','further','more','most','other','some','such','same','very','will',
            'just','dont','your','their','them','they','while','after','before','still','and',
            'the','for','are','was','were','been','being','when','what','who','how','why','its','not',
            'nor','own','too','can','all','any','because','across','per'
        ),
        [System.StringComparer]::OrdinalIgnoreCase
    )

    # CAMELCASE SPLIT BEFORE PUNCTUATION SPLIT (see DESCRIPTION): a lower-to-upper transition ('eName')
    # and the end of an acronym run ('URLRecord' -> 'URL Record') both become a space, so 'StageMap'
    # and 'stage-map' tokenize to the same two words.
    $spaced = [regex]::Replace($Text, '([a-z0-9])([A-Z])', '$1 $2')
    $spaced = [regex]::Replace($spaced, '([A-Z]+)([A-Z][a-z])', '$1 $2')

    $words = New-Object System.Collections.Generic.List[string]
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($part in ($spaced -split '[^A-Za-z0-9]+')) {
        if (-not $part) { continue }
        $word = $part.ToLowerInvariant()
        if ($word.Length -lt $MinLength) { continue }
        if ($word -match '^[0-9]+$') { continue }
        if ($stop.Contains($word)) { continue }
        if ($seen.Add($word)) { $words.Add($word) | Out-Null }
    }
    return @($words)
}

function Get-BranchSlugWords {
    <#
        .SYNOPSIS
            A branch name's SIGNIFICANT words, with its type prefix and any leading issue number
            stripped first. An EMPTY array for a branch whose slug carries none.

        .DESCRIPTION
            THE PREFIX AND THE NUMBER ARE STRIPPED BEFORE TOKENIZING because neither describes the
            SUBJECT: 'fix/2016-compound-stage-code' and 'fix/asana-stage-letter-codes' should score
            identically against issue #2016's title, and a leading '2016' would not match a title's
            words anyway (Get-SignificantWords already drops pure-digit tokens) while the type prefix
            ('fix', 'feat', 'docs') is this workflow's own vocabulary, not the branch author's -- every
            branch has one, so leaving it in would inflate every comparison by one word nobody chose.

        .PARAMETER Branch
            The branch name, in the short form ('fix/2016-compound-stage-code' or
            'fix/asana-stage-letter-codes').
    #>
    param([string]$Branch = '')

    if (-not $Branch) { return @() }
    $slug = $Branch
    $slashIndex = $slug.IndexOf('/')
    if ($slashIndex -ge 0) { $slug = $slug.Substring($slashIndex + 1) }
    $slug = [regex]::Replace($slug, '^[0-9]+-', '')
    return @(Get-SignificantWords -Text ($slug -replace '[-_]', ' '))
}

function Get-TitleOverlapBranches {
    <#
        .SYNOPSIS
            The branches, from $Branches, whose OWN NAME shares at least $MinSharedWords significant
            words with $Title -- records with Branch and SharedWords (sorted). An EMPTY array when the
            title has no significant words, or none of the branches reach the threshold.

        .DESCRIPTION
            PURE, LIKE THE FOURTH SIGNAL'S OWN Get-ForeignParkedCommit -- this takes names in and
            returns a verdict, so the corpus measurement behind $MinSharedWords's default (2, see
            Get-SignificantWords) is something a suite can pin rather than something that only shows
            up as console noise on a live repo.

            $Branches IS EVERY BRANCH OFF THE TRUNK, not only the ones the fourth signal's commit scan
            already resolved -- that is the entire point: a branch this check exists for has NO commit
            naming the issue, so it never reaches that scan's containment loop at all. The caller
            builds $Branches from a plain 'git branch -a', cleaned the same way the fourth signal
            cleans its own 'git branch -a --contains' capture (Get-ContainingBranchNames serves both
            shapes -- see its own SYNOPSIS).

            SORTED BY BRANCH NAME, so two runs over an unchanged repo print the same order -- the same
            reason Format-ParkedFixReport sorts its own branch keys.

        .PARAMETER Title
            The issue's title, exactly as the tracker returned it.

        .PARAMETER Branches
            Branch names off the trunk, already cleaned and deduped (short form, no 'remotes/', no
            marker).

        .PARAMETER MinSharedWords
            The floor for a match. Measured at 2 (see Get-SignificantWords); below 1 is treated as 1,
            because a floor of 0 would match every branch against every title with any word in common
            with the trunk's own vocabulary.
    #>
    param(
        [string]$Title = '',
        [AllowNull()][string[]]$Branches = @(),
        [int]$MinSharedWords = 2
    )

    $titleWords = @(Get-SignificantWords -Text $Title)
    if ($titleWords.Count -eq 0) { return @() }
    $floor = if ($MinSharedWords -lt 1) { 1 } else { $MinSharedWords }
    $titleSet = [System.Collections.Generic.HashSet[string]]::new([string[]]$titleWords, [System.StringComparer]::OrdinalIgnoreCase)

    $results = New-Object System.Collections.Generic.List[psobject]
    foreach ($branch in @(@($Branches) | Where-Object { $_ -and ([string]$_).Trim() })) {
        $branchWords = @(Get-BranchSlugWords -Branch ([string]$branch))
        $shared = @($branchWords | Where-Object { $titleSet.Contains($_) })
        if ($shared.Count -ge $floor) {
            $results.Add([pscustomobject]@{ Branch = [string]$branch; SharedWords = @($shared | Sort-Object) }) | Out-Null
        }
    }
    return @($results | Sort-Object -Property Branch)
}

function Format-TitleOverlapReport {
    <#
        .SYNOPSIS
            The warning lines for branches off the trunk whose NAME shares words with this issue's
            title even though no commit on them names its NUMBER (issue #2018). An EMPTY array when
            there is nothing to say.

        .DESCRIPTION
            NEVER FOLDED INTO THE FOURTH SIGNAL'S VERDICT, deliberately. Format-ParkedFixReport's
            'NOT YOURS' block and this one report two different strengths of evidence -- a number in a
            commit message versus a word shared with a title -- and #2018's own text is explicit that
            widening the fourth signal to catch this case is "not the fix": "a name collision is weaker
            evidence than a number, not stronger." So this prints its own block, under its own hedges,
            and never sets the caller's $foreignParked.

            IT SAYS WHAT IT CANNOT TELL, same shape as Format-ParkedFixReport's own closing lines: a
            shared word is not proof of the same subject, only a reason to look before writing.

        .PARAMETER Issue
            The issue being claimed, for the lead line.

        .PARAMETER Title
            The issue's title, for context -- not printed verbatim here (the caller already printed it
            once, at claim time); kept as a parameter so a future caller printing this block on its own
            is not left to re-fetch it.

        .PARAMETER Overlaps
            Records from Get-TitleOverlapBranches: Branch and SharedWords.
    #>
    param(
        [int]$Issue = 0,
        [string]$Title = '',
        [AllowNull()][object[]]$Overlaps = @()
    )

    $real = @(@($Overlaps) | Where-Object { $_ -and $_.PSObject.Properties['Branch'] -and ([string]$_.Branch).Trim() })
    if ($real.Count -eq 0) { return @() }

    $lines = New-Object System.Collections.Generic.List[string]
    # THE NOUN, THE VERB AND THE PRONOUN SWITCH TOGETHER (issue #2070). Only $branchWord did, so the
    # two words agreeing with it stayed at the plural and the SINGULAR case -- the common one, and the
    # one #2018 itself measured -- printed '1 branch ... share words ... though no commit on them'. The
    # fourth signal's neighbouring lead line switches every word its counts govern ($commitWord,
    # $branchWord), which is what made this one read as unfinished rather than as house style. It is
    # the FIRST line of a warning whose whole argument is that the reader should go and look before
    # writing anything, and it is shipped plugin payload -- a consumer reads it with nothing to compare
    # it against.
    $isOne = ($real.Count -eq 1)
    $branchWord = if ($isOne) { 'branch' } else { 'branches' }
    $shareWord = if ($isOne) { 'shares' } else { 'share' }
    $themWord = if ($isOne) { 'it' } else { 'them' }
    $lines.Add("title-overlap scan: $($real.Count) $branchWord off the trunk $shareWord words with #$Issue's title, though no commit on") | Out-Null
    $lines.Add("  $themWord names the number --") | Out-Null
    foreach ($o in $real) {
        $words = @($o.SharedWords) -join ', '
        $lines.Add("  $($o.Branch)  -- shares: $words") | Out-Null
    }
    $lines.Add('  A SHARED WORD IS NOT A MATCHED NUMBER: this cannot tell "about the same thing" from') | Out-Null
    $lines.Add('  "happens to use the same word", so read the branch before you write anything, and') | Out-Null
    $lines.Add('  before you dismiss this.') | Out-Null
    return @($lines)
}

# --- THE SIXTH PICKUP SIGNAL: A SURFACED BRANCH MAY BE A PREREQUISITE, NOT A COMPETITOR (#2064) ----
#
# THE FIVE SIGNALS ABOVE ALL ASK ONE QUESTION, in five ways: is somebody else mid-flight on this work?
# State, assignees, a pull request, a commit naming the number, a branch named for the subject -- every
# one of them is about OWNERSHIP, and the fourth signal's verdict says so in as many words: ASK THEM
# BEFORE YOU WRITE ANYTHING.
#
# A BRANCH CAN BE IN YOUR WAY WITHOUT BEING A RIVAL. Measured September 16, 2026 (#2064): picking up
# #2051, the fourth signal found origin/fix/2048-closeout-repair-strategy and printed the ownership
# verdict. Read, that verdict dissolved -- the commit MENTIONED #2051 because it filed it, which this
# lib's own text calls "both ordinary and correct". What nothing named was the fact that mattered:
# #2051's subject, scripts/maintenance/measure-closeouts.ps1, existed ONLY on that branch. Every route
# to the issue ran through that branch landing first, so the real choice was to ship somebody else's
# parked branch, stack their 29 commits under this PR, or stop -- a blocking question for the owner,
# and not the question the verdict asked.
#
# WHY NO OTHER CHECK CAN CATCH IT. triage-inbound's "the subject does not exist" (#660) is about a name
# that names NOTHING; a subject sitting on an unmerged branch greps, opens, and has history, so it
# reads as present to every check while blocking the work exactly as hard as absence. And
# Get-TargetIssueWarnings resolves an issue to a pull request, which a parked branch has none of by
# design -- the same blind spot #1853 measured one axis over.
#
# TWO MEASUREMENTS, AND THE SECOND IS THE DECISIVE ONE. The WEIGHT of a surfaced branch -- how far
# ahead of the trunk it is -- separates 29 commits of unlanded work from a one-commit stray mention,
# which print as the same line today. The OVERLAP -- a path the issue's own text cites that is absent
# from the trunk and present on that branch -- is what turns "may be a prerequisite" into "is one".
#
# IT WEIGHS ONLY WHAT THE SCANS ABOVE ALREADY SURFACED, so a claim those two are silent about pays
# nothing at all, which is the ordinary run.

function Get-IssuePathCitations {
    <#
        .SYNOPSIS
            The repo-relative file paths an issue's own text cites -- deduped, in the order they first
            appear, capped at -MaxPaths. An EMPTY array when it cites none.

        .DESCRIPTION
            TOKENS, NOT ONE BIG REGEX OVER THE PROSE. The text is split on whitespace and on the
            characters that wrap a path in a body -- backticks, quotes, brackets, parentheses -- and
            each token is then tested whole. The anchored test is what keeps 'scripts/foo.bar.ps1' from
            being read as 'scripts/foo.bar', which is what an unanchored scan does with the very
            filenames this repo writes.

            A PATH NEEDS A DIRECTORY AND AN EXTENSION. Requiring the slash is what keeps an ordinary
            English sentence out of the result; requiring the extension is what keeps
            'DKJ-Solutions/dkj-marketplace' -- an owner/name citation, not a file -- out of it. The
            cost is stated rather than hidden: a file cited bare at the repo root ('README.md') is not
            collected, because nothing distinguishes it from a word with a full stop after it.

            URLS ARE STRIPPED BEFORE ANY OF THAT. A GitHub link carries a path-shaped tail
            ('.../blob/main/scripts/task/claim-issue.ps1') that would otherwise be collected and then
            tested against a tree it does not belong to -- and an issue body in this family is mostly
            links.

            THE BODY IS UNTRUSTED TEXT -- anybody who can open an issue writes it. The character class
            here is the bound: what comes out carries only [A-Za-z0-9_.-] and slashes, so nothing
            reaching a git argument list can hold an option-looking prefix, a newline or a quote. A
            leading '-' is refused for exactly that reason, '..' because a path escaping the tree is
            not a citation of it, and -MaxPaths because a body is as long as somebody cares to make it.

        .PARAMETER Text
            The issue body, as the tracker returned it.

        .PARAMETER MaxPaths
            How many distinct paths to collect. Below 1 is treated as 1. The caller spends one git read
            per BRANCH only for the paths the trunk turns out to lack, but the first read passes every
            path at once, and an unbounded argument list is the thing that breaks rather than slows.

        .OUTPUTS
            String[] -- repo-relative paths, forward slashes, first-seen order.
    #>
    param(
        [AllowNull()][string]$Text = '',
        [int]$MaxPaths = 8
    )

    if (-not $Text) { return @() }
    $cap = if ($MaxPaths -lt 1) { 1 } else { $MaxPaths }

    # Scheme-relative ('//host/...') as well as 'https://', because both are links and neither is a
    # path in this tree.
    $stripped = [regex]::Replace([string]$Text, '(?i)(?:[a-z][a-z0-9+.-]*:)?//\S+', ' ')

    $results = New-Object System.Collections.Generic.List[string]
    $seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    foreach ($raw in ([regex]::Split($stripped, '[\s`"()\[\]{}<>,;:|*'']+'))) {
        if (-not $raw) { continue }
        # Sentence punctuation clings to a path in prose. Trimmed AFTER the split, because '.' is also
        # the character the extension test needs and the split must not eat it mid-token.
        $token = ([string]$raw).Trim().TrimEnd('.', '!', '?')
        if (-not $token -or $token.Length -gt 200) { continue }
        if ($token.StartsWith('-') -or $token.StartsWith('/')) { continue }
        if ($token.Contains('..')) { continue }
        if ($token -cnotmatch '^(?:[A-Za-z0-9_.-]+/)+[A-Za-z0-9_.-]+\.[A-Za-z0-9]{1,6}$') { continue }
        if ($seen.Add($token)) {
            $results.Add($token) | Out-Null
            if ($results.Count -ge $cap) { break }
        }
    }
    return @($results)
}

function Get-LsTreePaths {
    <#
        .SYNOPSIS
            The paths in a `git ls-tree` capture -- the field after the TAB on each entry line. An
            EMPTY array for empty or unrecognisable output.

        .DESCRIPTION
            THE PARSE IS ITS OWN FUNCTION BECAUSE THE PARSE IS WHERE THE TRAP IS, the same reasoning
            ConvertFrom-CommitScanLog carries two signals up. ls-tree answers by OMISSION: a pathspec
            that is not in the tree simply does not appear, and the exit code is 0 either way -- so the
            caller's whole verdict is "which of the paths I asked for came back", and reading that off
            the text is the half a suite can hold.

            THE TAB IS THE ONLY SEPARATOR THAT COUNTS. Everything before it is mode, type and sha,
            separated by spaces; the path follows the tab and may itself contain spaces. Splitting on
            whitespace would truncate exactly the paths that are hardest to notice going wrong.

            A QUOTED PATH IS UNQUOTED, not skipped. git quotes an entry containing a special character,
            which no path Get-IssuePathCitations can produce ever needs -- but a path that came back and
            was read as absent is the one error this function must not make, so the quotes come off and
            the value stands.

        .PARAMETER Text
            The raw capture, newline-joined.

        .OUTPUTS
            String[] -- one path per entry line, in git's own order.
    #>
    param([AllowNull()][string]$Text = '')

    if (-not $Text) { return @() }
    $paths = New-Object System.Collections.Generic.List[string]
    foreach ($line in ([string]$Text -split "`r?`n")) {
        if (-not $line) { continue }
        $tab = $line.IndexOf("`t")
        if ($tab -lt 0) { continue }
        $path = $line.Substring($tab + 1).Trim()
        if (-not $path) { continue }
        if ($path.Length -gt 1 -and $path.StartsWith('"') -and $path.EndsWith('"')) {
            $path = $path.Substring(1, $path.Length - 2)
        }
        $paths.Add($path) | Out-Null
    }
    return @($paths)
}

function Format-PrerequisiteReport {
    <#
        .SYNOPSIS
            The lines weighing the branches the scans above surfaced, and naming any that carries a
            path this issue cites and the trunk does not. An EMPTY array when nothing was surfaced,
            which is the caller's signal to print nothing at all.

        .DESCRIPTION
            IT PRINTS EVEN WHEN IT FINDS NO DEPENDENCY, unlike the two reports above it, and that is
            the point rather than an oversight. The weight is the cheap half and it is never nothing: a
            branch 29 commits ahead and a branch carrying one stray mention print as the same line in
            the fourth signal's listing, and #2064's whole cost was working out which of the two was in
            front of it.

            THREE ENDINGS, AND EACH SAYS WHAT THIS RUN ACTUALLY ASKED. A prerequisite found; every
            cited path already on the trunk; or a body citing no path at all, where the overlap
            question could not be asked and the weight is all there is. Collapsing the last two --
            printing "not a dependency" where nothing was tested -- is the failure this signal exists to
            remove, one layer in: a check that cannot tell silence from a clean answer teaches a reader
            to trust the wrong one.

            ADVISORY, LIKE EVERY SIGNAL IN THIS FAMILY. A path missing from the trunk is strong evidence
            and still not proof of an ordering: the branch may be about to be abandoned, the file may be
            about to move, and the issue may be repairable without it. A claim that blocks costs the
            whole assignment (#1485), so this names the question and hands it over. Where it is a real
            dependency the decision is the owner's -- shipping somebody else's parked branch first is
            not a call a pickup check gets to make.

        .PARAMETER Issue
            The issue being claimed, for the lead line and the verdict.

        .PARAMETER Branches
            Records with Branch, Ahead (commits ahead of the trunk; -1 where it could not be read) and
            OnlyThere (the cited paths present there and absent from the trunk).

        .PARAMETER CitedPathCount
            How many paths the issue's text cited -- 0 meaning the overlap question was never asked.
            Passed rather than derived from OnlyThere, because "cited nothing" and "cited paths that are
            all on the trunk" are the two endings that must not read alike.

        .PARAMETER TrunkLabel
            The ref the weights were measured against, named in full: a reader who sees '29 commits
            ahead' with no ref cannot tell whether a stale local trunk inflated it.

        .PARAMETER MaxPathsPerBranch
            How many paths to list under one branch before the overflow line. Below 1 is treated as 1.

        .OUTPUTS
            String[] -- the lines in print order, no colour and no prefix. The caller writes them.
    #>
    param(
        [int]$Issue = 0,
        [AllowNull()][object[]]$Branches = @(),
        [int]$CitedPathCount = 0,
        [string]$TrunkLabel = 'the trunk',
        [int]$MaxPathsPerBranch = 4
    )

    $real = @(@($Branches) | Where-Object { $_ -and $_.PSObject.Properties['Branch'] -and ([string]$_.Branch).Trim() })
    if ($real.Count -eq 0) { return @() }
    $cap = if ($MaxPathsPerBranch -lt 1) { 1 } else { $MaxPathsPerBranch }
    $trunk = if ([string]$TrunkLabel) { [string]$TrunkLabel } else { 'the trunk' }

    $withPaths = @($real | Where-Object {
        $_.PSObject.Properties['OnlyThere'] -and (@(@($_.OnlyThere) | Where-Object { $_ }).Count -gt 0)
    })

    $lines = New-Object System.Collections.Generic.List[string]
    # SINGULAR AND PLURAL ARE BOTH WRITTEN OUT rather than hung off a count and an 's'. These lines are
    # the ones a reader acts on, and 'all 1 path names is' is the register in which a check stops being
    # believed -- the same reason Format-CommitAge spells its own units instead of printing a number.
    $branchWord = if ($real.Count -eq 1) { 'branch' } else { 'branches' }
    $branchPhrase = if ($real.Count -eq 1) { 'the branch named above' } else { "the $($real.Count) branches named above" }
    $lines.Add("branch-weight scan: $branchPhrase, measured against $trunk --") | Out-Null
    foreach ($b in $real) {
        $ahead = if ($b.PSObject.Properties['Ahead']) { [int]$b.Ahead } else { -1 }
        $weight = if ($ahead -lt 0) { 'ahead count unreadable' }
                  elseif ($ahead -eq 0) { "0 commits ahead -- already on $trunk" }
                  elseif ($ahead -eq 1) { '1 commit ahead' }
                  else { "$ahead commits ahead" }
        $lines.Add("  $([string]$b.Branch)  -- $weight") | Out-Null
        $only = @(@($b.OnlyThere) | Where-Object { $_ })
        foreach ($p in @($only | Select-Object -First $cap)) {
            $lines.Add("      $p  -- here, and NOT on $trunk") | Out-Null
        }
        if ($only.Count -gt $cap) {
            $lines.Add("      ... and $($only.Count - $cap) more that $trunk does not carry") | Out-Null
        }
    }

    $lines.Add('') | Out-Null
    if ($withPaths.Count -gt 0) {
        # AGREEMENT HERE TOO, and this ending is the one that most needs it: more than one branch can
        # carry a missing path, and one branch can carry several. DISTINCT paths, because the same file
        # sitting on two branches is one file the trunk lacks, not two.
        $prereqPaths = @($withPaths | ForEach-Object { @(@($_.OnlyThere) | Where-Object { $_ }) } | Select-Object -Unique)
        $filePhrase = if ($prereqPaths.Count -eq 1) { 'a file that exists' } else { "$($prereqPaths.Count) files that exist" }
        $wherePhrase = if ($withPaths.Count -eq 1) { 'a branch above' } else { "$($withPaths.Count) branches above" }
        $thosePhrase = if ($withPaths.Count -eq 1) { 'that branch' } else { 'those branches' }
        $lines.Add("PREREQUISITE, NOT A COMPETITOR: #$Issue names $filePhrase only on $wherePhrase, so every") | Out-Null
        $lines.Add("route to this issue runs through $thosePhrase landing first. The ownership verdict asks") | Out-Null
        $lines.Add('whether somebody is mid-flight on the same work; this asks whether YOUR route runs through') | Out-Null
        $lines.Add('theirs, and the two have different answers -- a branch you have to build ON is not a branch') | Out-Null
        $lines.Add('you are racing.') | Out-Null
        $lines.Add("That ordering is the OWNER'S call, not this check's and not yours: shipping their parked") | Out-Null
        $lines.Add('branch first, stacking your work on top of it, and waiting are three answers with three') | Out-Null
        $lines.Add('different costs. ASK BEFORE YOU BUILD ON IT OR AROUND IT.') | Out-Null
    }
    elseif ($CitedPathCount -gt 0) {
        $pathPhrase = if ($CitedPathCount -eq 1) { "the one path #$Issue names is" } else { "all $CitedPathCount paths #$Issue names are" }
        $themIt = if ($real.Count -eq 1) { 'it as a collision' } else { 'them as collisions' }
        $lines.Add("Not a dependency, as far as this can see: $pathPhrase already on $trunk, so your") | Out-Null
        $lines.Add("route to this issue does not run through the $branchWord above -- read $themIt,") | Out-Null
        $lines.Add('which is what the verdicts above are for. A branch far ahead is still a body of unlanded') | Out-Null
        $lines.Add('work, and this tested only the files the issue itself names.') | Out-Null
    }
    else {
        $lines.Add("The weight is all this can say: #$Issue's own text cites no file path, so there was nothing to") | Out-Null
        $lines.Add("hold against $trunk and the overlap question was never asked. A branch far ahead is a body of") | Out-Null
        $lines.Add('unlanded work rather than a stray mention -- whether YOUR route runs through it is the') | Out-Null
        $lines.Add('question, and this run could not ask it.') | Out-Null
    }
    return @($lines)
}

# --- THE CLAIM TAG -- A SECOND CLAIM PRIMITIVE, FOR A SWEEP (issue #2243) -------------------------
#
# EVERYTHING ABOVE CLAIMS BY WRITING AN ASSIGNEE, AND THAT IS THE RIGHT CLAIM FOR ONE SESSION PICKING
# UP ONE ISSUE. It stops being the right one the moment SEVERAL MACHINES work one backlog at once,
# which is what a sweep is, and it fails on both halves:
#
#   THE WRITE CANNOT NAME THE MACHINE. Two checkouts authenticated as the same account write the same
#   assignee, and neither can tell its own claim from the other's afterwards. The orchestrator body
#   names this case in so many words -- "where both sessions run under one account the assignee cannot
#   name the machine" -- and a sweep is exactly where it stops being hypothetical: three accounts over
#   six machines means two machines share a name by construction.
#
#   AND THE READ REFUSES WORK THAT IS FREE. Get-ClaimVerdict's 'taken' is correct for a pickup and
#   wrong for a sweep: an assignee put on an issue months ago by the colleague who owns the ticket is
#   not a worker mid-flight. Measured on the BWJ board, September 17, 2026: three of fourteen open
#   issues carried such a name, and a claim test reading the assignee would have skipped those three
#   for good while they were the ordinary work of that round.
#
# SO THE SWEEP CLAIMS WITH A TAG: 'hostname/account', written as a MARKER COMMENT on the issue. The
# hostname names the machine, the account names who a second session reads as the comment's author, and
# the pair is what neither half is alone -- measured September 17, 2026 (#701): two accounts shared the
# hostname DAVE-KOK-BWJ, and two machines shared the hostname DAVE under different accounts, so three
# sessions of that round produced an identical or ambiguous string from the hostname alone.
#
# THE ASSIGNEE IS STILL WRITTEN BESIDE IT. It is what the tracker's own views show, and a sweep that
# left every issue unassigned would read as an untouched backlog to anybody not reading comments. It is
# the SUPPLEMENT here rather than the claim, which is the whole inversion this section carries.
#
# AND THE WORD 'LANE' IS DELIBERATELY NOT USED. It already means a git worktree in this workflow
# (worktree-lane), and a sweep's tag is not a worktree: one machine sweeping serially has one checkout
# and many tags over time. The prompt this replaces called it a lane, which is the collision.
#
# THE MACHINE HALF NAMES THE CHECKOUT TOO (#2836, #2838): 'hostname:checkout/account'. Measured
# October 5, 2026, twice in one afternoon: two sweeps ran on one machine under one account, in two
# checkouts, and wrote the identical tag 'DAVE/davekokbwj'. Each read the other's claim as 'mine', and
# in one consumer both built the same issue -- one shipped it while the other was running its gates.
# 'mine' is what the resume step turns on, so a tag two sessions share makes the race unlosable rather
# than settled. The checkout is the identity that survives exactly as long as the work does: a resume
# hours later runs in a NEW session in the SAME checkout, which is why it is not a per-session nonce.

function Get-CheckoutClaimId {
    <#
        .SYNOPSIS
            A short, stable id for one checkout -- the first 8 hex digits of the SHA-256 of its root
            path, lower-cased with forward slashes.

        .DESCRIPTION
            A HASH AND NOT THE PATH, because the tag is written into an issue comment on a tracker that
            may be public, and a checkout path carries the user's name. The id only has to tell apart
            the handful of checkouts one person keeps on one machine; 32 bits does that.

            NORMALISED BEFORE HASHING, so one checkout reached as 'C:\x\' and 'c:/x' is one id: case is
            folded (Windows paths are case-insensitive) and a trailing separator dropped. A worktree is
            its own checkout and gets its own id -- a lane is exactly where a parallel session runs.
            Folding case means two checkouts differing only by case on a case-sensitive filesystem share
            an id; that is accepted, and an alias of one checkout (a junction, an 8.3 name) reads as two.

        .PARAMETER Path
            The checkout's root. '' or $null gives ''.

        .OUTPUTS
            Eight lower-case hex digits, or '' when no path was given.
    #>
    param([AllowNull()][string]$Path)

    if (-not $Path -or -not $Path.Trim()) { return '' }
    $normal = $Path.Trim().Replace('\', '/').TrimEnd('/').ToLowerInvariant()
    if (-not $normal) { return '' }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { $bytes = $sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($normal)) } finally { $sha.Dispose() }
    (($bytes[0..3] | ForEach-Object { $_.ToString('x2') }) -join '')
}

function Get-ClaimTagRelation {
    <#
        .SYNOPSIS
            How another tag relates to this session's: the same, another checkout of this machine and
            account, an older tag of this machine and account that names no checkout, or somebody else.

        .DESCRIPTION
            ONLY FOR THE WORDS PRINTED BESIDE A 'held' VERDICT, NEVER FOR THE VERDICT ITSELF. Equality of
            the whole tag stays the one test of 'mine' everywhere in this lib; this tells the reader WHY
            an issue is held, because "held by DAVE:1a2b3c4d/x" looks like your own claim to the person
            whose machine DAVE is (#2836).

            'legacy' IS THE TRANSITION. A marker written before the checkout half existed names this
            machine and account and no checkout, so it may be this checkout's own claim or a parallel
            one's -- it is not 'mine' (that ambiguity is the defect), and the reader is told that
            -TakeOver resumes it when the branch is theirs.

        .OUTPUTS
            'same' | 'other-checkout' | 'legacy' | 'other'.
    #>
    param(
        [string]$Tag = '',
        [string]$Other = ''
    )

    $own = $Tag.Trim()
    $them = $Other.Trim()
    if ($own -and $own -ieq $them) { return 'same' }

    $split = {
        param([string]$Value)
        $slash = $Value.LastIndexOf('/')
        if ($slash -lt 0) { return $null }
        $machinePart = $Value.Substring(0, $slash)
        $colon = $machinePart.IndexOf(':')
        [pscustomobject]@{
            Machine  = $(if ($colon -ge 0) { $machinePart.Substring(0, $colon) } else { $machinePart })
            Checkout = $(if ($colon -ge 0) { $machinePart.Substring($colon + 1) } else { '' })
            Account  = $Value.Substring($slash + 1)
        }
    }
    $a = & $split $own
    $b = & $split $them
    if ($null -eq $a -or $null -eq $b) { return 'other' }
    if ($a.Machine -ine $b.Machine -or $a.Account -ine $b.Account) { return 'other' }
    if (-not $b.Checkout) { return 'legacy' }
    return 'other-checkout'
}

function Format-ClaimHolderNote {
    <#
        .SYNOPSIS
            The clause printed after a holder's tag when that tag is this machine's and account's but
            not this checkout's -- '' otherwise (Get-ClaimTagRelation).
    #>
    param(
        [string]$Tag = '',
        [string]$Holder = ''
    )

    switch (Get-ClaimTagRelation -Tag $Tag -Other $Holder) {
        'other-checkout' { ' -- another checkout on this machine, under this account: a parallel session, not yours to resume' }
        'legacy'         { ' -- an older tag of this machine and account that names no checkout: read its branch; if the work is yours, -TakeOver resumes it' }
        default          { '' }
    }
}

function Get-ClaimTag {
    <#
        .SYNOPSIS
            The tag this session claims under -- 'hostname:checkout/account' -- or an incomplete record
            saying which half is missing.

        .DESCRIPTION
            BOTH HALVES OR NOTHING, and the refusal that follows from an incomplete tag is the point.
            A tag missing its account is the ambiguous string #701 measured; a tag missing its hostname
            cannot tell two machines apart under one login. Either way the safe answer is to refuse the
            claim rather than to write a string that reads like a claim and settles nothing.

            THE ACCOUNT HALF IS THE GH ACCOUNT, NOT THE GIT NAME, and this is the one place in this lib
            where the two diverge on purpose. Resolve-ClaimAccount answers "who should own this issue"
            and picks the git name, because the commits are the half nothing can rewrite. This answers
            "what will another session read as the AUTHOR of my comment", and gh writes the comment as
            the gh account -- so a tag carrying the git name on a split checkout would disagree with the
            metadata beside it, which is the ambiguity the tag exists to remove.

            THE COMPARISON IS CASE-INSENSITIVE AND THE STORED FORM IS AS READ. A hostname arrives from
            the environment in whatever case that machine reports, and normalising it to one case would
            make a tag written by an older session unrecognisable to a newer one.

            THE CHECKOUT RIDES IN THE MACHINE HALF, after a ':' (#2836). Two checkouts on one machine
            under one account wrote one tag and each read the other's claim as its own; the id
            (Get-CheckoutClaimId) is what tells them apart. It sits BEFORE the '/' so that every reader
            of the account half -- the author check (#2399), -TakeOver, -ReleaseAll -- is untouched. It
            is not a required half: without a checkout the tag is the older 'machine/account', which a
            caller outside a repo still gets rather than a refusal.

        .PARAMETER MachineName
            The machine name -- $env:COMPUTERNAME on Windows, `hostname` elsewhere. '' when unknown.

        .PARAMETER Account
            The account gh acts as (Get-ActiveGhAccount). '' when gh is absent or logged out.

        .PARAMETER Checkout
            The checkout's root path (hashed by Get-CheckoutClaimId, never written as is). '' for none.

        .OUTPUTS
            Tag         -- 'machine:checkout/account' ('machine/account' without a checkout), or ''
                           when the machine or the account is missing.
            MachineName -- as read, trimmed.
            CheckoutId  -- the checkout's id, or ''.
            Account     -- as read, trimmed.
            Complete    -- $true when both halves are present.
            Missing     -- 'none' | 'machine' | 'account' | 'both'.
    #>
    param(
        [string]$MachineName = '',
        [string]$Account = '',
        [string]$Checkout = ''
    )

    $machine = if ($MachineName) { $MachineName.Trim() } else { '' }
    $acct    = if ($Account) { $Account.Trim() } else { '' }

    # A half carrying a separator would split into a tag that parses back as something else, so it is
    # treated as unusable rather than silently rewritten -- the same argument as the missing halves
    # above, one character further in. ':' joined '/' when the checkout id moved into the machine half.
    if ($machine -match '[/:]') { $machine = '' }
    if ($acct -match '/')       { $acct = '' }

    $missing = if (-not $machine -and -not $acct) { 'both' }
               elseif (-not $machine) { 'machine' }
               elseif (-not $acct) { 'account' }
               else { 'none' }

    $checkoutId = Get-CheckoutClaimId -Path $Checkout
    $machineHalf = if ($checkoutId) { "${machine}:$checkoutId" } else { $machine }

    [pscustomobject]@{
        Tag         = if ($missing -eq 'none') { "$machineHalf/$acct" } else { '' }
        MachineName = $machine
        CheckoutId  = $checkoutId
        Account     = $acct
        Complete    = ($missing -eq 'none')
        Missing     = $missing
    }
}

function Merge-SweepSkipLabels {
    <#
        .SYNOPSIS
            The default skip list plus the repo's own queue labels (#5295).

        .DESCRIPTION
            -Defaults come first, in order, then every label the repo's optional Get-SweepSkipLabels seam
            returned that the list does not already hold. The seam's answer is TRACKER-SIDE TEXT FROM A
            FILE THE CONSUMER OWNS, so it is normalised rather than trusted: each value is taken as a
            string and trimmed, an empty or null one is dropped, and a name already present (compared
            case-insensitively, as GitHub does) is kept once. Nothing is removed from -Defaults: a repo
            ADDS labels here, and only an explicit -SkipLabel replaces the list.

            A label added here is a skip label like any other, so Test-ParkLabel's `awaiting-*` rule still
            decides what -Park accepts: a queue label such as 'robot' can never become a parking label,
            while an `awaiting-*` name the seam returns may.

        .OUTPUTS
            The merged labels. A repo list that is $null or holds no usable value returns -Defaults as given.
    #>
    param(
        [AllowNull()][object[]]$Defaults = @(),
        [AllowNull()][object[]]$RepoLabels = @()
    )
    $out = New-Object System.Collections.Generic.List[string]
    foreach ($candidate in @(@($Defaults) + @($RepoLabels))) {
        if ($null -eq $candidate) { continue }
        $name = ([string]$candidate).Trim()
        if (-not $name) { continue }
        $known = $false
        foreach ($o in $out) { if ($o -ieq $name) { $known = $true; break } }
        if (-not $known) { $out.Add($name) }
    }
    return @($out)
}

function Split-CommaListArgument {
    <#
        .SYNOPSIS
            Turn whatever a caller passed for a list parameter into a clean list of values.

        .DESCRIPTION
            IT SPLITS ON ',' AND THAT SPLIT IS THE POINT, not the [string[]] parameter it sits behind
            (#2358). The documented route runs through powershell.exe -File, and -File binds its
            arguments as LITERAL strings -- so -Marker claim-tag,xoxo-lane arrives as ONE element
            'claim-tag,xoxo-lane' even though the parameter is declared an array. The same -File lesson
            Get-NormalizedPaths (market-urls.ps1) already carries: declaring the array is necessary and
            NOT sufficient.

            Every list this script takes -- marker names, labels, issue numbers -- has no legitimate
            comma inside one value, so the split cannot cut a real value in two. Blanks are dropped and
            a value given twice is kept once, first spelling first, because for -Marker the FIRST name
            is the one a claim writes.

        .OUTPUTS
            The values, in order. Empty when nothing usable was given.
    #>
    param([AllowNull()][string[]]$Value)

    $seen = @{}
    foreach ($raw in @($Value)) {
        foreach ($part in ("$raw" -split ',')) {
            $item = $part.Trim()
            if (-not $item -or $seen.ContainsKey($item)) { continue }
            $seen[$item] = $true
            $item
        }
    }
}

function Split-ClaimMarkerNames {
    <#
        .SYNOPSIS
            The marker names in whatever a caller passed for -Marker (Split-CommaListArgument).

        .DESCRIPTION
            Unsplit, a comma list under -File was written as ONE marker name and read as one, so a
            machine passing a predecessor list was blind to every ordinary 'claim-tag' marker and its
            own claims were invisible to every machine that passed none (#2358). A marker name sits
            between '<!--' and ':' in an HTML comment and so never holds a comma of its own.
    #>
    param([AllowNull()][string[]]$Marker)
    Split-CommaListArgument -Value $Marker
}

function Get-ClaimMarkerPattern {
    <#
        .SYNOPSIS
            The regex that finds a claim marker in a comment body, for one or several marker names.

        .DESCRIPTION
            THE MARKER IS AN HTML COMMENT so that it is invisible in the rendered issue, and the name is
            a PARAMETER so that a repo which already has claim comments under an older name can keep
            reading them. That is not hypothetical: the BWJ prompt this replaces wrote 'swb-lane:', and
            a sweep that could not see those would hand out a second claim on work already in flight.

            SEVERAL NAMES READ, ONE NAME WRITTEN. Format-ClaimComment takes a single name, so the
            predecessor is something a sweep RECOGNISES and never something it produces -- otherwise the
            older name never dies.

            AND A COMPOUND NAME ALREADY WRITTEN IS READ, for the transition (#2358). Before the split
            above existed, a comma list under -File was written verbatim -- '<!-- claim-tag,xoxo-lane:
            TAG -->' sits on real issues. Such a marker is recognised when ANY of its comma-separated
            parts is a name this sweep reads, so those in-flight claims hold without every consumer
            having to list the compound spelling by hand. Nothing writes that shape any more.

        .PARAMETER Marker
            One or more marker names, without the angle brackets or the colon. A comma list in one
            element is split (Split-ClaimMarkerNames).

        .OUTPUTS
            The pattern string, with the tag in a named group 'tag'. '' when no usable name was given.
    #>
    param([AllowNull()][string[]]$Marker = @('claim-tag'))

    $names = @(Split-ClaimMarkerNames -Marker $Marker | ForEach-Object { [regex]::Escape($_) })
    if ($names.Count -eq 0) { return '' }

    # [^>]* rather than .*? because a marker is a single HTML comment on one line: bounding it at the
    # first '>' means a malformed body cannot make one marker swallow the next one. The optional
    # '<part>,' runs either side of the known name are the compound spellings described above; a part
    # excludes whitespace, ',', ':' and '>', so it cannot reach past the marker's own colon.
    $part = '[^\s,:>]+'
    '<!--\s*(?:' + $part + '\s*,\s*)*(?:' + ($names -join '|') + ')(?:\s*,\s*' + $part + ')*\s*:\s*(?<tag>[^>]*?)\s*-->'
}

function Format-ClaimComment {
    <#
        .SYNOPSIS
            The comment body a claim writes: one readable sentence, and the marker that machines read.

        .DESCRIPTION
            THE SENTENCE IS FOR THE COLLEAGUE WHOSE TICKET THIS IS. A bare marker is invisible in the
            rendered issue, so an issue claimed by a sweep would show a comment that appears to say
            nothing -- which reads as a glitch on somebody else's board rather than as work starting.

            THE MARKER IS FOR EVERY OTHER SESSION, and it is the whole claim. It carries the tag
            verbatim so that reading it back is a string comparison rather than a parse of prose.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Tag,
        [string]$Marker = 'claim-tag'
    )

    $tag = $Tag.Trim()
    # The first NAME, never the whole string: a comma list handed over whole must not be written as one
    # compound marker name nobody else reads (#2358).
    $first = @(Split-ClaimMarkerNames -Marker $Marker) | Select-Object -First 1
    $name = if ($first) { $first } else { 'claim-tag' }
    "Picked up by $tag -- an automated sweep of the open issues. <!-- ${name}: $tag -->"
}

function Get-ClaimRecords {
    <#
        .SYNOPSIS
            Every claim marker on an issue, from a `gh issue view --json comments` payload: the tag, who
            wrote it, when, and the comment's id.

        .DESCRIPTION
            SAME PARSE DISCIPLINE AS Get-AssigneeLogins one screen up, and for the same two 5.1 traps: a
            field gh was never asked for is ABSENT rather than empty, and a dot-read of an absent
            property throws under Set-StrictMode -Version Latest. So every record is probed before it is
            read and a malformed one is skipped rather than taking the run down.

            EMPTY IS "NOBODY HAS CLAIMED IT" ONLY IF THE READ SUCCEEDED, which is the caller's check and
            not this function's. Read the other way round -- an unreachable tracker presenting as a free
            backlog -- a sweep would claim and rebuild work that six machines are already holding.

            THE BODY IS NEVER RETURNED. An issue comment is untrusted text of unbounded length written
            by anybody with access to the tracker; what leaves here is a tag matched against a bounded
            pattern, an author login, a timestamp and an id.

            A MARKER WHOSE AUTHOR IS NOT ITS TAG'S ACCOUNT IS NOT RETURNED (#2399). Anybody who can
            comment can write a marker naming any tag, so the tag is only evidence alongside the login
            the tracker itself recorded. A tag with no account half, or a comment with no author, is
            dropped for the same reason: nothing ties it to the session it names.

            A MARKER IN AN EDITED COMMENT IS NOT RETURNED EITHER (#2402). A comment's author AND its
            createdAt are both fixed when it is created and an edit changes neither, so an account can
            edit a marker of its own into a year-old comment of its own: it passes the author check and
            wins every race on a timestamp that says nothing about when that body was written. The
            tooling never edits a claim comment, so `includesCreatedEdit` true is never a genuine claim.
            An ABSENT flag is read as unedited, deliberately: failing closed there would drop every
            genuine claim at once, and a backlog that reads as free is re-claimed by every sweep.
            A marker whose author reads null (a deleted or suspended account) stays dropped, so the
            issue it held reads as free -- nobody is left under that account to be mid-flight.

        .PARAMETER Json
            The payload text of `gh issue view --json comments` (or one element of `gh issue list`'s).

        .PARAMETER Marker
            The marker names to recognise. Several: see Get-ClaimMarkerPattern.

        .OUTPUTS
            An array of records -- Tag, Author, CreatedAt, Id -- in the order the tracker returned them.
            EMPTY for empty input, unparseable JSON, or a payload with no marker in it.
    #>
    param(
        [string]$Json,
        [AllowNull()][string[]]$Marker = @('claim-tag')
    )

    if (-not $Json -or -not $Json.Trim()) { return @() }
    $pattern = Get-ClaimMarkerPattern -Marker $Marker
    if (-not $pattern) { return @() }

    try { $parsed = $Json | ConvertFrom-Json } catch { return @() }
    if ($null -eq $parsed) { return @() }
    if (-not $parsed.PSObject.Properties['comments']) { return @() }

    $records = New-Object System.Collections.Generic.List[object]
    foreach ($comment in @(@($parsed.comments) | Where-Object { $_ })) {
        if (-not $comment.PSObject.Properties['body']) { continue }
        $body = [string]$comment.body
        if (-not $body) { continue }
        $match = [regex]::Match($body, $pattern)
        if (-not $match.Success) { continue }

        $tag = $match.Groups['tag'].Value.Trim()
        if (-not $tag) { continue }

        $author = ''
        if ($comment.PSObject.Properties['author'] -and $comment.author -and $comment.author.PSObject.Properties['login']) {
            $author = ([string]$comment.author.login).Trim()
        }
        $created = ''
        if ($comment.PSObject.Properties['createdAt']) { $created = ([string]$comment.createdAt).Trim() }
        $id = ''
        if ($comment.PSObject.Properties['id']) { $id = ([string]$comment.id).Trim() }

        # THE AUTHOR MUST BE THE TAG'S OWN ACCOUNT, or the marker is not a claim (#2399). The tag is
        # free text anybody who can comment may write, and the tags in use are printed in this repo's
        # own docstrings -- so without this a planted marker is released by -Release, holds a free issue
        # in the verdict and the sweep, and wins a race on timestamp. gh writes a claim comment as the
        # account the tag's second half names (Get-ClaimTag), so a genuine marker always carries that
        # author. Checked here rather than per caller because every caller judges records: its own
        # (-Release, the resume) and other tags' (the race, a take-over), and "author is the account
        # half of the marker's OWN tag" is the one test that is right for both.
        $slash = $tag.LastIndexOf('/')
        $tagAccount = if ($slash -ge 0) { $tag.Substring($slash + 1).Trim() } else { '' }
        if (-not $tagAccount -or -not $author -or ($author -ine $tagAccount)) { continue }

        # AN EDITED COMMENT'S BODY IS NO EVIDENCE OF WHEN IT WAS WRITTEN (#2402): createdAt survives the
        # edit, so a marker edited into an old comment would win every race. gh returns the flag on
        # every comment at no extra call; the tooling never edits a claim comment, so dropping it costs
        # a genuine claim only when a person edits one by hand.
        if ($comment.PSObject.Properties['includesCreatedEdit'] -and [bool]$comment.includesCreatedEdit) { continue }

        $records.Add([pscustomobject]@{
            Tag       = $tag
            Author    = $author
            CreatedAt = $created
            Id        = $id
        }) | Out-Null
    }
    # .ToArray() rather than @($records), and it is measured rather than stylistic: in 5.1 the wrap
    # throws ArgumentException on a List[object] holding PSCustomObjects, while the same wrap on the
    # List[string] Get-AssigneeLogins builds is fine. pr-issues-lib.ps1 carries the same note.
    return @($records.ToArray())
}

function Get-TagClaimVerdict {
    <#
        .SYNOPSIS
            Whether the issue in front of a sweep may be claimed by this tag -- read before anything is
            written.

        .DESCRIPTION
            FOUR VERDICTS, AND THEY ARE THE ASSIGNEE VERDICTS ONE AXIS OVER. Get-ClaimVerdict asks who
            is ASSIGNED; this asks who has CLAIMED, and the two disagree on purpose -- see the section
            header above for the measurement that separated them.

              1. NO TAG. There is no complete 'machine/account' to claim under, so there is nobody to
                 be. Refused rather than worked around, for the same reason an anonymous assignee claim
                 is: a claim that cannot say who made it settles nothing for the next session to read.

              2. THE ISSUE IS CLOSED -- or the number is a pull request's, or its state is anything but
                 OPEN (#2609). Same refusals, same reasons, as the assignee path: writing a claim on
                 finished work gives a sweep every signal of having started something real.

              3. SOMEBODY ELSE HOLDS IT. One or more markers, none of them this tag. Refused -- and
                 unlike the assignee path this refusal has no override, because in a sweep it is not a
                 judgement call: a machine is mid-flight on that issue and its branch is somewhere this
                 session cannot see. The one way past it is not a flag on this verdict but a separate,
                 visible act whose preconditions check both halves of that sentence instead of assuming
                 them -- Get-TakeOverVerdict (#2387).

              4. IT IS ALREADY THIS TAG'S. A resume -- a crashed session, a second pass, the approval
                 coming back hours later. Nothing to write, and it is the verdict A SWEEP'S RESUME STEP
                 TURNS ON: resuming asks to continue on the tag's OWN work, so a tag that cannot tell
                 itself apart from another session's picks up somebody else's branch.

            A TAG PRESENT ALONGSIDE OTHERS IS STILL A RESUME HERE. That collision is settled by
            Resolve-ClaimRace after the write, on the timestamps, and not by a pre-write read that
            cannot see who was first.

        .PARAMETER Tag
            This session's tag (Get-ClaimTag's Tag). '' when incomplete.

        .PARAMETER State
            The issue's state -- 'OPEN' or 'CLOSED'. Compared case-insensitively; anything but OPEN
            refuses as 'closed'.

        .PARAMETER Records
            The markers already on the issue (Get-ClaimRecords).

        .PARAMETER Url
            The number's URL (Test-PullRequestUrl). '' when unread.

        .OUTPUTS
            Action  -- 'claim' | 'resume' | 'refuse'.
            Code    -- 'free' | 'already-yours' | 'no-tag' | 'pull-request' | 'closed' | 'held'.
            Holders -- the tags that are not this one. Always an array.
    #>
    param(
        [string]$Tag = '',
        [string]$State = '',
        [AllowNull()][object[]]$Records = @(),
        [string]$Url = ''
    )

    $all = @(@($Records) | Where-Object { $_ -and $_.PSObject.Properties['Tag'] -and ([string]$_.Tag).Trim() })
    $others = @($all | Where-Object { ([string]$_.Tag).Trim() -ine $Tag } | ForEach-Object { ([string]$_.Tag).Trim() } | Select-Object -Unique)
    $mine   = @($all | Where-Object { $Tag -and (([string]$_.Tag).Trim() -ieq $Tag) })

    if (-not $Tag) {
        return [pscustomobject]@{ Action = 'refuse'; Code = 'no-tag'; Holders = $others }
    }
    if (Test-PullRequestUrl -Url $Url) {
        return [pscustomobject]@{ Action = 'refuse'; Code = 'pull-request'; Holders = $others }
    }
    if ($State -ine 'OPEN') {
        return [pscustomobject]@{ Action = 'refuse'; Code = 'closed'; Holders = $others }
    }
    if ($mine.Count -gt 0) {
        return [pscustomobject]@{ Action = 'resume'; Code = 'already-yours'; Holders = $others }
    }
    if ($others.Count -gt 0) {
        return [pscustomobject]@{ Action = 'refuse'; Code = 'held'; Holders = $others }
    }
    return [pscustomobject]@{ Action = 'claim'; Code = 'free'; Holders = $others }
}

function Resolve-ClaimRace {
    <#
        .SYNOPSIS
            Who won, when two sessions claimed the same issue within the same breath: read the markers
            back after the write and name the WINNER.

        .DESCRIPTION
            THE PROMPT THIS REPLACES NAMED THE LOSER AND THAT DOES NOT CLOSE. Its rule was "read the
            comments back, and if there is a claim that is not yours, let go" -- under which two sessions
            that claim inside the same second both see two markers, both recognise the other, and BOTH
            let go. The issue is then released by everybody who wanted it, and the next pass repeats the
            race with the same outcome. A rule that resolves a race has to name a winner, so that
            exactly one session keeps it.

            EARLIEST COMMENT WINS. It is the only ordering both sessions can read the same way: each one
            sees both timestamps, written by the tracker rather than by either machine, so the verdict
            does not depend on which session is asking.

            AND THE TIE IS BROKEN ON THE COMMENT ID, which is arbitrary and DETERMINISTIC -- the two
            properties a tie-break needs, in that order. GitHub stamps createdAt to the second, so two
            claims can genuinely share one; the node id is opaque and says nothing about time, but every
            session compares the same two strings and reaches the same answer. A tie-break that read as
            meaningful (the "lower" machine, the "first" account) would invite somebody to rely on it.

            A TAG THAT CLAIMED TWICE IS JUDGED ON ITS EARLIEST MARKER. A resumed session can leave a
            second comment, and the claim it is resuming is the first one.

            ABSENT IS ITS OWN ANSWER AND NOT A LOSS. Where the read-back carries no marker for this tag
            at all, the write did not land -- which says nothing about who holds the issue, so the caller
            reports it rather than releasing something it never had.

        .PARAMETER Tag
            This session's tag.

        .PARAMETER Records
            Every marker on the issue AFTER the write (Get-ClaimRecords).

        .OUTPUTS
            Action  -- 'keep' | 'release' | 'absent'.
            Winner  -- the tag that holds the issue. '' when Action is 'absent'.
            Mine    -- this tag's earliest record, or $null.
            Rivals  -- the other tags present. Always an array.
            Reason  -- 'sole' | 'earliest' | 'tie-id' | 'later' | 'not-written'.
    #>
    param(
        [string]$Tag = '',
        [AllowNull()][object[]]$Records = @()
    )

    $all = @(@($Records) | Where-Object { $_ -and $_.PSObject.Properties['Tag'] -and ([string]$_.Tag).Trim() })

    # Earliest record per tag: a tag is in the race once, at the moment it first claimed.
    $firstByTag = @{}
    foreach ($record in $all) {
        $recordTag = ([string]$record.Tag).Trim()
        $key = $recordTag.ToLowerInvariant()
        $created = if ($record.PSObject.Properties['CreatedAt']) { [string]$record.CreatedAt } else { '' }
        $id = if ($record.PSObject.Properties['Id']) { [string]$record.Id } else { '' }
        if (-not $firstByTag.ContainsKey($key)) {
            $firstByTag[$key] = [pscustomobject]@{ Tag = $recordTag; CreatedAt = $created; Id = $id }
            continue
        }
        $held = $firstByTag[$key]
        if (($created -lt $held.CreatedAt) -or (($created -eq $held.CreatedAt) -and ($id -lt $held.Id))) {
            $firstByTag[$key] = [pscustomobject]@{ Tag = $recordTag; CreatedAt = $created; Id = $id }
        }
    }

    $mineKey = if ($Tag) { $Tag.Trim().ToLowerInvariant() } else { '' }
    $rivals = @($firstByTag.Keys | Where-Object { $_ -ne $mineKey } | ForEach-Object { $firstByTag[$_].Tag })

    if (-not $mineKey -or -not $firstByTag.ContainsKey($mineKey)) {
        return [pscustomobject]@{ Action = 'absent'; Winner = ''; Mine = $null; Rivals = $rivals; Reason = 'not-written' }
    }

    $mine = $firstByTag[$mineKey]
    if ($rivals.Count -eq 0) {
        return [pscustomobject]@{ Action = 'keep'; Winner = $mine.Tag; Mine = $mine; Rivals = @(); Reason = 'sole' }
    }

    # An ISO 8601 timestamp in UTC ('2026-09-21T10:02:03Z') sorts correctly as a STRING -- fixed width,
    # most significant field first, one timezone. Parsing it to a DateTime would introduce the local
    # zone into a comparison two machines in different zones have to agree on.
    $winner = $mine
    $reason = 'earliest'
    foreach ($key in $firstByTag.Keys) {
        if ($key -eq $mineKey) { continue }
        $rival = $firstByTag[$key]
        $earlier = ($rival.CreatedAt -lt $winner.CreatedAt) -or
                   (($rival.CreatedAt -eq $winner.CreatedAt) -and ($rival.Id -lt $winner.Id))
        if ($earlier) {
            $winner = $rival
            $reason = if ($rival.CreatedAt -eq $mine.CreatedAt) { 'tie-id' } else { 'later' }
        }
    }

    if ($winner.Tag -ieq $mine.Tag) {
        return [pscustomobject]@{ Action = 'keep'; Winner = $mine.Tag; Mine = $mine; Rivals = $rivals; Reason = $reason }
    }
    [pscustomobject]@{ Action = 'release'; Winner = $winner.Tag; Mine = $mine; Rivals = $rivals; Reason = $reason }
}

# --- HANDING A HELD ISSUE OVER (issue #2387) -------------------------------------------------------
#
# 'held' HAS NO FLAG PAST IT, AND ON ITS OWN TERMS THAT IS RIGHT: a machine is mid-flight and its branch
# is somewhere this session cannot see (#2243). Both halves of that sentence are checkable, though, and
# measured September 23, 2026 on machine DAVE neither held: 9 of 11 open issues read 'held', 7 of them by
# the SAME gh account on two other machines, and every one of the 9 had its branch on origin -- which the
# cycle-autopark Stop hook guarantees for a session that ended. The only way through was deleting the
# other machine's marker by hand through `gh api`, the one act the sweep page forbids.
#
# SO THE HANDOVER IS A DELIBERATE, VISIBLE ACT WITH TWO PRECONDITIONS, and each refusal below is one of
# the two halves of #2243's reasoning read instead of assumed:
#
#   THE WORK IS NOT TRAPPED ON THE OTHER MACHINE. Exactly one branch for the issue must be on origin.
#   None means the work may exist only over there; several means this run cannot say which one to
#   resume, and guessing is how a session resumes the wrong one.
#
#   THE HOLDER IS THIS SAME ACCOUNT. Taking over your own issue from another of your machines is
#   bookkeeping; taking over a colleague's is a conversation, and a switch cannot have one -- the same
#   line the default mode's 'taken' refusal draws.
#
# WHAT IT DOES NOT MEASURE is whether the other session is still alive. Nothing on the tracker can say
# so; what the handover does instead is make the other side FIND OUT: its marker is gone, so its own
# `-Verify` answers [NO] and a sweep's resume step stops there.
#
# AND TWO GAPS IN THAT FIRST VERSION, measured the same day on the same machine (issue #2394). None of
# the 9 PR-less branches on origin carried a marker at all -- those sessions never ran -Tag -- so the
# verdict read 'free' and -TakeOver refused with "nothing to take over", while the parked-fix scan
# printed NOT YOURS over the same branch. And "the same account" was exactly one account, where the
# branches were authored under two others one person works under. So:
#
#   AN UNTAGGED BRANCH IS TAKEN OVER ON ITS AUTHORS. With no marker there is no holder to compare, so
#   the precondition moves to the only record of who did the work: every commit on the branch off the
#   trunk must be authored under one of this checkout's own names. One foreign commit refuses -- the
#   branch is then shared work, and that is the conversation again.
#
#   "THIS ACCOUNT" MAY BE SEVERAL, BUT ONLY WHERE DECLARED. Get-OwnAccountNames reads the list; nothing
#   is inferred from a name looking similar, because the cost of a wrong guess is a colleague's branch
#   taken over as bookkeeping.

function Get-OwnAccountNames {
    <#
        .SYNOPSIS
            The other accounts THIS PERSON works under, as declared -- read from the DKJ_OWN_ACCOUNTS
            environment variable, a comma list of GitHub logins or git author names.

        .DESCRIPTION
            A USER-LEVEL DECLARATION, NOT A REPO ONE, and that is the design. scripts/repo-config.ps1 is
            committed and read by everybody who clones the repo, so a list in it would make one person's
            accounts "self" for every colleague on that checkout as well -- which inverts the one
            refusal this list must never weaken. An environment variable is per person and per machine;
            the natural place to set it is the `env` block of the user's own ~/.claude/settings.json.

            IT ONLY WIDENS "SELF" BY WHAT IS NAMED. An account not listed stays foreign, so a real
            colleague still reads NOT YOURS and -TakeOver still refuses them (issue #2394).

        .PARAMETER Value
            The raw declaration -- normally $env:DKJ_OWN_ACCOUNTS. '' or $null declares nothing.

        .OUTPUTS
            The names, in order, blanks and repeats dropped. Empty when nothing is declared.
    #>
    param([AllowNull()][string]$Value)
    # A name carrying '/' cannot be a login or the account half of a tag, so it is dropped rather than
    # compared -- the same reading Get-ClaimTag gives the separator.
    @(Split-CommaListArgument -Value @($Value) | Where-Object { $_ -notmatch '/' })
}

function Get-IssueBranchNames {
    <#
        .SYNOPSIS
            The branches on a remote that belong to one issue, out of `git ls-remote --heads` text.

        .DESCRIPTION
            THE CONVENTION IS '<prefix>/<n>-<short-name>', which is what github-issues-sweep's step 3 names and
            what every branch on this tracker's origin carries. Only the segment right after the prefix
            is read: '<n>' followed by a dash or the end. A number that merely APPEARS later in a name --
            'fix/2338-pin-12' against issue 12 -- is a different issue's branch and must not match.

            REFS ONLY UNDER refs/heads/, so a tag or a pull-request ref in a wider listing is not read as
            a branch.

        .PARAMETER Text
            The output of `git ls-remote --heads <remote>`: '<sha><TAB>refs/heads/<name>' per line.

        .PARAMETER Issue
            The issue number.

        .OUTPUTS
            The branch names, without 'refs/heads/', in the order given. Empty when none match.
    #>
    param(
        [AllowNull()][string]$Text,
        [Parameter(Mandatory = $true)][int]$Issue
    )

    if (-not $Text) { return @() }
    $pattern = '^[^/]+/' + $Issue + '(-|$)'
    foreach ($line in ($Text -split "`r?`n")) {
        $m = [regex]::Match($line, '\srefs/heads/(?<name>\S+)\s*$')
        if (-not $m.Success) { continue }
        $name = $m.Groups['name'].Value
        if ($name -match $pattern) { $name }
    }
}

function Get-RemoteIssueBranches {
    <#
        .SYNOPSIS
            Every remote-tracking branch that names an issue, out of one `git for-each-ref` listing --
            with the author and the time of its newest commit.

        .DESCRIPTION
            THE SWEEP'S HALF OF THE PARKED-FIX SCAN (issue #2392). -Candidates judged from the tracker
            alone, so an issue somebody was working WITHOUT a claim marker read 'free' -- measured
            September 23, 2026: 11 free of 11 open, while 9 of them had a live PR-less branch on origin.
            The only signal arrived after the claim was written, one issue at a time. One listing of
            refs/remotes/<remote> answers it for the whole backlog, so the one-read property of
            Get-SweepCandidates holds.

            THE CONVENTION IS THE SAME AS Get-IssueBranchNames': '<prefix>/<n>-<short-name>', the number read only
            from the segment right after the prefix. A branch named for the subject rather than the
            number is invisible here, as it is to that function; the claim's title-overlap scan is the
            check for that shape, and it runs at the claim.

            '<remote>/HEAD' IS SKIPPED -- it is a symbolic ref to the trunk, not somebody's branch.

        .PARAMETER Text
            The output of
            `git for-each-ref --format=%(refname:short)%1f%(authorname)%1f%(committerdate:unix) refs/remotes/<remote>`.
            Unit separator (0x1F), not a tab -- the author is free text, the reason ConvertFrom-CommitScanLog uses it.

        .PARAMETER Remote
            The remote the listing was taken from; its name is stripped from each ref. Default 'origin'.

        .OUTPUTS
            Records -- Issue, Branch (with the remote prefix), Author, CommitUnix -- in the order given.
            Empty when nothing matches.
    #>
    param(
        [AllowNull()][string]$Text,
        [string]$Remote = 'origin'
    )

    if (-not $Text) { return @() }
    $prefix = "$Remote/"
    foreach ($line in ($Text -split "`r?`n")) {
        $fields = $line -split [string][char]0x1F
        if ($fields.Count -lt 3) { continue }
        $ref = $fields[0].Trim()
        if (-not $ref.StartsWith($prefix) -or $ref -eq "$Remote/HEAD") { continue }
        $name = $ref.Substring($prefix.Length)
        $m = [regex]::Match($name, '^[^/]+/(?<n>\d+)(-|$)')
        if (-not $m.Success) { continue }
        # A number past Int32 is never an issue: merge-on-green's batch lap pushes merge-batch/<run-id>-1 (#4837).
        $issueNo = 0
        if (-not [int]::TryParse($m.Groups['n'].Value, [ref]$issueNo)) { continue }
        $unix = [long]0
        [void][long]::TryParse($fields[2].Trim(), [ref]$unix)
        [pscustomobject]@{
            Issue      = $issueNo
            Branch     = $ref
            Author     = $fields[1].Trim()
            CommitUnix = $unix
        }
    }
}

function Get-TakeOverVerdict {
    <#
        .SYNOPSIS
            Whether this tag may take a held issue over from another machine -- read before anything is
            written.

        .DESCRIPTION
            Get-TagClaimVerdict FIRST, UNCHANGED. A take-over is only a question for a 'held' issue:
            every other verdict passes through under its own code, so the caller's existing handling of
            a closed, free or already-yours issue still applies and this function adds no second copy of
            it.

            THEN THE TWO PRECONDITIONS, in the order a reader would check them by hand -- whose claim it
            is before where the work is. A colleague's issue is refused whatever the branches say,
            because no branch state turns their work into this session's.

            THE ACCOUNT IS THE HALF AFTER THE FIRST '/'. Get-ClaimTag refuses a machine name carrying
            the separator, so the first one is always the boundary. Compared case-insensitively, like
            every other tag comparison in this lib -- against this tag's account AND every declared own
            account (Get-OwnAccountNames), so the owner's other accounts are bookkeeping too (#2394).

            AN UNTAGGED ISSUE WITH A BRANCH IS THE SECOND CASE (#2394). Where the base verdict is 'free'
            and origin carries a branch for the issue, the question is no longer who holds a marker but
            who wrote the branch: exactly one branch, and every author on it off the trunk one of
            -SelfNames. With no branch at all, 'free' passes through unchanged -- there is nothing to
            resume, and the ordinary claim is the answer.

        .PARAMETER Tag
            This session's tag (Get-ClaimTag's Tag).

        .PARAMETER State
            The issue's state -- 'OPEN' or 'CLOSED'.

        .PARAMETER Records
            The markers on the issue (Get-ClaimRecords).

        .PARAMETER Url
            The number's URL, passed through to Get-TagClaimVerdict (#2609).

        .PARAMETER Branches
            The issue's branches on origin (Get-IssueBranchNames).

        .PARAMETER OwnAccounts
            The declared other accounts of this person (Get-OwnAccountNames). Compared against a
            holder's account half.

        .PARAMETER SelfNames
            Every name this checkout answers to -- git user.name, the claiming login, the tag's account
            and the declared own accounts. Compared against the branch's authors (Test-SelfAuthored).

        .PARAMETER BranchAuthors
            The authors of the one branch's commits off the trunk, as git wrote them: a bare name, or
            name and email joined by U+001F (`%an%x1f%ae`). Read by the caller only for an untagged issue
            with exactly one branch; empty means unread.

        .PARAMETER SelfEmails
            The emails this checkout commits under (git user.email). An author whose email matches one
            is self whatever its display name says (#5118) -- the name drifts per tool and machine, the
            address does not. Empty leaves the judgement to the names alone, as before.

        .PARAMETER Parked
            Asks to take a CO-OWNER's claim over because the issue is parked for the owner's look
            (#3846) -- github-issues-sweep-reviews' path. Honoured only when -Labels carries -ReviewLabel;
            without it a colleague's claim refuses as 'not-parked'. Without -Parked nothing changes.

        .PARAMETER OwnerWord
            The record of a PERSON's word that this issue is theirs to take (#5161), e.g.
            'DaveKJohn, 2026-12-15 in chat'. Only the untagged path reads it: when non-empty and the
            branch's authors include foreign ones, the verdict is 'take-untagged-owner' instead of
            'foreign-author'. Unread authors ('unknown-author'), several branches, another tag's live
            marker and a closed issue refuse exactly as without it.

        .PARAMETER Labels
            The issue's label names. Read only under -Parked, on the held path and (#5437) the untagged one.

        .PARAMETER ReviewLabel
            The label that proves the park. Default 'awaiting-review-dev'; never the client's label,
            whose look the owner cannot give.

        .OUTPUTS
            Code     -- Get-TagClaimVerdict's code for anything not 'held' or untagged-with-a-branch;
                        otherwise 'foreign-account' | 'not-parked' | 'no-branch' | 'ambiguous-branch' |
                        'take' for a held issue, and 'ambiguous-branch' | 'unknown-author' |
                        'foreign-author' | 'take-untagged' | 'take-untagged-owner' (#5161) |
                        'take-untagged-parked' (#5437, -Parked with the label) for an untagged one.
            Colleagues -- on a -Parked 'take' (or its branch refusals), the other accounts' tags it
                        takes over from; on 'take-untagged-parked', the foreign branch authors.
                        Always an array; empty on every other path.
            Holders  -- the tags that are not this one. Always an array.
            Branch   -- the one branch to resume, on 'take' / 'take-untagged' / 'take-untagged-owner' /
                        'take-untagged-parked'. '' otherwise.
            Branches -- every branch that matched. Always an array.
            Rivals   -- the marker records the take-over removes, on 'take'. Always an array.
            Authors  -- the distinct branch authors, on the untagged path. Always an array.
            Foreign  -- the authors that are not self, on 'foreign-author' / 'take-untagged-owner'. Always an array.
    #>
    param(
        [string]$Tag = '',
        [string]$State = '',
        [AllowNull()][object[]]$Records = @(),
        [string]$Url = '',
        [AllowNull()][string[]]$Branches = @(),
        [AllowNull()][string[]]$OwnAccounts = @(),
        [AllowNull()][string[]]$SelfNames = @(),
        [AllowNull()][string[]]$BranchAuthors = @(),
        [AllowNull()][string[]]$SelfEmails = @(),
        [switch]$Parked,
        [AllowNull()][string[]]$Labels = @(),
        [string]$ReviewLabel = 'awaiting-review-dev',
        [string]$OwnerWord = ''
    )

    $base = Get-TagClaimVerdict -Tag $Tag -State $State -Records $Records -Url $Url
    $found = @(@($Branches) | Where-Object { $_ })
    $result = [pscustomobject]@{
        Code       = $base.Code
        Holders    = @($base.Holders)
        Branch     = ''
        Branches   = $found
        Rivals     = @()
        Authors    = @()
        Foreign    = @()
        Colleagues = @()
    }

    if ($base.Code -eq 'free' -and $found.Count -gt 0) {
        if ($found.Count -gt 1) { $result.Code = 'ambiguous-branch'; return $result }
        $result.Branch = $found[0]
        # NAME AND EMAIL, SPLIT ON THE UNIT SEPARATOR (#5118). A bare name still parses: no separator,
        # no email, and the verdict falls back to the names exactly as it did before.
        $unit = [string][char]0x001F
        $entries = @(foreach ($a in @($BranchAuthors)) {
            $parts = ([string]$a) -split [regex]::Escape($unit), 2
            $name = $parts[0].Trim()
            $mail = if ($parts.Count -ge 2) { $parts[1].Trim() } else { '' }
            if ($name) { [pscustomobject]@{ Name = $name; Email = $mail } }
        })
        $seen = @{}
        $authors = @(foreach ($e in $entries) {
            if (-not $seen.ContainsKey($e.Name.ToLowerInvariant())) { $seen[$e.Name.ToLowerInvariant()] = $true; $e.Name }
        })
        $result.Authors = $authors
        # UNREAD IS NOT CLEAN. Test-SelfAuthored says $true for an empty author, which is right for a
        # warning that must not speak without a measurement and wrong for a write: no authors, no take.
        $self = @(@($SelfNames) | Where-Object { $_ -and ([string]$_).Trim() })
        $selfMail = @(@($SelfEmails) | Where-Object { $_ -and ([string]$_).Trim() } | ForEach-Object { ([string]$_).Trim() })
        if ($authors.Count -eq 0 -or ($self.Count -eq 0 -and $selfMail.Count -eq 0)) { $result.Code = 'unknown-author'; return $result }
        # PER COMMIT, THEN PER NAME: one name under a self address and under a foreign one is foreign,
        # because the foreign commit is the one a take-over would trample.
        $foreignSeen = @{}
        $result.Foreign = @(foreach ($e in $entries) {
            $byMail = $e.Email -and (@($selfMail | Where-Object { $_ -ieq $e.Email }).Count -gt 0)
            $byName = $self.Count -gt 0 -and (Test-SelfAuthored -Author $e.Name -SelfNames $self)
            if (-not ($byMail -or $byName) -and -not $foreignSeen.ContainsKey($e.Name.ToLowerInvariant())) {
                $foreignSeen[$e.Name.ToLowerInvariant()] = $true; $e.Name
            }
        })
        # AN UNTAGGED REVIEW PARK IS #3846's CASE WITHOUT A MARKER (#5437). The interactive park keeps the
        # builder's assignee claim and writes no tag marker, so a co-owner's branch reaches this path rather
        # than the 'held' one below. The same two conditions move it: asked for (-Parked) and the label on
        # the issue -- the request alone is not evidence of the park.
        $parkedForReview = $Parked -and (@(@($Labels) | Where-Object { $_ -and (([string]$_).Trim() -ieq $ReviewLabel) }).Count -gt 0)
        if ($result.Foreign.Count -gt 0 -and $parkedForReview -and -not $OwnerWord.Trim()) { $result.Colleagues = @($result.Foreign) }
        $result.Code = if ($result.Foreign.Count -eq 0) { 'take-untagged' }
                       elseif ($OwnerWord.Trim()) { 'take-untagged-owner' }
                       elseif ($parkedForReview) { 'take-untagged-parked' }
                       else { 'foreign-author' }
        return $result
    }
    if ($base.Code -ne 'held') { return $result }

    $myAccounts = @(@(($Tag -split '/', 2)[1]) + @($OwnAccounts) | Where-Object { $_ })
    $foreign = @(@($base.Holders) | Where-Object {
        $parts = ([string]$_) -split '/', 2
        $holderAccount = if ($parts.Count -ge 2) { $parts[1] } else { '' }
        $parts.Count -lt 2 -or (@($myAccounts | Where-Object { $_ -ieq $holderAccount }).Count -eq 0)
    })
    if ($foreign.Count -gt 0) {
        # A CO-OWNER'S PARKED REVIEW IS THE ONE COLLEAGUE CLAIM THAT MAY MOVE (#3846). The refusal exists
        # to keep a session off a branch somebody is still mid-flight on (#2207); an issue carrying the
        # review label was handed to the owner's look by its builder, so there is no flight left. Only on
        # request (-Parked), and only with the label actually on the issue -- the request alone is not
        # evidence of the park.
        if (-not $Parked) { $result.Code = 'foreign-account'; return $result }
        $hasLabel = @(@($Labels) | Where-Object { $_ -and (([string]$_).Trim() -ieq $ReviewLabel) }).Count -gt 0
        if (-not $hasLabel) { $result.Code = 'not-parked'; return $result }
        $result.Colleagues = $foreign
    }
    if ($found.Count -eq 0) { $result.Code = 'no-branch'; return $result }
    if ($found.Count -gt 1) { $result.Code = 'ambiguous-branch'; return $result }

    $result.Code = 'take'
    $result.Branch = $found[0]
    $result.Rivals = @(@($Records) | Where-Object {
        $_ -and $_.PSObject.Properties['Tag'] -and (([string]$_.Tag).Trim() -ine $Tag)
    })
    return $result
}

function Format-HandoverComment {
    <#
        .SYNOPSIS
            The visible comment a take-over leaves: which tag held the issue, which tag holds it now, and
            the branch the work continues on.

        .DESCRIPTION
            IT CARRIES NO MARKER, on purpose. The claim is the new marker the ordinary claim path writes;
            this is the record a person reads, and one that also parsed as a claim would give the issue
            two markers for one tag.

            WITH NO OLD TAG IT NAMES THE AUTHORS INSTEAD (#2394). An untagged branch had no holder, so
            the record says whose commits it was resumed from -- that is what the other machine, or the
            owner reading the issue later, needs to recognise.

            -OwnerWord and -OpenPull (#5161) extend that untagged text only: the person's word the
            take-over rests on, and the open pull request that holds the branch. Neither passed, the
            text is unchanged.
    #>
    param(
        [AllowNull()][AllowEmptyCollection()][string[]]$OldTags = @(),
        [Parameter(Mandatory = $true)][string]$NewTag,
        [Parameter(Mandatory = $true)][string]$Branch,
        [Parameter(Mandatory = $true)][int]$Issue,
        [AllowNull()][AllowEmptyCollection()][string[]]$Authors = @(),
        [string]$OwnerWord = '',
        [int]$OpenPull = 0
    )
    $old = (@($OldTags) | ForEach-Object { ([string]$_).Trim() } | Where-Object { $_ }) -join ', '
    if (-not $old) {
        $by = (@($Authors) | ForEach-Object { ([string]$_).Trim() } | Where-Object { $_ }) -join ', '
        $text = "Resumed by $NewTag from ``$Branch``, which is on origin and carried no claim marker " +
            "(commits off the trunk by $by). A session still working that branch elsewhere should stop " +
            "and pull before it pushes again."
        # THE OWNER'S WORD AND THE OPEN PULL (#5161): added only when given, so the plain text is unchanged.
        if ($OwnerWord.Trim()) { $text += " Taken over on the owner's word: $($OwnerWord.Trim())." }
        if ($OpenPull -gt 0) { $text += " PR #$OpenPull is open on that branch, so the work continues on a new branch." }
        return $text
    }
    "Handed over from $old to $NewTag -- the work continues on ``$Branch``, which is on origin. " +
        "A session under $old that runs ``claim-issue.ps1 $Issue -Tag -Verify`` now reads [NO] and stops."
}

function Get-IssueLabelNames {
    <#
        .SYNOPSIS
            The label names on one issue record -- an element of `gh issue list --json labels` or the
            root of `gh issue view --json labels` -- trimmed, empties dropped.

        .DESCRIPTION
            ONE READER FOR BOTH ROUTES (issue #2518). The sweep read labels off each list element and the
            single-issue route read none at all, so the one label this workflow uses to park an issue was
            honoured on one route and invisible on the other. Both now read it here.

        .OUTPUTS
            A string array; EMPTY when the record carries no 'labels' field or it is empty.
    #>
    param([AllowNull()][object]$Issue)

    $names = @()
    if ($null -eq $Issue -or -not $Issue.PSObject.Properties['labels']) { return @() }
    foreach ($label in @(@($Issue.labels) | Where-Object { $_ })) {
        if ($label.PSObject.Properties['name']) {
            $name = ([string]$label.name).Trim()
            if ($name) { $names += $name }
        }
    }
    return $names
}

function Select-ParkingLabels {
    <#
        .SYNOPSIS
            The labels on an issue that park it with somebody else -- those named in the skip list,
            compared case-insensitively, returned as the issue spells them.

        .PARAMETER Labels
            The issue's label names (Get-IssueLabelNames).

        .PARAMETER SkipLabel
            The label names that park an issue.

        .OUTPUTS
            A string array, in the issue's own order; EMPTY when nothing matches.
    #>
    param(
        [AllowNull()][string[]]$Labels = @(),
        [AllowNull()][string[]]$SkipLabel = @()
    )

    $skip = @(@($SkipLabel) | Where-Object { $_ -and ([string]$_).Trim() } | ForEach-Object { ([string]$_).Trim() })
    if ($skip.Count -eq 0) { return @() }
    return @(@($Labels) | Where-Object { $_ } | Where-Object { $lbl = $_; @($skip | Where-Object { $_ -ieq $lbl }).Count -gt 0 })
}

function Format-ParkingLabelNote {
    <#
        .SYNOPSIS
            The warning a single-issue claim prints when the issue carries a parking label (issue #2518).

        .DESCRIPTION
            WARNS, NEVER REFUSES -- the same bound as every pickup signal in this script (#1485): a label
            can be stale, and a claim that blocks costs the whole assignment. What it changes is the
            reading. The sweep route skips such an issue outright (`-Candidates -SkipLabel awaiting-info-client,awaiting-decision-dev,awaiting-decision-client,awaiting-review-dev,awaiting-review-client,awaiting-pull,awaiting-pull-external,awaiting-action-external,awaiting-action-dev,awaiting-release,awaiting-release-external,awaiting-recurrences-first,awaiting-session-dev,awaiting-recurrences,awaiting-first-recurrence,awaiting-more-recurrences,awaiting-more-info,needs-info,needs-decision,awaiting-decision,awaiting-recurrence,record,dossier,awaiting-owner-act,awaiting-event`);
            the single-issue route used to claim it and print "the work starts here", and a session took
            that literally and chose between the owner's options itself.

            The label names are passed through Format-ForConsole anyway. Only a name that equals a skip
            label (case-insensitively) reaches this function, and applying a label takes triage access
            rather than merely opening an issue -- but it is still tracker text, and the one stripping
            policy is cheaper to apply than to argue an exception to.

        .OUTPUTS
            A string array of lines; EMPTY when no label matched.
    #>
    param(
        [int]$Issue,
        [AllowNull()][string[]]$Labels = @()
    )

    $hit = @(@($Labels) | Where-Object { $_ })
    if ($hit.Count -eq 0) { return @() }
    $named = (@($hit | ForEach-Object { "'$(Format-ForConsole -Text ([string]$_))'" }) -join ', ')
    switch (Get-ParkingWaitKind -Labels $hit) {
        'session' {
            return @(
                "PARKED: #$Issue carries $named -- the issue is workable and was parked for a dedicated"
                'session, not with somebody else. Read the last parking comment for the steps left. When'
                'this session is that session (you were told to work this issue), remove the label and'
                'carry on; a sweep leaves it alone.'
            )
        }
        'other' {
            return @(
                "PARKED: #$Issue carries $named -- a label that parks an issue on something outside this"
                'session (a pull request, a release, an act, a look, a recurrence), and the label a sweep'
                'skips this issue on. Read the parking comment for what it waits on. Until that has'
                'happened, it is not yours to build. If the label is stale (the wait is over), remove it,'
                'then carry on.'
            )
        }
        default {
            return @(
                "PARKED: #$Issue carries $named -- a label that parks an issue with somebody else, and the"
                'label a sweep skips this issue on. It is waiting on an ANSWER, not on a builder: read the'
                'issue for the open question and who it is addressed to. Where the answer is not on the'
                'thread yet, it is not yours to give -- do not pick one of the options and build it.'
                'If the label is stale (the answer is already there), remove it, then carry on.'
            )
        }
    }
}

function Get-ParkingWaitKind {
    <#
        .SYNOPSIS
            What a set of matched parking labels waits on: 'answer', 'other' or 'session' (issue #4193).

        .DESCRIPTION
            THE PARKING VERDICT USED TO BE ONE TEXT FOR EVERY LABEL, written when every parking label
            waited on somebody else's answer (#2518). Measured November 16, 2026: a claim on an issue
            carrying `awaiting-session-dev` (#4066 -- workable, waiting on a session of its own) told the
            session the owner had opened for exactly that work to stop and wait for an answer.

            - 'answer'  -- a decision or information label, current or former name: somebody else's word
                           is owed first, and it is not the claimant's to give.
            - 'session' -- `awaiting-session-dev` and nothing else: the work is ready and waits on a
                           builder, so a session told to work it lifts the label and carries on.
            - 'other'   -- every other parking label: a pull request, a release, an act, a look or a
                           recurrence, none of which an answer settles.

            WHERE SEVERAL MATCH, THE STRICTEST WINS -- answer over other over session -- because an issue
            carries at most one `awaiting-*` label (#2936) and a second is a conflict the claim reports
            separately (Format-ParkingLabelConflict); the verdict must not lift a wait the other label
            still names.

        .OUTPUTS
            'answer', 'other' or 'session'; 'answer' when no label is given, the reading #2518 shipped.
    #>
    param(
        [AllowNull()][string[]]$Labels = @()
    )

    $answer = @('awaiting-decision-dev', 'awaiting-decision-client', 'awaiting-info-client',
        'awaiting-decision', 'awaiting-more-info', 'needs-decision', 'needs-info')
    $hit = @(@($Labels) | Where-Object { $_ } | ForEach-Object { ([string]$_).Trim().ToLowerInvariant() })
    if ($hit.Count -eq 0) { return 'answer' }
    if (@($hit | Where-Object { $answer -contains $_ }).Count -gt 0) { return 'answer' }
    if (@($hit | Where-Object { $_ -ne 'awaiting-session-dev' }).Count -gt 0) { return 'other' }
    return 'session'
}

function Format-ParkingLabelConflict {
    <#
        .SYNOPSIS
            One advisory sentence when an issue carries TWO OR MORE parking labels (issue #2938); EMPTY
            otherwise.

        .DESCRIPTION
            AN ISSUE CARRIES AT MOST ONE `awaiting-*` LABEL (#2936, CONTRIBUTING-portable.md): the label
            names the one reason nothing can move now, and two side by side leave the next reader to work
            out which still holds -- measured in a consumer, `awaiting-pull` beside
            `awaiting-action-external` until the requester corrected it by hand. Both pickup routes already
            hold the labels against the skip list, so this costs no call: it reads the matches they made.

            WARNS, NEVER REFUSES (#1485). Which label still holds is the thread's to say, not this check's,
            so it names them all and points at the rule. Duplicates differing only in case count once.

        .PARAMETER Labels
            The matched parking labels (Select-ParkingLabels).

        .OUTPUTS
            A string; EMPTY when fewer than two distinct labels matched.
    #>
    param(
        [AllowNull()][string[]]$Labels = @()
    )

    $distinct = New-Object System.Collections.Generic.List[string]
    foreach ($label in @(@($Labels) | Where-Object { $_ -and ([string]$_).Trim() })) {
        $name = ([string]$label).Trim()
        if (@($distinct | Where-Object { $_ -ieq $name }).Count -eq 0) { $distinct.Add($name) | Out-Null }
    }
    if ($distinct.Count -lt 2) { return '' }
    $named = (@($distinct | ForEach-Object { "'$(Format-ForConsole -Text ([string]$_))'" }) -join ', ')
    return "TWO PARKING LABELS: $named -- an issue carries at most one awaiting-* label (#2936), so read the thread for the wait that still holds and remove the other."
}

function Format-ClaimOpening {
    <#
        .SYNOPSIS
            The tail of the claim's closing '[OK]' line: 'the work starts here', or a pointer naming
            every pickup verdict that fired above it.

        .DESCRIPTION
            THE HEADLINE MAY NOT CONTRADICT A BLOCK PRINTED ABOVE IT (#1878), and where several fired it
            names them all (#2064) -- naming one of two sends the reader to the block that settles the
            other question. #2518 added a third, the parking label, which is what moved this out of an
            if-chain in the script: three flags would need seven arms there.

        .OUTPUTS
            A string starting with ' -- '.
    #>
    param(
        [switch]$ForeignParked,
        [switch]$PrerequisiteFound,
        [switch]$Parked
    )

    $pending = @()
    if ($ForeignParked) { $pending += 'parked-fix' }
    if ($PrerequisiteFound) { $pending += 'prerequisite' }
    if ($Parked) { $pending += 'parking-label' }
    if ($pending.Count -eq 0) { return ' -- the work starts here.' }
    if ($pending.Count -eq 1) { return " -- but read the $($pending[0]) verdict above before you start." }
    $leading = @($pending[0..($pending.Count - 2)]) -join ', '
    return " -- but read the $leading and $($pending[-1]) verdicts above before you start."
}

function Get-GoalTreeSkips {
    <#
        .SYNOPSIS
            Which open issues of a plan-goal tree a sweep leaves alone, and why: a map of issue number to
            reason, read from ConvertFrom-GoalsGraph's model (goals-lib.ps1).

        .DESCRIPTION
            A PLAN-GOAL TREE IS NOT A BACKLOG (#3961). Measured November 10, 2026 on a consumer: after
            plan-goal filed one goal with 6 milestones and 24 tasks, -Candidates read all 31 as free, and
            none of them was sweep work. So:

            - THE GOAL AND ITS MILESTONES ARE CONTAINERS. A milestone is done once its tasks are, and the
              Goals page reads both as progress bars; there is nothing in them to build.
            - ONLY A GOAL'S NOW IS A STEP. Every later task depends on the ones before it, so it reads
              'not yet Now' and names the Now it waits behind. Now itself is left out of the map, which is
              what keeps it free: plan-goal's page says it is claimed and built like any issue.
            - AN UNPLANNED MILESTONE IS A STEP FOR THE OWNER, NOT FOR A SWEEP. Breaking it down files issues
              only on the owner's agreement to the tree, so even as Now it is skipped.
            - A CLOSED MILESTONE'S LEFTOVER OPEN TASKS no longer count as steps (Get-GoalSteps), so they are
              skipped with that reason rather than read as free.
            - A PARKED NOW DOES NOT HOLD THE GOAL (#4101). The sweep's Now is the first open step that is not
              in -ParkedNumbers, so a task waiting on the owner's look lets the next task in order go free.
              Measured November 14, 2026: goal #4081's Now was parked as awaiting-review-dev, and every task
              behind it read 'not yet Now' -- 0 free for every sweep, against the visible-park carve-out
              (#3552) that exists so a sweep goes on. The order holds and one task per goal stays free; the
              parked tasks are left out of the map, so their own label skips them. An unplanned milestone
              still stops the walk: breaking it down is the owner's step, and what lies behind it is not
              planned yet. plan-goal -Next keeps the goal's own Now, since that view is the owner's.
            - A NOW IN FLIGHT ELSEWHERE DOES NOT HOLD THE GOAL EITHER (#4105). A task another sweep has claimed
              ('held') or pushed a branch for ('branch') is walked past the same way, so a second sweep beside
              a running one takes the next task in order. Measured November 14, 2026: goal #4081's Now had
              advanced past a parked task to #4086, a sweep on another machine had claimed it two minutes
              earlier, and the second sweep read 0 free. Each sweep still gets one task per goal; this tag's
              own claim is not in -InFlightNumbers, so it stays this sweep's Now. Accepted by the owner: a task
              that depends on the one before it can be built early.

            Pure: the caller makes the one GraphQL read.

        .PARAMETER Goals
            ConvertFrom-GoalsGraph's output.

        .PARAMETER ParkedNumbers
            The open issues the sweep skips by a parking label. Empty keeps the goal's own Now.

        .PARAMETER InFlightNumbers
            The open issues another session is on: 'held' by another tag, or 'branch' on the remote without
            a marker (#4105). Never this tag's own 'mine'. Empty changes nothing.

        .OUTPUTS
            A hashtable, issue number -> reason. Empty for no goals.
    #>
    param([AllowNull()][object[]]$Goals = @(), [AllowNull()][int[]]$ParkedNumbers = @(), [AllowNull()][int[]]$InFlightNumbers = @())

    $parked = @(@($ParkedNumbers) | Where-Object { $_ })
    $inFlight = @(@($InFlightNumbers) | Where-Object { $_ })
    $skips = @{}
    # ConvertFrom-GoalsGraph returns its array whole (a leading comma), so a caller's @() nests it once;
    # the pipeline unrolls that level again, and a plain list passes through unchanged.
    foreach ($g in @(@($Goals) | ForEach-Object { $_ } | Where-Object { $_ })) {
        $gn = [int]$g.Number
        $nowNumber = 0
        $passed = New-Object System.Collections.Generic.List[int]
        $passedNotes = New-Object System.Collections.Generic.List[string]
        # Get-GoalSteps returns its array whole, so it is iterated as it comes.
        foreach ($step in (Get-GoalSteps -Goal $g)) {
            $sn = [int]$step.Item.Number
            if (-not $step.Unplanned -and $parked -contains $sn) { $passed.Add($sn) | Out-Null; $passedNotes.Add("#$sn parked") | Out-Null; continue }
            if (-not $step.Unplanned -and $inFlight -contains $sn) { $passed.Add($sn) | Out-Null; $passedNotes.Add("#$sn held") | Out-Null; continue }
            $nowNumber = $sn
            break
        }
        $parkedNote = if ($passedNotes.Count -gt 0) { " ($($passedNotes -join ', '))" } else { '' }
        $nowText = if ($nowNumber) { "goal #$gn's Now is #$nowNumber$parkedNote" }
                   elseif ($passed.Count -gt 0) { "every open step of goal #$gn is parked or in flight$parkedNote" }
                   else { "goal #$gn has no open step" }
        $skips[$gn] = "plan-goal container: goal #$gn is done once its milestones are"
        foreach ($m in @(@($g.Milestones) | Where-Object { $_ })) {
            $mn = [int]$m.Number
            $tasks = @(@($m.Tasks) | Where-Object { $_ })
            if (-not $m.Closed) {
                if ($tasks.Count -eq 0) {
                    $skips[$mn] = "plan-goal milestone of goal #${gn} with no tasks yet: breaking it down is the owner's step (plan-goal), not a sweep's"
                } else {
                    $skips[$mn] = "plan-goal container: milestone of goal #$gn, done once its tasks are"
                }
            }
            foreach ($t in $tasks) {
                if ($t.Closed) { continue }
                $tn = [int]$t.Number
                if ($m.Closed) {
                    $skips[$tn] = "plan-goal task under closed milestone #$mn of goal #${gn}: no longer a step"
                } elseif ($tn -ne $nowNumber -and -not $passed.Contains($tn)) {
                    $skips[$tn] = "plan-goal task, not yet Now: $nowText"
                }
            }
        }
    }
    return $skips
}

function Get-SweepCandidates {
    <#
        .SYNOPSIS
            Which open issues a sweep may pick up next, out of one `gh issue list` payload: free, this
            tag's already, held by another tag, or skipped -- with the reason.

        .DESCRIPTION
            ONE READ FOR THE WHOLE BACKLOG. The alternative is a per-issue query, which on a board of a
            hundred issues is a hundred round-trips before any work starts -- and a sweep that spends a
            minute choosing is a sweep nobody runs. `gh issue list --json number,title,labels,comments`
            answers all of it at once.

            THE ORDER IS THE ISSUE NUMBER, ASCENDING, and that is a decision rather than a default:
            oldest first is the only order six machines reading the same board agree on without
            coordinating, so two sessions starting at the same moment collide on ONE issue and then
            diverge, rather than racing down the list together.

            A SKIP IS NOT A VERDICT ABOUT THE WORK. A label the caller named (awaiting-info-client, blocked) means
            the issue is parked with somebody else, and an explicitly excluded number means a person
            said so. Both are reported with their reason rather than silently dropped, because a sweep
            that says "nothing to do" while it is hiding six issues has told the operator nothing.

            IT JUDGES AND NEVER WRITES. The claim is a separate step and stays one: between this read
            and that write a session may still find the issue is not its repo's work at all -- an
            external ticket owned by somebody outside the team is the case the BWJ board measured
            (#722) -- and a scan that claimed as it went would have taken those before anybody looked.

        .PARAMETER Json
            The payload text of `gh issue list --json number,title,labels,comments`.

        .PARAMETER Tag
            This session's tag, so its own claims read as 'mine' rather than 'held'.

        .PARAMETER Marker
            The marker names to recognise (see Get-ClaimMarkerPattern).

        .PARAMETER SkipLabel
            Label names that park an issue with somebody else. Compared case-insensitively.

        .PARAMETER SkipIssue
            Issue numbers held out of this round by hand.

        .PARAMETER Author
            A login (#4337): every open issue NOT opened by it reads 'skipped' with the reason
            'not authored by <login>', compared case-insensitively. An issue whose payload carries no
            author cannot be shown to be the login's, so it reads the same. Empty (the default) filters
            nothing. A number held out by hand keeps its own reason; this check comes before the labels.

        .PARAMETER Branches
            Get-RemoteIssueBranches' records (issue #2392). An issue no marker holds but a branch on the
            remote names reads 'branch', not 'free': somebody worked it without -Tag, and a marker is not
            the only way to be on an issue. A marker still wins over a branch -- 'mine' and 'held' are the
            stronger statement, and a take-over reads the branch for itself.

        .PARAMETER GoalSkips
            Get-GoalTreeSkips' map (#3961): the issues of a plan-goal tree that are not sweep work, each
            read 'skipped' with its reason. An issue labelled -GoalLabel reads as a container even when the
            map does not name it, because the label alone says so and costs no read.

        .PARAMETER GoalLabel
            The label that makes an issue a goal (goals-lib's Get-GoalLabel). Default 'goal'.

        .PARAMETER NowUnix
            The current time as unix seconds, for the branch's age. Defaults to now; a test pins it.

        .OUTPUTS
            An array of records, ascending by number -- Number, Title, Verdict, Holder, Reason --
            where Verdict is 'free' | 'mine' | 'held' | 'branch' | 'skipped'. EMPTY for empty or
            unparseable input.
    #>
    param(
        [string]$Json,
        [string]$Tag = '',
        [AllowNull()][string[]]$Marker = @('claim-tag'),
        [AllowNull()][string[]]$SkipLabel = @(),
        [AllowNull()][int[]]$SkipIssue = @(),
        [string]$Author = '',
        [AllowNull()][object[]]$Branches = @(),
        [AllowNull()][hashtable]$GoalSkips = @{},
        [string]$GoalLabel = 'goal',
        [long]$NowUnix = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    )

    if ($null -eq $GoalSkips) { $GoalSkips = @{} }
    if (-not $Json -or -not $Json.Trim()) { return @() }
    try { $parsed = $Json | ConvertFrom-Json } catch { return @() }
    if ($null -eq $parsed) { return @() }

    $skipLabels = @(@($SkipLabel) | Where-Object { $_ -and ([string]$_).Trim() } | ForEach-Object { ([string]$_).Trim() })
    $skipIssues = @(@($SkipIssue) | Where-Object { $_ })
    $authorLogin = if ($Author) { $Author.Trim() } else { '' }

    $out = New-Object System.Collections.Generic.List[object]
    foreach ($issue in @(@($parsed) | Where-Object { $_ })) {
        if (-not $issue.PSObject.Properties['number']) { continue }
        $number = [int]$issue.number
        $title = if ($issue.PSObject.Properties['title']) { [string]$issue.title } else { '' }

        $labels = @(Get-IssueLabelNames -Issue $issue)

        $verdict = 'free'
        $holder = ''
        $reason = ''
        $issueAuthor = if ($issue.PSObject.Properties['author'] -and $issue.author -and $issue.author.PSObject.Properties['login']) { [string]$issue.author.login } else { '' }

        if ($skipIssues -contains $number) {
            $verdict = 'skipped'
            $reason = 'held out of this round by number'
        } elseif ($authorLogin -and $issueAuthor -ine $authorLogin) {
            $verdict = 'skipped'
            $reason = "not authored by $authorLogin"
        } else {
            $hit = @(Select-ParkingLabels -Labels $labels -SkipLabel $skipLabels)
            if ($hit.Count -gt 0) {
                $verdict = 'skipped'
                $reason = "label '$($hit[0])'"
                # WHICH DEVELOPER (#4208): a -dev park that names its decider says so here, so the owner
                # sweeps -- and a person reading this list -- see whose answer it waits on.
                if ([string]$hit[0] -like 'awaiting-*-dev') {
                    $issueComments = if ($issue.PSObject.Properties['comments']) { @($issue.comments) } else { @() }
                    $issueBody = if ($issue.PSObject.Properties['body']) { [string]$issue.body } else { '' }
                    $decider = Get-ParkDecider -Comments $issueComments -Body $issueBody
                    if ($decider) { $reason = "$reason; decider @$decider" }
                }
                $conflict = Format-ParkingLabelConflict -Labels $hit
                if ($conflict) { $reason = "$reason; $conflict" }
            } elseif ($GoalSkips.ContainsKey($number)) {
                $verdict = 'skipped'
                $reason = [string]$GoalSkips[$number]
            } elseif ($GoalLabel -and @($labels | Where-Object { $_ -ieq $GoalLabel }).Count -gt 0) {
                $verdict = 'skipped'
                $reason = "plan-goal container: labelled '$GoalLabel'"
            }
        }

        if ($verdict -eq 'free') {
            # The records come from this one element, re-serialised: Get-ClaimRecords reads the shape
            # `gh issue view` returns, and one element of a list payload carries the same 'comments'
            # array under a different root. Re-serialising is cheaper than a second parser, and it keeps
            # exactly one place where a comment body is read.
            $records = @()
            if ($issue.PSObject.Properties['comments']) {
                $records = @(Get-ClaimRecords -Json (([pscustomobject]@{ comments = @($issue.comments) }) | ConvertTo-Json -Depth 8) -Marker $Marker)
            }
            $verdictRecord = Get-TagClaimVerdict -Tag $Tag -State 'OPEN' -Records $records
            switch ($verdictRecord.Code) {
                'already-yours' { $verdict = 'mine';  $reason = 'this tag claimed it' }
                'held'          { $verdict = 'held';  $holder = @($verdictRecord.Holders)[0]; $reason = "claimed by $holder$(Format-ClaimHolderNote -Tag $Tag -Holder $holder)" }
                'no-tag'        { $verdict = 'free';  $reason = '' }
                default         { $verdict = 'free';  $reason = '' }
            }
        }

        if ($verdict -eq 'free') {
            # NEWEST BRANCH FIRST, because it is the one a reader deciding "is somebody on this now?"
            # needs; the count says whether there are more.
            $own = @(@($Branches) | Where-Object { $_ -and $_.PSObject.Properties['Issue'] -and [int]$_.Issue -eq $number } |
                     Sort-Object -Property CommitUnix -Descending)
            if ($own.Count -gt 0) {
                $newest = $own[0]
                $verdict = 'branch'
                $holder = [string]$newest.Author
                $age = if ([long]$newest.CommitUnix -gt 0) { Format-CommitAge -Seconds ($NowUnix - [long]$newest.CommitUnix) } else { 'at an unknown time' }
                $more = if ($own.Count -gt 1) { " (+$($own.Count - 1) more)" } else { '' }
                $reason = "no claim marker, but $($newest.Branch)$more is on the remote -- $holder, $age"
            }
        }

        $out.Add([pscustomobject]@{
            Number  = $number
            Title   = $title
            Verdict = $verdict
            Holder  = $holder
            Reason  = $reason
        }) | Out-Null
    }

    return @($out | Sort-Object -Property Number)
}

function Get-ParkingWaitReferences {
    <#
        .SYNOPSIS
            What an `awaiting-pull` issue waits on, read out of its parking comment: the `#<n>` numbers and
            the branch names in the clause after "waiting on".

        .DESCRIPTION
            THE LABEL NEVER CAME OFF BY ITSELF (#3136). `awaiting-pull` is defined as coming off when the
            blocking pull request merges, and nothing made that happen: measured October 19, 2026, two
            issues stayed skipped by every sweep after both their blockers had merged (#3126 on a branch,
            #3127 on #3119's pull request). The parking comment is the only record of what is awaited, so
            this reads it, and -Candidates asks the tracker whether each reference has landed.

            THE LAST PARKING COMMENT, AND ONLY ITS "WAITING ON" CLAUSE. A comment counts when it says
            "parked" and "waiting on" -- the form the github-issues-sweep skill prescribes. The clause ends at the
            first sentence end, ' -- ' or opening parenthesis, because what follows is explanation: #3126's
            comment goes on to cite a file path that is branch-shaped. Not at a comma: #3130 waits on
            "#3131, #3132, #3133 and #3134", and a list cut at its first comma clears on one of four.

            THE TWO EXTERNAL WAITS READ THE SAME CLAUSE (#3572). `awaiting-pull-external` names its blocker
            as `owner/repo#n`, which comes back in External and is kept out of Issues and Branches: read as
            local, `DKJ-Solutions/dkj-lifehub#577` was a branch `DKJ-Solutions/dkj-lifehub` and this repo's
            #577. `awaiting-release-external` names `owner/repo`, which comes back in Repos. Its wait is
            "the next release after the park", so Since carries when the parking comment was written.

            THE BODY, WHEN NO COMMENT PARKS IT (#4028). An issue parked at filing, its label set in the same
            `gh issue create`, has no parking comment: what it waits on is in its body. Measured November 12,
            2026: #4025 was filed under `awaiting-pull`, its blocker merged as #4026 the same day, and every
            sweep still read it as skipped. So -Body is read with the same clause grammar, and only when no
            comment carries one, since a later parking comment is the newer word. The body needs no
            authorAssociation check: the label it sits beside can only be set by somebody with a hand on the
            repo. Since stays '' for a body, so an `awaiting-release-external` parked there is still unread.

        .PARAMETER Comments
            The issue's comments as `gh issue list --json comments` returns them (objects with a body, and
            a createdAt the caller dates the park by).

        .PARAMETER Body
            The issue's own body, read only when no comment parks it.

        .OUTPUTS
            @{ Issues = [int[]]; Branches = [string[]]; External = [string[]]; Repos = [string[]];
            Since = [string] } -- all empty when no parking comment names one. External holds `owner/repo#n`;
            Repos holds every branch-shaped name with exactly one slash, so it overlaps Branches and the
            caller reads whichever its label means. Since is the parking comment's createdAt, round-trip
            formatted, or '' where the comment carries none.
    #>
    param([AllowNull()][object[]]$Comments = @(), [AllowNull()][AllowEmptyString()][string]$Body = '')

    $issues = New-Object System.Collections.Generic.List[int]
    $branches = New-Object System.Collections.Generic.List[string]
    $external = New-Object System.Collections.Generic.List[string]
    $repos = New-Object System.Collections.Generic.List[string]
    $clause = ''
    $since = ''
    foreach ($c in @(@($Comments) | Where-Object { $_ })) {
        # ONLY A COMMENT FROM SOMEBODY WITH A HAND ON THE REPO PARKS (#3572 review). Anybody who can comment
        # could otherwise append "parked, waiting on cli/cli#1" and turn the issue stale-park. A comment
        # without the field (a fixture) is read as before.
        if ($c.PSObject.Properties['authorAssociation'] -and [string]$c.authorAssociation -notin @('OWNER', 'MEMBER', 'COLLABORATOR')) { continue }
        # NOT `$body` (#4310): PowerShell names are case-insensitive, so that overwrote -Body, and an issue
        # parked at filing that later got any comment read its last comment instead of its body.
        $commentText = if ($c.PSObject.Properties['body']) { [string]$c.body } else { '' }
        $m = [regex]::Match($commentText, '(?is)\bparked\b.*?\bwaiting on\b(?<w>.*)')
        if ($m.Success) {
            $clause = $m.Groups['w'].Value
            # PowerShell 7's ConvertFrom-Json hands a date back as [datetime], 5.1 as the ISO string.
            $at = if ($c.PSObject.Properties['createdAt']) { $c.createdAt } else { $null }
            $since = if ($at -is [datetime]) { ([DateTimeOffset]$at).ToString('o') } elseif ($at) { [string]$at } else { '' }
        }
    }
    if (-not $clause -and $Body) {
        $m = [regex]::Match($Body, '(?is)\bparked\b.*?\bwaiting on\b(?<w>.*)')
        if ($m.Success) { $clause = $m.Groups['w'].Value }
    }
    if ($clause) {
        # A HIDDEN MARKER IS NOT PART OF WHAT IS AWAITED (#4400): a review park's parked-tag marker follows the
        # reason, and a reason ending in '?' or '!' would otherwise run on into it and read its machine/account as a branch.
        $clause = $clause -replace '(?s)<!--.*?-->', ' '
        $clause = ([regex]::Split($clause, '(?<=\S)[.;:]\s|\s--\s|\s\(|\r?\n'))[0]
        $crossRepo = '(?<![\w./-])(?<repo>[A-Za-z0-9][\w.-]*/[\w.-]*[A-Za-z0-9_])#(?<n>\d+)'
        foreach ($x in [regex]::Matches($clause, $crossRepo)) {
            $v = "$($x.Groups['repo'].Value)#$($x.Groups['n'].Value)"
            if (-not $external.Contains($v)) { $external.Add($v) }
        }
        $local = [regex]::Replace($clause, $crossRepo, ' ')
        # Not after a name: `dkj-recipes#29` is another repo's number with its owner left off, never this one's.
        foreach ($n in [regex]::Matches($local, '(?<![\w.-])#(\d+)')) {
            # A '#'-number past Int32 (a Shopify theme id) is no issue of this repo's (#4837, as #4822).
            $v = 0
            if (-not [int]::TryParse($n.Groups[1].Value, [ref]$v)) { continue }
            if (-not $issues.Contains($v)) { $issues.Add($v) }
        }
        foreach ($b in [regex]::Matches($local, '(?<![\w#/.-])[A-Za-z0-9][\w.-]*/[\w./-]*[\w-]')) {
            if (-not $branches.Contains($b.Value)) { $branches.Add($b.Value) }
            if ($b.Value -match '^[^/]+/[^/]+$' -and -not $repos.Contains($b.Value)) { $repos.Add($b.Value) }
        }
    }
    return @{ Issues = [int[]]@($issues); Branches = [string[]]@($branches); External = [string[]]@($external)
              Repos = [string[]]@($repos); Since = $since }
}

function Get-ParkDecisionAnswer {
    <#
        .SYNOPSIS
            The decision comment posted on an `awaiting-decision-*` issue after it was parked, as
            @{ Author; At }, or $null when there is none.

        .DESCRIPTION
            NOTHING TOOK THE LABEL OFF (#4186). CONTRIBUTING-portable says `awaiting-decision-client` comes off
            when that person answers, and nothing made that happen: measured November 16, 2026 in a BWJ store,
            two issues got their client's answer as a comment and stayed skipped by every pickup route until the
            owner asked why. The answer was posted from a session without the plugin loaded, which is the normal
            route for a client's word, so a safety net has to read the tracker rather than wait for a tool.

            A DECISION IS A COMMENT OPENING 'Decision (' -- the form github-issues-sweep-decisions writes ("Decision
            (<who>, <date>): <the answer>"), and the one the issue's own decisions were posted in. It counts only
            AFTER the last parking comment (the one saying "parked" and "waiting on"), so an issue decided once
            and parked again on a new question stays parked. With no parking comment (parked at filing) any
            decision comment counts.

            THE SAME TRUST RULE AS A PARKING COMMENT: only somebody with a hand on the repo (OWNER, MEMBER,
            COLLABORATOR) records a decision, since this turns a parked issue into work. A comment without the
            field (a fixture) is read as before. A client outside the repo has their answer relayed by one.

            A 'Not now (' RECORD WITHDRAWS IT (#5452). github-issues-sweep-decisions step 3 writes "Not now (<who>,
            <date>)" when a decision is put off or taken back; read as nothing, a withdrawn decision still read as
            answered, so -Candidates printed the lines that unpark it and would have handed a sweep work the owner
            had just withdrawn (measured December 28, 2026). So it clears the answer as a new parking comment does,
            under the same trust rule, and a later 'Decision (' sets it again.
    #>
    param([AllowNull()][object[]]$Comments = @())

    $answer = $null
    foreach ($c in @(@($Comments) | Where-Object { $_ })) {
        if ($c.PSObject.Properties['authorAssociation'] -and [string]$c.authorAssociation -notin @('OWNER', 'MEMBER', 'COLLABORATOR')) { continue }
        $body = if ($c.PSObject.Properties['body']) { [string]$c.body } else { '' }
        if ([regex]::IsMatch($body, '(?is)\bparked\b.*?\bwaiting on\b')) { $answer = $null; continue }
        if ($body.TrimStart() -cmatch '^Not now \(') { $answer = $null; continue }
        if ($body.TrimStart() -cmatch '^Decision \(') {
            $who = if ($c.PSObject.Properties['author'] -and $c.author -and $c.author.PSObject.Properties['login']) { [string]$c.author.login } else { '' }
            $at = if ($c.PSObject.Properties['createdAt']) { $c.createdAt } else { $null }
            $atText = if ($at -is [datetime]) { ([DateTimeOffset]$at).ToString('o') } elseif ($at) { [string]$at } else { '' }
            $answer = @{ Author = $who; At = $atText }
        }
    }
    return $answer
}

function Test-PublishedSince {
    <#
        .SYNOPSIS
            Whether a release published at -Published came after -Since -- the one comparison both external
            waits turn on (#3572).

        .DESCRIPTION
            FALSE WHENEVER EITHER SIDE IS UNREAD. An empty or unparseable time is an unread answer, and an
            unread answer keeps the issue skipped, the same bound the awaiting-pull read keeps (#3136): a
            wait wrongly read as cleared hands the sweep work it cannot do yet.

        .PARAMETER Published
            The release's published_at, as the GitHub API writes it.

        .PARAMETER Since
            What the wait started at: the parking comment's createdAt, or the moment an upstream blocker
            merged.
    #>
    param([string]$Published = '', [string]$Since = '')

    $inv = [Globalization.CultureInfo]::InvariantCulture
    $p = [DateTimeOffset]::MinValue
    $s = [DateTimeOffset]::MinValue
    if (-not [DateTimeOffset]::TryParse($Published, $inv, [Globalization.DateTimeStyles]::AssumeUniversal, [ref]$p)) { return $false }
    if (-not [DateTimeOffset]::TryParse($Since, $inv, [Globalization.DateTimeStyles]::AssumeUniversal, [ref]$s)) { return $false }
    return ($p -gt $s)
}

function Get-ShelveAfterDays {
    <#
        .SYNOPSIS
            How many days a park waits on another party before -Candidates names it 'shelve' (#5029).
    #>
    return 6
}

function Get-ShelveLabels {
    <#
        .SYNOPSIS
            The parking labels a long wait is shelved under: closed as not planned, the label kept (#5029).

        .DESCRIPTION
            ONLY A WAIT ON ANOTHER PARTY. An external event, a client or requester, another issue's or
            repo's pull request, another repo's release, a recurrence. Such a wait can run for weeks, and
            while it does the issue fills the open list with work nobody can do. Closed as not planned
            with its label kept, it still waits, and #3494 already names that close as the sanctioned way
            to stop a park cluttering the list.

            THE -dev WAITS STAY OPEN: they are the owner's own queue, and github-issues-sweep-decisions
            and -reviews read only open issues, so a shelved one would never be put to the owner again.
            'awaiting-session-dev' is workable work. 'awaiting-release' stays open because cut-release
            lists the OPEN issues under it as the work the cut unblocks.
    #>
    return @('awaiting-action-external', 'awaiting-decision-client', 'awaiting-review-client', 'awaiting-info-client',
             'awaiting-pull', 'awaiting-pull-external', 'awaiting-release-external',
             'awaiting-recurrences-first', 'awaiting-recurrences')
}

function Get-ParkStartedAt {
    <#
        .SYNOPSIS
            When an issue's current park started, out of its events (`gh api repos/<r>/issues/<n>/events`):
            the created_at of the last event that added -Label or reopened the issue; '' when none did.

        .DESCRIPTION
            THE LABEL EVENT, NOT THE PARKING COMMENT, dates a park for shelving (#5029): a park set at
            filing or by hand has no comment, and an issue's own createdAt would shelve one filed a month ago
            and parked yesterday. The LAST such event wins, since a label lifted and set again starts a new wait.

            A REOPEN STARTS THE CLOCK AGAIN: the shelve comment invites a person to reopen by hand, and the
            label stays, so dated by the label alone the next sweep would shelve that reopen straight back.
    #>
    param([AllowNull()][object[]]$Events = @(), [string]$Label = '')

    $at = ''
    foreach ($e in @($Events)) {
        if (-not $e -or -not $e.PSObject.Properties['event']) { continue }
        $kind = "$($e.event)"
        if ($kind -eq 'labeled') {
            $name = if ($e.PSObject.Properties['label'] -and $e.label -and $e.label.PSObject.Properties['name']) { "$($e.label.name)" } else { '' }
            if ($name -ine $Label) { continue }
        } elseif ($kind -ne 'reopened') { continue }
        $c = $e.created_at
        $at = if ($c -is [datetime]) { ([DateTimeOffset]$c).ToString('o') } elseif ($c) { [string]$c } else { $at }
    }
    return $at
}

function Test-ShelvedBySweep {
    <#
        .SYNOPSIS
            Whether a closed issue was shelved by a sweep: one of its comments opens with Format-ShelveComment's
            'Shelved: ' (#5029). Only such an issue is ever named 'reopen' -- an issue a person closed as not
            planned for a real reason, with a stale parking label left on it, is not this mechanism's to reopen.
    #>
    param([AllowNull()][object[]]$Comments = @())

    foreach ($c in @($Comments)) {
        if ($c -and $c.PSObject.Properties['body'] -and "$($c.body)".StartsWith('Shelved: ')) { return $true }
    }
    return $false
}

function Get-ParkAgeDays {
    <#
        .SYNOPSIS
            Whole days from -Since to -Now; -1 when -Since is unread, so an undated park is never shelved.
    #>
    param([string]$Since = '', [DateTimeOffset]$Now = [DateTimeOffset]::UtcNow)

    $s = [DateTimeOffset]::MinValue
    if (-not [DateTimeOffset]::TryParse($Since, [Globalization.CultureInfo]::InvariantCulture,
            [Globalization.DateTimeStyles]::AssumeUniversal, [ref]$s)) { return -1 }
    return [int][Math]::Floor(($Now - $s).TotalDays)
}

function ConvertTo-UtcInstant {
    <#
        .SYNOPSIS
            A time as a UTC DateTimeOffset, or $null when it cannot be read (#5442).

        .DESCRIPTION
            Windows PowerShell 5.1's ConvertFrom-Json turns an ISO timestamp into a DateTime, while a raw payload
            text stays a string, so both are accepted, with DateTimeOffset itself.
    #>
    param([AllowNull()][object]$Value)
    if ($null -eq $Value) { return $null }
    if ($Value -is [DateTimeOffset]) { return $Value.ToUniversalTime() }
    if ($Value -is [DateTime]) {
        $dt = $Value
        if ($dt.Kind -eq [DateTimeKind]::Unspecified) { $dt = [DateTime]::SpecifyKind($dt, [DateTimeKind]::Utc) }
        return ([DateTimeOffset]$dt).ToUniversalTime()
    }
    $text = ([string]$Value).Trim()
    if (-not $text) { return $null }
    $s = [DateTimeOffset]::MinValue
    if ([DateTimeOffset]::TryParse($text, [Globalization.CultureInfo]::InvariantCulture,
            [Globalization.DateTimeStyles]::AssumeUniversal, [ref]$s)) { return $s.ToUniversalTime() }
    return $null
}

function Get-LatestParkCommentTime {
    <#
        .SYNOPSIS
            When the issue's latest park comment was written, or $null for none (#5442).

        .DESCRIPTION
            A park comment is the one Format-ParkComment writes: its body starts with "Parked by " (a sweep, or
            "@<account>" for the interactive review park) and carries the "waiting on" clause. -Comments is the
            `gh issue view --json comments` array. The latest by createdAt wins; a comment whose time cannot be
            read is skipped rather than guessed.
    #>
    param([AllowNull()][object[]]$Comments = @())
    $latest = $null
    foreach ($c in @($Comments)) {
        if (-not $c -or -not $c.PSObject.Properties['body'] -or -not $c.PSObject.Properties['createdAt']) { continue }
        $body = [string]$c.body
        if (-not $body.StartsWith('Parked by ') -or $body -notmatch 'waiting on') { continue }
        $t = ConvertTo-UtcInstant -Value $c.createdAt
        if ($null -eq $t) { continue }
        if ($null -eq $latest -or $t -gt $latest) { $latest = $t }
    }
    return $latest
}

function Get-ParkFreshnessVerdict {
    <#
        .SYNOPSIS
            Whether a review park is still current: did the builder push after parking (#5442)?

        .DESCRIPTION
            -TakeOver -Parked trusts the review label, and the label can be stale: a builder who parked, then
            resumed and pushed, is mid-flight again. A commit on the branch newer than the park comment is that
            return. The grace absorbs clock skew -- the commit date is the builder's clock, the comment's the
            tracker's, and a park pushes and then comments, so the park commit normally precedes the comment.

        .PARAMETER ParkedAtUtc
            When the latest park comment was written (Get-LatestParkCommentTime). $null when there is none.

        .PARAMETER LastCommitUtc
            The committer date of the branch head on origin. $null when unread.

        .PARAMETER GraceSeconds
            How far past the park a commit may be and still count as the park's own. Default 120.

        .OUTPUTS
            Code -- 'fresh' (commit not newer than park + grace), 'resumed' (newer), 'unknown' (either time
            unreadable). DeltaSeconds -- commit minus park, or $null when unknown.
    #>
    param(
        [AllowNull()][object]$ParkedAtUtc = $null,
        [AllowNull()][object]$LastCommitUtc = $null,
        [int]$GraceSeconds = 120
    )
    $park = ConvertTo-UtcInstant -Value $ParkedAtUtc
    $commit = ConvertTo-UtcInstant -Value $LastCommitUtc
    if ($null -eq $park -or $null -eq $commit) {
        return [pscustomobject]@{ Code = 'unknown'; DeltaSeconds = $null }
    }
    $delta = [int][Math]::Floor(($commit - $park).TotalSeconds)
    $code = if ($delta -gt $GraceSeconds) { 'resumed' } else { 'fresh' }
    return [pscustomobject]@{ Code = $code; DeltaSeconds = $delta }
}

function Format-AgeText {
    <#
        .SYNOPSIS
            A short age such as "2d 3h", "5h 12m" or "7m" from -Since to -Now; 'unread' for $null (#5442).
    #>
    param([AllowNull()][object]$Since = $null, [DateTimeOffset]$Now = [DateTimeOffset]::UtcNow)
    $s = ConvertTo-UtcInstant -Value $Since
    if ($null -eq $s) { return 'unread' }
    $span = $Now - $s
    if ($span.TotalSeconds -lt 0) { return 'in the future' }
    if ($span.TotalDays -ge 1) { return ('{0}d {1}h' -f [int][Math]::Floor($span.TotalDays), $span.Hours) }
    if ($span.TotalHours -ge 1) { return ('{0}h {1}m' -f [int][Math]::Floor($span.TotalHours), $span.Minutes) }
    return ('{0}m' -f [int][Math]::Floor($span.TotalMinutes))
}

function Format-ShelveComment {
    <#
        .SYNOPSIS
            The comment a shelve closes an issue with (#5029). Its first word is what the reopen half reads by eye.
    #>
    param([string]$Label = '', [int]$Days = 0)
    return "Shelved: still parked as '$Label' after $Days days, so it is closed as not planned to keep the open list readable. The label stays, and it waits on as before: a sweep reopens it when what it waits on clears, or reopen it by hand."
}

function Get-OwnTagClaims {
    <#
        .SYNOPSIS
            Which open issues carry a claim marker of THIS tag, out of one `gh issue list` payload -- the
            set -ReleaseAll acts on (issue #2395).

        .DESCRIPTION
            THIS TAG'S OWN MARKERS AND NOTHING ELSE, which is the whole bound. An issue another tag holds
            is not returned at all, and on an issue both hold only this tag's records are carried -- so
            the caller cannot delete another session's marker by construction rather than by care. The
            same bound -Release already keeps for one issue; the owner's first proposal (#2395) was a
            wipe of every marker and assignee, rejected because the other markers are other machines'
            and colleagues' live claims and deleting them recreates the duplicate-work hazard #2207 and
            #2243 closed.

            AND A MARKER COUNTS ONLY WHERE ITS AUTHOR IS THE TAG'S ACCOUNT. The tag is text inside a
            comment, so matching it alone would let anybody who can comment plant this tag on an issue
            and have -Apply release it. A tag with no account half returns nothing.

            THE ASSIGNEE IS REPORTED, NEVER DECIDED ON. Assigned says whether -Account is among the
            issue's assignees, so the caller removes the assignee a tag claim wrote beside its marker. An
            issue with this account assigned and no marker of this tag is not returned: in tag mode a
            bare assignee is whose TICKET this is, not a claim, and it is not this function's to drop.

            ONE READ FOR THE WHOLE BACKLOG, for the reason Get-SweepCandidates gives: a per-issue query
            is a round-trip per issue before anything is released.

        .PARAMETER Json
            The payload text of `gh issue list --json number,title,assignees,comments`.

        .PARAMETER Tag
            This session's tag. Compared case-insensitively, as everywhere else a tag is.

        .PARAMETER Account
            The login a tag claim writes as its assignee (Resolve-ClaimAccount's answer).

        .PARAMETER Marker
            The marker names to recognise (see Get-ClaimMarkerPattern).

        .OUTPUTS
            An array of records, ascending by number -- Number, Title, Records, Assigned -- where
            Records holds only this tag's markers and is never empty. EMPTY for empty or unparseable
            input, or a backlog this tag holds nothing on.
    #>
    param(
        [string]$Json,
        [string]$Tag = '',
        [string]$Account = '',
        [AllowNull()][string[]]$Marker = @('claim-tag')
    )

    if (-not $Json -or -not $Json.Trim()) { return @() }
    $ownTag = $Tag.Trim()
    if (-not $ownTag) { return @() }
    $slash = $ownTag.LastIndexOf('/')
    $tagAccount = if ($slash -ge 0) { $ownTag.Substring($slash + 1).Trim() } else { '' }
    if (-not $tagAccount) { return @() }
    try { $parsed = $Json | ConvertFrom-Json } catch { return @() }
    if ($null -eq $parsed) { return @() }

    $out = New-Object System.Collections.Generic.List[object]
    foreach ($issue in @(@($parsed) | Where-Object { $_ })) {
        if (-not $issue.PSObject.Properties['number']) { continue }
        if (-not $issue.PSObject.Properties['comments']) { continue }
        # Re-serialised into the shape Get-ClaimRecords reads, as Get-SweepCandidates does, so a comment
        # body is still read in exactly one place.
        $records = @(Get-ClaimRecords -Json (([pscustomobject]@{ comments = @($issue.comments) }) | ConvertTo-Json -Depth 8) -Marker $Marker)
        # THE AUTHOR MUST BE THE TAG'S OWN ACCOUNT, not only the text. The tag inside a marker is free
        # text anybody who can comment may write, and the tags in use are printed in this repo's own
        # docstrings -- so a marker planted by somebody else would otherwise be swept in as this tag's,
        # and -Apply would drop an assignee on the strength of a stranger's comment. gh writes a claim
        # comment as the gh account the tag's second half names (Get-ClaimTag), so a genuine marker
        # always carries that author.
        $own = @($records | Where-Object { $_.Tag -ieq $ownTag -and $_.Author -and $_.Author -ieq $tagAccount })
        if ($own.Count -eq 0) { continue }

        $assigned = $false
        if ($Account.Trim()) {
            $logins = @(Get-AssigneeLogins -Json (([pscustomobject]@{ assignees = @($(if ($issue.PSObject.Properties['assignees']) { $issue.assignees })) }) | ConvertTo-Json -Depth 5))
            $assigned = @($logins | Where-Object { $_ -ieq $Account.Trim() }).Count -gt 0
        }

        $out.Add([pscustomobject]@{
            Number   = [int]$issue.number
            Title    = $(if ($issue.PSObject.Properties['title']) { [string]$issue.title } else { '' })
            Records  = $own
            Assigned = $assigned
        }) | Out-Null
    }
    return @($out | Sort-Object -Property Number)
}

function Test-ParkLabel {
    <#
        .SYNOPSIS
            Whether -Park names a label a sweep may park with (issue #3907): a well-formed awaiting-* name
            that is also in -Allowed, the skip list the sweeps read. A name outside it would park the issue
            in name only, since -Candidates would still read it as free (Victor, #3907).

        .OUTPUTS
            $true when both hold; $false otherwise, so the script refuses before it reads.
    #>
    param([AllowNull()][AllowEmptyString()][string]$Label, [AllowNull()][string[]]$Allowed = @())
    if ([string]$Label -cnotmatch '^awaiting-[a-z]+(-[a-z]+)*\z') { return $false }
    return (@(@($Allowed) | Where-Object { [string]$_ -ceq $Label }).Count -gt 0)
}

function Test-ParkClosedByExtension {
    <#
        .SYNOPSIS
            Whether -Park awaiting-action-dev is a park an enabled extension replaces with a close (issue #4340).

        .DESCRIPTION
            The core parks an act-only issue under awaiting-action-dev and permits an extension to close it
            instead (#3062); dkj-repo-workflow-bwj does, under its one question "does any step still change a
            file in the repo?" (#3059). Sweeps in BWJ repos parked such issues anyway, because the permission
            sat in prose the park step never read (measured on smartwatchbanden, November 20, 2026: #1431,
            #1426, #1451 and #1118 parked while their own park comments said no repo file was left to change).

            -EnabledIds is the '<name>@<marketplace>' list Get-EnabledPlugins returns. Only the current label
            is matched, because -Park takes the current family only (Test-ParkLabel).

        .OUTPUTS
            $true when the label is awaiting-action-dev and an enabled id is dkj-repo-workflow-bwj; else $false.
    #>
    param([AllowNull()][AllowEmptyString()][string]$Label, [AllowNull()][string[]]$EnabledIds = @())
    if ([string]$Label -cne 'awaiting-action-dev') { return $false }
    return (@(@($EnabledIds) | Where-Object { [string]$_ -like 'dkj-repo-workflow-bwj@*' }).Count -gt 0)
}

function Format-ParkComment {
    <#
        .SYNOPSIS
            The one comment a -Park run posts (issue #3907): "Parked by a sweep: waiting on <reason>", or, for the
            interactive review park, "Parked by @<login>: waiting on <reason>" (-ParkedBy, #5437).

        .DESCRIPTION
            The "waiting on" clause is what -Candidates' stale-park reading parses (#3136, #3572), so the
            body always carries it exactly once: a reason that already opens with "waiting on" is not given
            a second one. A trailing full stop is added where the reason has none.

            WHICH DEVELOPER, WHEN IT IS NOT THE OWNER (#4208). -Decider appends "Decider: @<login>." as a
            sentence of its own, after the clause ends, so the stale-park reading never sees it. The owner
            sweeps read it with Get-ParkDecider; the assignee stays free for the sweep claim, which writes
            and removes it.

        .OUTPUTS
            The comment body, a single string.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Reason,
        [AllowNull()][AllowEmptyString()][string]$Decider = '',
        [AllowNull()][AllowEmptyString()][string]$ParkedTag = '',
        # WHO PARKED IT (#5437). A sweep's park says "Parked by a sweep"; the interactive review park names the
        # account that built the branch, "Parked by @<login>". Only the words before the colon change, so the
        # "waiting on" clause every reader parses is the same on both routes.
        [AllowNull()][AllowEmptyString()][string]$ParkedBy = ''
    )
    # ONE LINE (Sebastian, #3907): a reason pasted with line breaks would post a comment of several paragraphs.
    $r = ($Reason -replace '\s+', ' ').Trim()
    # NO HIDDEN MARKER RIDES IN ON THE REASON (Sebastian, #5437): the readers of claim-tag and parked-tag markers
    # match an HTML comment anywhere in the body, so the reason's own comment delimiters are dropped -- UNTIL NONE
    # IS LEFT (Victor): one pass turns '<<!--!--' into a fresh '<!--'.
    while ($r -match '<!--|-->') { $r = $r -replace '<!--|-->', '' }
    $r = $r.Trim()
    $r = $r -replace '^(?i:waiting on)\s+', ''
    if ($r -notmatch '[.!?]\z') { $r += '.' }
    $by = ([string]$ParkedBy).Trim() -replace '^@', ''
    $lead = if ($by) { "Parked by @${by}" } else { 'Parked by a sweep' }
    $body = $lead + ': waiting on ' + $r
    $d = ([string]$Decider).Trim() -replace '^@', ''
    if ($d) { $body += " Decider: @$d." }
    # A REVIEW PARK RECORDS WHO BUILT IT (#4400). -Park releases the claim marker, so hours later the approval's
    # -Verify finds nobody holding the issue and refuses the tag that parked it. The hidden marker AFTER the
    # sentences keeps the "waiting on" clause untouched; Get-ReviewParkRecords reads it with the claim marker's
    # own author and edit checks.
    $t = ([string]$ParkedTag).Trim()
    if ($t) { $body += " <!-- parked-tag: $t -->" }
    return $body
}

function Get-ReviewParkRecords {
    <#
        .SYNOPSIS
            The parked-tag markers on an issue (#4400): which tag parked it for review, from a
            `gh issue view --json comments` payload.

        .DESCRIPTION
            THE SAME DISCIPLINE AS A CLAIM MARKER, because it is read by the same function: Get-ClaimRecords
            with the marker name 'parked-tag' drops a marker whose author is not its tag's account (#2399),
            drops an edited comment (#2402), skips malformed records and never returns the body.

        .OUTPUTS
            Records (Tag, Author, CreatedAt, Id) in the order the tracker returned them. Empty for none.
    #>
    param([string]$Json)
    return @(Get-ClaimRecords -Json $Json -Marker @('parked-tag'))
}

function Get-LatestReviewParkTag {
    <#
        .SYNOPSIS
            The tag of the MOST RECENT review park (#4400), or '' when there is none.

        .DESCRIPTION
            ONLY THE LAST PARK COUNTS: an issue parked, resumed by one tag and parked again by another is
            now that other tag's. Latest by createdAt; on a tie (or a missing timestamp) the later record in
            the tracker's order wins.
    #>
    param([AllowNull()][object[]]$Records = @())
    $latest = $null
    foreach ($r in @(@($Records) | Where-Object { $_ })) {
        if ($null -eq $latest -or [string]$r.CreatedAt -ge [string]$latest.CreatedAt) { $latest = $r }
    }
    if ($null -eq $latest) { return '' }
    return [string]$latest.Tag
}

function Get-ReviewParkVerdict {
    <#
        .SYNOPSIS
            Whether -Verify may answer [OK] for an issue this tag parked for review and then released (#4400).

        .DESCRIPTION
            -Park RELEASES THE CLAIM, so the claim verdict alone reads "nobody holds it" for the tag that
            built the branch. Three things must all hold: the issue carries awaiting-review-dev or
            awaiting-review-client NOW, nobody else holds a claim marker, and the latest parked-tag record
            is this tag. Anything else leaves the [NO] unchanged.

        .PARAMETER ClaimRecords
            Get-ClaimRecords' answer for the issue.

        .PARAMETER ParkRecords
            Get-ReviewParkRecords' answer for the issue.

        .OUTPUTS
            $true when this tag's own review park may be resumed; else $false.
    #>
    param(
        [string]$Tag,
        [AllowNull()][string[]]$Labels = @(),
        [AllowNull()][object[]]$ClaimRecords = @(),
        [AllowNull()][object[]]$ParkRecords = @()
    )
    $mine = ([string]$Tag).Trim()
    if (-not $mine) { return $false }
    $parkedForReview = @(@($Labels) | Where-Object { [string]$_ -ieq 'awaiting-review-dev' -or [string]$_ -ieq 'awaiting-review-client' }).Count -gt 0
    if (-not $parkedForReview) { return $false }
    $others = @(@($ClaimRecords) | Where-Object { $_ -and ([string]$_.Tag).Trim() -ine $mine })
    if ($others.Count -gt 0) { return $false }
    return ((Get-LatestReviewParkTag -Records $ParkRecords) -ieq $mine)
}

function Test-DeciderLogin {
    <#
        .SYNOPSIS
            Whether -Decider is a GitHub login (issue #4208): letters, digits and single inner hyphens, at most
            39 characters, with or without a leading '@'. Anything else is refused before anything is read,
            because the value is posted on the tracker and read back by the owner sweeps.
    #>
    param([AllowNull()][AllowEmptyString()][string]$Login)
    $l = ([string]$Login).Trim() -replace '^@', ''
    return ($l.Length -le 39 -and $l -cmatch '^[A-Za-z0-9](?:-?[A-Za-z0-9])*\z')
}

function Get-ParkDecider {
    <#
        .SYNOPSIS
            The developer a -dev park waits on (issue #4208): the login in the newest "Decider: @<login>" a
            comment carries, else the one in the issue body (an issue parked at filing has no parking
            comment, #4028), else '' -- which means the repo's named owner, as before #4208.

        .DESCRIPTION
            The owner sweeps (github-issues-sweep-decisions, github-issues-sweep-reviews) put an issue only to the session
            whose account is its decider. Newest first, because a re-park names the decider that holds now.

            ONLY SOMEBODY WITH A HAND ON THE REPO NAMES A DECIDER (#5498), the rule Get-ParkingWaitReferences
            and Get-ParkDecisionAnswer already hold: on a public repo anybody can comment, and a stranger's
            "Decider: @x" made the owner sweeps skip the issue. A comment without the field (a fixture) is
            read as before.

            THE BODY COUNTS ONLY WHILE NO TRUSTED COMMENT PARKS THE ISSUE. gh does not report an issue's own
            authorAssociation, so an outside author's line cannot be told apart by who wrote it. A parking
            comment is the newer word, and one that names nobody means the owner. WHAT THIS LEAVES OPEN: under a
            label set by hand with no parking comment, an outside author's body still names one, and can be
            edited to. No caller passes a body today; one that does checks the author first (#5502).

            A QUOTED LINE NAMES NOBODY: a member answering "> Decider: @x" repeats somebody else's words.
    #>
    param([AllowNull()][object[]]$Comments = @(), [AllowNull()][AllowEmptyString()][string]$Body = '')
    $pattern = '(?m)\bDecider:\s*@([A-Za-z0-9](?:-?[A-Za-z0-9]){0,38})\b'
    # As a time, not as text: a [datetime]'s text starts with the month, so December would outrank January.
    $ordered = @(@($Comments) | Where-Object { $_ } | Sort-Object -Property @{ Expression = { ConvertTo-UtcInstant -Value $_.createdAt } } -Descending)
    $parkedByComment = $false
    foreach ($c in $ordered) {
        if ($c.PSObject.Properties['authorAssociation'] -and [string]$c.authorAssociation -notin @('OWNER', 'MEMBER', 'COLLABORATOR')) { continue }
        $said = [regex]::Replace([string]$c.body, '(?m)^[ \t]*>.*$', '')
        $m = [regex]::Match($said, $pattern)
        if ($m.Success) { return $m.Groups[1].Value }
        if ([regex]::IsMatch($said, '(?is)\bparked\b.*?\bwaiting on\b')) { $parkedByComment = $true }
    }
    if ($parkedByComment) { return '' }
    $m = [regex]::Match([string]$Body, $pattern)
    if ($m.Success) { return $m.Groups[1].Value }
    return ''
}

function Test-ParkReasonNamesBlocker {
    <#
        .SYNOPSIS
            Whether a -Park reason names what the three readable waits need (issue #3962): `#<n>` or a branch
            for awaiting-pull, `owner/repo#n` for awaiting-pull-external, `owner/repo` for
            awaiting-release-external. Every other label is a wait on a person or an event, and passes.

        .DESCRIPTION
            A PARK THAT CAN NEVER CLEAR. -Candidates reads stale-park from the parking comment's "waiting
            on" clause alone (#3136, #3572), so a park whose clause names no blocker stays skipped for good.
            Measured November 10, 2026 in dkj-recipes: seven issues parked as awaiting-pull with "waiting on
            . Role-play tasks run in order ...", built from a variable that came through empty, and a later
            sweep reparked all seven by hand.

            THE READ SIDE'S OWN PARSER, on the comment this run would post. The reason goes through
            Format-ParkComment and then Get-ParkingWaitReferences, so the write cannot accept a clause the
            read would not find, and the two cannot drift apart.

        .OUTPUTS
            $true when the label needs no blocker or the clause names one; $false otherwise.
    #>
    param([AllowNull()][AllowEmptyString()][string]$Label, [AllowNull()][AllowEmptyString()][string]$Reason)
    if ([string]$Label -notin @('awaiting-pull', 'awaiting-pull-external', 'awaiting-release-external')) { return $true }
    if (-not ([string]$Reason).Trim()) { return $false }
    $refs = Get-ParkingWaitReferences -Comments @([pscustomobject]@{ body = (Format-ParkComment -Reason $Reason) })
    switch ([string]$Label) {
        'awaiting-pull'             { return (@($refs.Issues).Count + @($refs.Branches).Count) -gt 0 }
        'awaiting-pull-external'    { return @($refs.External).Count -gt 0 }
        'awaiting-release-external' { return @($refs.Repos).Count -gt 0 }
    }
    return $true
}

function Get-ParkMoveFrom {
    <#
        .SYNOPSIS
            The parking label a -Park to -Park may lift in the same edit, or '' when this is no move
            (issue #4226).

        .DESCRIPTION
            ONE WAIT THAT TURNS INTO THE NEXT. An `awaiting-pull-external` issue whose upstream pull request has
            merged is waiting on that repo's release from then on, and `awaiting-release-external` is the label
            for that state. Swapping it by hand with `gh issue edit` left a park that never clears: a park
            dated by no comment reads Since as '', and the release-external stale-park is not read without
            it. Measured November 17, 2026, in a consumer. So the move is a -Park, which posts the dated
            parking comment in the same step as the label swap.

            ONLY A KNOWN PROGRESSION, and only when it is the issue's sole parking label: anything else is a
            park on top of a park, which -Park keeps refusing (#3907).

        .OUTPUTS
            The label to lift, or ''.
    #>
    param(
        [AllowNull()][AllowEmptyString()][string]$Park,
        [AllowNull()][AllowEmptyCollection()][string[]]$ParkingLabels = @()
    )
    $moves = @{ 'awaiting-release-external' = 'awaiting-pull-external' }
    $from = if ($Park -and $moves.ContainsKey([string]$Park)) { $moves[[string]$Park] } else { '' }
    $now = @(@($ParkingLabels) | Where-Object { $_ })
    if ($from -and $now.Count -eq 1 -and [string]$now[0] -eq $from) { return $from }
    return ''
}