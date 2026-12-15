## fix/5177-born-after-close-comment

> **Marks:** `- [ ]` open, `- [x]` done, `- [~]` dropped with the reason on the line. open-pr and
> ship-pr refuse while any step is still open, and there is no `-Force`.
>
> **FOUR `###` HEADINGS, AND NEVER A FIFTH** -- PLAN, CREATE, TEST, DEPLOY. Anything else is a
> `####` under one of them; a note about this branch goes under the first of the four, never above it.
>
> **DEPLOY takes no steps and is WRITTEN LAST**, once TEST says what the branch did: it travels verbatim
> into `CHANGELOG.md` at the merge. Only the PR title under it is written at creation. In each tier, write the reason
> for the score ABOVE the Score line -- anything below it is discarded.
>
> Relative links in that text resolve FROM THIS DIRECTORY -- `CHANGELOG.md` sits here too, so
> write each path exactly as it reads in this file.
>
> For tier 2 audiences: the user who relies on what this repo ships, and decides whether to take the next version -- a subscriber of a service, or the user of a tool, its own maintainer included. That reader and nobody else -- what matters only inside this repo belongs under the first
> `**Score:**`; if the change does not reach that reader, N/A is a complete answer. **One hop and no
> further:** where that reader is itself a business, score against the party that runs the upgrade,
> never its own customers.

### PLAN

report-issue prescribes the workflow's fixed CLOSED form for a card born after the close, instead of letting each session improvise

### CREATE

- [x] `report-issue` step 2: a card created after its issue closed goes to `InReview` and gets the workflow's
      own closed line, word for word, instead of an improvised result comment

### TEST

- [x] the prescribed text matches `Get-ClosedMessageIntroTail`'s completed-close intro in
      `scripts/ci/asana-closed-message.ps1` (`: this Asana task is now in review.`); prose-only change,
      the gates run at `open-pr`

### DEPLOY: fix/5177-born-after-close-comment

A card that `report-issue` creates after its GitHub issue was already closed now gets the same
closed line every other closed card gets, in the `InReview` section, instead of a comment each session
worded on its own. One of those improvised comments said "is done:", a form no workflow posts
([#5177](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5177)).

**Score:** 1

#### What makes this deploy extra special

Colleagues reading a BWJ Asana board no longer meet a comment wording they do not recognise on a
late-created card.

**Score:** 1

#### Pull Request

A card created after its issue closed gets the fixed closed message

