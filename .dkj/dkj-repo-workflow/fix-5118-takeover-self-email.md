## fix/5118-takeover-self-email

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

`claim-issue -TakeOver` judged an untagged branch's authors on `%an` alone, so #5112's own branch (commits
by `Dave Kok <davekok.bwj@gmail.com>`, checkout `davekokbwj <davekok.bwj@gmail.com>`) refused as
`foreign-author`. Read the email beside the name and count a matching address as self.

### CREATE

- [x] `git-identity-lib.ps1`: `Get-GitUserName` takes a `-Key`; new `Get-GitUserEmail` reads `user.email`.
- [x] `claim-issue-lib.ps1`: `Get-TakeOverVerdict` takes `-SelfEmails` and parses `name<US>email` author entries; an author is self by name or by email, judged per commit.
- [x] `claim-issue.ps1`: the take-over reads `%an%x1f%ae` and passes this checkout's email.
- [x] Plugin mirrors synced byte-identical.

### TEST

- [x] `claim-issue.tests.ps1`: six new asserts (same email under another name is self; same name under another address stays foreign; a self name stays self; an email alone suffices; no self name plus a foreign address stays foreign; no self email falls back to names) -- 822 passed, 0 failed.
- [x] Dry run of the verdict against the real `origin/fix/5112-...` log: `take-untagged`, where the shipped copy refused.

### DEPLOY: fix/5118-takeover-self-email

`claim-issue -TakeOver` now recognises your own commits by their email as well as their name. A branch you
committed to from another tool or machine, where git wrote a different display name under the same address,
used to refuse as somebody else's work and pointed you at `DKJ_OWN_ACCOUNTS`, which takes logins and could
not help (#5118). A commit under another address is still refused.

**Score:** 2

#### What makes this deploy extra special

A sweep can pick up your own unshipped branch from yesterday's session without a detour through settings.

**Score:** 2

#### Pull Request

claim-issue -TakeOver recognises a branch commit under this checkout's own email

