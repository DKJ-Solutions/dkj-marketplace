## feat/5410-task-status-property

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

Issue #5410 (feature-inbound): the lifehub task skills assume a done checkbox plus a completion date. A hub
may instead keep one status property (`Open`, `Done`, `Not planned`), as its Issues store does. The
sweep that parked it counted 57 passages; rather than rewrite each, the rule is stated once in Ian's
manual (*A card may carry one status property in place of its done box*), as the recurrence property of
#5202 was, and each skill names its own reading where the behaviour differs.

Decision: the not-planned value is logged by `close-tasks` only under `finished card: stays`. Under the
other shapes `someday-round` already writes that card's dossier line and moves it, so `close-tasks`
logging it again would double the record.

### CREATE

- [x] Ian's manual: the status-property rule beside *Under the flat shape a hub may let a finished card
  stay*, plus the two sentences there that read "closed" and "a card" by the done box.
- [x] `close-tasks`: the setting, a section *Under a status property* (both closed values under
  `finished card: stays`, never sets the status), and the hard limit.
- [x] `someday-round`: the setting, the fetch reading the status, closing sets the not-planned value on
  the owner's answer and leaves the completion date to `close-tasks`.
- [x] `task-phases`: the setting, open/closed by status alone, a copy only at the done value starting at
  the open value, the hard limit.
- [x] `inbox-sync` and `agenda-sync`: a new card starts at the open value.

### TEST

Documentation only: no script reads these settings. Read back each changed passage against the manual
rule; `check-plugin-integrity` and the suites run through `open-pr`. Copy edit by Edith.

### DEPLOY: feat/5410-task-status-property

The life hub task skills accept one status property (`Open`, `Done`, `Not planned`) in place of the done
checkbox, so a hub can keep its task cards the way it keeps its issues.

**Score:** 2

#### What makes this deploy extra special

Name a status property and its three values in your Tasks settings, and `task-phases`, `close-tasks`,
`someday-round`, `inbox-sync` and `agenda-sync` read a card as open or closed by that status alone. You
still set `Done` yourself; `someday-round` sets `Not planned` when you send a card to its dossier, and
under `finished card: stays`, `close-tasks` fills the completion date and writes the closing log for both. Without the setting nothing
changes, and a settings file that maps this per skill can drop that bridge.

**Score:** 2

#### Pull Request

lifehub task skills: one status property (Open, Done, Not planned) as the alternative to a done checkbox

