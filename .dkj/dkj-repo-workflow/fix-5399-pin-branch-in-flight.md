## fix/5399-pin-branch-in-flight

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

Issue #5399. The proposal holds: read the age of the remote tip before choosing the line. One refinement: a branch
this checkout holds itself is its own parked run, so it stays a failure however fresh it is.

### CREATE

- [x] `update-plugins.ps1` step 2b reads the tip's age and skips a pin branch in flight (under 30 minutes, no PR, not local).
- [x] The `update-plugins` skill page says so, and the plugin mirror is rebuilt.

### TEST

- [x] Scenarios 35e to 35i: fresh, fresh with a closed PR, fresh but local, old, and dated in the future.
- [x] `update-plugins.tests.ps1`: 308 pass, 0 fail, before 35i was added; the test gate at the PR runs it with 35i.
- [x] Independent code review of the diff.

### DEPLOY: fix/5399-pin-branch-in-flight

`update-plugins` no longer fails on an Asana scripts pin that another machine is shipping at that moment. Step 2b
reads how old the branch on origin is before it judges a branch without a pull request.

**Score:** 2

#### What makes this deploy extra special

In a BWJ store, updating on two machines right after a release no longer turns one run red, and no longer
advises you to ship or delete the branch the other run is using. A pin branch without a pull request, pushed
under 30 minutes ago from elsewhere, is reported as probably shipping and skipped. An older one, or one your own
checkout parked, still fails with the way to finish it.

**Score:** 2

#### Pull Request

update-plugins no longer fails a scripts pin another run is shipping

