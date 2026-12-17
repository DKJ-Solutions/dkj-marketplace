## docs/5254-subjects-page-written-as-chapter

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

### CREATE

- [x] Ian's manual: the dossier layout of #5020 is now written as a chapter of the owner's biography (lead says what the topic is in the owner's life), the knowledge layer keeps the encyclopedic form, existing pages move along on their next edit
- [x] Ian's manual: the article-or-section test (#5235) becomes the chapter-or-passage test; the Subtitle reads like the line under a chapter title (#5065); `Wiki` keeps its name and names the chapter layout; the #5031 test asks for a chapter
- [x] Ian's subagent and the `dossier-audit` skill follow the same wording; Auden's manual only says "wiki page", which still holds, so it is unchanged

### TEST

- [x] No Wikipedia or encyclopedia wording is left for the owner's Subjects layer in the lifehub plugin; the library rule (#5249) keeps it, deliberately

### DEPLOY: docs/5254-subjects-page-written-as-chapter

In a life hub, a page in the owner's Subjects layer is now written as a chapter of the owner's biography,
not as an encyclopedia article: the same layout, with a lead that says what the topic is in the owner's
life, a chapter-or-passage test for whether a part gets its own page, and a Subtitle like the line under a
chapter title. The Wiki form keeps its name, the library keeps the encyclopedic form, and existing pages
move along when they are next edited.

**Score:** 3

#### What makes this deploy extra special

A page's structure now agrees with its biography-chapter name.

**Score:** 2

#### Pull Request

docs: a Subjects page is written as a chapter of the owner's biography

