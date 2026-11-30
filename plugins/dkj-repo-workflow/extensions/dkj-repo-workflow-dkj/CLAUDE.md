# CLAUDE.md — the dkj-repo-workflow-dkj extension

**This file extends the `dkj-repo-workflow` constitution (that plugin's own `CLAUDE.md`) for the repos of
DKJ-Solutions, and it never overrides it** (Dave, issue
[#2695](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2695), October 1, 2026). A repo
with `dkj-repo-workflow-dkj` installed imports it on the line directly below the `dkj-repo-workflow` import. Where
the two ever speak to the same question, `dkj-repo-workflow` wins.

It adds three chapters. The first is the tracker labels: **a `feat/` pull request and a new feature issue
carry `feature`, a fix carries `bug`, and never `enhancement`**, in every DKJ-Solutions repo (#2961).
How a repo still on `enhancement` moves over is in this plugin's README.

The second is the brand book, with two rules:

- **Start from it** — the [`dkj-brandbook`](skills/dkj-brandbook/SKILL.md) skill, which points at the
  stylesheet and theme script in `dkj-repo-workflow`'s [`assets/dkj-brandbook/`](https://github.com/DKJ-Solutions/dkj-marketplace/tree/main/plugins/dkj-repo-workflow/assets/dkj-brandbook/) and the
  rules in its [`README.md`](https://github.com/DKJ-Solutions/dkj-marketplace/blob/main/plugins/dkj-repo-workflow/assets/dkj-brandbook/README.md); a product page adds `house-product.css` after it, in this plugin. Every page, report or dashboard a
  DKJ-Solutions app renders starts from that stylesheet, and a repo adds its own domain layer on top
  without redefining a house token. Load the skill before any visual work. Where a repo's own lens
  names a style guide, that guide extends the brand book and does not replace it.

- **Change it at its source, never in the repo that uses it** (Maikel, October 13, 2026, as reshaped
  by Dave in [#3130](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3130), October 18,
  2026: the brand book lives in `dkj-marketplace`, no longer in the archived `dkj-brandbook` repo whose name it now carries; its files sit in
  `dkj-repo-workflow` since [#3531](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3531)). A repo's copy of
  `house-style.css`, `house-theme.js` or `house-product.css` is never edited, and the repo's own domain layer never redefines
  a house token or class. When a turn needs the brand book itself to change (a token value, a theme, a
  shared component's look), file an inbound issue (`feature-inbound` or `bug-inbound`) on
  `DKJ-Solutions/dkj-marketplace` naming what and why, keep working on the repo's own domain layer,
  and take the new copy once it has been released and the `dkj-brandbook` skill points at it. Only the
  repo's own domain layer (its own tokens, components and theme pair) is edited locally. **In
  `dkj-marketplace` itself this rule does not apply**: the change is made in `plugins/dkj-repo-workflow/assets/dkj-brandbook/` (the product layer: `plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-dkj/assets/dkj-brandbook-product/`).

The third is **what belongs in git** (November 19, 2026). Git carries what decides how an app works:
code, config, tests and their fixtures, and the docs about that code. Content the owner keeps up as a
*user* of the app (dossiers, notes, exports, a library, personal data) stays out of git, because every
edit to it would pay the whole branch, PR and CI cycle before it lands. It lives in a synced cloud store instead
(OneDrive, Google Drive or another synced folder; the repo's own facts name which), moved there by the
`move-data-to-cloud` skill of `dkj-specialists-developers` (#4571). Two quick tests: work a
`dkj-specialists-developers` specialist builds or tests belongs in git, and work only a
`dkj-specialists-alpha` specialist does (research, writing, planning, analysis) most likely does not.
Under doubt, ask whether changing it changes what the app *does*. If it only changes what the app
*shows*, it is data. **The one exception is content a deployed build reads in CI** (an Astro content
collection, for example). It stays in git, or moves to a store that build can reach, because CI has no
synced cloud store and moving it would deploy a site without it (#4332). The `git-content-sessioncheck` hook
names, at every session start, the content folders that keep paying that toll. A folder kept in git on
purpose, that exception included, goes in `Get-GitContentAllowlist` with its reason (this plugin's
README).

**This plugin reaches DKJ-Solutions only.** BWJ-Development has its own styling, so this extension is
never enabled there.
