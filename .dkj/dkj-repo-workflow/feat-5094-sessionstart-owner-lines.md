## feat/5094-sessionstart-owner-lines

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

Inbound #5094: three SessionStart lines the person sees are hard to read. Verified in the tree: the
mixed-versions line repeats one version pair per plugin, the error summary names no error, and the Admin
line carries `.vscode/settings.json` advice. One error line across all plugins is not buildable (each
plugin's hook is its own process), so the summary names its errors instead, the issue's own alternative.

### CREATE

- [x] `release-freshness-sessioncheck.ps1`: `Get-LoadedVersionMix` returns `Uniform` and `Count`; the
  person's MIXED line puts the action first and names a shared version pair once with a count; BEHIND is
  action-first too. The model line keeps the per-plugin detail.
- [x] `sessioncheck-summary.ps1` (four byte-identical copies): `Get-SessionErrorSummaryLine` names up to
  three errors (text after `[ERROR]`, cut to 80 characters), then `+K more`.
- [x] `dev-preview-sessionstart.ps1`: `Write-DevPreviewLine` takes model-only context; the VS Code route
  advice goes there, out of the person's line.

### TEST

- [x] `release-freshness-sessioncheck`: 50 passed (uniform collapse, differing pairs keep names, action first).
- [x] `sessioncheck-dispatch`: 101 passed (named errors, single, truncation, `+K more`, byte-identical copies).
- [x] `dev-preview-sessionstart`: the new asserts pass. The suite ends early on a fixture crash that is on
  `main` too, and that crash hid a failing Admin assert: filed as #5096, not repaired here.

### DEPLOY: feat/5094-sessionstart-owner-lines

The SessionStart lines you see are shorter and lead with what to do (#5094). When every dkj plugin
loads the same project/user version pair, the update line names that pair once with a count instead of
once per plugin, and starts with `Run /dkj-repo-workflow:update-plugins, then restart the session:`;
the out-of-date line starts with that action too. A session-check error summary now names the errors
(up to three, then `+K more`) instead of only counting them and asking you to ask Claude. The Admin
line keeps to its URL: the `.vscode/settings.json` routing advice goes to Claude's context only.

**Score:** 2

#### What makes this deploy extra special

At session start the owner can read which check failed and what to run, without asking.

**Score:** 2

#### Pull Request

SessionStart owner lines: collapse a uniform version pair, name the errors, keep the Admin line to its URL

