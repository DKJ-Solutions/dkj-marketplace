## feat/5312-card-links-subject-page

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

Inbound #5312: the owner of a life hub decided on 2026-12-19 that every task card links at least one subject page
in `Dossier`, never a person or a knowledge page. A follow-up comment adds a second subject property
(`Mine` in that hub) filled beside `Dossier`. Make it an optional hub setting, with the default unchanged.

### CREATE

- [x] Ian's manual (04-03): new rule *A task card links a subject page where the hub requires it*, covering the setting, what does not count, the second subject property, asking the owner interactively, and never guessing unattended but reporting the card
- [x] `inbox-sync`: the setting, the Dossier of a new card being a subject page under it (with the existing Dossier mechanics kept), and the report line
- [x] `inbox-sweep`: the setting, the same rule in its card step, and the report line
- [~] `agenda`, `log-mental-block`, `agenda-sync`, `task-phases`: they write no new card's `Dossier` (a recurring copy keeps the original's links), so the manual's open-ended writer list covers them

### TEST

- [x] the default reads as before: every new passage is gated on `subject page required`
- [x] review: Sebastian clean, with his advice applied (an existing page, matched on page names, never on what a mail asks); Edith clean, with points 1-5 applied (a list of wikilinks, the setting on one line, the match made in the layer folder, no "unattended" claim in `inbox-sync`, the `inbox-sweep` setting as its own bullet); the `inbox-sync` bullets were moved off the lines #5313 and #5315 change, so the three PRs merge cleanly

### DEPLOY: feat/5312-card-links-subject-page

A life hub can now require every task card to link a subject page: with `subject page required: yes` in
its Tasks settings, a new card's `Dossier` is a subject page (a person or a knowledge page does not
count), written also to a second subject property where the settings name one. An interactive session
asks the owner when no page fits. `inbox-sync` and `inbox-sweep`, which run unattended, never guess:
they leave it empty and name the card in their report. A hub without the setting keeps today's behaviour.

**Score:** 2

#### What makes this deploy extra special

A card that misses its subject page is named in the run's report instead of only showing up later
in the hub's incomplete view.

**Score:** 2

#### Pull Request

lifehub: every task card links at least one subject page (hub setting)

