## feat/5163-decision-ruling-line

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

### CREATE

- [x] `working-profile.md` (orchestrator skill): a section on the fixed line `Chose: <what> -- <why> -- <cost if wrong>` / `Gekozen: ...` beside the **Decisions** field, why it is fixed, and that it never widens which choices are permitted.
- [x] Chris's manual: why a reversible choice taken is that one line in a shape-A receipt, not a fourth shape.
- [x] `measure-decision-stops.ps1` (both copies, byte-identical): counts the ruling lines in assistant text, reports `Taken`, `TakenPct` (taken vs answered questions) and `SessionsWithRuling`, per project too; counts only, never the line.
- [x] The skill page and the scripts README name the new count.

### TEST

- [x] `measure-decision-stops.tests.ps1`: 46 pass, 0 fail -- ruling lines in three variants counted, a mid-sentence mention not, a ruling-only session is no stop, `-Since` and `-Project` apply, the stop figures unchanged, no ruling text in either output.
- [x] A real `-Json` run over this machine's 916 sessions: no throw; 1 taken against 283 questions, as expected before anything writes the line.

### DEPLOY: feat/5163-decision-ruling-line

A session that takes a reversible choice itself now reports it in one fixed line, `Chose: <what> -- <why> -- <cost if wrong>` (`Gekozen: ...` in Dutch), described beside the **Decisions** field of the working profile and in Chris's manual. `measure-decision-stops` counts those lines next to the `AskUserQuestion` stops and prints taken vs. asked, so whether a decision dial pays off (#4005) can be reopened on data. Which choices a session may take is unchanged.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Decisions: a fixed line for a reversible choice a session takes itself

