# Changelog

## [Unreleased]

**0 / 1 patch entry** <!-- pending-tally -->

### DEPLOY: fix/4578-guard-backtick-escape · 20261129-165713Z

The trunk guard now lets a `release:` or `fold:` commit through when its `-m` adds a trailer with
PowerShell's backtick-n escape (#4578). It judges the literal text before the first backtick or `$`, and a
refused message now names the two-`-m` form.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

guard-working-copy reads a backtick escape in -m as literal

Plugins: dkj-repo-workflow

[PR #4587](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4587)

---

