<#
.SYNOPSIS
    Post the closed message on the Asana task a GitHub issue belongs to when that issue closes as
    completed, the on-hold message when it is parked as not planned under an awaiting-* label, the
    withdrawn message when it is closed as not planned with none (#5080), and the
    reopened message when it is reopened -- and, since #5093, the three first writes report-issue makes
    (link line, Filed placement, created: comment) when an OPEN issue gains its Asana task marker, each only
    where it is not already there. Driven by a BWJ store's .github/workflows/asana-closed-message.yml,
    which runs it from a SHA-pinned checkout of DKJ-Solutions/dkj-marketplace (#4351); the store keeps no
    copy of this file.

.DESCRIPTION
    THE TWO MESSAGES THAT CAME BACK. The asana-mirror workflow was retired on October 5, 2026, whole
    (#2804): card moves, the daily sweeps, the prio-label sync, and the created, reopened and closed
    comments. Asked which part to bring back, Dave chose the closed message, in the go-live block's
    current shape (#2818); a day later he brought back the reopened message beside it (#2854), because
    without it a requester can go on testing a result that is being reworked. The prio-label sync came
    back separately, as its own workflow, asana-prio-label (#2945). One card move came back too, the
    narrowest one (#3248, Maikel, October 21, 2026): see THE ONE CARD MOVE below; and its reopen-side
    mirror (#3562, Dave, October 27, 2026): see THE REOPEN'S CARD WRITES below. Everything else stays
    retired, and nothing in this file can complete a task or write an Asana label: the four writes it knows how
    to build are a comment (New-AsanaCommentRequest), a move (New-AsanaMoveRequest), an untick
    (New-AsanaUncompleteRequest), which only ever sets completed to false, and the link line on top of a
    description (New-AsanaNotesRequest, #5093, through html_notes), and all four are sent by
    one function (Invoke-AsanaWrite).

    THE OPEN ISSUE'S FIRST WRITES (#5093, Event 'linked'). report-issue's step 2 makes three writes on the
    Asana task an issue is linked to, by hand: the 'Tracked on GitHub:' line on top of the description, the
    card into the board's Filed section, and the fixed 'created:' comment. An issue filed another way -- a
    plain 'gh issue create' whose body carried the asana-task marker -- got none of them, and the
    requester's first sign of work was the closed message at the close. Nothing verified the task-side
    half. So the marker on an OPEN issue now makes them here: the workflow hands this script 'linked' on an
    'opened' that carries a marker, and on an edit that ADDS one to an open issue (an edit that adds one to
    a CLOSED issue is still the close it missed, #4480). The run re-reads the issue and writes nothing once
    it is no longer open (Test-SupersededEvent, as #3995), then, for the one linked task, in report-issue's
    order and each only where it is not already there, so the normal route -- whose session makes the writes
    BEFORE step 3 appends the marker -- finds them done and writes nothing twice:
      1. the link line, inserted directly after <body> through html_notes, unless the first line already
         carries this issue's URL (Add-TrackedLineToNotes);
      2. the card into the section whose code the stage map gives Filed, only on the repo's own board and
         only out of an EARLIER section, by the daily sweep's own rule (Select-OpenSectionMove, which
         lives in asana-section-lib.ps1 since #5093); never a completed task, never backwards, and a task
         on another board is left where it is (Select-LinkedPlacement);
      3. the 'created:' comment, unless a comment on the task already carries this issue's URL together
         with 'created:' (Read-AsanaTaskComments pages through them; Test-CreatedCommentPresent).
    It writes nothing on GitHub for this event: no result-owed label. A refused write fails the run, and a
    read that failed skips what it would have judged and fails the run at the end, so nothing is written
    twice on a guess and a transient outage is red and re-runnable.

    THE ONE CARD MOVE (#3248). A close as completed that carries this round's block -- a go-live,
    research, measurement or already-fixed block -- moves the task into the section whose code the
    repo's Get-AsanaStageMap gives InReview ('3. Waiting for review' on xoxowildhearts), AFTER the
    message has posted, because the message says 'this Asana task is now in review' and the card used to
    stay wherever a person left it. Never on a by-hand close, a close without a block, a not-planned close
    or a reopen; never out of the Completed section, because a card the requester ticked off early is not
    pulled backwards; and silently skipped, with the message kept, wherever the task is on several boards
    none of which is the repo's own (Get-AsanaProjectGid, #4282: where it is among them, only that
    board's card is judged), or its board has no single section with that code (Select-ReviewMoveSection). It is no sweep and no
    stage mirror: nothing else in the retired asana-mirror came back with it.

    THE REOPEN'S CARD WRITES (#3562). A reopen that posts the reopened message then moves the task into
    the section whose code Get-AsanaStageMap gives InDevelopment ('2. In Progress' on the BWJ build
    board), and marks it incomplete where it is completed, because the message says 'this Asana task is
    now back in development' and the card used to stay in review or done until somebody dragged and
    unticked it by hand (phone-factory#3, measured twice). Unlike the review move this one DOES come out
    of Completed: a reopen is exactly the case where the done card is wrong. The move is skipped, with the
    message and the untick kept, wherever the task is on several boards none of which is the repo's own
    (as above, #4282) or its board has no single section with that code (Select-ReopenCardWrites). The untick is the one exception to 'the plugin
    never ticks a task off', and only in the direction of completed: false -- never true.

    THE FILE KEEPS ITS 'closed-message' NAME ON PURPOSE. A store holds it at a fixed path, and adopt
    copies by path: a renamed template would land beside the old one rather than replace it, and both
    would post on every close.

    WHAT IT POSTS, AND WHEN:

      THE INTRO FOLLOWS WHERE THE TASK GOES (#3069, Maikel, October 16, 2026). Every close as completed
      sends the task on to review, so every one opens with the same intro, 'GitHub issue (<ref>) is now
      closed: this Asana task is now in review.', and only the line under it differs. A close as not
      planned cancels the task, so it can never say 'in review' and opens with its own intro.

      - A close as COMPLETED with a linked task: one comment, as html_text. The automation's header,
        the intro, the reopen line ('It can be reopened anytime when something is still not working as
        expected.'), and under them the sections of the go-live block the shipping session left on
        the issue (build-golive-block.ps1). That block is the "new form": TE BEKIJKEN OP, WAT ER NU
        ANDERS IS, WANNEER HET LIVE KOMT, WAT ER BEWUST NIET IN ZIT, WAT WE VAN JE VRAGEN. Where the
        block names a PLANNED release day rather than -LiveSince, it carries Get-AsanaReleaseBlockMarker
        beside its own (#3069), and the intro stands alone, with no reopen line under it: the sections
        say when it goes live and that a 'no' reopens the issue (#3328) -- the same message, not a
        separate kind.
      - A close as completed whose newest block is a RESEARCH block (build-golive-block.ps1 -Research,
        #3004): Maikel's general form (#3017) -- the header, the intro, 'Nothing has changed. Read the
        outcome below.' (#3069), the block's OUTCOME section as a
        bulleted list, and the closing ask: 'Is anything still unclear? Leave a comment on this task. No
        more questions? Move the task to '<done section>' and mark it as complete.' A research, test or
        decision ticket changed nothing on the store, so the reopen line ('when something is still not
        working as expected') would describe a result that does not exist. The block carries a second
        marker (Get-AsanaResearchBlockMarker) beside its own, and that is how it is recognised.
        THE DONE SECTION IS THE BOARD'S OWN NAME, NEVER A FIXED '4. Done' (#3017): the code the repo's
        Get-AsanaStageMap gives the Completed stage, matched against the sections of the task's own
        board (Resolve-DoneSectionName). Where any step of that does not answer, the ask says 'Mark the
        task as complete.' and names no section, rather than one this run could not confirm.
      - A close as completed whose newest block is a MEASUREMENT block (build-golive-block.ps1 -Measure,
        #3179): the header, the intro, 'Nothing changes visibly on the storefront. You can take a new
        measurement yourself, as described below.', the block's sections (how to measure, the targets,
        and where written the last measurement and when to measure), and the closing ask: 'Is the target
        met? Move the task to '<done section>' and mark it as complete. Not met? Leave a comment with
        your measurement, and it becomes a new finding.' The done section is found as for research. The
        block carries Get-AsanaMeasureBlockMarker beside its own, and that marker wins over the others.
      - A close as completed whose newest block is an ALREADY-FIXED block (build-golive-block.ps1
        -AlreadyFixed, #3242): the header, the intro, 'Nothing was changed for this ticket: it was already
        fixed by an earlier release. Check below that it holds for you.', the block's sections (when it
        was fixed, where to look), and the closing ask: 'Does it hold for you? Move the task to '<done
        section>' and mark it as complete. Still not right? Leave a comment on this task with what you
        see, and it is picked up again.' The done section is found as for research. The block carries
        Get-AsanaAlreadyFixedBlockMarker beside its own, and only the measurement marker wins over it.
      - A close as completed whose newest block is a BY-HAND block (build-golive-block.ps1 -ByHand,
        #3183): nothing, and the log says why. The requester approved a closed message in a form this
        file does not write, and somebody posted it on the task by hand; a second, fixed-form message
        beside it is what the block exists to prevent. The block carries Get-AsanaHandBlockMarker beside
        its own. Only a trusted author's block for this round counts, as for every other form, so one
        from before the last reopen is held back and the close posts as usual.
      - A close as completed that CARRIES NO BLOCK, for any reason: the header and the closed line, whose
        tail says 'the result message for this round follows.' in place of 'this Asana task is now in
        review.' (#4267): the card is not moved without a block (#3248), so 'in review' sat above a card
        still in progress (smartwatchbanden#1212). The issue is then labelled Get-ResultOwedLabel
        ('result-owed'), the one GitHub write this file makes, so the debt is visible where a session reads
        it: closed-message-sessioncheck lists such issues, and build-golive-block -ByHand -Post takes the
        label off once the message is on the task. NEVER THE CLOSED LINE ALONE
        (Maikel, October 14, 2026, #3004): 'with this automation there must always be an explanation of
        how to view the result', and a bare 'is now closed' told the requester of
        smartwatchbanden#943 that the work was done and nothing about where its result was. The
        sentence tells them a result message is still coming; the task's assignee writes it. No link
        to the GitHub issue stands in for it: not every requester can open the repo. The cases:
          * the newest block was posted BEFORE the issue's last reopen (#2968). That block describes an
            earlier round; xoxowildhearts#414 sent round 1's block into the task as round 2's result.
            A block newer than the reopen, and an issue never reopened, are carried as before;
          * the last reopen could not be read, so a block that might be stale is not carried;
          * there is NO block on the issue. A close by hand is refused by the close guard before it gets
            here (hooks/guard-stale-paste-block.ps1, #3004), so this is the GitHub close button, a merge,
            or a session the hook does not run in;
          * the comments COULD NOT BE READ; the log says the read failed, with gh's exit code and stderr
            -- never 'none was on the issue', which it cannot know (#2875).
        The requester is delayed, never misinformed. This is the BACKSTOP for a merge or a close the
        hook never saw -- the GitHub merge button, a merge queue, the close button.
      - A close as NOT PLANNED that keeps the awaiting-info-client label on, with a linked task: one
        comment, the header, the cancelled intro -- 'is now closed: this Asana task has been cancelled,
        because there is not enough information to start development.' (#3069) -- and the requester's
        fixed ask under it: 'Once the questions above are answered, the issue will be reopened and the
        work picks up again.' (#2902, #2909). The card is not moved: the one move (#3248) is a completed close's. That pair is the BWJ procedure's
        sanctioned way to park a ticket waiting on its requester (#2732), and without this line the
        requester heard nothing, or -- where a session closed it as completed to get a message out --
        read 'is now closed' as finished. No block is read: nothing was built.
      - A close as NOT PLANNED that keeps ANY OTHER awaiting-* label on (#3494) -- awaiting-action-external,
        awaiting-review-client, awaiting-decision-client and the rest of the family: the same header with
        a neutral intro instead, 'is now closed: this Asana task is on hold, and will be reopened when the
        work can pick up again.', and no ask under it, since no question waits on the requester. Each of
        those labels means parked, not rejected, so the requester -- the person a close affects most --
        is told rather than left to hear nothing.
      - A close as NOT PLANNED without an awaiting-* label, with a linked task (#5080): one comment, the
        header and the withdrawn line -- 'GitHub issue (<ref>) is closed as not planned: no development work
        will be done for this Asana task.' Every task linked to an OPEN issue already got report-issue's
        created comment, 'this Asana task is now in progress' (#3253), and silence left that statement
        standing (smartwatchbanden#1875 was withdrawn, and its card kept saying in progress). #2765's
        'nothing to test' still holds, so no block is read, no card is moved and no label is written. The
        line points at no issue for the reasons: not every requester can open the repo (#3004). A card
        born AFTER the close never got the created comment and has nothing to correct, so it stays silent
        (Test-CardBornAfterClose, as #5058); a failed read of either date suppresses nothing.
      - A close as a DUPLICATE: nothing. Nothing was built, so there is nothing to test, and it is somebody
        else's ticket (#2765).
      - A REOPEN with a linked task, whatever the earlier close reason: one comment, the header and the
        reopened line in the requester's fixed form (#2656) -- 'is reopened: this Asana task is now back in
        development.' No block is read; a reopen carries nothing to test. After it, the card moves to
        InDevelopment and a completed task is marked incomplete (#3562, above).
      - An issue with no linked task, or one linking several different tasks: nothing, and the log
        says which.

    NO DE-DUPLICATION, as before: a close or a reopen is a real state change, so a second close after a
    reopen is news again and is said again.

    HOW THE TASK IS FOUND -- Resolve-AsanaTaskRef, the same three matchers, in this order: the
    '<!-- asana-task: <gid> -->' marker report-issue writes; the '| **Asana** | ... |' header row of an
    imported ticket; exactly one Asana task URL anywhere else. Several different tasks is 'ambiguous'
    and skipped: this script never guesses which ticket an issue belongs to. A task found only by that
    last matcher (the sole URL, Source 'sole-url') is the issue's own only while no OTHER issue of the
    repo carries the '<!-- asana-task: <gid> -->' marker for it (#5104): a sibling that merely cites the
    owner's task in prose would otherwise promise the requester a result message on a task whose owner
    is still open, and label itself result-owed. Such an issue posts nothing, moves no card and labels
    nothing, on the close, the reopen and the linked event alike; Read-MarkerOwnerIssues finds the owner,
    and a failed read carries on as before.

    THE SHARED HELPERS ARE LOADED, NOT COPIED (#4366). The matchers, the block's markers and freshness
    judgement, the section rule and the move request come from dkj-repo-workflow-bwj's
    scripts/lib/asana-section-lib.ps1, which loads asana-task-lib.ps1 and ref-print-lib.ps1 in turn.
    This file shipped into a consumer's .github/scripts/ until #4351 and carried copies of them then; it
    runs from a pinned checkout of the plugin source now, whose sparse-checkout fetches scripts/lib
    beside scripts/ci, and no store keeps a copied script any more. A workflow placed before #4366
    fetches scripts/ci alone, and the run then stops on a message naming that, rather than on a missing
    command.

    WHOSE TEXT IT FORWARDS (security review, #2818). The block is taken only from a comment whose author
    is the repo's OWNER, a MEMBER or a COLLABORATOR (Test-TrustedCommentAuthor): anyone else who can
    comment could otherwise put a link of their choosing on the task, under the token owner's name and
    the automation's header. AND FROM ONE WHOSE AUTHOR CAN WRITE TO THE REPO (#2907): author_association
    is computed for the viewer, and the workflow's token cannot see a PRIVATE org membership, so an org
    member who ships the work reads as CONTRIBUTOR to it and their block was dropped -- every run in
    smartwatchbanden logged 'none was on the issue'. So the author of an untrusted comment that carries
    the block's marker is asked about once, by repo permission ('gh api .../collaborators/<login>/
    permission'), and the block is carried when that answers admin or write (Test-TrustedRepoPermission).
    A comment without the marker is never asked about, and a drop is logged with the association and
    the permission, never as 'none was on the issue'.
    AND, WHERE THE STORE ASKS FOR IT, FROM ONE NAMED GITHUB APP (#5492). A build robot posts its block as
    '<slug>[bot]', which has no association and no permission. The optional Get-GoliveBlockApp in
    scripts/repo-config.ps1 names one App, read as text (Get-RepoGoliveBlockApp). Its block is carried
    only on an issue whose pull request a PERSON merged since the last reopen (Read-PersonMergedPull):
    that review is what stands in for the write access. A failed read is a drop, every other bot stays
    untrusted, and a store that names no App makes no extra call.

    THE TASK IT WRITES TO is the one the issue body's marker names, and whoever can edit the body can
    point that marker at any task the token reaches. In a PUBLIC repo that is anybody, so there the task
    must sit on the repo's own board or nothing is written (Select-PublicRepoTaskVerdict, #4665: the
    source repo mirrors its 'bwj' issues and is public). In a private repo it is the retired
    asana-mirror's trust model unchanged, and it is accepted rather than closed here: the write is one
    comment, and checking the task's project against a configured one is a check this workflow
    deliberately does without. The board read for the done section (#3017) is no such check: it reads
    the sections of whichever board the task is on, to NAME one in the ask, and gates nothing. The one
    move (#3248) stays on that same model too: it can only put the marker's task into a section of that
    task's own board, so whoever could point the marker elsewhere could already comment there. A reopen
    (#2854) is one more trigger on that same model, not a new one: an issue's author can reopen it, but
    what a reopen posts is fixed text, with nothing from the issue in it. Its card writes (#3562) stay on
    the model too: a move within the task's own board, and an untick, which can only ever put a task back
    in progress, never finish one.

    THE REPO'S STAGE MAP IS READ AS TEXT, NEVER RUN (#3017). scripts/repo-config.ps1 is the repo's own
    seam file, and dot-sourcing it in a job that holds ASANA_PAT would run whatever it, and everything
    it dot-sources in turn, does. The values needed are the Completed, InReview and InDevelopment codes
    inside Get-AsanaStageMap, and Get-RepoStageCode reads each with a pattern.

    IT PRINTS NOTHING ANOTHER PERSON WROTE. The only foreign text this run could meet is a task name, a
    comment body, a board's section name or an Asana API error message, and none of them is printed: a
    failed post reports its HTTP status and nothing else. The one error text it does print is gh's own stderr on a failed
    comment read (#2875) -- GitHub's API or auth message, never a comment -- because a read that failed
    silently was once logged as an issue with no block on it, and the cause could not be recovered.

    Auth: ASANA_PAT (the repo secret). GH_TOKEN is the workflow's own token, used to read the issue's
    comments for the block through REST ('gh api .../issues/<n>/comments', Get-IssueCommentsApiArgs),
    which 'issues: read' covers; the GraphQL read it replaced answered nothing on the runner (#2875).
    The issue's last reopen is read the same way ('gh api .../issues/<n>/events', Get-IssueReopenApiArgs),
    and only when a block is there to judge (#2968). The issue timeline is read the same way
    ('gh api .../issues/<n>/timeline', Get-IssueTimelineApiArgs) for the merged pull request that closes
    the issue, only when no block is there, to tell a card born after that PR opened (#5066).
    There is no project, workspace or Projects token: a comment addresses its task by GID alone. The
    ASANA_PAT also makes the two reads a research close needs for its done section (#3017): the task's
    board memberships, then that board's sections -- and the same two the one move needs (#3248), with
    the section the task sits in, and the reopen's writes (#3562), with whether the task is completed
    (Read-AsanaTaskBoard). The linked event (#5093) also reads the task's html_notes and its comments
    (paged, comments only), to find what is already written. Nothing else is read from Asana. The repo's own board is the GID its
    Get-AsanaProjectGid names, read as text from scripts/repo-config.ps1 (Get-RepoProjectGid, #4282).

    The comment's first line names the issue's assignees (ISSUE_ASSIGNEES, a JSON array of logins, #4664),
    because ASANA_PAT is one person's token and Asana credits every comment to them: 'Claude Code automation
    by <name>' (#4664; it read ', for <name>' until December 7, 2026, which read as addressed TO that
    person). A login the repo's optional Get-AsanaUserMap maps to an Asana user GID, read as text from
    scripts/repo-config.ps1 (Get-RepoAsanaUserMap), becomes an @mention; an unmapped one stays its login;
    no assignee is the header of #2656 unchanged. This amends that wording on purpose. A bot account and
    a token per person were declined.

    The script runs its main flow only when invoked directly; dot-sourcing it loads the pure helpers and
    does nothing else, which is how the suite exercises them.

    Pure ASCII (repo convention for .ps1).
#>
[CmdletBinding()]
param(
    # Read from the environment by default rather than passed as an argument: a body can approach the
    # per-argument limit on Linux once it carries multi-byte text.
    [string]$IssueBody = $env:ISSUE_BODY,
    # 'owner/repo#<n>'.
    [string]$IssueRef = '',
    # github.event.issue.state_reason: 'completed', 'not_planned', 'duplicate', or empty on an event
    # older than GitHub's close reasons, which GitHub treated as completed. Not read on a reopen.
    [string]$StateReason = '',
    # The event: a close, a reopen, or -- since #5093 -- 'linked': an issue that is OPEN gained its
    # asana-task marker (the workflow maps an 'opened' with a marker, and an edit that adds one to an open
    # issue, to it). And since #5122 'merged': a pull request merged, and where it shipped with
    # -NoResolves for the issue its branch is cut for, this run closes that issue (Invoke-MergedClose) and
    # then carries on as its completed close. -IssueRef names the repo with '#0' then; the number comes
    # from -HeadRef.
    [ValidateSet('closed', 'reopened', 'linked', 'merged')]
    [string]$Event = 'closed',
    # Only for 'merged' (#5122): the pull request's head branch and body, read from the environment like
    # the issue body.
    [string]$HeadRef = $env:PR_HEAD_REF,
    [string]$PullBody = $env:PR_BODY,
    # The issue's label names as a JSON array (#2902): read only on a close as not planned, where
    # an awaiting-* label makes it the on-hold message (#3494). Empty from a workflow copied before #2902, which
    # leaves a not-planned close silent as it was.
    [string]$IssueLabels = $env:ISSUE_LABELS,
    # The issue's ASSIGNEE logins as a JSON array (#4664), which the header names so a colleague reads who
    # did the work: ASANA_PAT is one person's token, so Asana credits every comment to that one person.
    # The assignees, not the event's sender: claim-issue sets them at pickup, while a 'Closes #n' closes on
    # behalf of whoever merges. Empty from a workflow copied before #4664, which keeps today's header.
    [string]$IssueAssignees = $env:ISSUE_ASSIGNEES,
    [string]$AsanaPat = $env:ASANA_PAT,
    # The repo's seam file, read as TEXT for the Completed stage code a research close names its done
    # section by (#3017). Empty means scripts/repo-config.ps1 under the working directory, which on the
    # runner is the store's own checkout (#4351: this file no longer sits inside that checkout). The
    # workflow passes it explicitly.
    [string]$RepoConfigPath = ''
)

$ErrorActionPreference = 'Stop'

# The shared helpers load from this plugin's own libs (#4366): the workflow's pinned checkout fetches
# scripts/lib beside scripts/ci. A workflow placed before #4366 fetches scripts/ci alone, so a missing
# lib stops the run with a message that names the fix, rather than on the first missing command.
$asanaLibPath = Join-Path $PSScriptRoot '../lib/asana-section-lib.ps1'
if (-not (Test-Path -LiteralPath $asanaLibPath)) {
    throw "The shared Asana lib '../lib/asana-section-lib.ps1' is missing beside this script. The workflow's sparse-checkout must fetch dkj-repo-workflow-bwj/scripts/lib as well as scripts/ci (#4366): copy the workflow from the plugin's templates/ again and keep its ref: line."
}
. $asanaLibPath

$script:AsanaApiBase = 'https://app.asana.com/api/1.0'

function Get-ClosedMessageHeader {
    <#
        Pure: the first line of the comment, composed by Get-AsanaAutomationHeader in asana-task-lib.ps1,
        the one source (#5353); the reasoning stays here. Asana shows a comment as written by the account whose token
        posted it, and ASANA_PAT belongs to a person, so without this line a colleague reads the message
        as that person's own words (#2476). The requester's wording, word for word (#2656): an em dash,
        'Claude Code automation' (it read 'GitHub automation' until December 2, 2026, renamed by the
        owner), and the robot emoji U+1F916, composed from code points.

        WITH ASSIGNEES IT NAMES WHO DID THE WORK (#4664), which DELIBERATELY AMENDS the wording #2656 fixed:
        ' by <login>, <login>' follows the robot (', for' until December 7, 2026). Plain text carries the GitHub login whether or not the
        login is mapped, because a mention is markup and this form has none (Get-ClosedMessageHeaderHtml
        carries it). No assignee is today's header, byte for byte, which is also what the go-live block
        opens with. -UserMap is unused here and accepted so both forms take the same arguments.
    #>
    param(
        [AllowEmptyCollection()][string[]]$Assignees = @(),
        [AllowNull()][hashtable]$UserMap = @{}
    )
    return Get-AsanaAutomationHeader -Assignees $Assignees
}

function Get-ClosedMessageHeaderHtml {
    <#
        Pure: the header as Asana html_text, already escaped -- the caller must NOT escape it again, or
        the mention anchor would arrive as text (#4664). A login the user map names becomes Asana's
        self-closing mention, <a data-asana-gid="<gid>"/>, which Asana renders as that person's name and
        notifies; an unmapped login stays its own text, escaped. The map only ever changes the text of
        the comment, never where it is posted: the task is addressed by its GID alone.
    #>
    param(
        [AllowEmptyCollection()][string[]]$Assignees = @(),
        [AllowNull()][hashtable]$UserMap = @{}
    )
    $names = @(@($Assignees) | Where-Object { $_ })
    $html = ConvertTo-AsanaXmlText -Text (Get-ClosedMessageHeader)
    if ($names.Count -eq 0) { return $html }
    $who = foreach ($n in $names) {
        $gid = if ($UserMap -and $UserMap.ContainsKey($n)) { [string]$UserMap[$n] } else { '' }
        if ($gid -match '\A[0-9]+\z') { "<a data-asana-gid=`"$gid`"/>" } else { ConvertTo-AsanaXmlText -Text $n }
    }
    return "$html by $(@($who) -join ', ')"
}

function Get-ClosedMessageIntroTail {
    <#
        Pure: what follows 'is closed' in the closed line, its own punctuation first. THE INTRO
        FOLLOWS WHERE THE TASK GOES (#3069, Maikel, October 16, 2026): a close as completed sends the
        task on to review, whichever form it carries, so every completed close opens with the same
        line; a close as not planned cancels it (-Cancelled), and can never say 'in review'. Fixed and
        English on every board, and the go-live block's own closed line says the same words. A close as
        not planned under any other awaiting-* label is parked rather than cancelled (-Parked, #3494): the
        reason 'not enough information' would be false there, so its intro names no reason.
        A completed close that carries NO block (-Pending, #4267) says the result message follows instead
        of 'in review': there is nothing to review yet, and the card is not moved (#3248), so 'in review'
        sat above a card still in progress (smartwatchbanden#1212).
        -Withdrawn (#5080) is the close as not planned with no awaiting-* label: its own intro, used after
        the words 'closed as not planned' (New-WithdrawnMessage), which correct the created comment.
    #>
    param([switch]$Cancelled, [switch]$Parked, [switch]$Pending, [switch]$Withdrawn)
    if ($Withdrawn) { return ': no development work will be done for this Asana task.' }
    if ($Pending) { return ': the result message for this round follows.' }
    if ($Parked) { return ': this Asana task is on hold, and will be reopened when the work can pick up again.' }
    if ($Cancelled) { return ': this Asana task has been cancelled, because there is not enough information to start development.' }
    return ': this Asana task is now in review.'
}

function Get-ClosedMessageSecondLine {
    <#
        Pure: the line under the intro of a close as completed -- the one line that tells the forms
        apart (#3069). A result invites a reopen (#2700). A result that only becomes visible with the
        release (-AfterRelease, a block without -LiveSince) gets NO line, '' (#3328): its sections say
        when it goes live and that a 'no' reopens the issue, and 'it becomes visible with the release
        named below, and can be reopened anytime' said both again (xoxowildhearts#414). A research block says that nothing changed and points at the outcome below
        it, replacing #3017's 'the Asana task is ready for review. Read the outcome below.', which did
        not say that nothing changed, so a research form used for a change that went live read as
        plausible (smartwatchbanden#395). -Research wins over -AfterRelease: a research block has no
        release. -Measure (#3179) is a measurement block: the store changed and the effect is a number, so
        the line says nothing changes visibly and that the requester can measure it; it wins over both.
        -AlreadyFixed (#3242) is a ticket an earlier release had fixed: nothing changed in this round, and
        the line says why, so 'Nothing has changed' is never read as 'the bug is still there'. Only
        -Measure wins over it.
    #>
    param([switch]$Research, [switch]$AfterRelease, [switch]$Measure, [switch]$AlreadyFixed)
    if ($Measure) { return 'Nothing changes visibly on the storefront. You can take a new measurement yourself, as described below.' }
    if ($AlreadyFixed) { return 'Nothing was changed for this ticket: it was already fixed by an earlier release. Check below that it holds for you.' }
    if ($Research) { return 'Nothing has changed. Read the outcome below.' }
    if ($AfterRelease) { return '' }
    return 'It can be reopened anytime when something is still not working as expected.'
}

function Get-ClosedMessageAsk {
    <#
        Pure: the closing ask under a research close's outcome (#3017), fixed and English on every
        board. -DoneSection is the board's own name for its done column (Resolve-DoneSectionName), so
        the line stays true where that column is not called '4. Done'; without one the ask names no
        section, because a name this run could not confirm would send the requester to a column that
        is not there.
    #>
    param([AllowEmptyString()][string]$DoneSection = '')
    $unclear = 'Is anything still unclear? Leave a comment on this task.'
    if ($DoneSection) { return "$unclear No more questions? Move the task to '$DoneSection' and mark it as complete." }
    return "$unclear No more questions? Mark the task as complete."
}

function Get-ClosedMessageMeasureAsk {
    <#
        Pure: the closing ask under a measurement close's sections (#3179), fixed and English on every
        board like the research ask beside it, and naming -DoneSection by the same rule. The requester
        measures and judges (#3177): a target met completes the task, a miss is their measurement in a
        comment, which becomes a new finding rather than a reopen of this one.
    #>
    param([AllowEmptyString()][string]$DoneSection = '')
    $miss = 'Not met? Leave a comment with your measurement, and it becomes a new finding.'
    if ($DoneSection) { return "Is the target met? Move the task to '$DoneSection' and mark it as complete. $miss" }
    return "Is the target met? Mark the task as complete. $miss"
}

function Get-ClosedMessageAlreadyFixedAsk {
    <#
        Pure: the closing ask under an already-fixed close's sections (#3242), fixed and English on every
        board like the asks beside it, and naming -DoneSection by the same rule. The requester checks that
        the earlier fix holds for them: it does, and the task is complete; it does not, and their comment
        puts the ticket back in development.
    #>
    param([AllowEmptyString()][string]$DoneSection = '')
    $miss = 'Still not right? Leave a comment on this task with what you see, and it is picked up again.'
    if ($DoneSection) { return "Does it hold for you? Move the task to '$DoneSection' and mark it as complete. $miss" }
    return "Does it hold for you? Mark the task as complete. $miss"
}

function New-ClosedMessage {
    <#
        Pure: the closed comment as plain text -- the header, a blank line, the intro and the line under
        it (#2700, #3069). It is the go-live block's own opening, so the two read the same. -Research is
        the research form (#3004), -AfterRelease the result that becomes visible with the release.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [switch]$Research,
        [switch]$AfterRelease,
        [switch]$Measure,
        [switch]$AlreadyFixed,
        [AllowEmptyCollection()][string[]]$Assignees = @(),
        [AllowNull()][hashtable]$UserMap = @{}
    )
    $second = Get-ClosedMessageSecondLine -Research:$Research -AfterRelease:$AfterRelease -Measure:$Measure -AlreadyFixed:$AlreadyFixed
    # THE REOPEN SENTENCE RUNS ON IN THE INTRO'S OWN LINE; every other second line keeps a line of its own.
    $intro = "GitHub issue ($IssueRef) is closed$(Get-ClosedMessageIntroTail)"
    $lines = @((Get-ClosedMessageHeader -Assignees $Assignees -UserMap $UserMap), '')
    if ($second -and $second -eq (Get-ClosedMessageSecondLine)) { $lines += "$intro $second" }
    else { $lines += $intro; if ($second) { $lines += $second } }
    return ($lines -join "`n")
}

function ConvertTo-AsanaXmlText {
    <#
        Pure: text made safe for Asana html_text. The characters XML forbids outright (C0 controls other
        than tab, newline and carriage return) are dropped first, because one of them makes Asana answer
        400 and the requester is told nothing (security review, #2818). Then &, <, > and " are escaped.
        An apostrophe stays as typed: it is valid in XML text, and whether Asana accepts '&apos;' was never
        measured, while Dutch block prose is full of apostrophes.
    #>
    param([AllowEmptyString()][string]$Text)
    $clean = [regex]::Replace([string]$Text, '[\x00-\x08\x0B\x0C\x0E-\x1F]', '')
    return $clean.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;')
}

function ConvertTo-AsanaStoryHtml {
    <#
        Pure: a block's Markdown sections as the INSIDE of an Asana html_text body (#2703). A heading
        line (capitals and spaces) becomes <strong>, '[text](url)' and a bare http(s) URL become <a>,
        and '**x**' becomes <strong>. Everything else is XML-escaped, so the body is always well-formed:
        a malformed one is answered 400 and the requester is told nothing. Newlines survive as written.

        -Lists (#3017): a run of consecutive '- ' lines becomes ONE line, '<ul><li>..</li>..</ul>', the
        shape Maikel's reference story on smartwatchbanden#944's task carries, so Asana shows a list
        rather than hyphens. Only the research form asks for it; a result block's text is posted as it
        always was.
    #>
    param(
        [AllowEmptyString()][string]$Markdown,
        [switch]$Lists
    )

    $esc   = { param($s) ConvertTo-AsanaXmlText -Text $s }
    $out   = New-Object System.Collections.Generic.List[string]
    $items = New-Object System.Collections.Generic.List[string]
    foreach ($line in (([string]$Markdown) -split "`r?`n")) {
        if ($Lists -and $line -match '^\s*-\s+(.*)$') { $items.Add("<li>$(ConvertTo-AsanaInlineHtml -Line $Matches[1].Trim())</li>"); continue }
        if ($items.Count -gt 0) { $out.Add("<ul>$($items -join '')</ul>"); $items.Clear() }
        if ($line -cmatch '^[A-Z][A-Z /]*[A-Z]$') { $out.Add("<strong>$(& $esc $line)</strong>"); continue }
        $out.Add((ConvertTo-AsanaInlineHtml -Line $line))
    }
    if ($items.Count -gt 0) { $out.Add("<ul>$($items -join '')</ul>") }
    return (@($out) -join "`n")
}

function ConvertTo-AsanaInlineHtml {
    <#
        Pure: one line of a block's Markdown as html_text -- '[text](url)' and a bare http(s) URL as <a>,
        '**x**' as <strong>, everything else XML-escaped. The inline half of ConvertTo-AsanaStoryHtml,
        apart so a list item is converted exactly as a line is (#3017).
    #>
    param([AllowEmptyString()][string]$Line)

    $esc  = { param($s) ConvertTo-AsanaXmlText -Text $s }
    $line = [string]$Line
    $sb   = New-Object System.Text.StringBuilder
    $pos  = 0
    foreach ($m in [regex]::Matches($line, '\[([^\]]+)\]\((https?://[^)\s]+)\)|(https?://[^\s<>()]+)|\*\*([^*]+)\*\*')) {
        [void]$sb.Append((& $esc $line.Substring($pos, $m.Index - $pos)))
        if ($m.Groups[1].Success) {
            [void]$sb.Append("<a href=`"$(& $esc $m.Groups[2].Value)`">$(& $esc $m.Groups[1].Value)</a>")
        } elseif ($m.Groups[3].Success) {
            # A bare URL at the end of a sentence would swallow its full stop and link to a page that
            # does not exist (code review, #2818), so trailing punctuation goes back into the text.
            $bare  = $m.Groups[3].Value
            $trail = ([regex]::Match($bare, '[.,;:!?]+$')).Value
            if ($trail) { $bare = $bare.Substring(0, $bare.Length - $trail.Length) }
            [void]$sb.Append("<a href=`"$(& $esc $bare)`">$(& $esc $bare)</a>$(& $esc $trail)")
        } else {
            [void]$sb.Append("<strong>$(& $esc $m.Groups[4].Value)</strong>")
        }
        $pos = $m.Index + $m.Length
    }
    [void]$sb.Append((& $esc $line.Substring($pos)))
    return $sb.ToString()
}

function New-ClosedMessageHtml {
    <#
        Pure: the closed message as Asana html_text -- the header, the closed sentence with the issue
        name as PLAIN TEXT, no link (#5379: the Asana colleagues cannot open github.com), and 'closed' in bold (the requester's form, #2656), and the block's sections
        under it where -BlockSections carries any. Only <body>, <a> (mentions and links in a block), <strong> and, in the research form,
        <ul> and <li>, all on Asana's allow-list for a story.

        WITHOUT SECTIONS, THE CLOSED LINE ITSELF SAYS THE RESULT MESSAGE FOLLOWS (#3004, #4267) -- never
        the closed line alone, which tells the requester the work is done and nothing about how to see it.
        It began as the close whose only block describes an EARLIER round (#2968); it is now every close
        that carries no block. It REPLACES 'in review' rather than standing under it (#4267): without a
        block the card is not moved (#3248), so the two statements contradicted each other on the task.
        No reopen line either: there is no result yet to find wrong. Never beside a block.

        EVERY FORM WITH A BLOCK OPENS WITH THE SAME INTRO, AND ONLY THE LINE UNDER IT DIFFERS (#3069): the
        task goes on to review whichever form this is (Get-ClosedMessageIntroTail, Get-ClosedMessageSecondLine).

        -Research (#3004, its form #3017's, its second line #3069's): the block is a research block, so
        the line under the intro says nothing changed instead of inviting a reopen, the outcome's bullets
        become a list, and the closing ask follows them, naming -DoneSection where one was found
        (Get-ClosedMessageAsk). -AfterRelease (#3069): the block names a planned release day rather than
        -LiveSince, so the intro stands alone and the sections say when it goes live (#3328). Both
        are meaningful only beside sections: a close that carries no block gets the result form, because
        nothing it could say about the outcome or the release is known.

        -Measure (#3179): the block is a measurement block, so the line under the intro says nothing
        changes visibly and the requester can measure it, a '- ' run becomes a list as in the research
        form, and the measurement ask follows (Get-ClosedMessageMeasureAsk), naming -DoneSection the same
        way. Also meaningful only beside sections.

        -AlreadyFixed (#3242): the block is an already-fixed block, so the line under the intro says
        nothing was changed for this ticket because an earlier release had fixed it, the sections are
        carried as a result block's are, and the already-fixed ask follows
        (Get-ClosedMessageAlreadyFixedAsk), naming -DoneSection the same way. Also meaningful only beside
        sections, and only -Measure wins over it.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [AllowEmptyString()][string]$BlockSections = '',
        [switch]$Research,
        [switch]$AfterRelease,
        [switch]$Measure,
        [switch]$AlreadyFixed,
        [AllowEmptyString()][string]$DoneSection = '',
        [AllowEmptyCollection()][string[]]$Assignees = @(),
        [AllowNull()][hashtable]$UserMap = @{}
    )

    $esc      = { param($s) ConvertTo-AsanaXmlText -Text $s }
    $measure  = $Measure -and [bool]$BlockSections
    $fixed    = $AlreadyFixed -and [bool]$BlockSections -and -not $measure
    $research = $Research -and [bool]$BlockSections -and -not $measure -and -not $fixed
    $after    = $AfterRelease -and [bool]$BlockSections -and -not $measure -and -not $fixed
    $pending  = -not $BlockSections
    $second   = if ($pending) { '' } else { Get-ClosedMessageSecondLine -Research:$research -AfterRelease:$after -Measure:$measure -AlreadyFixed:$fixed }
    $html     = "<body>$(Get-ClosedMessageHeaderHtml -Assignees $Assignees -UserMap $UserMap)`n`nGitHub issue ($(& $esc $IssueRef)) is <strong>closed</strong>$(& $esc (Get-ClosedMessageIntroTail -Pending:$pending))$(if ($second) { "$(if ($second -eq (Get-ClosedMessageSecondLine)) { ' ' } else { "`n" })$(& $esc $second)" })"
    if ($measure) {
        $html += "`n`n" + (ConvertTo-AsanaStoryHtml -Markdown $BlockSections -Lists) + "`n" + (& $esc (Get-ClosedMessageMeasureAsk -DoneSection $DoneSection))
    } elseif ($fixed) {
        $html += "`n`n" + (ConvertTo-AsanaStoryHtml -Markdown $BlockSections) + "`n" + (& $esc (Get-ClosedMessageAlreadyFixedAsk -DoneSection $DoneSection))
    } elseif ($research) {
        $html += "`n`n" + (ConvertTo-AsanaStoryHtml -Markdown $BlockSections -Lists) + "`n" + (& $esc (Get-ClosedMessageAsk -DoneSection $DoneSection))
    } elseif ($BlockSections) { $html += "`n`n" + (ConvertTo-AsanaStoryHtml -Markdown $BlockSections) }
    return $html + '</body>'
}

function New-ReopenedMessage {
    <#
        Pure: the reopened comment as plain text -- the header, a blank line, and the reopened sentence
        in the requester's fixed form (#2656), brought back by #2854.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [AllowEmptyCollection()][string[]]$Assignees = @(),
        [AllowNull()][hashtable]$UserMap = @{}
    )
    return (@((Get-ClosedMessageHeader -Assignees $Assignees -UserMap $UserMap), '', "GitHub issue ($IssueRef) is reopened: this Asana task is now back in development.") -join "`n")
}

function New-ReopenedMessageHtml {
    <#
        Pure: the reopened message as Asana html_text -- the header, then the reopened sentence with the
        issue name as plain text (#5379) and only the state word, 'reopened:', in bold (#2909) -- the same form the
        closed line takes.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [AllowEmptyCollection()][string[]]$Assignees = @(),
        [AllowNull()][hashtable]$UserMap = @{}
    )

    $esc   = { param($s) ConvertTo-AsanaXmlText -Text $s }
    return "<body>$(Get-ClosedMessageHeaderHtml -Assignees $Assignees -UserMap $UserMap)`n`nGitHub issue ($(& $esc $IssueRef)) is <strong>reopened:</strong> this Asana task is now back in development.</body>"
}

function New-OnHoldMessage {
    <#
        Pure: the on-hold comment as plain text (#2902) -- the header, a blank line, the cancelled intro
        and the ask under it (#3069). Posted on a close as not planned with awaiting-info-client kept on,
        so the requester reads a parked ticket as waiting for them, never as finished. THE INTRO SAYS
        CANCELLED, NEVER 'IN REVIEW' (Maikel, October 16, 2026): development is stuck, so the task goes
        back rather than on, and the completed intro would send the requester to review nothing.
        -Parked is the close under any other awaiting-* label (#3494): the neutral intro, and no ask
        under it, because no question is waiting on the requester.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [switch]$Parked,
        [AllowEmptyCollection()][string[]]$Assignees = @(),
        [AllowNull()][hashtable]$UserMap = @{}
    )
    $lines = @((Get-ClosedMessageHeader -Assignees $Assignees -UserMap $UserMap), '', "GitHub issue ($IssueRef) is closed$(Get-ClosedMessageIntroTail -Cancelled -Parked:$Parked)")
    if (-not $Parked) { $lines += (Get-OnHoldSecondLine) }
    return ($lines -join "`n")
}

function Get-OnHoldSecondLine {
    <#
        Pure: the ask under the on-hold message's intro -- the requester's fixed form (#2909), unchanged
        by #3069, which moved only the intro.
    #>
    return 'Once the questions above are answered, the issue will be reopened and the work picks up again.'
}

function New-OnHoldMessageHtml {
    <#
        Pure: the on-hold message as Asana html_text -- the header, then the cancelled intro with the
        issue name as plain text (#5379) and only the state word, 'closed', in bold, the same form the completed
        intro takes (#3069), and the ask under it. No block is read: nothing was built, so there is
        nothing to test. -Parked as New-OnHoldMessage (#3494).
    #>
    param(
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [switch]$Parked,
        [AllowEmptyCollection()][string[]]$Assignees = @(),
        [AllowNull()][hashtable]$UserMap = @{}
    )

    $esc   = { param($s) ConvertTo-AsanaXmlText -Text $s }
    $ask   = if ($Parked) { '' } else { "`n$(& $esc (Get-OnHoldSecondLine))" }
    return "<body>$(Get-ClosedMessageHeaderHtml -Assignees $Assignees -UserMap $UserMap)`n`nGitHub issue ($(& $esc $IssueRef)) is <strong>closed</strong>$(& $esc (Get-ClosedMessageIntroTail -Cancelled -Parked:$Parked))$ask</body>"
}

function New-WithdrawnMessage {
    <#
        Pure: the withdrawn comment as plain text (#5080) -- the header, a blank line, and the fixed line
        'GitHub issue (<ref>) is closed as not planned: no development work will be done for this Asana
        task.' Posted on a close as not planned with no awaiting-* label, because the task already read
        report-issue's 'now in progress' (#3253) and silence left it standing. Deliberately no 'see the
        issue for why': not every requester can open the repo (#3004).
    #>
    param(
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [AllowEmptyCollection()][string[]]$Assignees = @(),
        [AllowNull()][hashtable]$UserMap = @{}
    )
    return ((@((Get-ClosedMessageHeader -Assignees $Assignees -UserMap $UserMap), '', "GitHub issue ($IssueRef) is closed as not planned$(Get-ClosedMessageIntroTail -Withdrawn)")) -join "`n")
}

function New-WithdrawnMessageHtml {
    <#
        Pure: the withdrawn message as Asana html_text (#5080) -- the header, then the issue name as a
        link and only the state words, 'closed as not planned', in bold, as the on-hold message does
        for 'closed'. No block is read: nothing was built.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [AllowEmptyCollection()][string[]]$Assignees = @(),
        [AllowNull()][hashtable]$UserMap = @{}
    )

    $esc   = { param($s) ConvertTo-AsanaXmlText -Text $s }
    return "<body>$(Get-ClosedMessageHeaderHtml -Assignees $Assignees -UserMap $UserMap)`n`nGitHub issue ($(& $esc $IssueRef)) is <strong>closed as not planned</strong>$(& $esc (Get-ClosedMessageIntroTail -Withdrawn))</body>"
}

function Select-SessionPasteBlockBody {
    <#
        Pure: out of an issue's comment bodies, the NEWEST one that is a block the message would carry
        -- the marker, and sections that are not a placeholder copy ('[ADD LINK]'). '' when there is
        none. The whole body, because whether it is a research block (#3004) is read from its marker,
        which sits outside the sections.
    #>
    param([string[]]$Bodies = @())

    # THE PREDICATE IS Test-AsanaPasteBlockBody, THE ONE THE FRESHNESS CHECK JUDGES BY (#2968): a block it
    # skipped here and accepted there would let a newer degenerate comment make an old block look fresh.
    $list = @($Bodies)
    for ($i = $list.Count - 1; $i -ge 0; $i--) {
        $body = [string]$list[$i]
        if (Test-AsanaPasteBlockBody -Body $body) { return $body }
    }
    return ''
}

function Select-SessionPasteBlockSections {
    <#
        Pure: the sections of the block Select-SessionPasteBlockBody picks. '' when there is none.
    #>
    param([string[]]$Bodies = @())
    $body = Select-SessionPasteBlockBody -Bodies $Bodies
    if (-not $body) { return '' }
    return (Get-PasteBlockSections -Body $body)
}

function Get-OnHoldLabelNames {
    <#
        Pure: the labels that turn a close as not planned into a close while WAITING (#2732, #2902). It is
        the pair the BWJ procedure sanctions for parking a ticket blocked on its requester: not planned,
        with this label kept on through the close. The current name first, then the former one
        (awaiting-more-info until #2917): a tracker keeps the old name until somebody renames it there,
        and a not-planned close under it must still post the on-hold message.
    #>
    return @('awaiting-info-client', 'awaiting-more-info')
}

function Test-ParkedLabelName {
    <#
        Pure: whether a label parks an issue without rejecting it (#3494) -- any of the awaiting-* family
        (awaiting-action-external, awaiting-review-client, awaiting-decision-client, ...). Read by prefix
        rather than listed, so a label added to the family later needs no edit here. The info labels
        (Get-OnHoldLabelNames) are in the family too, and are told apart by the caller.
    #>
    param([AllowEmptyString()][string]$Name = '')
    return (([string]$Name).Trim().ToLowerInvariant() -like 'awaiting-*')
}

function Get-ClosedMessageDecision {
    <#
        Pure: whether this close or reopen gets a message, which one (Kind: 'closed' | 'on-hold' |
        'reopened'), and why not where it does not. Post is $true for a reopen; for a close as completed
        (or one with no reason, which GitHub treated as completed); and for a close as NOT PLANNED that
        still carries the awaiting-info-client label (#2902) -- the parked-while-waiting pair, which gets the
        on-hold message -- and since #3494 any other awaiting-* label too, with Parked $true so the message
        takes the neutral intro. All three need an issue whose body resolves to exactly one task. A LINKED
        event (#5093: an open issue gained its marker) posts nothing of its own and is Kind 'linked'; it
        needs the same single task, and the close reason, which it never carries, is not read. A reopen
        ignores the close reason: whatever the issue was closed as, it is in development now (#2854). A
        close as not planned WITHOUT an awaiting-* label is a withdrawal (Kind 'withdrawn', #5080): the
        task already read the created comment 'now in progress', so it is told the work will not be done.
        A duplicate is somebody else's ticket and stays silent, because nothing was built (#2765).
    #>
    param(
        [AllowEmptyString()][string]$StateReason = '',
        [AllowEmptyString()][string]$IssueBody = '',
        [ValidateSet('closed', 'reopened', 'linked')][string]$Event = 'closed',
        [AllowEmptyCollection()][string[]]$Labels = @()
    )

    $reason = ([string]$StateReason).Trim().ToLowerInvariant()
    $kind   = if ($Event -eq 'reopened') { 'reopened' } elseif ($Event -eq 'linked') { 'linked' } else { 'closed' }
    $parked = $false
    if ($Event -eq 'closed' -and $reason -and $reason -ne 'completed') {
        $names  = @($Labels | ForEach-Object { ([string]$_).Trim().ToLowerInvariant() })
        $info   = @($names | Where-Object { (Get-OnHoldLabelNames) -contains $_ }).Count -gt 0
        $other  = @($names | Where-Object { Test-ParkedLabelName -Name $_ }).Count -gt 0
        if ($reason -ne 'not_planned') {
            return [pscustomobject]@{ Post = $false; Gid = $null; Kind = $null; Parked = $false; Source = $null; Why = "closed as '$reason' -- nothing was built, so the task is told nothing (#2765)." }
        }
        if ($info -or $other) {
            $kind   = 'on-hold'
            # THE INFO LABEL WINS when both are on: its message carries the ask the requester has to answer.
            $parked = -not $info
        } else {
            $kind = 'withdrawn'
        }
    }
    $ref = Resolve-AsanaTaskRef -IssueBody $IssueBody
    if ($ref.Source -eq 'ambiguous') {
        return [pscustomobject]@{ Post = $false; Gid = $null; Kind = $null; Parked = $false; Source = $null; Why = "the body links several different Asana tasks ($($ref.Candidates -join ', ')) -- refusing to guess. Add an explicit <!-- asana-task: GID --> marker to settle it." }
    }
    if (-not $ref.Gid) {
        return [pscustomobject]@{ Post = $false; Gid = $null; Kind = $null; Parked = $false; Source = $null; Why = 'no Asana task is linked from the issue -- nothing to tell.' }
    }
    return [pscustomobject]@{ Post = $true; Gid = $ref.Gid; Kind = $kind; Parked = $parked; Source = $ref.Source; Why = "matched by $($ref.Source)" }
}

function ConvertFrom-IssueLabelList {
    <#
        Pure: the ISSUE_LABELS the workflow passes -- the label names as a JSON array, by GitHub's own
        toJSON() -- as a list. JSON rather than a joined string because a label name may hold a comma.
        Empty (a workflow copied before #2902) or unparseable is no labels, which leaves a not-planned
        close silent, as it was.
    #>
    param([AllowEmptyString()][string]$Text = '')
    if (-not ([string]$Text).Trim()) { return @() }
    # -InputObject and foreach, not a pipe: Windows PowerShell 5.1 sends a parsed array down the pipeline
    # as ONE object, which would read every label as a single joined name.
    try { $parsed = ConvertFrom-Json -InputObject ([string]$Text) } catch { return @() }
    $names = @(foreach ($n in $parsed) { ([string]$n).Trim() })
    return @($names | Where-Object { $_ })
}

function New-AsanaCommentRequest {
    <#
        Pure: the POST that adds an html_text comment to a task. The only write this script can build.
        A non-numeric GID is refused before it can reach a URL.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Gid,
        [Parameter(Mandatory = $true)][string]$Html
    )
    if ($Gid -notmatch '\A[0-9]+\z') { throw "Refusing to build a request for a non-numeric task GID: '$Gid'." }
    [pscustomobject]@{
        Method = 'POST'
        Uri    = "$script:AsanaApiBase/tasks/$Gid/stories"
        Body   = (ConvertTo-Json @{ data = @{ html_text = $Html } } -Compress -Depth 5)
    }
}

function Test-TrustedCommentAuthor {
    <#
        Pure: may a comment by an author with this GitHub association supply the block? OWNER, MEMBER and
        COLLABORATOR only -- the people who can ship the work. See the header's trust paragraph.
    #>
    param([AllowEmptyString()][string]$Association)
    return (@('OWNER', 'MEMBER', 'COLLABORATOR') -contains ([string]$Association).Trim().ToUpperInvariant())
}

function Test-TrustedRepoPermission {
    <#
        Pure: may an author with this repo permission supply the block (#2907)? admin or write only --
        GitHub's legacy base role, where maintain reads as write and triage as read. The people who can
        ship the work, whatever their org membership's visibility.
    #>
    param([AllowEmptyString()][string]$Permission)
    return (@('admin', 'write') -contains ([string]$Permission).Trim().ToLowerInvariant())
}

function Test-GitHubUserLogin {
    <#
        Pure: is this a GitHub user login -- letters, digits and single hyphens, 39 at most? Only such a
        login is asked about or printed: a bot's 'name[bot]' is no user and holds no repo permission.
    #>
    param([AllowEmptyString()][string]$Login)
    return ([string]$Login -cmatch '\A[A-Za-z0-9](?:-?[A-Za-z0-9]){0,38}\z')
}

function Test-NamedAppComment {
    <#
        Pure (#5492): was this comment written by the one GitHub App the store names? All three have to
        agree: the login is '<slug>[bot]', which no user can register; the account is a Bot; and GitHub
        says that App posted it. A person's comment posted THROUGH an App keeps the person's login.
    #>
    param([Parameter(Mandatory = $true)]$Comment, [AllowEmptyString()][string]$App = '')
    if (-not $App) { return $false }
    foreach ($name in 'Login', 'Type', 'App') { if (-not $Comment.PSObject.Properties[$name]) { return $false } }
    return ([string]$Comment.Login -eq ($App + '[bot]') -and [string]$Comment.Type -eq 'Bot' -and [string]$Comment.App -eq $App)
}

function Get-PermissionCheckLogins {
    <#
        Pure: the distinct logins whose repo permission must be asked (#2907) -- the authors of comments
        that carry the block's marker but whose association is not trusted. Nothing else is asked about,
        so an issue whose block came from a visible member costs no extra call.
    #>
    param([AllowEmptyCollection()][object[]]$Comments = @())

    $marker = Get-AsanaPasteBlockMarker
    $logins = foreach ($c in @($Comments)) {
        if (Test-TrustedCommentAuthor -Association ([string]$c.Association)) { continue }
        if (-not ([string]$c.Body).Contains($marker)) { continue }
        if (Test-GitHubUserLogin -Login ([string]$c.Login)) { [string]$c.Login }
    }
    return @($logins | Select-Object -Unique)
}

function Get-CollaboratorPermissionApiArgs {
    <#
        Pure: the gh arguments that read one user's permission on the repo (#2907). A login that is not
        a user login is refused before it can reach the request path.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [Parameter(Mandatory = $true)][string]$Login
    )
    if ($IssueRef -notmatch '\A([^\s#/]+)/([^\s#/]+)#([0-9]+)\z') { throw "IssueRef '$IssueRef' is not 'owner/repo#<n>'." }
    if (-not (Test-GitHubUserLogin -Login $Login)) { throw 'Refusing to ask the permission of a login that is not a GitHub user login.' }
    return @('api', "repos/$($Matches[1])/$($Matches[2])/collaborators/$Login/permission", '--jq', '.permission')
}

function Read-CollaboratorPermission {
    <#
        One user's repo permission, read through gh: Ok, Permission, ExitCode, Error. A failed read is
        reported, never taken as a permission (#2875's lesson): Error is gh's own stderr.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [Parameter(Mandatory = $true)][string]$Login
    )

    $run = Invoke-GhCapture -GhArgs (Get-CollaboratorPermissionApiArgs -IssueRef $IssueRef -Login $Login)
    if ($run.ExitCode -ne 0) {
        return [pscustomobject]@{ Ok = $false; Permission = ''; ExitCode = $run.ExitCode; Error = $run.Error }
    }
    return [pscustomobject]@{ Ok = $true; Permission = (@($run.Out) -join '').Trim(); ExitCode = 0; Error = '' }
}

function ConvertFrom-IssueListJson {
    <#
        Pure: the issues out of 'gh issue list --json' text, as a list. Empty text and '[]' are an EMPTY
        list (Count 0) on Windows PowerShell 5.1 as well as 7: 5.1 hands a parsed '[]' down a pipeline as
        one object, so the array is read with -InputObject and unrolled with foreach.
    #>
    param([AllowEmptyString()][string]$Text = '')

    if (-not ([string]$Text).Trim()) { return @() }
    $parsed = ConvertFrom-Json -InputObject ([string]$Text)
    return @(foreach ($x in $parsed) { $x })
}

function Get-MarkerOwnerIssueNumbers {
    <#
        Pure (#5104): the numbers of the issues, other than -Exclude, whose body carries the
        asana-task marker for exactly this task GID. Those issues OWN the task; an issue that only
        cites its URL does not. -Issues are objects with number and body (a null body is no marker).
    #>
    param(
        [AllowEmptyCollection()][object[]]$Issues = @(),
        [Parameter(Mandatory = $true)][string]$Gid,
        [int]$Exclude = 0
    )
    if ($Gid -notmatch '\A[0-9]+\z') { throw "Refusing to look for the owner of a non-numeric task GID: '$Gid'." }
    $pattern = '<!--\s*asana-task:\s*' + $Gid + '\s*-->'
    $found = New-Object System.Collections.Generic.List[int]
    foreach ($issue in @($Issues)) {
        if ($null -eq $issue) { continue }
        $n = [int]$issue.number
        if ($n -eq $Exclude) { continue }
        if (([string]$issue.body) -match $pattern) { $found.Add($n) }
    }
    return @($found.ToArray() | Sort-Object)
}

function Get-MarkerOwnerSearchApiArgs {
    <#
        Pure (#5104): the gh arguments that list the repo's issues (open and closed) whose text mentions
        the task GID, with their bodies, so the marker owner can be picked out of them. A non-numeric
        GID and a malformed IssueRef are refused before they reach the command line.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [Parameter(Mandatory = $true)][string]$Gid
    )
    if ($IssueRef -notmatch '\A([^\s#/]+)/([^\s#/]+)#([0-9]+)\z') { throw "IssueRef '$IssueRef' is not 'owner/repo#<n>'." }
    $repo = "$($Matches[1])/$($Matches[2])"
    if ($Gid -notmatch '\A[0-9]+\z') { throw "Refusing to search for a non-numeric task GID: '$Gid'." }
    return @('issue', 'list', '--repo', $repo, '--state', 'all', '--search', $Gid, '--limit', '100', '--json', 'number,body')
}

function Read-MarkerOwnerIssues {
    <#
        The issues of this repo that carry the asana-task marker for -Gid, other than the issue itself
        (#5104), read through gh: Ok, Numbers, ExitCode, Error. A failed read is reported, never taken
        as "no owner": the caller decides what a failed read costs.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [Parameter(Mandatory = $true)][string]$Gid
    )

    $run = Invoke-GhCapture -GhArgs (Get-MarkerOwnerSearchApiArgs -IssueRef $IssueRef -Gid $Gid)
    if ($run.ExitCode -ne 0) {
        return [pscustomobject]@{ Ok = $false; Numbers = @(); ExitCode = $run.ExitCode; Error = $run.Error }
    }
    try {
        $issues = @(ConvertFrom-IssueListJson -Text ([string]($run.Out -join "`n")))
    } catch {
        return [pscustomobject]@{ Ok = $false; Numbers = @(); ExitCode = 0; Error = "the issue listing could not be parsed: $($_.Exception.Message)" }
    }
    $self = [int]($IssueRef -replace '\A.*#', '')
    return [pscustomobject]@{ Ok = $true; Numbers = @(Get-MarkerOwnerIssueNumbers -Issues $issues -Gid $Gid -Exclude $self); ExitCode = 0; Error = '' }
}

function Select-TrustedCommentBodies {
    <#
        Pure: the bodies that may supply the block, in the order GitHub returned them, and a note for every
        marker comment that was NOT carried (#2907). A comment is carried when its association is trusted,
        or -- for a marker comment -- when -Permissions answers admin or write for its author. -Permissions
        maps a login to its permission string, or to $null where the read failed. A note names the
        association and the permission, and the login only when it is a user login; never the body.
        Comments is the same set as the objects themselves, so the block's TIME stays with its body
        (#2968). -App is the one GitHub App the store trusts ('' for none), carried only where
        -AppPull says a person merged the issue's pull request (#5492).
    #>
    param(
        [AllowEmptyCollection()][object[]]$Comments = @(),
        [hashtable]$Permissions = @{},
        [AllowEmptyString()][string]$App = '',
        [AllowNull()]$AppPull = $null
    )

    $marker = Get-AsanaPasteBlockMarker
    $bodies = @()
    $kept   = @()
    $notes  = @()
    $dropped = 0
    foreach ($c in @($Comments)) {
        $assoc = ([string]$c.Association).Trim().ToUpperInvariant()
        $body  = [string]$c.Body
        if (Test-TrustedCommentAuthor -Association $assoc) { $bodies += $body; $kept += $c; continue }
        if (-not $body.Contains($marker)) { continue }
        $login = [string]$c.Login
        $shown = if ($assoc) { $assoc } else { 'unknown' }
        if (Test-NamedAppComment -Comment $c -App $App) {
            if ($null -ne $AppPull -and $AppPull.Ok -and $AppPull.Number -gt 0) {
                $bodies += $body
                $kept   += $c
                $notes  += "a go-live block comment by the GitHub App '$App' was carried: a person merged pull request #$($AppPull.Number) (#5492)."
            } else {
                $dropped++
                $notes += "a go-live block comment by the GitHub App '$App' was not carried: $(if ($null -ne $AppPull) { $AppPull.Why } else { 'who merged the issue''s pull request was not read' })."
            }
            continue
        }
        if (-not (Test-GitHubUserLogin -Login $login)) {
            $dropped++
            $notes += "a go-live block comment was not carried: its author (association $shown) is not a GitHub user login."
            continue
        }
        if (-not $Permissions.ContainsKey($login) -or $null -eq $Permissions[$login]) {
            $dropped++
            $notes += "a go-live block comment by '$login' was not carried: association $shown, and their repo permission could not be read."
            continue
        }
        $perm = ([string]$Permissions[$login]).Trim().ToLowerInvariant()
        if (Test-TrustedRepoPermission -Permission $perm) {
            $bodies += $body
            $kept   += $c
            $notes  += "a go-live block comment by '$login' was carried on repo permission '$perm' (association $shown)."
            continue
        }
        $dropped++
        $notes += "a go-live block comment by '$login' was not carried: association $shown, repo permission '$(if ($perm -cmatch '\A[a-z_]{1,20}\z') { $perm } else { 'unrecognized' })'."
    }
    return [pscustomobject]@{ Bodies = $bodies; Comments = $kept; Notes = $notes; Dropped = $dropped }
}

function Get-IssueCommentsApiArgs {
    <#
        Pure: the gh arguments that read an issue's comments through REST (#2875) --
        'gh api repos/<owner>/<repo>/issues/<n>/comments', which the workflow's 'issues: read' covers by
        GitHub's own documentation. The GraphQL read this replaced ('gh issue view --json comments')
        answered nothing on the runner for an issue carrying a trusted block. --paginate walks every
        page, and --jq runs on each page and prints one compact JSON object per comment per line, so
        the pages never arrive as several concatenated arrays and no newer-gh flag (--slurp) is needed.
        The author's login comes along for the permission check (#2907), and created_at for the
        freshness check against the last reopen (#2968); the account type and the posting App's slug
        identify a named App's comment (#5492).
    #>
    param([Parameter(Mandatory = $true)][string]$IssueRef)

    if ($IssueRef -notmatch '\A([^\s#/]+)/([^\s#/]+)#([0-9]+)\z') { throw "IssueRef '$IssueRef' is not 'owner/repo#<n>'." }
    return @('api', "repos/$($Matches[1])/$($Matches[2])/issues/$($Matches[3])/comments", '--paginate',
             '--jq', '.[] | {author_association, login: .user.login, type: .user.type, app: .performed_via_github_app.slug, body, created_at}')
}

function ConvertFrom-IssueCommentLines {
    <#
        Pure: every comment -- Association, Login, Type, App, Body, CreatedAt -- out of the lines the REST read prints, one JSON
        object per comment, over every page, in the order GitHub returns them (oldest first). Which of
        them may supply the block is Select-TrustedCommentBodies' question, not this one's (#2907).
        Blank lines are skipped; a line that does not parse throws, so a garbled read is reported as a
        failed read rather than as an issue with no block.
    #>
    param([AllowEmptyCollection()][AllowEmptyString()][string[]]$Lines = @())

    $comments = @()
    foreach ($line in @($Lines)) {
        $text = ([string]$line).Trim()
        if (-not $text) { continue }
        $comment = $text | ConvertFrom-Json
        $comments += [pscustomobject]@{
            Association = [string]$comment.author_association
            Login       = [string]$comment.login
            Type        = [string]$comment.type
            App         = [string]$comment.app
            Body        = [string]$comment.body
            CreatedAt   = [string]$comment.created_at
        }
    }
    return $comments
}

function Read-IssueComments {
    <#
        Every comment of the issue, read through gh (Get-IssueCommentsApiArgs), and whether the read
        worked at all: Ok, Comments, ExitCode, Error. A FAILED READ IS NOT AN ISSUE WITHOUT A
        BLOCK (#2875): the read this replaced discarded gh's stderr and answered an empty list, and the
        log then said 'none was on the issue' about an issue that carried one. Error is gh's own stderr
        -- an API or auth message, never a comment body -- so the caller can log it.
    #>
    param([Parameter(Mandatory = $true)][string]$IssueRef)

    $run = Invoke-GhCapture -GhArgs (Get-IssueCommentsApiArgs -IssueRef $IssueRef)
    if ($run.ExitCode -ne 0) {
        return [pscustomobject]@{ Ok = $false; Comments = @(); ExitCode = $run.ExitCode; Error = $run.Error }
    }
    try { $comments = @(ConvertFrom-IssueCommentLines -Lines $run.Out) } catch {
        return [pscustomobject]@{ Ok = $false; Comments = @(); ExitCode = 0; Error = 'gh exited 0, but its output did not parse as one comment per line.' }
    }
    return [pscustomobject]@{ Ok = $true; Comments = $comments; ExitCode = 0; Error = '' }
}

function Get-IssueReopenApiArgs {
    <#
        Pure: the gh arguments that read when an issue was reopened (#2968) -- REST again, like the
        comment read (#2875): 'gh api repos/<owner>/<repo>/issues/<n>/events', which 'issues: read' covers,
        paginated, with --jq keeping only the reopened events' created_at, one timestamp per line.
    #>
    param([Parameter(Mandatory = $true)][string]$IssueRef)

    if ($IssueRef -notmatch '\A([^\s#/]+)/([^\s#/]+)#([0-9]+)\z') { throw "IssueRef '$IssueRef' is not 'owner/repo#<n>'." }
    return @('api', "repos/$($Matches[1])/$($Matches[2])/issues/$($Matches[3])/events", '--paginate',
             '--jq', '.[] | select(.event == "reopened") | .created_at')
}

function ConvertFrom-ReopenEventLines {
    <#
        Pure: the LATEST reopen out of the lines the events read prints, as the timestamp text, or $null
        where there were none -- the issue was never reopened. A line that is not a timestamp throws, so
        a garbled read is reported as a failed read and never as an issue that was not reopened (#2968).
    #>
    param([AllowEmptyCollection()][AllowEmptyString()][string[]]$Lines = @())

    $latest = $null
    $latestText = $null
    foreach ($line in @($Lines)) {
        $text = ([string]$line).Trim()
        if (-not $text) { continue }
        $at = ConvertTo-AsanaInstant -Value $text
        if ($null -eq $at) { throw 'a reopen event line is not a timestamp.' }
        if ($null -eq $latest -or $at -gt $latest) { $latest = $at; $latestText = $text }
    }
    return $latestText
}

function Read-LastReopen {
    <#
        When the issue was last reopened, read through gh (Get-IssueReopenApiArgs): Ok, LastReopenedAt
        ($null where it never was), ExitCode, Error -- the shape of the comment read, and a failed read
        is reported the same way (#2875). A FAILED READ IS NOT AN ISSUE THAT WAS NEVER REOPENED: the
        caller must not take it for one (Invoke-Main holds the block back, and says why).
    #>
    param([Parameter(Mandatory = $true)][string]$IssueRef)

    $run = Invoke-GhCapture -GhArgs (Get-IssueReopenApiArgs -IssueRef $IssueRef)
    if ($run.ExitCode -ne 0) {
        return [pscustomobject]@{ Ok = $false; LastReopenedAt = $null; ExitCode = $run.ExitCode; Error = $run.Error }
    }
    try { $last = ConvertFrom-ReopenEventLines -Lines $run.Out } catch {
        return [pscustomobject]@{ Ok = $false; LastReopenedAt = $null; ExitCode = 0; Error = 'gh exited 0, but its output did not parse as one timestamp per line.' }
    }
    return [pscustomobject]@{ Ok = $true; LastReopenedAt = $last; ExitCode = 0; Error = '' }
}

function Get-IssueStateApiArgs {
    <#
        Pure: the gh arguments that read the issue's CURRENT state, 'open' or 'closed' (#3995) -- REST
        like the other reads, 'gh api repos/<owner>/<repo>/issues/<n>', which 'issues: read' covers.
    #>
    param([Parameter(Mandatory = $true)][string]$IssueRef)

    if ($IssueRef -notmatch '\A([^\s#/]+)/([^\s#/]+)#([0-9]+)\z') { throw "IssueRef '$IssueRef' is not 'owner/repo#<n>'." }
    return @('api', "repos/$($Matches[1])/$($Matches[2])/issues/$($Matches[3])", '--jq', '.state')
}

function Read-IssueState {
    <#
        The issue's current state through gh (Get-IssueStateApiArgs): Ok, State ('open' | 'closed'),
        ExitCode, Error. Anything else gh prints is a failed read, never a state.
    #>
    param([Parameter(Mandatory = $true)][string]$IssueRef)

    $run = Invoke-GhCapture -GhArgs (Get-IssueStateApiArgs -IssueRef $IssueRef)
    if ($run.ExitCode -ne 0) {
        return [pscustomobject]@{ Ok = $false; State = ''; ExitCode = $run.ExitCode; Error = $run.Error }
    }
    $state = (@($run.Out) -join '').Trim().ToLowerInvariant()
    if ($state -notin @('open', 'closed')) {
        return [pscustomobject]@{ Ok = $false; State = ''; ExitCode = 0; Error = 'gh exited 0, but its output was not open or closed.' }
    }
    return [pscustomobject]@{ Ok = $true; State = $state; ExitCode = 0; Error = '' }
}

function Test-SupersededEvent {
    <#
        Pure: whether the issue's current state has already moved past this event (#3995) -- a reopen of
        an issue that is closed now, or a close of one that is open now. The concurrency group serialises
        runs in the order GitHub CREATED them, not the order the events happened: on xoxowildhearts#512
        the reopen's run was created one second after the close's, so 'back in development' posted last
        over an issue that was closed. A superseded event posts nothing, because the run of the later
        event carries the current state. An unknown state ($null or empty) is not superseded.
    #>
    param(
        [ValidateSet('closed', 'reopened', 'linked')][string]$Event = 'closed',
        [AllowEmptyString()][string]$State = ''
    )

    $now = ([string]$State).Trim().ToLowerInvariant()
    # A LINKED event (#5093) says the issue is open; once it is closed, the close's own run speaks.
    if ($Event -eq 'reopened' -or $Event -eq 'linked') { return $now -eq 'closed' }
    return $now -eq 'open'
}

function Test-CardBornAfterClose {
    <#
        Pure (#5058, widened by #5066): was the Asana task created after the WORK was done? Only then is it
        a card nobody waits on a result from: a session created it for an issue that was already done (#5046).
        The work is done at the close (#5058) or, earlier, when the merged pull request that closes the issue
        was opened (#5066: a card made while that PR was already open, before the merge closed the issue).
        True where the task's created_at parses and is strictly later than the closed_at, or strictly later
        than a parsed -PullOpenedAt. An empty or unparsable PullOpenedAt falls back to the closed_at
        comparison alone; an empty or unparsable task created_at or closed_at never counts for itself, so a
        failed read posts as before. Parsed culture-invariant, as UTC.
    #>
    param(
        [AllowEmptyString()][string]$TaskCreatedAt = '',
        [AllowEmptyString()][string]$IssueClosedAt = '',
        [AllowEmptyString()][string]$PullOpenedAt = ''
    )

    $styles = [Globalization.DateTimeStyles]::AdjustToUniversal -bor [Globalization.DateTimeStyles]::AssumeUniversal
    $inv = [Globalization.CultureInfo]::InvariantCulture
    $created = [datetime]::MinValue
    if (-not [datetime]::TryParse(([string]$TaskCreatedAt).Trim(), $inv, $styles, [ref]$created)) { return $false }
    $closed = [datetime]::MinValue
    if ([datetime]::TryParse(([string]$IssueClosedAt).Trim(), $inv, $styles, [ref]$closed) -and $created -gt $closed) { return $true }
    $opened = [datetime]::MinValue
    if ([datetime]::TryParse(([string]$PullOpenedAt).Trim(), $inv, $styles, [ref]$opened) -and $created -gt $opened) { return $true }
    return $false
}

function Get-ClosingPullOpenedAt {
    <#
        Pure (#5066): when the EARLIEST merged pull request that closes this issue was opened. -Lines are
        what Get-IssueTimelineApiArgs's --jq prints, one compact JSON object per line (number, created_at,
        body, repo, merged_at) for each cross-referenced event whose source is a pull request. A source
        counts only when it is in the same repo (-Repo, 'owner/name', compared case-insensitively), is
        merged (merged_at not null), and its body carries a GitHub closing keyword against this issue
        ('Closes #n' or 'Fixes https://.../issues/n') once markdown code spans are stripped -- a reference
        inside backticks closes nothing on GitHub either. A mention without a keyword, an unmerged PR, a
        PR in another repo or a plain issue does not count. Returns an object: OpenedAt (the created_at text,
        '' where none counts) and Number (that PR's number, 0 where none counts). A line that is not JSON
        throws, so a garbled read is a failed read and never "no closing PR".
        The keyword set is a copy of $script:PrClosingKeywords in dkj-repo-workflow's
        scripts/lib/pr-issues-lib.ps1 (Get-PrClosingKeywords), the canonical one, which this job's sparse
        checkout does not fetch; the bwj suite asserts the two sets are equal.
    #>
    param(
        [AllowEmptyCollection()][AllowEmptyString()][string[]]$Lines = @(),
        [Parameter(Mandatory = $true)][int]$IssueNumber,
        [Parameter(Mandatory = $true)][string]$Repo
    )

    $kw = (Get-ClosingKeywordSet) -join '|'
    $best = $null
    $bestText = ''
    $bestNumber = 0
    foreach ($line in @($Lines)) {
        $text = ([string]$line).Trim()
        if (-not $text) { continue }
        $o = $text | ConvertFrom-Json
        if ($null -eq $o) { throw 'a timeline line is not a JSON object.' }
        $p = $o.PSObject.Properties
        if (-not $p['created_at'] -or -not $p['merged_at'] -or -not $p['body'] -or -not $p['repo']) { continue }
        if ($null -eq $o.merged_at -or -not ([string]$o.merged_at).Trim()) { continue }
        if (([string]$o.repo) -ne $Repo) { continue }
        $clean = Remove-InlineCodeSpans -Text ([string]$o.body)
        $closes = $false
        foreach ($m in [regex]::Matches($clean, "(?i)\b($kw)\s*:?\s+(?:#(\d+)\b|https?://\S+/issues/(\d+)\b)")) {
            $n = 0
            $digits = if ($m.Groups[2].Success) { $m.Groups[2].Value } else { $m.Groups[3].Value }
            if ([int]::TryParse($digits, [ref]$n) -and $n -eq $IssueNumber) { $closes = $true; break }
        }
        if (-not $closes) { continue }
        # PowerShell 7 turns an ISO string into a [datetime] while parsing JSON and 5.1 does not, so the
        # text is rebuilt culture-invariant from either.
        $createdText = if ($o.created_at -is [datetime]) { $o.created_at.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ', [Globalization.CultureInfo]::InvariantCulture) } else { ([string]$o.created_at).Trim() }
        $at = ConvertTo-AsanaInstant -Value $createdText
        if ($null -eq $at) { throw 'a timeline line has a created_at that is not a timestamp.' }
        if ($null -eq $best -or $at -lt $best) {
            $best = $at
            $bestText = $createdText
            $bestNumber = 0
            if ($p['number']) { [void][int]::TryParse(([string]$o.number), [ref]$bestNumber) }
        }
    }
    return [pscustomobject]@{ OpenedAt = $bestText; Number = $bestNumber }
}

function Get-ClosingKeywordSet {
    <# GitHub's closing keywords, lowercase: a copy of Get-PrClosingKeywords in dkj-repo-workflow's scripts/lib/pr-issues-lib.ps1 (#5066). #>
    return @('close', 'closes', 'closed', 'fix', 'fixes', 'fixed', 'resolve', 'resolves', 'resolved')
}

function Remove-InlineCodeSpans {
    <#
        Pure (#5066): blanks fenced blocks and inline code spans with '|' runs of the same length, as
        Remove-MarkdownCodeSpans in dkj-repo-workflow's pr-issues-lib.ps1 does, so a reference inside
        backticks closes nothing and a keyword cannot look adjacent to a reference across the gap.
    #>
    param([AllowEmptyString()][AllowNull()][string]$Text = '')

    if (-not $Text) { return '' }
    $out = [regex]::Replace($Text, '(?ms)^[ \t]*(```|~~~).*?^[ \t]*\1[ \t]*$', { '|' * $args[0].Length })
    return [regex]::Replace($out, '(`+)[^`]*?\1', { '|' * $args[0].Length })
}

function Get-IssueTimelineApiArgs {
    <#
        Pure (#5066): the gh arguments that read the pull requests that cross-reference the issue --
        'gh api repos/<owner>/<repo>/issues/<n>/timeline', paginated, which 'issues: read' covers. The --jq
        keeps the cross-referenced events whose source is a pull request and prints each as one compact JSON
        object: number, created_at, body, repo (full name) and merged_at (null where not merged).
    #>
    param([Parameter(Mandatory = $true)][string]$IssueRef)

    if ($IssueRef -notmatch '\A([^\s#/]+)/([^\s#/]+)#([0-9]+)\z') { throw "IssueRef '$IssueRef' is not 'owner/repo#<n>'." }
    return @('api', "repos/$($Matches[1])/$($Matches[2])/issues/$($Matches[3])/timeline", '--paginate',
             '--jq', '.[] | select(.event == "cross-referenced") | select(.source.issue.pull_request != null) | .source.issue | {number: .number, created_at: .created_at, body: (.body // ""), repo: .repository.full_name, merged_at: .pull_request.merged_at} | tojson')
}

function Read-ClosingPullOpenedAt {
    <#
        When the merged pull request that closes the issue was opened (#5066), read through gh
        (Get-IssueTimelineApiArgs): Ok, OpenedAt ('' where none counts), Number, ExitCode, Error. A non-zero
        exit or output that does not parse is Ok = $false, and the caller judges on the close alone.
    #>
    param([Parameter(Mandatory = $true)][string]$IssueRef)

    if ($IssueRef -notmatch '\A([^\s#/]+)/([^\s#/]+)#([0-9]+)\z') { throw "IssueRef '$IssueRef' is not 'owner/repo#<n>'." }
    $repo = "$($Matches[1])/$($Matches[2])"
    $issueNumber = [int]$Matches[3]
    $run = Invoke-GhCapture -GhArgs (Get-IssueTimelineApiArgs -IssueRef $IssueRef)
    if ($run.ExitCode -ne 0) {
        return [pscustomobject]@{ Ok = $false; OpenedAt = ''; Number = 0; ExitCode = $run.ExitCode; Error = $run.Error }
    }
    try { $pull = Get-ClosingPullOpenedAt -Lines @($run.Out) -IssueNumber $issueNumber -Repo $repo } catch {
        return [pscustomobject]@{ Ok = $false; OpenedAt = ''; Number = 0; ExitCode = 0; Error = 'gh exited 0, but its output did not parse as one pull request per line.' }
    }
    return [pscustomobject]@{ Ok = $true; OpenedAt = $pull.OpenedAt; Number = $pull.Number; ExitCode = 0; Error = '' }
}

function Test-PersonMergedPull {
    <#
        Pure (#5492): did a PERSON merge this pull request, for this issue, in this round? It must be cut
        for the issue on this repo's own branch '<prefix>/<n>-', merged into the default branch by an
        account of type User, after the last reopen, so round 1's review never vouches for round 2.
        THE BRANCH, NEVER THE BODY: the App can still write 'Closes #n' into an old pull request's body
        after a person merged it. A merged pull request's head branch does not change.
        Whether merge-on-green did the merging is not in this answer: see Read-PersonMergedPull.
    #>
    param(
        [AllowNull()]$Pull,
        [Parameter(Mandatory = $true)][int]$IssueNumber,
        [Parameter(Mandatory = $true)][string]$Repo,
        [AllowNull()]$LastReopenedAt = $null
    )
    if ($null -eq $Pull) { return $false }
    $mergedAt = ConvertTo-AsanaInstant -Value $Pull.merged_at
    if ($null -eq $mergedAt -or [string]$Pull.merged_by_type -cne 'User') { return $false }
    if (-not [string]$Pull.base -or [string]$Pull.base -cne [string]$Pull.default_branch) { return $false }
    if ([string]$Pull.head_repo -ne $Repo -or [string]$Pull.head -notmatch '\A[^/\s]+/(\d{1,9})-' -or [int]$Matches[1] -ne $IssueNumber) { return $false }
    if ($null -eq $LastReopenedAt) { return $true }
    $reopened = ConvertTo-AsanaInstant -Value $LastReopenedAt
    return ($null -ne $reopened -and $mergedAt -gt $reopened)
}

function Read-PersonMergedPull {
    <#
        The pull request that lets the named App's block count (#5492), read through gh: Ok, Number (0 for
        none) and Why. The candidates are the merged pull requests, among the hundred last updated, whose
        head branch names the issue; the newest ten are read. A read that fails is Ok = $false and never
        a person's merge.
        'merged_by' ALONE PROVES NOTHING: merge-on-green merges with an owner's token, so GitHub names that
        owner as the merger (measured on this repo's #5490). It merges only what was labelled
        'merge-when-green', so a pull request that EVER got that label does not count. The label's
        event is read, because the label itself can be taken off afterwards.
    #>
    param([Parameter(Mandatory = $true)][string]$IssueRef)

    if ($IssueRef -notmatch '\A([^\s#/]+)/([^\s#/]+)#([0-9]+)\z') { throw "IssueRef '$IssueRef' is not 'owner/repo#<n>'." }
    $repo = "$($Matches[1])/$($Matches[2])"; $issueNumber = [int]$Matches[3]
    $failed = { param($what, $run) [pscustomobject]@{ Ok = $false; Number = 0; Why = "$what could not be read (gh exited $($run.ExitCode): $($run.Error))" } }

    $reopen = Read-LastReopen -IssueRef $IssueRef
    if (-not $reopen.Ok) { return (& $failed 'the issue''s last reopen' $reopen) }
    $run = Invoke-GhCapture -GhArgs @('api', "repos/$repo/pulls?state=closed&sort=updated&direction=desc&per_page=100", '--jq', '.[] | select(.merged_at != null) | "\(.number) \(.head.ref)"')
    if ($run.ExitCode -ne 0) { return (& $failed 'the recently merged pull requests' $run) }
    $numbers = foreach ($line in @($run.Out)) {
        if ([string]$line -match '\A(\d{1,9}) [^/\s]+/(\d{1,9})-' -and [int]$Matches[2] -eq $issueNumber) { [int]$Matches[1] }
    }
    $armed = $false
    foreach ($n in @($numbers | Sort-Object -Unique -Descending | Select-Object -First 10)) {
        $run = Invoke-GhCapture -GhArgs @('api', "repos/$repo/pulls/$n", '--jq', '{merged_at, merged_by_type: .merged_by.type, head: .head.ref, head_repo: .head.repo.full_name, base: .base.ref, default_branch: .base.repo.default_branch} | tojson')
        if ($run.ExitCode -ne 0) { return (& $failed "pull request #$n" $run) }
        try { $pull = (@($run.Out) -join "`n") | ConvertFrom-Json } catch {
            return [pscustomobject]@{ Ok = $false; Number = 0; Why = "pull request #$n did not parse" }
        }
        if (-not (Test-PersonMergedPull -Pull $pull -IssueNumber $issueNumber -Repo $repo -LastReopenedAt $reopen.LastReopenedAt)) { continue }
        $run = Invoke-GhCapture -GhArgs @('api', "repos/$repo/issues/$n/events", '--paginate', '--jq', '.[] | select(.event == "labeled") | .label.name')
        if ($run.ExitCode -ne 0) { return (& $failed "the label history of pull request #$n" $run) }
        if (@($run.Out | ForEach-Object { ([string]$_).Trim() }) -contains 'merge-when-green') { $armed = $true; continue }
        return [pscustomobject]@{ Ok = $true; Number = $n; Why = '' }
    }
    $why = if ($armed) { 'its pull request was armed with merge-when-green, so no person is known to have merged it' }
           else { 'no pull request on a branch ''<prefix>/<n>-'' for this issue was merged by a person since its last reopen' }
    return [pscustomobject]@{ Ok = $true; Number = 0; Why = $why }
}
function Read-IssueClosedAt {
    <# The issue's closed_at through gh (REST, like Read-IssueState): Ok, ClosedAt, ExitCode, Error. #>
    param([Parameter(Mandatory = $true)][string]$IssueRef)

    if ($IssueRef -notmatch '\A([^\s#/]+)/([^\s#/]+)#([0-9]+)\z') { throw "IssueRef '$IssueRef' is not 'owner/repo#<n>'." }
    $run = Invoke-GhCapture -GhArgs @('api', "repos/$($Matches[1])/$($Matches[2])/issues/$($Matches[3])", '--jq', '.closed_at')
    if ($run.ExitCode -ne 0) {
        return [pscustomobject]@{ Ok = $false; ClosedAt = ''; ExitCode = $run.ExitCode; Error = $run.Error }
    }
    $at = (@($run.Out) -join '').Trim()
    if (-not $at -or $at -eq 'null') {
        return [pscustomobject]@{ Ok = $false; ClosedAt = ''; ExitCode = 0; Error = 'gh exited 0, but the issue has no closed_at.' }
    }
    return [pscustomobject]@{ Ok = $true; ClosedAt = $at; ExitCode = 0; Error = '' }
}

function Read-AsanaTaskCreatedAt {
    <# The task's created_at (#5058): Ok, CreatedAt. Never throws; -Get is injectable as in Read-AsanaTaskBoard. #>
    param(
        [Parameter(Mandatory = $true)][string]$Gid,
        [string]$Pat = '',
        [scriptblock]$Get = $null
    )
    if ($Gid -notmatch '\A[0-9]+\z') { return [pscustomobject]@{ Ok = $false; CreatedAt = '' } }
    if (-not $Get) { $Get = { param($Uri) Invoke-RestMethod -Method GET -Uri $Uri -Headers @{ Authorization = "Bearer $Pat" } } }
    try {
        $task = & $Get "$script:AsanaApiBase/tasks/$($Gid)?opt_fields=created_at"
    } catch { return [pscustomobject]@{ Ok = $false; CreatedAt = '' } }
    $at = [string]$task.data.created_at
    return [pscustomobject]@{ Ok = [bool]$at; CreatedAt = $at }
}

function Get-AddLabelApiArgs {
    <#
        Pure: the gh arguments that put one label on the issue (#4267) -- REST, 'POST
        repos/<owner>/<repo>/issues/<n>/labels', which 'issues: write' covers. GitHub creates a label the
        repo does not have yet, so a store needs no setup step for it.
    #>
    param([Parameter(Mandatory = $true)][string]$IssueRef, [Parameter(Mandatory = $true)][string]$Label)

    if ($Label -notmatch '\A[a-z0-9-]+\z') { throw "Label '$Label' is not a plain label name." }
    if ($IssueRef -notmatch '\A([^\s#/]+)/([^\s#/]+)#([0-9]+)\z') { throw "IssueRef '$IssueRef' is not 'owner/repo#<n>'." }
    return @('api', '-X', 'POST', "repos/$($Matches[1])/$($Matches[2])/issues/$($Matches[3])/labels", '-f', "labels[]=$Label")
}

function Get-ClosedMessageBlockPhrase {
    <#
        Pure: the half of the final log line that says what happened to the block. The cases are kept
        apart on purpose (#2875): a block was carried; the comments were read and none carried one; the
        comments could not be read, so nobody looked. Wherever no block went out, the message said the
        result message follows (#3004), and the phrase says so, so the log tells whoever reads the run
        that the assignee still owes the requester that message.
    #>
    param(
        [AllowEmptyString()][string]$Sections = '',
        [bool]$ReadOk = $true,
        # The carried block is a research block (#3004).
        [bool]$Research = $false,
        # The carried block is a measurement block (#3179).
        [bool]$Measure = $false,
        # The carried block is an already-fixed block (#3242).
        [bool]$AlreadyFixed = $false,
        # How many go-live block comments the trust check did not carry (#2907): a dropped block and an
        # absent one are different facts, and they used to share 'none was on the issue'.
        [int]$Dropped = 0,
        # Why a block that WAS on the issue is not being carried (#2968): 'stale' (it predates the last
        # reopen) or 'unread' (the reopen could not be read, so whether it does is unknown).
        [string]$Held = ''
    )
    if ($Sections) { if ($Measure) { return "with the session's measurement block" } if ($AlreadyFixed) { return "with the session's already-fixed block" } if ($Research) { return "with the session's research block" } return "with the session's go-live block" }
    $owed = "; the message says the result message follows, which the task's assignee still owes the requester"
    if ($Held -eq 'stale') { return "without a go-live block -- the only one on the issue predates its last reopen, so it describes an earlier round$owed" }
    if ($Held -eq 'unread') { return "without a go-live block -- one was on the issue, but when the issue was last reopened could not be read (the gh error is above), so whether it is stale is unknown$owed" }
    if (-not $ReadOk) { return "without a go-live block -- the comments could not be read (the gh error is above), so whether one was on the issue is unknown$owed" }
    if ($Dropped -gt 0) { return "without a go-live block -- one was on the issue but its author was not trusted (the reason is above)$owed" }
    return "without a go-live block -- none was on the issue$owed"
}

function Get-RepoStageCode {
    <#
        Pure: the section code the repo's Get-AsanaStageMap gives a stage -- 'Completed' by default, the
        stage whose column a reviewed task is moved to -- read from the TEXT of scripts/repo-config.ps1
        (#3017). '' when the file states no map or the map no such stage: the plugin's built-in map was
        retired with the CI mirror, so there is no default to fall back on, and the ask then names no
        section. A code is a number with at most one letter after it ('4', '3A'), quoted or bare.

        READ, NEVER RUN: the job holds ASANA_PAT, and dot-sourcing the repo's seam file would run whatever
        it does. Only the body of Get-AsanaStageMap is searched, up to the next function, and a line that
        is a comment does not count.
    #>
    param(
        [AllowEmptyString()][string]$ConfigText = '',
        [string]$Stage = 'Completed'
    )
    $start = [regex]::Match([string]$ConfigText, '(?im)^\s*function\s+Get-AsanaStageMap\b')
    if (-not $start.Success) { return '' }
    $body = $ConfigText.Substring($start.Index + $start.Length)
    $next = [regex]::Match($body, '(?im)^\s*function\s+')
    if ($next.Success) { $body = $body.Substring(0, $next.Index) }
    # A <# ... #> block is a comment however many lines it spans (code review, #3017).
    $body = [regex]::Replace($body, '(?s)<#.*?#>', '')
    # The key, bare or quoted, opens a line or follows '{' or ';' (a one-line hashtable), and the value
    # ends the entry.
    $key = [regex]::Escape($Stage)
    $m = [regex]::Match($body, "(?im)(?:^|[{;])\s*(?:$key|'$key'|`"$key`")\s*=\s*['`"]?([0-9]+[A-Za-z]?)['`"]?(?=\s*(?:[;}#]|$))")
    if ($m.Success) { return $m.Groups[1].Value }
    return ''
}

function Select-DoneSectionName {
    <#
        Pure: the one section among -Names whose code -- the text before its first '.', as
        Get-AsanaStageMap reads a board -- is -Code, compared without regard to case. '' when none is, or
        when more than one distinct name is (a task on two boards that disagree), because the ask must not
        guess which column the requester is looking at.
    #>
    param(
        [AllowEmptyCollection()][string[]]$Names = @(),
        [AllowEmptyString()][string]$Code = ''
    )
    if (-not $Code) { return '' }
    $hits = @(@($Names) | Where-Object { (Get-SectionCode -Name ([string]$_)) -ieq $Code } | ForEach-Object { ([string]$_).Trim() } | Select-Object -Unique)
    if ($hits.Count -eq 1) { return $hits[0] }
    return ''
}

function Resolve-DoneSectionName {
    <#
        The board's own name for the column a reviewed task moves to (#3017): the task's board
        memberships, then the sections of each of those boards, and the one whose code is -Code.
        Returns Name ('' when not found) and Why, a log phrase that never carries a section's or task's
        text. Every read failure is an answer, never a throw: the message goes out either way, and the ask
        then names no section. -Get is the read, injectable so the suite can drive it without a network.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Gid,
        [AllowEmptyString()][string]$Code = '',
        [string]$Pat = '',
        [scriptblock]$Get = $null
    )
    if (-not $Code) { return [pscustomobject]@{ Name = ''; Why = 'the repo states no Completed stage in Get-AsanaStageMap' } }
    if ($Gid -notmatch '\A[0-9]+\z') { return [pscustomobject]@{ Name = ''; Why = 'the task GID is not numeric' } }
    # No closure: invoked from here, the block sees $Pat through this function's scope, and it calls
    # whatever Invoke-RestMethod this script's scope resolves, which is how the suite stubs it.
    if (-not $Get) { $Get = { param($Uri) Invoke-RestMethod -Method GET -Uri $Uri -Headers @{ Authorization = "Bearer $Pat" } } }
    try {
        $task = & $Get "$script:AsanaApiBase/tasks/$($Gid)?opt_fields=memberships.project.gid"
    } catch { return [pscustomobject]@{ Name = ''; Why = 'the task could not be read' } }
    $projects = @(@($task.data.memberships) | ForEach-Object { [string]$_.project.gid } | Where-Object { $_ -match '\A[0-9]+\z' } | Select-Object -Unique)
    if ($projects.Count -eq 0) { return [pscustomobject]@{ Name = ''; Why = 'the task is on no board' } }
    $names = @()
    foreach ($p in $projects) {
        try {
            $sections = & $Get "$script:AsanaApiBase/projects/$p/sections?opt_fields=name"
        } catch { return [pscustomobject]@{ Name = ''; Why = "the sections of board $p could not be read" } }
        $names += @(@($sections.data) | ForEach-Object { [string]$_.name })
    }
    $name = Select-DoneSectionName -Names $names -Code $Code
    if ($name) { return [pscustomobject]@{ Name = $name; Why = "found by code $Code" } }
    return [pscustomobject]@{ Name = ''; Why = "no single section with code $Code on the task's board" }
}

function Select-ReviewMoveSection {
    <#
        Pure: the section a completed close moves its task into (#3248), or none, and why. -Memberships are
        the task's board memberships (Project, SectionName); -Sections the sections of its board (Gid,
        Name). The move is made only where every step answers one way:

          - the task is on exactly ONE board: on several, which card the requester looks at is a guess;
          - the repo states an InReview code, and exactly one section of that board carries it;
          - the card is NOT in the Completed section: a requester who ticked it off early is never pulled
            backwards (Maikel, October 21, 2026). THAT GUARD FAILS CLOSED (code review): a repo that
            states no Completed code, or a card in a section without a code, cannot be shown not to be
            done, so it is not moved;
          - the card is not in the InReview section already, which would be a move to where it is.

        SectionGid is '' wherever the move is skipped, and Why is a log phrase that never carries a
        section's or a task's text.
    #>
    param(
        [AllowEmptyCollection()][object[]]$Memberships = @(),
        [AllowEmptyCollection()][object[]]$Sections = @(),
        [AllowEmptyString()][string]$InReviewCode = '',
        [AllowEmptyString()][string]$CompletedCode = ''
    )
    $skip = { param($why) [pscustomobject]@{ SectionGid = ''; Why = $why } }
    if (-not $InReviewCode) { return (& $skip 'the repo states no InReview stage in Get-AsanaStageMap') }
    if (-not $CompletedCode) { return (& $skip 'the repo states no Completed stage in Get-AsanaStageMap, so a done card cannot be told apart') }
    $boards = @(@($Memberships) | ForEach-Object { [string]$_.Project } | Where-Object { $_ } | Select-Object -Unique)
    if ($boards.Count -ne 1) { return (& $skip "the task is on $($boards.Count) boards, not one") }
    $current = Get-SectionCode -Name ([string](@($Memberships)[0].SectionName))
    if (-not $current) { return (& $skip 'the card sits in a section without a code, so it cannot be shown not to be done') }
    if ($current -ieq $CompletedCode) { return (& $skip "the card is already in the Completed section (code $CompletedCode), and a move never pulls it backwards") }
    if ($current -ieq $InReviewCode) { return (& $skip "the card is already in the InReview section (code $InReviewCode)") }
    $hits = @(@($Sections) | Where-Object { (Get-SectionCode -Name ([string]$_.Name)) -ieq $InReviewCode -and ([string]$_.Gid) -match '\A[0-9]+\z' })
    if ($hits.Count -ne 1) { return (& $skip "no single section with code $InReviewCode on the task's board") }
    return [pscustomobject]@{ SectionGid = [string]$hits[0].Gid; Why = "found by code $InReviewCode" }
}

function Get-RepoProjectGid {
    <#
        Pure: the Asana project the repo's Get-AsanaProjectGid names -- its own board -- read from the TEXT
        of scripts/repo-config.ps1 as Get-RepoStageCode reads the stage map, or '' where the file names
        none (#4282). Only a numeric GID of six digits or more is read, and a comment does not count.

        A FUNCTION THAT RETURNS A VARIABLE IS FOLLOWED (#4831): where the body holds no literal but
        returns $script:<Name> or $<Name>, that variable's literal assignment elsewhere in the same file
        is read instead. Two assignments naming different GIDs read as none, so the move is skipped
        rather than made on a guessed board.
    #>
    param([AllowEmptyString()][string]$ConfigText = '')
    $start = [regex]::Match([string]$ConfigText, '(?im)^\s*function\s+Get-AsanaProjectGid\b')
    if (-not $start.Success) { return '' }
    $body = $ConfigText.Substring($start.Index + $start.Length)
    $next = [regex]::Match($body, '(?im)^\s*function\s+')
    if ($next.Success) { $body = $body.Substring(0, $next.Index) }
    $body = [regex]::Replace($body, '(?s)<#.*?#>', '')
    $body = [regex]::Replace($body, '(?m)#.*$', '')
    $m = [regex]::Match($body, '(?<![\w.-])[''"]?([0-9]{6,})[''"]?(?![\w.-])')
    if ($m.Success) { return $m.Groups[1].Value }
    $ref = [regex]::Match($body, '(?im)^\s*(?:return\s+)?\$(?:script:)?([A-Za-z_]\w*)\s*;?\s*$')
    if (-not $ref.Success) { return '' }
    $file = [regex]::Replace($ConfigText, '(?s)<#.*?#>', '')
    $file = [regex]::Replace($file, '(?m)#.*$', '')
    $name = [regex]::Escape($ref.Groups[1].Value)
    $values = @([regex]::Matches($file, "(?im)^\s*\`$(?:script:)?$name\s*=\s*['`"]?([0-9]{6,})['`"]?\s*;?\s*$") |
        ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique)
    if ($values.Count -eq 1) { return $values[0] }
    return ''
}

function Get-RepoAsanaUserMap {
    <#
        Pure: the GitHub login -> Asana user GID map the repo's optional Get-AsanaUserMap names, read from
        the TEXT of scripts/repo-config.ps1 as Get-RepoProjectGid reads the board, never run (#3017, #4664).
        Only a quoted login followed by '=' and a numeric GID of six digits or more is read, inside that one
        function and outside its comments; anything else in it, and everything outside it, is ignored. The
        map is empty where the file has no such function. Lookups are case-insensitive, as a login is.
    #>
    param([AllowEmptyString()][string]$ConfigText = '')
    $map = @{}
    $start = [regex]::Match([string]$ConfigText, '(?im)^\s*function\s+Get-AsanaUserMap\b')
    if (-not $start.Success) { return $map }
    $body = $ConfigText.Substring($start.Index + $start.Length)
    $next = [regex]::Match($body, '(?im)^\s*function\s+')
    if ($next.Success) { $body = $body.Substring(0, $next.Index) }
    $body = [regex]::Replace($body, '(?s)<#.*?#>', '')
    $body = [regex]::Replace($body, '(?m)#.*$', '')
    foreach ($m in [regex]::Matches($body, '(?<![\w.-])[''"]([A-Za-z0-9][A-Za-z0-9-]*)[''"]\s*=\s*[''"]?([0-9]{6,})[''"]?(?![\w.-])')) {
        $map[$m.Groups[1].Value] = $m.Groups[2].Value
    }
    return $map
}

function Get-RepoGoliveBlockApp {
    <#
        Pure (#5492): the slug of the one GitHub App whose go-live block the store trusts, from the TEXT of
        scripts/repo-config.ps1, never run (#3017), or '' for none. STRICT, because the answer widens who
        is trusted: exactly one Get-GoliveBlockApp, whose whole body is one quoted slug, with or without
        'return'. Anything else -- a variable, a list, a second definition, 'name[bot]' -- names no App.
    #>
    param([AllowEmptyString()][string]$ConfigText = '')
    $text = [regex]::Replace([string]$ConfigText, '(?s)<#.*?#>', '')
    $text = [regex]::Replace($text, '(?m)#.*$', '')
    $starts = [regex]::Matches($text, '(?im)^\s*function\s+Get-GoliveBlockApp\b')
    if ($starts.Count -ne 1) { return '' }
    $body = $text.Substring($starts[0].Index + $starts[0].Length)
    $m = [regex]::Match($body, '\A\s*\{\s*(?:return\s+)?([''"])([A-Za-z0-9](?:-?[A-Za-z0-9])*)\1\s*;?\s*\}')
    if ($m.Success) { return $m.Groups[2].Value }
    return ''
}

function Read-AsanaTaskBoard {
    <#
        The task's board as both card writes judge it (#3248, #3562): its memberships (Project,
        SectionName), whether it is Completed, and -- where it is on exactly one board -- that board's
        sections (Gid, Name). Ok is $false, with Why, wherever a read failed; it never throws. -Get is the
        read, injectable as in Resolve-DoneSectionName.

        ON SEVERAL BOARDS, THE REPO'S OWN ONE DECIDES (#4282): where -HomeProject (Get-AsanaProjectGid) is
        among the task's boards, only that membership is kept, so a task a colleague also keeps on their
        team's board still moves on the repo's. Where it is not among them, every membership stays and the
        judge skips the move as before: which card the requester looks at is then a guess.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Gid,
        [string]$Pat = '',
        [scriptblock]$Get = $null,
        [AllowEmptyString()][string]$HomeProject = ''
    )
    $fail = { param($why) [pscustomobject]@{ Ok = $false; Why = $why; Memberships = @(); Sections = @(); Completed = $false } }
    if ($Gid -notmatch '\A[0-9]+\z') { return (& $fail 'the task GID is not numeric') }
    if (-not $Get) { $Get = { param($Uri) Invoke-RestMethod -Method GET -Uri $Uri -Headers @{ Authorization = "Bearer $Pat" } } }
    try {
        $task = & $Get "$script:AsanaApiBase/tasks/$($Gid)?opt_fields=completed,memberships.project.gid,memberships.section.name"
    } catch { return (& $fail 'the task could not be read') }
    $memberships = @(@($task.data.memberships) | Where-Object { ([string]$_.project.gid) -match '\A[0-9]+\z' } |
        ForEach-Object { [pscustomobject]@{ Project = [string]$_.project.gid; SectionName = [string]$_.section.name } })
    $boards = @($memberships | ForEach-Object { $_.Project } | Select-Object -Unique)
    if ($boards.Count -gt 1 -and $HomeProject -and $boards -contains $HomeProject) {
        $memberships = @($memberships | Where-Object { $_.Project -eq $HomeProject })
        $boards = @($HomeProject)
    }
    $sections = @()
    if ($boards.Count -eq 1) {
        try {
            $read = & $Get "$script:AsanaApiBase/projects/$($boards[0])/sections?opt_fields=name"
        } catch { return (& $fail "the sections of board $($boards[0]) could not be read") }
        $sections = @(@($read.data) | ForEach-Object { [pscustomobject]@{ Gid = [string]$_.gid; Name = [string]$_.name } })
    }
    return [pscustomobject]@{ Ok = $true; Why = ''; Memberships = $memberships; Sections = $sections; Completed = ($task.data.completed -eq $true) }
}

function Resolve-ReviewMoveSection {
    <#
        The section a completed close moves its task into (#3248): the task's board memberships with the
        section it sits in, then that board's sections (Read-AsanaTaskBoard), judged by
        Select-ReviewMoveSection. Every read failure is a skipped move, never a throw: the message has gone
        out already, and a card left where it was is the cost a person repairs by dragging it. -Get is the
        read, injectable as in Resolve-DoneSectionName.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Gid,
        [AllowEmptyString()][string]$InReviewCode = '',
        [AllowEmptyString()][string]$CompletedCode = '',
        [string]$Pat = '',
        [scriptblock]$Get = $null,
        [AllowEmptyString()][string]$HomeProject = ''
    )
    if (-not $InReviewCode) { return (Select-ReviewMoveSection -InReviewCode '') }
    $board = Read-AsanaTaskBoard -Gid $Gid -Pat $Pat -Get $Get -HomeProject $HomeProject
    if (-not $board.Ok) { return [pscustomobject]@{ SectionGid = ''; Why = $board.Why } }
    return (Select-ReviewMoveSection -Memberships $board.Memberships -Sections $board.Sections -InReviewCode $InReviewCode -CompletedCode $CompletedCode)
}

function Select-ReopenCardWrites {
    <#
        Pure: what a reopen does to its card (#3562) -- the section it moves into (SectionGid, or '' with
        MoveWhy), and whether it is marked incomplete (Untick, with UntickWhy). The two are judged apart, so
        a move that cannot be made never costs the untick:

          - the move needs an InDevelopment code in the repo's stage map, the task on exactly ONE board,
            and exactly one section of that board with that code; a card already there is not moved.
            It DOES come out of Completed, unlike the review move: a reopened task is in development
            again, whatever its card says;
          - the untick is made where the task is completed, and only ever sets completed to false.

        The Why phrases never carry a section's or a task's text.
    #>
    param(
        [AllowEmptyCollection()][object[]]$Memberships = @(),
        [AllowEmptyCollection()][object[]]$Sections = @(),
        [AllowEmptyString()][string]$InDevelopmentCode = '',
        [bool]$Completed = $false
    )
    $untickWhy = if ($Completed) { 'the task was completed' } else { 'it is not completed' }
    $result = { param($gid, $why) [pscustomobject]@{ SectionGid = $gid; MoveWhy = $why; Untick = $Completed; UntickWhy = $untickWhy } }
    if (-not $InDevelopmentCode) { return (& $result '' 'the repo states no InDevelopment stage in Get-AsanaStageMap') }
    $boards = @(@($Memberships) | ForEach-Object { [string]$_.Project } | Where-Object { $_ } | Select-Object -Unique)
    if ($boards.Count -ne 1) { return (& $result '' "the task is on $($boards.Count) boards, not one") }
    $current = Get-SectionCode -Name ([string](@($Memberships)[0].SectionName))
    if ($current -and $current -ieq $InDevelopmentCode) { return (& $result '' "the card is already in the InDevelopment section (code $InDevelopmentCode)") }
    $hits = @(@($Sections) | Where-Object { (Get-SectionCode -Name ([string]$_.Name)) -ieq $InDevelopmentCode -and ([string]$_.Gid) -match '\A[0-9]+\z' })
    if ($hits.Count -ne 1) { return (& $result '' "no single section with code $InDevelopmentCode on the task's board") }
    return (& $result ([string]$hits[0].Gid) "found by code $InDevelopmentCode")
}

function Resolve-ReopenCardWrites {
    <#
        What a reopen does to its card (#3562): the task's board and completed state (Read-AsanaTaskBoard),
        judged by Select-ReopenCardWrites. The board is read even without an InDevelopment code, because the
        untick needs the completed state. A failed read skips both writes, never throws: the message has
        gone out already. -Get as in Resolve-DoneSectionName.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Gid,
        [AllowEmptyString()][string]$InDevelopmentCode = '',
        [string]$Pat = '',
        [scriptblock]$Get = $null,
        [AllowEmptyString()][string]$HomeProject = ''
    )
    $board = Read-AsanaTaskBoard -Gid $Gid -Pat $Pat -Get $Get -HomeProject $HomeProject
    if (-not $board.Ok) { return [pscustomobject]@{ SectionGid = ''; MoveWhy = $board.Why; Untick = $false; UntickWhy = $board.Why } }
    return (Select-ReopenCardWrites -Memberships $board.Memberships -Sections $board.Sections -InDevelopmentCode $InDevelopmentCode -Completed $board.Completed)
}

function New-AsanaUncompleteRequest {
    <#
        Pure: the PUT that marks a task incomplete (#3562) -- the third write this script can build. It
        takes no value: completed is always false, so nothing in this file can tick a task off. A
        non-numeric GID is refused before it can reach a URL.
    #>
    param([Parameter(Mandatory = $true)][string]$Gid)
    if ($Gid -notmatch '\A[0-9]+\z') { throw "Refusing to build a request for a non-numeric task GID: '$Gid'." }
    [pscustomobject]@{
        Method = 'PUT'
        Uri    = "$script:AsanaApiBase/tasks/$Gid"
        Body   = (ConvertTo-Json @{ data = @{ completed = $false } } -Compress -Depth 5)
    }
}

function Invoke-AsanaWrite {
    <#
        Send one request a pure builder made -- the ONLY HTTP write site in this file -- and answer Ok and
        Status ('HTTP <code>', or 'HTTP status unknown'). It never throws: whether a refusal ends the run is
        the caller's call, and only the message's does. UTF-8 BYTES, not the string: Windows PowerShell 5.1
        encodes a string body as ISO-8859-1, which would turn the header's em dash into '?'. pwsh sends
        UTF-8 either way.
    #>
    param(
        [Parameter(Mandatory = $true)]$Request,
        [Parameter(Mandatory = $true)][string]$Pat
    )
    $headers = @{ Authorization = "Bearer $Pat"; 'Content-Type' = 'application/json; charset=utf-8' }
    try {
        Invoke-RestMethod -Method $Request.Method -Uri $Request.Uri -Headers $headers `
            -Body ([System.Text.Encoding]::UTF8.GetBytes([string]$Request.Body)) | Out-Null
        return [pscustomobject]@{ Ok = $true; Status = '' }
    } catch {
        $status = $null
        if ($_.Exception.PSObject.Properties['Response'] -and $_.Exception.Response) { $status = [int]$_.Exception.Response.StatusCode }
        return [pscustomobject]@{ Ok = $false; Status = "HTTP $(if ($status) { $status } else { 'status unknown' })" }
    }
}

function Read-RepoConfigText {
    <#
        The TEXT of the repo's seam file, or '' where there is none -- -RepoConfigPath, else
        scripts/repo-config.ps1 under the working directory (#4351). Read, never run (#3017).
    #>
    $configPath = if ($RepoConfigPath) { $RepoConfigPath } else { Join-Path (Get-Location).ProviderPath 'scripts/repo-config.ps1' }
    if (-not (Test-Path -LiteralPath $configPath -PathType Leaf)) { return '' }
    return [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $configPath).ProviderPath)
}

function Get-RepoVisibilityApiArgs {
    <# Pure: the gh arguments that read whether the issue's repo is private (#4665), 'true' or 'false'. #>
    param([Parameter(Mandatory = $true)][string]$IssueRef)
    if ($IssueRef -notmatch '\A([^\s#/]+)/([^\s#/]+)#([0-9]+)\z') { throw "IssueRef '$IssueRef' is not 'owner/repo#<n>'." }
    return @('api', "repos/$($Matches[1])/$($Matches[2])", '--jq', '.private')
}

function Read-RepoIsPrivate {
    <# $true or $false from gh, or $null when the read failed or answered anything else. #>
    param([Parameter(Mandatory = $true)][string]$IssueRef)
    $run = Invoke-GhCapture -GhArgs (Get-RepoVisibilityApiArgs -IssueRef $IssueRef)
    if ($run.ExitCode -ne 0) { return $null }
    switch ((@($run.Out) -join '').Trim().ToLowerInvariant()) { 'true' { return $true } 'false' { return $false } default { return $null } }
}

function Select-PublicRepoTaskVerdict {
    <#
        Pure (#4665): may this run write to the marker's task at all? The trust model above accepts that
        whoever edits the issue body chooses the task -- in a PRIVATE repo, where that is somebody the repo
        already trusts. In a PUBLIC repo anybody can open an issue, put a marker in its body and close or
        reopen it, so every write would go wherever a stranger points it, under the token owner's name. So
        there, and only there, the task must sit on the repo's own board (Get-AsanaProjectGid). A private
        repo keeps the old model unchanged, cross-board links included. AN UNKNOWN VISIBILITY IS TREATED AS
        PUBLIC: the cost is a skipped message on a private repo whose task is on another board, against a
        stranger's writes on a public one.

        -IsPrivate is $true, $false or $null (unread); -Boards the task's project GIDs, or $null where the
        task could not be read. Returns @{ Allow; Why }.
    #>
    param(
        [AllowNull()]$IsPrivate,
        [AllowEmptyString()][string]$HomeProject = '',
        [AllowNull()][string[]]$Boards
    )
    if ($IsPrivate -eq $true) { return @{ Allow = $true; Why = 'the repo is private' } }
    $repo = if ($null -eq $IsPrivate) { 'the repo''s visibility could not be read, so it is treated as public' } else { 'the repo is public' }
    if (-not $HomeProject) { return @{ Allow = $false; Why = "$repo and scripts/repo-config.ps1 names no Get-AsanaProjectGid board to hold the task to" } }
    if ($null -eq $Boards) { return @{ Allow = $false; Why = "$repo and the task's boards could not be read" } }
    if (@($Boards) -contains $HomeProject) { return @{ Allow = $true; Why = "$repo and the task is on its own board" } }
    return @{ Allow = $false; Why = "$repo and the task is not on its own board $HomeProject" }
}

function Get-IssueUrlFromRef {
    <# Pure: the issue's web URL out of 'owner/repo#<n>' (#5093), the one the link line and the created comment carry. #>
    param([Parameter(Mandatory = $true)][string]$IssueRef)
    if ($IssueRef -notmatch '\A([^\s#/]+)/([^\s#/]+)#([0-9]+)\z') { throw "IssueRef '$IssueRef' is not 'owner/repo#<n>'." }
    return "https://github.com/$($Matches[1])/$($Matches[2])/issues/$($Matches[3])"
}

function Test-IssueUrlPresent {
    <#
        Pure (#5093): does -Text carry this issue's URL? The number must END there: o/r/issues/1 is not
        found in o/r/issues/12, so a neighbouring issue never reads as already written.
    #>
    param(
        [AllowEmptyString()][string]$Text = '',
        [Parameter(Mandatory = $true)][string]$IssueUrl
    )
    return [regex]::IsMatch([string]$Text, ([regex]::Escape($IssueUrl) + '(?![0-9])'))
}

function Add-TrackedLineToNotes {
    <#
        Pure (#5093): the task description with the issue link line on top, report-issue's write 1: insert
        '<strong>Tracked on GitHub:</strong> <a href="<url>"><url></a>' and two newlines directly after
        <body>, everything else unchanged. IDEMPOTENT: where the first line of the description already
        carries this issue's URL, nothing changes (Changed $false). Answers Changed, Html (the whole new
        html_notes) and Why. A non-empty description with no <body> is not html_notes this function
        can place a line in, so it is left alone and the Why says so.
    #>
    param(
        [AllowEmptyString()][string]$NotesHtml = '',
        [Parameter(Mandatory = $true)][string]$IssueUrl
    )
    $url = ConvertTo-AsanaXmlText -Text $IssueUrl
    $line = "<strong>Tracked on GitHub:</strong> <a href=`"$url`">$url</a>"
    $notes = [string]$NotesHtml
    $open = [regex]::Match($notes, '\A\s*<body[^>]*>')
    if (-not $open.Success) {
        if ($notes.Trim()) { return [pscustomobject]@{ Changed = $false; Html = ''; Why = 'the description carries no <body>, so the line cannot be placed' } }
        return [pscustomobject]@{ Changed = $true; Html = "<body>$line</body>"; Why = 'the description was empty' }
    }
    $rest = $notes.Substring($open.Index + $open.Length)
    $first = @($rest -split "\r?\n", 2)[0]
    if (Test-IssueUrlPresent -Text $first -IssueUrl $IssueUrl) {
        return [pscustomobject]@{ Changed = $false; Html = $notes; Why = 'the first line already carries the issue link' }
    }
    $gap = if ($rest.TrimStart().StartsWith('</body>')) { '' } else { "`n`n" }
    return [pscustomobject]@{ Changed = $true; Html = ($notes.Substring(0, $open.Index + $open.Length) + $line + $gap + $rest); Why = 'the line was inserted' }
}

function New-AsanaNotesRequest {
    <#
        Pure (#5093): the PUT that writes a task's description through html_notes -- the fourth write this
        script can build, and only ever the link line's. Always html_notes, never notes: a rewrite through
        notes flattens whatever formatting the task's author used. A non-numeric GID is refused.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Gid,
        [Parameter(Mandatory = $true)][string]$Html
    )
    if ($Gid -notmatch '\A[0-9]+\z') { throw "Refusing to build a request for a non-numeric task GID: '$Gid'." }
    [pscustomobject]@{
        Method = 'PUT'
        Uri    = "$script:AsanaApiBase/tasks/$Gid"
        Body   = (ConvertTo-Json @{ data = @{ html_notes = $Html } } -Compress -Depth 5)
    }
}

function Read-AsanaTaskNotes {
    <# The task's html_notes (#5093): Ok, Html. Never throws; -Get is injectable as in Read-AsanaTaskBoard. #>
    param(
        [Parameter(Mandatory = $true)][string]$Gid,
        [string]$Pat = '',
        [scriptblock]$Get = $null
    )
    if ($Gid -notmatch '\A[0-9]+\z') { return [pscustomobject]@{ Ok = $false; Html = '' } }
    if (-not $Get) { $Get = { param($Uri) Invoke-RestMethod -Method GET -Uri $Uri -Headers @{ Authorization = "Bearer $Pat" } } }
    try {
        $task = & $Get "$script:AsanaApiBase/tasks/$($Gid)?opt_fields=html_notes"
    } catch { return [pscustomobject]@{ Ok = $false; Html = '' } }
    if ($null -eq $task -or $null -eq $task.data) { return [pscustomobject]@{ Ok = $false; Html = '' } }
    return [pscustomobject]@{ Ok = $true; Html = [string]$task.data.html_notes }
}

function Read-AsanaTaskComments {
    <#
        The task's COMMENTS (#5093): Ok, Comments (the html_text and the text of each, one string apiece).
        Every page is read -- a task a team has worked on holds more than one -- and only the stories
        whose resource_subtype is comment_added count, so a system story never reads as a comment. A next
        page is followed only where its URI is on Asana's own API (the PAT goes nowhere else); anything
        else, a failed read, or a runaway page count is Ok $false: an unread task is never judged to hold
        no comment, because that would post a second one. Never throws; -Get is injectable.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Gid,
        [string]$Pat = '',
        [scriptblock]$Get = $null
    )
    $fail = [pscustomobject]@{ Ok = $false; Comments = @() }
    if ($Gid -notmatch '\A[0-9]+\z') { return $fail }
    if (-not $Get) { $Get = { param($Uri) Invoke-RestMethod -Method GET -Uri $Uri -Headers @{ Authorization = "Bearer $Pat" } } }
    $uri = "$script:AsanaApiBase/tasks/$($Gid)/stories?opt_fields=resource_subtype,html_text,text&limit=100"
    $found = @()
    $pages = 0
    while ($uri) {
        $pages++
        if ($pages -gt 100) { return $fail }
        try { $page = & $Get $uri } catch { return $fail }
        if ($null -eq $page) { return $fail }
        foreach ($story in @($page.data)) {
            if ([string]$story.resource_subtype -eq 'comment_added') { $found += ("$($story.html_text) $($story.text)") }
        }
        $next = [string]$page.next_page.uri
        if (-not $next) { break }
        if (-not $next.StartsWith("$script:AsanaApiBase/")) { return $fail }
        $uri = $next
    }
    return [pscustomobject]@{ Ok = $true; Comments = $found }
}

function Test-CreatedCommentPresent {
    <#
        Pure (#5093): does one of these comments already say 'created:' for this issue? -- the fixed form
        report-issue posts, found by the issue's URL (the form before #5379, which linked the issue) OR
        its plain-text ref 'owner/repo#<n>' (the form since #5379, which carries no link), together with
        'created:', wherever either was written (a session by hand, or an earlier run of this workflow).
        -IssueRef is optional only so a caller that has just the URL still compiles; the workflow passes it.
    #>
    param(
        [AllowEmptyCollection()][string[]]$Comments = @(),
        [Parameter(Mandatory = $true)][string]$IssueUrl,
        [string]$IssueRef = ''
    )
    if (-not $IssueRef -and $IssueUrl -match '\Ahttps://github\.com/([^/]+/[^/]+)/issues/([0-9]+)\z') { $IssueRef = "$($Matches[1])#$($Matches[2])" }
    $refPattern = if ($IssueRef) { '(?<![\w/.-])' + [regex]::Escape($IssueRef) + '(?![0-9])' } else { $null }
    foreach ($c in @($Comments)) {
        if (-not ([string]$c).Contains('created:')) { continue }
        if (Test-IssueUrlPresent -Text $c -IssueUrl $IssueUrl) { return $true }
        if ($refPattern -and [regex]::IsMatch([string]$c, $refPattern)) { return $true }
    }
    return $false
}

function New-LinkedCommentHtml {
    <#
        Pure (#5093): report-issue's fixed 'created:' comment as Asana html_text, word for word -- the
        header with NO assignee (the form is fixed and carries none, #2656), two newlines, then 'GitHub
        issue <ref> is <strong>created:</strong> this Asana task is now in progress.' The ref is PLAIN
        TEXT, no link (#5379: the colleagues on the Asana board cannot open github.com, so it 404s);
        Get-AsanaIssueFormBody (asana-task-lib.ps1) composes the same shape and must stay word for word.
        ('in progress', not 'in development': the same form goes on a research ticket, #3006).
        -Waiting gives the waiting form, '... is <strong>created:</strong> this Asana task waits on more
        information.' (#5275): an issue filed already parked on its requester (the stage map's NeedsInfo
        label) keeps its card in NeedsInfo, so 'now in progress' would be false there. Both forms carry
        the issue's ref and 'created:', so Test-CreatedCommentPresent finds either, and finds the
        pre-#5379 form (a link on the ref) too.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [switch]$Waiting
    )
    $esc = { param($s) ConvertTo-AsanaXmlText -Text $s }
    $tail = if ($Waiting) { 'this Asana task waits on more information.' } else { 'this Asana task is now in progress.' }
    return "<body>$(& $esc (Get-ClosedMessageHeader))`n`nGitHub issue ($(& $esc $IssueRef)) is <strong>created:</strong> $tail</body>"
}

function Select-LinkedPlacement {
    <#
        Pure (#5093): whether the card of an issue that just gained its task moves into Filed. Only a task
        on the repo's OWN board is placed (-HomeProject, Get-AsanaProjectGid): a task that lives elsewhere
        is left where it is, because adding it to another board's section would put it there (#4282). On
        that board it is Select-OpenSectionMove's rule, the daily sweep's own (#4056): only out of an
        EARLIER section, never a completed task, never backwards, never a NeedsInfo card the issue's label
        holds. SectionGid is '' wherever it is skipped, and Why never carries a section's or a task's text.
    #>
    param(
        [AllowEmptyCollection()][object[]]$Memberships = @(),
        [AllowEmptyCollection()][object[]]$Sections = @(),
        [Parameter(Mandatory = $true)][hashtable]$StageCodes,
        [bool]$Completed = $false,
        [AllowEmptyCollection()][string[]]$Labels = @(),
        [AllowEmptyCollection()][string[]]$NeedsInfoLabels = @(),
        [AllowEmptyString()][string]$HomeProject = ''
    )
    $skip = { param($why) [pscustomobject]@{ SectionGid = ''; Why = $why } }
    if (-not $HomeProject) { return (& $skip 'scripts/repo-config.ps1 names no Get-AsanaProjectGid board to place the card on') }
    $here = @(@($Memberships) | Where-Object { [string]$_.Project -eq $HomeProject })
    if ($here.Count -eq 0) { return (& $skip 'the task is not on the repo''s own board') }
    return (Select-OpenSectionMove -Memberships $here -Sections $Sections -StageCodes $StageCodes -Completed $Completed -Labels $Labels -NeedsInfoLabels $NeedsInfoLabels)
}

function Invoke-LinkedWrites {
    <#
        The three writes report-issue's step 2 makes on a task, made by the workflow for an OPEN issue that
        gained its marker (#5093) -- so a filing route that skipped step 2 (a plain gh issue create with
        the marker in its body) is caught: the requester's first sign of work was the closed message.
        IDEMPOTENT, so the normal route, whose session makes them BEFORE step 3 adds the marker, finds
        them done and writes nothing. In this order, as report-issue does: (1) the link line on top of the
        description, (2) the card into Filed, (3) the 'created:' comment -- its waiting form where the
        issue carries a NeedsInfo label, whose card the placement leaves in NeedsInfo (#5275). A refused
        write fails the run; a read that failed skips what it would have judged and fails the run at the
        end, so a transient outage is red and re-runnable rather than silently missing. Prints nothing
        another person wrote.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Gid,
        [Parameter(Mandatory = $true)][string]$IssueRef,
        [AllowEmptyCollection()][string[]]$Labels = @()
    )
    $issueUrl = Get-IssueUrlFromRef -IssueRef $IssueRef
    $unread = @()

    # 1. THE LINK LINE, through html_notes.
    $notes = Read-AsanaTaskNotes -Gid $Gid -Pat $AsanaPat
    if (-not $notes.Ok) {
        Write-Host "The description of Asana task $Gid could not be read, so the link line was not written."
        $unread += 'the description'
    } else {
        $edit = Add-TrackedLineToNotes -NotesHtml $notes.Html -IssueUrl $issueUrl
        if (-not $edit.Changed) {
            Write-Host "$IssueRef -- link line on Asana task ${Gid}: nothing written ($($edit.Why))."
        } else {
            $linkReq = New-AsanaNotesRequest -Gid $Gid -Html $edit.Html
            $sent = Invoke-AsanaWrite -Request $linkReq -Pat $AsanaPat
            if (-not $sent.Ok) { throw "Asana refused the link line for task $Gid ($($sent.Status))." }
            Write-Host "$IssueRef -- the link line was written on top of Asana task ${Gid}."
        }
    }

    # 2. THE PLACEMENT, only on the repo's own board and only forward into Filed.
    $config = Read-RepoConfigText
    $codes = @{}
    foreach ($stage in $script:StageOrder) { $codes[$stage] = Get-RepoStageCode -ConfigText $config -Stage $stage }
    $homeBoard = Get-RepoProjectGid -ConfigText $config
    $needsInfo = @(@((Get-RepoStageLabel -ConfigText $config), $script:NeedsInfoLabelDefault) | Where-Object { $_ } | Select-Object -Unique)
    # Filed already parked on its requester (#5275): the card stays in NeedsInfo, and the comment says it waits.
    $waiting = @(@($Labels) | Where-Object { $needsInfo -contains $_ }).Count -gt 0
    $board = Read-AsanaTaskBoard -Gid $Gid -Pat $AsanaPat -HomeProject $homeBoard
    if (-not $board.Ok) {
        Write-Host "The card was NOT moved: $($board.Why)."
    } else {
        $target = Select-LinkedPlacement -Memberships $board.Memberships -Sections $board.Sections -StageCodes $codes `
            -Completed $board.Completed -Labels $Labels -NeedsInfoLabels $needsInfo -HomeProject $homeBoard
        if (-not $target.SectionGid) {
            Write-Host "The card was NOT moved: $($target.Why)."
        } else {
            $placeReq = New-AsanaMoveRequest -Gid $Gid -SectionGid $target.SectionGid
            $placed = Invoke-AsanaWrite -Request $placeReq -Pat $AsanaPat
            if (-not $placed.Ok) { throw "Asana refused the move of task $Gid into Filed ($($placed.Status))." }
            Write-Host "The card was moved to the Filed section ($($target.Why))."
        }
    }

    # 3. THE 'created:' COMMENT, unless this issue already has one on the task.
    $comments = Read-AsanaTaskComments -Gid $Gid -Pat $AsanaPat
    if (-not $comments.Ok) {
        Write-Host "The comments of Asana task $Gid could not be read, so the created comment was not posted."
        $unread += 'the comments'
    } elseif (Test-CreatedCommentPresent -Comments $comments.Comments -IssueUrl $issueUrl -IssueRef $IssueRef) {
        Write-Host "$IssueRef -- the created comment is already on Asana task ${Gid}: nothing posted."
    } else {
        $noteReq = New-AsanaCommentRequest -Gid $Gid -Html (New-LinkedCommentHtml -IssueRef $IssueRef -Waiting:$waiting)
        $posted = Invoke-AsanaWrite -Request $noteReq -Pat $AsanaPat
        if (-not $posted.Ok) { throw "Asana refused the created comment for task $Gid ($($posted.Status))." }
        Write-Host "$IssueRef -- the created comment was posted on Asana task ${Gid}."
    }
    if ($unread.Count -gt 0) { throw "Asana task $Gid could not be fully read ($($unread -join ' and ')), so the writes that depend on it were skipped; re-run the workflow." }
}

function Get-MergedCloseIssueNumber {
    <#
        Pure (#5122): the issue a merged pull request leaves for this run to close -- the number in its head
        branch '<prefix>/<n>-' (closed-message-sessioncheck's FINDING 5 reads the same number), but only
        where the body declares '<!-- resolves: none -->'. A pull request that closes its issue itself
        ('Closes #n') leaves nothing, and neither does a branch that names no issue. 0 means nothing.
    #>
    param(
        [AllowEmptyString()][string]$HeadRef = '',
        [AllowEmptyString()][string]$PullBody = ''
    )
    if ([string]$PullBody -notmatch '<!--\s*resolves:\s*none\s*-->') { return 0 }
    if ([string]$HeadRef -match '\A[^/\s]+/(\d{1,9})-') { return [int]$Matches[1] }
    return 0
}

function Select-TrustedIssueComments {
    <#
        The one trust judgement (#5126) the merged run and the completed close share: asks the repo
        permission of every block author whose association is not trusted (#2907: a private org member
        reads as CONTRIBUTOR to this token), logs a permission that could not be read, and returns
        Select-TrustedCommentBodies' result for the comments in hand. Both callers held their own copy of
        this until #5126, so a change to who counts as trusted could reach one and not the other.
    #>
    param([string]$IssueRef, [object[]]$Comments = @())
    $permissions = @{}
    foreach ($login in (Get-PermissionCheckLogins -Comments $Comments)) {
        $perm = Read-CollaboratorPermission -IssueRef $IssueRef -Login $login
        if ($perm.Ok) { $permissions[$login] = $perm.Permission } else {
            $permissions[$login] = $null
            Write-Host "The repo permission of '$login' could not be read: gh exited $($perm.ExitCode): $($perm.Error)"
        }
    }
    # THE ONE NAMED APP (#5492): the pull requests are read only when a block by that App is on the issue.
    $app = Get-RepoGoliveBlockApp -ConfigText (Read-RepoConfigText)
    $marker = Get-AsanaPasteBlockMarker
    $appPull = $null
    if ($app -and @($Comments | Where-Object { $null -ne $_ -and ([string]$_.Body).Contains($marker) -and (Test-NamedAppComment -Comment $_ -App $app) }).Count -gt 0) {
        $appPull = Read-PersonMergedPull -IssueRef $IssueRef
    }
    return (Select-TrustedCommentBodies -Comments $Comments -Permissions $permissions -App $app -AppPull $appPull)
}

function Get-RoundBlockVerdict {
    <#
        The one round judgement (#5126) on a set of TRUSTED comments: Get-AsanaPasteBlockVerdict, judged
        against the issue's last reopen. 'none' costs no reopen read; a reopen that could not be read is
        logged and answers 'unknown', so neither caller ever carries a block that might be stale (#2968).
    #>
    param([string]$IssueRef, [object[]]$Comments = @())
    $verdict = Get-AsanaPasteBlockVerdict -Comments $Comments -LastReopenedAt $null
    if ($verdict -eq 'none') { return 'none' }
    $reopen = Read-LastReopen -IssueRef $IssueRef
    if (-not $reopen.Ok) {
        Write-Host "When $IssueRef was last reopened could not be read: gh exited $($reopen.ExitCode): $($reopen.Error)"
        return 'unknown'
    }
    return (Get-AsanaPasteBlockVerdict -Comments $Comments -LastReopenedAt $reopen.LastReopenedAt)
}

function Select-MergedCloseVerdict {
    <#
        Pure (#5122): whether this run closes the issue a merged -NoResolves pull request was cut for, as
        Close and Why. It closes only an issue that is OPEN, links an Asana task, has no other OPEN pull
        request cut for it (that one still changes code, the session check's own exception), and carries
        a trusted go-live block for THIS round ('not-reopened' or 'fresh'). Anything else is left open
        and said: a missing block keeps the session check's [ERROR], which is where it gets written.
    #>
    param(
        [AllowEmptyString()][string]$State = '',
        [bool]$IsPull = $false,
        [bool]$HasTask = $false,
        [bool]$OtherOpenPull = $false,
        [AllowEmptyString()][string]$BlockVerdict = ''
    )
    $no = { param($why) [pscustomobject]@{ Close = $false; Why = $why } }
    if ($IsPull) { return (& $no 'that number is a pull request, not an issue') }
    if (([string]$State).ToLowerInvariant() -ne 'open') { return (& $no 'the issue is not open') }
    if (-not $HasTask) { return (& $no 'the issue links no single Asana task, so nothing waits on its close here') }
    if ($OtherOpenPull) { return (& $no 'another open pull request is cut for the issue and still changes code for it') }
    switch ($BlockVerdict) {
        'not-reopened' { return [pscustomobject]@{ Close = $true; Why = 'it carries its go-live block' } }
        'fresh'        { return [pscustomobject]@{ Close = $true; Why = 'it carries a go-live block for this round' } }
        'none'         { return (& $no 'it carries no go-live block from a trusted author; post one (the golive-block skill) and close it as completed') }
        'stale'        { return (& $no 'its only go-live block is from before its last reopen; post this round''s block and close it as completed') }
    }
    return (& $no 'its go-live block could not be judged; check it and close the issue by hand')
}

function Invoke-MergedClose {
    <#
        The 'merged' run (#5122): closes the issue a merged -NoResolves pull request was cut for, where
        Select-MergedCloseVerdict allows it, and points this run's issue variables at it so Invoke-Main
        carries on as its completed close. A close by the workflow's own token starts no other workflow
        run, so the closed message is posted HERE, once -- never twice. $true where the close was made.
        Every read that fails leaves the issue open and says why; it never closes on a guess.
    #>
    $n = Get-MergedCloseIssueNumber -HeadRef $HeadRef -PullBody $PullBody
    if ($n -le 0) { Write-Host 'The merged pull request closes its issue itself, or names none: nothing to close.'; return $false }
    if ($IssueRef -notmatch '\A([^\s#/]+)/([^\s#/]+)#') { throw "IssueRef '$IssueRef' does not name the repo as 'owner/repo#0'." }
    $nwo = "$($Matches[1])/$($Matches[2])"
    $ref = "$nwo#$n"

    $read = Invoke-GhCapture -GhArgs @('api', "repos/$nwo/issues/$n")
    if ($read.ExitCode -ne 0) { Write-Host "$ref was NOT closed: it could not be read (gh exited $($read.ExitCode): $($read.Error))."; return $false }
    try { $issue = ConvertFrom-Json -InputObject (@($read.Out) -join "`n") } catch { Write-Host "$ref was NOT closed: the issue did not parse."; return $false }
    $isPull = [bool]$issue.PSObject.Properties['pull_request'] -and $null -ne $issue.pull_request
    $body = [string]$issue.body
    $hasTask = [bool](Resolve-AsanaTaskRef -IssueBody $body).Gid

    $other = $false
    if (-not $isPull -and [string]$issue.state -eq 'open' -and $hasTask) {
        $pulls = Invoke-GhCapture -GhArgs @('api', "repos/$nwo/pulls?state=open&per_page=100", '--paginate', '--jq', '.[].head.ref')
        if ($pulls.ExitCode -ne 0) { Write-Host "$ref was NOT closed: the open pull requests could not be read (gh exited $($pulls.ExitCode): $($pulls.Error))."; return $false }
        foreach ($h in @($pulls.Out)) { if ([string]$h -match '\A[^/\s]+/(\d{1,9})-' -and [int]$Matches[1] -eq $n) { $other = $true } }
    }

    $verdict = ''
    if (-not $isPull -and [string]$issue.state -eq 'open' -and $hasTask -and -not $other) {
        $comments = Read-IssueComments -IssueRef $ref
        if (-not $comments.Ok) { Write-Host "$ref was NOT closed: its comments could not be read (gh exited $($comments.ExitCode): $($comments.Error))."; return $false }
        $trusted = Select-TrustedIssueComments -IssueRef $ref -Comments $comments.Comments
        foreach ($note in $trusted.Notes) { Write-Host "Trust check: $note" }
        $verdict = Get-RoundBlockVerdict -IssueRef $ref -Comments $trusted.Comments
    }

    $choice = Select-MergedCloseVerdict -State ([string]$issue.state) -IsPull $isPull -HasTask $hasTask -OtherOpenPull $other -BlockVerdict $verdict
    if (-not $choice.Close) { Write-Host "$ref was NOT closed: $($choice.Why)."; return $false }

    $close = Invoke-GhCapture -GhArgs @('api', '-X', 'PATCH', "repos/$nwo/issues/$n", '-f', 'state=closed', '-f', 'state_reason=completed', '--jq', '.state')
    if ($close.ExitCode -ne 0) { throw "$ref could not be closed (gh exited $($close.ExitCode): $($close.Error))." }
    Write-Host "$ref was closed as completed after its pull request merged: $($choice.Why) (#5122)."

    $script:IssueRef       = $ref
    $script:IssueBody      = $body
    $script:StateReason    = 'completed'
    $script:Event          = 'closed'
    $script:IssueLabels    = (ConvertTo-Json -InputObject @(@($issue.labels) | ForEach-Object { [string]$_.name }) -Compress)
    $script:IssueAssignees = (ConvertTo-Json -InputObject @(@($issue.assignees) | ForEach-Object { [string]$_.login }) -Compress)
    return $true
}

function Invoke-Main {
    if ($Event -eq 'merged' -and -not (Invoke-MergedClose)) { return }
    if ($IssueRef -notmatch '\A[^\s#/]+/[^\s#/]+#[0-9]+\z') { throw "IssueRef '$IssueRef' is not 'owner/repo#<n>'." }
    $decision = Get-ClosedMessageDecision -StateReason $StateReason -IssueBody $IssueBody -Event $Event `
        -Labels (ConvertFrom-IssueLabelList -Text $IssueLabels)
    if (-not $decision.Post) {
        Write-Host "$IssueRef -- $($decision.Why)"
        return
    }
    # A TASK ONLY CITED BY URL, WHOSE MARKER SITS ON ANOTHER ISSUE, IS NOT THIS ISSUE'S (#5104). Read only
    # for a sole-url match: a marker or a header row is this issue's own claim. A failed read carries on as
    # before -- a message that never goes out is the costlier mistake (the same philosophy as #3995).
    if ($decision.Source -eq 'sole-url') {
        $owners = Read-MarkerOwnerIssues -IssueRef $IssueRef -Gid $decision.Gid
        if (-not $owners.Ok) {
            Write-Host "$IssueRef -- who owns Asana task $($decision.Gid) could not be read (gh exit $($owners.ExitCode): $($owners.Error)); carrying on as if this issue owns it."
        } elseif (@($owners.Numbers).Count -gt 0) {
            $list = (@($owners.Numbers) | ForEach-Object { "#$_" }) -join ', '
            Write-Host "$IssueRef -- Asana task $($decision.Gid) belongs to $list (its asana-task marker); this issue only cites the task's URL, so its result rides on that issue's message -- nothing posted, no card moved (#5104)."
            return
        }
    }
    if (-not $AsanaPat) { throw 'ASANA_PAT is not set.' }

    # A PUBLIC REPO WRITES ONLY TO ITS OWN BOARD (#4665): see Select-PublicRepoTaskVerdict. The task is read
    # only where the repo is not known to be private, so a private store pays no extra call.
    $isPrivate = Read-RepoIsPrivate -IssueRef $IssueRef
    if ($isPrivate -ne $true) {
        $homeBoard = Get-RepoProjectGid -ConfigText (Read-RepoConfigText)
        $boards = $null
        if ($homeBoard) {
            $board = Read-AsanaTaskBoard -Gid $decision.Gid -Pat $AsanaPat -HomeProject $homeBoard
            if ($board.Ok) { $boards = [string[]]@($board.Memberships | ForEach-Object { $_.Project }) }
        }
        $gate = Select-PublicRepoTaskVerdict -IsPrivate $isPrivate -HomeProject $homeBoard -Boards $boards
        if (-not $gate.Allow) {
            Write-Host "$IssueRef -- nothing was posted to Asana task $($decision.Gid) and the card was NOT moved: $($gate.Why)."
            return
        }
    }

    # WHO DID THE WORK (#4664): the issue's assignees, mapped to Asana users where the repo's seam names
    # them. The list comes from the event payload and only changes the text of the comment, never where
    # it goes: the task is addressed by its GID alone.
    $assignees = @(ConvertFrom-IssueLabelList -Text $IssueAssignees)
    $userMap = if ($assignees.Count -gt 0) { Get-RepoAsanaUserMap -ConfigText (Read-RepoConfigText) } else { @{} }

    # AN EVENT THE ISSUE HAS ALREADY MOVED PAST POSTS NOTHING, AND MOVES NO CARD (#3995): the run of the
    # later event tells the task the current state. A FAILED READ POSTS AS BEFORE, logged: the event
    # in hand is then the best knowledge this run has, and a message that never goes out is the costlier
    # mistake for the requester.
    $current = Read-IssueState -IssueRef $IssueRef
    if (-not $current.Ok) {
        Write-Host "The current state of $IssueRef could not be read, so this $Event event is posted as it stands: gh exited $($current.ExitCode): $($current.Error)"
    } elseif (Test-SupersededEvent -Event $Event -State $current.State) {
        Write-Host "$IssueRef -- this $Event event is superseded: the issue is $($current.State) now, and the run of that later event tells Asana task $($decision.Gid). Nothing was posted and the card was NOT moved."
        return
    }

    # AN OPEN ISSUE THAT GAINED ITS MARKER (#5093) gets report-issue's three writes where they are not
    # already there, and no closed-message family comment: see Invoke-LinkedWrites. The state read above
    # already answered for an issue that closed in the meantime (Test-SupersededEvent).
    if ($decision.Kind -eq 'linked') {
        Invoke-LinkedWrites -Gid $decision.Gid -IssueRef $IssueRef -Labels @(ConvertFrom-IssueLabelList -Text $IssueLabels)
        return
    }

    if ($decision.Kind -eq 'reopened') {
        $html = New-ReopenedMessageHtml -IssueRef $IssueRef -Assignees $assignees -UserMap $userMap
    } elseif ($decision.Kind -eq 'on-hold') {
        $html = New-OnHoldMessageHtml -IssueRef $IssueRef -Parked:([bool]$decision.Parked) -Assignees $assignees -UserMap $userMap
    } elseif ($decision.Kind -eq 'withdrawn') {
        # A CARD BORN AFTER THE CLOSE HAS NOTHING TO CORRECT (#5080): it never got report-issue's created
        # comment ('On a closed issue: make no move and post no created comment'), so 'no work will be
        # done' would be news about nothing. Judged as #5058 does, against the close alone. A FAILED READ
        # SUPPRESSES NOTHING: the withdrawn message is posted as it stands.
        $closedAt = Read-IssueClosedAt -IssueRef $IssueRef
        $createdAt = Read-AsanaTaskCreatedAt -Gid $decision.Gid -Pat $AsanaPat
        if (-not $closedAt.Ok) {
            Write-Host "When $IssueRef was closed could not be read, so the withdrawn message is posted as it stands: gh exited $($closedAt.ExitCode): $($closedAt.Error)"
        } elseif (-not $createdAt.Ok) {
            Write-Host "When Asana task $($decision.Gid) was created could not be read, so the withdrawn message is posted as it stands."
        } elseif (Test-CardBornAfterClose -TaskCreatedAt $createdAt.CreatedAt -IssueClosedAt $closedAt.ClosedAt) {
            Write-Host "$IssueRef -- Asana task $($decision.Gid) was linked after the issue closed (#5080), so it never got the created comment and has nothing to correct. Nothing was posted and the card was NOT moved."
            return
        }
        $html = New-WithdrawnMessageHtml -IssueRef $IssueRef -Assignees $assignees -UserMap $userMap
    } else {
        $read = Read-IssueComments -IssueRef $IssueRef
        if (-not $read.Ok) {
            # gh's own exit code and error text, never a comment body (#2875): a failed read used to be
            # silent, and then logged as an issue with no block on it.
            Write-Host "The comments of $IssueRef could not be read: gh exited $($read.ExitCode): $($read.Error)"
        }
        # The author of a block comment whose association is not trusted is asked about by repo permission
        # (#2907), in the one helper the merged run shares (#5126).
        $trusted = Select-TrustedIssueComments -IssueRef $IssueRef -Comments $read.Comments
        foreach ($note in $trusted.Notes) { Write-Host "Trust check: $note" }
        $dropped  = $trusted.Dropped
        $chosen   = Select-SessionPasteBlockBody -Bodies $trusted.Bodies
        $sections = if ($chosen) { Get-PasteBlockSections -Body $chosen } else { '' }
        # A MEASUREMENT BLOCK (#3179) is its own form, and is read first so it can never also read as research.
        $measure  = [bool]$chosen -and $chosen.Contains((Get-AsanaMeasureBlockMarker))
        # AN ALREADY-FIXED BLOCK (#3242) is read next, so it never also reads as research or as a release.
        $alreadyFixed = [bool]$chosen -and -not $measure -and $chosen.Contains((Get-AsanaAlreadyFixedBlockMarker))
        $research = [bool]$chosen -and -not $measure -and -not $alreadyFixed -and $chosen.Contains((Get-AsanaResearchBlockMarker))
        # A RESULT THAT IS VISIBLE ONLY AFTER THE RELEASE SAYS SO UNDER THE INTRO (#3069); a block from
        # before #3069 carries no such marker and keeps the plain reopen line.
        $afterRelease = [bool]$chosen -and -not $research -and -not $measure -and -not $alreadyFixed -and $chosen.Contains((Get-AsanaReleaseBlockMarker))

        # A BLOCK FROM BEFORE THE LAST REOPEN IS NOT CARRIED (#2968). xoxowildhearts#414 closed after
        # round 1 with its block, was reopened, and closed again by the PR of round 2 -- whose block the
        # session posted only afterwards -- so the second closed message carried round 1's block as the
        # result of round 2. THE MISTAKE THAT COSTS LESS IS CHOSEN: a requester told a result is still
        # coming waits, and a requester sent round 1's link as round 2's result acts on the wrong thing.
        # The same holds where the reopen could not be read: that costs the block, and the message says the
        # result follows (#3004), the same as an unreadable comment read -- never a block that might be stale. The read is made only when
        # a block is there to judge, so an issue without one costs no extra call.
        $held = ''
        if ($sections) {
            # The same round judgement the merged run closes on (#5126): Get-RoundBlockVerdict.
            switch (Get-RoundBlockVerdict -IssueRef $IssueRef -Comments $trusted.Comments) {
                'stale'   { $held = 'stale' }
                'unknown' { $held = 'unread' }
            }
            if ($held) { $sections = ''; $research = $false; $afterRelease = $false; $measure = $false; $alreadyFixed = $false }
        }
        # A CLOSED MESSAGE POSTED BY HAND IS NOT POSTED AGAIN (#3183). The requester approved a message in a
        # form this file does not write, and a session recorded it with build-golive-block -ByHand. Only
        # this round's block counts, and only from a trusted author: a held-back one is from an earlier
        # round, so this close posts as any other, and nobody outside the repo can silence a close.
        if ($sections -and $chosen.Contains((Get-AsanaHandBlockMarker))) {
            Write-Host "$IssueRef -- closed as completed; this round's closed message was posted on Asana task $($decision.Gid) by hand (build-golive-block -ByHand), so nothing was posted."
            return
        }
        # A CARD BORN AFTER THE CLOSE OWES NO RESULT (#5058). #5046 closed with no task linked; minutes later a
        # session CREATED a card for it and added the marker, which the edit gate lets through as a closed
        # event. Nobody waits on that card, so 'the result follows' and the result-owed label would be false.
        # THE BOUNDARY IS "BORN AFTER THE WORK WAS DONE", AND THE CLOSING PR'S OPENING MARKS IT TOO (#5066).
        # #5058 was itself caught by this: its card was created 12:33, after PR #5060 opened (12:12) but before
        # the merge closed the issue (12:37), so a close-only boundary missed it. The backstop route labels
        # 'bwj' at PR open, so a session typically creates the card while the PR is already open. The merged
        # PR that closes the issue is read from the issue timeline (cross-referenced events, the same issues
        # scope). A FAILED READ OF IT SUPPRESSES NOTHING: it is logged and the judgement rests on the close.
        if (-not $sections) {
            $closedAt = Read-IssueClosedAt -IssueRef $IssueRef
            $createdAt = Read-AsanaTaskCreatedAt -Gid $decision.Gid -Pat $AsanaPat
            $closingPull = Read-ClosingPullOpenedAt -IssueRef $IssueRef
            if (-not $closingPull.Ok) {
                Write-Host "The pull request that closed $IssueRef could not be read from its timeline, so the card is judged against the close alone (#5066): gh exited $($closingPull.ExitCode): $($closingPull.Error)"
            }
            $pullOpenedAt = if ($closingPull.Ok) { $closingPull.OpenedAt } else { '' }
            if (-not $closedAt.Ok) {
                Write-Host "When $IssueRef was closed could not be read, so the close is posted as it stands: gh exited $($closedAt.ExitCode): $($closedAt.Error)"
            } elseif (-not $createdAt.Ok) {
                Write-Host "When Asana task $($decision.Gid) was created could not be read, so the close is posted as it stands."
            } elseif (Test-CardBornAfterClose -TaskCreatedAt $createdAt.CreatedAt -IssueClosedAt $closedAt.ClosedAt -PullOpenedAt $pullOpenedAt) {
                $boundary = if (Test-CardBornAfterClose -TaskCreatedAt $createdAt.CreatedAt -IssueClosedAt $closedAt.ClosedAt) { 'the issue closed (#5058)' } else { "pull request #$($closingPull.Number), which closes it, was opened (#5066)" }
                Write-Host "$IssueRef -- Asana task $($decision.Gid) was created after $boundary, so no requester waits on a result from this close. Nothing was posted, the issue was NOT labelled and the card was NOT moved."
                return
            }
        }
        # NO SECTIONS IS NEVER THE CLOSED LINE ALONE (#3004): New-ClosedMessageHtml adds that the result
        # message follows, whichever of the reasons above left the block out.
        # A RESEARCH CLOSE NAMES THE BOARD'S OWN DONE SECTION IN ITS CLOSING ASK (#3017), never a fixed
        # '4. Done'. The reads are made only here, so every other message costs nothing extra.
        $done = ''
        $configText = if ($sections) { Read-RepoConfigText } else { '' }
        if (($research -or $measure -or $alreadyFixed) -and $sections) {
            $resolved = Resolve-DoneSectionName -Gid $decision.Gid -Code (Get-RepoStageCode -ConfigText $configText) -Pat $AsanaPat
            $done = $resolved.Name
            Write-Host "Done section for the closing ask: $(if ($done) { 'named' } else { 'not named' }) -- $($resolved.Why)."
        }
        $html = New-ClosedMessageHtml -IssueRef $IssueRef -BlockSections $sections -Research:$research -AfterRelease:$afterRelease -Measure:$measure -AlreadyFixed:$alreadyFixed -DoneSection $done -Assignees $assignees -UserMap $userMap
    }
    $request = New-AsanaCommentRequest -Gid $decision.Gid -Html $html
    $sent = Invoke-AsanaWrite -Request $request -Pat $AsanaPat
    if (-not $sent.Ok) { throw "Asana refused the $Event message for task $($decision.Gid) ($($sent.Status))." }
    if ($decision.Kind -eq 'reopened') {
        Write-Host "Asana task $($decision.Gid) told: $IssueRef is reopened and back in development ($($decision.Why))."

        # THE CARD FOLLOWS THE MESSAGE BACK INTO DEVELOPMENT (#3562, Dave, October 27, 2026): the line says
        # 'this Asana task is now back in development', and the card stayed in review or done, ticked off,
        # until somebody dragged and unticked it (phone-factory#3). Only after the message went out, and a
        # skipped or refused write is logged while the run still exits 0, as the review move's is.
        $reopenConfig = Read-RepoConfigText
        $back = Resolve-ReopenCardWrites -Gid $decision.Gid -InDevelopmentCode (Get-RepoStageCode -ConfigText $reopenConfig -Stage 'InDevelopment') `
            -HomeProject (Get-RepoProjectGid -ConfigText $reopenConfig) -Pat $AsanaPat
        if ($back.SectionGid) {
            $moved = Invoke-AsanaWrite -Request (New-AsanaMoveRequest -Gid $decision.Gid -SectionGid $back.SectionGid) -Pat $AsanaPat
            if ($moved.Ok) { Write-Host "The card was moved to the InDevelopment section ($($back.MoveWhy))." }
            else { Write-Host "The card was NOT moved: Asana refused the move ($($moved.Status))." }
        } else { Write-Host "The card was NOT moved: $($back.MoveWhy)." }
        if ($back.Untick) {
            $unticked = Invoke-AsanaWrite -Request (New-AsanaUncompleteRequest -Gid $decision.Gid) -Pat $AsanaPat
            if ($unticked.Ok) { Write-Host "The task was marked incomplete ($($back.UntickWhy))." }
            else { Write-Host "The task was NOT marked incomplete: Asana refused it ($($unticked.Status))." }
        } else { Write-Host "The task was NOT marked incomplete: $($back.UntickWhy)." }
        return
    }
    if ($decision.Kind -eq 'on-hold') {
        $while = if ($decision.Parked) { 'under an awaiting-* label' } else { 'while waiting for more information' }
        Write-Host "Asana task $($decision.Gid) told: $IssueRef is on hold, closed as not planned $while ($($decision.Why)). The card was NOT moved."
        return
    }
    if ($decision.Kind -eq 'withdrawn') {
        Write-Host "Asana task $($decision.Gid) told: $IssueRef is closed as not planned and no development work will be done ($($decision.Why)). The card was NOT moved."
        return
    }
    $with = Get-ClosedMessageBlockPhrase -Sections $sections -ReadOk $read.Ok -Dropped $dropped -Held $held -Research $research -Measure $measure -AlreadyFixed $alreadyFixed
    Write-Host "Asana task $($decision.Gid) told: $IssueRef is closed, $with ($($decision.Why)). The task was NOT completed -- that is the requester's call."

    # THE OWED RESULT MESSAGE IS RECORDED ON THE ISSUE (#4267): the run log was its only record, so
    # smartwatchbanden#1212's went unpaid until the requester asked. A label a session check reads, set only
    # after the message went out; a refused write is logged and the run still exits 0, like a refused move.
    if (-not $sections) {
        $owedLabel = Get-ResultOwedLabel
        $labelled = Invoke-GhCapture -GhArgs (Get-AddLabelApiArgs -IssueRef $IssueRef -Label $owedLabel)
        if ($labelled.ExitCode -eq 0) { Write-Host "The issue was labelled '$owedLabel', so a session check lists it until the result message is on the task." }
        else { Write-Host "The issue was NOT labelled '$owedLabel': gh exited $($labelled.ExitCode): $($labelled.Error)" }
    }

    # THE CARD FOLLOWS THE MESSAGE INTO REVIEW (#3248, Maikel, October 21, 2026): the intro says 'this Asana
    # task is now in review', and the card stayed wherever a person last left it. One move, on this one
    # event -- a completed close that carried this round's block -- and only after the message went out,
    # so a skipped or refused move never costs the requester the message. A close without a block, a
    # by-hand close (returned above) and a not-planned close never move the card, and a reopen moves it
    # into development instead (#3562, above).
    # A REFUSED MOVE IS LOGGED, AND THE RUN STILL EXITS 0: the message is the requester's, and it has gone
    # out; a card left where it was is repaired by a person dragging it.
    if ($sections) {
        $target = Resolve-ReviewMoveSection -Gid $decision.Gid -InReviewCode (Get-RepoStageCode -ConfigText $configText -Stage 'InReview') `
            -CompletedCode (Get-RepoStageCode -ConfigText $configText) -HomeProject (Get-RepoProjectGid -ConfigText $configText) -Pat $AsanaPat
        if (-not $target.SectionGid) {
            Write-Host "The card was NOT moved: $($target.Why)."
            return
        }
        $move = New-AsanaMoveRequest -Gid $decision.Gid -SectionGid $target.SectionGid
        $moved = Invoke-AsanaWrite -Request $move -Pat $AsanaPat
        if ($moved.Ok) { Write-Host "The card was moved to the InReview section ($($target.Why))." }
        else { Write-Host "The card was NOT moved: Asana refused the move ($($moved.Status))." }
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    Invoke-Main
}
