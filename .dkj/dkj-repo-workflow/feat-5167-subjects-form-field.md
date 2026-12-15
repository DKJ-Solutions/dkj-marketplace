## feat/5167-subjects-form-field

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

Inbound #5167: a life hub records each subject note's form (`Wiki` or `Thesis`) in a base field, and
`Kind` cannot stand in for it (4 of 27 `Kind: Research` notes are theses). Ian sets the field, Auden
names the thesis structure, and the research-dossier route in `inbox-sweep` points at the rule.

### CREATE

- [x] Ian's manual: new rule *A subject note records its form* after the encyclopedia layout
- [x] Auden's manual: *The thesis structure* under *What Auden covers*
- [x] `inbox-sweep`: the research-dossier line points at the form rule

### TEST

- [x] Docs only; the integrity and contract gates run in `ship-pr`.

### DEPLOY: feat/5167-subjects-form-field

**A life hub's subject notes now record their form, `Wiki` or `Thesis`** ([#5167](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5167)).
Ian sets the form field whenever he writes a subject note (`Wiki` for the encyclopedia layout,
`Thesis` for a full research report, which does carry sources), and Auden's manual names the thesis
structure (*About this report*, *Summary*, *Foreword*, numbered chapters, *Bibliography*,
*Appendices*) so his report matches `Form: Thesis`. The note's kind cannot stand in for it: in one
hub only 4 of 27 research notes were theses. A hub that carried the rule in its own schema can drop
that bridge once it takes this release.

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the entry above.

**Score:** N/A

#### Pull Request

lifehub: Subjects notes carry a Form field (Wiki or Thesis)
