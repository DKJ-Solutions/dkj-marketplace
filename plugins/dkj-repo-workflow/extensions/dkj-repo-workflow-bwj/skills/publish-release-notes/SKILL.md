---
name: publish-release-notes
description: >-
  Finish a BWJ store cut the owner asked for: build the release-notes page, publish it to the shared
  pages worker, verify the served bytes, close out on the URL. Only when cut-release says the page is
  owed and the note is committed; never on its own.
---

# publish-release-notes -- the cut session ends on the shared page

**The owner's expectation** ([#4610](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4610),
measured at a store's v1.10.0, November 30, 2026): every cut session **ends** on a release-notes page
that can be shared with colleagues straight away. Before this skill that took four manual steps after the
cut, listed only in `prepare-release`'s runbook days ahead, and the cut's own receipt said the session
could be cleared before any of them had run.

## When it runs

`cut-release` prints the step itself in a store that answers `Get-BwjPagesConfig`: it leaves out its own
"cleared" receipt and ends on **"The release-notes page is still OWED"**. Then, in the same session:

1. **Brief the note-writer** with the cut's draft and its task record, and commit the finished note as
   `release: vX.Y.Z release notes` (the subject the cut prints), then push it.
2. **Run this skill**, from the root of the store repo:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/publish-release-notes.ps1"
```

Publishing is outward-facing, and it is covered here because it is the closing step of a cut that was
asked for: the constitution's release rule names those steps up to and including publishing the release
document. Outside such a cut the line is typed by a person, as [`publish-page`](../publish-page/SKILL.md)'s
own is.

## What it does, and where it stops

In order, stopping at the first that fails:

| step | what is checked or run |
|---|---|
| seam | `Get-BwjPagesConfig` answered in `scripts/repo-config.ps1`, or this is not the BWJ pages route |
| version | `-Version`, or the newest `vX.Y.Z` tag on HEAD's history |
| note | a commit `release: vX.Y.Z release notes` **after** the tag on HEAD's history, **pushed**, with a clean working tree. The page is built **from** the tree, so publishing before that would send a draft or an uncommitted edit to everyone holding the link |
| login | `publish-page -Kind notes -CheckAuth`, so a missing token or login stops before anything is built |
| build | `dkj-repo-workflow`'s `build-release-notes-page.ps1`, **without** `-Worker` |
| publish | `publish-page.ps1 -Kind notes`, which reads KV back and fetches the public URL |

## The close-out

**A green run leads with the verified URL**, on a line of its own, and only then says the session can be
cleared. The URL is read from `publish-page`'s `Close-out:` line, which prints only after the public URL
served the uploaded bytes ([#4323](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4323),
[#4347](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4347)). Give that link first, before the
local Admin page and the GitHub release URL.

**Any other ending says the page is still OWED**, names why, prints the command that finishes it and
exits 1. It never says "cleared": the page is what the owner expects at the end of the session.

## Parameters

| parameter | what it does |
|---|---|
| `-Version <X.Y.Z>` | the release; defaults to the newest `v*` tag on HEAD's history |
| `-All` | passed to `publish-page`: upload every page whatever this machine's record says |
| `-RootOverride <path>` | the repo root, when the run does not start inside the checkout |

## Important

- **It never writes the note.** The writing is the note-writer's; this skill refuses until the commit is
  there.
- **This script is maintained in the source repo**; do not modify it locally in a store.
