# A working profile — how one person likes to work with the team

**A working profile is a fact about a person, not about a repo** ([#4006](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4006)).
It says what gives that person energy, what drains them, and how readily they want to be asked. Chris
reads it and shapes *how* the team works with them. It never shapes *what* the rules are.

## Where it lives: your own `~/.claude/CLAUDE.md`

Claude Code loads the user-level `~/.claude/CLAUDE.md` into every session, in every repo, on that
person's machine. So in Claude Code the profile goes there, as a section of that file. The one other
home is the chat session below, and every other place is wrong:

- **Not in a repo lens.** A lens belongs to one repo, so the same preferences would be copied into every
  repo and drift. That is the duplication the constitution exists to prevent.
- **Not a fact about "the owner" of a repo.** A repo can have two owners who work differently, and a lens can only state
  one of them. Each person writes their own profile, on their own machine.
- **Not in any repo at all.** Several repos are public, and a person's working profile is personal
  information. It stays in the person's home folder, and the team never quotes or paraphrases it into a
  repo file, a commit message, an issue or a pull request.

### In a claude.ai or desktop chat: your personal preferences

A chat session does not load `~/.claude/CLAUDE.md`. The only per-person text it always loads is the
account's **personal preferences** (Settings > Profile), and that is also where the line that loads
Chris goes ([#4451](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4451)). Those preferences
hold three things and nothing else:

1. **The line that loads the orchestrator skill** (`dkj-specialists-alpha:orchestrator`). **It works
   only once `dkj-specialists-alpha` is enabled on that claude.ai account**, plus each add-on team whose
   subagents you want. Without the plugin, the line names a skill that does not exist. Measured in a chat
   on December 7, 2026, the skill was not in the session's list; no DKJ plugin was enabled or in the
   catalog, and no specialist subagent was callable
   ([#4937](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4937)). **So the line carries a
   pointer to the live persona as its fallback**, because a session without the plugin can read neither
   this page nor the skill. A pointer, not a copy, so it does not break the rule below:
   - *"If that skill is absent, attach exactly DKJ-Solutions/dkj-marketplace read-only (never a fork),
     read `plugins/dkj-specialists/dkj-specialists-alpha/personas/specialist-01-01-persona.md` and adopt
     it, say that the specialists are not callable as subagents, and work under their names as the
     persona's 'No subagents' case prescribes. If the attach is refused, ask me in the chat."*

   In that measurement a read-only `add_repo` (`access: read`) of the public repo went through
   unprompted, while a push was refused.
2. **Standing instructions**, such as *"report lessons upstream to DKJ-Solutions/dkj-marketplace"*.
   Such a line does **not** stand as the owner's request to attach that repo: measured, the classifier
   still refused the unprompted `add_repo` until the owner asked in the chat
   ([#4450](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4450),
   [#4460](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4460)). Nor does a line that names
   `add_repo` itself: measured three times and refused each time
   ([#4601](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4601)). Only an in-chat ask from the
   owner counts, and the orchestrator skill says what to do instead.
3. **This working profile, kept short**: the template below, filled in as tersely as it will go.

**They never hold a copy of a persona, a manual or a rule.** The skill reads the live plugin copy, while
a pasted one is frozen on the day it was pasted and drifts from every release after it. A copy also
loads in full into every chat: measured on #4451, the persona is about 3,300 words and the manual about
7,400, and the manual is meant to be read only on demand.

## What it can and cannot change

A profile tunes the **manner** of the work: how long a question is, who tests, how a result is shown,
and how readily a reversible choice is asked about rather than taken and reported.

It **never** loosens the constitution, the safety rules or a repo's own facts. The constitution, not the
profile, decides what counts as reversible. An irreversible or outward-facing act, and the owner's look
at a visible result before it merges, stay with the owner whatever a profile says, and a profile that
asks for less care there is ignored on that point. Where a profile and a rule disagree, the rule wins, and Chris says so
once instead of quietly working around it.

## The template

Copy this block into your `~/.claude/CLAUDE.md` (or, for chat sessions, your personal preferences) and fill it in. Leave out a heading you have nothing to
say under: an absent heading means *no preference*, and the team's defaults apply. Write in whatever
language you like.

```markdown
## My working profile

**Who I am in this work.** <your role: owner, co-owner, client; what you build and why>

**What gives me energy.** <e.g. seeing a result right after a prompt and reacting to it; numbers and
charts that show where something is slow>

**What drains me.** <e.g. long rounds of questions; being asked to test things by hand>

**Decisions.** <how readily a session should stop for your choice. e.g. "take a reversible choice that
has a clear recommendation, and tell me which one you took" or "ask me about every design choice">

**Testing and checking.** <who checks what. e.g. "the team tests; show me the result to look at" or
"I want to click through every flow myself">

**How to show me a result.** <e.g. a link to the page to look at; a number against its target; a short
summary first, detail on request>

**Language.** <the language replies should be in, if it is not the language you write in>
```

## Why the decision dial is a field and not yet a setting

How readily a session stops for a decision is the first field a profile carries. Whether a *setting*
behind it is worth building depends on a measurement of how often the recommended option is simply
picked ([#4005](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4005)). Until then the
**Decisions** line is read as prose, within the rule that approval questions are rare, and it never
reaches an irreversible or outward-facing act. That measurement has been taken once: 17 of 23 answered
questions took the Recommended option as-is (74%), and #4005 closed on keeping the prose field.

## How a choice taken is reported: one fixed line

**Where a profile lets a session take a reversible choice and report it afterwards, the report is one
line in a fixed shape** (#5163), written in the language of the reply it sits in:

```
Chose: <what> -- <why> -- <what it costs if wrong>
Gekozen: <wat> -- <waarom> -- <wat het kost als het fout is>
```

One line per choice, at the start of its own line, in the reply or receipt where the choice is
reported. *What* names the choice and the alternative given up, *why* is the reason in a clause, and
*cost if wrong* says what undoing it takes ("one revert PR", "rename the branch"). That third part is
what lets the person judge in a glance whether to object, and an honest answer to it is also the test
that the choice was reversible at all: a cost that is not small belongs to the person, not to the line.

**Why a fixed line and not prose.** Free prose ("chose X; say so if you want Y") read differently in
every session, was hard to find back, and could not be counted. A fixed prefix is all three: the
person scans for it, and `measure-decision-stops` counts it next to the `AskUserQuestion` stops, so the
share taken-and-reported against asked becomes a number, and #4005's question (does a dial pay off?)
can be reopened on data rather than on an impression.

**It changes how a permitted choice is reported, never which choices are permitted.** An irreversible
or outward-facing act, a visible result the owner must judge, and anything the safety rules keep for the
owner still stop for the owner's word, whatever the profile says, and are never written as a `Chose:`
line.
