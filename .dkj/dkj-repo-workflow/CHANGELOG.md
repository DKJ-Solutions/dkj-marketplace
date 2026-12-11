# Changelog

## [Unreleased]

**2 / 2 minor entries** <!-- pending-tally -->

### DEPLOY: docs/5046-requested-asana-comment-header · 20261211-111617Z

An Asana comment a session composes because the owner asked for it no longer carries the scripted
`— Claude Code automation 🤖` header: its first line names who posted it and for whom, in the
colleague's language (#5046). Scripted comments keep the header.

**Score:** 2

#### What makes this deploy extra special

Colleagues stop reading a hand-composed update as a scripted message.

**Score:** 2

#### Pull Request

A requested Asana comment gets its own disclosure line, not the automation header

Plugins: dkj-repo-workflow-bwj

[PR #5050](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5050)

---

### DEPLOY: fix/5041-prune-merged-spent-batches · 20261211-103825Z

`prune-merged -IncludeRemote` now hands over the delete line for a spent `merge-batch/*` branch on
the remote instead of keeping it as live work (#5041).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the fix: the CI batch sweep already deletes spent batches, so this only stops a manual
remote triage from misreading the ones it has not reached yet.

**Score:** 1

#### Pull Request

prune-merged recognises spent merge-batch branches

Plugins: dkj-repo-workflow

[PR #5048](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5048)

---

