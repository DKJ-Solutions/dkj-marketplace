## fix/5363-asana-comment-form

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

#5363: Windows PowerShell 5.1 drops the `"` embedded in a native command's argument, so `-Html -Body`
with `href="..."` printed `href=...`. The three comments are fixed forms, so the script composes them from
`-IssueRef` instead, and no attribute quote crosses a command line.

### CREATE

- [x] `asana-task-lib.ps1`: pure `Get-AsanaIssueFormBody -Form created|waiting|closed -IssueRef [-Html]`, wording identical to `asana-closed-message.ps1`'s forms
- [x] `asana-comment-text.ps1`: `-Form` + `-IssueRef`, refusals beside `-Body`/`-Robot`, usage notes why
- [x] `report-issue` SKILL.md: the closed, created and waiting recipes take `-Form`

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: exact strings for each form (html and plain), assignees, 7 refusals, and a native `powershell.exe -File` call that keeps `href="..."` -- 1358/1358 green

### DEPLOY: fix/5363-asana-comment-form

`report-issue`'s Asana comments keep their link when composed from Windows PowerShell 5.1 (#5363).
`asana-comment-text.ps1 -Html -Form created|waiting|closed -IssueRef <owner>/<repo>#<n>` now writes the
three fixed forms itself, so the `href` quotes no longer travel through a native command line, where 5.1
dropped them and left html that Asana's `html_text` rejects.

**Score:** 3

#### What makes this deploy extra special

A colleague's Asana task gets its `created:` or `closed` comment with a working link, without a session
repairing the quotes by hand first.

**Score:** 2

#### Pull Request

asana-comment-text composes the fixed forms from the issue ref

