## docs/4780-task-card-is-owners-work

> **How this file is read.** A step is `- [ ]` until it is resolved -- `- [x]` done, or
> `- [~]` dropped with the reason, which exists so nobody ticks a box for work they did not do.
> open-pr and ship-pr both refuse while one is still open, and there is no `-Force`.
>
> **FOUR `###` HEADINGS, AND NEVER A FIFTH** -- PLAN, CREATE, TEST, DEPLOY are the whole top
> level. A section needing its own heading goes in as a `####` UNDER whichever of the four owns
> it. No gate in YOUR repo reads a heading, so this half is on you -- only the repo that authors
> this workflow refuses a fifth (Dave, August 26, 2026).
>
> **AND NOTHING BRANCH-SPECIFIC ABOVE THE FIRST OF THOSE FOUR HEADINGS** -- everything between the
> title and it is this guidance, which is identical in every branch document. A status line, a note about
> THIS branch or an instruction to a session belongs under one of the four, normally as a `####`
> in PLAN. THIS half open-pr refuses, in every repo, before the push -- it reads the shape, so a
> guidance block in your own language passes and your own paragraph here does not (Dave,
> August 26, 2026; refused since #1650).
>
> **DEPLOY takes no steps of its own, and it is WRITTEN LAST** -- it is what the branch DID, once
> TEST says so. Written while steps above it are still open it states an INTENTION, and no gate
> holds it against what landed: the step gate splits this file at that heading and counts only
> above it. The PR title is the one exception -- new-branch -Title writes it at creation, because
> open-pr composes the PR title from it. It is the one part of this file that travels verbatim
> into `CHANGELOG.md` at the merge. In each tier, write the reason
> ABOVE the Score line -- anything below it is discarded.
>
> Relative links in that text resolve FROM THIS DIRECTORY -- `CHANGELOG.md` sits here too, so
> write each path exactly as it reads in this file.
>
> For tier 2 audiences: the user who relies on what this repo ships, and decides whether to take the next version -- a subscriber of a service, or the user of a tool, its own maintainer included. That reader and nobody else -- what matters only
> inside this repo belongs under the first `**Score:**`. If the change reaches that reader
> not at all, N/A is a complete answer and the common one. **One hop and no further:** where that
> reader is itself a business, ITS own customers sit one hop past this repo and are never the reader
> here -- they take nothing this repo ships. Name the party that runs the upgrade, and score
> against them.
>
> The phase arc, the marks and the whole form: `DEVELOPMENT-portable.md`, which ships
> with this workflow.

### PLAN

Issue #4780 (inbound): a consumer hub's task store held cards about the tooling (report plugin
lessons, decide where a skill belongs, apply a fix elsewhere), two of them repository work. The owner
ruled that a card is the owner's own work and repository or plugin work is an issue. Verified: Ian's
manual and the card-writing skills say who fills a card's fields (#4399) but nothing about what may
become a card. Full chain, not the small-change lane: two skill pages are touched.

### CREATE

- [x] Ian's manual: a new rule before #4399 -- a card only for what the owner does personally;
  repository or plugin work is an issue, a hub finding goes to the hub's Issues store; an existing
  such card is closed with the issue number in its note
- [x] `inbox-sync` step 2 and `inbox-sweep`'s sort section point at the rule; `inbox-sync` files no issue itself and names the thread, and a card or mail never picks the tracker (security review)

### TEST

- [x] The relative links to Ian's manual resolve from both skill folders; the link check runs in
  ship-pr's gate

### DEPLOY: docs/4780-task-card-is-owners-work

Ian's manual, `inbox-sync` and `inbox-sweep` now hold that a task card is work the owner does
personally (a choice, a login, something on a device a session cannot reach), and that work on a
repository or plugin is an issue in its tracker instead; an existing card of that kind is closed with
the issue number in its note.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner's task list no longer fills with cards about the tooling between their own tasks: that
work goes to the tracker where a session can pick it up.

**Score:** 2

#### Pull Request

Ian: a task card is the owner's own work; repo or plugin work is an issue

