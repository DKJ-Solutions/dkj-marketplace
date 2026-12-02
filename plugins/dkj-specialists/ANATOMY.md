# Specialist anatomy

> A wiki page: the five kinds of file one specialist is built from, and how they differ (#4713). The
> product site renders it at `/plugins/dkj-specialists/anatomy`. The rules behind it are in
> [`README.md`](README.md#manuals--the-split-model), which wins where the two ever disagree.

## Each file in one line

| File | What it is | Who reads it | When | Where it lives | Who changes it |
|---|---|---|---|---|---|
| **Subagent def** (`subagents/…-subagent.md`) | The executable abbreviation: frontmatter (`name`, `description`, `tools`, `maxTurns`) and a compact working method | Claude Code itself, which registers it as a subagent; the `description` is the routing signal | Every session (the description) and every dispatch | The plugin, public | The source repo, through a release |
| **Manual** (`manuals/…-manual.md`) | The full playbook: the hard rules, the trade-offs behind them, the tone | The subagent when in doubt, and the main loop | On demand | The plugin, public | The source repo, through a release |
| **Persona** (`personas/…-persona.md`) | What stands in for a subagent def for a specialist who works in the **main loop** (Chris, Bianca, Derek, Rendall) | The main loop itself, in the conversation | Chris every turn (an `@` import), the others on demand | The plugin, public | The source repo, through a release |
| **Knowledge** (`knowledge/…-knowledge.md`) | The canon: the 7 or 8 sources that define the craft, each with a key finding and a grade | Only the specialists whose craft runs on sources | At the start of a task in that craft | The plugin, public | Nobody locally: an inbound issue and a release |
| **Lens** (`.dkj/dkj-specialists/lenses/specialist-<group>-<id>-lens.md`) | What the specialist does in **this one repo**: its agreements, context and routing | The subagent def or persona, as its complement | Together with the manual or persona | The consuming repo, in git | The technical writer, through a branch + PR |

## How they make one specialist

```
PLUGIN (portable)             REPO (local)
subagent def ─▶ manual ─┐
  or                    ├─▶ lens
persona ─▶ manual ──────┘   (this repo)

knowledge ─▶ references ─▶ the web
(canon)      (source store)
```

**Edge case.** Beside the repo lens a specialist can carry an optional **vault lens** for an Obsidian
vault (#4702): the same purpose and shape, only the place differs. Proposal #4709 would retire it again.

## The three differences that confuse most

1. **Subagent def vs. manual: the reader.** The subagent def is for the harness and abbreviates the
   manual. A craft rule changes in the manual; the subagent def changes only when the working method or
   the tools do. The exception: a rule that keeps the subagent from walking into a wall goes in both
   (the worked example is the system administrator and `settings.json`).
2. **Persona vs. manual: when it is needed, not how important it is.** The persona holds what applies
   before the assignment is known, the manual what applies once a particular situation has arrived.
   Neither outranks the other.
3. **Manual vs. lens: portable vs. local.** The manual is the same everywhere; the lens holds only for
   this repo. Knowledge stands apart: it is not *how* the specialist works but *what it stands on*.
   Beside it sit its **references**, kept outside git and grown by the specialist itself.

## Why the knowledge pages exist

- **The specialist starts from the field, not from whatever the web returns first.** Every specialist
  with a canon page carries the shared `knowledge-lookup` block, which fixes the order: the canon
  first, the references second, the web last (#4516, #4544).
- **It costs no always-on context.** A canon page is read at the start of a task in that craft, never on
  every session.
- **It is the fixed core; the references grow.** The canon is public and changes only through a
  release. The references are a per-repo source store that the specialist fills itself as it works.
- **Only specialists whose craft runs on sources have one.** Today: research, UX, the investigative
  journalist, the security engineer, the performance engineer and three life-hub specialists.
