---
name: accept-notebook
description: >-
  Accept a specialist's notebook from the vault so the specialist reads it, or show what changed in one. Use when the session check reports a changed notebook, or the owner says "accept Gwen's notebook".
argument-hint: "[-Id <group>-<id>] [-Apply | -Sync]"
---

# accept-notebook -- a vault notebook, accepted before it counts

A **notebook** is one specialist's still-settling preferences, kept in a folder of the repo's vault so the
owner can tune that specialist without the branch + PR cycle (#4717). The specialist reads only its
**accepted copy**, and this skill is the only way a copy changes. Why it has this shape, the three
layers and the bound of the trunk commit are in
[`CONTRIBUTING-portable.md`](../../CONTRIBUTING-portable.md#specialist-notebooks--the-fourth-trunk-exception).

## Run it

From the root of the consuming repo (in the source repo, its own `scripts/task/accept-notebook.ps1`):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/accept-notebook.ps1"
```

| Parameter | What it does |
|---|---|
| *(none)* | **Read only.** Every notebook's state, and for each changed one the lines that go (`-`) and come (`+`), plus anything that keeps it from being accepted. |
| `-Apply` | Accepts what changed: one commit on `origin/<trunk>` touching `.dkj/dkj-specialists/notebooks-accepted.json` alone, then the copies. Refused while a notebook breaks a rule. |
| `-Id <group>-<id>` | Limits the run to one notebook, e.g. `-Id 04-12`. |
| `-Sync` | Brings this machine's copies in line with what origin accepted: writes a copy accepted elsewhere, and removes a copy nothing accepted. Commits nothing. |

## -Apply is the owner's act

**It puts text in front of a specialist, so a session runs it only on the owner's word for that
acceptance.** Show the read-only run first and let the owner judge the lines. A notebook change a
session finds convincing is still not accepted until the owner says so. A line the run refuses is
rewritten in the vault by the owner, never softened by the session to get it through. **Every acceptance
shows up again at the next session start**: the session check lists each recent commit that changed the
accepted file, with its author (#4719), so one the owner did not make is seen and reverted.

## What the notebook may hold

Short preferences only: at most 2,048 bytes, no links, no code blocks, and no line asking for a push, a
delete, a publish, a credential, a network call, or for a rule to be set aside. A notebook that keeps
growing is a rule that has settled. The technical writer moves it into the repo lens through a branch + PR,
and the owner removes it from the notebook and accepts the removal.

## When it refuses

- **No `Get-SpecialistNotebookDir`**: the repo keeps no notebooks, and there is nothing to do.
- **The folder is not on this machine**: the vault is not synced here. The copies in force stay as they are.
- **`origin` refused the push**: either the trunk moved since the fetch (run it again) or a ruleset blocks
  direct pushes for this account (it needs the same bypass the fold commit uses). Nothing is in force
  until origin holds the commit.
- **Taking an acceptance back**: revert its `accept:` commit through a branch + PR, then run `-Sync`.
