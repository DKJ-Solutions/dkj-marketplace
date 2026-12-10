# Changelog

## [Unreleased]

**2 / 3 minor entries** <!-- pending-tally -->

### DEPLOY: fix/5001-pin-branch-without-pr · 20261210-091109Z

`update-plugins` step 2b no longer assumes that an existing Asana scripts-pin branch has an open PR. It
asks GitHub first (#5001). An open PR is still skipped, now by number. A branch with no PR, or with a
PR closed unmerged, now fails the run and names how to finish it, where it used to be skipped as
"likely still open" while the pin stayed behind under a clean receipt.

**Score:** 2

#### What makes this deploy extra special

A store maintainer whose earlier `update-plugins` run stopped halfway is now told to finish the pin
branch, rather than having the pin silently stay a release behind.

**Score:** 2

#### Pull Request

update-plugins step 2b: a pin branch without a PR is reported as parked, not in flight

Plugins: dkj-repo-workflow

[PR #5005](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5005)

---

### DEPLOY: fix/5003-gh-login-insecure-storage · 20261210-085420Z

`git-identity-sessioncheck`'s first way out of a gh/git account mismatch now says
`gh auth login --insecure-storage` under the per-folder `GH_CONFIG_DIR`, and why: a plain login put
the token in the OS keyring, whose active-account key every gh config folder shares, so following the
advice switched the whole machine to the other account (#5003), the failure #4961 set out to avoid.

**Score:** 2

#### What makes this deploy extra special

A maintainer who works in two GitHub accounts on one machine and follows the session check's advice
no longer logs every other session on that machine into the wrong account.

**Score:** 3

#### Pull Request

git-identity-sessioncheck option 1: log in with --insecure-storage

Plugins: dkj-repo-workflow

[PR #5004](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5004)

---

### DEPLOY: fix/asana-scripts-pin-8-11-0 · 20261209-154547Z

The Asana workflows check the shared scripts out at v8.11.0, the release this repo's plugins run, so
the messages they post on an Asana task use that release's wording.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Asana workflows: shared scripts pin moved to v8.11.0

[PR #5002](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5002)

---

