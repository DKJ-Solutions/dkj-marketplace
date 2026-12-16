## feat/5225-task-card-title-is-instruction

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

Inbound #5225 plus the owner's addition on the thread: a task card's title starts with the verb as an
infinitive, and its body opens with one `**Opdracht:**` line. No skill under `inbox-sync`,
`task-phases` or `inbox-sweep` has a script that writes a card's title or body (searched for `.ps1`),
so the change is prose in the three places the issue names. The vault schema names no task-body
layout (its body rules are about dossier pages and folder notes), so it stays untouched.

### CREATE

- [x] Ian's manual: new rule *A task card's title and first body line are the instruction, not a
  subject description*, beside the short-text-property rule (#4497), naming every card writer.
- [x] `inbox-sync`: the title starts with the verb; the body opens with the `**Opdracht:**` line, with
  `Klaar als …` only where the mail states it, and the source line below it.
- [x] `task-phases`: the yearly copy keeps the verb-first title and moves only the year; the duplicate
  check reads the copy's title rather than the original's; the copy's body is the `**Opdracht:**` line.

### TEST

Doc-only; the gates prove links and structure. Read back: the #4399 rule (no invented SMART answers)
still holds, since `Klaar als …` is written only from an M answer or a source.

### DEPLOY: feat/5225-task-card-title-is-instruction

A life hub's task card now reads as an instruction (#5225): its title starts with the verb as an
infinitive (`Indienen BTW-aangifte Q4 2026`), and its body opens with one `**Opdracht:**` line saying
what to do and, where known, when it is done, with the context below. Ian's manual carries the rule,
`inbox-sync` writes cards that way, and `task-phases`' yearly copy keeps the verb-first title and moves
only the year.

**Score:** 3

#### What makes this deploy extra special

A life hub's owner sees every new task row begin with what to do, and a card written from mail opens
on the instruction instead of the mail's context.

**Score:** 3

#### Pull Request

lifehub: a task card's title starts with the verb and its body opens with the instruction

