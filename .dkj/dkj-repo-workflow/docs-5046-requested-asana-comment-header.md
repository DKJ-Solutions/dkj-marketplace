## docs/5046-requested-asana-comment-header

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

Inbound #5046: a session posting an update the owner asked for used the scripted
`— Claude Code automation 🤖` header, because the disclosure rule called every agent comment
"automated" and offered only that header. Split the rule by origin; keep #2476's concern.

### CREATE

- [x] `WORKFLOW-portable.md`, "A comment an agent writes on a task says so in its FIRST line": the line
  says the comment is not the account holder's own words, and names its origin -- a comment composed on
  the owner's request says who posted it and for whom, never *automation*; a scripted one keeps the
  fixed header.
- [x] `report-issue`'s summary of the rule says the same.

### TEST

- [x] Docs only: the integrity and link checks in ship-pr's gate cover it; the section's anchor is
  unchanged, so the skill's link still resolves.

### DEPLOY: docs/5046-requested-asana-comment-header

An Asana comment a session composes because the owner asked for it no longer carries the scripted
`— Claude Code automation 🤖` header: its first line names who posted it and for whom, in the
colleague's language (#5046). Scripted comments keep the header.

**Score:** 2

#### What makes this deploy extra special

Colleagues stop reading a hand-composed update as a scripted message.

**Score:** 2

#### Pull Request

A requested Asana comment gets its own disclosure line, not the automation header

