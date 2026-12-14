## fix/5096-dev-preview-fixture-admin-assert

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

#5096: the fixture in `scripts/tests/dev-preview-sessionstart.tests.ps1` wrote
`scripts\dashboard\session-start-snapshot.json` into a temp repo whose `scripts\dashboard\` it never
created, so the suite ended early on a `DirectoryNotFoundException`. Repairing it reveals an assert that
had not run: `the Admin links the product, and carries no setup cards`.

Which half failed, measured: the link half. Admin's home page has listed its links as a
`.table--dense` row since #3830 (`Format-AdminLinkTableHtml`), not as a `menu-item` card, so the
assert still looked for markup the page no longer draws. The page itself is right: the product row
renders as `<tr><td class="col-start"><a href="http://localhost:<port>/index.html">Product</a>`, and the
setup cards are absent in product mode.

### CREATE

- [x] Create `scripts\dashboard\` before the fixture writes the snapshot (one `New-Item -Force`).
- [x] Hold the assert to the row Admin draws since #3830, in the form `dev-pages.tests.ps1` already
  asserts it.

### TEST

- [x] `dev-preview-sessionstart.tests.ps1` standalone: before the repair it ended on the exception
  (the issue: `390 passed, 0 failed`, then the throw); with the fixture alone it ran to the end,
  `449 passed, 1 failed`; with the assert held to the table row, `450 passed, 0 failed`, exit 0.
- [~] Whether the gate counted the aborted run as green: not measured. `Invoke-TestSuiteGate` judges a
  suite on its exit code alone, and an uncaught exception under `powershell -File` exits 1, so it most
  likely read red, which would make the suite's own `0 failed` line the only thing that misled.

### DEPLOY: fix/5096-dev-preview-fixture-admin-assert

`dev-preview-sessionstart.tests.ps1` runs to its end again (#5096). Its fixture had stopped creating the
folder it writes the session-start snapshot into, so the suite ended partway, and the asserts after that
point never ran. Repairing the fixture showed one of them was stale: it looked for Admin's product link as a
`menu-item` card, a form Admin's home page has not used since #3830. It now asserts the table row the page
actually draws. Admin itself did not change.

Tier 1, because it prevents a failure that has not yet reached anyone: a regression in Admin's home page
or the session-start snapshot cards would have passed unseen, because the asserts that guard them were
not running.

**Score:** 1

#### What makes this deploy extra special

A test-only change inside this repo; nothing a consumer runs changes.

**Score:** N/A

#### Pull Request

dev-preview-sessionstart: repair the fixture crash and the Admin assert it hid

