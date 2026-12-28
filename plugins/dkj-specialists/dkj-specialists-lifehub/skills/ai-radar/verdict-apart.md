# The verdict apart from the item

**Read this only where the settings declare that the verdict lives apart from the item** (#5477, vault
only). The item is then a fact about the world, kept in a general news folder, and the verdict is about
the owner, kept in a list of its own. That way the news can sit with items on any subject, and everything
about the owner's setup stands in one list. The rest of [`SKILL.md`](SKILL.md) holds, with the
differences below.

## What the settings name

- the **news folder**: one note per event;
- the **list note** and its **list property**: one line per item, holding the verdict.

The list's **schema file** gives the line format: the separator, the order of the fields and the allowed
verdicts, for example `[[<item path>|<name>]] ; <verdict> ; <notes>`. Both schema files are found and read
as [`vault-schema.md`](../agenda-sync/vault-schema.md) says. **Where the news folder, the list note, the
property or either schema file is missing, stop before writing anything and say so in one line**: a note
without its verdict line is an item no judging pass will ever find.

## The news note: written once, then dry

- **A new item is a new note** in the news folder, as *A topic that is a folder* in `SKILL.md` says, with
  only what would still be true without the owner. It has **no verdict property and no line about the
  owner's setup**, its value to them or a note to them.
- **The schema's fixed parts of a name stay as the schema writes them** (a date in parentheses, for
  example); the part that comes from the post is built under the file-name rule in
  [Ian's manual](../../manuals/specialist-04-03-manual.md).
- **The product is a link, not a choice value**, where the schema has an `About` property: it links the
  product's own page. A product without one gets its page first, where the settings say product pages
  live; where they do not say, leave the link out and name the product in the report.
- **The note does not change after the run that wrote it.** Sources of the same thing found in that same
  run all go in the one new note, so gather them before writing it.

## The verdict line: in the same run

Directly after the note, add its line to the list property: the link to the note, the verdict a new item
gets, and empty notes. It goes where the list's schema puts a new line, and at the end where the schema
does not say. Change nothing else in the list note, apart from its last-edit time where its schema
declares one.

**The line is one quoted single-line value.** In every field, whoever wrote it and at adding as well as at
judging: line breaks become a space, and `"`, `\`, `[[`, `]]`, `|` and the separator are removed. Only the
link's own `[[`, `|` and `]]` stand. One stray quote would break the property that holds every verdict.

## A duplicate

The search in mode 1, step 2 also covers the news folder, recursively and file names included, and the
list. An item already on a dossier page or in a topic folder counts as already there.

| What you found | What you do |
|---|---|
| another source of the same thing | nothing is written; the summary counts it as already known |
| a genuinely new development | a new note that links the first in its text, with a verdict line of its own |
| a radar item's note without a verdict line (an interrupted run) | add the missing line; leave the note alone |

A note in the news folder that is not about a topic of this radar is no radar item and gets no line.

## Judging

The items awaiting a verdict are the **lines** that carry the verdict a new item gets. Hand
[`tip-check`](https://github.com/DKJ-Solutions/dkj-marketplace/blob/main/plugins/dkj-specialists/dkj-specialists-alpha/skills/tip-check/SKILL.md)
the linked note as the tip, then rewrite that one line: the verdict in the list's own terms, and in the
notes what an item elsewhere carries as its setup, value and note lines. **The news note is never
edited.**

## Close

Read the list note back and confirm that every note this run wrote has exactly one line, and that every
other item's line is unchanged.
