## fix/5095-update-plugins-stale-record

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

#5095: a project record whose `projectPath` differs from the checkout's path only in letter case is
left behind by `claude plugin update`, which answers "already at the latest version". Our resolver
matches case-insensitively and keeps running the old copy. Verified in the code: step 2 counted that
sentence as current, and step 2b ran `move-scripts-pin` without `-Version`, so the stale copy pinned
to its own version and printed `[OK]`.

### CREATE

- [x] Step 2: after the calls, each `update` target's resolved copy (`Get-PluginResolution`) is read
  against the marketplace clone's `plugin.json` version. An older copy prints a red `[STUCK]` line
  with the reinstall commands at its own scope, is not counted as already current, and fails the run.
- [x] Step 2b: `-Version <the clone's bwj release>` goes to `move-scripts-pin`. A resolved copy that
  differs from the clone is not run, and a `[STUCK]` bwj record skips the step.
- [x] Skill page: one sentence each at step 2 and step 2b.

### TEST

- [x] `update-plugins.tests.ps1`: 262 pass, 0 fail. New scenarios 42-46 cover a stuck record, a
  genuinely current one, `-Version` on the probe and on the move, the refusal on a differing copy, and
  a stuck bwj record skipping step 2b.

### DEPLOY: fix/5095-update-plugins-stale-record

`update-plugins` no longer reports a checkout as current when the CLI's update left its record behind
(#5095). After the update calls it compares the version this checkout actually runs with the
marketplace clone's. An older copy gets a red `[STUCK]` line with the reinstall commands, and the run
fails instead of counting it as "already at the latest version". In a bwj store, step 2b now moves
the Asana workflows' scripts pin to the clone's release, never to the version of whichever copy of
`move-scripts-pin` resolved, and it refuses to run a copy that disagrees with the clone. A pin left
behind under a green line, which kept the fixes of #5058 and #5066 out of a store, is now reported.

**Score:** 3

#### What makes this deploy extra special

A checkout that `update-plugins` cannot actually move is named, together with the commands that move
it, instead of being reported as current.

**Score:** 3

#### Pull Request

update-plugins: a record the CLI's update leaves behind the clone is reported, and step 2b pins to the clone's release

