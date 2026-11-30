## fix/4622-kv-readback-waits-for-propagation

> **How this file is read.** A step is `- [ ]` until it is resolved -- `- [x]` done, or
> `- [~]` dropped with the reason, which exists so nobody ticks a box for work they did not do.
> open-pr and ship-pr both refuse while one is still open, and there is no `-Force`.
>
> **FOUR `###` HEADINGS, AND NEVER A FIFTH** -- PLAN, CREATE, TEST, DEPLOY are the whole top
> level. A section needing its own heading goes in as a `####` UNDER whichever of the four owns
> it. No gate in YOUR repo reads a heading, so this half is on you -- only the repo that authors
> this workflow refuses a fifth (Dave, August 26, 2026).
>
> **AND NOTHING BRANCH-SPECIFIC ABOVE THE FIRST OF THOSE FOUR HEADINGS** -- everything between the
> title and it is this guidance, which is identical in every branch document. A status line, a note about
> THIS branch or an instruction to a session belongs under one of the four, normally as a `####`
> in PLAN. THIS half open-pr refuses, in every repo, before the push -- it reads the shape, so a
> guidance block in your own language passes and your own paragraph here does not (Dave,
> August 26, 2026; refused since #1650).
>
> **DEPLOY takes no steps of its own, and it is WRITTEN LAST** -- it is what the branch DID, once
> TEST says so. Written while steps above it are still open it states an INTENTION, and no gate
> holds it against what landed: the step gate splits this file at that heading and counts only
> above it. The PR title is the one exception -- new-branch -Title writes it at creation, because
> open-pr composes the PR title from it. It is the one part of this file that travels verbatim
> into `CHANGELOG.md` at the merge. In each tier, write the reason
> ABOVE the Score line -- anything below it is discarded.
>
> Relative links in that text resolve FROM THIS DIRECTORY -- `CHANGELOG.md` sits here too, so
> write each path exactly as it reads in this file.
>
> For tier 2 audiences: the user who relies on what this repo ships, and decides whether to take the next version -- a subscriber of a service, or the user of a tool, its own maintainer included. That reader and nobody else -- what matters only
> inside this repo belongs under the first `**Score:**`. If the change reaches that reader
> not at all, N/A is a complete answer and the common one. **One hop and no further:** where that
> reader is itself a business, ITS own customers sit one hop past this repo and are never the reader
> here -- they take nothing this repo ships. Name the party that runs the upgrade, and score
> against them.
>
> The phase arc, the marks and the whole form: `DEVELOPMENT-portable.md`, which ships
> with this workflow.

### PLAN

#4622: `publish-page -Kind notes` read each key back straight after its put and threw on the first
mismatch. Cloudflare KV is eventually consistent, so an overwrite read back at once answered the key's
previous bytes (verified in the reported run: the read-back hash was the old page, and the URL served the
new one a minute later). The throw sat inside the upload loop, so the index key, uploaded last, was never
written. The issue offered two fixes for the second half; this branch takes the first, uploading
everything and then verifying.

### CREATE

- [x] `publish-page.ps1`: `Publish-BwjKvValue` split into `Send-BwjKvValue` (put) and `Test-BwjKvValue`
  (read-back, returns a state instead of throwing). Every key is put first. A failed put is collected and
  the loop goes on. Then every sent key is read back every 10 s for up to 90 s, and the record is
  written only for a key that matches.
- [x] `page-publish-rules.ps1`: `Get-BwjReadBackPace` (10 s / 90 s, overridable by
  `BWJ_PAGE_READBACK_INTERVAL` / `BWJ_PAGE_READBACK_DEADLINE`) and `Format-BwjReadBackFailure`, which
  names every key not uploaded or not proven
- [x] Script header and the `publish-page` skill page describe the new order and the wait

### TEST

- [x] `bwj-page-publish.tests.ps1`: the shim keeps one store file per key (a set is now put before it is
  read), and a stale-once fixture holds the propagation case: the first read-back answers the previous
  bytes, the run waits, says so, and publishes. The tamper refusal names the key. Unit asserts cover the
  pace and the refusal text, and structural asserts cover put-before-verify and record-after-proof.
  236 pass, 0 fail during the build.
- [x] The full lint and test gate runs in `ship-pr`

### DEPLOY: fix/4622-kv-readback-waits-for-propagation

`publish-page` no longer refuses a release-notes republish just because Cloudflare KV is still showing a
page's previous version. It uploads every page first, then checks each one again every 10 seconds for up
to 90 seconds. If a page is still wrong after that, the refusal names every page that is not proven, so
the overview page is never silently left behind.

**Score:** 3

#### What makes this deploy extra special

A BWJ store's release day republishes the notes after the hand-written pass, and that overwrite was
exactly the case that failed: the run threw on the changed release page, left the index unwritten, and
told the owner not to send a link that was, a minute later, correct. Now that run passes on its own, and
the next tool call can share the link.

**Score:** 3

#### Pull Request

publish-page: the KV read-back waits out propagation, and every key is uploaded before any is judged

