## feat/5397-six-skills-manual-only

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

Issue #5397, decided by the owner on 2026-12-24: apply the table as proposed. Six skills go manual-only, the other
ten stay as they are.

### CREATE

- [x] `disable-model-invocation: true` on the six skill pages.
- [x] The orchestrator's manual names the `check-fanout` script instead of the skill.
- [x] `CONTRIBUTING-portable.md` names the `check-policy-drift` script, for the same reason.
- [x] The `check-fanout` and `build-backlog-page` pages no longer call themselves model-invocable.

### TEST

- [x] A search of the manuals, agent defs, personas and hooks finds no other line that sends a session to one of the six as a skill.
- [x] The integrity check passes, its barred-skill and skill-description checks included.
- [x] Independent review of the diff: three findings, all repaired.

### DEPLOY: feat/5397-six-skills-manual-only

Six skills with no recorded use in a month are out of the session listing, so their descriptions no longer cost
context in every session: `check-fanout`, `check-policy-drift`, `measure-closeouts`, `build-backlog-page`,
`live-direct-writes` and `measure-buybox`. The orchestrator's manual now names the `check-fanout` script, because
a session can no longer see that skill.

**Score:** 2

#### What makes this deploy extra special

Claude no longer starts these six skills by itself. Type the slash command to use one, for example
`/dkj-repo-workflow:check-policy-drift` or `/dkj-specialists-shopify:measure-buybox`. Their scripts are unchanged,
and so is a scheduled `live-direct-writes` workflow.

**Score:** 2

#### Pull Request

Six skills nobody triggered become manual-only

