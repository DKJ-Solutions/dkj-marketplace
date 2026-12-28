## fix/5460-asana-comment-text-utf8-bytes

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

`asana-comment-text.ps1` loses the em dash and the robot of its header on a console whose code page is not
UTF-8 (#5460). The issue proposes setting `[Console]::OutputEncoding`; `.claude/rules/script-encoding.md`
forbids that, because it changes the console for every process on it. So the script writes the UTF-8 bytes
to stdout itself, which touches no shared state.

### CREATE

- [x] `asana-comment-text.ps1`: run as its own process with redirected output, it writes UTF-8 bytes to stdout; called from another script it stays on the pipeline

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: a child on a code page 850 console of its own, its raw bytes compared; 1388 passed
- [x] The same run against the old script gives `2d` and `3f 3f` for the dash and the robot, so the assert can fail

### DEPLOY: fix/5460-asana-comment-text-utf8-bytes

`asana-comment-text.ps1` now hands over the automation header intact on every console. On a console with
another code page than UTF-8 the header came out as `- Claude Code automation ??`, and a session that posted
it as the page says put a broken line on an Asana card that nobody can edit afterwards. The script now writes
UTF-8 bytes itself when it runs as its own process.

**Score:** 2

#### What makes this deploy extra special

The line that tells a colleague that a comment is automated always shows its dash and robot on the Asana
card. Before, on some computers it could show as question marks, for good.

**Score:** 2

#### Pull Request

asana-comment-text: the automation header survives a non-UTF-8 console
