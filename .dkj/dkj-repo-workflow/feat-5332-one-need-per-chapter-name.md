## feat/5332-one-need-per-chapter-name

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

#5333 already moved the chapter rules into `obsidian-mine-audit` and its script checks *exactly one need
noun*. What #5332 still asked for: the rubric naming Maslow's five needs, and the issue's last comment
(a place of residence counts as replaceable).

### CREATE

- [x] `obsidian-mine-audit/SKILL.md`: the `replaceable words` setting names the place the owner lives;
  rubric question 1 names Maslow's five needs with example nouns, and the split example.
- [x] Ian's manual: the replaceable list in *a brand ... never names a chapter* gains the place the owner lives.

### TEST

- [x] Docs only; the script's behaviour is unchanged (the hub supplies the words through its settings).
  The gates run through `ship-pr`.

### DEPLOY: feat/5332-one-need-per-chapter-name

A life hub's chapter rules now say which need a chapter name may carry: the `obsidian-mine-audit` rubric
names Maslow's five needs (physiological, safety, belonging, esteem, self-actualisation) with example
nouns, so a page that serves two needs splits into one page per need. The place the owner lives (a town,
an address, a home) joins the replaceable things a chapter name never carries, in the skill and in Ian's
manual.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

dkj-specialists-lifehub: a chapter's name carries exactly one Maslow need

