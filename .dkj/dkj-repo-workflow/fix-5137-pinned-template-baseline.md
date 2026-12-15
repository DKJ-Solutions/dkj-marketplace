## fix/5137-pinned-template-baseline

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

Inbound #5137, verified: in a consumer `$templates` is the install, whose folder carries the release number
while its content can be ahead of it; the #4979 tree branch never fires there. The repair holds a copy that
differs from the install to the template at its own pin. The source repo keeps its tree templates; its own
live copy (main's template, v8.14.0 pin) is filed as #5139.

### CREATE

- [x] `Get-ScriptsPinRef` in `scripts-pin-rules.ps1`: the SHA or tag a placed copy pins, '' for main or mixed
- [x] `closed-message-sessioncheck.ps1`: in a consumer, a differing copy is compared with the template at its
      pin (marketplace clone, else `gh api` contents), `-PinnedTemplateRootOverride` for tests

### TEST

- [x] `closed-message-sessioncheck.tests.ps1`: 119 passed (exact at pin silent, unreadable keeps the
      finding, edited still stale, main pin held to the install, `Get-ScriptsPinRef` cases)
- [x] `move-scripts-pin.tests.ps1`: 22 passed
- [x] live: `gh api` at `8ec8f578` returns the v8.14.0 template byte for byte

### DEPLOY: fix/5137-pinned-template-baseline

A store whose Asana workflow is the template of the release it pins no longer gets an `[ERROR]` saying it differs from the template, when the installed plugin carries a template change no release has shipped yet. `closed-message-sessioncheck` now holds such a copy to the template at its own pin ([#5137](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5137)); taking the newer template, as the error asked, would have handed the pinned script an event it rejects.

**Score:** 2

#### What makes this deploy extra special

The error's own remedy would have broken the store's Asana messages, so the false alarm is gone before anyone follows it.

**Score:** 2

#### Pull Request

closed-message-sessioncheck: a consumer is held to the template at its own pin

