# The hub's own title beside the Google title (#5493)

Read this page **only where the settings name a Google title property**. Absent, a row's Wat is the Google
title and [`SKILL.md`](SKILL.md) reads as written.

A hub whose notes all carry the owner in their name (*Mijn ...*) wants the same of its calendar rows. The
calendar app is the owner's quick-capture place, so a title there may stay short or rough. So a row
carries **two titles**: the Google title, literally, in a property, and the hub's own title as its Wat
(in the vault, the file name).

## The settings

- the **Google title property** (`Google title`, say). Naming it turns this page on;
- optionally, the **possessive** and the **form** of the own title (default: the possessive of the
  language rows are written in, then what the event is);
- optionally, a **`title word limit`** (#5497), a number such as `8`: the most words a new row's own title
  has. Absent, there is no limit;
- optionally, a **topic property** (`Topic`);
- optionally, a **display property for date and time together** (`When`), with the form it is written in;
- optionally, the **birthday reminder** value of the type property, where the hub keeps one reminder row
  per person beside its birthday list.

Two settings of `SKILL.md` read more widely here. The **name prefix** may be left out for every kind: where
all rows share one icon, it says nothing. The **type property** may have more values than appointment,
deadline and to-do (outing, holiday, invitation, milestone, reminder, birthday), and a value may carry an
icon (`📘 Afspraak`). Each is written exactly as the settings or the schema file list it, with the test
that stands there. Where a birthday value is listed, a new birthday row gets that one instead of the
appointment value.

## What the sync compares

- **The Google title property is compared with Google, never Wat.** On a difference the sync writes the
  Google title into the property, literally.
- **A row whose property is empty** (one from before this setting) gets it filled. Its name stays.
- **A changed Google title renames the row only when it makes the current name wrong**: another person,
  place or subject, not another wording. The rename goes through `vault-move` in a vault, and the report
  names the old and the new title. A birthday reminder is never renamed.
- **The sync never changes a Google title, and never reports one as something to fix**: neither a rough
  Google title nor a difference between the two titles is a finding.

## The own title of a new row

Prefix (where the settings name one), possessive, then what it is in plain words, following *A calendar
row's own title names what the owner has* in [Ian's manual](../../manuals/specialist-04-03-manual.md):
`Mijn afspraak bij de tandarts` for the Google title *Tandarts*.

- **The noun follows the row's kind**: an outing is `Mijn uitje ...`, never `Mijn afspraak ...`.
- **Use only what the event says, and invent nothing.** Under doubt, keep the Google words behind the
  possessive and that noun.
- An event the owner has not said yes to is an **invitation**: `Mijn uitnodiging van <wie> voor <wat>`.
  That is an event somebody else invited them to, whose own response in Google is open or tentative. One the
  owner made is not. Once the response is a yes, the name is wrong and the row is renamed as above.
- **Under a `title word limit`** the title is written within it, never cut off, and the reason or detail
  that does not fit goes in the first line of the new row's Notitie (*A new title stays within the hub's
  word limit*, [Ian's manual](../../manuals/specialist-04-03-manual.md)). The Google title property keeps
  the full Google title. An existing row is not renamed for its length.
- The title is still foreign text, so the file-name rules of `SKILL.md` step 2 hold, and so does the
  suffix where the name already exists in the folder.
- A to-do that goes to Tasks gets the title a task card gets there, not this one.

## Topic and the display property

- **Topic** is the subject in **at most five words**, without prefix, possessive, date or time
  (`Tandarts`), because names that all start alike are hard to scan. It is not the Google title. **Where
  the hub has a note the event is about, Topic is a link to it** with those words as link text
  (`"[[<path>|Tandarts]]"`); otherwise it is plain text. The sync makes no note for it, and under doubt
  about which note it writes plain text. A new row gets a Topic; **a filled Topic is never overwritten**.
- **The display property** is written together with the date and time properties and kept in step with
  them: any run that changes one of those writes it again. It is never read as the source of either.

## Birthday reminder rows

A row **without a `Google ID`** whose type is the birthday reminder value has no event in Google, on purpose. The sync **never
pushes it to Google**, **never marks it Vervallen**, and moves its date (and the display property) to the
next occurrence once it has passed. A Google birthday of the same person, one from
the owner's contacts included, is not linked to it and creates no second row. It is left out of both
signals of step 4.

## Matching and signals

- **A row without a `Google ID`** (step 2's match on date and name) is compared on its Google title
  property; where that is empty, on Topic's words; where that is empty too, on its name without the
  possessive and the word for its kind.
- **The possible duplicate signal** (step 4) reads the same words, never the bare name. Otherwise the
  words every row shares (*mijn*, *afspraak*, *uitnodiging*) would pair unrelated events.
- **A row that exists only in the hub** and is pushed to Google (step 3) goes there under its Google
  title property, else Topic's words, else its own name, and the title sent is written into the property.
- The report names a row by its own title.
