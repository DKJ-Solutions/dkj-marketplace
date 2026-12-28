## fix/5482-logbook-hook-order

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

Issue #5482: the life hub's Logbook Stop hook blocked on replies that reported no problem.

"At most one block, in code" is not possible for a `type: prompt` hook. Claude Code's hooks reference says `if` does not
run on Stop and that matching hooks run in parallel, so nothing can gate it. A command hook calling a model itself would
add a cold start to every turn. The repair is therefore the order of the decision in the prompt.

### CREATE

- [x] The hook prompt decides in order: the `stop_hook_active` flag, then whether a problem is reported, then the note
- [x] A waiting step and an open question are named as no problem; an existing note counts
- [x] The manual says the same

### TEST

- [x] Old and new prompt compared through `claude -p --model haiku` on 20 sample replies, 5 runs each. This
  approximates the harness's own evaluator; it is not the same call.
  - A step still waiting (an open payment page): old 0/5 right, new 5/5.
  - A solution that links only the problem note: old 0/5 right, new 5/5.
  - A problem followed by an offer to act on it: old 5/5, new 4/5. The review found the first draft of the new prompt let
    this through every time; the final wording repairs that, with one miss left in five.
  - The other 17: both right every time in this round. In an earlier round the old prompt also blocked a repo bug 2 times
    in 5 and a second waiting-step wording 1 time in 5.
- [x] **Not reproduced:** the repeated block on an open question with a linked note, and the ignored `stop_hook_active`.
  The old prompt answered those right in every run, so for them the new order is a precaution, not a measured repair.
- [x] `hook-stdin-guard.tests.ps1` pins the order and the clauses that carry it: 84 passed
- [x] Reviewed by Victor (code), Sebastian (security) and Edith (copy); their findings are in the final wording

### DEPLOY: fix/5482-logbook-hook-order

The life hub's Logbook Stop hook now settles one question at a time: was the session already sent back, does the reply
report a problem at all, and only then whether a Logbook note covers it (#5482).

**Score:** 2

#### What makes this deploy extra special

In a life hub, a session is no longer sent back to write a Logbook note about a step that is still waiting, and an
existing note that covers the problem is enough. A solution now needs a note of its own.

**Score:** 3

#### Pull Request

Logbook Stop hook decides whether a problem is reported before it asks for a note
