---
description: Script encoding — a .ps1 is ASCII (emit a non-ASCII character as a code point), and native-command output that is data is not decoded with the console code page
paths:
  - "**/*.ps1"
---

# Script encoding — emitting and reading

Which layers of the repo are English, and the exceptions, is in [`language-layers.md`](language-layers.md).
**This file is the encoding half of the script layer**, split out under
[#4686](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4686) and path-scoped to `**/*.ps1`, so it
loads when you touch a script and not when you touch a changelog or a workflow. Two rules, mirror images of
each other: what a script **emits**, and what a script **reads**.

## Emitting: the script layer is ASCII, and a character the script must EMIT is written as a code point

Measured August 19, 2026, on the branch that gave the changelog entry's heading a middle dot: typed literally into
`scripts/lib/entry-scaffold-lib.ps1`, that one character came out of every generated template as `Â·`.
Windows PowerShell 5.1 reads a `.ps1` with no BOM as the **system ANSI code page**, so the two UTF-8 bytes
of U+00B7 are decoded as two CP1252 characters — and nothing errors, because a mis-decoded string is still
a string. The repair is `[char]0x00B7`, not a BOM: the two shared libs are held byte-identical to their
plugin mirrors, so an encoding change would have to land in both, and the escape keeps the file free of the
question entirely. **The mojibake gate does not cover this** — `Get-MojibakePaths` walks `*.md`, so the
damage is only caught one layer downstream, in the generated document, after it has been copied into
somebody's entry.

**Since August 23, 2026 the rule has its own gate**: check 27 (`[script-ascii]`) in
[`check-plugin-integrity.ps1`](../../scripts/lint/check-plugin-integrity.ps1) holds every `.ps1` in the
tree to it, upstream of the generated document, and names the code point and the `[char]0x..` form in the
finding. A BOM is deliberately **not** a finding there: on a `.ps1` a BOM is the fix rather than the
defect, and check 26 owns the documents where one breaks something.

The two non-ASCII spots this section used to name as deliberately unrepaired — the en/em dashes inside the
regexes in `scripts/lib/pr-issues-lib.ps1` — were repaired in the same movement, because a gate born
needing an exemption list is the shape this repo has scar tissue from. That is **not** the no-pre-emptive-fixes rule
being overruled: it says a risk that has not bitten is written down rather than built against, and this
one had bitten, in the middot above. What it forbade was sweeping those two lines along with an
*unrelated* change, and the change that enforces the rule they break is the related one. The class is
closed at both ends: the dash class is now composed from `[char]` code points, and
[`pr-issues.tests.ps1`](../../scripts/tests/pr-issues.tests.ps1) exercises both dashes, which nothing had
done — until then only the ASCII hyphen was asserted, so a composition producing the wrong two characters
would have passed every existing assert.

**The gate holds the source to ASCII; it cannot vouch for the composition.** A repair tool that mangles
an escape can still hand back pure ASCII, so check 27 passes the wrong answer along with the right one.
Measured August 23, 2026: a GNU `sed` substitution meant to write those same two dash escapes hit `sed`'s
own `\u` ("uppercase the next character") reading of the replacement and wrote the literal `[-20132014,]`
instead — ASCII, and wrong. The mechanism is in
[the system-administration manual's trap section](../../plugins/dkj-specialists/dkj-specialists-developers/manuals/specialist-05-15-manual.md#fourteen-powershell-traps-that-produce-well-formed-wrong-output);
the consequence here is the same as above — compose the escape with
`'-' + [char]0x2013 + [char]0x2014` rather than a non-PowerShell substitution, and where such a tool must
write one anyway, read the written line back by code point before trusting it.

**The model's own `Edit`/`Write` is such a tool too** (October 1, 2026,
[#2671](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2671)): a typed `<` reached disk
as a decoded `<`, still ASCII, so write it as `('\' + 'u003c')` and read the line back.

## Reading a native command's data output

**The mirror-image rule for READING: a native command's output that is DATA is not decoded with the
console code page.** Measured August 21, 2026 (inbound
[#821](https://github.com/DaveKJohn/claude-code-specialists/issues/821)). The section above is about a
character a script must *emit*; this one is about a byte a script must *understand*. Windows PowerShell
5.1 decodes a native child's stdout with `[Console]::OutputEncoding`, i.e. with whatever console code
page the run inherited — cp850 here, cp1252 elsewhere, cp65001 in a UTF-8 terminal. For a progress line
that is a display problem. For a **path**, an id, or anything the script then compares, it is a wrong
**answer**: `sync-main.ps1` asked git for paths with `core.quotePath=false` (raw UTF-8 bytes on the
wire), so a theme file with an accent in its name decoded to two wrong characters, matched nothing on the
other side, and reached the exact "foreign, taken, trunk overwritten" failure that flag had been added to
prevent. The repair is to **hold the wire to ASCII and decode it yourself** — `core.quotePath=true` plus
`Convert-GitQuotedPath` — because every candidate code page agrees below 0x80. Forcing the flag rather
than relying on git's default is part of it: a repo may set `core.quotepath` in its own config.

**That repair does NOT reach every git path read, and assuming it did is what made this class look
empty when it was not** (#2115, September 18, 2026). `core.quotePath` governs the path *output of the
porcelain that consults it*, and **`rev-parse` is not such a porcelain**. Measured in a repo at
`…/café-repo`, both calls under the forced flag: `ls-files` returns `"café.md"` ASCII-quoted, and
`rev-parse --show-toplevel` returns the raw UTF-8 bytes. So the *repo-root* read — which is the first
statement of most scripts here — was never repairable this way, and a sweep written as *"neither forces
`core.quotePath=true` nor passes `-Utf8`"* silently exonerated about twenty call sites: #2110's sweep
concluded *"every other reader is already correct"* while they were all reading it. **The repair for
this half is to change the QUESTION, not the decode**: ask
`git rev-parse --is-inside-work-tree --show-cdup` and join the `../` run onto a base PowerShell already
holds. `--show-cdup` names no file at all, so there is nothing in it for a code page to corrupt, and it
needs no lib — which matters, because a script resolving its root has not loaded one yet. The second
flag is not optional: `--show-cdup` alone exits 0 inside `.git`, where `--show-toplevel` exits 128, so
a straight swap resolves the `.git` directory as the root. It is one definition, in
[`scripts/lib/repo-root-lib.ps1`](../../scripts/lib/repo-root-lib.ps1), and a repo-wide guard in
`shared-scripts.tests.ps1` refuses a new executable `--show-toplevel` anywhere in the tree.

**The general lesson is about the sweep rather than the flag:** a predicate that names a repair assumes
the repair applies, so it reads as *"these sites are fine"* where it means *"these sites do not use a
mechanism that could not have helped them"*. Check that the prescription reaches the call before
counting a call site as clean.

**Two things to know before touching this class again.** Never repair it by setting
`[Console]::OutputEncoding`: that setter is `SetConsoleOutputCP`, console-**wide**, and the test gate
runs every suite on one shared console — which is precisely how this bug stayed invisible, a sibling
suite holding UTF-8 turning the failing assert green under the gate while it was red on its own. And a
suite that is green under the gate and red standalone is reporting a **real** defect until proven
otherwise; the gate is the run with the shared state in it.

**The converse is a different rule, and it is the commoner event**: a suite **red under the gate
and green standalone** is evidence about the *run* before it is evidence about the tree, and the
response is to re-run it alone. Stated here only so this section is not read as the whole rule —
it is argued, with its measurements, in `Invoke-TestSuiteGate`'s docstring in
[`scripts/lib/native-capture-lib.ps1`](../../scripts/lib/native-capture-lib.ps1) (#1033, plus
#1723 on telling a crash from a verdict). #2068 was filed on the one-directional reading of this
page.
