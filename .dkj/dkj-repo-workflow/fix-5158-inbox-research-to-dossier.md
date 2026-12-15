## fix/5158-inbox-research-to-dossier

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

- [x] Narrowed #4780's rule in Ian's manual, `inbox-sweep` step 2 and `inbox-sync` step 2: a thread asking for a **change** to a repository or plugin is an issue; research, a comparison or advice about one that changes no code is a hub research dossier. The deciding question is "does acting on it change what the repository does?"

### TEST

- [x] Verified the reported reason first: all three passages said "work on a repository or plugin" with no change/research line, and `inbox-sweep` step 3 already places a note-to-self in a dossier, so the new destination needs no new procedure.

### DEPLOY: fix/5158-inbox-research-to-dossier

Inbound #5158 from a consumer hub: an inbox thread asking for research about a repository was filed as an issue there and had to be moved into a dossier by hand.

**Score:** 2

#### What makes this deploy extra special

A life hub's inbox sweep now files a note asking for research, a comparison or advice about a repository as a research dossier in the hub, and keeps issues for threads that ask for a change (#5158).

**Score:** 3

#### Pull Request

inbox-sweep: research about a repo is a hub dossier, not an issue

