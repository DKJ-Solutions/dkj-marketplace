## docs/5063-single-subfolder-signal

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

Carry the owner's decision from #5063 in Ian's manual. The optional `vault-check` info report the
issue offers ("if wanted") stays out of this branch: the manual rule is the ask, and Ian can spot the
shape by reading a folder.

### CREATE

- [x] Ian's manual: new rule *A folder with a single sub-folder is a signal for the owner, not a ban*, beside the folder rules of the flat shape

### TEST

- [x] Doc-only change; the plugin-integrity gate (links, check 47 provenance) runs in ship-pr

### DEPLOY: docs/5063-single-subfolder-signal

Ian now treats a folder whose only content is one sub-folder as a signal: he brings it to the owner,
who decides per case to move the content up with `vault-move` or keep the layer; nothing is flattened
automatically (#5063).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the rule itself; a hub that carried this in its own rules file can shrink it back to a reference.

**Score:** 1

#### Pull Request

Ian: a folder with a single sub-folder is a signal for the owner, not a ban

