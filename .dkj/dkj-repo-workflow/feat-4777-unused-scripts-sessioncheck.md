## feat/4777-unused-scripts-sessioncheck

> **How this file is read.** A step is `- [ ]` until it is resolved -- `- [x]` done, or
> `- [~]` dropped with the reason, which exists so nobody ticks a box for work they did not do.
> open-pr and ship-pr both refuse while one is still open, and there is no `-Force`.
>
> **FOUR `###` HEADINGS, AND NEVER A FIFTH** -- PLAN, CREATE, TEST, DEPLOY are the whole top
> level. A section needing its own heading goes in as a `####` UNDER whichever of the four owns
> it. No gate in YOUR repo reads a heading, so this half is on you -- only the repo that authors
> this workflow refuses a fifth (Dave, August 26, 2026).
>
> **AND NOTHING BRANCH-SPECIFIC ABOVE THE FIRST OF THOSE FOUR HEADINGS** -- everything between the
> title and it is this guidance, which is identical in every branch document. A status line, a note about
> THIS branch or an instruction to a session belongs under one of the four, normally as a `####`
> in PLAN. THIS half open-pr refuses, in every repo, before the push -- it reads the shape, so a
> guidance block in your own language passes and your own paragraph here does not (Dave,
> August 26, 2026; refused since #1650).
>
> **DEPLOY takes no steps of its own, and it is WRITTEN LAST** -- it is what the branch DID, once
> TEST says so. Written while steps above it are still open it states an INTENTION, and no gate
> holds it against what landed: the step gate splits this file at that heading and counts only
> above it. The PR title is the one exception -- new-branch -Title writes it at creation, because
> open-pr composes the PR title from it. It is the one part of this file that travels verbatim
> into `CHANGELOG.md` at the merge. In each tier, write the reason
> ABOVE the Score line -- anything below it is discarded.
>
> Relative links in that text resolve FROM THIS DIRECTORY -- `CHANGELOG.md` sits here too, so
> write each path exactly as it reads in this file.
>
> For tier 2 audiences: the user who relies on what this repo ships, and decides whether to take the next version -- a subscriber of a service, or the user of a tool, its own maintainer included. That reader and nobody else -- what matters only
> inside this repo belongs under the first `**Score:**`. If the change reaches that reader
> not at all, N/A is a complete answer and the common one. **One hop and no further:** where that
> reader is itself a business, ITS own customers sit one hop past this repo and are never the reader
> here -- they take nothing this repo ships. Name the party that runs the upgrade, and score
> against them.
>
> The phase arc, the marks and the whole form: `DEVELOPMENT-portable.md`, which ships
> with this workflow.

### PLAN

A read-only session check that lists scripts no hook, workflow, skill, script or recorded run has touched (#4777).

#### Choices made on the issue's open questions

- **Where:** a core `dkj-repo-workflow` session check, found by the dispatcher like every
  `*-sessioncheck.ps1`; every repo running the workflow has a `scripts/` tree, so it is not DKJ-only.
- **Runs by Claude come from Claude Code's own transcripts, not a new PostToolUse hook.** The transcripts
  already log every tool call with a date; a hook would cost every Bash/PowerShell call a process start to
  record the same thing. Only a tool call's `"command"` naming the script counts as a run. Their reach is
  the harness's retention (30 days by default), and the check prints how far back it read.
- **Exempt by nature:** `scripts/repo-config.ps1` and test files; anything else via
  `Get-UnusedScriptAllowlist` (`@{ Path; Reason }`, the `Get-GitContentAllowlist` shape).
- **References** are counted only from sources that run something (scripts, tests, `SKILL.md`, CI
  workflows, `.claude/settings*.json`, `hooks.json`, `package.json`), by file name; prose docs do not count.

### CREATE

- [x] `scripts/lib/unused-scripts-lib.ps1` in the workflow plugin: candidates, reference scan, shell history, transcript runs
- [x] `hooks/unused-scripts-sessioncheck.ps1`: read-only, always exit 0, names the evidence it read and the way out
- [x] Cost measured and cut: 7.7 s to 2.1 s on this repo (a start-of-name lookbehind on the reference regex, 3.5 s to 1.0 s; transcripts read newest first, stopping once every candidate has a run)

### TEST

- [x] `scripts/tests/unused-scripts-sessioncheck.tests.ps1`, 29 asserts, registered in `suite-groups.json`
- [x] Review (code, security, copy) applied: references match case-insensitively (lower-cased text, 1.2 s against IgnoreCase's 2.6 s), worktree transcripts are read, more reference sources (`.github/actions`, `.psd1`, Makefile, pre-commit, husky, every skill page), a 64 MB cap on transcript and history files, `git log` only for the lines shown, and the warning names what it cannot see (glob or built-up names, other machines)
- [x] Run against this repo, 2.3 s: all 166 scripts under `scripts/` used; the one unreferenced script (`rename-team-family.ps1`) is correctly cleared by a Claude run in the transcripts

### DEPLOY: feat/4777-unused-scripts-sessioncheck

A new session check, `unused-scripts-sessioncheck`, lists the scripts under `scripts/` that no hook,
CI workflow, skill or other script names and that neither Claude's transcripts of the checkout nor the
machine's shell history show being run. It only reports; a script kept on purpose goes in
`Get-UnusedScriptAllowlist` in `scripts/repo-config.ps1` with its reason.

**Score:** 3

#### What makes this deploy extra special

A maintainer of a repo running the workflow sees at session start which helper scripts have gone
unused, so they can delete them instead of reading, reviewing and keeping them in step with the rest.

**Score:** 2

#### Pull Request

Session check: repo scripts nothing has used
