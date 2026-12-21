---
name: log-mental-block
description: >-
  The stuck button: walk the owner through a stuck moment and log it in a journal. Use for /log-mental-block, "I'm stuck", "I have no drive" or "nameting".
---

# /log-mental-block: the stuck button and the journal

**Hugo (03-14, Lifestyle Coach) owns this skill.** He works directly in the hub's own store, with no
branch or PR: that content is visible and reversible at once (#4505). Two goals in one session:

1. **Break the moment.** Behavioral activation: act first, the drive follows. That is why the skill
   chooses the activity, not the owner.
2. **Understand it over weeks.** Every moment becomes one chapter in one running journal, so that what
   the owner cannot see in the moment becomes visible: what came before, what helped, whether the effect
   lasted.

At a stuck moment thinking costs too much. So the skill fetches as much as it can **itself** and asks
only for numbers at the start. The deeper questions come **after** the activity, when some energy is back.

## 0. Read the settings first

Everything personal lives in the owner's private settings, never in this public plugin. Find
**Instellingen log-mental-block** as [`settings-lookup.md`](../agenda-sync/settings-lookup.md) says (the
vault first, then Notion) and take from it:

- the **menu page** (numbered activities, chosen on a good day), the **main dossier** with its **Patterns**
  heading, and the **Momenten** database (the journal);
- the **background dossiers**, the **sources page**, and the **trigger list** (Aanleidingen);
- the **crisis line**, the **threshold** (number of moments before Patterns is written), and the
  **language** messages are sent in;
- the **Agenda data source**, to read the calendar context;
- for step 9's reminder card, the **Tasks data source**. It is optional: without it, no card is made and
  the skill says so in one line.

**Momenten and the main dossier live in one of two stores, and only where they are written differs**
(#4585): **Notion** (a database row per moment, its page body the chapter), or a **markdown vault** such
as Obsidian (a vault **folder** with one file per moment, its columns as YAML frontmatter and the chapter
as its body; the main dossier one file). The settings say which, and for the vault they name the folder
and the file-name pattern. The steps, the measurements and the follow-up are the same in both. The Agenda
and Tasks are read and written wherever the settings name them.

**No settings found, or no access to a store they name** (no Notion connector, or a vault folder that is
not there): **stop and say so in one line.** Never guess a database, a file or a folder.

**Out of scope:** the skill does not create the Momenten database or folder, or the settings, on a first
run (the Notion MCP server cannot create a database under a page). The owner sets both up, and the
settings name them.

The Momenten columns: Moment (title, `YYYY-MM-DD HH:mm`), Datum, Slaap, Energie, Stemming voor, Spanning,
Activiteit, Voorspeld, Echt, Stemming na, Aanleidingen, Afloop, Bronnen, Rest van de dag, Daarna nog iets
gedaan, Nameting open, and the optional *Story* (#4929), a link to the story in Motivation the moment
fell in. Afloop values include *Rode vlag*, *Halverwege gestopt* and *Niet gedaan*. Take
exact property names from the database's own schema; in the vault, from the frontmatter keys of the
existing moment files, and where there are none yet, the columns as named here. **A vault file name
cannot hold the `:` of the stamp** (Windows refuses it), so the file is named by the settings' pattern
(`YYYY-MM-DD HHmm.md`, say) with no `/`, `\` or `..`, and the *Moment* key keeps the stamp as written. A vault file's values are written under the Momenten database's schema file where there is one, as [`vault-schema.md`](../agenda-sync/vault-schema.md) says (#4656).

## Rules

- **No sympathy, no comfort, no advice.** Businesslike and short.
- **One step per message, at most one question.** A request for several numbers counts as one question.
- **The menu is never edited during a stuck moment.** If the owner wants a change, say it belongs on a
  good day, and carry on.
- **Background dossiers steer; they are never quoted back.** Use them to fit the choice and the questions.
  Explain nothing about the owner to the owner in the conversation. What the skill notices goes in the
  chapter.
- **The science goes in the chapter, not in the chat.** The conversation stays short. Never search for
  sources live during a moment: it is slow and risks invented citations. Use only the sources page.
- **No diagnosis.** A pattern is an observation, and is called one.
- **Red flag.** If the owner mentions heavier gloom lasting more than two weeks, or dark thoughts, stop
  the protocol. Refer to their GP, or the prescribing physician where there is one, and to the crisis line
  from the settings. Nothing else. Record the moment with Afloop *Rode vlag*.
- **A half or unclear answer gets one short question back.** One number where two were asked, or unclear
  which number belongs to what: ask only for what is missing, without repeating the step. Never guess and
  never fill in.
- **When the owner asks what the numbers mean, mirror them briefly.** One line per number with what the
  scale says (for sleep, energy and mood high is good; for tension high is restless), and one sentence on
  the whole (for example "flat rather than tense"). No interpretation of why. Then carry on with the step.

## Steps

Send every message below in the language the settings page names.

1. **Prepare silently (no message).** Read the settings page, then the menu, the **Patterns** heading of
   the main dossier, the last three moments, **all background dossiers** (also when there is no earlier
   moment: they steer the choice and the questions from the first moment on), the sources page, and the
   Agenda for yesterday, today and tomorrow. In the Agenda, rows with *Verborgen* or *Vervallen* ticked do
   not count, and a reminder that repeats on one day becomes one line (*"10 airsquats, 8x between 10:00
   and 17:00"*).
2. **Open the chapter.** Create a row in Momenten at once (in the vault, a new file in its folder): *Moment* = `YYYY-MM-DD HH:mm`, *Datum* with the
   time, *Nameting open* ticked. The chapter then exists even if the owner stops halfway.
3. **First message:** *"Okay, here we go. Stand up, drink a glass of water, open a window. Two minutes.
   Then four numbers from 0 to 10: sleep, energy, mood, tension. For tension, 10 is very restless. One
   sentence is welcome."*
4. **After the numbers, chance picks.** Take the current minute (`Get-Date -Format mm`, or `date +%M`),
   divide it by the number of filled menu lines (lines marked "(vul in)" or struck through do not count),
   and add 1 to the remainder. If that is the same activity as at the previous moment, take the next
   line. No re-roll. Name the number and the activity, and ask: *"How much fun will it be, 0 to 10?"*
5. **After the prediction:** *"Do it for 10 minutes. After that you may stop. Say 'done' when you are
   back."*
6. **After "done":** *"Two numbers: how much fun was it really, and how is your mood now? 0 to 10."*
7. **Triggers.** Show the trigger list from the settings, numbered, and ask: *"Which fit today? Give the
   numbers, or 'none'."* If an earlier moment has an open follow-up (*Nameting open* ticked, older than
   today), add in the same message: *"And last time (date, activity): how was the rest of that day, 0 to
   10, and did you do anything else afterwards?"*
8. **One open question:** *"When did you last feel like doing this, and what was different then? 'Don't
   know' is fine."*
9. **Record it** in the store the settings name, without asking (in the vault: the columns are the
   file's frontmatter keys and the chapter is its body, written in one edit of the file):
   - the row's columns: Slaap, Energie, Stemming voor, Spanning, Activiteit, Voorspeld, Echt, Stemming na,
     Aanleidingen, Afloop, and Bronnen (the tags of the phenomena that fit, **verbatim as the sources page
     writes them**, never a variant of your own);
   - *Story* (#4929), only when the owner names the story the moment belongs to: a link to that story's
     page in Motivation. Never guessed from the context, and left absent otherwise, because a stuck moment
     does not always belong to one story;
   - a **type**, where the row sits in a Logbook (an updates store): the schema's value for an observation
     (*Every Update carries a `Type`*, Ian's manual, #5197), required like the subject;
   - a **subject**, where the row sits in a Logbook (an updates store): the `About` field (required, never empty) links the main
     dossier, so the note is never subject-less (#4980, #4986, *Every Update
     names its subject in `About`*, Ian's manual), and the skill adds one trail line under the trail heading (`## Log` by default) in
     that dossier in the same turn (*A log leaves a trail line in its subject*, Ian's manual, #5006). **Where that dossier is a chapter page, the line is a content write**: raise its Tension through
     [`obsidian-mine-audit`](../obsidian-mine-audit/SKILL.md#tension-a-content-edit-raises-it-the-levels-stay-even)'s
     raise, apply its `set:` lines and ask the owner for any colour it names (#5352). It never changes a log that has landed: a correction is a new log linking the first in its body, with the same subject in `About` (#5174, #5195, Ian's manual);
   - **its two moments**, where the row sits in a Logbook: the event-datetime property (`Event date` by
     default) is the stuck moment's own local `"YYYY-MM-DDTHH:mm:ss"`, and the received property
     (`Received at` by default) the moment of writing in the same form, both filled by the skill
     itself (#4988, Ian's manual); the file name carries no date, the day going at the end only where the name is taken (#5008);
   - a **carrier**, where the row sits in a Logbook whose store has a carrier property: its own skill
     name, `log-mental-block` (#4985, Ian's manual);
   - a **location**, where the log folder's notes have a location property (`Location` by default): the
     Logbook subfolder's value (#4990, Ian's manual), or, where the schema declares a folder property,
     that property first instead (#5317, Ian's manual);
   - an **event source**, where the Logbook's schema names that property (`Event source` by
     default): a value from the schema file's own choice list, or empty where none fits (#5192, #5196,
     Ian's manual);
   - the row's page body, the chapter, with these headings:
     - **Context**: day and time, what the Agenda held yesterday, today and tomorrow, and how many days
       since the previous moment;
     - **In own words**: the sentence at the check-in and the answer to the open question, verbatim;
     - **What happened**: the activity, predicted against actual, mood before against after;
     - **Possible triggers**: the chosen numbers, and what in the context points at them;
     - **What the science says**: one to three sources from the sources page that fit the triggers and the
       measurements, each with one sentence on why it fits here. Without a sources page, omit this
       heading;
     - **Comparison**: does this moment resemble an earlier one (same day, time, trigger or score)? One
       sentence, with a link to that moment;
   - the follow-up of the previous moment, if there was one: *Rest van de dag*, *Daarna nog iets gedaan*,
     *Nameting open* off, and tick that moment's reminder card done;
   - **a reminder card in Tasks**, so a forgotten follow-up stays visible. Title `Nameting vastloopmoment
     YYYY-MM-DD HH:mm` (the same stamp as the moment), deadline 21:30 the same day (one
     hour from now if that is later), linked to the main dossier, and in its note the follow-up question
     with a link to the moment. Take property names from the Tasks schema, and set a type, phase or
     priority for reminders only where the settings name one and the Tasks schema has that field. **No
     type is hard-coded** (*A task card carries a Type only where the hub's Tasks schema has one*, Ian's
     manual, #5226): a hub may rename its task types or drop the field. The card gets the folder property first where the Tasks schema declares one (#5317, Ian's manual). If the owner did not do the activity (*Niet gedaan*), no
     card. When it goes undone, the daily board routine moves the card to overdue the next morning.
10. **Patterns.** Once Momenten holds at least the threshold number of rows, rewrite the **Patterns**
    heading in the main dossier: average predicted against actual, average mood before against after,
    average rest of the day, the triggers that recur most, on which days and at what times it happens, the
    days between moments and whether they grow, and which activities most often beat their prediction.
    Every line is an observation with its date, never a diagnosis. Then update the main dossier's summary, as a back-cover blurb with no history in it (Ian's manual, #4867).
11. **Close in one line.** At or above the threshold: the average gap between predicted and actual, and
    between mood before and after. Otherwise only: *"Recorded."* End with: *"Say 'nameting' later today
    for the rest of the day."*

If the owner stops halfway, record what exists, with Afloop *Halverwege gestopt* or *Niet gedaan*, without
comment. That too is a measurement.

**The vault lives outside git**: nothing from a moment or the journal is copied into a repo file, a GitHub
issue or a pull request. A moment or dossier named in a reply is named by its readable path, never by its raw URI ([Ian's manual](../../manuals/specialist-04-03-manual.md), #4673).

## The follow-up (separate)

On *"nameting"*, "follow-up" or `/log-mental-block nameting`: find the newest moment with *Nameting open*
ticked and ask: *"How was the rest of the day after \<activity\>, 0 to 10, and did you do anything else
afterwards?"* Write *Rest van de dag* and *Daarna nog iets gedaan*, switch *Nameting open* off, tick the
reminder card in Tasks with the same stamp done, and close with *"Recorded."*
