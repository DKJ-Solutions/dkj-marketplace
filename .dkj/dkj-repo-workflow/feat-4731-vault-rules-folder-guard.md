## feat/4731-vault-rules-folder-guard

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

Every lifehub skill that writes into a vault refuses a target inside the rules folder the consumer's facts name, and says so in one line.

### CREATE

- [x] `vault-schema.md` gains *The rules folder: no writer writes there*, and its intro says that rule
      holds for every vault write, with or without properties.
- [x] Ian's manual and `dossier-wordcount` (the one writer that did not read `vault-schema.md`) point at it.

### TEST

- [x] Every lifehub skill that writes into a vault already reads `vault-schema.md` (grep), except
      `dossier-wordcount`, which now links the section; no script is involved, so the lint gate is the test.

### DEPLOY: feat/4731-vault-rules-folder-guard

The lifehub vault writers now refuse any write into the vault's rules folder the consumer names, and report
the refused path in one line instead
([`vault-schema.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/vault-schema.md#the-rules-folder-no-writer-writes-there), #4731).

**Score:** 1 -- it prevents a failure that has not happened yet: a mail or web post imported by an
unattended skill landing in the rules folder, where specialists would read it as a house rule.

#### What makes this deploy extra special

A lifehub user who names a rules folder in their facts gets a guard against injected house rules; one who
names none sees no change.

**Score:** 1

#### Pull Request

Lifehub vault writers refuse the house-rules folder

