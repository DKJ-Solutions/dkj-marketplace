## fix/5139-source-workflow-pins-main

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

#5139: this repo's `asana-closed-message.yml` follows the tree's template (#5074) but pinned the scripts
to v8.14.0, whose `-Event` refuses the `linked` value #5093 added. The issue's open question is settled
in favour of pinning `main`: in the source repo the trunk is the one ref that always carries the script
the tree's template was written for, and `Get-ScriptsPinVersion` already leaves `main` unjudged. The
other option, holding the copy to the pinned release's template, would reopen the #4979/#5074 window
the other way round. `move-scripts-pin` (which `update-plugins` step 2b runs here too) would have turned
`main` back into a SHA, so it now leaves a `main` pin alone in the source repo only. In a consumer,
`main` is still the fallback for an unread release and moves.

#### Review

- Victor #19: no correctness bug. Applied: the pin regex now runs once. Noted: until a release carries
  this, the INSTALLED `move-scripts-pin` (v8.14.0) lacks the guard, so an `update-plugins` run here
  before then would open a PR moving `main` back to a SHA. Do not merge such a PR; the next release
  closes the window.
- Sebastian #23: no blocking finding. `main` widens nothing here, because whoever can land on `main` can
  already edit the workflow that holds `ASANA_PAT`, and `main` is ruleset-gated (PR + `lint-en-tests`).
  His advice to annotate the workflow's "Pinned by SHA" comment was declined: the copy must equal the
  template apart from its pin (#5074), and a template edit would raise a "differs from the template"
  error in every store for a comment. The pin-rules docstring and Sylvester's lens carry the reason.

### CREATE

- [x] `.github/workflows/asana-closed-message.yml`: both scripts pins `ref: main`.
- [x] `move-scripts-pin.ps1`: in the source repo (the tree's bwj templates folder present, the #4979 test), a copy whose pins are all `main` is counted current and not touched.
- [x] `scripts-pin-rules.ps1` docstring and Sylvester's lens name the source repo's `main` pin.

### TEST

- [x] `move-scripts-pin.tests.ps1`: a consumer's `main` pin moves; the source repo's `main` pin is left alone even ahead of the installed template, and counted current; a release pin in the source repo still moves (26 passed).
- [x] `closed-message-sessioncheck.tests.ps1`: this repo's live copy pins `main` on every scripts pin (111 passed).

### DEPLOY: fix/5139-source-workflow-pins-main

This repo's own `asana-closed-message` workflow now loads the shared scripts from `main` rather than the last release, so a `bwj` issue that gains its Asana link no longer fails parameter binding on the `linked` event. `move-scripts-pin` leaves a `main` pin alone in the plugin's source repo only, so a plugin update does not undo this.

The failure was live: every run of that workflow that resolved to `linked` failed until now.

**Score:** 3

#### What makes this deploy extra special

A store's workflows are untouched: there `main` is still the fallback for an unread release, and `move-scripts-pin` still moves it to a release.

**Score:** N/A

#### Pull Request

fix: this repo's asana-closed-message workflow runs the trunk's scripts, not the last release's (#5139)
