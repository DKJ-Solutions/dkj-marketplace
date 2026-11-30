---
name: notify-live
description: >-
  Tell the Asana tasks of the issues a store release carried that their work is now live. Use right after a release has gone live and been cut, or with -Issue -LiveSince right after an urgent push outside the release.
---

# notify-live -- the message after the release

An issue that is built but only visible after a release closes at the PR step, and its closed message
names the planned release under `WHEN IT GOES LIVE`, with the after-release marker on its block
([#3069](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3069); until #3328 the line under
its intro said *"becomes visible with the release named below"* as well). Until this skill nothing
told the task when that release had actually gone out, so the requester had to work out for themselves
whether the release day's release carried their work
([#3070](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3070)).

**It is a step a person runs, on purpose** (Maikel's decision on #3070). The live push is printed for a
person to run and never run by a script, so nothing automated knows the moment a release *is* live. A
step in the cut, or a `release: published` workflow, would say "live" while the store could still show
the old theme. [`prepare-release`](../prepare-release/SKILL.md)'s runbook prints this skill as the step
after the cut, so it is not forgotten.

## What the skill does

Run the shared script from the **root of the store repo**, after the cut:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/notify-live.ps1"
```

1. **The release** -- `-Version` (default: the highest `vX.Y.Z` tag) and the tag below it, compared as
   versions.
2. **The PRs** -- every `#<n>` in the range's first-parent commit subjects, kept only where that PR is
   merged and its merge commit is inside the range, whatever form the store merges in.
3. **The issues** -- the issues those PRs carried, each read with its comments and its last reopen:
   the ones they closed, plus the issue each head branch is named after and every `#<n>` in its body
   that GitHub confirms is an issue (#3498). A PR shipped with `-NoResolves` closes nothing, and its
   issues are exactly the ones this message exists for.
4. **The verdict** -- an issue is owed the message only where it is closed as completed, links exactly
   one Asana task (the same matchers the closed message uses, so it is the same task), has not been told
   yet, and its newest go-live block is this round's and carries the after-release marker. Every other
   issue is listed with the reason it is skipped. **An issue with no go-live block at all is owed too**
   (#4165): closed as completed, linking one task and not told yet, it gets the same plain "now live as
   version vX.Y.Z" message, and its row reads `no block`. The cut's audience note draws
   only from audience-tier entries, so this set is wider than the note: the cut's LEFT OUT comment names
   every audience-N/A entry this skill still tells, so the writer sees the gap before posting (#4625).
5. **The post** -- with `-Post` only: one comment per owed task, then a marker comment on the GitHub
   issue, so a second run tells nobody twice.

**Pass it the live-push record the cut read** (`-LivePushRecord`, #3176). An issue whose PR changed a path
the record marks `hold` is held and not told. That covers a theme file held back from the push, and an app
file whose `shopify app deploy` was not run. Without the record the script cannot see either, and an
app-only change would be announced with the release before its deploy ran. A record it cannot parse
refuses the run, and a merge whose files cannot be read leaves its issue unread rather than told.

**Read the dry run before `-Post`.** It names every issue and why it is owed, held or skipped, and prints
the message the first one would receive. Without a record, hold an issue out by hand with `-SkipIssue`.
With `ASANA_PAT` set, the dry run also reads every owed task once, so a task the token cannot see shows
as `NO ACCESS` before `-Post`, not after it
([#4147](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4147)).

**A failed Asana call gets a verdict, and only one kind is worth a rerun.** `NO ACCESS`: the token cannot
see the task (a private task, or a project the account is not in), so tell that requester by hand or ask
for access. `TOKEN`: Asana did not accept `ASANA_PAT`, so renew it. `REJECTED`: Asana refused the request
itself. `FAILED`: a network failure, a rate limit or a 5xx, and only this kind ends in *"run it again"*.
Measured on a store's v3.1.0: a task the account could not see answered HTTP 400, and the old advice to
retry could not succeed.

## After an urgent push outside the release: `-Issue` and `-LiveSince`

**An urgent push has no tag, so it has no range to read**
([#4633](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4633)). Measured in a store: an issue
shipped with `-NoResolves`, got its go-live block for the planned release, and was closed, so the closed
message said it goes live with Monday's release. The owner then approved an urgent push and it went live
the same day. Nothing told the task, and the next cut's run would have told it *"now live, as version
vX.Y.Z"* a week late, under a version it did not go live in.

So name the issues and the day instead of a release:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/notify-live.ps1" -Issue 622 -LiveSince 2026-11-30
```

Steps 1 and 2 are replaced by the issues you name; steps 3 to 5 are the same verdict, the same dry run and
the same marker. So an issue whose block was already told *live* at the close is skipped, and **the next
cut's run finds the marker and does not tell the task a second time.** The message says *"is now **live**
(since `<day>`), ahead of the planned release."* in place of the version.

- `-Issue` takes one number or a comma list (`-Issue "622,623"`), and needs `-LiveSince`. `-LiveSince` is
  `yyyy-MM-dd`, and a day after today is refused, because the message says the work *is* live.
- `-Version`, `-SinceTag`, `-SkipIssue` and `-LivePushRecord` are refused beside it: they all describe a
  release range, and this route has none. Name only the issues the push actually put live.
- **The urgent-push procedure is the store's own**, so it is the store's lens that prints this line as its
  last step, the way `prepare-release`'s runbook prints the plain run after the cut.

## The message

In the automation's form, like the closed message: the header, then
*"GitHub issue `<repo>#<n>` is now **live**, as version `vX.Y.Z`."*, then one fixed notice line saying the
review already took place on the preview, so nothing more is asked. Only the state word is bold.

**It is a notice, not a second review request**
([#3492](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3492)). The requester reviews on the
preview before anything goes live, and the closed message already calls that the last moment something
can change. Until #3492 this message said *"the review can start now"* and asked the go-live block's
question again, which contradicted the closed message.

## The parameters

| parameter | what it is for |
|---|---|
| `-Version <vX.Y.Z>` | the release that went live. Defaults to the highest `vX.Y.Z` tag |
| `-Issue <n>[,<n>]` | the issues an urgent push outside the release put live, instead of a release range (#4633) |
| `-LiveSince <yyyy-MM-dd>` | with `-Issue`: the day that push went live |
| `-SinceTag <vX.Y.Z>` | the tag the range starts at, instead of the highest one below `-Version` |
| `-Post` | send the messages. Without it nothing is written |
| `-LivePushRecord <path>` | the live-push record live-preflight wrote, as edited; an issue with a `hold` path is not told |
| `-SkipIssue <n>[,<n>]` | hold issues out by hand, beside or instead of the record |
| `-Repo <owner/repo>` | instead of `Get-RepoName` or the checkout's own |
| `-AsanaPat <token>` | instead of `ASANA_PAT` |
| `-RootOverride <path>` | the repo root, when the run does not start inside the checkout |

The exit code is `0` when every read and post succeeded, and `1` when one failed. An issue that could
not be read is named and not told, never guessed at.

## What it deliberately does not do

- **It writes nothing but the two comments.** No push, cut, tag, card move, task completion or label.
- **It prints nothing another person wrote** beyond an issue number. A failed Asana call reports its
  verdict, never Asana's message, the rule the closed message keeps; the message is read only to tell a
  task the token cannot see from another refusal.
- **It does not write the live-push record or decide its format.** live-preflight writes it, and its
  parser is `live-record-lib`, mirrored into this plugin byte-identical, so this script and the cut read
  one record the same way.

## Requirements in the consumer

`git` and `gh`, authenticated. **`ASANA_PAT` in the session's environment** (or `-AsanaPat`) -- the
personal token [`build-backlog-page`](../build-backlog-page/SKILL.md) reads too -- required by `-Post`
when a task is owed the message, and used by the dry run when it is set, to read the owed tasks. It reads `Get-RepoName` from `scripts/repo-config.ps1`
where the repo answers it. It refuses to run in this plugin's own source repo, which has no release to
announce.

## Important

This script is maintained in the source repo; do not modify it locally in a consumer. A change lands
first in the source and then travels via a release to the plugin mirror.
