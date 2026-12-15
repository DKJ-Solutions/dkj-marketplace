## feat/5155-auto-repair-tail-fold-and-contract

> **Marks:** `- [ ]` open, `- [x]` done, `- [~]` dropped with the reason on the line. open-pr and
> ship-pr refuse while any step is still open, and there is no `-Force`.
>
> **FOUR `###` HEADINGS, AND NEVER A FIFTH** -- PLAN, CREATE, TEST, DEPLOY. Anything else is a
> `####` under one of them; a note about this branch goes under the first of the four, never above it.
>
> **DEPLOY takes no steps and is WRITTEN LAST**, once TEST says what the branch did: it travels verbatim
> into `CHANGELOG.md` at the merge. Only the PR title under it is written at creation. In each tier, write the reason
> for the score ABOVE the Score line -- anything below it is discarded.
>
> Relative links in that text resolve FROM THIS DIRECTORY -- `CHANGELOG.md` sits here too, so
> write each path exactly as it reads in this file.
>
> For tier 2 audiences: the user who relies on what this repo ships, and decides whether to take the next version -- a subscriber of a service, or the user of a tool, its own maintainer included. That reader and nobody else -- what matters only inside this repo belongs under the first
> `**Score:**`; if the change does not reach that reader, N/A is a complete answer. **One hop and no
> further:** where that reader is itself a business, score against the party that runs the upgrade,
> never its own customers.

### PLAN

Step 2 of #5155 (step 1 shipped in #5159). I walked every remaining check that emits `[ERROR]` and decided, per kind of error, whether the repair is mechanical and runs inside a procedure that already exists (#5138):

- **Tail added.** `check-unfolded-entry`: the trunk carries an unfolded entry, so run the fold (the bounded trunk exception). `check-script-contract`: the workflow folder is still under its old name (Part 1 of `adopt-dkj-repo-workflow`, one `git mv`); the branch-prefix table differs, or `Get-TriageLabels` lags behind (in both cases, replace with the blueprint record).
- **No tail, because each needs a judgement.** always-on over budget (what to cut); claude-home gone, unparseable or polluted (read the snapshot first); git-identity mismatch (which account is right); companion-plugin missing (enable the companion, or disable the plugin); consumer-prose retired name or inverted supremacy (rewrite the prose as a pointer); script-contract with the folder missing (`/adopt-dkj-repo-workflow` is operator-typed), a lib or function missing, or no repo root.

### CREATE

- [x] End the four mechanical [ERROR] lines in `(auto-repair)`, in both copies of `check-unfolded-entry.ps1` and `check-script-contract.ps1`.
- [x] Pin the tail on each of the four lines in the suites that already build those failures.

### TEST

- [x] No suite pinned any of the four lines verbatim (grep over `*.tests.ps1`), so nothing breaks. New asserts in `unfolded-entry-gate`, `script-contract` and `script-contract-tables` hold the tail; ship-pr's gate runs them.

### DEPLOY: feat/5155-auto-repair-tail-fold-and-contract

Four more session-check errors no longer wait on the person. They now end in `(auto-repair)`, so per the constitution's rule (#5138) the session repairs them in its first turn: an unfolded changelog entry on the trunk (`unfolded-entry-sessioncheck`, which runs the fold), and three `script-contract-sessioncheck` errors (the workflow folder under its old name, a branch-prefix table that differs from the shared one, and a `Get-TriageLabels` that lags behind the canonical set), each repaired by an existing adopt step or a blueprint record. Errors whose repair needs a judgement keep no tail (#5155, second step).

**Score:** 3

#### What makes this deploy extra special

A skipped fold or a stale seam lib used to sit at session start until the person read it and acted on it. Now the session carries out the repair itself, before the first assignment.

**Score:** 2

#### Pull Request

Auto-repair tail on the fold and script-contract errors (#5155 step 2)

