---
name: ai-radar
description: >-
  Collect Claude Code tips and updates into the life hub's AI dossier. Use for /ai-radar, "any new Claude Code updates?" or a shared AI post.
---

# /ai-radar: Claude Code tips into the AI dossier, without duplicates

**Ian (04-03, Information Architect) owns this skill: he places.** Rebecca (03-07, Research Specialist,
core team) fetches and summarizes. They work directly in the hub's own store, with no branch or PR: that
content is visible and reversible at once (#4214).

**The dossier lives in one of two stores, and only where it is read and written differs** (#4581): a
**Notion** page tree, or a **markdown vault** such as Obsidian, one file per page with its properties
as YAML frontmatter. The settings say which. Both modes, the duplicate rule and the append-only rule are
the same in either.

## 0. Read the settings first

Everything personal lives in the owner's private settings, never in this public plugin. Find
**Instellingen ai-radar** as [`settings-lookup.md`](../agenda-sync/settings-lookup.md) says (the vault
first, then Notion) and read it before anything else. It names:

- **where the AI dossier lives**: in Notion, its main page and how to find its child pages (the data
  source and the filter); *or* the vault **folder** that holds it, and which file is its main page;
- the child pages by role: the **sources** page, the page per **topic** (the tool itself, the vendor's
  models, API and apps, agent patterns and ways of working) and the **prompts** page. A topic page may
  sit at any depth below the dossier, for example under an intermediate **Products** page, so take each
  page from the settings page and never assume it is a direct child (in the vault, a file may sit in a
  subfolder the same way, as deep as the store's grouping goes, and a new file goes in its store's
  grouping subfolder where the settings name one: *A store may declare a grouping*, Ian's manual, #4670, #4753);
- per topic, whether it is a **page** (items as sections on it, the default) or a **folder** with one
  note per item (vault only, #5458; *A topic that is a folder*, below);
- whether the **verdict lives apart from the item**, in a list note of its own (vault only, #5477). Where
  the settings declare that, read [`verdict-apart.md`](verdict-apart.md) before writing anything; it wins
  over this page on what goes in an item, what a duplicate does and where a verdict is recorded;
- the **repo** to compare a shared prompt with (the owner's plugin marketplace), local path or GitHub;
- the **language** items are written in.

**No settings found, or no access to the store they name** (no Notion connector, or a vault folder that
is not there): **stop and say so in one line.** Never guess a page, a file or a folder.

Then fetch and read, before writing anything:

- **the AI dossier's main page**: the item format, the verdicts (and which one a new item gets), and its
  rule for a duplicate -- *a duplicate is one item*;
- **the sources page**: the table of followed sources, what belongs from each, and how far each was
  processed (its *last processed* version or date).

An item belongs to the page of the topic it is about, as the settings page lists them (#4463), directly
under the marker line that page carries for new items. The topic is what the item is about, not who
published it: an article on the vendor's blog about building agents belongs on the agent-patterns page.
A new product gets its own page beside the other product pages once its first item arrives. Write in
exactly the format the page shows, only ever adding to existing text: in Notion with
`notion-update-page` (insert new text), **in the vault as an edit of the file** that inserts the new
lines and changes nothing else, frontmatter included; a new product page there is a new file beside the
other product files, with the same frontmatter keys, and its name, folder and values follow
*A vault write stays in its folder, and foreign text stays one value* in
[Ian's manual](../../manuals/specialist-04-03-manual.md), because a product name comes from a post
(#4639). A new vault product file's keys follow the dossier database's schema file where there is one, as [`vault-schema.md`](../agenda-sync/vault-schema.md) says (#4656). Always **newest first** (Ian's rule, #4379): a new
item goes directly under that marker line, above the older items, and an addition to an existing item
goes at the top of it, its newest source first.

### A topic that is a folder

**Where the settings declare a topic as a folder, an item is a note of its own in that folder, not a
section on a page** (#5458). A topic page may still embed a view of the folder; it is then never written
to. Everything else on this page holds, with these differences:

- **A new item is a new file** in that folder, in its grouping subfolder where the settings name one
  (*A store may declare a grouping*, [Ian's manual](../../manuals/specialist-04-03-manual.md)). Its
  name, properties and body follow the folder's schema file, read as
  [`vault-schema.md`](../agenda-sync/vault-schema.md) says, and its name and folder follow *A vault write
  stays in its folder, and foreign text stays one value* in the same manual. With no schema file, stop
  and say so in one line rather than guess a name or a property.
- **An addition to an item is an edit of its note**: the new lines go at the top of its body, newest
  source first, and a property the schema keeps current (the date, the sources) is updated as the schema
  says. Nothing else in the file changes.
- **A field the schema makes a property is not repeated in the body**: the verdict, the date and the
  sources stand once, where the schema puts them.
- **Newest first** is the folder's sort, not a position: the note's date property carries it.

## Mode 1: the inbox (the owner pastes something)

1. **Read the post.** A LinkedIn or Instagram link the owner shares is opened in their own browser
   (Claude in Chrome, that one post only); if that fails, ask them to paste the text. Find the
   **original** the post refers to (the release note, the docs page) and link it as the first source,
   the post as the second.
2. **Is it already there?** Search the dossier's pages for the setting, command or feature name: in
   Notion with `notion-search` within the dossier, in the vault with a text search over the dossier's
   folder and every topic folder the settings name, recursively and file names included (local, no
   quota). If it is, add to that item under the duplicate rule. If not, a new
   item with the verdict the main page gives a new item.
3. **A prompt** (somebody shares an instruction to give Claude) goes on the prompts page, in its format.
   Describe it in your own words and link the original; never copy the text. Search the repo the
   settings name for what already exists, give it a value, and say how it would be used. Read the
   replies too: a better variant is often there.
4. **Several tips in one post:** each is its own item, or an addition.
5. **An account the owner names** goes in the sources page's account table. Check whether it has a
   newsletter, blog or YouTube channel with RSS; if so, add that channel to the followed sources.

## Mode 2: the check (walk the sources)

Per followed source on the sources page:

1. **Fetch it** with `curl -sL` (the changelog is plain Markdown, the others HTML). On failure, note it
   and go on with the next source.
2. **Only what is newer than its *last processed***: for the changelog every version above the number
   named, for the others every post dated after the date named.
3. **Filter on what belongs** (the sources table says what, per source). From the changelog only lines
   starting with `Added`, or `Changed` where the change alters how one works. Bug fixes, and what only
   touches Bedrock, Vertex, Foundry or a gateway, drop out. Ten good items beat sixty changelog lines.
4. **Deduplicate** as in mode 1, step 2. The same thing from two sources (the changelog and a blog post)
   is one item with two sources.
5. **Move *last processed* on** to the newest version or date you read, even when nothing belonged.

**Give no verdict during a check.** Every new item gets the verdict for a new item; judging it needs a
look at the owner's own setup, which is a separate pass the main page describes. That pass is the
[`tip-check`](https://github.com/DKJ-Solutions/dkj-marketplace/blob/main/plugins/dkj-specialists/dkj-specialists-alpha/skills/tip-check/SKILL.md) skill of the core team (#4382):
hand it the items still awaiting a verdict, and record the finding and advice it returns as the item's verdict, in the main page's own terms.

## Close

- **Check what you wrote:** read the changed pages or files again and confirm *last processed* moved
  and no item stands twice.
- **Recount every changed dossier page** with [`dossier-wordcount`](../dossier-wordcount/SKILL.md)
  (mode 1), and name a page over the split threshold in the summary. For a dossier in the vault, until
  that skill covers one (#4584), pass the changed file to its counter directly and name the count.
- **Where a changed page is a chapter page, the write is a content edit**: raise its Tension through
  [`obsidian-mine-audit`](../obsidian-mine-audit/SKILL.md#tension-a-content-edit-raises-it-the-levels-stay-even)'s
  raise, apply its `set:` lines and ask the owner for any colour it names (#5352).
- **The vault lives outside git**: nothing from the dossier is copied into a repo file, a GitHub issue
  or a pull request. Besides the dossier (and what
  [`verdict-apart.md`](verdict-apart.md) names), the one other write is a finding filed in the hub's Issues
  store (never git, never a delete).
- **A finding about the hub is filed in its Issues store, and a run that cannot do its work files that
  too** (a source that cannot be read, a dead link, a missing settings page):
  [`hub-findings.md`](../agenda-sync/hub-findings.md) (#4724).
- **A scheduled run waits until the computer has been awake 15 minutes** (and, where the vault's
  own app syncs it, that app has run as long), before it reads or writes anything, then goes on:
  [`fresh-wake.md`](../agenda-sync/fresh-wake.md) (#5023, #5133, #5488).
- **A scheduled run writes its closing step (state, log line, findings) with a plain file edit, never in
  one command with a delete**, and leaves a temporary folder where it is: [`closing-writes.md`](../agenda-sync/closing-writes.md) (#5409).
- **The summary is short:** per source how many new items and how many additions, and the new items'
  names. A source that could not be read is named, and so is every issue the run filed or updated, by number. A vault file named in the report is named by its readable path, never by its raw URI ([Ian's manual](../../manuals/specialist-04-03-manual.md), #4673).
