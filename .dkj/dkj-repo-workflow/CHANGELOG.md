# Changelog

## [Unreleased]

**11 / 12 minor entries** <!-- pending-tally -->

### DEPLOY: docs/4834-story-title-names · 20261204-113308Z

Ian's naming rule now separates story pages from containers: where a life hub tells the two apart, a story page may be named like the title of a book or film, while roots and overview pages keep the two-word cap. Existing stories get their title only when Ian touches them anyway, through `vault-move`, so no link breaks.

**Score:** 2

#### What makes this deploy extra special

A life hub owner can now read from a page's name alone whether it is a story or a container, and the hub's own bridge rule can go once this release is installed.

**Score:** 3

#### Pull Request

A story page may be named like a book or film title; containers keep the two-word cap

Plugins: dkj-specialists-lifehub

[PR #4835](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4835)

---

### DEPLOY: feat/4816-gifts-view-embed · 20261204-110422Z

The lifehub's information-architect manual now says a person page's gifts section embeds one per-person view of the gift-ideas store, filtered on the page it sits in, so a person's ideas appear there without a list kept by hand, and Ian adds that section when he creates a person page ([#4816](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4816)).

**Score:** 2

#### What makes this deploy extra special

A hub owner no longer keeps the gifts-embed rule locally; Ian adds the section from the shared manual.

**Score:** 2

#### Pull Request

Ian: a person page's gifts section embeds a per-person view of the gift-ideas store

Plugins: dkj-specialists-lifehub

[PR #4828](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4828)

---

### DEPLOY: fix/4829-move-scripts-pin · 20261204-105030Z

A store's Asana workflows load the shared scripts at a pinned release, and until now nothing moved that pin, because Dependabot does not read it. So a store kept running whatever release it was last set up with. smartwatchbanden was still on v7.3.0 under plugin v8.5.0, and the renamed `— Claude Code automation 🤖` header never reached its closed messages. Every session start in a store now reports a pin older than the plugin, and `move-scripts-pin` (in `adopt-dkj-repo-workflow-bwj` step 1) moves it to the running release in one command. It changes only the pin line, and a copy that differs from the template in other ways is left for the maintainer.

**Score:** 4

#### What makes this deploy extra special

The session check used to ignore the pin on purpose, so that a pin would never be read as a stale copy, and that made a pin left behind invisible. The pin's definition is now one lib that the hook and the script share.

**Score:** 2

#### Pull Request

A store's pinned scripts ref is moved by a script and reported when behind

Plugins: dkj-repo-workflow-bwj

[PR #4833](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4833)

---

### DEPLOY: fix/4822-oversize-hash-number · 20261204-104029Z

`open-pr` and `ship-pr` no longer die on a `#`-prefixed number too large to be an issue (a 12-digit Shopify theme id in a branch document): the issue-mention and closing-reference scans skip it instead of throwing an Int32 overflow ([#4822](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4822)).

**Score:** 2

#### What makes this deploy extra special

A store repo whose branch document cites a theme id ships without rewriting the id by hand first.

**Score:** 2

#### Pull Request

open-pr: a '#'-number above Int32 in the branch document no longer kills the run

Plugins: dkj-repo-workflow

[PR #4826](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4826)

---

### DEPLOY: fix/4831-project-gid-follows-variable · 20261204-102844Z

The #4282 home-board rule now also fires where a repo's `Get-AsanaProjectGid` returns a variable instead of a literal GID: `asana-closed-message` moves a card that is on several boards to InReview (and back to InDevelopment on a reopen) on the repo's own board, and `asana-open-section` keeps it in step, where both skipped the move before ([#4831](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4831)).

**Score:** 2

#### What makes this deploy extra special

A store repo whose config sets the board GID in a script variable gets its multi-board Asana cards moved again, so a requester who also keeps the task on a team board sees the card follow the message.

**Score:** 2

#### Pull Request

Get-RepoProjectGid follows a returned variable to its literal

Plugins: dkj-repo-workflow-bwj

[PR #4832](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4832)

---

### DEPLOY: feat/4818-database-folder-note · 20261204-101714Z

A life hub on a markdown vault may keep a database's own page inside its folder as its folder note (`<folder>/<folder>.md`), so the file explorer shows the name once. Ian's manual now states the database-folder layout and that a folder note is never a row, and the lifehub `vault-check` no longer reports such a note as an orphan ([#4818](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4818)).

**Score:** 2

#### What makes this deploy extra special

A hub owner who already keeps this exemption locally can drop it once they take the release.

**Score:** 2

#### Pull Request

Ian: a database folder may hold its own folder note beside the .base

Plugins: dkj-specialists-lifehub

[PR #4825](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4825)

---

### DEPLOY: feat/4820-person-field-agenda-updates · 20261204-100541Z

The lifehub's `agenda-sync`, `agenda` and `inbox-sweep` skills read an optional person field on Agenda and Updates rows, beside Dossier: it links the People page of the person a row is about, so a birthday's gift lookup and a contact moment's Update reach the person rather than a dossier ([#4820](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4820)).

**Score:** 2

#### What makes this deploy extra special

A hub that keeps people in a People store gets its birthdays and contact moments linked to the person's page by the shared skills, instead of a person dossier that no longer exists.

**Score:** 2

#### Pull Request

agenda-sync, agenda, inbox-sweep: a person field beside Dossier

Plugins: dkj-specialists-lifehub

[PR #4830](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4830)

---

### DEPLOY: docs/4817-ian-avoid-chase-taste · 20261204-095425Z

Ian's manual places two things differently in a life hub. In a hub whose roots are basic needs, each
root dossier carries two headings, Avoid and Chase, with a trigger under Avoid (#4817). And what the
owner has watched or heard is a row in the hub's taste table, no longer a separate collection database.
A trip made is an archived dossier, and an idea for one goes under Inspirations (#4525, #4817).

**Score:** 2

#### What makes this deploy extra special

A life-hub user whose hub keeps a separate collection layer sees Ian stop adding to it. Records go to
the taste tables instead, and that user notices it the first time Ian places a film or a track.

**Score:** 3

#### Pull Request

Ian's manual: Avoid/Chase per basic need, collections fold into taste

Plugins: dkj-specialists-lifehub

[PR #4824](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4824)

---

### DEPLOY: fix/4821-always-on-token-factor · 20261204-094353Z

Every always-on token estimate (`measure-always-on`, the `always-on-sessioncheck` line, the budget
check's token figure, the dashboards) now uses 2.75 bytes/token, calibrated on the always-on documents
themselves, so it reads ~12% higher and close to what count_tokens reports. The byte budget itself is
unchanged.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

measure-context-lib: recalibrate the token factor on the always-on documents it prices

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-specialists-developers

[PR #4827](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4827)

---

### DEPLOY: feat/4819-people-database · 20261204-092848Z

The lifehub's information-architect manual now keeps people in a People store beside the topic tree, one page per person grouped by relation with ring, relation and contact as fields, instead of person dossiers in a ring tree; a story with someone stays a dossier and links to the person's page ([#4819](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4819)).

**Score:** 2

#### What makes this deploy extra special

A hub owner who moved people out of the topic tree no longer keeps that placement as a local rule; Ian files a person in the People store from the shared manual.

**Score:** 2

#### Pull Request

Ian: people are their own database, not dossiers in the topic tree

Plugins: dkj-specialists-lifehub

[PR #4823](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4823)

---

### DEPLOY: docs/4813-dossier-branch-folders · 20261203-194210Z

The lifehub's information-architect manual now says how a dossier tree sits in folders: a branch with child dossiers gets one branch folder with the whole branch flat in it, a branch without children stays in the area folder, and never the whole tree as folders, so a re-parenting is rarely a move ([#4813](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4813)).

**Score:** 2

#### What makes this deploy extra special

A hub owner no longer keeps this folder rule as a local rule of their own; Ian follows it from the shared manual.

**Score:** 2

#### Pull Request

Ian's manual: dossier branches get one flat branch folder

Plugins: dkj-specialists-lifehub

[PR #4815](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4815)

---

### DEPLOY: fix/4812-vault-move-table-html-links · 20261203-193311Z

The lifehub `vault-move` skill now also rewrites a wikilink inside a markdown table cell (`[[old\|alias]]`) and an HTML internal link (`data-href` and `href`, keeping a URL-encoded `href` encoded), so a move no longer leaves those links dead ([#4812](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4812)).

**Score:** 2

#### What makes this deploy extra special

A vault owner who moves dossiers with tables or imported HTML links no longer repairs dead links by hand afterwards.

**Score:** 2

#### Pull Request

vault-move: rewrite table (\|) and HTML internal links

Plugins: dkj-specialists-lifehub

[PR #4814](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4814)

---

