# Where a lifehub skill finds its settings

**One mechanism for every lifehub skill** (`agenda`, `agenda-sync`, `ai-radar`, `dossier-audit`,
`dossier-wordcount`, `inbox-sweep`, `inbox-sync`, `log-mental-block`, `obsidian-issues-sweep`, `obsidian-mine-audit`, `someday-round`, `task-phases`,
`close-tasks`, and `obsidian-issues-sweep-decisions`, which reads `obsidian-issues-sweep`'s
settings), written once here (#4582). Each skill's step 0
links to this page and then lists only what its own settings name. Everything personal lives in the
owner's private settings, never in this public plugin: the plugin names no path and carries no value.

## Order: the vault first, Notion second (unless the vault is the only source)

1. **The vault.** The owner's markdown vault (for example Obsidian) holds one file per skill, in a
   **settings folder the consuming repo names in its own facts** (an unscoped rule such as
   `.claude/rules/<name>.md`, or the repo's own lens). Look for it under two names, in this order, and
   read the first that exists (#4733):
   1. **`<skill>.md`**, the skill's own name (for example `inbox-sweep.md`);
   2. **`Instellingen <skill>.md`** (for example `Instellingen inbox-sweep.md`), the name every consumer
      used until then.

   The skill's own name comes first because the file is often more than settings: a consumer may keep a
   scheduled run's state and log on the same page, and then its subject is the skill. The old name stays
   readable, so a consumer renames its files when it chooses and nothing breaks before that. **Where both
   names exist, the skill reads `<skill>.md` and says once, in one line of its report, that
   `Instellingen <skill>.md` is also there and was not read**: a note that only shares the skill's name
   would otherwise replace the settings without a sign. Where the
   consumer names no vault, or neither name is in the folder, the vault has no answer. **Step 0 of each
   skill says "Instellingen \<skill\>" for the settings; that names the settings, not a required file
   name.**
2. **Notion, as the fallback.** Search Notion for the page titled **`Instellingen <skill>`** (the same
   title, in the same words) and read it. **Skip this step where the consumer's facts declare
   `settings source: vault only`** (#4705): there Notion is an archive, so a page found there is a stale
   copy, and a settings file that is missing or renamed in the vault would otherwise run the skill on
   old values instead of stopping. Without that fact the fallback stands.
3. **Neither found, or no connector for the source that does exist: stop and say so in one line.** Never
   guess a database, a page or a value. Under `settings source: vault only` the line names the vault
   file that was missing (both names it looked for), and no Notion search is made first.

**A renamed skill is also looked up under its old name** (#5387). `close-tasks` was called
`tasks-to-dossier`: in each source it looks for its own names first and then for the same names built on
`tasks-to-dossier` (in the vault `tasks-to-dossier.md`, then `Instellingen tasks-to-dossier.md`; in Notion
the page `Instellingen tasks-to-dossier`), before going on to the next source. The report names an old
name it read, in one line, so the owner can rename the file. Where both an old and a new name exist, the
new one is read and the old one named as not read, as above.

The first source that has the file or page is the only one read: the two are never merged, so a value
cannot come from one place and its exception from another.

## Format

The file holds the **same values the Notion page holds**, as YAML frontmatter, as a body, or as both. The
frontmatter keys mirror the rows of the Notion page, one key per row, named as the skill's step 0 names
the setting (a skill's list is the contract, not this page). A value the frontmatter cannot carry
comfortably (a list of words, a block of conventions) goes in the body under a heading of the same name.
A setting a skill marks optional stays optional: a missing key is the same as a missing row.

## A store's grouping

A settings file that names a store's folder may also name **its grouping** (#4670): a select field (the
subfolder is its value), a date field (the subfolder is its year), or a derived field. With none named
the store is flat, except a log store, which groups by year. It may also name a **nested grouping**
(#4753): a first grouping and, per value of it, an optional second one (a date field by year, or by
month with a folder-name pattern such as `MM <month name>`). **Every read of a store is recursive, as
deep as its grouping goes**: the folder plus its subfolders, one level, or two with a nested grouping.
The rule, the writes and the folder-name limits are *A store may declare a grouping* in Ian's manual.

## A hub's shape

A settings file may also name the **`hub shape`** (#4947), optional like any setting a skill marks
optional. **Absent means the container tree**, the default; `flat` declares the flat, question-driven
shape, in which a hub lays out its folders by a decision question and keeps no containers, books or
archive folders. The shape is read from this setting (or the `_rules.md` schemas covering its
folders), never inferred from the folder layout. What it changes for a writer, and which rules of Ian's manual stand aside, is
*A hub may declare the flat, question-driven shape* in the manual; each skill that places or moves files
says what it does under it. A flat hub may also name its **`endpoint snippet`** (#4955), the
vault-relative path of the CSS snippet that collapses its endpoint folders in the file explorer; the
[`vault-check`](../vault-check/SKILL.md) skill checks that snippet against the endpoint folders.

## The tension property's name

A settings file may also name the **`tension property`** (#5364): the frontmatter key a hub gives the
intensity scale of its subject pages. **Absent means `Tension`**, valued `tension-1` to `tension-8`. A
hub that names it otherwise (`Tensity`, say) values it with its own name in lowercase (`tensity-1` to
`tensity-8`) and calls its plans board after it. Where a folder's `_rules.md` names the key instead, the
schema wins, as for any property ([`vault-schema.md`](vault-schema.md)). So **wherever a lifehub manual or
skill writes `Tension`, `tension-<n>` or "the Tension board", it means the hub's name for it**: a writer
reads that name before it writes the property, and never adds a `Tension` key beside the hub's own.
[`obsidian-mine-audit`](../obsidian-mine-audit/SKILL.md) takes the same setting as `-TensionProperty`,
and reads only the trailing number of a value.

## The colour properties' names

A settings file names the colour of a hub's subject and chapter pages in one of two shapes (#5368).
**One field**: the **`colour property`**, `Colour` when absent. The open colour stands there at or above
the hub's threshold, the settling colour below it. **Two fields**: the **`open colour property`** and the
**`settling colour property`** (`Colour (tense)` and `Colour (calm)`, say). The open property carries the
open colour the story began with **at every tensity**, also once the page rests. The settling property is
always its **mirror**, the settling colour at the same position in the `open colours` and `settling colours`
lists, so it is never chosen separately: only the open colour is the owner's pick, and whoever sets or
changes it sets the mirror in the same turn. A calendar item carries only the open property. So **wherever
a lifehub manual or skill writes `Colour`, it means the hub's open colour property**, and a writer on a
split hub never adds a `Colour` key beside the hub's two.
[`obsidian-mine-audit`](../obsidian-mine-audit/SKILL.md) takes them as `-OpenColourProperty` and
`-SettlingColourProperty` (each falls back to `-ColourProperty` when empty; two equal names are the one-field
shape).

## Boundaries

- **The vault lives outside git.** It is the owner's own content (a synced folder, not a checkout), so
  nothing from it is copied into a repo, an issue or a pull request.
- **This page is about reading settings only.** What a skill *writes* (rows, pages, cards,
  files) is each skill's own step, and that step says which store it writes to (the rule for a vault
  write's properties is [`vault-schema.md`](vault-schema.md), #4656); this page deliberately
  keeps no per-skill list of them, because every branch that moved a skill had to edit the same line
  (#4595). So a skill whose write still goes to Notion keeps the Notion connector in its stop line, for
  the write, and not for the settings.
