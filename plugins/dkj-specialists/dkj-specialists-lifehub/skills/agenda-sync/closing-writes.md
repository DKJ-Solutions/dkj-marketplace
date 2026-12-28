# A scheduled lifehub run writes its closing step on its own, never with a delete

**One rule for every unattended lifehub routine** (`agenda-sync`, `inbox-sync`, `task-phases`,
`close-tasks`, `ai-radar`), written once here (#5409). **The closing step (the state, the log line, the
findings) is written with a plain file edit, never in one shell command together with a delete. A
temporary folder the run made stays where it is.**

## Why

A delete can need an approval that nobody is there to give. A consumer's settings may list a pattern
such as `Bash(rm -r *)` under `ask`, and in an unattended run that holds back the whole command. Every
write in the same command is lost with it. Measured in a consumer hub: `ai-radar` finished its check,
then wrote its state and log line and removed its temporary folder in one command. The command was held
back, so the routine's page stayed on "busy" with no log line, although the work was done. An earlier
write in the same run, without a delete, went through. That the `ask` rule caused the hold is inferred:
the held command ended in that pattern, but the tool result does not name the rule.

## What the run does

- **Each closing write is its own file edit**, made with the file tools rather than a shell command. In
  that way no other part of the run can hold it back.
- **No delete in an unattended run.** A temporary folder or file is left in place. It lives in the
  session's scratchpad or a temp directory, which the system clears, so leaving it costs nothing. Losing
  the state page costs the next run its starting point.
- **Where a shell command is needed anyway** (a script, a check), it does one thing and contains no
  `rm`, `Remove-Item` or other delete.

## Boundaries

- **This page is about the closing writes only.** The wake check is [`fresh-wake.md`](fresh-wake.md),
  and what a finding is, and where it is filed, is [`hub-findings.md`](hub-findings.md).
- **A run the owner starts by hand** can be asked for an approval, so a delete there is not lost. The
  rule still costs nothing there, and the skills follow it in both cases.
