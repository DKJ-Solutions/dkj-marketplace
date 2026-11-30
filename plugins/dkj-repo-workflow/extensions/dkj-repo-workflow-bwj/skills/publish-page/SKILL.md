---
name: publish-page
description: >-
  Publish a built HTML page -- the release notes, or the minor backlog -- to the ONE Cloudflare
  Worker both BWJ store repos share, where it is served at an unguessable path. Use it after a page
  has been built, when a colleague outside the development work has to read something that lives as
  markdown in a private repository. The worker holds no page content of its own: the pages sit in
  KV, one key per kind and token, which is what lets two repos deploy the same worker without
  either one erasing the other's page. It publishes an existing file and never builds one, and it
  verifies by reading the bytes back and by fetching the public URL, rather than by believing the upload.
disable-model-invocation: true
---

# publish-page — the shared reading copy for both BWJ stores

**One Cloudflare Worker, two store repos.** `smartwatchbanden` and `xoxowildhearts` publish through
the same deployment, and this is the step that puts a page there.

## Why it exists, and why dkj-repo-workflow's worker could not be it

`dkj-repo-workflow` already ships a worker: `build-release-notes-page.ps1 -Worker` writes the page into
`worker.js` **as a literal** and names `npx wrangler deploy`. That is right for one repo and cannot be
shared by two — `wrangler deploy` replaces the whole script, so whichever store deploys last erases
the other store's page. Silently: both runs report success, and the loss is found by whoever opens a
link that used to work.

**So the shared worker carries no content at all.** The pages live in Cloudflare KV, one key per
`<kind>:<token>`, and the worker's whole job is to look one up. A redeploy from either store
re-uploads byte-identical code and cannot disturb what the other store published. That is what makes
"the same worker" a true statement rather than a race, and it is the property the suite in the source
repo (`scripts/tests/bwj-page-publish.tests.ps1`) exists to keep.

## What the skill does

