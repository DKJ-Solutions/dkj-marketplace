# What an unattended lifehub run does with a finding about the hub

**One rule for every unattended lifehub routine** (`agenda-sync`, `inbox-sync`, `task-phases`,
`tasks-to-dossier`, `ai-radar`), written once here (#4724) on the hub's own tracker rule (#4566, shared
in `specialist-shared/hub-issues-tracker.md`). A run's report is read by nobody when the task is
unattended, so a finding that lands only there is lost. **A finding about the hub is filed in the hub's
Issues store, and the report cites it.**

## What is a finding, and what is not

- **A finding is about the machine or the structure**: a missing settings file, a property that no
  longer exists, a dead link, a duplicate row, a source the run cannot reach. **Something the owner must
  do stays a task** in their own task list, never an issue here.
- **Repair what fits inside the run** (within the skill's own hard limits) instead of filing it.
- **A finding about the repo, a script or a skill itself is not a hub issue**: it belongs to the repo's
  tracker, which an unattended run cannot reach. It goes in the report.

## Where the Issues store is

In the settings that name it for `obsidian-issues-sweep`, looked up as
[`settings-lookup.md`](settings-lookup.md) says. **A hub whose settings name no Issues store keeps the
finding in the report only**: never invent a store.

## The filing bar

As in the shared rule: **search first, closed issues included**, and put a repeat observation on the
issue that already has it. **One problem per issue**: what is wrong, how it shows (counts or names) and a
proposal.

## A run that cannot do its work at all

No settings file, or no access to a source or store: **file one issue for that cause**, and so make the
silent stop visible in the Issues view, where `obsidian-issues-sweep` picks it up. **Deduplicate on an
open issue for the same cause** (the routine's name plus the cause): a run that keeps failing adds an
observation line to that issue, never a new issue per run. **If the Issues store itself is unreachable,
the report is the only place left**, and it says so.

## How a new issue is written

The mechanics are not restated here. In a vault, the paragraph *A new problem found while fixing is
filed as its own issue* in [`obsidian-issues-sweep`](../obsidian-issues-sweep/SKILL.md) gives the next
number, the name, the frontmatter and the grouping, and a vault write follows
[`vault-schema.md`](vault-schema.md). In Notion it is a new row in the Issues database with the
properties the settings name. **A new issue gets its opening Logbook note in the same step**, where the
hub keeps an updates store (#4975, *Opening a hub issue writes a Logbook note*, Ian's manual), whose `About` links the new issue, its id as the link text (#4986, #5052); an
observation line added to an existing issue does not. In a vault the note leaves one trail line under
the trail heading (`## Log` by default) in the new issue file (*A log leaves a trail line in its subject*, Ian's manual, #5006),
that section stays last, and an observation line added later goes **above** it (#4992, Ian's manual). It never changes a log that has landed: a correction is a new log linking the first in its body, with the same subject in `About` (#5174, #5195, Ian's manual).

## The report

**The report names every issue the run filed or updated, by number** (in the vault, its readable path,
never the raw URI: [Ian's manual](../../manuals/specialist-04-03-manual.md), #4673).

## Boundaries

- **The vault lives outside git.** Nothing from an issue is copied into a repo file, a GitHub issue or a
  pull request.
- **This page is about filing a finding only.** Where settings come from is `settings-lookup.md`; a vault
  write's properties are `vault-schema.md`; when a scheduled run waits after a wake is
  [`fresh-wake.md`](fresh-wake.md); what each skill reads and writes otherwise stays its own
  step.
