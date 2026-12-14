## docs/5101-asana-ticket-two-subjects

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

#5101: "one subject per issue" and "one issue per Asana ticket" collide on a ticket with two subjects,
and no page says which wins. The rule goes where the choice is made. The optional filing-time warning
the issue names is not built here: the documented rule removes the clash at its source, and
`build-golive-block` already refuses it before anything is posted.

### CREATE

- [x] `report-issue`'s "On a ticket that came the other way": a ticket with several subjects gets one owning issue, either with a checklist or with unmarked siblings carrying `Part of #<owner>`.
- [x] `asana-intake` step 4 "Issue needed": never a second issue carrying the task marker, pointing at that rule.

### TEST

- [x] Verified the refusal the rule cites: `build-golive-block.ps1` refuses a go-live block while another open issue links the same task (WORKFLOW-portable, one GitHub issue per Asana ticket).

### DEPLOY: docs/5101-asana-ticket-two-subjects

`report-issue` and `asana-intake` now say what to do with an Asana ticket that carries several
subjects: one issue owns the ticket, holding the subjects as a checklist or as siblings filed without
the task marker. Before this, a session followed *one subject per issue*, linked two issues to one
task, and found the clash only at the go-live block (#5101).

**Score:** 2

#### What makes this deploy extra special

A BWJ developer taking in a colleague's ticket with two requests now files it right the first time,
instead of unlinking an issue and merging branches at the go-live step.

**Score:** 2

#### Pull Request

asana-intake and report-issue: one issue owns an Asana ticket with several subjects

