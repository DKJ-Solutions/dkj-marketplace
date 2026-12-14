## fix/5100-update-plugins-35b-diagnostics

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

#5100 asks for the run's output on a failed 35b assert, so the next intermittent red names its own
cause. The cause itself (inferred: a late `gh` double under the parallel gate) is not repaired here,
because it was never measured; this branch makes it measurable.

The first CI run with the dump measured the cause, and it was not `gh`: 35d and 38 went red with a
plugin-update capture that had no measurable exit code (#1931). `update-plugins.ps1` counts that as a
failed update, so step 2b skipped before doing anything, and every pin-scenario assert was red by
construction. The scenarios chain (35-35d need 34's branch), so the fix is one re-run inside
`Invoke-UPPin`, only for a run that shows both the marker and the step-2b skip line.

### CREATE

- [x] `Assert-Has` and `Assert-Lacks` in `scripts/tests/update-plugins.tests.ps1` print the run's captured output on failure, once per run (`Write-RunOutputOnce`), for every scenario in the suite and not only 35x.
- [x] `Invoke-UPPin` re-runs a pin scenario once when step 2b was skipped because of an unmeasured capture (#1931), and returns a second unmeasured run as it is.

### TEST

- [x] The suite's own gate run through `ship-pr`; a passing run prints nothing new, because the dump fires only on a failed assert.
- [x] Standalone run of `update-plugins.tests.ps1` after the re-run: 262 pass, 0 fail. The re-run path fires only on a #1931 draw, which this run did not hit.

### DEPLOY: fix/5100-update-plugins-35b-diagnostics

When an output assert in `update-plugins.tests.ps1` fails, the suite now prints what the run printed
instead, once per run. Case 35b went red once on CI with exit 1 and neither of its expected lines, and
the log could not say which line came in their place (#5100). That dump then showed the cause: an
unmeasured plugin-update capture (#1931) makes step 2b skip, so the pin scenarios now re-run once when
that happens.

**Score:** 1

#### What makes this deploy extra special

N/A: a test-suite diagnostic that does not reach a plugin user.

**Score:** N/A

#### Pull Request

update-plugins.tests: pin scenarios survive an unmeasured capture, and output asserts print the run on failure
