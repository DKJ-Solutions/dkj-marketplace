---
name: agenda-sync
description: >-
  Sync Google Calendar into a life hub's Agenda (Notion database or markdown vault), Google as source; runs unattended too. Use for /agenda-sync, "sync the agenda" or "is the agenda still right".
---

# /agenda-sync: Google Calendar into the Agenda

**Astrid (02-10, Personal Assistant) owns this skill.** She works directly in the hub's own store and in
Google Calendar, with no branch or PR: that content is visible and reversible at once.

**The Agenda lives in one of two stores, and only steps 0, 1 and the writes differ** (#4580): a **Notion
database** (one row per event), or a **markdown vault** such as Obsidian (one file per event, its
columns as YAML frontmatter). The settings say which. The procedure itself is the same in both. Below,
a "row" is a Notion row or a vault file.

**Google Calendar is the source, the Agenda follows.** The owner adds most events on their phone, so on
any difference Google wins (#4204).

## 0. Read the settings first

Everything personal lives in the owner's private settings, never in this public plugin, and no database
ID and no path is written here. Find
**Instellingen agenda-sync** as [`settings-lookup.md`](settings-lookup.md) says (the vault first, then
Notion) and read it before anything else. It names:

- the **owner**, the default for the Wie column;
- **where the Agenda lives**: the Notion **Agenda data source** (`collection://...`) and a **view**
  (`view://...`) that shows every row, *or* the vault **folder** that holds one file per event, and the
  file-name pattern;
- which Google calendars **do not count** (the primary calendar is the source);
- the **row conventions**: the language rows are written in, how a birthday title becomes Wat and
  Wie, how Google names birthdays imported from contacts, and the closing text of a new row's Notitie;
- optionally, a **name prefix per kind** (#5261): a fixed text, usually one emoji, that every row of a
  kind starts with, one for a **birthday** and one for **every other event** (in a consumer hub `🎂` and
  `📅`). It sets the Agenda's file names apart from the other folders of the hub, which a Google title
  alone does not (*Pay the quarterly VAT* reads like a task card). **Absent, no prefix is written**, and
  a birthday keeps whatever the row conventions above give it;
- optionally, a **Google title property** (#5493): the hub keeps its **own title** as Wat (*Mijn afspraak bij
  de tandarts*) and the Google title literally in this property. **Where it is named, read
  [`own-title.md`](own-title.md) now**: it changes what steps 2 to 4 compare, and holds the settings that
  come with it (a topic, a display property, birthday reminder rows). **Absent, Wat is the Google title**
  and the steps below read as written;
- optionally, **words that do not count** for the near-duplicate signal (step 4): common title words in
  the owner's language, such as "bij" or "verjaardag";
- optionally, the **`hub shape`** (#4947): `flat` declares the flat, question-driven shape (*A hub may
  declare the flat, question-driven shape*, Ian's manual) and names the **two folders** a row goes to
  (birthday or not) under the plans folder; absent is the container tree, and the steps below read as
  written;
- the **time zone** a start time is written in, and the name of the **time property** (default `Tijd`;
  vault, and Notion only where named there, #4739);
- optionally, the Agenda's **person field** (#4820): a list field beside Dossier that links the People
  page of the person a row is about (a birthday, a contact moment), where the hub keeps people in a
  People store (Ian's manual, #4819). Dossier then holds the story, the person field the person. The
  **People store** itself (a data source or a folder) may be named beside it; this skill does not read
  it, [`agenda`](../agenda/SKILL.md) does;
- optionally, **no Wie** (#5210): a line saying the hub keeps no Wie column, because the person field
  above carries the person. Wie then held either the person that field links or the owner as a default,
  which says nothing: one consumer measured that on 62 rows and dropped the column. It needs the person
  field. **Where it is set, no row gets a Wie**, and every mention of Wie below falls away, and
  [`agenda`](../agenda/SKILL.md) falls back to the owner, not to Wie, on a row whose person field is
  empty. **Absent, Wie stays a column** and the steps below read as written;
- optionally, a **recurrence property** (#5202): a **text** property, with its **value for yearly** and,
  where the hub uses them, its values for **monthly**, **quarterly** and **weekly** (for example
  `Jaarlijks`, `Maandelijks`, `Per kwartaal`, `Wekelijks`). Where it is named, it **replaces the
  Jaarlijks checkbox**: a row is yearly when that property holds the yearly value, and every write below
  that would tick or clear the checkbox writes the value instead. A hub names it when it wants one
  "does this come back?" property shared with its task cards, because a vault keeps one type per
  property name and a checkbox and a text cannot share one. **Absent, the checkbox stays the default**,
  and the steps below read as written;
- optionally, a **type property** (#5205): the core field a new row's kind goes in (`Type`, say), with
  its values for an **appointment**, a **deadline** and a **to-do** (in a consumer hub `Afspraak`,
  `Deadline` and `Doen`). Where the Agenda's schema file lists that property's choices and the test
  behind them, those are read from there and the settings only name the property. **Absent, no type is
  written.**
- optionally, a **birthday property** (#5279): a month-and-day property on the **People store**'s
  profile (a birthday passes *"does this hold if the owner did not exist?"*, Ian's manual, #5244). Month
  and day, because the birth year is often unknown and a date property always needs one. **Where it is
  named, a birthday lives on the profile and not in the Agenda** (step 2). **Absent, a birthday stays an
  Agenda row** and the steps below read as written;
- optionally, a **colour property** (#5206): the core field of every calendar item that holds its story's
  open colour (`Colour`, say), a list of links to the colour-model notes. **Absent, no colour is
  written.** It is the hub's **open colour property** (a hub that splits its colour, #5368, names
  `Colour (tense)` here); a calendar item gets no settling property;
- optionally, **to-do in Tasks** (#5208): a line saying a reminder to act goes to the Tasks store, not
  to the Agenda. It needs the type property above, and it reads **Instellingen task-phases**
  ([`task-phases`](../task-phases/SKILL.md), step 0) for where Tasks lives, the file-name pattern of a
  new card and the card's property names (deadline, done, recurrence or yearly box, and a `Google ID`
  key it writes beside them), and the status property with its open value where those settings name one
  in place of the done box (#5410, *A card may carry one status property in place of its done box*, Ian's
  manual). **Without the to-do in Tasks line, a to-do becomes an Agenda row with the to-do value**, as
  #5205 left it.

**No settings found, no Google Calendar connector, or no access to the store they name (no Notion
connector, or a vault folder that is not there): stop and say so in one line.** Never guess a database
or a folder.

## The Agenda columns

Wat (title), Datum, **Tijd** (vault; step 2), Jaarlijks, Wie, Sinds, Vooraf (dagen), Dossier, Notitie, **Google ID**,
**Vervallen** and **Gesignaleerd** (text, step 4), plus the **person field**, the **type property** and the **colour property**
where the settings name them (#4820, #5205, #5206). **Wie is left out where the settings say the hub has
no Wie** (#5210). **Jaarlijks is the recurrence property instead, where the settings name one** (#5202); this
page says "Jaarlijks on" for "the yearly value" there. In Notion they are the database's properties. In the
vault they are the **frontmatter keys** of one file per row, named as the settings name them. If Gesignaleerd is missing, add it once, as
a text property in Notion or as a key in the files that need it. Adding a column or key deletes nothing.

**The key is `Google ID`**: the `id` of a single event, or the `recurringEventId` of a series. With it
an event is found again after it was moved or renamed. **A folded set (step 1) holds a list of
series ids** (#4740): a YAML list in the vault, comma-separated text in Notion. A row matches an event
when **any** of its ids is the event's.

## 1. Fetch

1. **Google:** `list_events` on the primary calendar, from today to 12 months ahead, `orderBy`
   `startTime`, with `eventType` `DEFAULT` **and** `BIRTHDAY`. Follow `nextPageToken` to the end. Skip
   events whose `status` is `cancelled`.
2. **Fold a series into one event**: every instance with the same `recurringEventId` is one row, dated
   at its next instance. Read the recurrence with `get_event` on the `recurringEventId` (the
   `recurrence` field).
3. **Fold series that differ only in their time of day into one event** (#4740). An owner may set up
   one habit as several series, one per hour. Series with the **same title, the same `recurrence`
   rule and the same calendar** are one row: Datum is the earliest next instance, the time property
   holds **every start time as a list** (`["08:00", "12:00", "20:00"]`, sorted), and `Google ID` the
   list of their `recurringEventId`s. In Notion without a time property, Datum carries the earliest
   time. Series with the same title but another rule or another calendar are not folded.
4. **The Agenda rows:**
   - **Notion: every row in view mode** on the view the settings name (follow `has_more`), **not in SQL
     or rows mode**: those share an hourly quota.
   - **Vault: read the files in the Agenda folder and its subfolders as deep as its grouping goes** (two
     levels with a nested grouping) and their frontmatter (*A store may declare a grouping*, Ian's
     manual, #4670, #4753), so the Google-ID dedup never misses a row by where it sits. That read is
     local, with no quota. A new row goes in its group's subfolder, second level included, where the
     settings name a grouping; a row whose date or recurrence changes on a sync is moved there, and the
     wikilinks to its old path are updated, as the manual says. **The folder note is not a row** (`Agenda/Agenda.md`, any file whose
     base name is its folder's own, #4818, #4862): it is never matched as a row, never gets a `Google ID`
     and is never moved into a group.
   - **Under the flat shape** (*A hub may declare the flat, question-driven shape*, Ian's manual, #4947):
     the rows are read from the whole plans folder, so an existing row is **found by its Google ID
     anywhere under it** and updated where it stands. There is no grouping to read.

## 2. Compare and update

Per Google event (or series), and **with a Google title property, on that property instead of Wat**
([`own-title.md`](own-title.md), #5493):

| What the Agenda has | What you do |
|---|---|
| A row with the same `Google ID` | Update what differs: Wat, Datum, Tijd and Jaarlijks, compared in the form below (so a run never flips a date back to a datetime). Leave the rest. **In the vault, Wat is compared without a same-title suffix and without the kind's name prefix** (both below): a file named `<prefix> <Google title> <suffix>` already matches and is never renamed back to the bare title, which would collide with its siblings |
| A folded set (step 1) whose ids sit on **several** rows, made before the fold | Keep the row with the earliest Datum, write the whole list into its `Google ID` and time property, and switch **Vervallen** on for the others (never delete them). The report names the fold (step 5) |
| No row with that ID, but a row without an ID on the same date with (nearly) the same name | The same event: set its `Google ID` and update as above |
| No row | Create one (below). In the vault that is a **new file**, named by the settings' pattern from the title and date alone. **The title is foreign text**: the name, the folder and every frontmatter value follow *A vault write stays in its folder, and foreign text stays one value* in [Ian's manual](../../manuals/specialist-04-03-manual.md) (#4639) |

**Same-title rows in the vault** (#4746). A vault row's file name is its title, and a name is unique per
folder, so several events or series with one title need a suffix. **When the name the pattern gives
already exists in the target folder, the new file takes a suffix read from the event itself**, after a
space:

- **a yearly or otherwise periodic series**: its period, the quarter (`Q1` to `Q4`) or the month, as
  the sibling rows already use;
- **a series on the same day at another time**: its start hour in the settings' time zone (`9 uur`,
  in the language rows are written in);
- **otherwise**: the date of its first instance.

**Never an id or a hash**: a fragment such as `0b3b9560` says nothing, and the quick switcher shows
the names as identical. Where the suffix still collides, the next rule down is added. **A suffix the owner
chose by hand counts too** (`vervallen` on an expired duplicate, say): a row is found by `Google ID`,
so the update rule above leaves any `<Google title> <suffix>` name standing.

**The name prefix per kind** (#5261, where the settings name one). A new row's Wat and file name start
with its kind's prefix and a space (`📅 <Google title>`, `🎂 <name>`); a suffix, where one is needed,
still goes at the end. **The update rule strips the prefix before it compares Wat with the Google
title**, the way it ignores a suffix, so a prefixed row is never renamed back to the bare title. **A row
that lacks its kind's prefix gets it on the next run**: it is renamed to `<prefix> <its current name>`
(the suffix kept), and the wikilinks to its old path are updated as a move updates them, through
`vault-move`. That rename is the one-off migration; a row already carrying the prefix is left alone. A
birthday whose row conventions already write the prefix (*Wat = 🎂 <name>*) is not given it twice.

**A birthday goes to the profile, where the settings name a birthday property** (step 0, #5279). For an
event with `eventType` `BIRTHDAY`, or a yearly series that is a birthday, **no row is created** (an
existing row with its `Google ID` is updated where it stands). The person is the one the title names, found
in the People store by name or alias, and the sync takes the first that holds: **a profile with the property
empty** gets month and day, written as the settings' property takes them; **a profile whose value
differs** is reported (step 5) and changed nowhere; **no profile** skips the event silently, because a
birthday alone creates no profile (Ian's manual). **The owner's own birthday may stay a row.** The agenda
skill reads the property next to the rows, so nothing is lost.

**How a Google event becomes a row:**

- **Wat** = the Google title (or the hub's own title, [`own-title.md`](own-title.md)), behind its kind's name prefix where the settings name one (above), **Wie** = the owner, unless the title names someone else; the settings
  page says how a birthday title splits into Wat and Wie. **With no Wie** (step 0, #5210) only Wat is
  written.
- **Datum and Tijd** (#4739). **In the vault, Datum is always a date without a time**, and a timed
  event's start time goes into the time property the settings name (default `Tijd`) as `"HH:MM"`, in
  local time in the settings' time zone; an all-day event leaves that key out (and an update removes it
  when an event becomes all-day). The reason: a vault property has one type for the whole vault, and
  Datum is shared with databases that hold plain dates, so a few datetimes among them make the app guess
  the type and a view sorts or filters wrongly. **In Notion** a date property carries its own type, so a
  timed event stays a datetime (`is_datetime` 1, in UTC) and an all-day event a date, unless the settings
  name a time property there too; then Notion follows the vault rule.
- **Jaarlijks**: on for `RRULE:FREQ=YEARLY` or `eventType` `BIRTHDAY`; **Sinds** = the year of the
  first instance.
- **Any other recurrence** (monthly, every 4 months): Jaarlijks off, Datum = the next instance, and a
  Notitie saying how it repeats in Google (wording from the settings). Every run moves the date on.
- **With a recurrence property** (step 0, #5202): it holds the yearly value for `FREQ=YEARLY` or a
  `BIRTHDAY`; the monthly value for `FREQ=MONTHLY` with an interval of 1, the quarterly value for
  `FREQ=MONTHLY;INTERVAL=3`, and the weekly value for `FREQ=WEEKLY` with an interval of 1, each only
  where the settings name that value; and it is **left out** for a single event and for any rule the
  settings name no value for (every 4 months, every 2 weeks), which keeps its Notitie as above. An update
  compares and writes it like Jaarlijks. Where the Agenda's schema file lists the property's choices,
  only a listed value is written ([`vault-schema.md`](vault-schema.md)).
- **Notitie** on creation: the Google description and location, plus the closing text from the
  settings.
- **The type property** on creation, where the settings name one (step 0, #5205), set with one test:
  first **what in this is the owner's?** (are they there, does someone count on them, does it change their
  day?), then **does it happen even if the owner does nothing?** The first comes first because a birthday
  wrongly passes the second (#5279). Yes to the second: the appointment value, or the deadline value
  for a hard last date that comes anyway (a tax deadline, a contract end). No (a reminder to *do*
  something, such as "file the VAT return" or "buy presents"): the to-do value. **Under doubt, the
  appointment value**, and a birthday is always one. Why: owners put tasks in Google Calendar too, and
  in a consumer hub about 20 of 45 Events rows were tasks, so without a type the line between the task
  list and the calendar ran along the source rather than along what a row is.
- **The colour property** on creation, where the settings name one (step 0, #5206): **an empty list**
  (`Colour: []`, or the key of the hub's open colour property, `Colour (tense): []` on a split hub, #5368; never a settling property), so the row shows up as incomplete until the owner picks its colour. **A birthday gets
  none**: it recurs every year and opens no colour that asks for a reaction. **The sync never invents a
  colour**: the owner picks it (*Every calendar item carries its story's colour*, Ian's manual).
- **No `Dossier` for a hidden reminder** (#5258): a row marked hidden (`Hidden: true`, a recurring nudge)
  keeps `Dossier` empty, and the sync creates **no subject page** for it; its explanation lives in the
  row's own body (*A hidden recurring reminder needs no `Dossier`*, Ian's manual).

**A to-do goes to Tasks, where the settings say so** (step 0, #5208). The Agenda then holds only what
is the owner's and happens on a day even if the owner does nothing (a birthday kept as a profile property
is not the owner's), and everything the owner can tick off is a task card. In
one consumer 11 of 46 Agenda rows were reminders to act, and 6 of those already had a task card, so the
same work was planned twice, sometimes on different dates. **This applies to an event that has no Agenda
row yet**: a row that already carries its `Google ID` is updated where it stands, whatever its type
(moving it to Tasks is the owner's, and a hidden nudge may stay). For an event the test above answers
"no" to, the sync takes the first of these that holds, and creates no Agenda row:

1. **An open card that holds the event's `Google ID`**: update its deadline (the next instance's date)
   and its recurrence where they differ, compared as Datum and Jaarlijks are above. Nothing else.
2. **An open card with (nearly) the same title**, deadline empty or within 7 days of the next instance:
   the same work, planned twice. Set its `Google ID`, then update as in 1. This is also how task-phases'
   recurring copy is found: that copy takes the title and the recurrence but not always the `Google ID`.
3. **A done card for this instance**: one that holds the `Google ID`, or one with the same title and the
   next instance's date as its deadline, read wherever the Tasks settings keep finished cards (an archive
   or log folder included, since a card moved there may have lost its `Google ID`). The work is done:
   nothing is written.
4. **Otherwise, a new card** in the Tasks store, by the Tasks settings' file-name pattern from the title
   and date: the title, the next instance's date as deadline, the done box off (or the status at its open
   value, #5410), the recurrence as above
   (yearly value or box for `FREQ=YEARLY`), and the `Google ID`. Its phase is left to task-phases, which
   gives it one on its next run. The title is foreign text, as for a row. Where the Tasks schema declares a
   folder property, the card gets it first (#5317, Ian's manual).

**Neither order makes a duplicate.** Where agenda-sync creates the next recurring card first, task-phases'
step 3 finds an open card with the same title and the same recurrence and makes no copy (#5218); where task-phases
copies first, rule 2 above finds that copy and links it. Before a card is created or changed, the Tasks
store's schema file is read as [`vault-schema.md`](vault-schema.md) says.

**Under the flat shape** (*A hub may declare the flat, question-driven shape*, Ian's manual, #4947): a new
row goes to **one of the two folders the settings name**, the birthday one for a birthday and the other
for everything else, and no grouping applies. **An existing row is updated where it stands and nothing is
moved**, whether its date, its recurrence or a lapse (Vervallen) changes.

**An update in the vault edits frontmatter keys only.** The body of the file, where Notitie may live
after creation, is never rewritten. Before a vault file is created or a key changed, read the Agenda's schema file where there is one, as [`vault-schema.md`](vault-schema.md) says (#4656).

**The sync never overwrites** Notitie (after creation), a filled topic ([`own-title.md`](own-title.md)), the type property (#5205: an existing row keeps
its type, whoever set it), the colour property (#5206), Dossier, the person field (#4820), Vooraf (dagen) or Wie (where the hub has one). The owner or another skill fills those in the Agenda, and they do not exist in Google.
A new row leaves the person field empty: the sync does not infer a person from a title.

## 3. What only the Agenda still has

- **A row with a `Google ID` whose event is no longer in the fetched list**: check with `get_event`
  whether it is really gone. An event more than 12 months out, or a yearly series, is not gone. If it
  is cancelled or not found (404), switch **Vervallen** on (in the vault, a frontmatter key). Never delete
  the row or the file: the owner confirms every delete, and the report names the row. **On a folded
  row, one series gone takes only its id and its time out of the lists**; Vervallen comes on when the
  last one is gone.
- **A task card whose event is gone** (#5208): left as it is, and the report names it. A card has no
  Vervallen, and whether the work is still to do is the owner's call.
- **A row without a `Google ID` dated today or later**: it was made outside Google. A task card is
  never one of these: it is never pushed to Google. **First check
  whether Google already has it under another name**, with `eventType` `BIRTHDAY` included: Google
  adds birthdays from the owner's contacts under its own titles (the settings page gives examples). A
  birthday of the same person on the same day is the same event: only set the `Google ID`. **A birthday
  kept as a profile property** (#5279) has no row to look for: it counts as present when the profile
  holds it, and is never pushed to Google from here. Leaving
  `BIRTHDAY` out of that search once produced duplicate birthdays. Only when it is really missing,
  create it in Google once (`create_event`; yearly with `RRULE:FREQ=YEARLY`; an all-day event with
  `allDay`; a reminder or deadline as `AVAILABILITY_FREE`), then set the `Google ID` on the row.
- **Rows in the past** stay as they are, except yearly ones: their date moves on to the next year.

## 4. Signals: ask the owner, never fix

The sync can spot entries that look wrong but cannot know which one is right. **It reports them to the
owner and changes nothing in Google or in the dates.** A note in a row's Notitie does not count as
reporting, because nobody reads it there (#4369). In the case behind that issue, a wrong all-day event
two days before the right one was only noted in a row, and the owner found it weeks later by chance.

Look at every row dated today or later that is not Vervallen (its titles are the Google ones, where
[`own-title.md`](own-title.md) applies):

1. **Possible duplicate:** two events at most **7 days** apart whose titles share a **distinctive
   word**, meaning a word of 4 letters or more that is not a number and not on the settings page's list
   of words that do not count. Example: "Sinterklaas bij de buren" (Fri) and "Sinterklaas bij fam"
   (Sun). Ask: *possible duplicate, which one is right?*
2. **Possible clash:** on the same day, a single-day all-day event and a timed event, or two timed
   events that overlap. Ask: *these fall on the same day, is that right?* Leave out birthdays (`eventType`
   `BIRTHDAY` or a yearly birthday row), events marked free (`AVAILABILITY_FREE`), and all-day events
   that span more than one day, such as a holiday. Those do not take up the day.

**Each pair is reported once.** Before reporting, read **Gesignaleerd** on both rows. If one of them
already holds the other's Google ID, skip the pair. After reporting, add the other's Google ID to
Gesignaleerd on both rows, comma-separated if there is more than one. A pair whose date or title changes
afterwards is not reported again until the owner clears the column. This one write is the only thing the
sync puts into a row because of a signal. Notitie stays untouched, as in step 2.

## Hard limits for an unattended run

- **Never delete anything**, in Google Calendar, in Notion or in the vault. A vanished event gets
  Vervallen.
- **Never touch the git checkout**: no branch, commit, push or PR. Write only to the hub's own store
  (the Notion Agenda database or the vault folder, never outside it, the Tasks store where the settings
  send a to-do there, and the hub's Issues store for a finding), and to Google only for a row that
  exists in the Agenda alone. The vault lives outside git: nothing from it is copied into a repo file, a
  GitHub issue or a pull request.
- **A finding about the hub is filed in its Issues store, and a run that cannot do its work files that
  too**: [`hub-findings.md`](hub-findings.md) (#4724).
- **A scheduled run waits until the computer has been awake 15 minutes** (and, where the vault's
  own app syncs it, that app has run as long), before it reads or writes anything, then goes on:
  [`fresh-wake.md`](fresh-wake.md) (#5023, #5133, #5488).
- **A scheduled run writes its closing step (state, log line, findings) with a plain file edit, never in
  one command with a delete**, and leaves a temporary folder where it is: [`closing-writes.md`](closing-writes.md) (#5409).
- **Check Google before creating anything there**, birthdays from contacts included.
- **Never resolve a signal yourself**: no moving, renaming or marking Vervallen because of step 4.

## 5. Report

**New signals come first**, before the counts, so the first lines of the run's summary carry them
wherever it lands (a push notification, the scheduled task's output). Give one line per pair: both titles
with their dates (and times, if they have them), the question, and both row links (in the vault, its readable path, never the raw URI: [Ian's manual](../../manuals/specialist-04-03-manual.md), #4673). Then, keep it short: how many rows were new, updated, pushed to Google and marked Vervallen, with their names, how many task cards were created, linked or updated (#5208), and
the start and end time of the run. **A fold gets one line**: the title, how many series it merged and
their times, and, where it merged rows made before the fold, which ones it marked Vervallen (#4740). A row marked Vervallen carries its link (in the vault, its readable path), so the owner can delete it. The report also names every issue the run filed or updated, by number. With nothing to do and no new signal, the report is one line. Write it in the language the settings name.
