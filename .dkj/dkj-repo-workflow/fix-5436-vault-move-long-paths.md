## fix/5436-vault-move-long-paths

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

Inbound #5436: under Windows PowerShell 5.1, `move-note.ps1` threw `DirectoryNotFoundException` in
`ReadAllText`/`WriteAllText` on a note past MAX_PATH (260). The scan reads before the move, so every
later run failed there, `-DryRun` included; and a folder move that made a path longer threw in the
rewrite, after the move, leaving the vault half-moved. Verified: the enumeration (`Get-ChildItem`) and
the folder move itself handle the long path, and only the two .NET file calls do not. The repair gives
those two calls the extended-length form (`\\?\`, `\\?\UNC\` for a share), which .NET Framework 4.6.2+
accepts without the long-path registry key.

### CREATE

- [x] `move-note.ps1`: `Get-IoPath` gives `ReadAllText` and `WriteAllText` the extended-length path on
  Windows (unchanged elsewhere); the printed paths stay plain. Docstring step 5 says so.

### TEST

- [x] `scripts/tests/vault-move.tests.ps1`: 39 passed, 0 failed. New: a folder move one level deeper
  with a note already past 260 characters: the dry run exits 0, the move exits 0, the link to the long
  note and the long note's own link are rewritten. Against the old script the same case is red with
  the reported `DirectoryNotFoundException`. `Invoke-Mover` now runs the child under `Continue`, so a
  child that throws is a failed assert rather than a crashed suite; fixtures are removed through the
  extended-length form.

### DEPLOY: fix/5436-vault-move-long-paths

`vault-move` now moves and rewrites notes whose path is longer than 260 characters under Windows
PowerShell 5.1. Before, such a note made every move fail during the scan, the dry run included, and a
folder move that made a path that long stopped halfway with the folder moved and only part of the
links rewritten.

**Score:** 3

#### What makes this deploy extra special

A deep vault with long reference titles can be reorganised again: a move no longer leaves dead links
behind when a path crosses 260 characters.

**Score:** 3

#### Pull Request

lifehub: vault-move reads and writes notes past 260 characters

