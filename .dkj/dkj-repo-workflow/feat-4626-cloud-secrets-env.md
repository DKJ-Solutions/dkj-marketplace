## feat/4626-cloud-secrets-env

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

Closes #4626. One new session check in `dkj-repo-workflow` that loads an allow-list of tokens
(`ASANA_PAT`, `CLOUDFLARE_API_TOKEN`) from a cloud-synced secrets file into the session through
`CLAUDE_ENV_FILE`, and reports present/missing keys. It is a `*-sessioncheck.ps1`, so the dispatcher
discovers it and no `hooks.json` entry is added. The password-manager provider the issue mentions as a
later option is out of scope.

### CREATE

- [x] `plugins/dkj-repo-workflow/hooks/secrets-env-sessioncheck.ps1` -- lookup (`DKJ_SECRETS_FILE`, then `%OneDrive%` / `%OneDriveCommercial%` `\.dkj\secrets.env`), allow-list read, file wins, POSIX-quoted append to `CLAUDE_ENV_FILE`, no value in output
- [x] `scripts/tests/secrets-env-sessioncheck.tests.ps1`, registered in `suite-groups.json` (hooks group)
- [x] the BWJ extension README names where the two tokens now come from

### TEST

- [x] the new suite: 19/19, including "no value reaches output", "a key off the allow-list is never written", the lookup order and a refused in-repo file
- [x] Victor + Sebastian reviewed: no blockers; applied -- a file inside a git tree is refused, a dangling `DKJ_SECRETS_FILE` is named, inline `#` comments cut, a refused line drops an earlier value, the report says "Bash commands"
- [x] `sessioncheck-dispatch.tests.ps1` still green (63/63) with the new check discovered

### DEPLOY: feat/4626-cloud-secrets-env

Every session now loads `ASANA_PAT` and `CLOUDFLARE_API_TOKEN` from a cloud-synced
`%OneDrive%\.dkj\secrets.env` (or the file `DKJ_SECRETS_FILE` names) at start, so a machine no longer
needs them set by hand and a stale machine token is overridden by the current one. The session start
names which keys are loaded, which come from the machine instead, and which are missing -- never a value.
A secrets file inside a git working tree is refused.

**Score:** 2

#### What makes this deploy extra special

For anyone who runs the Asana or publish-page steps on more than one machine: the tokens come from one
synced file, so the expired-token and missing-token failures of a release day stop recurring, with no
per-machine setup.

**Score:** 3

#### Pull Request

Load the workflow's tokens from a cloud-synced secrets file at session start

