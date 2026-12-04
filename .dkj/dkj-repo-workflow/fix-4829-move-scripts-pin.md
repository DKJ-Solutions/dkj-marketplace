## fix/4829-move-scripts-pin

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

Nothing moved the ref: pin in a store's placed Asana workflows (Dependabot does not read a with: ref: input), and the session check ignored the pin value, so a stale pin was invisible. Add a script that moves the pin to the running release and a session-check finding that names a pin older than the plugin.

#### Verified on pickup

- The symptom stands: Dependabot updates `uses:` references, and the pin is a `with: ref:` input to `actions/checkout`, which it never reads.
- One claim in the report does not: "the session check does report the files as differing". The check compares the files with the pin value ignored, by design (#4351), so a pin left behind was reported by nothing. The `[ERROR]` the reporter saw comes from template changes in the rest of the file, a separate finding.
- The issue left the mechanism to the source repo. Chosen: a script the session check names, rather than a hook in `update-plugins`, because `update-plugins` belongs to `dkj-repo-workflow`, which cannot depend on this extension, and the session check already runs in every store at every session start.

### CREATE

- [x] `scripts/lib/scripts-pin-rules.ps1`: one definition of the pin (regex, the release it names, the rewrite), shared by the hook and the script.
- [x] `scripts/task/move-scripts-pin.ps1`: reads the commit of this plugin's release tag (`git ls-remote`, peeled) and rewrites every placed workflow's pin line, keeping the file's line endings; a copy that differs beyond its pin is left alone (exit 2) unless `-TakeTemplate`; `-DryRun`, `-Version`, `-Commit`.
- [x] `closed-message-sessioncheck.ps1` finding 2b: a pin naming a release older than the plugin's own `plugin.json` version is one `[ERROR]` line naming each workflow and the script. A pin naming no release (`main`, a SHA without `# vX.Y.Z`) is not judged.
- [x] `adopt-dkj-repo-workflow-bwj` step 1 documents the script in place of "move the line by hand".

### TEST

- [x] `move-scripts-pin.tests.ps1` (new, 22 asserts): the rules, the measured v7.3.0 to v8.5.0 move (only the pin changes), CRLF kept, `-DryRun`, a differing copy left and then taken with `-TakeTemplate`, bad input refused.
- [x] `closed-message-sessioncheck.tests.ps1`: pin behind, on, and ahead of the plugin, unjudged pins, phone-factory's one workflow (106 asserts, green).
- [x] Reviewed by Victor, Sebastian and Edith. Taken: every pin line must already match before "already current"; `-Commit` checked case-sensitively and anchored at `\z`; a BOM is kept; exit codes documented; "no single release" wording. Declined: a tag with no peeled line, because `ls-remote` asked for `^{}` returns it for every annotated tag.

### DEPLOY: fix/4829-move-scripts-pin

A store's Asana workflows load the shared scripts at a pinned release, and until now nothing moved that pin, because Dependabot does not read it. So a store kept running whatever release it was last set up with. smartwatchbanden was still on v7.3.0 under plugin v8.5.0, and the renamed `— Claude Code automation 🤖` header never reached its closed messages. Every session start in a store now reports a pin older than the plugin, and `move-scripts-pin` (in `adopt-dkj-repo-workflow-bwj` step 1) moves it to the running release in one command. It changes only the pin line, and a copy that differs from the template in other ways is left for the maintainer.

**Score:** 4

#### What makes this deploy extra special

The session check used to ignore the pin on purpose, so that a pin would never be read as a stale copy, and that made a pin left behind invisible. The pin's definition is now one lib that the hook and the script share.

**Score:** 2

#### Pull Request

A store's pinned scripts ref is moved by a script and reported when behind