Run the shared script from the **root of the store repo**:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/publish-page.ps1" -Kind notes
```

It reads the built page out of the page directory, checks it against Cloudflare's KV value ceiling,
uploads it under this repo's own path token, **reads the value back and compares SHA-256**, **fetches
the public URL and compares again**, and prints the link. For `-Kind notes` it then prints a `Close-out:` line carrying that link, and **the cut's
receipt carries it**: it is the page that goes to management, so nobody has to look the URL up
afterwards ([#2913](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2913)).

**At the close of a cut it is the main link, given first** -- before the local Admin page and before
the GitHub release URL ([#4347](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4347)). The
audience notes are what the owner wants to read, far more than the GitHub release; measured at
smartwatchbanden v3.1.0 (November 16, 2026), sessions kept closing with the other two. **Share it only
from a publish that verified**: the `Close-out:` line prints only after the public URL has been fetched
and compared, so it is the proof that the new version is the one being served. A run that stopped
before that line has nothing to share yet.

**It does not build the page.** Building stays somebody else's step:

| kind | what it carries | who builds it |
|---|---|---|
| `notes` | the release notes for a reader outside the development work | `dkj-repo-workflow`'s `build-release-notes-page.ps1`, run **without** `-Worker` — it leaves `release-notes.html` in the page directory |
| `backlog` | the minor backlog — the open issues carrying the reach label, shown with their mirrored Asana tasks' colleague-facing text | [`build-backlog-page`](../build-backlog-page/SKILL.md) (issue #1979) — it leaves `minor-backlog.html` in the page directory |

**The notes are a set of pages, not one**
([#3500](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3500)). The builder writes an
index of cards and, in the `release-notes/` folder beside it, one page per release, and every card
links to its release's own page. So `-Kind notes` uploads the whole set: each release page under
`notes:<token>/v<x.y.z>` and the index **last** under `notes:<token>`, each read back and compared.
**Every key is uploaded before any is read back**
([#4622](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4622)), and the read-back waits out
KV's propagation: an overwrite read back at once can still answer the key's previous bytes, so a key
that does not match yet is read again every 10 s for up to 90 s. Only then is the run refused, and the
refusal names every key that was not uploaded or not proven, so none is left behind unnamed. A re-run
repeats only those, because the verified ones are skipped.
The builder's links carry Admin's address (`/release-notes/v<x.y.z>`), and the publish moves them
onto the worker's route (`/notes/<token>/v<x.y.z>`) in its own copy. The page is not rebuilt for the
worker, because Admin serves the same folder. **Before anything is uploaded, every site-absolute link
in the set has to be one the worker will serve**, and a link that is not stops the run. That is the
measured failure: an index whose every card led to a 404. Two costs to know about. Through a wrangler
login every page is two `npx` calls, so a long history takes minutes where the API token takes seconds.
A release taken out of the history keeps its old key, reachable only by whoever holds that exact link.

**A note that still carries the cut's `<!-- DRAFT. ... -->` comment stops a notes publish** (#4620),
`-DryRun` included, and the refusal names every such note. The builder renders the draft all the same,
because Admin is where it is reviewed. Publishing is the one step that makes it public, so the guard
sits there. Finish the note, delete the comment, commit it as `release: vX.Y.Z release notes`, rebuild
and publish again. Measured at a store's v3.3.0, where the unedited draft went out on the public page.

**A worker deployed before #3500 serves the index and 404s every release page.** Redeploy it once
(`-EmitWorker`, then `wrangler deploy`, as in the setup below) before the first publish of a set.

Adding a third kind means adding it in **both** `scripts/lib/page-publish-rules.ps1` and
`worker/bwj-pages-worker.js` (and, for a set of pages, in both `Paged` and the worker's `PAGED`), then
redeploying. A kind known to only one of the two publishes
successfully to a key nothing ever serves — a green run and a 404 somebody else finds. Nothing but
the suite holds those two files together, which is why it asserts they agree.

## The one-time setup

**1. Answer the seam** in the store's own `scripts/repo-config.ps1`:

```powershell
function Get-BwjPagesConfig {
    return @{
        Worker      = 'bwj-pages'
        AccountId   = '<32 hex>'
        NamespaceId = '<32 hex>'
        BaseUrl     = 'https://bwj-pages.<your subdomain>.workers.dev'
    }
}
```

**All four are the SAME in both store repos, and that identity is what "one worker" means.** They
are a seam rather than literals in the plugin for a reason that is not configurability: this plugin
ships from a **public** repository, and an account id, a namespace id and a workers.dev origin
written here would be published to everyone who can read the marketplace. A store repo is private,
so answered there they are not. That is the opposite of `Get-StorefrontMarkets` one folder over,
where the seam exists because the two stores genuinely differ.

**2. Create the KV namespace and deploy the worker, once, from either repo:**

```powershell
npx wrangler kv namespace create BWJ_PAGES     # the id goes into the seam above
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/publish-page.ps1" -EmitWorker
cd <note root>/../page
npx wrangler deploy
```

On Windows `publish-page.ps1` prints `npx.cmd` instead of `npx`, and every `npx` above reads that way
there: in PowerShell `npx` resolves to node's `npx.ps1`, which the default execution policy refuses to
load (#2651).

`-EmitWorker` copies the worker out of the plugin unchanged and writes a `wrangler.toml` **only when
one is absent** — after that the file is yours and is never overwritten, the same doctrine
`build-release-notes-page.ps1` states for its own. A name or a namespace id that has drifted from the
seam is **reported**, never corrected: which of the two is wrong is not the script's to decide, and
deploying the wrong name puts a *second* worker up, which is the one thing this design exists to
avoid.

**3. Mint a path token per kind:**

```powershell
... /publish-page.ps1 -Kind notes   -InitToken
... /publish-page.ps1 -Kind backlog -InitToken
```

## The path token is an input, never invented

The script **does not make one up** when the file is missing, and that refusal is the whole design:

> A token invented on the fly does not mean *"a new path"*. It means **every link you have already
> sent now 404s** — while the publish reports success.

`-InitToken` is the separate, explicit way to create the **first** one, and it refuses to replace an
existing token. A missing token is an error naming three ways back, in the order worth trying:
restore the 32 hex characters from the URL you have; read them off the namespace's key list in the
Cloudflare dashboard, which holds `<kind>:<token>` for every page ever published; and only once both
are exhausted, `-InitToken` for a fresh path.

### When a link has leaked: `-RetireToken`

**A fresh token alone does not close a leak**
([#3506](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3506)). The next publish goes to a
new URL, and every key under the old token keeps serving the old content to whoever holds the old
link: `notes:<oldtoken>`, and every `notes:<oldtoken>/v<x.y.z>` under it. Retiring the token means
deleting those keys:

```powershell
... /publish-page.ps1 -Kind notes -RetireToken -DryRun   # lists the keys, deletes nothing
... /publish-page.ps1 -Kind notes -RetireToken           # deletes them, then the token file
... /publish-page.ps1 -Kind notes -InitToken             # the next token; publish, commit it, send the new link
```

It lists every key under `<kind>:<token>` through whichever route a publish would take (the API token
or a wrangler login), deletes the index first and then the release pages, and **lists again as the
proof**. The token file goes only once nothing lists any more. KV listings lag like KV reads do, so a
key that still shows fails the run and keeps the file; run it again, which is safe to repeat. A token
already replaced on file is retired with `-Token <32 hex>`, the last part of the leaked link, and the
file is then left alone. Only keys this script could have written for that token are deleted. The
wrangler route's `kv key list` and `kv key delete` are exercised against a shim in the suite, not yet
against a live namespace.

**And here the token is also what separates the two stores.** Both repos answer the same four seam
values, so the token is the only thing that makes one store's URL not the other's — which is why
there is one per kind per repo, and why two stores can share a namespace without being able to reach
each other's pages by accident.

**Commit the token files.** A store repo is private, and a tracked token is what survives a lost
machine; without one, nothing anywhere remembers the URL. That is the opposite of the answer
`dkj-repo-workflow` gives its own token in a public repo, and it is the same rule read in a different
repository: the token is the lock, so it goes wherever only your people can read it.

**Which means `.gitignore` needs the exception written out, and the obvious spelling of it does not
work.** `release-notes-page` tells every consumer to ignore this whole directory — correctly, since
everything else in it is a derivative that dirties the tree on each release — so the tokens are
caught by that blanket rule unless you say otherwise:

```gitignore
releases/page/*
!releases/page/page-token-*.txt
```

**`releases/page/` followed by a negation does not work**, because git does not descend into an
excluded *directory* and never sees the file the exception names. It fails silently, which is the
worst shape this can take: the commit reports success, nothing is tracked, and the miss surfaces on
the machine that no longer has the file.

## The path is the only lock

The worker serves at `/<kind>/<32 hex>`. **There is no login: anyone with the link can read.** The
page carries `noindex` in the response header and in its own meta tag, because a link nobody can
guess is worth nothing once a crawler has published it.

Read that against what you are publishing. `dkj-repo-workflow` can point at its own notes being public in a
public repository, so there the path guards the route and not the content. **A BWJ store repo is
private, so here the path is guarding content that is not public anywhere else.** Publish only what
is safe in the hands of whoever receives the link.

Every miss answers the same 404 — a wrong kind, a wrong token, an unknown path, a key never written
— so nothing about the response says which stores publish, which kinds exist or which tokens are
live.

## The API token, and where it may not live

Read from the environment and from nowhere else:

```powershell
$env:CLOUDFLARE_API_TOKEN = '<a token with Workers KV Storage: Edit on this account>'
```

**There is deliberately no seam function for it.** A seam answer is committed by construction, and a
committed write token to a Cloudflare account is a different class of thing from an id that only
identifies one. It needs `Workers KV Storage: Edit` and nothing more — not Workers Scripts, which is
the deploy's permission and belongs to the person running `wrangler`, not to a publish.

**Without the token, a wrangler login is the second route**
([#2569](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2569)). When
`CLOUDFLARE_API_TOKEN` is absent, the script asks `npx wrangler whoami`. If that output names the
account `Get-BwjPagesConfig` names, the upload and the read-back go through `wrangler kv key put/get
--remote`, and the SHA-256 proof below is the same. The exit code alone does not decide: whoami exits
0 whether or not anybody is logged in. A login to a different account is refused, and the refusal
names both routes. The login lives in your own wrangler config, so it is neither a seam answer nor a
repo file.

## How you know it worked

The script **reads the value back out of KV and compares SHA-256** against the file it uploaded, and
fails naming both hashes when they differ. That is the automatable half of the lesson
`build-release-notes-page.ps1` states one layer up — *verify the bytes the URL serves, never the
deploy command's output* — and it settles the question the upload's `"success": true` cannot.

**Then it checks what the URL serves** ([#4323](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4323)),
because KV holding the right bytes is not the link serving them: an edge that held the previous page can go
on serving it for up to a minute. Unless `-NoVerifyServed`, every page of the set (the skipped ones too)
is fetched from its **public** address, `<route>` for the index and `<route>/v<x.y.z>` for a release page,
with a `?v=<random>` cache-buster the worker ignores and no auth header, and the bytes are compared
with the ones uploaded (the link-rewritten, BOM-less copy, not the raw build). A page that differs,
errors or 404s is fetched again every 10 s for up to a minute; the run exits 0 only when every URL serves
exactly what was published, and otherwise fails naming each page and its last state (HTTP status or
hash mismatch). KV then already holds the right bytes, so the cause is edge propagation or a worker or
route problem: **do not send the link yet**, and run the publish again (unchanged pages are skipped by the
record, so it repeats the check only).

- **A green run means the link can be sent.** Only `-NoVerifyServed` leaves the URL unchecked, and the
  script then says so and tells you to fetch it before sending the link.

**A page this machine already verified is not uploaded again**
([#4160](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4160)). After each read-back the script
records the page's SHA-256 under a digest of its key, in the user's LocalApplicationData and never in the
repo, because a key carries the path token. A later publish skips every page whose bytes match that
record under the same key, so a release day uploads the new release page and the index rather than every
page again. Measured on a store's v3.1.0: 55 release pages plus the index, two `npx` processes each,
ran for more than five minutes. Another machine, a lost record or a new token simply uploads everything
once. Pass `-All` when a key was changed or deleted in KV from somewhere else.

## Parameters

| parameter | what it does |
|---|---|
| `-Kind <notes\|backlog>` | which page. Defaults to `notes` |
| `-Html <path>` | the file to publish, instead of the kind's own default in the page directory; for `notes`, the release pages are read from the folder of the same name beside it |
| `-LinkBase <path>` | for `notes`: the address the build's links carry, which the publish maps onto the worker's route. Defaults to `/release-notes`, the builder's own default |
| `-InitToken` | create this kind's path token when there is none; refuses to replace one |
| `-RetireToken` | delete every KV key under this kind's token, verify by listing again, then remove the token file; with `-DryRun`, list only |
| `-Token <32 hex>` | with `-RetireToken`: retire this token instead of the one on file, and leave the file alone |
| `-EmitWorker` | write `worker.js` and (only when absent) `wrangler.toml` for the one-time deploy |
| `-ShowUrl` | print this kind's link and stop |
| `-CheckAuth` | print the link, then prove a route to KV (the token or the login below) and stop; `prepare-release` runs it days ahead (#4155), and `cut-release` runs it as a refusing gate before its own gates (#4612) |
| `-DryRun` | resolve the seam, read the page, name the key and the URL — upload nothing |
| `-NoVerifyServed` | skip the served-bytes check, which otherwise runs by default after the upload (#4323) |
| `-All` | upload every page, whatever this machine's record of the last verified publish says |
| `-RootOverride <path>` | the repo root, when the run does not start inside the checkout |

## Requirements in the store repo

- `scripts/repo-config.ps1` answering `Get-BwjPagesConfig`. **Required** — every other value here has
  a fallback and this one cannot: a default account id does not exist, and a default worker name
  would point a publish at somebody else's deployment, which is the one class of wrong value that is
  only discovered by the person who receives the link.
- `Get-ReleaseNoteRoot` (`dkj-repo-workflow`'s own seam) decides where the page directory sits:
  `<note root>/../page`, the same directory the release-notes builder already writes into. Derived
  rather than configured, because a second seam would be the same decision written twice.
- `node`/`npx` for the namespace creation and the deploy, and for a publish that goes through a
  wrangler login.
- For a publish, `CLOUDFLARE_API_TOKEN` in the environment **or** a wrangler login to the seam's
  account. `-ShowUrl`, `-DryRun`, `-InitToken` and `-EmitWorker` need neither.

## Important

- **It is not model-invocable**, deliberately, like `dkj-repo-workflow`'s `release-notes-page` beside it.
  Publishing is outward-facing: the content leaves the private repository and lands behind a link
  anyone holding it can read, so the line is typed by a person. The flag decides who types it, not
  whether it may run.
- **This script is maintained in the source repo**; do not modify it locally in a store. A change
  lands there first and then travels to both stores via a release, which is the whole point of it
  living in this plugin rather than being written twice.
