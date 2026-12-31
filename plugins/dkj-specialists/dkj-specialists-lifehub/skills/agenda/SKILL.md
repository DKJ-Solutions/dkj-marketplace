---
name: agenda
description: >-
  Walk the coming 8 weeks of a life hub's Agenda (Notion or markdown vault) and propose one action per date. Use for /agenda, "what's coming up" or "who has a birthday soon".
---

# /agenda: the coming weeks, with one action per date

**Astrid (02-10, Personal Assistant) owns this skill.** She works directly in the hub's own store, with no
branch or PR: that content is visible and reversible at once (#4214). Where
[`agenda-sync`](../agenda-sync/SKILL.md) keeps the Agenda in step with Google Calendar, this skill
*reads* it with the owner and turns each date into something to do.

## 0. Read the settings first

Everything personal lives in the owner's private settings, never in this public plugin. This skill reads
the same database as `agenda-sync`, so it reads the same settings: find **Instellingen agenda-sync** as
[`settings-lookup.md`](../agenda-sync/settings-lookup.md) says (the vault first, then Notion) and take from it the **owner**, the **Agenda data source** and the **view**
that shows every row, and the **language** rows are written in. For step 3's task cards it also reads
where Tasks lives: in Notion the **Tasks data source**, the **relation on Tasks** that points at an
Agenda row, and that relation's **back-relation on Agenda** (#4279); in a vault the **Tasks folder**, its
**file-name pattern**, and the **frontmatter key** on a card that links to an Agenda file (#4594). These
are optional. Without them, step 3 creates no card and says so in one line.

For the gift steps (step 2 and step 4, #4758) it reads, where the settings name them, the **gift-ideas
store** (a Notion data source or a vault folder), its **person relation** (the key that links an idea to
the person's page: their People page where the hub keeps a People store, otherwise their dossier), its **status** key with the values for *idea*, *favourite*, *bought*, *given* and
*dropped*, its **given-on** date key, and optionally its **occasion relation** (a key that links an idea
to an Agenda row) and the **gift occasions** beyond birthdays (Agenda rows by their Wat, such as a
holiday). Every name is the owner's, never assumed. Without a gift-ideas store, both gift steps are
skipped, said in one line.

**Where the settings name the Agenda's person field** (#4820; the People store is described in
[Ian's manual](../../manuals/specialist-04-03-manual.md), #4819), the person a row is about is the
**People page that field links**, not a dossier found by name: steps 2 and 3 follow that link, whether
or not the People store itself is named. Without the field, or on a row whose person field is empty,
the person is looked up by `Wie` as before. **Where `agenda-sync`'s settings say the hub has no Wie**
(its step 0, #5210), a row whose person field is empty is about the **owner** the settings name: there is
no `Wie` to look up, and the Wie lookups below fall away.

**Where `agenda-sync`'s settings name a birthday property** (its step 0, #5279), a birthday is a
month-and-day property on a People profile, not an Agenda row. Steps 1 to 4 read it next to the rows:
**yearly on that day, the profile as the person**, so the gift steps follow it too. It holds no year, so
there is no age unless a birth year is known elsewhere on the profile. Without the setting nothing here changes.

**The Agenda lives in a Notion database or in a markdown vault folder** (one file per row, the columns
as frontmatter keys), as `agenda-sync`'s settings say (#4580). **No settings found, or no access to the
store they name (no Notion connector, or a vault folder that is not there): stop and say so in one
line.** Never guess a database or a folder.

The Agenda columns, by their default names: Wat (title), Datum, Jaarlijks, Wie, Sinds, Vooraf (dagen),
Dossier, Notitie, and the `agenda-sync` columns Google ID and Vervallen; the person field has no
default name and exists only where the settings name it. **Each is read and written under
the name the settings give it, the same contract `agenda-sync` uses** (#4747); a column the settings do
not name keeps its default name. This page uses the default names throughout. **A column that no row
carries under its name is said in one line** rather than read as empty, so a renamed lead-time column
never falls back to 21 days silently for every row. **Where the settings name a recurrence property**
(`agenda-sync`'s step 0, #5202), it stands in for the Jaarlijks checkbox: a row is yearly when that text
property holds the yearly value the settings name, and a new row (step 3) gets that value instead of a
ticked box, or no value when it does not repeat. Below, "Jaarlijks ticked" reads that way.

## 1. Fetch the dates

**Notion:** fetch **every row at once** with `notion-query-data-sources` in **view mode** on the view the
settings name. Never SQL or rows mode: those share an hourly quota that runs out, and view mode does
not. The register is small enough to fetch whole. On `has_more`, fetch the next page with
`start_cursor`. **Vault:** read the files in the Agenda folder and its subfolders as deep as the store's grouping goes (Ian's manual, #4753) and their
frontmatter (*A store may declare a grouping*, Ian's manual, #4670), locally and with no quota. Skip a row whose **Vervallen** is ticked, and skip the folder note: a file whose base name is its folder's own is the database's page, never a row (Ian's manual, #4818, #4862).

**Where a birthday property is named** (#5279), also read the People store's profiles that hold it and
treat each as a yearly date with the lead time of 21 days, `Vooraf (dagen)` having no row to live on.

Then work out yourself what counts:

1. **Within 8 weeks:** `Datum` between today and today + 56 days. When the owner asks for another span
   ("the next 3 months"), use that instead.
2. **Yearly rows** (`Jaarlijks` ticked) count as soon as their day and month fall inside the span, even
   when the year in `Datum` is old. A yearly row whose `Datum` has passed gets its year moved on (step 5).

Include a date once today >= the date minus **Vooraf (dagen)**, which is **21** when empty. Show each
with what it is, the date, how many days are left and, for a birthday, the age (from the year in `Sinds`,
or a birth year in `Notitie`, only when one is there).

## 2. One action per date

Look up what Notion already knows before proposing anything:

- **A person:** where the row's person field links a People page, read that page (preferences,
  earlier presents, their wish list). Otherwise search the hub for the name in `Wie` (`notion-search`,
  or the vault's file names and aliases): a People page, or a dossier of their own. Say what you found
  and where.
- **A dossier (`Dossier`):** fetch the page with `notion-fetch` and name the open points that must be
  done before that date.

- **A gift occasion** (a birthday, or a row the settings list as a gift occasion), where the settings
  name a gift-ideas store: read the ideas linked to it, by the occasion relation where the store has
  one, and otherwise by the person relation pointing at the row's person: the People page its person
  field links, or else the page or dossier of the row's `Wie` (its title or an alias, #4745). **With no idea in *favourite* or *bought*, the action is to think of one**: name the
  ideas still in *idea* if there are any, and offer the concept developer (Iris) for a fresh set.

Then propose **one** concrete action with a moment, e.g. *"order the present before 7 November, because
delivery takes a week"*. Never invent a preference Notion does not hold: say nothing is known, and ask.

## 3. What goes back to the hub

When the conversation teaches something new (a present idea, what was given, a new birthday), write it
back at once, without asking first:

- **A new birthday, where a birthday property is named** (#5279): written to the person's profile as
  month and day, not as an Agenda row. A person with no profile gets none from a birthday alone: ask for
  the ring first (Ian's manual).
- **A new date:** a new Agenda row (`notion-create-pages` with the data source as parent; in the vault,
  a new file named by `agenda-sync`'s file-name pattern, following
  *A vault write stays in its folder, and foreign text stays one value* in
  [Ian's manual](../../manuals/specialist-04-03-manual.md), #4639), with Wat,
  Datum, Jaarlijks, Wie (where the hub has one) and where known Vooraf (dagen), Dossier, the person field and Notitie. Where
  `agenda-sync`'s settings name a Google title property (#5493), Wat is the hub's own title and that
  property stays empty until the sync fills it ([`own-title.md`](../agenda-sync/own-title.md)). A row with a time or a
  place belongs in Google Calendar first; that is `agenda-sync`'s, so say so rather than writing both.
- **A present idea, or what was given:** in that row's `Notitie`, or on the person's page (the People
  page the person field links, #4820; otherwise their dossier), at the top of the heading it belongs to
  (newest first, #4379). A write to a dossier page ends with its recount through
  [`dossier-wordcount`](../dossier-wordcount/SKILL.md) (mode 1); a People page is no dossier and is not
  recounted (#4819). **Where the page written is a chapter page, the write is a content edit**: raise its
  Tension through
  [`obsidian-mine-audit`](../obsidian-mine-audit/SKILL.md#tension-a-content-edit-raises-it-the-levels-stay-even)'s
  raise, apply its `set:` lines and ask the owner for any colour it names (#5352).
- **An accepted action becomes a card in Tasks** (#4279). When the owner accepts the action proposed in
  step 2, create one page in the Tasks data source the settings name. Its title is the action, in the
  language the settings name, within the `title word limit` where `agenda-sync`'s settings name one (#5497,
  Ian's manual). Its deadline is the action's moment. Its relation (the one the settings
  name) points at the Agenda row, **or at the person's profile for a birthday kept as a property**
  (#5279), where the duplicate check below looks at that link. Take the property names from the Tasks data source's own schema, and
  never assume them. The Agenda holds the rhythm, and Tasks holds one card per occurrence.
  **With the Agenda in the vault, the card goes in the vault too** (#4594): a new file in the Tasks
  folder, named by the settings' pattern under that same rule. Its keys are the
  frontmatter keys of the existing card files, never assumed (an empty folder: no card, said in one
  line), and the link key the settings name holds
  the Agenda file as a wikilink with its path (`[[folder/Name|Name]]`). **A vault file, Agenda row or Tasks card, is written under that database's schema file** where there is one, as [`vault-schema.md`](../agenda-sync/vault-schema.md) says (#4656); **where the Tasks schema declares a folder property, the card carries it as its first key** (#5317, Ian's manual). **Agenda and Tasks on different
  stores** (one in Notion, one in the vault): create no card, and say so in one line, because neither
  store can link to the other.
  **Check for a duplicate first, so a second run does not create the card again.** In Notion the Agenda
  row's back-relation is already in step 1's fetch, so read the cards it lists. A vault link runs one
  way, so there read the files in the Tasks folder and its subfolders as deep as the store's grouping goes (Ian's manual, #4753), the folder note skipped (#4862), plus every card under the Dossiers store where the Tasks store declares a placement beside its dossier (*A store may place its rows beside a related row*, Ian's manual, #4839), whose link key points at this Agenda file. When one of
  those cards has a deadline inside this occurrence's span (from the date minus Vooraf (dagen) up to the
  date itself), create nothing, and name the existing card instead. A card for last year's occurrence of
  a yearly date falls outside that span, so it does not count.

## 4. After the date: was the gift given?

A gift store's history is only as full as its *given* rows, so after the walk-through ask about the
gift occasions that have **passed in the last 8 weeks** (for a yearly row, its last occurrence: this
year's day and month, or last year's when that has not come yet), before step 5 moves their year on.
For each, read the ideas in *bought* linked to it the way step 2 does, and ask the owner per idea
whether it was given. **On yes**, set its status to *given* and its given-on date to the occasion's date
(or the date the owner names). **On no**, leave it as it is, or set *dropped* when the owner says so.
**Never set a status without the owner's word for that idea**: an idea bought for one birthday may be
saved for the next. An occasion with no bought idea is passed over in silence.

## 5. Move a passed yearly date on

A yearly row from step 1 whose `Datum` has passed gets its year raised by one until it lies in the
future again (`notion-update-page` on that row; in the vault, the file's Datum key), day and month
untouched. Do this after the walk-through,
and name the rows you moved in one line.

A vault file named in the report is named by its readable path, never by its raw URI ([Ian's manual](../../manuals/specialist-04-03-manual.md), #4673).
