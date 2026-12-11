## feat/5068-guard-bwj-subject-label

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

#5068: an issue concerning BWJ carries `bwj` here and is filed through `report-issue`, which gives it its
card, but nothing held that at the call. Twice on 2026-12-11 (#5046, #5058) a plain `gh issue create`
titled `dkj-repo-workflow-bwj: ...` went in without the label, and the card was born after the work.

Measured over the 208 issues filed here since 2026-12-01: all 4 that name `dkj-repo-workflow-bwj` in the
title carry `bwj`, while 2 of the 9 that name it only in the body are not BWJ issues (#5049, #4821). So
a new PreToolUse guard in the bwj extension, `guard-subject-label`, **refuses** a create on the source
repo whose title names the extension without its mirror label, and only **warns** where the body alone
names it. It sits beside the other create guards, so a store session filing with `--repo` is held too
(#4944), and it fails open with a warning wherever it cannot read the call.

### CREATE

- [x] `Get-GhIssueLabelCall` (the parser guard-reach-reason and guard-kind-label share) also returns
  `Title` and `TitleDynamic`; existing fields unchanged.
- [x] `asana-mirror-gate.ps1` gains `$script:AsanaMirrorSubjectTokens` beside the fixed-label table; the
  new pure `subject-label-rules.ps1` (`Get-SubjectLabelVerdict`) takes the required label from
  `Get-RepoMirrorLabel`, so there is no second repo list.
- [x] New PreToolUse hook `guard-subject-label.ps1`, registered in `hooks.json` behind the
  `gh issue create` pre-filter, modelled on `guard-kind-label.ps1` and failing open the same way.
- [x] The extension's README (ten hooks), `WORKFLOW-portable.md` and `report-issue` name the guard.

### TEST

- [x] New suite `guard-subject-label.tests.ps1` (50 asserts, registered in `suite-groups.json`): title
  refuse, `bwj` passes, retired repo name refused too, store repo not judged, body-only warns, run-time
  title unchecked, edit passes, heredoc-quoted create is no call, no title text on stderr. The sibling
  guard suites, the hook-pinning suites and `check-plugin-integrity` pass.
- [x] Live: the hook, fed a create shaped like #5058's filing, exits 2 with the refusal, and exits 0
  once `bwj` is among the labels.

### DEPLOY: feat/5068-guard-bwj-subject-label

A new `dkj-repo-workflow-bwj` guard, `guard-subject-label`, refuses a `gh issue create` on
`DKJ-Solutions/dkj-marketplace` whose title names `dkj-repo-workflow-bwj` while its labels lack `bwj`
(#5068). It points at `report-issue`, which labels the issue and gives it its card on BWJ's Asana board
at filing rather than after the work. Twice on one day (#5046, #5058) such an issue was filed with a
plain create and its card was born late.

Where only the body names the extension, the create passes with a warning: 2 of the 9 issues measured
that way were not BWJ issues. A store session filing with `--repo` is held the same way. A title or
labels the guard cannot read pass with a warning.

**Score:** 2

#### What makes this deploy extra special

Prevents a failure measured twice in one day: an issue about the BWJ extension filed without its card,
so BWJ colleagues saw the card start "in progress" for finished work.

**Score:** 1

#### Pull Request

guard-subject-label: a gh issue create naming the BWJ extension without 'bwj' is refused at filing

