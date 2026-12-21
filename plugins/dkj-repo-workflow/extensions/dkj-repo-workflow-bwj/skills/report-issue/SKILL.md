---
name: report-issue
description: >-
  File a finding the BWJ way: a labelled GitHub issue first, then a colleague-facing Asana task for reach-label issues. Use whenever a real finding will change a file in a BWJ repo.
---

# report-issue -- the BWJ GitHub-first, Asana-mirrored filing procedure

This skill has **no script of its own** -- it is a procedure over `gh` and the Asana MCP, because the
colleague-facing translation is a judgement call, not a transform. **One of its rules is held by a hook
rather than by this page**: the reach-label gate in step 2 below. The full rule it implements is in
[`WORKFLOW-portable.md`](../../WORKFLOW-portable.md); this page is the steps.

## Before you start

- Confirm you are in a repo permitted to run this procedure: `git remote get-url origin` ends in
  `smartwatchbanden`, `xoxowildhearts`, `dkj-marketplace` or `phone-factory`, or in `dkj-claude-plugins`, the source repo's former name. It applies nowhere else. **Match the
  repo NAME, not the org** -- the two stores are no longer in one organisation (`smartwatchbanden`
  moved to `BWJ-Development` on September 7, 2026, its `BWJ-ecommerce` predecessor is archived, and
  there is no redirect), so a check written against an org path refuses in the live repo it was meant
  to serve. The third name is this plugin's own source repo, admitted by Dave on September 14, 2026,
  and the fourth is BWJ's Lightspeed store, admitted on October 2, 2026 (#2705); both decisions, and
  what they cost, are in [`adopt-dkj-repo-workflow-bwj`](../adopt-dkj-repo-workflow-bwj/SKILL.md) step 0.
- Confirm `gh auth status` is clean.
- Read `Get-AsanaWorkspaceGid` and `Get-AsanaProjectGid` from the repo's `scripts/repo-config.ps1`.
  If either is missing, run [`adopt-dkj-repo-workflow-bwj`](../adopt-dkj-repo-workflow-bwj/SKILL.md) first.
- Read `Get-AsanaIssueFieldGid` and `Get-AsanaTypeFieldGid` from the same file. Both are optional and
  default to `$null` -- a board carrying neither the `Github Issue` nor the `Github Type` custom
  field leaves them unset, and step 2 skips whichever one is missing.
- Read `Get-AsanaTypeOptionMap` from the same file, where `Get-AsanaTypeFieldGid` is answered -- the
  option NAME each kind label is written as on that board. Optional, and `$null` by default, which
  keeps the default names step 2 gives.
