# plugins/dkj-subagents/ -- deprecated stubs

The specialist team family was renamed from `dkj-subagents` to `dkj-specialists` in 8.0.0
([#4618](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4618)); the teams now live in
[`plugins/dkj-specialists/`](../dkj-specialists/).

Each folder here is a **deprecated stub** under an old plugin name. It carries no specialists, only a
SessionStart notice naming the migration command, so a consumer that updates before it migrates sees the
rename instead of silently losing its team. The core team's stub also keeps the one file every consumer
imports by absolute path, `dkj-subagents-alpha/personas/specialist-01-01-persona.md`, as a notice, because
a dead `@`-import fails silently. Step 5 of #4618 removes this folder once no consumer carries the old names.