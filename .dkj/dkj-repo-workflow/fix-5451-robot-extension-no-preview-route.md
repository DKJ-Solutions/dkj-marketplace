## fix/5451-robot-extension-no-preview-route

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

Route (a) from the owner's decision on #5451: the robot ships a visible result it cannot preview (an
app or checkout extension) the way it ships a change nobody sees, with the go-live block naming the
release-day app deploy. That route could not run as written: `golive-block -Post` refuses a planned
block without `-Link` (#5084), and the robot may never `-Force`. So the block needs a form for it too.

### CREATE

- [x] `golive-block-rules.ps1`: `-NoPreview` on `Format-GoLiveBlock` and `Get-GoLiveBlockAsk`, its three sentences in nl and en, and its refusals
- [x] `build-golive-block.ps1`: `-NoPreview`, exempt from the #5084 refusal, its own refusals and `[where]` warning
- [x] `bwj-asana-sweep.md`: steps 4, 5c and 5e take the no-preview route
- [x] `golive-block` SKILL.md and `WORKFLOW-portable.md`: the new form

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: renderer asserts (nl, en, marker, refusals) and driver asserts (print without the link warning, `-Link` refused); 1387 passed
- [x] Reviews (Victor, Edith, Sebastian) on the diff: no bugs; applied the hint text, the #5084 pin, a `[where]` refusal on `-Post`, the extensions-only scope in 5c, and copy fixes. The nl/en key-parity test gap is filed as #5457

### DEPLOY: fix/5451-robot-extension-no-preview-route

The robot's round in a store repo no longer parks a finished app or checkout extension change for the
owner. A change like that has no theme preview, so `push-preview` had nothing to push, and the round
handed it to the owner to review locally. It now ships it the way it ships a change nobody sees, and the
go-live block takes a new form, `build-golive-block.ps1 -NoPreview`. That form says there is no preview,
names the release-day app deploy as the moment customers see it, carries any step that turns it on, and
asks for the look after the release. Before this, `-Post` refused a block with no link (#5084).

**Score:** 3

#### What makes this deploy extra special

A store that runs the robot gets its app and checkout extension requests built and shipped while the
owner is away. Before, every such round ended with the owner reviewing it on a laptop. The requester's
look now comes after the release, which is where the store's own facts already put it.

**Score:** 3

#### Pull Request

The robot ships an app or checkout extension change it cannot preview, instead of parking it for the owner

