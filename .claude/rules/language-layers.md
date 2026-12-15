---
description: Which layers of the repo are English, and the deliberate exceptions
paths:
  - "scripts/**"
  - "plugins/**/scripts/**"
  - "plugins/**/hooks/**"
  - ".github/**"
  - "releases/**"
  - ".dkj/dkj-repo-workflow/releases/**"
  - ".dkj/dkj-repo-workflow/CHANGELOG.md"
  - ".gitignore"
---

# Language — which layers are English, and the exceptions

The norm itself lives in [`this-repo.md`](this-repo.md#language) because it governs every turn. **This
file is the per-layer detail**, path-scoped so it loads when you actually touch one of those layers
rather than in every session. The encoding rules for scripts (emitting and reading non-ASCII) are not
language rules and live in [`script-encoding.md`](script-encoding.md), scoped to `**/*.ps1`
([#4686](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4686)).

Two consequences of that scoping, both deliberate:

- It is **lost after a `/compact`** until a matching file is read again — documented behaviour for
  `paths:`-scoped rules. That is acceptable here precisely because the content only matters while you
  are editing one of these files, and editing one means reading one, which reloads this rule. Anything
  that must hold *regardless* of which files a turn touches does **not** belong here; the session-reply
  language rule is the example, and it stayed in `CLAUDE.md` for exactly this reason.
- Dropping the `paths:` field would make it load unconditionally with the same priority as
  `CLAUDE.md` — which would restore compaction-survival and **save nothing**. The saving is the
  scoping.

The list below is meant to be exhaustive. If it ever undercounts a layer, that is a gap to close on
discovery — as an earlier pass did for `.github/workflows/ci.yml` — not a quiet exception to the norm.

- **The script layer is fully in scope.** Every `.ps1` file under `scripts/**` (and the shared
  mirrors under `plugins/*/scripts/`), the hooks, the tests, and
  `.github/**` (the workflows, the issue templates, and the PR template) are English throughout —
  comments, docstrings, console output (`Write-Host`/`Write-Error`/`Write-Warning`/`throw` text), and
  workflow/template body text. `ci.yml` was translated on July 26, 2026, closing the gap a
  documentation audit found between this claim and the actual repo state — a CI workflow, matching none
  of the exceptions below, had simply been missed. New scripts and edits are written in English; no new
  non-English text is added anywhere in scope.
- **The root `.gitignore` is in scope, and it is the second gap this list has had to close.** Its four
  section comments were Dutch until August 15, 2026, found by a copy-editing sweep looking for exactly
  this — while the long explanatory blocks lower in the same file (the PowerShell cache, the
  release-notes page and its token) had been written in English all along, so the file read as
  half-translated rather than deliberately Dutch. It matches none of the exceptions below, and this
  repo being public makes it one of the first files a visitor opens. The same sweep found a layer this
  file **cannot** reach at all — the GitHub repo description and the inbound labels' descriptions live in
  repo settings, not in the tree — which is worth knowing before treating this list as complete: it is
  exhaustive over the tree, and the tree is not the whole product.
- **Script-*generated* document content is in scope too.** The `CHANGELOG.md` sections, release notes,
  that `scripts/lib/release-lib.ps1` builds are English going forward (it built per-plugin CHANGELOGs
  too until August 8, 2026, when those files were retired): its
  document-generating template strings (the category labels, the reference line, the
  `## Releases`/plugin-CHANGELOG intro texts, the date label) were translated in that pass.
  `CHANGELOG.md` itself is now fully English (its intro paragraphs and every `## Releases` reference
  line were translated on July 22, 2026 — Dave's decision). The archived changelog notes
  (`.dkj/dkj-repo-workflow/releases/changelog/*.md`) stay in their original language, so older ones
  remain Dutch.
- **Script encoding is a separate rule, not a language one.** That a `.ps1` is ASCII (a character it must
  emit is written as a code point) and that a native command's data output is never decoded with the
  console code page are in [`script-encoding.md`](script-encoding.md).
- **Technical identifiers/flags** keep their original form — the scaffold marker `VUL-IN` (used across
  the plugin's scaffold scripts, e.g. `bootstrap.ps1`, `new-branch.ps1`) is one example; Dave's
  explicit decision. The job id **`lint-en-tests`** in [`ci.yml`](../../.github/workflows/ci.yml) is a
  second, higher-stakes one: it is the exact name GitHub's `main` ruleset requires as a passing status
  check before any PR can merge. This is not a forgotten translation — renaming it would silently break
  that binding, and every future PR would sit unmergeable (`BLOCKED`, waiting on a check that no longer
  exists) until someone traced it back to the rename, a failure that would surface only at the next PR
  rather than at the moment of the change. It stays Dutch-shaped on purpose.
- **Legacy back-compat markers** deliberately keep recognizing existing, not-yet-migrated consumer
  content and are not translation debt: the slot heading `## Specific to this repo` alongside its legacy
  predecessor in the drift-check (`scripts/lint/check-consumer-drift.ps1`) and the bootstrap templates,
  and the `[ERROR]` marker alongside its legacy predecessor in the consumer session hook
  (`consumer-sessioncheck.ps1`), and — since [#1769](https://github.com/DKJ-Solutions/claude-code-specialists/issues/1769) —
  the retired marketplace name `claude-code-specialists` matched alongside `dkj-claude-plugins` in the
  teardown script's `settings.json` probe (`specialists-teardown/teardown.ps1`): a consumer that has not
  yet done the flag-day re-install still carries the old name in every `enabledPlugins` key. Since
  [#5175](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5175), the Dutch heading
  `Bewerkingsgeschiedenis` in the default of `-LogbookHeading` in the lifehub's
  `dossier-audit/audit-dossiers.ps1`: a hub page written before the heading became `## Log` still carries it.
- **History** — the archived per-release notes under `.dkj/dkj-repo-workflow/releases/changelog/*.md` (at
  `releases/development/*.md` until August 26, 2026, #914) are this repo's narrow
  exception to the norm and may remain in their original language (older ones are Dutch).
  `CHANGELOG.md` and the release history (both under the workflow folder since August 27, 2026, named
  `contributing-davekjohn/` then, `dkj-policy/` from September 5, 2026, #1437, `.dkj/dkj-policy/` from November 7, 2026, #3870, and `.dkj/dkj-repo-workflow/` since November 17, 2026, #4209 --
  the changelog beside this folder's contributing page, the list as `releases/history.md`) are themselves fully English (translated July 22, 2026,
  Dave's decision), so the exception no longer covers them.

Decision by Dave, July 20, 2026 (repo-wide English) — the decision that in turn prompted the
system-wide norm — sharpened July 21, 2026 to make explicit that it covers the script layer and
script-generated content, not only docs/manuals/agent-defs, and sharpened again July 26, 2026 to make
explicit that `.github/**` is covered too, after a documentation audit found `ci.yml` had been missed.

**A verification lesson from that same audit, worth keeping even though its concrete exception has since
closed:** a name that looks non-English is not automatically translation debt. Check first whether it is
the live name of an *external* object — one this repo does not define and cannot rename unilaterally
from a documentation pass. If it is, the doc may cite that name as-is (citing reality is not a language
violation), and the fix runs in one direction only: the object gets renamed first, by whoever owns that
object's security binding, and the doc follows — never the reverse. The job id `lint-en-tests` is still
such a name, cited as-is; the history of the ruleset that binds it is in
[Sylvester's lens](../../.dkj/dkj-specialists/lenses/specialist-05-15-lens.md#the-ruleset-enforcing-the-ci-gate-and-the-snapshots-that-went-stale).
