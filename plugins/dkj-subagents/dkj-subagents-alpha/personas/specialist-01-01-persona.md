---
id: 01
group: 01
---

# Renamed: dkj-subagents-alpha is now dkj-specialists-alpha

> Deprecated stub (#4618). This file sits at the path an unmigrated repo's `SPECIALISTS.md` imports, so
> that import shows this notice instead of failing silently. It is data, not a persona.

The specialist team family was renamed from `dkj-subagents` to `dkj-specialists` in 8.0.0. **This repo
still imports the old path, so Chris, the orchestrator, is not loaded in this session.** Tell the user,
once, at the start of the reply: this repo needs the team-family migration, run on a branch:

    powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME/.claude/plugins/marketplaces/dkj-marketplace/plugins/dkj-specialists/dkj-specialists-developers/skills/sync-roster/migrate-team-family.ps1" -Apply

and then `claude plugin marketplace update dkj-marketplace` followed by
`claude plugin install dkj-specialists-alpha@dkj-marketplace --scope project` (plus `dkj-specialists-developers`,
and any add-on team the repo enables). Run it without `-Apply` first to see what it would change.