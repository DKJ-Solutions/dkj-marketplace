# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

### DEPLOY: feat/4607-specialists-seam-to-dkj · 20261130-082653Z

The specialists seam moves from `.claude/specialists/` to `.dkj/dkj-subagents/`, out of Claude Code's
protected path, so editing a lens or the roster no longer prompts for permission. Every shared reader
still finds the old folder, and the `roster-sessioncheck` hook names the one command that moves it,
`move-seam.ps1` in the
[`sync-roster`](../../plugins/dkj-subagents/dkj-subagents-developers/skills/sync-roster/SKILL.md) skill
(#4607).

**Score:** 3

#### What makes this deploy extra special

A consumer's specialists folder leaves `.claude/` with one command, and from then on a lens or roster
edit no longer stops for a permission prompt that no allow rule could pre-approve. Nothing breaks before
the move: the old folder keeps working until you run it.

**Score:** 3

#### Pull Request

Move the specialists seam to .dkj/dkj-subagents/

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-subagents-alpha

[PR #4614](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4614)

---