- Read `Get-AsanaPrioFieldGid` from the same file -- the GID of the board's `Prio-Score` number field
  (#4054). Optional, `$null` by default, and then step 2 sets no score.
- Read `Get-AsanaDefaultAssignee` from the same file too -- the user GID a task this procedure
  creates is assigned to, or `'me'` for whoever's session files it (#4728). Optional, `$null` by
  default, and then step 2 assigns nobody.
- Read `Get-AsanaReviewFollowers` from the same file too -- a hashtable keyed `seo`, `ux`, `cro`, each
  value one user GID or an array of them (#4442). Optional, `$null` by default, and then step 1 judges
  no area and step 2 adds no followers.
- Read **`Get-ReachLabel`** from the same file -- **the name GitHub stores for the reach label**, which
  every command below writes rather than a literal. Optional, and `minor` is the default since
  [#1870](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1870) -- which is a CHANGE of
  default, not a restatement of one: it was `tier-1` until then, so a store that has renamed nothing
  and answered nothing now types a label it does not have. Where the seam is answered, that answer is
  the name -- and reading it is not optional politeness: `gh issue create` **fails outright** on a
  label the repo does not have, atomically, so you get no issue at all rather than one without a label
  ([#1841](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1841)).
- Read **`Get-AsanaMirrorLabel`** from the same file -- the label that admits an issue to the board,
  where it is not the reach label ([#4665](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4665)).
  Optional: unanswered, it IS the reach label, which is every store. `dkj-marketplace` answers `bwj`,
  because there `minor` is the release tier and only issues concerning BWJ get a card. **Wherever this
  page says "the reach label" as the label that earns a card -- step 1's label, its `## Why` section, and
  step 2's gate -- read this seam's answer**; the hooks judge against it too.
- **Probe the BOARD, not the tool list.** Read the project `Get-AsanaProjectGid` names -- the same
  read step 2 makes for the section and the select-field options, only made earlier, so it costs no
  extra round trip and its answer carries forward. **Availability and authorization come apart:** a
  consumer can be registered, authenticated and answering, and still be bound to a *different
  workspace* than the one `Get-AsanaWorkspaceGid` names -- and then the tool list looks perfectly
  healthy while every call against this board returns `unauthorized`. A preflight that asks only
  whether the tools are there reports green for a connection that cannot do the job, and the session
  learns it from a failing `create task` in step 2, half way through the procedure the preflight
  exists to get ahead of.
- **A missing tool and an `unauthorized` board take the same branch: still do step 1, then stop with a
  clear note -- never skip the GitHub issue.** Say in that note that the consumer is authorized
  against the **wrong workspace**, because *available but unauthorized* reads to a session as a
  consumer it broke, whereas the remedy is a re-authorization against the workspace the seam names
  and is not something a session can do from here. Measured on a `smartwatchbanden` checkout,
  September 15, 2026 ([#2028](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2028)): both
  registered Asana consumers authenticated and both `Not Authorized` for the project the seam names,
  while a script over a personal `ASANA_PAT` read that same board fine -- so the consumer was bound to a
  different workspace than the token, and only the MCP was wrong.

## Step 1 -- the GitHub issue (always)

Apply the `dkj-specialists-alpha` filing bar in full: verify the finding still stands by reading the code, doc
or output behind it; search the tracker for a duplicate, closed issues included (`gh issue list --state all
--label awaiting-recurrences-first` and `--label awaiting-recurrences`: a parked recurrence may be closed as
not planned, and a match is reopened rather than filed beside); one subject per issue; state what you
measured versus inferred.

**Then the filing test -- will a file in this repo change because of it?** It is the act-only close
rule (#3059) asked at filing, and the reasoning is in
[`WORKFLOW-portable.md`](../../WORKFLOW-portable.md#1-github-first----github-is-the-source-of-truth)
([#4339](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4339)):

- **Yes, now** -- file it below.
- **Yes, after an act outside the repo or a decision somebody else owns** -- file it below **already
  parked**: add its `awaiting-*` label to the same create (`awaiting-action-external`,
  `awaiting-decision-client`, ...) and name the act or the decider in the body, so no sweep spends a
  turn finding out there is nothing to build yet.
- **No** -- stop: no GitHub issue. Where a colleague has to act or decide, that goes to them as an Asana
  task, outside this skill.

**Then ask whether it came from a colleague -- and search the board before you answer no** (#4477).
Where the request names a colleague as its requester, or quotes a task -- *"<colleague> asked for ..."*,
*"passed on by ..."*, *task "..."*, in whatever language -- a task most likely already exists, even when
nobody gave you its link. Search the board for it (the Asana MCP's `search_tasks`, on a distinctive phrase
from the request, in the project `Get-AsanaProjectGid` names) **before** the create:

- **Found** -- this is a ticket that came from Asana. File it with the task's link already in the body
  (`Asana: <task URL>` and `<!-- asana-task: <gid> -->`, as in step 3), with the reach label, and take
  step 2's *"On a ticket that came the other way"*: move that card, write the link on top of it and post
  the `created:` comment. Never a second task.
- **Not found** -- file it as a finding of your own, with the line `<!-- no-asana-task -->` in the body,
  which records that the search was made.

Measured in `smartwatchbanden`, November 25, 2026: #1567 named its requester and quoted the task, was filed
with no link, and the task -- the first hit of one search -- stayed in its inbox, so the requester would
have heard nothing at the close. **`hooks/guard-asana-origin.ps1` refuses** a `gh issue create` on a store
repo whose body names a requester or quotes a task while it carries neither the task's link nor
`<!-- no-asana-task -->`. A body it cannot read (on stdin, built at run time, a template) passes with a
warning, and an inbound issue on the plugin's source repo is not judged.

Then file it **classified** -- every label on the create itself, never left for a later pass:

```bash
gh issue create --repo <owner>/<repo> --title "<precise technical title>" --body "<full detail>" \
  --label <bug | feature | research> [--label "<reach label>"] [--label <awaiting-*>]
# gh prints the new issue's URL; its last segment is <n>
```

| what to set | how to decide it |
|---|---|
| the kind (`--label bug`, `--label feature` or `--label research`) | **always exactly one of the three** (#2783, #3006): **`feature`** for something new being added, **`bug`** for something that exists and has to change, **`research`** for research or a test a session carries out in the repo, which changes nothing on the store (a decision that is not ours is no issue: the filing test above). A doc finding is a `bug` or a `feature` -- a missing page is a `feature`, a wrong one a `bug`. A ticket that researches first and then builds is not `research`. There is no fourth kind and no `documentation` label |
| the reach label (`Get-ReachLabel`, default `minor`) | **only** where management or the commissioner would notice it. The test is whether that reader notices the **defect**, not whether the file renders to them: a customer-facing template with a developer-only defect is tier 0, and a build script whose breakage stops a release the business is waiting on is not. **A measured SEO defect on indexed live pages takes it** -- a missing or broken H1 or heading order, a wrong canonical, broken structured data, a page that cannot be indexed -- because the store's SEO team is the reader who notices it, and that team is named in the section (#4426). **In doubt, leave it off**, which holds for defects nobody outside development meets. Where you set it, the body carries the `## Why <reach label>` section below, which answers that test in words |

**`hooks/guard-kind-label.ps1` refuses** a `gh issue create` on a store repo that carries none, or
more than one, of the three kinds (#4197). Labels set in a template, the browser or an editor,
labels built at run time, or a repo it cannot name pass with a warning. An inbound issue on the plugin's
source repo is not judged. What slips through is listed by `closed-message-sessioncheck` at the next
session start, with its repair line (#4219).

**`hooks/guard-subject-label.ps1` refuses** a `gh issue create` on the plugin's source repo whose title
names `dkj-repo-workflow-bwj` while its labels lack `bwj`, and warns where only the body names it
(#5068): an issue concerning BWJ is filed here, so its Asana card exists from the start.

**The reach label comes with its reason, written into the body** (#4057). Wherever the label goes on,
the body carries this section, named after `Get-ReachLabel`'s answer:

```markdown
## Why minor
<who notices it -- management, the commissioner, or a customer they answer for -- and what they notice; one or two sentences>
```

"Visible on the storefront" alone does not pass: a customer-facing template with a developer-only defect
is tier 0. If you cannot name who notices the defect, that is the answer, and the label stays off.
**`hooks/guard-reach-reason.ps1` refuses** a `gh issue create` or `gh issue edit` that adds the reach
label on an admitted repo while the body the call leaves has no such section. It judges `--body` or
`--body-file` where the call passes one, and the issue's current body otherwise. Where it cannot read the
body, it lets the call through with a warning. What slips past it is named at the next session start:
`closed-message-sessioncheck` lists the open issues that carry the reach label with no such section
([#4230](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4230)).

**Where `Get-AsanaReviewFollowers` is answered, also judge the area here** (#4442), so step 2 uses it
one step old and never re-reads it. Zero, one or several apply; the finding touches:

- **`seo`** -- search, navigation, the home page, product or collection templates, page titles, meta,
  structured data, URLs or indexability.
- **`ux`** and **`cro`** -- checkout or cart flow, or something customer-facing met on every visit
  (the header, the home page, search, navigation). These usually come together.

It is a judgement, so it is not a label and no guard checks it. Where the seam is `$null`, judge nothing.

**Never set `CRO`.** That label was retired on October 7, 2026
([#2869](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2869)): an issue raised by the CRO
team gets the kind and the reach label like any other.

**Write it in English -- the title as much as the body.** Every consumer of `dkj-repo-workflow` runs this same
cycle, so the issue takes the workflow's language no matter which language the session is being spoken
to in; the title carries it furthest, into every list, every filter and every mirrored card. The
carve-out is a person's own words -- a request quoted from an Asana ticket stays as they wrote it. Both
halves are in
[`WORKFLOW-portable.md`](../../WORKFLOW-portable.md#1-github-first----github-is-the-source-of-truth).

**Do not set a GitHub issue type.** The BWJ repos stopped setting issue types on October 3, 2026, in
favour of labels alone ([#2750](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2750)), so
`bug` and `feature` carry what the type used to. The reasoning behind every field is in
[`WORKFLOW-portable.md`](../../WORKFLOW-portable.md#classify-it-as-you-file-it----labels-only-all-set-at-creation).

Note the issue number and URL. If the finding collapses on verification, stop here and say so -- do
not file a weakened version, and do not create an Asana task for a non-issue.

**On an issue that is already filed** -- yours from an earlier run, or somebody else's -- the same
labels are added afterwards, and the reach label takes its `## Why` section in the same move:

```bash
gh issue edit <n> --repo <owner>/<repo> --add-label bug
```

and the reach label goes on with the body appended as below.

**Appending to an issue body -- never through a PowerShell string** (#4428). On PowerShell,
`$body = gh issue view <n> --json body --jq .body` returns an **array of lines**, and a string
concatenated onto it joins them with single spaces: the rewritten body loses every newline, headings
and the `filed-with` marker included. Measured on a store issue, November 23, 2026, and nothing caught it,
because `guard-reach-reason` only asks whether the section is present. So let `gh` write the body to a
file itself, append to that file, and pass it back with `--body-file`:

```powershell
$file = Join-Path $env:TEMP "issue-<n>-body.md"
cmd /c "gh issue view <n> --repo <owner>/<repo> --json body --jq .body > `"$file`""
Add-Content -LiteralPath $file -Encoding UTF8 -Value "`n## Why <reach label>`n<who notices it, and what they notice>"
gh issue edit <n> --repo <owner>/<repo> --body-file $file --add-label "<reach label>"
```

`cmd /c` with its own redirect keeps the bytes off PowerShell's console decoding, so a non-ASCII
character survives too; `Add-Content` on the existing file adds no BOM. Step 3's Asana line is appended
the same way, without the `--add-label`. In bash, `gh issue view ... --jq .body > "$file"` does the same.

## Step 2 -- the Asana task (a translation, not a copy)

**Only for an issue carrying the reach label.** Step 1 has just answered whether a colleague will notice
this, and that answer decides whether they get a card: no reach label means tier 0, a finding only this
repo's developers meet, and it stays **GitHub-only** -- skip steps 2 and 3 and say so in step 4. The
rule and the measurement behind it are in
[`WORKFLOW-portable.md`](../../WORKFLOW-portable.md#2-then-asana----a-translation-not-a-copy). Two
cases are not new tasks and are not gated by it: a ticket that **came from Asana** already has its card
(see below), and an issue that **gains** the reach label later is mirrored then, by running steps 2-3
at that moment. **The first case still takes the label**: an issue made from an Asana ticket carries it
by construction, because a colleague asked for it and follows the card (#2940).

**The gate is enforced, not only stated** (inbound
[#2482](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2482)). This plugin's
`hooks/guard-asana-mirror.ps1` fires on every Asana create-task call. It reads the labels of each GitHub
issue the task cites on an admitted repo, and it **refuses** the call where the reach label is not among
them. It was needed because the sentence above was missed on the version that carried it:
`smartwatchbanden#770`, filed with only `documentation`, still got a card. A refusal means step 1's
answer was *tier 0*, so skip to step 4. Where a colleague genuinely will notice the issue, the label is
what was missing: add it, then create the task again. Where `gh` cannot answer, the hook lets the call
through with a warning naming the issue it could not check. A wrong card is cheap to remove, while a
board that stalls whenever the tracker is unreachable costs the whole colleague-facing half.

**And one issue gets one task, never a second** (#5280). Before creating, read the issue body: an
`asana-task` marker there means the card exists, so make step 2's writes on **that** task and append no
second marker in step 3. The same hook refuses a create whose `Tracked on GitHub:` line names an issue
whose body already carries a marker; an issue the task only cites is not held to it. Measured on dkj-marketplace#5275, December 18, 2026: one issue was mirrored twice, twelve
seconds apart, so its body named two tasks, and `build-golive-block` and the `-NoResolves` merge then
refused it. Where the linked task was deleted, take its `Asana:` line and marker out of the body first.
The hook reads the raw body, so a marker quoted as an example, inside a code fence too, counts: quote
one with a placeholder GID, never a real one.

**The other direction -- a reach label with no card -- is caught after the fact, not at the call**
([#4053](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4053)). A hook can only stop a call
that is made, and a skipped step 2 makes none. So `closed-message-sessioncheck` lists, at every session
start, the open issues that carry the reach label and link no task. Each one is this step still owed.

**Removing a wrong card means reading it first, and sometimes only unlinking it** (inbound
[#2508](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2508)). Before you offer or run a
delete, read the task on the Asana side: whether it is completed, whether it has human comments, which
projects it sits in, and who created it. A task that is completed or carries a human comment is never
offered for deletion. Unlink it from the issue instead. Any other offer shows that state beside the
title. The rule and the case behind it are in
[`WORKFLOW-portable.md`](../../WORKFLOW-portable.md#a-task-is-read-before-it-is-offered-for-deletion-and-a-task-a-person-has-worked-is-never-deleted).

Compose the task body from the fixed skeleton -- plain language, outcome-framed, no code or repo
jargon -- and **send it as `html_notes`, never `notes`**:

```html
<body><strong>Tracked on GitHub:</strong> <a href="<issue URL>"><issue URL></a>

<strong>What is wrong</strong>
<one or two plain sentences -- what a visitor or colleague sees>

<strong>Where</strong>
<which store, and which page or flow>

<strong>How urgent</strong>
<blocking a sale / visible but not blocking / cosmetic / not customer-facing></body>
```

**Each label is bold on its own line, and a blank line separates the sections.** Sent as plain
`notes`, the same four headings rendered in Asana as one dense block: no emphasis, no spacing, and the
padding meant to align the values lost in a proportional font
([#2999](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2999)). Escape `&`, `<` and `>` in
the text you put under a label, because `html_notes` is parsed as markup and Asana refuses a body that
does not parse.

**The link's text is the full issue URL, not `<owner>/<repo>#<n>`.** Asana derives the plain `notes`
field from `html_notes` and keeps the link's text, not its target, so the full URL is what keeps
`Tracked on GitHub: <issue URL>` the first line of `notes`. That plain field is the one
`build-backlog-page` reads.

**The issue link is the FIRST line of the task's description**, above everything else, so the card
answers *where is this tracked* before a colleague has read a word of it
([#2653](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2653)).

**The four headings stay as written; what goes under them follows the colleague who reads the card.**
This is the one place in the procedure where the language turns over -- the issue you just filed is
English and this card need not be. A ticket that colleague filed themselves is quoted rather than
translated, and its language is never corrected.

Create it in the project `Get-AsanaProjectGid` names, in the workspace `Get-AsanaWorkspaceGid`
names, via the Asana MCP `create task` tool. Note the task GID and URL.

**Where `Get-AsanaIssueFieldGid` returns a GID, set that custom field on the same `create task`
call, to the full issue URL** -- the same URL already going into the `Tracked on GitHub:` line
above, never the bare issue number: Asana only renders a text custom field as a clickable link when
its value is a complete URL. Where it is `$null` -- the default, and the common case -- skip the
field silently; the board carries none and there is nothing to set.

**Where `Get-AsanaTypeFieldGid` returns a GID, set that one on the same call too -- from the kind
label step 1 chose, never from a fresh reading of the finding:** `bug` is `Bug`, `feature` is
`Feature`, and `research` is `Task` (#3006). The BWJ board's field offers exactly those three options, so by default there is
nothing to decide here (a board that names them otherwise is handled by the map below): the answer is one step old and carrying it forward is the whole point.

**Where `Get-AsanaTypeOptionMap` returns a hashtable, its entry for the kind label is the option name
instead** -- a board whose `Type` field names its options its own way
([#3170](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3170)), e.g.
`@{ bug = 'Dev (Feature / Bug)'; feature = 'Dev (Feature / Bug)' }`. It is read before the default
names, and a kind the map leaves out falls back to its default name. Two kinds may share one option.

It is a **select** field, though, so the value is an option GID rather
than the word. Resolve it from **the project read the preflight already made** -- ask for the options
there, in the same call that proved the board reachable, and carry both forward:

```text
opt_fields: custom_field_settings.custom_field.gid,custom_field_settings.custom_field.name,
            custom_field_settings.custom_field.enum_options.gid,custom_field_settings.custom_field.enum_options.name
```

**Name every subfield -- Asana's `opt_fields` takes no wildcard**, so `custom_field_settings.*`
returns the options *absent* rather than an error, and the write then silently has nothing to send.
Match the option whose `name` is the one step 1's label maps to, and send its `gid`: a
**multi-select** field takes an **array** of option GIDs, a single-select the bare GID -- the original BWJ
board's is multi-select, so `["<option gid>"]`, but read the field's `resource_subtype` (`multi_enum` or
`enum`) rather than assuming either. **If that name matches no option on the board, write
nothing and say which option was missing** -- that is a board somebody has rebuilt or renamed, and
guessing puts a wrong type on a card a colleague reads as authoritative.

Where it is `$null` -- the default -- skip it silently, exactly as for `Github Issue` above.

**Where `Get-AsanaPrioFieldGid` returns a GID, set the board's `Prio-Score` on the same `create task`
call, from the `How urgent` line you just wrote** (Dave, November 13, 2026,
[#4054](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4054)), so the card is never unscored
and its issue gets its `prio-N` from `asana-prio-label` the same day. It is a number field, and the
value follows from the line rather than from a fresh judgement:

| How urgent | Prio-Score | label it syncs to |
|---|---|---|
| blocking a sale | `4` | `prio-4` |
| visible but not blocking | `3` | `prio-3` |
| cosmetic | `2` | `prio-2` |
| not customer-facing | `1` | `prio-1` |

**`guard-asana-mirror` refuses a mirror that leaves it unset** where the seam is answered. The score is
the first proposal, not the last word: the team changes it in Asana, and the label follows Asana.
**A ticket that came from Asana keeps the score it has**; where it has none, set it on that task with the
same table, in the writes below. Where the seam is `$null` -- the default -- skip it silently.

**Where `Get-AsanaDefaultAssignee` returns a user GID or `'me'`, pass it unchanged as `assignee` on the
same `create task` call.** The Asana API resolves `me` to the authenticated account, which is how a public
repo assigns the filer without naming anybody (#4728). An unassigned card reaches nobody's *My Tasks*, so it waits on the board until somebody
happens to look there. Measured in `smartwatchbanden`, October 7, 2026
([#2877](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2877)): a task created without an
assignee had to be assigned by hand afterwards, and the owner asked for every new task to arrive on
him. **It applies only to a task this procedure creates.** A colleague's own ticket moved into `Filed`
below keeps the assignee it has, because reassigning it takes the ticket off the desk of the person
who filed it. Where the seam is `$null` -- the default -- assign nobody, **and say so in step 4**: an
unassigned card is the failure this seam exists to prevent, so it is never silent. Measured in a BWJ store,
November 30, 2026 ([#4623](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4623)): two of three
stores had never answered the seam, every task landed on nobody, and the owner found out only by asking.

**Where `Get-AsanaReviewFollowers` returns a hashtable and step 1 named one or more areas, pass the union
of those areas' GIDs, deduplicated, as `followers` (a comma-separated string) on the same `create task`
call** (#4442), so the colleague who owns SEO or CRO is on the card before anything goes live. An area
the hashtable leaves out adds nobody. **It applies only to a task this procedure creates**: a ticket that
came from Asana keeps the followers it has. `guard-asana-mirror` does not check it, because the area is a
judgement a guard cannot verify. Followers see the task early; nothing waits for their OK. Where the seam
is `$null` -- the default -- add nobody and say nothing.

**Put it straight into the `Filed` section** -- the board's sections are the cycle's stages, and
`Filed` means *tracked on GitHub now*. Read `Get-AsanaStageMap` from `scripts/repo-config.ps1` for the
section **number** that stage is (leave it unset and the default is `3`), then read the project's
sections and take the one whose name starts with that number. The words after the number are the
team's and tell you nothing, so match on the **number** only.
`WORKFLOW-portable.md` step 6 says what remains of the stage model: the tooling writes `Filed` here and
`InReview` on a completed close with a block (#3248) and `InDevelopment` on a reopen (#3562), and a person
moves a card through the others. **If the project has no numbered sections,
place nothing and say so** -- that board is not a pipeline.

**Then post the `created:` comment on the task you just created**, in the fixed form below (write 2 of
*That existing task then gets two more writes*), after the placement
([#3253](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3253)). The colleagues on a board
read that comment as the sign that the GitHub issue exists, on every card, and cannot see who created
the task. Measured in `BWJ-Development/smartwatchbanden`, October 21, 2026: a session created the task
for smartwatchbanden#1007 without it, as this step then prescribed, and the owner read the missing
comment as a skipped automation. It was posted by hand. Only the comment applies here: the
description already opens with the `Tracked on GitHub:` line, because the skeleton carries it.

**On a ticket that came the other way** -- filed in Asana by a colleague and copied into an issue for
analysis -- the task already exists and is sitting in `Requests`, their untriaged inbox. Filing the
GitHub issue is exactly what `Filed` records, so **move that card there** rather than
creating a second task. Leaving it in `Requests` is the failure inbound
[#1217](https://github.com/DaveKJohn/claude-code-specialists/issues/1217) measured: the issue existed
and the board still read `New`, so to the colleague waiting on it the request looked untouched, and
they chased it in the one place that had no answer.

**Unless the issue is filed already parked on its requester** (#5275) -- step 1's *"file it already
parked"*, with the stage map's `NeedsInfoLabel` (e.g. `awaiting-info-client`). Then the card **stays in
`NeedsInfo`**, where the requester's answer is awaited: `asana-open-section` and `asana-closed-message`
never move a card out of it while the issue carries that label, so a move to `Filed` would be undone in
spirit by every later run. It still gets the link line and the `created:` comment, in **the waiting form**
below. Measured December 18, 2026: a colleague's ticket filed with `awaiting-info-client` stayed in
`1. Todo` while its comment said *"now in progress"*, and the owner asked why the card was not moved.

**And that issue is filed with the reach label**, whatever step 1's test would say of the defect on
its own: the requester is the reader the label exists for, and they are already watching the card.
`asana-link-pickupcheck` names a linked issue without it at pickup (#2940) -- the card -> issue half
of what `guard-asana-mirror` holds the other way.

**A ticket carrying several subjects still gets exactly one issue that owns it** (#5101). Step 1's
*one subject per issue* and this path's *one issue per ticket* meet here, and the ticket wins on the
marker: the requester hears back once, through one closed message and one card, and
`build-golive-block` refuses `-Post` while a second open issue carries the same task. So choose one:

- **one issue with a checklist**, one line per subject, where they ship together; or
- **one owning issue plus siblings**, where they ship apart: only the owner carries
  `<!-- asana-task: <gid> -->` and the `Tracked on GitHub:` line, and each sibling is filed with no
  task marker and the line `Part of #<owner>`. The owner closes last, once every sibling is done.

Measured in a store repo on December 14, 2026: two subjects from one comment were filed as two issues
with the same marker, and the clash surfaced only at the go-live block, after both were built.

**But the colleague's task need not be on this board at all** (#2699). A ticket filed in another
project -- `SEO`, a workload overview -- is not a member of the project `Get-AsanaProjectGid` names, so
there is no card here to move, and the two custom-field writes above are refused (`Custom field with ID
<gid> is not on given object`): a field belongs to the board's project, not to the task. **Read the
task's `memberships.project.gid` before the move**, and where this board is not among them:

- **skip the move and both field writes**, and say so in this step's report. Do not create a second
  task on the board to stand in for it: that is the second task the paragraph above rules out, and
  the colleague would be watching the other one.
- **still make the two writes below** -- the link on top of the description and the `created:` comment
  -- because they are written on the task itself, wherever it lives.
- **name the one act that is left to a person**: adding the task to this board in Asana (*Add to
  project*, into the `Filed` section). The session cannot do it: the Asana MCP exposes no
  add-to-project call. Until a person does, the task is on no board of this repo's, and in a public
  repo the closed message never reaches it either.

**A task on a plan board, a project's phase plan, takes this same route** (#5184). Being on no store
board is no reason to file its issue with a plain `gh issue create`: run this procedure, and name the
*Add to project* act, as
[`WORKFLOW-portable.md`](../../WORKFLOW-portable.md#7-what-still-needs-a-person) step 7 says.

**Missing this is what `hooks/asana-link-pickupcheck.ps1` catches** (#2919). An issue copied from a
colleague's task with a plain `gh issue create` carried neither half of the link and ran the whole chain
unnoticed (xoxowildhearts#404), so the requester would have heard nothing at the close. The hook
warns after `claim-issue` or `new-branch` picks up an issue that names Asana but links no task. It
warns and does not refuse, because a mention of Asana is evidence, not proof. Since #2928 it also asks
about an issue that neither links nor mentions Asana (xoxowildhearts #401 and #402 came from one task
and never said so). It also names a task that is already linked from another open issue, because the
rule is one issue per ticket. Step 3's marker is the link it reads.

**First read the issue's `state`** (`gh issue view <n> --json state`), because linking a task to an
issue that is already **closed** is a different act (#4480). Measured in
`BWJ-Development/smartwatchbanden`, November 25, 2026: an issue closed at 09:07:47, its close's run of
`asana-closed-message` found no task and told nobody, and a session linked the task 40 seconds later
exactly as for an open issue. The card moved *backwards* into progress, it got the `created:` comment
saying the work had started, and the closed message never came, so a colleague posted it by hand. On a
closed issue:

- **make no move and post no `created:` comment.** Both say the work is starting, and it is done.
- **still write the link line below (write 1) and step 3's marker.** The marker is what brings the closed
  message: `asana-closed-message` also runs on an edit that **adds** the `asana-task` marker to a closed
  issue, and posts the message that issue's close would have posted, with its block and its card move.
- **say so in step 4**: the task was linked after the close, and the closed message follows from the
  workflow. A store whose placed workflow predates #4480 has no such run, and
  `closed-message-sessioncheck` reports its copy as differing from the template.
- **a NEW card created for an already-closed issue, or once the pull request that closes it is open, gets no
  closed message from the workflow** (#5058, #5066): it was born after the work, so nobody waits on it. Its
  first and only comment is **one of the workflow's own fixed forms, word for word** -- never a wording of
  the session's own (#5177):
  - **the issue is closed**: place the card in the `InReview` section and post the closed line, the intro
    `asana-closed-message` writes on every completed close (`Get-ClosedMessageIntroTail`):

    ```text
    — Claude Code automation 🤖

    GitHub issue <owner>/<repo>#<n> is closed: this Asana task is now in review.
    ```

    **Never type the header line.** Compose the whole comment with the script and pass its output verbatim as `html_text` (#5353):

    ```text
    powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/asana-comment-text.ps1" -Html -Body 'GitHub issue <a href="<issue URL>"><owner>/<repo>#<n></a> is <strong>closed</strong>: this Asana task is now in review.'
    ```

    It prints `<body>— Claude Code automation 🤖` + two newlines + `GitHub issue <a href="<issue URL>"><owner>/<repo>#<n></a> is <strong>closed</strong>: this Asana task is now in review.</body>`.
  - **the issue is still open** (its pull request is): the card goes to `Filed` and gets the `created:`
    comment below, because "closed" would be false.

  Where the issue has assignees, the workflow's header line ends ` by <login>, <login>`
  (`Get-AsanaAutomationHeader`, #4664, #5353); pass the logins as `-Assignees <login>,<login>` to the script and it writes it. `<owner>/<repo>`, `<n>` and the URL come from
  the resolved issue, never from its title or body text. Measured December 15, 2026: two sessions given
  "as done or in review" wrote two different improvised comments, one of them "is done:", a word no
  workflow form uses, and the owner read it as an unknown automation. The Asana MCP cannot edit or delete
  a comment, so a wrong wording stays.

On an open issue:

**That existing task then gets two more writes, both in this step** (#2653):

1. **The issue link goes on top of its description.** Read the task's `html_notes` and insert the
   skeleton's own first line, styled the same way, plus a blank line, directly after `<body>`:
   `<strong>Tracked on GitHub:</strong> <a href="<issue URL>"><issue URL></a>` + two newlines.
   Everything the colleague wrote stays below it, unchanged. Always write through `html_notes`: a
   rewrite through `notes` flattens whatever formatting the colleague used. If the first line already
   carries this issue's URL, a re-run leaves it alone and never adds a second one.
2. **One comment on the task, in exactly this form**, with only `<owner>/<repo>#<n>` and the issue
   URL filled in:

   ```text
   — Claude Code automation 🤖

   GitHub issue <owner>/<repo>#<n> is created: this Asana task is now in progress.
   ```

   Post it as `html_text`, with the issue name as the link and **created:** in bold. **Never type the
   header line**: compose the comment with the script and pass its output verbatim (#5353):

   ```text
   powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/asana-comment-text.ps1" -Html -Body 'GitHub issue <a href="<issue URL>"><owner>/<repo>#<n></a> is <strong>created:</strong> this Asana task is now in progress.'
   ```

   It prints `<body>— Claude Code automation 🤖` + two newlines + `GitHub issue <a href="<issue URL>"><owner>/<repo>#<n></a> is <strong>created:</strong> this Asana task is now in progress.</body>`.
   *In progress*, not *in development* (#3006): the same form goes on a `research` ticket, where
   nothing is being developed.

   **Filed already parked on its requester** (the `NeedsInfoLabel`, #5275), the card stays in
   `NeedsInfo` and the comment takes **the waiting form**, the same in every other word:

   ```text
   — Claude Code automation 🤖

   GitHub issue <owner>/<repo>#<n> is created: this Asana task waits on more information.
   ```

   as `html_text`, composed by the same script (`-Html -Body 'GitHub issue <a href="<issue URL>"><owner>/<repo>#<n></a> is <strong>created:</strong> this Asana task waits on more information.'`), which prints `<body>— Claude Code automation 🤖` + two newlines + `GitHub issue <a href="<issue URL>"><owner>/<repo>#<n></a> is <strong>created:</strong> this Asana task waits on more information.</body>`.
   The question itself is not in it: that goes to the requester from the owner, never from this comment.

   It is the one fixed form this skill posts on a linked ticket, in its two tails. The CI mirror's
   CLOSED and REOPENED forms came back as the `asana-closed-message` workflow (#2818, #2854), and its CLOSED WHILE WAITING FOR INFORMATION form
   (#2732) stays retired since October 5, 2026
   ([#2656](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2656) fixed the wording, superseding
   #2653's). The form is fixed and English on every board, whatever language the card is
   written in. Its header line is what tells a colleague that the account holder did not type it.
   Post it after the move (the waiting form, where the move would have been). A task this procedure
   creates itself gets the same comment, after its placement (#3253, above).

**The workflow now makes these three writes too, as a net** (#5093). For an issue whose body carries the
`asana-task` marker while it is **open**, `asana-closed-message` runs on `opened` and on an edit that adds
the marker, and writes the link line, places the card in `Filed` (only on the repo's own board, only out of
an earlier section, never out of `NeedsInfo` while the issue carries its label) and posts the `created:`
comment, in its waiting form for such an issue (#5275) -- each **only where it is not already there**. So a
route that skipped this step (a plain `gh issue create` carrying the marker) no longer leaves the task
untouched until the closed message. **Your own writes stay as they are**: you make them before step 3
appends the marker, so the workflow finds them done and writes nothing twice. A task linked after the issue
closed is the close's own case (above), not this one.

If Asana is unreachable -- or a write is refused that the preflight's read could not cover -- report
the GitHub issue URL, say the mirror did not happen and why, and stop. The issue can be mirrored later
by re-running this skill's steps 2-3.

## Step 3 -- cross-link both ways

- **GitHub issue** -- append to the body (keep everything already there):

  ```text
  Asana: <task URL>
  <!-- asana-task: <numeric task GID> -->
  ```

  The marker holds the bare numeric GID only. Append it through a file and `--body-file`, as
  [step 1's recipe](#step-1----the-github-issue-always) shows, never by rebuilding the body as a PowerShell
  string (#4428).

- **Asana task** -- the `Tracked on GitHub:` line already carries the issue URL, so nothing more is
  needed unless you created the task before you had the issue URL; in that case edit the task notes
  to add it **as the first line**. Every task got its `created:` comment in step 2, and a task that came
  from Asana got its link there too.

**Filing on the plugin's source repo from a store session takes the GitHub half too** (#5108). An
inbound issue about this extension goes to `DKJ-Solutions/dkj-marketplace` with `bwj`, which
`guard-subject-label` requires, and in that repo `bwj` is the label that earns a card. So that issue owes
everything an issue with the reach label owes on its own repo, written to that repo with `--repo
DKJ-Solutions/dkj-marketplace` on every `gh` call:

- **at the create**, the `## Why bwj` section in the body. It is named after the source repo's label,
  not after this store's `Get-ReachLabel`;
- **after the card**, this step's `Asana:` line and `asana-task` marker, appended to *that* issue
  through a file and `--body-file`, as above.

Measured on #5104, December 14, 2026: the store session created the card and posted its `created:`
comment ten minutes after filing, but put no `Asana:` line, no marker and no `## Why bwj` on the issue.
The source repo's session check reads the marker, not the board, so every next session there opened on
an `[ERROR]` for a card that existed.

**The only comment this procedure writes is step 2's `created:` comment**, on every task it files or
moves, whether it created the task itself or it came from Asana (#3253). Any comment an agent writes **opens with a header line** that
says it is not the account holder's own words, and the content comes after it. Step 2's comment has
its scripted header fixed in place; a comment the owner asked for in chat names who posted it and for
whom instead, never *automation* (#5046). The MCP posts as
the person who connected it and cannot edit or delete a comment afterwards, so a comment without that
line reads as that person's own words for good. The rule and its reason are in
[`WORKFLOW-portable.md`](../../WORKFLOW-portable.md#a-comment-an-agent-writes-on-a-task-says-so-in-its-first-line)
([#2476](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2476)).

## Step 4 -- report

Give both URLs and stop -- or, for an issue without the reach label, the issue URL and the sentence
that it is GitHub-only because it is tier 0, so the missing card reads as a decision rather than a
failed mirror. **Do not resolve anything, and do not promise that anything else will.**
Closing the GitHub issue as completed posts one comment on the task: the `asana-closed-message`
workflow's closed message, carrying the go-live block (the `golive-block` skill) the shipping session
left on the issue (#2818; a block from before the issue's last reopen is withheld, #2968), and then moves
the card into `InReview` (#3248); reopening it posts the reopened message (#2854), then moves the card
into `InDevelopment` and marks a completed task incomplete (#3562). That is all it does.
The rest of the retired `asana-mirror` CI (the stage sweep, every other move) did not come back, so the
card stays in `Filed` unless a person moves it, apart from those two moves, and the task stays open until
the colleague who filed it ticks it off. Nothing in this chain completes a task, and nothing puts a card
in `Completed` either.

**Say which section the card is in**, alongside the two URLs. It is the half a colleague can see
without a GitHub account, and it is the one part of this run somebody may need to correct.

**Say who the task is assigned to, and when it is nobody, say why** (#4623): where this run created the
task and `Get-AsanaDefaultAssignee` is `$null`, the report carries the line *"The task is assigned to
nobody: `Get-AsanaDefaultAssignee` is unanswered in `scripts/repo-config.ps1`."* That line is the one place
the gap shows, so the owner can assign the card and answer the seam in the same sitting. A colleague's own
ticket that was only moved keeps its assignee and needs no line.

**A ticket blocked on the person who filed it gets the `awaiting-info-client` label.** It is a flag on the
GitHub issue only now: it moves no card. **Setting it and writing the question are one act**: the
comment asking the requester what you need goes on in the same movement, in the form
[`WORKFLOW-portable.md`](../../WORKFLOW-portable.md#setting-awaiting-info-client-is-still-writing-the-question----one-act-and-the-issue-stays-open)
step 6 prescribes, and the issue stays open -- unless the owner wants it off the open list, in which case
it is closed as **not planned with the label kept on**, the one sanctioned alternative, and the task is
then told the issue is on hold (#2902). Never close it as completed to get a message out. Take the label
off when the answer arrives.

**Name the kind and the tier you chose, and why.** You infer both rather than asking for them -- the
reach question is answerable from the finding itself, and the whole backfill of 135 issues was
classified from the issue text alone. Naming the call here is what makes it correctable: it puts the
answer in front of the person who knows the store, at no extra turn, beside the one line that changes
it (`gh issue edit <n> --repo <owner>/<repo> --add-label "<reach label>"`, or `--remove-label`). Adding
it afterwards also means running steps 2-3 then, since the card follows the label.
