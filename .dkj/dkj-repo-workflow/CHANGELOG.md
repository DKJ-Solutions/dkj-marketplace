# Changelog

## [Unreleased]

**0 / 1 patch entry** <!-- pending-tally -->

### DEPLOY: fix/5291-update-plugins-case-variant · 20261218-133515Z

**`update-plugins` no longer moves another checkout's plugin record while reporting success for this one**
([#5291](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5291)). Where a checkout's only project
record spells its path in other letter case (`...\bwj-development\<repo>` for `...\BWJ-Development\<repo>`),
the CLI could not find it from the real path and updated a different checkout's record instead, under an
`updated ... for scope project` line. That call is now held. The run then either counts the plugin as
current, or reports it `[STUCK]` with the uninstall-from-the-record's-spelling repair it already printed.
Measured in an `-AllCheckouts` run after the v8.19.0 cut, which moved three of another store checkout's
records.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

update-plugins: skip the project update when only a case-variant record exists

Plugins: dkj-repo-workflow

[PR #5293](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5293)

---

