---
name: notion-issues-sweep
description: >-
  Work off the open rows of the owner's Notion life hub Issues database like an issues sweep: verify, fix in Notion, close each row with a reason. Use for /notion-issues-sweep, "sweep the hub issues" or "work off the Notion issues".
---

# /notion-issues-sweep: the hub's Issues database, worked off

**Ian (04-03, Information Architect) owns this skill.** The hub's specialists *file* what does not run
as intended into a Notion **Issues** database (#4566); this skill *works it off*, one row at a time, the
way an issues sweep walks a GitHub backlog (#4569). Ian picks the order and runs the loop; each row is
repaired under the specialist whose craft it is. Like `inbox-sweep`, it works directly in Notion, with
no branch or PR: content in Notion is visible and reversible at once (#4206).

## 0. Read the settings first

Everything personal lives in the owner's private settings, never in this public plugin, and **no database
or page ID is written here**. Find **Instellingen notion-issues-sweep** as
[`settings-lookup.md`](../agenda-sync/settings-lookup.md) says (the vault first, then Notion) and read it
before anything else. It names:

- the **Issues** database, and the **view** that shows its open rows;
- the properties a row is closed with: the **status** (and its open and closed values), the **reason**
  (with its values for *fixed*, *not planned* and *duplicate*) and the **closed date**;
- the page with the hub's **conventions**, read before anything is written;
- the **language** closing lines, questions and the report are written in.

**No settings found, or no Notion connector: stop and say so in one line.** Never guess a database.

## 1. Fetch -- in view mode

Fetch the open rows through the view the settings name, **in view mode, not in SQL or rows mode**: those
share an hourly workspace quota. Measured in the first sweep (November 29, 2026): the quota ran out after
a single SQL query. Read each row's page body in full before judging it.

## 2. Order

1. **Small and concrete first**: a rename, a description, one missing value.
2. **Then cleanups over many rows**: a property to fill or empty across a database, duplicates to merge.
3. **Last, whatever needs the owner** (step 4).

## 3. Per row: verify, fix, close

Each row is worked under the specialist who owns the craft: **Ian** places and cleans, **Onyx (04-04)**
for links, **Astrid (02-10)** for the agenda, and for a routine the specialist who owns that routine.
Name the specialist per row.

1. **Verify the observation still stands** before repairing anything. Read the place the row names, and
   count or name what it claims. A finding that no longer holds is closed as *fixed*, with a line saying
   what was checked. Measured: one of the first three rows of the first sweep had already been fixed.
2. **Fix it in Notion, everywhere it reaches.** A rename includes every page that names the old value: a
   page mentioning a renamed dossier, the conventions page for a renamed property. A fix that leaves one
   stale mention behind is a new issue waiting to be filed.
3. **Close the row**: the status to its closed value, the reason (*fixed*, *not planned* or *duplicate*),
   the closed date (today), and **one closing line** at the bottom of its page body saying what was
   changed, or for *not planned* and *duplicate*, why (and which row it duplicates).

**A new problem found while fixing is filed as its own row** (search first, closed rows included), not
folded into the row at hand: one problem per issue, the same bar as #4566's filing rule.

## 4. What needs the owner stays open, with one question

A row whose repair is a choice between real options, would delete content, or lives in an external
source the hub only follows (Google Calendar, say, where the Agenda mirrors it) is **not** repaired. It
stays open, and one question is appended to its page body, with a recommended answer. The report lists
those questions. The owner answers when it suits them, and the next sweep picks it up.

## Hard limits

- **Never delete a page, a row or a property** without the owner's word. Archiving a property's values,
  or hiding the property, is the reversible default.
- **Never touch the git checkout**: no branch, commit, push or PR. The content lives in Notion.

## 5. Report

Short, in this shape, in the language the settings name:

- a table with per row: its number, title, specialist, and `closed: <reason>` or `open: <the question>`;
- one line with the count closed, the count still open, and the run time of the whole sweep (start and
  end time).
