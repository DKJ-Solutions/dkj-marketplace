## fix/4602-scheduled-task-pause-consent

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

Resolves #4602 (`bug-inbound`): in a claude.ai chat, pausing and rewriting scheduled tasks on a
goal-level request was refused by the auto-mode classifier in four of six calls, and all went through
after an in-chat yes to a named list. Verified against the tree: no lifehub skill or manual calls
`update_trigger` (the proposal's first home does not exist), and the `scheduled-tasks` skill covers
Desktop tasks, carries `disable-model-invocation` and never loads in a chat. The skill that does load in a
claude.ai chat is the orchestrator skill, which already holds the same lesson for `add_repo` (#4450), so
the rule goes there as its own section, placed before the `add_repo` passage that #4601 is editing on
another branch.

### CREATE

- [x] `dkj-subagents-alpha/skills/orchestrator/SKILL.md`: new section "Pausing or rewriting a scheduled
  task -- list it, then one yes": list each task with its action and ask one menu (shape B) before the
  first `update_trigger` call; a cloud task cannot reach a local vault, so moving one there is a recreate
  with `requires_local_device`, not a rewrite.

### TEST

- [x] Read the diff: one new section, the measurement quoted from #4602 with no personal value or path;
  the menu shape matches the `add_repo` passage beside it. Link and integrity checks run in ship-pr's gate.

### DEPLOY: fix/4602-scheduled-task-pause-consent

The orchestrator skill now tells a chat session to list each scheduled task with its intended action
(pause, rewrite, delete) and get one in-chat yes before calling `update_trigger`, instead of acting on a
goal-level request and meeting classifier refusals; it also notes that a cloud task cannot reach a local
vault, so moving one there means recreating it with `requires_local_device`
([`SKILL.md`](../../plugins/dkj-subagents/dkj-subagents-alpha/skills/orchestrator/SKILL.md), #4602).

**Score:** 2

#### What makes this deploy extra special

A chat session moving the owner's scheduled tasks asks once, up front, instead of half-failing a batch of
calls and retrying the refusals.

**Score:** 2

#### Pull Request

Pausing or rewriting a scheduled task: list it, then one in-chat yes

