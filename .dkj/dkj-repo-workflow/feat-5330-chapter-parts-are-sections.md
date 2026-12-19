## feat/5330-chapter-parts-are-sections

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

Inbound #5330: the owner retired `Children` in a vault hub's chapter layer, reversing the hub-page
half of #5245. Verified on pickup: the #5245 hub-page rule stands in Ian's manual, and the "only a
group page carries `Children`" line in Onyx's manual and the vault schema. Quinn's manual repeats only
the naming rule of #5245, not the hub-page rule, so it needs no change. The word-count skill's split
shape (child dossiers) is the same rule seen from the count, so it gets the chapter-layer carve-out.

### CREATE

- [x] Ian's manual: `Children` carries no meaning in the chapter layer; a chapter over the split
      threshold keeps its parts as `##` sections, links point at sections, a part with two parents goes
      into one, pages outside the layer go under *See also*, existing member pages are merged.
- [x] Onyx's manual: no `Children` in the chapter layer; a link to a part points at its section.
- [x] `vault-schema.md`: `Children` added to the chapter layer's absent properties.
- [x] `dossier-wordcount` skill: a chapter-layer page is never split into member pages.

### TEST

- [x] Docs only; the gates `ship-pr` runs judge the links and the plugin integrity.

### DEPLOY: feat/5330-chapter-parts-are-sections

In a vault life hub, a large chapter now keeps its parts as `##` sections on one page instead of a hub
page with member pages linked through `Children` (#5330, reversing that half of #5245). Ian merges
existing member pages into their chapter, links point at the section, and a page outside the chapter
layer goes under *See also*; Onyx, the vault schema and the word-count skill follow.

**Score:** 3

#### What makes this deploy extra special

A hub owner gets one page per chapter: no more chapters spread over a hub page and member pages, and
the word-count flag no longer proposes splitting a chapter into child pages.

**Score:** 3

#### Pull Request

A large chapter keeps its parts as sections, no Children pages
