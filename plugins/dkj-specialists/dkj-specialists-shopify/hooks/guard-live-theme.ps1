<#
.SYNOPSIS
    PreToolUse hook: deterministically blocks a write action against the LIVE Shopify theme, or a push
    to the branch a Git-connected live theme deploys from.

.DESCRIPTION
    Reads the hook JSON from stdin, takes the command out of tool_input.command, and blocks (exit 2)
    when that command is:

      1. a theme PUBLISH -- always. Publishing makes a theme the live customer-facing theme, and no
         marker in a command line can stand in for a human deciding to do that.
      2. a theme DELETE -- always, unless this repo has answered Get-ShopifyThemeDeleteMarker AND the
         command carries that marker. Default (seam unanswered) is the original rule, absolute: what is
         deleted cannot be un-deleted, and whether a preview theme is really spent is a judgement rather
         than a cleanup step. A delete aimed at the LIVE theme id is refused even with the marker.
      3. a theme PUSH aimed at LIVE -- unless explicitly authorised. Aimed at live means the command
         carries '--allow-live' or '--live' (or their short flags '-a' and '-l', combined or not), or
         this repo's own live theme id. AND AUTHORISED IS NOT ENOUGH ON ITS OWN (#3758): every file the
         push carries must be what origin/<trunk> holds -- rule 3's second half, beside its code below.
      4. an Admin GraphQL theme write through 'shopify store execute' or 'store:execute' (#2881) -- the
         same three rules reached through the API instead of 'shopify theme': themePublish (and a
         role: MAIN) always, themeDelete as rule 2, and the other theme writes ALWAYS when aimed at live,
         marker or not (#3761), where 'aimed at live' is the live id in the command or a
         --query-file/--variable-file it names, or ANY theme write while the repo has not said which
         theme is live. It does not wait for
         --allow-mutations, which can come from the environment. A file it cannot read or place, and a
         command substitution, are refused.
      5. every route onto the branch a GIT-CONNECTED live theme deploys from (#3014, widened by #4329) --
         a 'git push' to it, a 'gh pr create' or 'gh pr edit' with that branch as its base, a writing
         'gh api' call on it, and a local commit, merge, cherry-pick, revert, am, rebase or pull while it
         is checked out -- unless the command carries the live-push marker. Only where the repo answers
         Get-ShopifyLiveDeployBranch; rule 5's block below says what counts as aimed at that branch, and
         what stays ungated ('gh pr merge').
      6. the go-live command (#4402) -- a line that runs dkj-repo-workflow-bwj's go-live.ps1, which
         promotes, deploys the app, cuts the release and sweeps the spent previews inside a script this guard cannot read. Refused
         unless the command carries the live-push marker, and even WITH it the guard does not allow: it
         returns permissionDecision 'ask', so Claude Code puts the go-live to the person (#4436). The
         marker is a comment the session can write itself; the confirmation prompt is not.

    WHY hooks.json WRAPS THIS FILE IN A SHELL COMMAND (issue #2217). Everything above is what this script
    decides once it RUNS. When PowerShell cannot start at all -- out of memory, a failed type
    initializer -- no line of this file executes, and the harness reads every exit code other than 2 as a
    NON-blocking error, so the command goes through: the guard fails OPEN in exactly the condition where
    a machine is least healthy. No hooks.json field declares a hook fail-closed, and the exit code of a
    start failure is arbitrary (127, 45, 66 and 1 were measured), so the only place it is visible is the
    bash layer above the interpreter. The hooks.json command runs this file, passes 0 and 2 through, and
    on any other exit code refuses ONLY a payload that names a Shopify theme; any other call passes the
    failure through as before. hook-fail-closed.tests.ps1 holds both halves. It assumes the hook shell is
    bash, which is the documented default wherever Git Bash is installed.

    WHY THIS SHIPS WITH THE TEAM RATHER THAN BEING BUILT PER REPO (inbound #769). Two Shopify
    consumers of this plugin independently built this same guard, and the second had to learn the
    false-positive lesson below from scratch while the first still carries it. The plugin stated the
    rule in prose in three manuals; prose does not stop a command.

    WHAT THIS CLOSES THAT PERMISSIONS CANNOT. A permission rule matches a command PREFIX, so a deny
    entry for the CLI never sees the same command wrapped in a shell invocation -- and a settings file
    that allows both the CLI and a 'powershell -Command "..."' wrapper leaves the exact forbidden
    command reachable by wrapping it. This hook reads the whole command string, and its matcher covers
    both the Bash and the PowerShell tool for that reason.

    ------------------------------------------------------------------------------------------------
    MENTIONING A RULE IS NOT PERFORMING IT, AND THAT LESSON COST THE REPORTING CONSUMER TWO BLOCKED
    COMMANDS ON ITS FIRST DAY. Their first version matched the forbidden words anywhere in the command
    string, and it blocked, in order: the heredoc that wrote the rule into their CLAUDE.md, and the
    perl one-liner that later edited that sentence. Neither would have touched the store. A guard that
    makes its own rule impossible to write down is a guard somebody eventually switches off, which is
    worse than no guard, so the matching asks WHERE the words sit rather than whether they occur:

      - HEREDOC BODIES are stripped. 'cat > file <<EOF ... EOF' writes data and the body never runs.
        UNLESS an interpreter is consuming it ('bash <<EOF'), in which case the body IS a script and
        nothing is stripped.
      - HERE-STRING BODIES are stripped for the same reason, in the same way. A PowerShell '@'' ... ''@'
        body is assigned or piped somewhere and nothing in it runs. UNLESS the command also shows an
        execution vector (Invoke-Expression, iex, [scriptblock]::Create, or the eval/xargs/pipe-into-a-
        shell forms below), in which case nothing is stripped.
      - TEXT TOOLS are skipped. A segment whose leading command is grep, sed, perl, awk, cat, echo,
        git, Out-File, Set-Content, Get-Content, Select-String and friends is handling text rather than
        running the CLI. UNLESS the command pipes into an interpreter or uses eval/xargs/iex --
        'echo "..." | bash' really does execute, and that override is the whole reason the exemption is
        safe to have.
      - EVERYTHING ELSE is matched per shell segment, so a real command after a heredoc, after a
        semicolon, or inside a wrapper is still caught.

    Every one of those exemptions has a counter-case in the suite, because an exemption without one is
    a hole with a comment on it.

    THE TWO POWERSHELL HALVES ABOVE ARRIVED LATE, AND THE ASYMMETRY WAS NOT A DECISION (inbound #1032).
    The matcher covered both shells from the first day -- that breadth is what closes the wrapper
    vector -- while both exemptions knew only the POSIX spellings. So a consumer writing this very rule
    into its own scripts was permitted through Bash and refused through PowerShell, which made the
    answer depend on which shell its platform uses. That is not a security boundary. Of the two, the
    here-string stripping is the one that matters: the segment split is on NEWLINES, so an unstripped
    body turns each of its lines into a segment, and the cmdlet that would have earned the exemption
    sits a segment away from the line that matches.

    AND THE REFUSAL TEXT IS PART OF THE GUARD, not commentary on it. See $AUTHORING_NOTE below for the
    sentence every refusal now carries and the reason it had to be written: the delete refusal used to
    tell a reader who was AUTHORING to add the delete marker to 'this exact command', which on a
    file-writing command works -- and teaches the habit the marker exists to prevent.

    THE RESIDUAL LIMIT, STATED RATHER THAN HIDDEN. A text tool asked to execute -- 'perl -e' with a
    system() call, say -- is exempted by the rule above and is not caught. That is a deliberate trade:
    the vector needs somebody to go out of their way, while the false positives it would otherwise
    cause happen in ordinary work every time a repo documents its own safety rules.

    AND THE MACHINERY ABOVE NO LONGER LIVES IN THIS FILE (issue #1734). Every exemption described in
    this block is now command-guard-lib.ps1's, dot-sourced from beside this hook and mirrored into this
    plugin as its own registry entry. It was extracted FROM here by #1669 so a second guard could reuse
    it, and for one release this file went on carrying its own copy of what it had taught -- two copies
    of one behaviour, free to drift, with the copy that drifts being whichever nobody looks at. The
    rules and their counter-cases are unchanged; where they are written down moved. The exempt set
    itself stays HERE, because the two guards disagree about 'git' and the lib therefore has no default.
    ------------------------------------------------------------------------------------------------

    WHAT MAKES THE NO-HANDLE BRANCH UNREACHABLE IN PRODUCTION, AND WHY IT IS WRITTEN DOWN (issue #2276).
    The stdin read below is gated on [Console]::IsInputRedirected, so a run with NO handle yields an empty
    payload and reaches exit 0. That is right for the case it was added for -- a person running this guard
    by hand from a terminal, where an ungated ReadToEnd waits for a Ctrl+Z that never comes -- and it is
    the one path in this file that ends WITHOUT a verdict rather than fail-towards-CHECKING. What keeps
    that from being a hole is not this script at all but the wrapper above it: hooks.json runs
    `p=$(cat); printf '%s' "$p" | powershell ... -File <this file>`, and a printf into a pipe is always
    a real OS pipe, so IsInputRedirected is true on every invocation the harness makes. The branch is
    unreachable from any call a session can cause, and the bash layer above is a second reason rather
    than the same one -- if the harness ever handed the wrapper a console instead of a payload, '$(cat)'
    would block before this file started. Note what that second one is worth: a hang, ended by the
    hook's own 30s timeout, which the harness reads as a non-blocking error. It keeps this file from
    reaching a wrong verdict; it does not keep the command from going through.

    THAT IS AN ASSUMPTION, NOT A PROPERTY, so it is stated here rather than relied on silently. If the
    wrapper ever stops piping the payload back in, this guard degrades towards ALLOWING -- the direction
    its own rule below forbids, on the one subject that cannot be un-published. The wrapper half is
    asserted by hook-stdin-guard.tests.ps1 (a command that drains the payload with '$(cat)' must hand it
    back); the runtime half is not reachable from a test process, and that suite names why.
    guard-working-copy.ps1 carries the same branch and is NOT the same case: its header already declares
    an unreadable payload a deliberate fail-OPEN, with the blast-radius reasoning behind it, so its
    no-handle path reaches a decision somebody made rather than one nobody wrote down.

    WHAT IT NEEDS FROM THE REPO, AND WHAT IT DOES WITHOUT IT. Two optional functions in the consuming
    repo's scripts/repo-config.ps1:

      Get-ShopifyLiveThemeId     the live theme's numeric id. Absent, the id half of rule 3 cannot
                                 fire -- '--allow-live' still blocks, and a push aimed at live BY ID
                                 passes. That is a real hole, so it is not left silent: the
                                 SessionStart check beside this file reports it once per session.
      Get-ShopifyLivePushMarker  the exact authorisation marker. Absent, any marker ending in
                                 'LIVE-PUSH-AUTHORIZED' is accepted, which is what both existing
                                 consumers already write ('SWB-...' and 'XOXO-...'). Recognise both,
                                 write one.
      Get-ShopifyThemeDeleteMarker  the marker that authorises a THEME DELETE. Absent -- the default --
                                 rule 2 is absolute and no marker exists that could pass it, which is
                                 how this hook behaved before the seam and therefore what an unstated
                                 seam has to keep meaning. Answered, a delete carrying that exact marker
                                 is allowed, EXCEPT one aimed at the live theme id, which is refused
                                 unconditionally. Answering it with the same string as the push marker
                                 also leaves the capability off: see the note beside $DELETE_MARKER.
      Get-ShopifyLiveDeployBranch  the branch a Git-connected live theme deploys from (#2998). Absent or
                                 '' -- the default, the CLI push -- rule 5 does not exist. Answered with
                                 a plain branch name, every route onto that branch (a 'git push', a
                                 promotion PR opened or edited against it, a writing 'gh api' call, a local
                                 write while it is checked out) needs the live-push marker. Anything that
                                 is not a plain branch name counts as no answer.

    AUTHORISING THE DELIBERATE LIVE PUSH. Add the marker as a shell comment to that exact push
    command: '... --allow-live # LIVE-PUSH-AUTHORIZED'. It is a comment in both shells, so it changes
    nothing about what runs, and the hook sees it in the command string.

    WHY A MARKER AND NOT AN ENVIRONMENT VARIABLE. The hook runs as its own process and does not
    inherit an inline env prefix, so a variable would either not arrive or would have to be set
    session-wide -- which is exactly the state that makes a stray push dangerous. A marker authorises
    ONE command, visibly, in the transcript, where a reviewer can see it.

    UNTOUCHED (exit 0): every form of 'theme pull' including --live, since reading is how a pre-task
    sync works; pushes to an unpublished preview theme; and every other command.

    SCOPE. This covers the CLI vector reached through the Bash and PowerShell tools, both 'shopify theme'
    and, since #2881, 'shopify store execute'. A publish issued
    through a Shopify MCP connector is a different vector and is NOT covered here -- that one is held
    by the MCP server's own permission prompt.

    Exit codes (PreToolUse contract): 2 = block and send stderr to Claude; 0 = allow.

    Pure ASCII (repo convention for .ps1): Windows PowerShell 5.1 reads a BOM-less script as ANSI.
    Tested by scripts/tests/guard-live-theme.tests.ps1 in the source repo -- change one, run the other.
#>
$ErrorActionPreference = 'Stop'

# --- What the repo answers, if it answers ---------------------------------------------------------
# Dot-sourced in a CHILD scope with StrictMode explicitly OFF: a consumer's repo-config.ps1 is written
# on the assumption that its runtime callers do not set it. Both values have a safe fallback, so a repo
# with no config file at all still gets rules 1 and 2 and the --allow-live half of rule 3.
$repoRoot = if ($env:CLAUDE_PROJECT_DIR) { $env:CLAUDE_PROJECT_DIR } else { (Get-Location).Path }
$config = & {
    Set-StrictMode -Off
    $answers = @{ LiveThemeId = ''; Marker = ''; DeleteMarker = ''; DeployBranch = ''; Trunk = $null }
    $configPath = Join-Path $args[0] 'scripts\repo-config.ps1'
    if (-not (Test-Path -LiteralPath $configPath -PathType Leaf)) { return $answers }
    try { . $configPath } catch { return $answers }
    if (Get-Command Get-ShopifyLiveThemeId       -ErrorAction SilentlyContinue) { $answers.LiveThemeId  = [string](Get-ShopifyLiveThemeId) }
    if (Get-Command Get-ShopifyLivePushMarker    -ErrorAction SilentlyContinue) { $answers.Marker       = [string](Get-ShopifyLivePushMarker) }
    if (Get-Command Get-ShopifyThemeDeleteMarker -ErrorAction SilentlyContinue) { $answers.DeleteMarker = [string](Get-ShopifyThemeDeleteMarker) }
    if (Get-Command Get-ShopifyLiveDeployBranch  -ErrorAction SilentlyContinue) { $answers.DeployBranch = [string](Get-ShopifyLiveDeployBranch) }
    if (Get-Command Get-TrunkBranchName          -ErrorAction SilentlyContinue) { $answers.Trunk        = [string](Get-TrunkBranchName) }
    return $answers
} $repoRoot

$LIVE_ID = ([string]$config.LiveThemeId).Trim()
# A NON-NUMERIC ANSWER COUNTS AS NO ANSWER, and this is the counter-case to the seam block that
# adopt-shopify-floor now writes into a consumer's repo-config.ps1. A Shopify theme id is numeric, so
# anything else is a placeholder somebody left behind -- and accepting one would be worse than an absent
# function: the SessionStart check reads a non-empty answer as ANSWERED, so a 'VUL-IN' left in place
# would silence the report while the id half of rule 3 stayed inert. A hole with a comment on it, which
# is the exact failure this guard's own README warns about. Rejecting it here keeps the two in agreement:
# unanswered to the guard is unanswered to the check.
if ($LIVE_ID -and $LIVE_ID -notmatch '^\d+$') { $LIVE_ID = '' }
# THE DEFAULT MARKER IS A SUFFIX RATHER THAN A FULL STRING, which is what makes this work in both
# existing consumers without either of them configuring anything: they write
# 'SWB-LIVE-PUSH-AUTHORIZED' and 'XOXO-LIVE-PUSH-AUTHORIZED', and both end in the default. A repo that
# wants only its own spelling accepted sets the seam.
$MARKER = if (([string]$config.Marker).Trim()) { ([string]$config.Marker).Trim() } else { 'LIVE-PUSH-AUTHORIZED' }

# THE DELETE MARKER HAS NO DEFAULT, AND THAT ASYMMETRY WITH $MARKER ABOVE IS THE WHOLE DESIGN.
# A push marker needs a fallback because both existing consumers already write one and rule 3 has to keep
# working unconfigured. Nobody writes a delete marker, because until now no marker could authorise a
# delete at all -- so a default here would hand every consumer a capability they never asked for, on the
# next plugin update, silently. An unstated seam has to mean UNCHANGED, and unchanged for a delete is
# 'always denied'. So: empty answer -> the capability is off -> rule 2 stays exactly as it was.
#
# WHICH MAKES THIS OPT-IN PER REPO, deliberately. A repo that wants a session to be able to clear away
# its own spent preview themes says so, in its own words, once. Everyone else keeps the old rule and
# never reads this comment.
$DELETE_MARKER = ([string]$config.DeleteMarker).Trim()

# ONE MARKER MAY NOT DO TWO JOBS. If a repo answers both seams with the same string, the delete
# capability is refused rather than granted: the push marker is written on live-push commands as a matter
# of routine (it is in that repo's own step-by-step), so accepting it here would mean every documented
# live push doubles as a standing authorisation to delete. That is the opposite of a marker authorising
# ONE command visibly. Failing safe costs a repo one word of config; failing open costs it a theme.
if ($DELETE_MARKER -and $DELETE_MARKER.ToLower() -eq $MARKER.ToLower()) { $DELETE_MARKER = '' }

# THE DEPLOY BRANCH, AND THE SAME PLACEHOLDER RULE THE LIVE ID KEEPS. A name that is not a plain branch
# name (letters, digits, . _ / -, not starting with '-') is nothing a refspec can be matched against, so
# it counts as unanswered -- the reading sync-main gives it before handing it to git. A leading
# 'refs/heads/' is dropped so both spellings of one branch compare equal.
$DEPLOY_BRANCH = ([string]$config.DeployBranch).Trim() -replace '^refs/heads/', ''
if ($DEPLOY_BRANCH -and $DEPLOY_BRANCH -notmatch '^[A-Za-z0-9._/][A-Za-z0-9._/-]*$') { $DEPLOY_BRANCH = '' }

# THE TRUNK, WHICH RULE 3's SECOND HALF MEASURES AN AUTHORISED LIVE PUSH AGAINST (#3758). Unanswered means
# 'main', the default push-preview, sync-main and live-preflight read. An answer that is not a plain branch
# name is NOT read as 'main' here, unlike the deploy branch above: there an unreadable answer switches a
# rule off, which is the existing seam's meaning, while here it would quietly measure against a branch the
# repo never named. So it stays empty, and an authorised live push is then refused with the reason.
$TRUNK = if ($null -eq $config.Trunk -or -not ([string]$config.Trunk).Trim()) { 'main' } else { ([string]$config.Trunk).Trim() -replace '^refs/heads/', '' }
if ($TRUNK -notmatch '^[A-Za-z0-9._/][A-Za-z0-9._/-]*$') { $TRUNK = '' }

# Commands that read or write text rather than run the store CLI. A segment led by one of these is
# handling the words, not obeying them.
#
# THE SECOND ROW IS THE POWERSHELL HALF OF THE FIRST, AND IT WAS MISSING UNTIL INBOUND #1032. The
# matcher covers both the Bash and the PowerShell tool -- that breadth is what closes the wrapper
# vector -- while the exemption knew only the POSIX spellings. So whether a consumer was allowed to
# write this rule into its own scripts depended on which shell its platform uses, which is not a
# security boundary. 'Out-File' is the redirection, 'Get-Content' is cat, 'Select-String' is grep, and
# each is exempt for the reason its twin above is: a segment led by it cannot invoke the store CLI.
$TEXT_TOOLS = @(
    'grep', 'egrep', 'fgrep', 'rg', 'sed', 'perl', 'awk', 'cat', 'echo', 'printf', 'head', 'tail',
    'less', 'more', 'jq', 'git', 'findstr', 'tee', 'diff', 'wc', 'sort', 'uniq', 'tr', 'cut',
    'out-file', 'set-content', 'add-content', 'get-content', 'select-string', 'tee-object',
    'write-output', 'write-host', 'out-string'
)

# --- The false-positive machinery, dot-sourced rather than carried --------------------------------
# WHY THIS IS A DOT-SOURCE AND NOT A COPY (issue #1734). Everything that used to sit here -- the
# heredoc and here-string stripping, the leading-command reader, the segment split and the
# execution-vector override -- was extracted into command-guard-lib.ps1 by #1669, so the working-copy
# guard could reuse it instead of learning the same false-positive lesson at the same price. This file
# is where that lesson was learned, and until #1734 it was also the one caller still carrying its own
# copy: two copies of one behaviour, free to drift, with the copy that drifts being whichever nobody
# looks at.
#
# THE LIB IS MIRRORED INTO THIS PLUGIN rather than reached for in another one. dkj-repo-workflow and
# dkj-specialists-shopify are separately versioned and separately installed, and a Shopify consumer may
# run this team without the workflow plugin -- so the registry carries a SECOND mirror of one source,
# 'command-guard-lib-shopify' in Get-SharedScriptPairs, on native-capture-lib-shopify's precedent.
#
# $PSScriptRoot-relative, so it resolves the same in the source tree, in the plugin mirror and in a
# consumer's plugin cache -- the same rule guard-working-copy.ps1 states for its own lib.
$libPath = Join-Path $PSScriptRoot '..\scripts\lib\command-guard-lib.ps1'
$libLoaded = $false
if (Test-Path -LiteralPath $libPath -PathType Leaf) {
    try { . $libPath; $libLoaded = $true } catch { }
}

# READ STDIN ONLY WHERE THERE IS A HANDLE TO READ -- the guard the rest of this family carries and
# this hook did not until #2264. An UNREDIRECTED [Console]::In is a live console, and ReadToEnd on
# one waits for a Ctrl+Z that is never coming, so running this guard by hand from a terminal -- the
# first thing anybody does when a theme command is refused and they want to know why -- hangs before
# a single line of the decision below runs.
#
# NO HANDLE IS NOT AN UNPARSEABLE PAYLOAD, and this file's fail-towards-CHECKING rule is not weakened
# by saying so. That rule is about a payload that arrived and could not be read: there IS a command in
# it, so the whole text becomes the segment to match. Here nothing arrived, there is no command, and
# there is nothing to check -- the empty string matches no marker and names no theme, so the run ends
# without a verdict instead of refusing a command nobody issued.
#
# AND WHAT KEEPS THAT SAFE IS NOT IN THIS FILE: the hooks.json wrapper pipes the payload back in, so
# this branch is unreachable from any call the harness makes. The header states that assumption and
# what it would cost if the wrapper ever stopped -- read it before changing either side of this line.
#
# AND DELIBERATELY NO try/catch, for the reason guard-working-copy.ps1 states at the same line: under
# $ErrorActionPreference = 'Stop' a throw exits non-zero, and this hook's own hooks.json wrapper reads
# any code other than 0 or 2 as a start failure and refuses a payload naming shopify and theme.
# Swallowing it would convert that fail-CLOSED path into a fail-open one, on the guard whose subject
# is a live customer-facing theme.
$raw = ''
if ([Console]::IsInputRedirected) { $raw = [Console]::In.ReadToEnd() }

# A MISSING OR UNLOADABLE LIB DEGRADES TOWARDS CHECKING, NOT TOWARDS ALLOWING -- and this is where
# this hook parts company with guard-working-copy.ps1, which exits 0 in the same situation and says
# so. The asymmetry is the subject, not a disagreement about style: that guard protects a working copy
# a person can restore from origin, this one protects a live customer-facing theme, and a publish
# cannot be un-published. So the whole payload becomes the single segment to match -- the pre-#769
# behaviour, which costs the exemptions and therefore blocks some authoring -- and it says on stderr
# that it is doing so. It is the same direction the unparseable-payload fallback takes, for the reason
# that fallback already gives: fail towards CHECKING.
if (-not $libLoaded) {
    [Console]::Error.WriteLine('guard-live-theme: command-guard-lib.ps1 not found beside this hook -- running DEGRADED, matching the whole payload without the heredoc, here-string and text-tool exemptions. Reinstall or update the dkj-specialists-shopify plugin.')
    $cmd = [string]$raw
    $scan = $cmd
    $segments = @($cmd)
} else {
    # AN UNPARSEABLE PAYLOAD FALLS BACK TO THE RAW TEXT rather than to an empty string, so a hook
    # contract that changes shape fails towards CHECKING instead of towards allowing. Asserted in the
    # suite; the fallback itself now lives in Get-HookCommandPayload rather than here.
    $hookPayload = Get-HookCommandPayload $raw
    $cmd = [string]$hookPayload.Command

    # $scan IS THE COMMAND WITH THE DATA STRIPPED OUT OF IT, and the two marker tests below read it
    # rather than the raw string: a marker sitting inside a heredoc body is text somebody wrote down,
    # not an authorisation. It is rebuilt from the lib's own two primitives rather than re-implemented
    # here -- and rather than widened into Get-GuardSegments's return, whose other caller has no
    # markers and no use for it.
    $scan = Remove-HeredocBodies $cmd
    if (-not (Test-CommandExecutesText $scan)) { $scan = Remove-HereStringBodies $scan }

    # THE EXEMPT SET IS THIS CALLER'S AND STAYS THIS CALLER'S. -TextTools is mandatory in the lib with
    # no default precisely because the two guards disagree about 'git': here a segment led by it is
    # handling text, and in the working-copy guard it is the subject. Do not give the lib a default --
    # command-guard-lib.tests.ps1 asserts the absence of one.
    #
    # AND THE LIB EXPANDS AN INTERPRETER WRAPPER, which this file used to reach only by accident. A
    # 'bash -c "shopify theme publish"' was caught here because the words were matched ANYWHERE in the
    # segment; now the -c body is split and matched as a command in its own right. Every wrapper case
    # in the suite lands the same way it did before -- the vector is simply explicit instead of
    # incidental.
    #
    # IT COSTS EXACTLY ONE NEW REFUSAL, MEASURED RATHER THAN ARGUED, and it is a false positive:
    # 'perl -c "..."' now blocks where it used to pass. 'perl' is both a $TEXT_TOOLS entry above and an
    # interpreter in the lib, and the lib expands a wrapper BEFORE any exemption is considered -- but
    # perl's own -c means SYNTAX CHECK, so nothing in that body runs. It is pinned in the suite rather
    # than exempted: the shape is the lib's, the same shape guard-working-copy.ps1 has, and carving perl
    # out here would put a second opinion about wrappers in the caller, which is what #1734 exists to
    # remove. 'perl -e' -- the residual limit this file's header already states -- is unchanged and
    # still passes.
    $segments = Get-GuardSegments -Command $cmd -TextTools $TEXT_TOOLS
}

$authorised = $scan.ToLower().Contains($MARKER.ToLower())
# Computed on the whole command rather than per segment, exactly like $authorised above: a marker is a
# comment on the command line, and which segment it trails is not something a reader should have to
# reason about. Empty $DELETE_MARKER can never match, which is what keeps the capability off.
$deleteAuthorised = $DELETE_MARKER -and $scan.ToLower().Contains($DELETE_MARKER.ToLower())

# APPENDED TO EVERY REFUSAL, BECAUSE THE REFUSAL TEXT USED TO ADVISE THE ONE THING THAT MUST NOT BE
# DONE (inbound #1032). A consumer editing a script, a test or a doc that CONTAINS one of these
# commands meets this guard -- the guard's own header says so, and so does that consumer's own repo,
# which carries the delete literal in four files. What the refusal told them was to add the delete
# marker to 'this exact command', and on a command that writes a FILE that advice works, because the
# marker is matched over the whole string. So the reader is trained to mark non-deletes as authorised
# deletes, which is precisely the erosion the marker exists to prevent. The header above already
# argues that a guard making its own rule impossible to write down is one somebody switches off; this
# is the sharper version, a guard that made its own rule HAZARDOUS to write down.
#
# It is written once, here, rather than into the four refusals: all four were wrong in the same way,
# and a sentence copied four times is a sentence that will be corrected three times.
$AUTHORING_NOTE = @(
    '  AUTHORING, NOT RUNNING? A marker authorises a COMMAND, never a file write, so do NOT add one to',
    '  get past this -- it would mark a file write as an authorised delete, which is the erosion the',
    '  marker exists to prevent. Writing this text into a script or a doc is already exempt (heredoc and',
    "  here-string bodies, and segments led by a text or file-write command), so reach for the harness's",
    '  Edit/Write tool rather than a shell if one is fighting you.'
) -join "`n"

function Deny([string]$msg) {
    [Console]::Error.WriteLine("BLOCKED (guard-live-theme): $msg")
    [Console]::Error.WriteLine($AUTHORING_NOTE)
    exit 2
}

# Set by rule 6 when an authorised go-live line is seen (#4436). Every ALLOW exit goes through
# Exit-Allow, so a later rule can still refuse the same command with exit 2, and only a command that
# passes everything turns into the person's confirmation prompt rather than a silent allow.
$script:GoLiveAsk = $null
function Exit-Allow {
    if ($script:GoLiveAsk) {
        $out = @{ hookEventName = 'PreToolUse'; permissionDecision = 'ask'; permissionDecisionReason = $script:GoLiveAsk }
        [Console]::Out.WriteLine((@{ hookSpecificOutput = $out } | ConvertTo-Json -Compress))
    }
    exit 0
}

# --- Rule 4: an Admin GraphQL theme write through 'shopify store execute' (#2881) ------------------
# The CLI reaches the Admin API directly: 'shopify store execute --allow-mutations' runs any mutation,
# and themePublish or themeFilesUpsert does through GraphQL what rules 1 to 3 refuse through
# 'shopify theme'. None of those three patterns matched it, so the guard let it through.
#
# WHAT IS READ: the whole command, not the one segment, plus every file it names with --query-file or
# --variable-file. A query spans lines and the segment split is on newlines, so the mutation name is
# often not in the segment that holds 'store execute'; reading wider can only refuse more, which is the
# direction this guard fails in. A named file this cannot read is refused for the same reason: the
# mutation it holds cannot be ruled out.
#
# THE MUTATIONS, MAPPED ONTO THE RULES ABOVE: themePublish is rule 1 (always refused), themeDelete is
# rule 2 (the live id never, anything else only with the repo's delete marker), and the other theme
# writes are refused when aimed at live, with NO marker that lets them through (#3761) -- stricter than
# rule 3, because their content cannot be held to the trunk. 'Aimed at live' is the live id appearing
# anywhere in what was read -- a theme GID carries the bare id -- and, where the repo never named its
# live id, every theme write, because then nothing can tell.
#
# NOT A FLAG TEST. The CLI runs a mutation only with --allow-mutations, but it reads that flag from
# SHOPIFY_FLAG_ALLOW_MUTATIONS as well, and a variable exported by an earlier command is invisible here.
# So every 'store execute' is read for a theme write, with or without the flag; a read query names no
# theme mutation and passes.
#
# EVERY FILE READ FAILS CLOSED. A path this cannot place or read -- a directory change earlier in the
# command (the CLI would read another file than this guard), the file written in the same command (this
# would read the old content), a UNC or /dev path, a file over 1 MB, or anything that throws -- is
# reported as unreadable and refused. An exception that escaped would exit 1, which the hooks.json wrapper
# lets through whenever the word 'theme' sits in the file rather than in the payload.
#
# THE RESIDUAL LIMIT, STATED: a query built from a shell variable ('--query "$Q"') is text this cannot
# see, the same limit rules 1 to 3 carry for a command name in a variable. A command substitution is
# refused outright, because it is the cheap form of the same thing.
$THEME_WRITE = 'theme(filesupsert|filesdelete|filescopy|update|create|duplicate)\b'
$MAX_QUERY_FILE_BYTES = 1MB

function Get-StoreExecuteText([string]$Command) {
    $text = $Command
    $unreadable = @()
    $pattern = '--(?:query|variable)-file(?:\s+|=)(?:"([^"]+)"|''([^'']+)''|([^\s;|&<>)]+))|SHOPIFY_FLAG_(?:QUERY|VARIABLE)_FILE\s*=\s*(?:"([^"]+)"|''([^'']+)''|([^\s;|&<>)]+))'
    $changesDir = $Command -match '(^|[\s;&|(])(cd|pushd|set-location|sl|chdir)\s'
    foreach ($m in [regex]::Matches($Command, $pattern)) {
        $path = @(1..6 | ForEach-Object { $m.Groups[$_].Value }) | Where-Object { $_ } | Select-Object -First 1
        try {
            if ($path -match '^~[\\/]') { $path = Join-Path $HOME $path.Substring(2) }
            if ($path -match '^(\\\\|//|/dev/)') { $unreadable += $path; continue }
            $rooted = $path -match '^([a-zA-Z]:[\\/]|[\\/])'
            if (-not $rooted -and $changesDir) { $unreadable += $path; continue }
            if ($Command -match ('(>|tee\s+|out-file\s+|set-content\s+)\s*["'']?' + [regex]::Escape($path))) { $unreadable += $path; continue }
            $candidates = if ($rooted) { @($path) } else { @((Join-Path (Get-Location).Path $path), (Join-Path $repoRoot $path)) }
            $found = $candidates | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
            if (-not $found -or (Get-Item -LiteralPath $found).Length -gt $MAX_QUERY_FILE_BYTES) { $unreadable += $path; continue }
            $text += "`n" + [System.IO.File]::ReadAllText($found)
        } catch { $unreadable += $path }
    }
    return @{ Text = $text.ToLower(); Unreadable = $unreadable }
}

# --- Rule 5: a 'git push' to a Git-connected live theme's deploy branch (#3014) ---------------------
# Where Get-ShopifyLiveDeployBranch names a branch, Shopify's GitHub integration deploys the live theme
# from it, so the live-affecting act is no longer a 'shopify' command at all: it is a commit reaching
# that branch. Rules 1 to 4 never see it, and without this rule the GitHub ruleset on the branch is the
# only rail.
#
# EVERY ROUTE ONTO THE DEPLOY BRANCH NEEDS THE MARKER (the owner's decision on #4329, November 19, 2026,
# reversing the #3014 ruling of October 15, 2026 that left the promotion-PR route deliberately ungated).
# The first cut gated only the push that goes around the PR, on the reasoning that the deploy ruleset
# already requires a PR and a confirm step on every promotion buys nothing. It left three more ways onto
# the branch open: the promotion PR itself, a ref moved through 'gh api', and a local commit made while
# the branch is checked out. Each of them ends in a live deploy, so each is gated, by the one marker the
# push already uses -- no second seam. The accepted cost is a marker on every promotion PR, which the
# one consumer with a Git-connected live theme already writes. 'gh pr merge' STAYS UNGATED: the PR's
# base was gated when the PR was created or edited, so the merge is the second half of a promotion that
# was already authorised, and gating it too would be the confirm-on-every-merge the ruleset replaces.
# The live-push marker authorises one command, exactly as it authorises a deliberate
# 'shopify theme push --allow-live'.
#
# THE FOUR SHAPES, each read from a segment of the list built below:
#   - 'git push' to the branch -- the next paragraph;
#   - 'gh pr create' or 'gh pr edit' whose base ('--base', '--base=', '-B', '-Bvalue') is the branch,
#     in any quoting, with or without 'refs/heads/', or is a value the shell still expands;
#   - 'gh api' with a writing method -- an explicit POST, PUT, PATCH or DELETE, or the implicit POST that
#     -f, -F, --field, --raw-field or --input make when no method is given (an explicit GET stays a read)
#     -- whose endpoint is 'git/refs/heads/<branch>' or 'branches/<branch>' (any sub-path: /rename,
#     /protection), or one of whose fields 'ref=', 'base=', 'branch=' or 'new_name=' names the branch
#     (a 'git/refs' create, a 'merges' call, a pull request's base, a rename). A body read from --input
#     cannot be seen, so a body-carrying endpoint ('git/refs', 'merges', '/rename') with --input counts as
#     aimed, as does an endpoint or field value the shell expands;
#   - a LOCAL WRITE -- 'git commit', 'merge', 'cherry-pick', 'revert', 'am', 'rebase', 'pull' (it merges)
#     -- while HEAD is the branch. ONE plain 'git -C <dir>' is read in <dir>, because sessions use it
#     routinely; otherwise the same 'elsewhere' rule as the push reads it: a second or expanded '-C', a
#     '--git-dir', a directory change earlier in the command or a HEAD that cannot be read counts as
#     being on the branch, for these write subcommands only. Read-only git passes.
#
# WHAT COUNTS AS AIMED AT THE BRANCH, read from a segment whose git subcommand is 'push':
#   - a refspec whose destination is the branch: 'live', 'main:live', '+HEAD:refs/heads/live', ':live';
#   - a refspec this cannot read or that matches many branches: a glob, '$B', '$(...)', a backtick;
#   - '--all', '--branches' or '--mirror', or an abbreviation git accepts for one ('--mir');
#   - NO refspec, or a bare 'HEAD' or '@', where the checked-out branch is the deploy branch -- or where that
#     cannot be told: a 'git -C' or '--git-dir', a directory change earlier in the command, or a HEAD
#     that cannot be read. Fail towards checking, as everywhere else in this file.
# The comparison ignores case: on a case-insensitive file system 'Live' and 'live' are one ref.
#
# WHY A SECOND SEGMENT LIST. 'git' is in $TEXT_TOOLS, so the list rules 1 to 4 read never holds a
# segment led by git. Here git IS the subject, so the list is rebuilt without that one exemption; the
# heredoc, here-string and wrapper handling stay the lib's. A git segment that is not a push
# ('git commit -m "git push origin live"') is read by its subcommand position and passes.
#
# THE COST, STATED: 'cd sub && git push' and 'git -C x push' with no refspec need the marker (or an
# explicit refspec) in a repo that answers the seam, because which branch they push cannot be told.
#
# THE RESIDUAL LIMITS, STATED: a push from inside a script file, a git alias or a remote.<name>.push
# config that maps a push onto the branch (an alias given with 'git -c' on the line itself IS caught),
# a seam answer that is not a plain branch name (it switches the rule off as unanswered, silently --
# the live id's placeholder precedent, and sync-main refuses such a value loudly), and the
# hooks.json fail-closed path, which refuses only a payload naming a Shopify theme -- that wrapper
# cannot know the deploy branch, and widening it to every 'git push' would refuse ordinary pushes in
# every consumer on a machine where PowerShell will not start.
# HEAD IS READ WHERE THE COMMAND STARTS -- the payload's cwd, which for a worktree lane is the lane and
# not the project root -- and from the project root only when the payload carries no cwd.
function Get-CurrentBranchName([string]$Dir) {
    $where = $repoRoot
    if ($hookPayload -and $hookPayload.Cwd -and (Test-Path -LiteralPath $hookPayload.Cwd -PathType Container)) { $where = $hookPayload.Cwd }
    # A 'git -C <dir>' write is read where it lands (#4329): <dir> resolved against the same start point.
    if ($Dir) {
        $target = if ([System.IO.Path]::IsPathRooted($Dir)) { $Dir } else { Join-Path $where $Dir }
        if (-not (Test-Path -LiteralPath $target -PathType Container)) { return $null }
        $where = $target
    }
    try {
        $out = & git -C $where symbolic-ref --short -q HEAD 2>$null
        if ($LASTEXITCODE -ne 0) { return $null }
        return ([string]($out | Select-Object -First 1)).Trim()
    } catch { return $null }
}

function Test-PushTargetsDeployBranch([string]$Segment, [bool]$ChangesDir) {
    # EVERY quote character goes, not only the ends: the shell drops them too, so main:"live" and
    # main:li"v"e both reach git as main:live.
    $tokens = @([regex]::Matches($Segment, '"[^"]*"|''[^'']*''|\S+') | ForEach-Object { $_.Value -replace '["'']', '' })
    # GIT IS FOUND WHEREVER IT STANDS, not only as the leading word: '& git', 'env git', 'command git',
    # 'sudo git' and a quoted path to git.exe are all git. A text tool leading the segment was already
    # dropped by Get-GuardSegments, so reading wider here only refuses more.
    $i = 0
    while ($i -lt $tokens.Count -and (($tokens[$i] -replace '.*[\\/]', '') -replace '\.exe$', '').ToLower() -ne 'git') { $i++ }
    if ($i -ge $tokens.Count) { return $false }
    $i++
    $elsewhere = $ChangesDir
    while ($i -lt $tokens.Count -and $tokens[$i].StartsWith('-')) {
        $t = $tokens[$i]
        # -ceq, because PowerShell's -eq ignores case and '-c key=value' does not move the repo.
        if ($t -ceq '-C' -or $t -match '^--(git-dir|work-tree)') { $elsewhere = $true }
        # An alias defined on the command line ('git -c alias.p=push p origin live') hides the
        # subcommand, so it counts as aimed at the branch.
        if ($t -ceq '-c' -and ($i + 1) -lt $tokens.Count -and $tokens[$i + 1] -match '^(?i)alias\.') { return $true }
        if ($t -in @('-C', '-c', '--git-dir', '--work-tree', '--namespace')) { $i += 2; continue }
        $i++
    }
    if ($i -ge $tokens.Count -or $tokens[$i].ToLower() -ne 'push') { return $false }

    $positional = @()
    for ($j = $i + 1; $j -lt $tokens.Count; $j++) {
        $t = $tokens[$j]
        if ($t.StartsWith('#')) { break }
        # git accepts an unambiguous abbreviation, so '--mir' is '--mirror'. Four characters is the
        # floor because '--a' is ambiguous with '--atomic' and git refuses it.
        if ($t.Length -ge 4 -and @('--all', '--branches', '--mirror' | Where-Object { $_.StartsWith($t.ToLower()) }).Count -gt 0) { return $true }
        if ($t -in @('-o', '--push-option', '--receive-pack', '--exec', '--repo')) { $j++; continue }
        if ($t.StartsWith('-')) { continue }
        $positional += $t
    }

    $deploy = $DEPLOY_BRANCH.ToLower()
    $refspecs = @($positional | Select-Object -Skip 1)
    $needsHead = $refspecs.Count -eq 0
    foreach ($r in $refspecs) {
        # A refspec the shell still has to expand ($B, $(...), a backtick) cannot be read from here, and
        # a glob destination pushes every branch it matches: both count as aimed at the deploy branch.
        if ($r -match '[$`()*]') { return $true }
        $spec = $r.TrimStart('+')
        if ($spec -ceq 'HEAD' -or $spec -eq '@') { $needsHead = $true; continue }
        $dst = if ($spec.Contains(':')) { $spec.Substring($spec.LastIndexOf(':') + 1) } else { $spec }
        # git resolves 'heads/live' to refs/heads/live too, so both prefixes are optional.
        if (($dst -replace '^(refs/)?heads/', '').ToLower() -eq $deploy) { return $true }
    }
    if (-not $needsHead) { return $false }
    if ($elsewhere) { return $true }
    $head = Get-CurrentBranchName
    if (-not $head) { return $true }
    return ($head.ToLower() -eq $deploy)
}

# THE OTHER THREE SHAPES (#4329) READ THE SAME TOKENS THE SAME WAY: every quote character dropped, a '#'
# token ending the arguments, the program found wherever it stands in the segment.
function Get-SegmentTokens([string]$Segment) {
    return @([regex]::Matches($Segment, '"[^"]*"|''[^'']*''|\S+') | ForEach-Object { $_.Value -replace '["'']', '' })
}

# THE ARGUMENTS AFTER THE FIRST TOKEN THAT IS THE NAMED PROGRAM ('git', 'gh'; a path or '.exe' still counts),
# up to a '#' comment. $null when the program is not in the segment.
function Get-ProgramArguments([string[]]$Tokens, [string]$Program) {
    $i = 0
    while ($i -lt $Tokens.Count -and (($Tokens[$i] -replace '.*[\\/]', '') -replace '\.exe$', '').ToLower() -ne $Program) { $i++ }
    if ($i -ge $Tokens.Count) { return $null }
    $args2 = @()
    for ($j = $i + 1; $j -lt $Tokens.Count; $j++) {
        if ($Tokens[$j].StartsWith('#')) { break }
        $args2 += $Tokens[$j]
    }
    return , $args2
}

# A VALUE NAMES THE DEPLOY BRANCH when, with 'refs/heads/' or 'heads/' dropped, it equals it ignoring case,
# or when the shell still has to expand it ($B, $(...), a backtick), which cannot be read from here.
function Test-ValueNamesDeployBranch([string]$Value) {
    if ($Value -match '[$`()]') { return $true }
    return (($Value.Trim() -replace '^(refs/)?heads/', '').ToLower() -eq $DEPLOY_BRANCH.ToLower())
}

# 'gh pr create' / 'gh pr edit' whose base is the deploy branch: --base v, --base=v, -B v, -Bv, -B=v.
function Test-PrBaseIsDeployBranch([string[]]$Tokens) {
    $a = Get-ProgramArguments $Tokens 'gh'
    if ($null -eq $a) { return $false }
    $pos = @($a | Where-Object { -not $_.StartsWith('-') } | Select-Object -First 3)
    $isPr = $false
    for ($k = 0; $k -lt $pos.Count - 1; $k++) {
        if ($pos[$k].ToLower() -eq 'pr') { $isPr = $pos[$k + 1].ToLower() -in @('create', 'edit'); break }
    }
    if (-not $isPr) { return $false }
    for ($j = 0; $j -lt $a.Count; $j++) {
        $t = $a[$j]
        $value = $null
        if ($t -match '^(?i)--base=(.*)$') { $value = $Matches[1] }
        elseif ($t -ceq '-B' -or $t -ieq '--base') { if ($j + 1 -lt $a.Count) { $value = $a[$j + 1]; $j++ } }
        elseif ($t -cmatch '^-B=?(.+)$') { $value = $Matches[1] }
        if ($null -ne $value -and (Test-ValueNamesDeployBranch $value)) { return $true }
    }
    return $false
}

# 'gh api' with a WRITING method whose endpoint or fields name the deploy branch.
function Test-ApiWritesDeployBranch([string[]]$Tokens) {
    $a = Get-ProgramArguments $Tokens 'gh'
    if ($null -eq $a) { return $false }
    # 'gh' then 'api' as the first non-flag word (a global '-R repo' may stand between them).
    $k = 0
    while ($k -lt $a.Count -and $a[$k].StartsWith('-')) { $k++ }
    if ($k -ge $a.Count -or $a[$k].ToLower() -ne 'api') {
        if (-not ($a.Count -ge 3 -and $a[0] -ceq '-R' -and $a[2].ToLower() -eq 'api')) { return $false }
        $k = 2
    }
    $method = $null
    $hasField = $false
    $hasInput = $false
    $fields = @()
    $endpoint = $null
    $withValue = @('-H', '--header', '-q', '--jq', '-t', '--template', '--hostname', '--cache', '-p', '--preview', '-R', '--repo')
    for ($j = $k + 1; $j -lt $a.Count; $j++) {
        $t = $a[$j]
        if ($t -ceq '-X' -or $t -ieq '--method') { if ($j + 1 -lt $a.Count) { $method = $a[$j + 1]; $j++ }; continue }
        if ($t -match '^(?i)--method=(.*)$') { $method = $Matches[1]; continue }
        if ($t -cmatch '^-X=?(.+)$') { $method = $Matches[1]; continue }
        if ($t -ceq '-f' -or $t -ceq '-F' -or $t -ieq '--field' -or $t -ieq '--raw-field') {
            $hasField = $true
            if ($j + 1 -lt $a.Count) { $fields += $a[$j + 1]; $j++ }
            continue
        }
        if ($t -cmatch '^-[fF]=?(.+)$') { $hasField = $true; $fields += $Matches[1]; continue }
        if ($t -match '^(?i)--(field|raw-field)=(.*)$') { $hasField = $true; $fields += $Matches[2]; continue }
        if ($t -ieq '--input') { $hasInput = $true; if ($j + 1 -lt $a.Count) { $j++ }; continue }
        if ($t -match '^(?i)--input=') { $hasInput = $true; continue }
        if ($t -in $withValue) { $j++; continue }
        if ($t.StartsWith('-')) { continue }
        if ($null -eq $endpoint) { $endpoint = $t }
    }
    if ($null -eq $endpoint) { return $false }
    $writes = if ($method) { $method.ToUpper() -in @('POST', 'PUT', 'PATCH', 'DELETE') } else { $hasField -or $hasInput }
    if (-not $writes) { return $false }

    $d = [regex]::Escape($DEPLOY_BRANCH)
    $ep = ($endpoint -replace '^/+', '').ToLower()
    # An endpoint the shell still expands cannot be read: fail towards checking, as the push rule does.
    if ($ep -match '[$`()]') { return $true }
    if ($ep -match "(^|/)git/refs/heads/$d(/|\?|$)") { return $true }
    if ($ep -match "(^|/)branches/$d(/|\?|$)") { return $true }
    foreach ($f in $fields) {
        if ($f -match '^(?i)(ref|base|branch|new_name)=(.*)$' -and (Test-ValueNamesDeployBranch $Matches[2])) { return $true }
    }
    # A body read from --input cannot be seen, so the endpoints that carry the branch in it count as aimed.
    if ($hasInput -and $ep -match '(^|/)(git/refs|merges)(\?|$)|/rename(\?|$)') { return $true }
    return $false
}

# GIT, READ FOR A LOCAL WRITE: the subcommand (empty when an alias hides it) and whether the repo moved.
function Test-LocalWriteOnDeployBranch([string]$Segment, [bool]$ChangesDir) {
    $tokens = Get-SegmentTokens $Segment
    $i = 0
    while ($i -lt $tokens.Count -and (($tokens[$i] -replace '.*[\\/]', '') -replace '\.exe$', '').ToLower() -ne 'git') { $i++ }
    if ($i -ge $tokens.Count) { return $false }
    $i++
    $elsewhere = $ChangesDir
    $alias = $false
    # ONE plain 'git -C <dir>' is READ rather than refused: sessions reach for -C routinely, and the HEAD
    # in <dir> answers the question. A second -C, a --git-dir or --work-tree, or a value the shell still
    # expands cannot be placed, and stays 'elsewhere'.
    $cDirs = @()
    while ($i -lt $tokens.Count -and $tokens[$i].StartsWith('-')) {
        $t = $tokens[$i]
        if ($t -ceq '-C' -and ($i + 1) -lt $tokens.Count) { $cDirs += $tokens[$i + 1] }
        if ($t -match '^--(git-dir|work-tree)') { $elsewhere = $true }
        if ($t -ceq '-c' -and ($i + 1) -lt $tokens.Count -and $tokens[$i + 1] -match '^(?i)alias\.') { $alias = $true }
        if ($t -in @('-C', '-c', '--git-dir', '--work-tree', '--namespace')) { $i += 2; continue }
        $i++
    }
    $sub = if ($i -lt $tokens.Count -and -not $tokens[$i].StartsWith('#')) { $tokens[$i].ToLower() } else { '' }
    if (-not $alias -and $sub -notin @('commit', 'merge', 'cherry-pick', 'revert', 'am', 'rebase', 'pull')) { return $false }
    if ($cDirs.Count -gt 1 -or ($cDirs.Count -eq 1 -and $cDirs[0] -match '[$`()*]')) { $elsewhere = $true }
    if ($elsewhere) { return $true }
    $head = if ($cDirs.Count -eq 1) { Get-CurrentBranchName $cDirs[0] } else { Get-CurrentBranchName }
    if (-not $head) { return $true }
    return ($head.ToLower() -eq $DEPLOY_BRANCH.ToLower())
}

# DEGRADED (no lib), the payload is raw JSON and no segment is led by 'git', so the parse above cannot
# run. Failing towards checking then means any payload holding a 'git ... push' needs the marker.
# AND THE SAME FOR THE TWO GH ROUTES (#4329): a payload holding 'gh pr create|edit' with a base flag, or a
# 'gh api' that names the deploy branch, needs the marker while the segments cannot be read. The local
# writes are not read degraded: they need HEAD, and the push rule's degraded refusal is the precedent.
if ($DEPLOY_BRANCH -and -not $libLoaded -and -not $authorised) {
    $dEsc = [regex]::Escape($DEPLOY_BRANCH)
    if ($cmd -match '(?i)\bgh\b.*?\bpr\s+(create|edit)\b.*?(--base\b|(?-i:-B))') {
        Deny "a 'gh pr create' or 'gh pr edit' with a base is blocked while this guard runs degraded: this repo's live theme deploys from '$DEPLOY_BRANCH', and without command-guard-lib.ps1 the base cannot be read. Reinstall or update the dkj-specialists-shopify plugin, or add the marker '# $MARKER' if this IS the deliberate promotion."
    }
    if ($cmd -match '(?i)\bgh\b.*?\bapi\b' -and $cmd -match "(?i)(?<![A-Za-z0-9._-])$dEsc(?![A-Za-z0-9._-])") {
        Deny "a 'gh api' call naming '$DEPLOY_BRANCH' is blocked while this guard runs degraded: this repo's live theme deploys from that branch, and without command-guard-lib.ps1 the method and target cannot be read. Reinstall or update the dkj-specialists-shopify plugin, or add the marker '# $MARKER' if this IS the deliberate call."
    }
}

if ($DEPLOY_BRANCH -and -not $libLoaded -and $cmd -match '(?i)\bgit\b[^\r\n]*\bpush\b' -and -not $authorised) {
    Deny "a 'git push' is blocked while this guard runs degraded: this repo's live theme deploys from '$DEPLOY_BRANCH', and without command-guard-lib.ps1 the push target cannot be read. Reinstall or update the dkj-specialists-shopify plugin, or add the marker '# $MARKER' if this IS the deliberate direct push."
}

if ($DEPLOY_BRANCH -and $libLoaded) {
    $gitSegments = Get-GuardSegments -Command $cmd -TextTools @($TEXT_TOOLS | Where-Object { $_ -ne 'git' })
    $changesDir = $cmd -match '(^|[\s;&|(])(cd|pushd|set-location|sl|chdir)\s'
    foreach ($segment in $gitSegments) {
        if ($segment -notmatch '(?i)\bpush\b') { continue }
        if (-not (Test-PushTargetsDeployBranch $segment $changesDir)) { continue }
        if ($authorised) {
            [Console]::Error.WriteLine("guard-live-theme: push to the deploy branch '$DEPLOY_BRANCH' allowed (authorisation marker present).")
            continue
        }
        Deny "a 'git push' to '$DEPLOY_BRANCH' is blocked: this repo's live theme deploys from that branch (Get-ShopifyLiveDeployBranch), so the push IS a live deploy, made around the promotion PR the deploy ruleset requires. Promote through that PR instead. If this IS the deliberate direct push this repo's own rules describe, add the marker '# $MARKER' to this exact command."
    }

    # THE OTHER THREE ROUTES (#4329), over the same segment list: gh segments are in it too, because
    # 'gh' is not a text tool. Each is refused unless the one live-push marker is on the command.
    foreach ($segment in $gitSegments) {
        if (-not $segment.Trim()) { continue }
        $tokens = Get-SegmentTokens $segment
        $route = $null
        if (Test-PrBaseIsDeployBranch $tokens) {
            $route = "a 'gh pr create' or 'gh pr edit' with base '$DEPLOY_BRANCH' is blocked: this repo's live theme deploys from that branch (Get-ShopifyLiveDeployBranch), so opening or retargeting a pull request onto it is the first half of a live deploy."
        } elseif (Test-ApiWritesDeployBranch $tokens) {
            $route = "a writing 'gh api' call on '$DEPLOY_BRANCH' is blocked: this repo's live theme deploys from that branch (Get-ShopifyLiveDeployBranch), so creating, moving, renaming, protecting or merging into it through the API is a live deploy."
        } elseif ($segment -match '(?i)\b(commit|merge|cherry-pick|revert|am|rebase|pull)\b' -and (Test-LocalWriteOnDeployBranch $segment $changesDir)) {
            $route = "a local write (commit, merge, cherry-pick, revert, am, rebase or pull) is blocked while '$DEPLOY_BRANCH' is checked out, or while that cannot be told (git -C, --git-dir, a directory change, an unreadable HEAD): this repo's live theme deploys from that branch (Get-ShopifyLiveDeployBranch), so a commit made on it is a live deploy once pushed."
        }
        if (-not $route) { continue }
        if ($authorised) {
            [Console]::Error.WriteLine("guard-live-theme: route onto the deploy branch '$DEPLOY_BRANCH' allowed (authorisation marker present).")
            continue
        }
        Deny "$route Promotion is a live deploy, whichever route it takes. If this IS the deliberate promotion this repo's own rules describe, add the marker '# $MARKER' to this exact command."
    }
}

# --- Rule 6: the go-live command (#4402) -------------------------------------------------------------
# go-live.ps1 (dkj-repo-workflow-bwj) runs release day end to end: it opens and merges the promotion PR,
# runs the app deploy, cuts the release and sweeps the spent previews. Every one of those acts happens
# INSIDE the script, where this guard cannot see -- so the script's own command line is the one place the authorisation can be read,
# and it is read here. The owner's decision on #4402 (November 23, 2026): ONE marker on the go-live line
# authorises the whole chain for one release, visibly, in the transcript. Without it the line is refused,
# in every repo, because the chain it starts is a live deploy whether the store pushes or promotes.
#
# WHAT COUNTS: a segment that names 'go-live.ps1' as a word -- a path ending in it, quoted or not, run by
# 'powershell -File', '&', a bare call, a comma-joined argument list, or followed by the dot or space
# Windows strips. A text tool leading the segment (cat, grep, Get-Content) is handling the name, and passes,
# as do heredoc and here-string bodies. Degraded, the whole payload is the segment: towards checking.
#
# THREE HOLES THE TEXT-TOOL EXEMPTION WOULD OPEN, closed here (Sebastian's review of #4402):
#   - a command substitution inside a text-tool segment RUNS: 'echo $(... go-live.ps1 ...)', a backtick
#     pair or '<(...)'. So the name inside one, anywhere in the stripped command, is matched too;
#   - git can run a program through an alias ('git -c alias.x="!powershell -File go-live.ps1" x',
#     'git config alias.g ...'), so 'git' is NOT exempt for this rule -- the list rule 5 reads, which
#     drops it -- and a git segment naming the file passes only under a read-or-stage subcommand
#     ($GO_LIVE_GIT_READS) with no alias on the line.
#
# THE RESIDUAL LIMITS, STATED: a script path held in a variable or assembled from parts ('& $p',
# '"go-"+"live.ps1"'), an -EncodedCommand, and a renamed copy of the script never show the name -- the same
# limit rule 3 states for a command in a variable. A copy is the one a string match cannot close at all.
$GO_LIVE_NAME = '(?i)(^|[\s\\/"''&(=,+`])go-live\.ps1(?=$|[\s"'';)|&,.*`])'
$GO_LIVE_GIT_READS = @('add', 'rm', 'mv', 'log', 'diff', 'show', 'status', 'blame', 'grep', 'commit', 'restore', 'checkout', 'ls-files', 'cat-file', 'stash')
$goLiveSegments = if ($libLoaded) { Get-GuardSegments -Command $cmd -TextTools @($TEXT_TOOLS | Where-Object { $_ -ne 'git' }) } else { $segments }
$goLiveHits = @()
foreach ($segment in $goLiveSegments) {
    if ($segment -notmatch $GO_LIVE_NAME) { continue }
    if ($libLoaded) {
        $t = Get-SegmentTokens $segment
        $lead = if ($t.Count -gt 0) { (($t[0] -replace '.*[\\/]', '') -replace '\.exe$', '').ToLower() } else { '' }
        if ($lead -eq 'git' -and $segment -notmatch '(?i)alias\.') {
            $k = 1
            while ($k -lt $t.Count -and $t[$k].StartsWith('-')) { if ($t[$k] -in @('-C', '-c', '--git-dir', '--work-tree')) { $k += 2 } else { $k++ } }
            if ($k -lt $t.Count -and $t[$k].ToLower() -in $GO_LIVE_GIT_READS) { continue }
        }
    }
    $goLiveHits += $segment
}
if ($scan -match '(?i)\$\([^)]*go-live\.ps1|<\([^)]*go-live\.ps1|`[^`\r\n]*go-live\.ps1[^`\r\n]*`') { $goLiveHits += 'substitution' }
# THE MARKER IS NOT THE LAST WORD HERE (#4436). It is a shell comment, so the session can compose it
# itself, and on this one line it authorises several outward acts at once. So an authorised go-live is
# not allowed but ASKED: Exit-Allow returns permissionDecision 'ask' and Claude Code puts the line to
# the person. The marker stays required -- without it the line is refused before anybody is asked.
# Rules 3 and 5 keep marker-only: each authorises one push or one promotion the transcript shows.
if ($goLiveHits.Count -gt 0 -and $authorised) {
    [Console]::Error.WriteLine('guard-live-theme: go-live carries the marker -- asking the person before it runs (#4436).')
    $script:GoLiveAsk = "go-live takes this release live end to end: it opens and merges the promotion PR, deploys the app or holds it as the line says, cuts the release, and sweeps this repo's spent preview themes (deleting them where the repo answers Get-ShopifyThemeDeleteMarker, #5085). The marker on the line is a comment the session can write itself, so confirm here that you, the owner, want this release live now (#4436)."
} elseif ($goLiveHits.Count -gt 0) {
    Deny "the go-live command is blocked: it takes a release live end to end -- the promotion PR opened and merged, the app deployed or held, the release cut, the spent previews swept -- and none of those steps can be seen by this guard once the script runs. The owner's word for this release is the marker '# $MARKER' on this exact command line, together with -AppDeploy or -SkipAppDeploy."
}

# --- Rule 3's second half: an authorised live push carries only what the trunk holds (#3758) -------
# THE MARKER SAYS SOMEBODY MEANT TO PUSH TO LIVE. IT NEVER SAID WHAT. Until #3758 the marker was the whole
# authorisation, and nothing read which files the push carried. Measured in a consumer on October 26, 2026:
# two pull requests that had NOT been merged went to live with '--only' and the marker, 8 and 15 files plus
# 5 templates deleted on live. Live then held work the trunk did not, the next pre-task sync refused on 24
# paths, and any later push of those paths from the trunk would have reverted it without a word. The rule
# the consumers already wrote in prose -- a live push is the last step, and only of merged work -- is what
# this half holds in code. The owner's ruling on that report: enforce merged-only here, and add NO account
# check, which would be only as strong as 'gh auth' and the account in that measurement was an owner's.
#
# CONTENT, NOT THE CHECKED-OUT BRANCH. A push from a work branch whose files equal the trunk's is harmless,
# and a push from the trunk with an uncommitted edit is not. Comparing what is pushed catches both.
#
#   --only <file>    each named file must hold what origin/<trunk> holds at that path. A file absent from
#                    the checkout is a DELETION on live (the CLI removes it, which is how live-preflight's
#                    deletion command works), so it must be absent from origin/<trunk> as well.
#   no --only        the whole theme root goes: it must be clean (nothing modified, nothing untracked) and
#                    its commit must hold what origin/<trunk> holds under that root.
#
# LINE ENDINGS ARE NOT A DIFFERENCE, read the way sync-main reads them (sync-rules.ps1, the same pair of
# ids): a file passes when its raw blob id OR its CR-stripped blob id is the trunk's -- and failing both,
# when 'git hash-object' (which applies the repo's own autocrlf and eol attributes) gives the trunk's id.
#
# WHAT IT CANNOT READ, IT REFUSES, because the direction this file fails in is checking: a pattern in
# --only (name each file instead), a value the shell still expands, a directory change earlier in the
# command, '--environment' (shopify.theme.toml can set the files and the root), a SHOPIFY_FLAG_ONLY,
# _PATH or _ENVIRONMENT on the line, a checkout with no origin/<trunk> (fetch first: a stale ref can only
# refuse more, never less), and a degraded run without command-guard-lib.ps1.
#
# THE RESIDUAL LIMITS, STATED: a SHOPIFY_FLAG_* exported by an earlier command is invisible here, as it is
# to rule 4; files git ignores are pushed by the CLI and not compared; and a Git-connected live theme deploys by promotion, which rule 5 gates, not by this push.
function Format-GuardPath([string]$Value) { return ($Value -replace '[\x00-\x1F\x7F]', '?') }

function Invoke-GuardGit {
    param([string]$Dir, [string[]]$Arguments)
    $ErrorActionPreference = 'Continue'
    try {
        $out = & git -C $Dir @Arguments 2>$null
        return @{ Ok = ($LASTEXITCODE -eq 0); Lines = @($out | ForEach-Object { [string]$_ }) }
    } catch { return @{ Ok = $false; Lines = @() } }
}

function Get-LivePushTrunkProblems([string]$Segment) {
    if (-not $libLoaded) { return @('this guard is running degraded (no command-guard-lib.ps1), so which files the push carries cannot be read. Reinstall or update the dkj-specialists-shopify plugin.') }
    if (-not $TRUNK) { return @("this repo's Get-TrunkBranchName answer is not a plain branch name, so there is no trunk to compare the push with.") }
    try { . (Join-Path $PSScriptRoot '..\scripts\lib\sync-rules.ps1') } catch {
        return @('sync-rules.ps1 could not be loaded beside this hook, so the pushed files cannot be compared with the trunk. Reinstall or update the dkj-specialists-shopify plugin.')
    }
    # Wider than rule 4's test on purpose: Push-Location, and 'cd..' or 'cd;' with no space, move the push too.
    if ($cmd -match '(?i)(^|[\s;&|(])(cd|pushd|popd|chdir|sl|set-location|push-location|pop-location)($|[\s;&|.\\/])') { return @('the command changes directory before the push, so which files it reads cannot be placed. Run the push from the theme checkout itself.') }
    if ($cmd -match '(?i)SHOPIFY_FLAG_(ONLY|PATH|ENVIRONMENT)') { return @('a SHOPIFY_FLAG_ONLY, _PATH or _ENVIRONMENT on the line sets what the push carries out of sight of this guard. Spell it as flags on the push instead.') }
    if ($Segment -notmatch '(?i)shopify\s+theme[\s:]+push(.*)$') { return @('the push could not be read.') }
    $tokens = @([regex]::Matches($Matches[1], '"[^"]*"|''[^'']*''|\S+') | ForEach-Object { $_.Value })

    $only = @()
    $path = $null
    for ($i = 0; $i -lt $tokens.Count; $i++) {
        if ($tokens[$i].StartsWith('#')) { break }
        # SHELL SYNTAX IS NOT AN ARGUMENT OF THE PUSH (#4405). A trailing '2>&1 | tail -15' reached the
        # bare-word arm below as two pushed files, and '2>&1' then made Test-Path THROW ("illegal characters
        # in path"), so the guard crashed instead of judging. A control operator ends the push's own words;
        # a redirection is skipped, together with its target when that stands as the next word. Only an
        # UNQUOTED token is shell syntax -- a quoted '>' is a value, and the --only loop refuses it by name.
        if ($tokens[$i] -match '^(\|\|?|&&?|;)$') { break }
        if ($tokens[$i] -match '^(\d*|&)(>>?|<)$') { $i++; continue }
        if ($tokens[$i] -match '^(\d*|&)(>>?|<)[^"'']') { continue }
        if ($tokens[$i] -match '[$`]') { return @("'$(Format-GuardPath $tokens[$i])' is expanded by the shell, so what it names cannot be read from here. Name each file literally.") }
        $t = $tokens[$i] -replace '["'']', ''
        $name = $t
        $value = $null
        # '-o=<file>' as well as '--only=<file>': a short flag left unsplit would be skipped, unread.
        if ($t -match '^(--?[A-Za-z-]+)=(.*)$') { $name = $Matches[1]; $value = $Matches[2] }
        $isOnly = ($name -ceq '-o') -or ($name -eq '--only')
        $isPath = $name -eq '--path'
        # A BARE WORD IS READ AS A PUSHED FILE (review of #3758). --only is a multiple-value flag, and
        # oclif can take every following bare word as one more value, so '--only a b' may push b too.
        # Only the flags known to take ONE value consume the next word; any other bare word is compared
        # with the trunk, which can only refuse more.
        if (-not $t.StartsWith('-')) { $only += $t; continue }
        if ($null -eq $value -and $name -cin @('--store', '-s', '--theme', '-t', '--password', '--development-context', '--listing', '--ignore', '-x')) { $i++; continue }
        if (($name -ceq '-e') -or ($name -eq '--environment') -or ($name -cmatch '^-[A-Za-z]{2,}$' -and $name -cmatch '[oe]')) {
            return @("'$(Format-GuardPath $name)' loads or combines flags this guard cannot read -- an environment in shopify.theme.toml can name the files and the root. Spell the push out with --only per file.")
        }
        if (-not ($isOnly -or $isPath)) { continue }
        if ($null -eq $value) {
            $i++
            if ($i -ge $tokens.Count -or $tokens[$i].StartsWith('#')) { return @("$name is given without a value.") }
            if ($tokens[$i] -match '[$`]') { return @("'$(Format-GuardPath $tokens[$i])' is expanded by the shell, so what it names cannot be read from here. Name each file literally.") }
            $value = $tokens[$i] -replace '["'']', ''
        }
        if ($isOnly) { $only += $value } else { $path = $value }
    }

    $base = $repoRoot
    if ($hookPayload -and $hookPayload.Cwd -and (Test-Path -LiteralPath $hookPayload.Cwd -PathType Container)) { $base = $hookPayload.Cwd }
    if ($null -ne $path) {
        if (-not $path) { return @('--path is given without a directory.') }
        $base = if ([System.IO.Path]::IsPathRooted($path)) { $path } else { Join-Path $base $path }
        if (-not (Test-Path -LiteralPath $base -PathType Container)) { return @("--path '$(Format-GuardPath $path)' is not a directory this guard can find.") }
    }
    $ref = "refs/remotes/origin/$TRUNK"
    $inside = Invoke-GuardGit $base @('rev-parse', '--is-inside-work-tree')
    if (-not $inside.Ok -or $inside.Lines.Count -eq 0 -or $inside.Lines[0].Trim() -ne 'true') { return @('the theme root is not inside a git checkout, so there is no trunk to compare the push with.') }
    if (-not (Invoke-GuardGit $base @('rev-parse', '--verify', '-q', "$ref^{commit}")).Ok) {
        return @("origin/$TRUNK is not known in this checkout. Run 'git fetch origin' and try again.")
    }

    $problems = @()
    if ($only.Count -eq 0) {
        # THE WHOLE THEME ROOT. Nothing uncommitted under it, and its commit equal to the trunk under it.
        $status = Invoke-GuardGit $base @('-c', 'core.quotePath=true', 'status', '--porcelain', '--untracked-files=all', '--', '.')
        $diff = Invoke-GuardGit $base @('-c', 'core.quotePath=true', 'diff', '--name-only', $ref, 'HEAD', '--', '.')
        # assume-unchanged (lowercase tag) and skip-worktree ('S') hide a changed file from status.
        $flags = Invoke-GuardGit $base @('-c', 'core.quotePath=true', 'ls-files', '-v', '--', '.')
        if (-not $status.Ok -or -not $diff.Ok -or -not $flags.Ok) { return @("the theme root could not be compared with origin/$TRUNK.") }
        foreach ($l in $flags.Lines) { if ($l -cmatch '^([a-z]|S) (.+)$') { $problems += "$(Format-GuardPath $Matches[2]): marked assume-unchanged or skip-worktree, so git cannot say what it holds" } }
        foreach ($l in $status.Lines) { if ($l.Length -gt 3) { $problems += "$(Format-GuardPath $l.Substring(3)): not committed" } }
        foreach ($l in $diff.Lines) { if ($l.Trim()) { $problems += "$(Format-GuardPath $l): this commit holds it differently from origin/$TRUNK" } }
        return $problems
    }

    foreach ($value in $only) {
        $p = ($value -replace '\\', '/').Trim()
        while ($p.StartsWith('./')) { $p = $p.Substring(2) }
        $shown = Format-GuardPath $p
        if (-not $p) { $problems += 'an empty --only value'; continue }
        # NON-ASCII IS REFUSED: Windows PowerShell 5.1 hands a native argument over in the ANSI code page, so
        # git may look up a different name, find nothing, and read a deletion of merged work as harmless.
        if ($p -match '[^\x20-\x7E]') { $problems += "${shown}: a name outside ASCII, which cannot be handed to git unchanged from here"; continue }
        if ($p -match '[*?\[\]{}!,]') { $problems += "${shown}: a pattern, not a file -- name each file so each can be compared"; continue }
        if ($p.StartsWith('/') -or $p -match '^[A-Za-z]:' -or @($p -split '/') -contains '..') { $problems += "${shown}: outside the theme root"; continue }
        # REFUSED BY NAME BEFORE Test-Path, which throws on these rather than answering (#4405).
        if ($p.IndexOfAny([System.IO.Path]::GetInvalidPathChars()) -ge 0) { $problems += "${shown}: a character no file name can hold here (one of < > | `" or a control character)"; continue }
        $file = Join-Path $base $p
        if (Test-Path -LiteralPath $file -PathType Container) { $problems += "${shown}: a directory -- name each file so each can be compared"; continue }
        $tree = Invoke-GuardGit $base @('--literal-pathspecs', 'ls-tree', $ref, '--', $p)
        if (-not $tree.Ok) { $problems += "${shown}: could not be looked up on origin/$TRUNK"; continue }
        $entry = $null
        foreach ($l in $tree.Lines) { if ($l -match '^\d+ (\w+) ([0-9a-f]{40,64})\t') { $entry = @{ Type = $Matches[1]; Id = $Matches[2] }; break } }
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
            # A DELETION ON LIVE: the CLI removes a named file the checkout does not have.
            if ($entry) { $problems += "${shown}: absent here but present on origin/$TRUNK, so this push would DELETE merged work from live" }
            continue
        }
        if (-not $entry) { $problems += "${shown}: not on origin/$TRUNK"; continue }
        if ($entry.Type -ne 'blob') { $problems += "${shown}: not a file on origin/$TRUNK"; continue }
        try { $bytes = [System.IO.File]::ReadAllBytes($file) } catch { $problems += "${shown}: could not be read"; continue }
        if ((Get-GitRawBlobId -Bytes $bytes) -eq $entry.Id) { continue }
        if ((Get-GitRawBlobId -Bytes (Get-CrStrippedBytes -Bytes $bytes)) -eq $entry.Id) { continue }
        $clean = Invoke-GuardGit $base @('hash-object', '--', $p)
        if ($clean.Ok -and $clean.Lines.Count -gt 0 -and $clean.Lines[0].Trim() -eq $entry.Id) { continue }
        $problems += "${shown}: differs from origin/$TRUNK"
    }
    return $problems
}

foreach ($segment in $segments) {
    if (-not $segment.Trim()) { continue }

    $lc = $segment.ToLower()

    # '[\s:]+' AND NOT '\s+': the CLI also takes the oclif topic form, 'theme:publish', and before #2881
    # none of these patterns matched it.
    if ($lc -match 'shopify\s+theme[\s:]+publish') {
        Deny "a theme publish is never allowed from here. Publishing makes a theme the live customer-facing theme, and that is the store owner's own keystroke rather than something a session decides -- run it yourself if that is what you want. Before a publish that makes a different theme live, the carry-theme-translations skill carries the per-theme content translations over and verifies them: they are not in git, so the incoming theme lacks them until then."
    }

    if ($lc -match 'shopify\s+theme[\s:]+delete') {
        # THE LIVE THEME IS NEVER DELETABLE, marker or not, and this check comes FIRST so no
        # authorisation path can reach past it. Shopify itself refuses to delete a published theme, so
        # this is belt-and-braces -- and it is worth the two lines precisely because it is the one
        # outcome nothing else in this file could undo.
        if ($LIVE_ID -and $lc.Contains($LIVE_ID.ToLower())) {
            Deny "delete aimed at the LIVE theme ($LIVE_ID) is refused unconditionally -- no marker authorises this one. If the intent was a spent preview theme, check the id against 'shopify theme list'."
        }

        if ($DELETE_MARKER) {
            if ($deleteAuthorised) {
                [Console]::Error.WriteLine("guard-live-theme: theme delete allowed (delete marker present).")
                Exit-Allow
            }
            Deny "a theme delete needs this repo's own authorisation. Confirm the theme is spent -- its work merged and, if it was ever pushed, already live -- then add the marker '# $DELETE_MARKER' to this exact command. The live theme is refused even with it."
        }

        Deny "a theme delete is never allowed from here. What is deleted cannot be un-deleted, and whether a preview theme is really spent is a judgement rather than a cleanup step -- run the command yourself once you have confirmed nothing on it is still needed. (A repo that wants sessions to clear away their own spent preview themes can answer Get-ShopifyThemeDeleteMarker in scripts/repo-config.ps1; unanswered, this rule stays absolute.)"
    }

    if ($lc -match 'shopify\s+store[\s:]+execute') {
        if ($cmd -match '\$\(') {
            Deny "'shopify store execute' with a command substitution ('`$(...)') is refused: the query it builds cannot be read from here, so a theme mutation in it cannot be ruled out. Pass the query inline or in a --query-file."
        }
        $read = Get-StoreExecuteText $cmd
        if ($read.Unreadable.Count -gt 0) {
            Deny ("'shopify store execute' names a file this guard cannot read or cannot place (" + ($read.Unreadable -join ', ') + "), so a theme mutation in it cannot be ruled out. Run it without a directory change, from the directory the path is relative to, or pass the query inline.")
        }
        $t = $read.Text
        if ($t -match 'themepublish\b' -or $t -match 'role\s*:\s*"?main\b') {
            Deny "a themePublish through 'shopify store execute' is never allowed from here, for the reason 'shopify theme publish' is not: publishing makes a theme the live customer-facing theme, and that is the store owner's own act. Before it, the carry-theme-translations skill carries the per-theme content translations over to the incoming theme."
        }
        $namesLive = $LIVE_ID -and ($t -match "(?<!\d)$LIVE_ID(?!\d)")
        if ($t -match 'themedelete\b') {
            if ($namesLive) {
                Deny "a themeDelete aimed at the LIVE theme ($LIVE_ID) is refused unconditionally -- no marker authorises this one."
            }
            if (-not ($DELETE_MARKER -and $deleteAuthorised)) {
                Deny "a themeDelete through 'shopify store execute' follows the rule for 'shopify theme delete': refused unless this repo answers Get-ShopifyThemeDeleteMarker and the command carries that marker."
            }
        }
        # NO MARKER AUTHORISES THIS ONE (#3761). The marker lets a CLI live push through only because rule 3's
        # second half then holds every file it carries to origin/<trunk>. A write through the API carries its
        # content inline, so nothing can be held to the trunk, and the marker alone would let unmerged work
        # reach live. No documented flow needs this route: the deliberate live push is a CLI 'theme push',
        # which live-preflight composes.
        if ($t -match $THEME_WRITE) {
            $aimed = (-not $LIVE_ID) -or $namesLive
            if ($aimed) {
                $why = if ($LIVE_ID) { "it names the live theme ($LIVE_ID)" } else { "this repo has not said which theme is live (Get-ShopifyLiveThemeId), so a theme write cannot be told apart from a write to live" }
                Deny "an Admin GraphQL theme write through 'shopify store execute' is blocked: $why. No marker authorises a live write through the API, because its content is inline and cannot be held to the trunk (#3761). The deliberate live push is a CLI 'shopify theme push' of merged work -- live-preflight composes it."
            }
        }
    }

    # THE SHORT FLAGS COUNT TOO (#3613): '-a' is '--allow-live' and '-l' is '--live', and oclif lets
    # boolean short flags combine ('-la'). Measured: '-l -a' and '-t <live name> -a' both passed when
    # only the long spelling was read. The short-flag scan reads only the text AFTER 'theme push', and
    # only clusters of push's own boolean letters, because a wrapper's '-Command' carries an 'a' too.
    # Naming the live theme by NAME is caught through the '-a' it needs: no session can answer the
    # CLI's interactive live prompt, so a live push without '--allow-live'/'-a' cannot complete.
    $pushTail = if ($lc -match 'shopify\s+theme[\s:]+push(.*)$') { $Matches[1] } else { '' }
    $aimedAtLive = ($lc -match '--allow-live') -or ($LIVE_ID -and $lc.Contains($LIVE_ID.ToLower())) -or
        ($pushTail -match '(?<![\w-])--live(?![\w-])') -or
        ($pushTail -match '(?<![\w-])-[adjlnu]*[al][adjlnu]*(?![\w-])')
    if ($lc -match 'shopify\s+theme[\s:]+push' -and $aimedAtLive) {
        if ($authorised) {
            # CONTINUE, NOT EXIT (#3758): a second live push later in the same command is measured too.
            $problems = @(Get-LivePushTrunkProblems $segment)
            if ($problems.Count -gt 0) {
                $listed = @($problems | Select-Object -First 15 | ForEach-Object { "    - $_" })
                if ($problems.Count -gt 15) { $listed += "    ... and $($problems.Count - 15) more" }
                $trunkShown = if ($TRUNK) { "origin/$TRUNK" } else { 'the trunk' }
                Deny ("a live push is refused although it carries the marker: a live push only ever carries work already merged into the trunk, and this one would put on live what $trunkShown does not hold (#3758). Merge first, fetch, and push from a checkout that matches the trunk -- live-preflight composes that push:`n" + ($listed -join "`n"))
            }
            [Console]::Error.WriteLine("guard-live-theme: live push allowed (authorisation marker present, and every file it carries is what origin/$TRUNK holds).")
            continue
        }
        $idPart = if ($LIVE_ID) { "$LIVE_ID / --allow-live" } else { '--allow-live' }
        Deny "push to the live theme ($idPart) blocked. If this IS the deliberate live push this repo's own rules describe, add the marker '# $MARKER' to this exact command. Preview pushes and every form of pull are not blocked."
    }
}

Exit-Allow
