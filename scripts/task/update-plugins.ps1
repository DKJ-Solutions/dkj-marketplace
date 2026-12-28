<#
.SYNOPSIS
    The buildable half of #1890: 1 + N commands per checkout, run as one. Refreshes the marketplace
    clone once, then runs `claude plugin update <id> --scope <the scope it is installed at>` for every
    plugin THIS checkout enables, then prints plugin-versions.ps1's receipt so the run's own result is
    verifiable.

.DESCRIPTION
    #1810 asked how updating stays workable across repos and machines; #1812 settled the mechanics
    (a session loads the extracted payload, the unit that moves it is a release, pulled per checkout
    per machine) and #1769 landed the flag day it was urgent for. What #1890 split out is the one
    piece still worth building: measured against `claude plugin update --help` / `install --help`,
    there is no `--all` and no repeatable `<plugin>` argument, so the act stays 1 + N commands unless
    something wraps it. This is that wrapper.

    THE BOUNDARY, NAMED IN #1890 ITSELF, AND A DEFAULT RUN KEEPS IT: this checkout plus the machine-wide
    marketplace clone, never a walk into another checkout. Every `claude plugin update` call below
    names $repoRoot alone, and `claude plugin install/update` rewrites the visited repo's
    .claude/settings.json -- so a sweeping updater could leave uncommitted diffs in repos nobody
    opened, possibly on a mid-work branch (#1810's second cost). A default run reads and writes no tree
    but this one; -AllCheckouts is the sweep, asked for by name and guarded per checkout against
    exactly that cost -- see .PARAMETER AllCheckouts.

    THE SCOPE IS READ OFF THE INSTALL RECORD, AND THAT DOES NOT WIDEN THAT BOUNDARY (issue #1986).
    Until then every call was hardcoded `--scope project`, and the CLI refuses a scope a plugin is not
    installed at -- so a machine-wide plugin was handed the one command that could have moved it and
    the run exited 1 on a healthy machine. Get-PluginUpdateScope answers it from the administration
    this run already reads; read its own block in check-report-lib.ps1 for why a 'local' or pathless
    'user' record is an ordinary state rather than an edge case. The boundary is about WHICH TREE gets
    written, and nothing here changes that: a user-scope update rewrites no repo's tree at all, and a
    'local'/'project' one rewrites exactly the checkout the caller is standing in.

    THREE STEPS, IN ONE RUN:
      1. `claude plugin marketplace update <marketplace>` once per DISTINCT marketplace this checkout's
         enabled plugins name (there is ordinarily one, but the loop does not assume it).
      2. `claude plugin update <id> --scope <scope>` for every plugin id `Get-EnabledPlugins` reports
         for $repoRoot -- the full effective set after the settings-chain precedence, the same set
         plugin-versions.ps1 reports on, so step 3's receipt is never comparing against a different
         list than step 2 acted on. The scope per id comes from Get-PluginUpdateScope (see the block
         above), so step 2 and the receipt's own prescriptions cannot disagree inside one run. Where a
         plugin ALSO has a path-less user-scope record beside this checkout's own, that record is
         updated too (#2459): it is a second install a session can load (#2442), and leaving it
         behind made the receipt call the run's own result behind. Where this checkout's OWN records
         disagree on scope, every distinct scope is updated, for the same reason (#3049). A plugin with NO record for this
         checkout gets `claude plugin install <id> --scope project` instead (#2560): an update there
         moved another checkout's record. A RETIRED id (Get-RetiredPolicyExtensionNames) is not a
         target at all: it is named with its successor and skipped, never counted as failed (#3055).
         After the calls, the version of the copy this checkout resolves is read against the marketplace
         clone's: a copy older than the clone is a red [STUCK] line (the CLI's own "already at the latest
         version" can be judged against another record, e.g. one whose projectPath differs from this
         checkout's only in letter case), is not counted as already current, and fails the run (#5095).
         Where a checkout has BOTH spellings recorded at one scope, the call is run once more from each
         variant spelling (working directory set to it), because the CLI moves only the record its
         working directory matches case-sensitively; a variant record still behind the clone afterwards
         is a red [STUCK] line and a failure (#5411).
      2b. Where dkj-repo-workflow-bwj is enabled (#4941): the INSTALLED bwj plugin's move-scripts-pin.ps1,
         first as -DryRun. Where it would move a placed Asana workflow's shared-scripts pin and this
         checkout is a clean trunk, the run opens fix/asana-scripts-pin-X-Y-Z with new-branch, moves the
         pin, fills the branch document, commits and runs ship-pr -HandOff -NoResolves, so the pin follows
         the plugin release without anybody acting -- a CI-only change, which merges on green. A checkout
         on a branch or with tracked changes, a branch of that name already there, and a [LEFT] workflow
         are reported and left alone; only a move that started and did not ship counts as a failure.
         The pin target is the marketplace clone's release, passed as -Version -- never the version of
         whichever copy of move-scripts-pin resolved. A resolved copy that differs from the clone is not run
         (a yellow line, nothing written), and a bwj record flagged [STUCK] skips the step (#5095).
         See Invoke-ScriptsPinStep.
      3. plugin-versions.ps1, run as a CHILD PROCESS (Start-Process, live console, exactly the pattern
         Invoke-TestSuiteGate and the lint gate already use) -- never dot-sourced, because that script
         ends in `exit 0` on every path and dot-sourcing it would exit THIS script too.

    WHY EXECUTE RATHER THAN ONLY PRINT (unlike plugin-versions.ps1's own paste-ready commands). Every
    `claude ...` call here reaches the CLI through Invoke-NativeCapture's argument ARRAY, never through
    a string a shell re-parses -- so the paste-into-a-terminal injection surface Format-SafeProseToken /
    the withhold doctrine exist for does not apply to the exec path itself. What an untrusted
    'enabledPlugins' KEY can still do is confuse the CLI's OWN argument parser (an id starting with '-'
    reads as a flag to `claude`, not to a shell) -- so a target is only ever built from an id that
    passes Test-PluginNameSlug / Test-PluginMarketplaceSlug; anything else is reported and skipped
    rather than handed to the CLI to misinterpret.

    CONTINUES PAST A FAILURE. One marketplace or one plugin failing to update is not a reason to skip
    the rest -- each call's own exit code is recorded and the run's own exit code is non-zero only if
    something failed, so a caller (or a person reading $LASTEXITCODE) can tell without parsing prose.

    Dual-context: run the root copy in this repo, the plugin mirror in a consumer. Pure ASCII, per
    this repo's script-layer convention.

.PARAMETER DryRun
    Print every command this run would execute -- the marketplace refresh(es) and the per-plugin
    update(s) -- and run none of them. No receipt either: nothing changed for plugin-versions.ps1 to
    report on. The paste-ready line for a target that fails its slug check is withheld exactly as
    plugin-versions.ps1 withholds one, and for the identical reason.

.PARAMETER AllCheckouts
    Run the whole of the above once in EVERY checkout on this machine that holds a plugin install
    record, instead of only in the checkout you are standing in -- one command for "update all my
    repos". The checkouts are read off ~/.claude/plugins/installed_plugins.json (every record's
    projectPath), so it needs no list of folders and finds the same set on any machine.

    THIS IS #1890'S BOUNDARY MADE A GUARD RATHER THAN A WALL. The boundary existed for one measured
    cost: `claude plugin install/update` rewrites the visited repo's .claude/settings.json, so a sweep
    would leave uncommitted diffs in repos nobody opened, possibly on a mid-work branch. Measured
    October 15, 2026, over 11 checkouts going 5.20.0 -> 5.21.0: not one diff. So the sweep runs, and
    the half of the cost that can still happen is refused per checkout instead of for all of them:
      * a checkout NOT ON ITS TRUNK (origin/HEAD) is skipped -- a mid-work branch is never touched;
      * a checkout with uncommitted changes under .claude/ is skipped -- this run's rewrite would be
        mixed into somebody's own edit -- unless those changes leave every file meaning what is
        committed (below), which are restored first, so an earlier CLI rewrite does not hold the
        checkout back from every later sweep (#3979);
      * a checkout this run DID leave a .claude/ diff in is named in the summary, so the diff is a
        line to act on rather than a surprise in the next session there -- unless that diff changes no
        meaning, which is restored to the committed bytes instead, since there is nothing to review and
        committing it would only churn the file. "No meaning" is line endings only (a CRLF file
        rewritten with LF, #3792), or a .json file whose parsed value is unchanged: key order,
        whitespace or a final newline (#3979).
      * a checkout whose trunk is BEHIND origin is fast-forwarded first (Invoke-TrunkFastForward, with the
        checkout's own hooks off), because a stale trunk can still enable plugin ids the marketplace has
        since renamed, and the child would then fail on an id that no longer exists while its hint said
        to refresh a clone that had just been refreshed (#4681). A trunk that cannot be fast-forwarded
        (uncommitted tracked change, or diverged) is skipped with a hint naming sync-trunk; an
        unreachable origin only warns, and the run goes on. -DryRun says what it would fast-forward.
    A record that does not name the root of a git checkout is skipped too, and records whose folder is
    gone are counted into one summary line (tidy-machine owns those records). Each checkout runs this
    same script as a child process, from its own root -- except an unmodified checkout of the source
    repo, which runs its own copy, since the source-repo guard refuses any other; a checkout merely
    SHAPED like the source repo is skipped rather than having its script executed. TRUST: the sweep
    runs git in every recorded checkout before deciding to skip it, and git honours that repo's own
    .git/config -- the same trust as opening it, extended to repos you did not open this time. -DryRun is passed through, so -AllCheckouts -DryRun
    prints every checkout's commands and runs none. Exits 1 if any checkout's run failed.

.PARAMETER SkipScriptsPin
    Leave step 2b out: do not move a bwj store's Asana scripts pin, even where it is behind (#4941).

.PARAMETER PinScriptOverride
    The move-scripts-pin.ps1 step 2b runs, for the test suite. A consumer never types this.

.PARAMETER NewBranchScriptOverride
    The new-branch.ps1 step 2b runs, for the test suite. A consumer never types this.

.PARAMETER ShipScriptOverride
    The ship-pr.ps1 step 2b runs, for the test suite. A consumer never types this.

.PARAMETER RootOverride
    Repo root to resolve the enable state against, for the test suite. A consumer never types this.

.PARAMETER UserHomeOverride
    The home directory '~/.claude' hangs off, for the test suite. A consumer never types this.

.PARAMETER ReceiptScriptOverride
    The plugin-versions.ps1 path step 3 runs as a child process, for the test suite to point at a
    fixture double instead of the real script. A consumer never types this; the real run always
    resolves it as a sibling of this file.

.EXAMPLE
    ./scripts/task/update-plugins.ps1
.EXAMPLE
    ./scripts/task/update-plugins.ps1 -DryRun
.EXAMPLE
    ./scripts/task/update-plugins.ps1 -AllCheckouts
#>
[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$AllCheckouts,
    [string]$RootOverride = '',
    [string]$UserHomeOverride = '',
    [string]$ReceiptScriptOverride = '',
    [switch]$SkipScriptsPin,
    [string]$PinScriptOverride = '',
    [string]$NewBranchScriptOverride = '',
    [string]$ShipScriptOverride = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# The source-repo guard, wired the way every shared entry point wires it -- see plugin-versions.ps1
# for the reasoning; it refuses a released copy run from inside the repo that maintains it.
$guardLib = Join-Path $PSScriptRoot '..\lib\source-repo-guard-lib.ps1'
if (Test-Path -LiteralPath $guardLib -PathType Leaf) { . $guardLib; Assert-OwnCopy -ScriptPath $PSCommandPath }

# Repo root -- dual context, exactly as plugin-versions.ps1 resolves it.
# JUDGED (#1917): Resolve-RepoRootOrFail is check-report-lib's refusing sibling of Resolve-CheckRoot
# -- same precedence, but it names git's exit code and stderr instead of dying on $null.Trim().
. (Join-Path $PSScriptRoot '..\lib\check-report-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\native-capture-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\claude-md-import-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\trunk-sync-lib.ps1')

# --- -AllCheckouts: the sweep, one child run per checkout (see .PARAMETER AllCheckouts) -------------

function Get-GitLine {
    # One line of git output for $Path, or '' where git answers nothing or fails -- every caller below
    # treats '' as "could not establish", never as a value. The four git reads in this sweep take no
    # -Utf8: what they return is compared for equality or counted, never decoded into a path, and the
    # plain arm keeps them out of #1931's unmeasured-exit race.
    param([string]$Path, [string[]]$GitArgs)
    $r = Invoke-NativeCapture -FilePath 'git' -Arguments (@('-C', $Path) + $GitArgs) -DiscardStderr
    if ($r.ExitCode -ne 0) { return '' }
    return ("$(@($r.Output) | Where-Object { "$_".Trim() } | Select-Object -First 1)").Trim()
}

function Test-ClaudeDirDirty {
    # $true when .claude/ in $Path -- the one tree this run rewrites -- has uncommitted changes, AND when
    # git could not answer: an unknown reads as dirty, so neither the guard nor the after-run warning
    # fails open (code review).
    param([string]$Path)
    $r = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $Path, 'status', '--porcelain', '--', '.claude') -DiscardStderr
    if ($r.ExitCode -ne 0) { return $true }
    return (@(@($r.Output) | Where-Object { "$_".Trim() }).Count -gt 0)
}

function ConvertTo-CanonicalJson {
    # One string per JSON value that is equal for two values exactly when they mean the same: object
    # keys sorted ordinally, array order kept, whitespace and line endings gone, and each scalar written
    # with its type (a string stays quoted, so "1" and 1 differ). Parameters, never the pipeline: on
    # Windows PowerShell 5.1 the pipeline would unroll an array value into its elements (#3972).
    param([AllowNull()]$Value)
    if ($null -eq $Value) { return 'null' }
    if ($Value -is [string]) { return (ConvertTo-Json -InputObject $Value -Compress) }
    if ($Value -is [bool]) { return $(if ($Value) { 'true' } else { 'false' }) }
    if ($Value -is [System.Management.Automation.PSCustomObject]) {
        $names = [string[]]@($Value.PSObject.Properties | ForEach-Object { $_.Name })
        if ($names.Count -gt 1) { [array]::Sort($names, [System.StringComparer]::Ordinal) }
        $parts = foreach ($n in $names) { (ConvertTo-Json -InputObject $n -Compress) + ':' + (ConvertTo-CanonicalJson -Value $Value.$n) }
        return '{' + (@($parts) -join ',') + '}'
    }
    if ($Value -is [System.Collections.IList]) {
        $parts = foreach ($e in $Value) { ConvertTo-CanonicalJson -Value $e }
        return '[' + (@($parts) -join ',') + ']'
    }
    return [System.Convert]::ToString($Value, [System.Globalization.CultureInfo]::InvariantCulture)
}

function Test-JsonMeaningEqual {
    # $true when two JSON texts parse and mean the same, whatever their key order, whitespace, line
    # endings or final newline (#3979). A text that does not parse is never equal: unknown is a change.
    param([string]$Left, [string]$Right)
    try {
        $a = ConvertTo-CanonicalJson -Value ($Left | ConvertFrom-Json)
        $b = ConvertTo-CanonicalJson -Value ($Right | ConvertFrom-Json)
    } catch { return $false }
    return ($a -ceq $b)
}

function Restore-NoMeaningClaudeChange {
    # $true when every change under .claude/ in $Path leaves its meaning as committed, and has been
    # restored to the committed bytes -- and read back clean. -TestOnly answers without restoring.
    #
    # Two shapes have been measured, both from `claude plugin install/update`, which re-serializes
    # .claude/settings.json: line endings only (November 3, 2026, #3792: a CRLF file rewritten with LF),
    # and key order or a final newline (November 11, 2026, #3979: `enabledPlugins` moved to the end, or
    # `statusLine` above it). Either way `git status` says ` M` while nothing means anything else, so the
    # summary asked for a commit that would only churn the file, and every later sweep skipped the
    # checkout as dirty. A file is left as it is unless git's diff is empty with CR-at-EOL ignored, or it
    # is a .json whose working copy and index copy parse to the same value.
    #
    # Restoring discards no MEANING, which is why the pre-run guard may call it too, on a change it did
    # not make. Anything else -- an untracked or staged file, a real change, a quoted path, a git
    # failure -- returns $false and is left exactly as it is, for the guard to skip or the summary to name.
    param([string]$Path, [switch]$TestOnly)
    $st = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $Path, 'status', '--porcelain', '--', '.claude') -DiscardStderr
    if ($st.ExitCode -ne 0) { return $false }
    $lines = @(@($st.Output) | ForEach-Object { "$_" } | Where-Object { $_.Trim() })
    if ($lines.Count -eq 0) { return $false }
    # Only ' M' (modified in the work tree, nothing staged): both comparisons below hold the work tree
    # against the index, so a staged or untracked file is outside what they can vouch for.
    if (@($lines | Where-Object { $_ -notmatch '^ M ' }).Count -gt 0) { return $false }
    foreach ($line in $lines) {
        $rel = $line.Substring(3)
        # A quoted path carries a character git escaped; no .claude/ file this run writes has one.
        if ($rel.StartsWith('"')) { return $false }
        # Exit 0 = no change once CR-at-EOL is ignored, 1 = a change; anything else is a failure.
        $d = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $Path, 'diff', '--ignore-cr-at-eol', '--quiet', '--', $rel) -DiscardStderr
        if ($d.ExitCode -eq 0) { continue }
        if ($d.ExitCode -ne 1 -or $rel -notmatch '\.json$') { return $false }
        $idx = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $Path, 'cat-file', 'blob', ":$rel") -DiscardStderr -Utf8
        # Judged only by a POSITIVE measured 0 (#2081): a read it could not judge leaves the file as it is.
        if (-not ((Test-NativeExitMeasured -Capture $idx) -and $idx.ExitCode -eq 0)) { return $false }
        $file = Join-Path $Path $rel
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { return $false }
        $work = [System.IO.File]::ReadAllText($file, (New-Object System.Text.UTF8Encoding($false)))
        if (-not (Test-JsonMeaningEqual -Left ((@($idx.Output) | ForEach-Object { "$_" }) -join "`n") -Right $work)) { return $false }
    }
    if ($TestOnly) { return $true }
    $co = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $Path, 'checkout', '--', '.claude') -DiscardStderr
    if ($co.ExitCode -ne 0) { return $false }
    return -not (Test-ClaudeDirDirty -Path $Path)
}

if ($AllCheckouts) {
    if ($RootOverride) {
        Write-Host "update-plugins: -AllCheckouts and -RootOverride cannot be combined -- the sweep reads its checkouts off the install administration." -ForegroundColor Red
        exit 1
    }
    $here = (Get-Location).Path
    $admin = Get-InstallRecord -RepoRoot $here -UserHomeOverride $UserHomeOverride
    if (-not $admin.Exists -or -not $admin.Readable) {
        $why = if (-not $admin.Exists) { 'it does not exist' } else { "it does not parse: $($admin.Error)" }
        Write-Host "update-plugins -AllCheckouts: cannot read the install administration ($($admin.Path)) -- $why." -ForegroundColor Red
        exit 1
    }

    # Distinct project paths, case-insensitively and without a trailing separator, ordinally sorted so
    # the run order is the same on every machine.
    $seen = @{}
    foreach ($rec in @($admin.AllRecords)) {
        $p = [string]$rec.ProjectPath
        if (-not $p) { continue }
        $key = $p.TrimEnd('\', '/').ToLowerInvariant()
        if (-not $seen.ContainsKey($key)) { $seen[$key] = $p.TrimEnd('\', '/') }
    }
    $paths = [string[]]@($seen.Values)
    if ($paths.Count -gt 1) { [array]::Sort($paths, [System.StringComparer]::OrdinalIgnoreCase) }

    Write-Host ""
    Write-Host "update-plugins -AllCheckouts -- $($paths.Count) checkout(s) in the install administration$(if ($DryRun) { ', -DryRun' })" -ForegroundColor Cyan

    $results = New-Object System.Collections.Generic.List[object]
    # A record naming a folder that is gone is not a checkout to skip but clutter tidy-machine owns, so
    # it is counted into one summary line rather than listed: measured on the first live run, six such
    # records buried the ten real checkouts.
    $gone = 0
    foreach ($p in $paths) {
        $skip = ''
        $hint = ''
        if (-not (Test-Path -LiteralPath $p -PathType Container)) {
            $gone++
            continue
        }
        # IS THIS FOLDER THE ROOT: asked as --show-cdup rather than --show-toplevel, which returns raw
        # UTF-8 bytes a code page can corrupt (#2115, and the repo-wide guard on that flag). Inside a
        # work tree, an empty cdup line means the folder IS the root; --is-inside-work-tree keeps the
        # .git directory itself from answering 'yes'.
        $rootProbe = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $p, 'rev-parse', '--is-inside-work-tree', '--show-cdup') -DiscardStderr
        $probeLines = @(@($rootProbe.Output) | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
        $isRoot = ($rootProbe.ExitCode -eq 0) -and ($probeLines.Count -eq 1) -and ($probeLines[0] -eq 'true')
        if (-not $isRoot) {
            $skip = 'not the root of a git checkout'
        } else {
            $branch = Get-GitLine -Path $p -GitArgs @('branch', '--show-current')
            $trunk = (Get-GitLine -Path $p -GitArgs @('symbolic-ref', '--quiet', '--short', 'refs/remotes/origin/HEAD')) -replace '^origin/', ''
            if (-not $trunk) {
                $skip = 'its trunk cannot be read (origin/HEAD is not set)'
                $hint = "git -C `"$p`" remote set-head origin --auto"
            } elseif ($branch -ne $trunk) {
                $shown = if ($branch) { "branch '$branch'" } else { 'a detached HEAD' }
                $skip = "on $shown, not on its trunk '$trunk' -- a mid-work branch is never touched (#1890)"
            } elseif (Test-ClaudeDirDirty -Path $p) {
                # A change that leaves .claude/ meaning what is committed -- an earlier CLI rewrite -- holds
                # nothing to protect, so it is restored rather than skipped forever (#3979). -DryRun writes
                # nothing: it only says the restore would come.
                if (Restore-NoMeaningClaudeChange -Path $p -TestOnly:$DryRun) {
                    Write-Host "update-plugins: $p -- .claude/ held a rewrite that changes no meaning (line endings, key order or a final newline) -- $(if ($DryRun) { 'would be restored' } else { 'restored' }) to the committed bytes before the run (#3979)."
                } else {
                    $skip = 'uncommitted changes under .claude/ (or git could not say) -- this run would mix its rewrite into them'
                }
            }
        }

        if ($skip) {
            $results.Add([pscustomobject]@{ Path = $p; Outcome = 'skipped'; Detail = $skip; Hint = $hint })
            continue
        }

        # A STALE TRUNK IS BROUGHT UP TO ORIGIN FIRST (#4681): its settings.json can still enable ids the
        # marketplace has since renamed, and the child would fail on them. NoRepoHooks, as the sync-trunk
        # sweep does: this checkout was not opened this time, so its own hooks are not run.
        $ff = Invoke-TrunkFastForward -RepoRoot $p -Trunk $trunk -NoRepoHooks -DryRun:$DryRun
        if ($ff.Outcome -eq 'synced') {
            Write-Host "update-plugins: $p -- trunk fast-forwarded $($ff.Behind) commit(s) to origin before the run (#4681)."
        } elseif ($ff.Outcome -eq 'would') {
            Write-Host "update-plugins: $p -- would fast-forward the trunk $($ff.Behind) commit(s) to origin before the run (#4681)."
        } elseif ($ff.Outcome -eq 'skipped' -and $ff.Behind -gt 0) {
            $results.Add([pscustomobject]@{ Path = $p; Outcome = 'skipped'; Detail = "its trunk is $($ff.Behind) commit(s) behind origin and cannot be fast-forwarded ($(Format-TrunkSyncSafeText $ff.Detail)) -- updating against a stale settings file would fail on renamed plugins (#4681)"; Hint = "run sync-trunk for it (scripts\task\sync-trunk.ps1 in that checkout), then re-run" })
            continue
        } elseif ($ff.Outcome -eq 'failed') {
            Write-Host "update-plugins: $p -- could not check whether the trunk is behind origin: $(Format-TrunkSyncSafeText $ff.Detail)" -ForegroundColor Yellow
        }

        # The source repo refuses every copy but its own (source-repo-guard-lib), so a checkout that
        # publishes plugins AND holds this script runs that copy; everyone else runs this file.
        # BUT ONLY THE REAL SOURCE REPO'S COPY, AND ONLY UNMODIFIED (security review): any clone can carry
        # a marketplace.json and a scripts/task/update-plugins.ps1, and the sweep would execute it in a
        # repo nobody opened. So the own copy runs only where origin IS the source repo and that file has
        # no uncommitted change; any other checkout shaped like a source repo is skipped, not executed.
        $ownCopy = Join-Path $p 'scripts\task\update-plugins.ps1'
        $useOwn = (Test-Path -LiteralPath (Join-Path $p '.claude-plugin\marketplace.json') -PathType Leaf) -and
                  (Test-Path -LiteralPath $ownCopy -PathType Leaf)
        if ($useOwn) {
            $origin = Get-GitLine -Path $p -GitArgs @('remote', 'get-url', 'origin')
            $ownDirty = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $p, 'status', '--porcelain', '--', 'scripts/task/update-plugins.ps1') -DiscardStderr
            $isSource = $origin -match '[/:]DKJ-Solutions/dkj-marketplace(\.git)?$'
            # A git failure counts as modified: the own copy runs only on a positive answer.
            $ownModified = ($ownDirty.ExitCode -ne 0) -or (@(@($ownDirty.Output) | Where-Object { "$_".Trim() }).Count -gt 0)
            if (-not $isSource -or $ownModified) {
                $results.Add([pscustomobject]@{ Path = $p; Outcome = 'skipped'; Detail = 'it carries its own update-plugins.ps1 but is not an unmodified checkout of the source repo -- run the update there by hand'; Hint = '' })
                continue
            }
        }
        $childScript = if ($useOwn) { $ownCopy } else { $PSCommandPath }
        # THE CHILD IS TOLD ITS CHECKOUT THREE WAYS, because each reader resolves it differently:
        # -RootOverride for this script's own root (Resolve-CheckRoot puts CLAUDE_PROJECT_DIR ABOVE the
        # working directory, so inside a session every child would otherwise resolve to the session's
        # repo), CLAUDE_PROJECT_DIR for anything else that consults it, and the working directory for
        # the `claude plugin` calls, which write the checkout they are run from.
        $childArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $childScript, '-RootOverride', $p)
        if ($DryRun) { $childArgs += '-DryRun' }
        if ($SkipScriptsPin) { $childArgs += '-SkipScriptsPin' }
        if ($UserHomeOverride) { $childArgs += @('-UserHomeOverride', $UserHomeOverride) }
        if ($ReceiptScriptOverride) { $childArgs += @('-ReceiptScriptOverride', $ReceiptScriptOverride) }

        Write-Host ""
        Write-Host "==== $p" -ForegroundColor Cyan
        $prevProj = $env:CLAUDE_PROJECT_DIR
        $env:CLAUDE_PROJECT_DIR = $p
        Push-Location -LiteralPath $p
        try {
            & powershell @childArgs | ForEach-Object { Write-Host $_ }
            $code = $LASTEXITCODE
        } finally {
            Pop-Location
            if ($null -eq $prevProj) { Remove-Item Env:\CLAUDE_PROJECT_DIR -ErrorAction SilentlyContinue }
            else { $env:CLAUDE_PROJECT_DIR = $prevProj }
        }

        if ($code -ne 0) {
            $results.Add([pscustomobject]@{ Path = $p; Outcome = 'FAILED'; Detail = "exit $code -- see its run above"; Hint = '' })
        } elseif (-not $DryRun -and (Test-ClaudeDirDirty -Path $p) -and (Restore-NoMeaningClaudeChange -Path $p)) {
            Write-Host "update-plugins: the run rewrote .claude/ without changing its meaning (line endings, key order or a final newline) -- restored to the committed bytes (#3792, #3979)."
            $results.Add([pscustomobject]@{ Path = $p; Outcome = 'updated'; Detail = ''; Hint = '' })
        } elseif (-not $DryRun -and (Test-ClaudeDirDirty -Path $p)) {
            $results.Add([pscustomobject]@{ Path = $p; Outcome = 'updated'; Detail = 'left uncommitted changes under .claude/ (or git could not say) -- review and commit them in that repo'; Hint = '' })
        } else {
            $results.Add([pscustomobject]@{ Path = $p; Outcome = $(if ($DryRun) { 'dry-run' } else { 'updated' }); Detail = ''; Hint = '' })
        }
    }

    Write-Host ""
    Write-Host "update-plugins -AllCheckouts -- summary:" -ForegroundColor Cyan
    foreach ($r in $results) {
        # Yellow for a skip and for an update that left a .claude/ diff -- the two lines to act on.
        $color = if ($r.Outcome -eq 'FAILED') { 'Red' } elseif ($r.Detail) { 'Yellow' } else { 'Green' }
        $line = "  {0,-8} {1}" -f $r.Outcome, $r.Path
        if ($r.Detail) { $line += " -- $($r.Detail)" }
        Write-Host $line -ForegroundColor $color
        if ($r.Hint) { Write-Host "           -> $($r.Hint)" }
    }
    if ($gone -gt 0) {
        Write-Host "  $gone install record path(s) name a folder that is gone -- tidy-machine reports and clears them." -ForegroundColor Yellow
    }
    $failed = @($results | Where-Object { $_.Outcome -eq 'FAILED' }).Count
    $skipped = @($results | Where-Object { $_.Outcome -eq 'skipped' }).Count
    $ran = $results.Count - $failed - $skipped
    Write-Host ""
    Write-Host "update-plugins -AllCheckouts: $ran checkout(s) run, $skipped skipped, $failed failed." -ForegroundColor $(if ($failed -gt 0) { 'Red' } else { 'Green' })
    if ($failed -gt 0) { exit 1 }
    exit 0
}

$repoRoot = Resolve-RepoRootOrFail -Override $RootOverride -ScriptName 'update-plugins.ps1' -OverrideName '-RootOverride'

Write-Host ""
Write-Host "update-plugins -- $repoRoot" -ForegroundColor Cyan

$enabled = Get-EnabledPlugins -RepoRoot $repoRoot -UserHomeOverride $UserHomeOverride
$ids = @($enabled.Ids)

if ($ids.Count -eq 0) {
    Write-Host ""
    Write-Host "No plugins are enabled for this checkout." -ForegroundColor Yellow
    Write-Host "  Consulted: $($enabled.Summary)."
    Write-Host "  Nothing to update."
    exit 0
}

# The install administration, for the SCOPE half of every step-2 command (#1986). Read once rather
# than per target: it is one file, and plugin-versions.ps1 -- this run's own step-3 receipt -- reads
# it exactly this way, with the same fixture knob, so the two halves of one run cannot end up
# consulting different administrations.
$install = Get-InstallRecord -RepoRoot $repoRoot -UserHomeOverride $UserHomeOverride

# One command safety check per id, same predicate plugin-versions.ps1 already applies to its OWN
# printed commands (Test-PluginNameSlug / Test-PluginMarketplaceSlug) -- see this file's own
# docstring for why the reason differs (the CLI's argument parser, not a shell) while the guard is
# the one already in the tree.
$targets = New-Object System.Collections.Generic.List[object]
$skipped = New-Object System.Collections.Generic.List[string]
# THE CHECKOUT'S OWN RECORDS CAN DISAGREE, AND EACH ONE IS AN INSTALL A SESSION CAN LOAD (issue #3049).
# Get-PluginUpdateScope answers one scope, and where this checkout's records disagree it falls back to
# 'project' -- so step 2 moved one record and left the other behind, measured October 15, 2026 on
# 5.20.0 -> 5.21.0: a 'project' record updated, a 'local' one beside it not, under "0 failed" while
# this run's own receipt said "2 CONFLICTING records for this checkout". The repair is the #2459 shape:
# every distinct scope recorded for this checkout is a target. The primary keeps 'project' where it is
# among them; the others go through step 2 after the targets, as $siblings. 'managed' is never one --
# it is an administrator's, exactly as it is for the shadows below. Only canonical scopes are taken, so
# no byte of the administration reaches a command line (see Get-PluginUpdateScope).
$siblings = New-Object System.Collections.Generic.List[object]
$splitIds = New-Object System.Collections.Generic.List[string]
# A RETIRED NAME IS NOT A TARGET (issue #3055). The marketplace no longer declares it (#2788), so
# `claude plugin update` fails with "Plugin ... not found", which counted as FAILED here and turned a
# whole -AllCheckouts checkout red -- for a state no update can move. It is named, with the repair
# consumer-prose-sessioncheck gives, and skipped; the step-3 receipt says the same per row. The NAME
# alone decides here, where plugin-versions also asks that the clone list the successor: step 1
# refreshes the clone to a marketplace that no longer declares the old name, so the two agree on
# every run that reaches the receipt.
$retiredNames = Get-RetiredPolicyExtensionNames
$retiredIds = New-Object System.Collections.Generic.List[object]
foreach ($id in $ids) {
    $parts = $id -split '@'
    $name = $parts[0]
    $mp = $parts[-1]
    if ($retiredNames.Contains($name) -and (Test-PluginMarketplaceSlug -Marketplace $mp)) {
        # Rebuilt from the two checked halves rather than the raw key, so no unchecked byte is printed.
        $retiredIds.Add([pscustomobject]@{ Id = "$name@$mp"; Successor = "$($retiredNames[$name])@$mp"; Repair = (Get-RetiredExtensionRepair -Name $name -Marketplace $mp) })
    } elseif ((Test-PluginNameSlug -Name $name) -and (Test-PluginMarketplaceSlug -Marketplace $mp)) {
        $sc = Get-PluginUpdateScope -InstallRecord $install -PluginId $id
        $hereScopes = @()
        if ($sc.Source -eq 'default' -and $sc.Note -and $null -ne $install -and $install.Readable -and
            $null -ne $install.RecordsById -and $install.RecordsById.ContainsKey($id)) {
            $hereScopes = [string[]]@(@($install.RecordsById[$id]) | ForEach-Object {
                $raw = [string]$_.Scope
                @(Get-PluginScopeNames) | Where-Object { $_ -ieq $raw -and $_ -ne 'managed' }
            } | Sort-Object -Unique)
        }
        # -ge 1, not -gt 1: 'local' beside 'managed' leaves one scope to move, and the fallback would
        # have handed it '--scope project', a scope it is not installed at.
        if ($hereScopes.Count -ge 1) {
            [array]::Sort($hereScopes, [System.StringComparer]::Ordinal)
            $primary = if ($hereScopes -contains 'project') { 'project' } else { $hereScopes[0] }
            $sc = [pscustomobject]@{ Scope = $primary; Source = 'record'; Note = '' }
            foreach ($s in $hereScopes) {
                if ($s -ne $primary) { $siblings.Add([pscustomobject]@{ Id = $id; Verb = 'update'; Scope = $s }) }
            }
            $splitIds.Add("$id ($($hereScopes -join ', '))")
        }
        # NO RECORD FOR THIS CHECKOUT AT ALL IS AN INSTALL, NEVER AN UPDATE (issue #2560). That is the
        # one 'default' answer with an empty Note: nothing names this path and nothing is tied to no
        # path. `claude plugin update --scope project` does not install there -- it goes looking for
        # A project-scope record and moved the one belonging to ANOTHER checkout, measured in a
        # consumer on 5.8.0 ("updated ... for scope project (...\smartwatchbanden)"), while the run
        # reported success and its own receipt said "not installed in this checkout". That breaks
        # #1890's boundary from inside the one call that was meant to respect it. `install --scope
        # project` writes exactly this checkout, and it is the command plugin-versions.ps1 already
        # prescribes for the same state. A 'default' WITH a Note is a checkout record the scope could
        # not be read off, so it stays an update, as before.
        $verb = if ($sc.Source -eq 'default' -and -not $sc.Note) { 'install' } else { 'update' }
        $targets.Add([pscustomobject]@{
            Id          = $id
            Name        = $name
            Marketplace = $mp
            Verb        = $verb
            Scope       = $sc.Scope
            ScopeSource = $sc.Source
            ScopeNote   = $sc.Note
        })
    } else {
        $skipped.Add((Format-SuspectToken -Value $id))
    }
}

# THE PATH-LESS USER-SCOPE SHADOW IS A SECOND INSTALL, SO IT IS A SECOND TARGET (issue #2459).
# Get-PluginUpdateScope answers ONE scope per plugin, the checkout's own record first -- so where a
# plugin has both a record for this checkout and a path-less user-scope record, the path-less one was
# never updated. Measured September 24, 2026, v5.7.0 -> v5.8.0: every project record moved, and this
# run's own step-3 receipt then reported 5 of 7 behind on exactly those path-less records (#2442's
# "a session can load the older one"), under a summary saying "0 failed".
#
# NOT GATED ON THE VERSION, and that is the point rather than a shortcut: in the measured run both
# records were at 5.7.0 BEFORE step 2, so a comparison taken here reads "nothing to do" and the shadow
# appears only after the checkout's record has moved. `claude plugin update` is idempotent, so a
# shadow already current costs one no-op call.
#
# ONLY 'user', never another path-less scope: 'managed' belongs to an administrator and is not this
# run's to move, and #1890's boundary is untouched because a user-scope update writes no repo tree.
$shadows = New-Object System.Collections.Generic.List[object]
foreach ($t in $targets) {
    if ($t.ScopeSource -ne 'record' -or $t.Scope -eq 'user') { continue }
    if ($null -eq $install -or -not $install.Readable -or $null -eq $install.PathlessById) { continue }
    if (-not $install.PathlessById.ContainsKey($t.Id)) { continue }
    # A 'user' record for this checkout is already a sibling (#3049): one call per scope, not two.
    if (@($siblings | Where-Object { $_.Id -eq $t.Id -and $_.Scope -eq 'user' }).Count -gt 0) { continue }
    $hasUser = @(@($install.PathlessById[$t.Id]) | Where-Object { [string]$_.Scope -ieq 'user' }).Count -gt 0
    if ($hasUser) {
        $shadows.Add([pscustomobject]@{ Id = $t.Id; Verb = 'update'; Scope = 'user' })
    }
}

# A RECORD SPELLED IN OTHER LETTER CASE IS NOT THIS CHECKOUT'S TO THE CLI (#5291). Get-InstallRecord matches
# projectPath case-insensitively, so a record written as '...\bwj-development\<repo>' counts as this checkout's
# and its scope reads 'project' -- but the CLI matches the working directory case-sensitively, so run from the
# real spelling `update --scope project` found ANOTHER checkout's project record and moved that one, under
# "updated ... for scope project (...\smartwatchbanden)" (measured December 18, 2026, v8.19.0; #2560's shape
# through a case-differing record instead of a missing one). So where every record for this checkout at a
# path-bound scope differs from its path only in case, the update is not run; the second look after step 2
# judges it against the clone and prints #5267's repair when it is behind.
$hereRoot = ([string]$repoRoot).TrimEnd('\', '/')
function Get-CaseVariantRecords {
    # This checkout's records for one plugin at one scope: the projectPaths that differ from its own only in
    # letter case, and whether one spells it exactly. 'user' and 'managed' are path-less, so never variants.
    param([string]$Id, [string]$Scope)
    $none = [pscustomobject]@{ Variants = @(); HasExact = $false }
    if ($Scope -ieq 'user' -or $Scope -ieq 'managed') { return $none }
    if ($null -eq $install -or -not $install.Readable -or $null -eq $install.RecordsById -or -not $install.RecordsById.ContainsKey($Id)) { return $none }
    $paths = @(@($install.RecordsById[$Id]) | Where-Object { [string]$_.Scope -ieq $Scope } | ForEach-Object {
        ([string]$_.ProjectPath).TrimEnd('\', '/')
    } | Where-Object { $_ -and $_ -ieq $hereRoot })
    return [pscustomobject]@{
        Variants = @($paths | Where-Object { $_ -cne $hereRoot } | Sort-Object -Unique)
        HasExact = (@($paths | Where-Object { $_ -ceq $hereRoot }).Count -gt 0)
    }
}
function Test-CaseVariantOnly {
    param([object]$Target)
    if ($Target.Verb -ne 'update') { return $false }
    $cv = Get-CaseVariantRecords -Id $Target.Id -Scope $Target.Scope
    return (@($cv.Variants).Count -gt 0 -and -not $cv.HasExact)
}
function Write-CaseVariantRepair {
    # #5267's repair: the uninstall runs from the RECORD's spelling (the only one the CLI finds it from), and
    # it also empties enabledPlugins in the committed .claude/settings.json (one folder on Windows), so the
    # file is restored before the reinstall.
    param([string]$Id, [string]$Scope, [string[]]$Paths)
    Write-Host "    This checkout's record spells its projectPath in other letter case, and the CLI only finds it from that spelling. Run in PowerShell:" -ForegroundColor Red
    foreach ($cp in $Paths) {
        Write-Host "      Set-Location -LiteralPath '$($cp -replace "'", "''")'" -ForegroundColor Red
        Write-Host "      claude plugin uninstall $Id --scope $Scope" -ForegroundColor Red
    }
    Write-Host "      Set-Location -LiteralPath '$($hereRoot -replace "'", "''")'" -ForegroundColor Red
    Write-Host "      git checkout -- .claude/settings.json" -ForegroundColor Red
    Write-Host "      claude plugin install $Id --scope $Scope" -ForegroundColor Red
    Write-Host "    (the uninstall also empties enabledPlugins in .claude/settings.json, which the git checkout restores)" -ForegroundColor Red
}
$caseHeldNote = "not run -- this checkout's only record at this scope spells its path in other letter case, and the CLI matches case-sensitively, so from here it would move ANOTHER checkout's record (#5291)."

if ($skipped.Count -gt 0) {
    Write-Host ""
    Write-Host "Skipped (not a valid plugin id, so not handed to the CLI): $($skipped -join ', ')" -ForegroundColor Yellow
}

if ($retiredIds.Count -gt 0) {
    Write-Host ""
    Write-Host "Skipped $($retiredIds.Count) retired plugin id(s) -- the marketplace no longer declares them, so no update can move them (#3055):" -ForegroundColor Yellow
    foreach ($r in $retiredIds) {
        Write-Host "  $($r.Id) -- renamed to $($r.Successor); $($r.Repair)" -ForegroundColor Yellow
    }
}

if ($targets.Count -eq 0) {
    Write-Host ""
    Write-Host "Nothing left to update after the id check above." -ForegroundColor Yellow
    # Only retired ids left is not a failure: nothing was attempted, and the lines above name the repair.
    # No receipt either, as for every exit before step 1: nothing changed for it to report on.
    if ($skipped.Count -eq 0 -and $retiredIds.Count -gt 0) { exit 0 }
    exit 1
}

# WHY THE NOTES ARE PRINTED BEFORE ANYTHING RUNS, not beside the call they belong to. A note only ever
# exists where the administration could NOT answer and the run fell back to 'project' -- which is
# exactly the state #1986 was filed about, so it must not scroll past inside step 2's own output. The
# scope actually used is printed per call below regardless, so this block is the reason and that line
# is the act.
$scopeNotes = @($targets | Where-Object { $_.ScopeNote })
if ($scopeNotes.Count -gt 0) {
    Write-Host ""
    Write-Host "Scope could not be read from the install administration for $($scopeNotes.Count) plugin(s):" -ForegroundColor Yellow
    foreach ($t in $scopeNotes) { Write-Host "  $($t.Id) -- $($t.ScopeNote)" -ForegroundColor Yellow }
}
# Same place and same reason as the notes: a disagreement is a finding, so it is named before step 1.
if ($splitIds.Count -gt 0) {
    Write-Host ""
    Write-Host "$($splitIds.Count) plugin(s) have install records for this checkout that disagree on scope -- each scope below is updated, 'managed' never (#3049):" -ForegroundColor Yellow
    foreach ($s in $splitIds) { Write-Host "  $s" -ForegroundColor Yellow }
}

$marketplaces = [string[]]@($targets | ForEach-Object { $_.Marketplace } | Select-Object -Unique)
[array]::Sort($marketplaces, [System.StringComparer]::Ordinal)

if ($DryRun) {
    Write-Host ""
    Write-Host "-DryRun -- printing the commands this run would execute, none of them run:" -ForegroundColor Cyan
    foreach ($mp in $marketplaces) { Write-Host "  claude plugin marketplace update $mp" }
    # NOTHING IS APPENDED TO THESE LINES, not even the scope's provenance. -DryRun exists to be pasted
    # into a terminal, so a trailing '(from the install record)' would turn every line into one that
    # has to be edited first. The provenance that matters -- the administration failing to answer --
    # is the $scopeNotes block above, which is prose and does not pretend to be a command.
    # A held call (#5291) is printed as a comment, so a pasted block cannot run it.
    foreach ($t in ([object[]]$targets.ToArray() + [object[]]$siblings.ToArray())) {
        if (Test-CaseVariantOnly -Target $t) { Write-Host "  # claude plugin $($t.Verb) $($t.Id) --scope $($t.Scope) -- $caseHeldNote" }
        else {
            Write-Host "  claude plugin $($t.Verb) $($t.Id) --scope $($t.Scope)"
            # The same call once more from each second spelling of this checkout's path (#5411), as a
            # pasteable pair plus the way back to the checkout's own spelling.
            if ($t.Verb -eq 'update') {
                $cvDry = Get-CaseVariantRecords -Id $t.Id -Scope $t.Scope
                if ($cvDry.HasExact) {
                    foreach ($vp in @($cvDry.Variants)) {
                        Write-Host "  Set-Location -LiteralPath '$($vp -replace "'", "''")'"
                        Write-Host "  claude plugin update $($t.Id) --scope $($t.Scope)"
                        Write-Host "  Set-Location -LiteralPath '$($hereRoot -replace "'", "''")'"
                    }
                }
            }
        }
    }
    foreach ($t in $shadows) { Write-Host "  claude plugin $($t.Verb) $($t.Id) --scope $($t.Scope)" }
    if (@($targets | Where-Object { $_.Name -eq 'dkj-repo-workflow-bwj' }).Count -gt 0 -and -not $SkipScriptsPin) {
        Write-Host "  (then step 2b: move-scripts-pin, and a branch + ship-pr -HandOff for any Asana scripts pin it moves -- #4941)"
    }
    exit 0
}

# --- step 1: refresh each distinct marketplace clone, once ---------------------------------------

function Get-CloneHeadIfCurrent {
    <#
        The clone's HEAD sha where it equals the sha its origin's HEAD answers, else '' -- '' also for
        anything that cannot be read (no clone, no git, no network). INBOUND #3406: on Windows the refresh
        renames the clone directory, and a running Claude Code session holding it fails that rename with
        EBUSY -- measured with the clone already at origin's HEAD, so the run exited 1 under a receipt that
        read all current. Asked of origin itself, not of the clone's tracking ref, which the failed refresh
        never moved.
    #>
    param([Parameter(Mandatory = $true)][string]$CloneDir)
    if (-not (Test-Path -LiteralPath (Join-Path $CloneDir '.git') -PathType Container)) { return '' }
    $h = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $CloneDir, 'rev-parse', 'HEAD') -DiscardStderr
    if ($h.ExitCode -ne 0) { return '' }
    $head = (@($h.Output) -join "`n").Trim()
    $o = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $CloneDir, 'ls-remote', 'origin', 'HEAD') -DiscardStderr -TimeoutSeconds $NativeCaptureNetworkTimeoutSeconds
    # An unmeasured exit is not a yes: the refresh then stays the failure it was.
    if (-not (Test-NativeExitMeasured -Capture $o) -or $o.ExitCode -ne 0) { return '' }
    $remote = ((@($o.Output) -join "`n").Trim() -split '\s+')[0]
    if ($head -match '^[0-9a-f]{40}$' -and $head -eq $remote) { return $head }
    return ''
}

Write-Host ""
Write-Host "Step 1/3 -- refreshing the marketplace clone(s):" -ForegroundColor Cyan
$marketplaceFailures = 0
$marketplaceCurrent = 0
$userHome = Get-UserClaudeHome -UserHomeOverride $UserHomeOverride
$cloneRoot = if ($userHome) { Join-Path $userHome (Join-Path '.claude' (Join-Path 'plugins' 'marketplaces')) } else { '' }
foreach ($mp in $marketplaces) {
    Write-Host ""
    Write-Host "  claude plugin marketplace update $mp"
    $r = Invoke-NativeCapture -FilePath 'claude' -Arguments @('plugin', 'marketplace', 'update', $mp) -Utf8 -TimeoutSeconds $NativeCaptureNetworkTimeoutSeconds
    foreach ($line in @($r.Output)) { Write-Host "    $line" }
    if ($r.ExitCode -ne 0) {
        # A REFRESH THAT HAD NOTHING TO MOVE IS NOT A FAILURE (#3406): where the clone already sits at its
        # origin's HEAD, the run's answer to "is every update in" is yes, whatever the refresh exited with.
        $current = if ($cloneRoot) { Get-CloneHeadIfCurrent -CloneDir (Join-Path $cloneRoot $mp) } else { '' }
        if ($current) {
            $marketplaceCurrent++
            Write-Host "    WARNING ($(Get-NativeExitLabel -Capture $r)) -- but the clone is already at its origin's HEAD ($($current.Substring(0, 12))), so nothing was left to refresh" -ForegroundColor Yellow
            continue
        }
        $marketplaceFailures++
        # THE REASON IS COMPOSED RATHER THAN INTERPOLATED (issue #1931, audited under #2081), at this
        # line and at its twin in step 2. An unmeasurable exit code satisfies `-ne 0` and prints as
        # nothing, so a lost code read "FAILED (exit )" -- and this script is the one a reader runs
        # BECAUSE something already looked wrong, so a failure with no reason in it is the worst shape
        # here.
        #
        # IT IS STILL COUNTED AS A FAILURE, AND THAT IS THE ONE PLACE IN THIS AUDIT WHERE AN UNKNOWN IS
        # DELIBERATELY REPORTED AS A FAILURE. The reason is the direction of the question: this script
        # answers "did every update succeed", and for an updater the conservative answer to "I could not
        # tell" is no. The seven WRITES elsewhere in this audit are the opposite case -- there the
        # conservative answer is to stop claiming a failure, because a reader acting on one re-does a
        # write that may have landed. Here re-running is the remedy anyway, and it is idempotent.
        #
        # SAID PRECISELY BECAUSE THE FIRST WORDING OVERCLAIMED (caught in review): step 3's receipt
        # prints the versions actually installed, so it corrects what the CONSOLE says -- it does not
        # touch this script's own exit code, and a caller reading that still gets the conservative
        # verdict above.
        Write-Host "    FAILED ($(Get-NativeExitLabel -Capture $r))$(if ($r.TimedOut) { ' -- timed out' })" -ForegroundColor Red
        # EBUSY names its likely holder (#3406): a session with this marketplace loaded, this one included.
        if ((@($r.Output) -join "`n") -match 'EBUSY') {
            Write-Host "    the clone is locked (EBUSY) -- most likely by a running Claude Code session; close the others and rerun" -ForegroundColor Red
        }
    }
}

# --- step 2: update every plugin this checkout enables, each at its own scope ---------------------

Write-Host ""
Write-Host "Step 2/3 -- updating $($targets.Count) plugin(s), each at the scope it is installed at:" -ForegroundColor Cyan
$updateFailures = 0
# A CALL IS NOT A MOVE (issue #2728). `claude plugin update` exits 0 on a plugin that is already
# current, so the summary counted calls and a no-op run read "5 plugin(s) updated" under five lines of
# "is already at the latest version". The CLI's own sentence is the only per-call signal there is, so
# it is matched here; should the CLI reword it, the count falls back to the old reading (every clean
# call an update) rather than to a wrong "already current". Only the targets are counted -- the
# shadows have their own clause in the summary.
$alreadyCurrent = 0
$inShadows = $false

# A SENTENCE IS NOT A MOVE EITHER (#5095). The CLI judges "already at the latest version" against ANY
# record of the plugin, and a project record whose projectPath differs from this checkout's path only in
# letter case is left at its old version while the CLI answers that. Our own resolver compares paths
# case-insensitively, so it still finds that old record and runs the old copy. So after the loop below,
# the version this checkout actually resolves is read against the marketplace clone's, and a copy older
# than the clone is reported [STUCK] and counted as a failure. Where either version cannot be read, nothing
# is said (the script's degrade-silently style).
$resolveLibsLoaded = $false
try {
    . (Join-Path $PSScriptRoot '..\lib\plugin-payload-lib.ps1')
    . (Join-Path $PSScriptRoot '..\lib\plugin-tree-lib.ps1')
    $resolveLibsLoaded = $true
} catch { $resolveLibsLoaded = $false }
$pluginsRootArg = if ($UserHomeOverride -and $userHome) { Join-Path $userHome '.claude\plugins' } else { '' }

function Get-CloneVersion {
    # The plugin.json version the marketplace clone holds for one plugin, found through the same
    # Get-RepoPluginRoots plugin-versions.ps1 reads; '' when anything about it cannot be read.
    param([string]$Name, [string]$Marketplace)
    if (-not $resolveLibsLoaded -or -not $cloneRoot) { return '' }
    $dir = Join-Path $cloneRoot $Marketplace
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) { return '' }
    try {
        foreach ($r in @(Get-RepoPluginRoots -RepoRoot $dir -IncludeRemote)) {
            if ($r.Name -ne $Name -or -not $r.IsLocal) { continue }
            if (-not (Test-Path -LiteralPath $r.ManifestPath -PathType Leaf)) { return '' }
            $mj = Get-Content -LiteralPath $r.ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
            return [string]$mj.version
        }
    } catch { return '' }
    return ''
}

function Get-ResolvedVersion {
    # The version of the copy this checkout actually resolves (what a session or a script here runs).
    param([string]$Name, [string]$Marketplace)
    if (-not $resolveLibsLoaded) { return '' }
    try {
        $res = Get-PluginResolution -Plugin $Name -Marketplace $Marketplace -RepoRoot $repoRoot -PluginsRoot $pluginsRootArg
        if ($null -ne $res -and $res.Version) { return [string]$res.Version }
    } catch { return '' }
    return ''
}

function Compare-PluginVersion {
    # -1 / 0 / 1 for A against B, or $null when either is not a version.
    param([string]$A, [string]$B)
    $va = $null
    $vb = $null
    if (-not [version]::TryParse($A, [ref]$va) -or -not [version]::TryParse($B, [ref]$vb)) { return $null }
    return $va.CompareTo($vb)
}

$saidCurrent = @{}
$failedCalls = @{}
$heldCalls = @{}
$stuckNames = @{}
$stuckCount = 0
$variantRuns = New-Object System.Collections.Generic.List[object]
# ONE LOOP FOR ALL THREE: this checkout's other-scope records (#3049) and the path-less user-scope
# records beside a checkout record (#2459, see the blocks above $targets' skip report) go through the
# same call site as the targets, after them. They are the same question -- counted as update failures
# like any other call -- and one site is one audited bounded capture rather than three copies of it.
$firstSibling = if ($siblings.Count -gt 0) { $siblings[0] } else { $null }
$firstShadow = if ($shadows.Count -gt 0) { $shadows[0] } else { $null }
# .ToArray() on each, not @(): Windows PowerShell 5.1 hands a generic List back from @() unchanged, and
# List + List throws "argument types do not match" rather than concatenating.
foreach ($t in ([object[]]$targets.ToArray() + [object[]]$siblings.ToArray() + [object[]]$shadows.ToArray())) {
    if ($null -ne $firstSibling -and [object]::ReferenceEquals($t, $firstSibling)) {
        $inShadows = $true
        Write-Host ""
        Write-Host "  ...and $($siblings.Count) other record(s) for this checkout, at a second scope a session can load instead (#3049):" -ForegroundColor Cyan
    }
    if ($null -ne $firstShadow -and [object]::ReferenceEquals($t, $firstShadow)) {
        $inShadows = $true
        Write-Host ""
        Write-Host "  ...and $($shadows.Count) path-less user-scope record(s) beside this checkout's own, which a session can load instead (#2442):" -ForegroundColor Cyan
    }
    Write-Host ""
    Write-Host "  claude plugin $($t.Verb) $($t.Id) --scope $($t.Scope)"
    if (Test-CaseVariantOnly -Target $t) {
        Write-Host "    $caseHeldNote" -ForegroundColor Yellow
        $heldCalls["$($t.Id)|$($t.Scope)"] = $true
        # A target is judged by the second look below; a sibling has no second look, so its repair is
        # printed here and it counts as a failed update -- nothing moved it.
        if ($inShadows) {
            $updateFailures++
            $failedCalls["$($t.Id)|$($t.Scope)"] = $true
            Write-CaseVariantRepair -Id $t.Id -Scope $t.Scope -Paths @((Get-CaseVariantRecords -Id $t.Id -Scope $t.Scope).Variants)
        }
        continue
    }
    $r = Invoke-NativeCapture -FilePath 'claude' -Arguments @('plugin', $t.Verb, $t.Id, '--scope', $t.Scope) -Utf8 -TimeoutSeconds $NativeCaptureNetworkTimeoutSeconds
    foreach ($line in @($r.Output)) { Write-Host "    $line" }
    if ($r.ExitCode -ne 0) {
        $updateFailures++
        $failedCalls["$($t.Id)|$($t.Scope)"] = $true
        Write-Host "    FAILED ($(Get-NativeExitLabel -Capture $r))$(if ($r.TimedOut) { ' -- timed out' })" -ForegroundColor Red
    } elseif ($t.Verb -eq 'update' -and -not $inShadows -and (@($r.Output) -join "`n") -match 'already at the latest version') {
        $alreadyCurrent++
        $saidCurrent["$($t.Id)|$($t.Scope)"] = $true
    }

    # A SECOND SPELLING OF THIS CHECKOUT'S PATH IS A SECOND RECORD THE CLI MOVES ONLY FROM THAT SPELLING (#5411).
    # Where a plugin has a record spelled exactly like this checkout AND one differing only in letter case, the
    # call above moved the exact record alone (the CLI matches the working directory case-sensitively) and the
    # variant stayed on the old version -- a session started from that spelling loads it -- while the run ended
    # "0 failed" (measured December 28, 2026, v8.21.0 -> v8.22.0). So the same call runs once per variant, with
    # the working directory set to it. The variant-only case (#5291) never reaches here: it was held above.
    if ($t.Verb -eq 'update') {
        $cvRun = Get-CaseVariantRecords -Id $t.Id -Scope $t.Scope
        if ($cvRun.HasExact) {
            foreach ($vp in @($cvRun.Variants)) {
                Write-Host "  claude plugin update $($t.Id) --scope $($t.Scope)  (from '$vp', a second spelling of this checkout's path, #5411)"
                $vr = $null
                Push-Location -LiteralPath $vp
                try {
                    $vr = Invoke-NativeCapture -FilePath 'claude' -Arguments @('plugin', 'update', $t.Id, '--scope', $t.Scope) -Utf8 -TimeoutSeconds $NativeCaptureNetworkTimeoutSeconds
                } finally {
                    Pop-Location
                }
                foreach ($line in @($vr.Output)) { Write-Host "    $line" }
                $vFailed = ($vr.ExitCode -ne 0)
                if ($vFailed) {
                    $updateFailures++
                    $failedCalls["$($t.Id)|$($t.Scope)"] = $true
                    Write-Host "    FAILED ($(Get-NativeExitLabel -Capture $vr))$(if ($vr.TimedOut) { ' -- timed out' })" -ForegroundColor Red
                }
                $variantRuns.Add([pscustomobject]@{ Id = $t.Id; Scope = $t.Scope; Path = $vp; Failed = $vFailed })
            }
        }
    }
}

# --- step 2, variant look: is each second-spelling record now level with the clone? (#5411) -------
# The administration is read again, because the calls above rewrote it. A call that FAILED is already
# counted; a version that cannot be read is not said (the script's degrade-silently style).
if ($variantRuns.Count -gt 0) {
    $installNow = Get-InstallRecord -RepoRoot $repoRoot -UserHomeOverride $UserHomeOverride
    foreach ($vrun in $variantRuns.ToArray()) {
        if ($vrun.Failed) { continue }
        if ($null -eq $installNow -or -not $installNow.Readable -or $null -eq $installNow.RecordsById -or -not $installNow.RecordsById.ContainsKey($vrun.Id)) { continue }
        $at = $vrun.Id.LastIndexOf('@')
        if ($at -lt 1) { continue }
        $vName = $vrun.Id.Substring(0, $at)
        $vMp = $vrun.Id.Substring($at + 1)
        $vClone = Get-CloneVersion -Name $vName -Marketplace $vMp
        if (-not $vClone) { continue }
        foreach ($rec in @(@($installNow.RecordsById[$vrun.Id]) | Where-Object { [string]$_.Scope -ieq $vrun.Scope -and ([string]$_.ProjectPath).TrimEnd('\', '/') -ceq $vrun.Path })) {
            $vHeld = [string]$rec.Version
            if (-not $vHeld) { continue }
            $vCmp = Compare-PluginVersion -A $vHeld -B $vClone
            if ($null -eq $vCmp -or $vCmp -ge 0) { continue }
            $stuckCount++
            Write-Host ""
            Write-Host "  [STUCK] $($vrun.Id): the record spelled '$($vrun.Path)' holds v$vHeld, the marketplace clone holds v$vClone (#5411)." -ForegroundColor Red
            Write-CaseVariantRepair -Id $vrun.Id -Scope $vrun.Scope -Paths @($vrun.Path)
        }
    }
}

# --- step 2, second look: does the copy this checkout resolves match the clone? (#5095) ------------
foreach ($t in $targets.ToArray()) {
    if ($t.Verb -ne 'update' -or $failedCalls.ContainsKey("$($t.Id)|$($t.Scope)")) { continue }
    $held = $heldCalls.ContainsKey("$($t.Id)|$($t.Scope)")
    $cloneVer = Get-CloneVersion -Name $t.Name -Marketplace $t.Marketplace
    $resolvedVer = if ($cloneVer) { Get-ResolvedVersion -Name $t.Name -Marketplace $t.Marketplace } else { '' }
    $cmp = if ($cloneVer -and $resolvedVer) { Compare-PluginVersion -A $resolvedVer -B $cloneVer } else { $null }
    # A HELD CALL (#5291) is judged here rather than left silent: current is counted as current, and a
    # version that cannot be read is the updater's conservative "no" -- nothing moved it.
    if ($null -eq $cmp -and -not $held) { continue }
    if ($null -ne $cmp -and $cmp -ge 0) {
        if ($held) { $alreadyCurrent++ }
        continue
    }
    if ($saidCurrent.ContainsKey("$($t.Id)|$($t.Scope)")) { $alreadyCurrent-- }
    if ($stuckNames.ContainsKey($t.Name)) { continue }
    $stuckNames[$t.Name] = $true
    $stuckCount++
    Write-Host ""
    if ($null -eq $cmp) {
        Write-Host "  [STUCK] $($t.Id): the update was not run (see above), and the version this checkout resolves could not be read against the clone's (#5291)." -ForegroundColor Red
    } elseif ($held) {
        Write-Host "  [STUCK] $($t.Id): this checkout resolves v$resolvedVer, the marketplace clone holds v$cloneVer -- the update was not run, see above (#5291)." -ForegroundColor Red
    } else {
        Write-Host "  [STUCK] $($t.Id): this checkout resolves v$resolvedVer, the marketplace clone holds v$cloneVer -- the CLI's update did not move this checkout's record (#5095)." -ForegroundColor Red
    }
    # THE UNINSTALL RUNS FROM THE RECORD'S OWN SPELLING (#5267). The CLI matches a record against the
    # working directory case-sensitively, so run from this checkout's spelling it refuses ("installed in
    # user scope, not project") and the install beside it adds a SECOND record -- measured December 18,
    # 2026. Run from the record's spelling it removes exactly the stale record, and also empties
    # enabledPlugins in the committed .claude/settings.json (the same folder on Windows), so the repair
    # restores that file before the reinstall. Where no record differs only in case, the plain pair stands.
    $casePaths = @((Get-CaseVariantRecords -Id $t.Id -Scope $t.Scope).Variants)
    if ($casePaths.Count -gt 0) {
        Write-CaseVariantRepair -Id $t.Id -Scope $t.Scope -Paths $casePaths
    } else {
        Write-Host "    A project record whose projectPath differs from this checkout's path only in letter case is the measured cause. Reinstall it at its own scope, run in this checkout:" -ForegroundColor Red
        Write-Host "      claude plugin uninstall $($t.Id) --scope $($t.Scope)" -ForegroundColor Red
        Write-Host "      claude plugin install $($t.Id) --scope $($t.Scope)" -ForegroundColor Red
    }
}

# --- step 2b: a bwj store's Asana scripts pin follows the update (issue #4941) ---------------------

function Set-PinBranchDocument {
    <#
        Fills the branch document new-branch just wrote, for a pin move nobody typed: a PLAN paragraph, the
        CREATE and TEST steps resolved, and the DEPLOY tiers scored (the first at 1 with its reason, every
        other one N/A). Only the four phases are touched; the guidance above PLAN stays byte for byte, and
        the file keeps its own line endings. Where a repo's scaffold has a shape this does not know, its
        open-pr refuses the document and the run reports the parked branch rather than guessing.
    #>
    param([string]$Path, [string]$Version, [string[]]$Moved)
    # A full URL: in a store repo a bare '#4941' would link to that repo's own issue (code review).
    $IssueUrl = 'https://github.com/DKJ-Solutions/dkj-marketplace/issues/4941'
    $raw = [System.IO.File]::ReadAllText($Path)
    $nl = if ($raw -match "`r`n") { "`r`n" } else { "`n" }
    $lines = $raw -split "`r?`n"
    $files = ($Moved | ForEach-Object { '`' + $_ + '`' }) -join ', '
    $out = New-Object System.Collections.Generic.List[string]
    $section = ''
    $scored = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $l = $lines[$i]
        if ($l -match '^### (PLAN|CREATE|TEST|DEPLOY)\b') {
            $section = $Matches[1]
            $out.Add($l)
            if ($section -eq 'PLAN') {
                $out.Add('')
                $out.Add("Opened by update-plugins ([#4941]($IssueUrl)): the plugin update moved dkj-repo-workflow-bwj to v$Version, and the")
                $out.Add('placed Asana workflows still checked the shared scripts out at an older release. A pin-only change:')
                $out.Add('the wording it brings to Asana is that of a release already shipped, so it merges on green.')
            } elseif ($section -eq 'TEST') {
                $out.Add('')
                $out.Add('- [x] A pin line only: the gates in open-pr and the required CI check are its test.')
            }
            continue
        }
        if ($section -eq 'CREATE' -and $l -match '^- \[ \]') {
            $out.Add("- [x] move-scripts-pin moved the shared-scripts pin to v$Version in $files.")
            continue
        }
        if ($section -eq 'DEPLOY' -and $l -match '^\*\*Score:\*\*\s*$') {
            if (-not $scored) {
                $out.Add("The Asana workflows check the shared scripts out at v$Version, the release this repo's plugins run, so")
                $out.Add('the messages they post on an Asana task use that release''s wording.')
                $out.Add('')
                $out.Add('**Score:** 1')
                $scored = $true
            } else {
                $out.Add('N/A')
                $out.Add('')
                $out.Add('**Score:** N/A')
            }
            continue
        }
        $out.Add($l)
    }
    $enc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, ($out -join $nl), $enc)
}

$PinOriginPattern = '^(https://github\.com/|git@github\.com:|ssh://git@github\.com/)(DKJ-Solutions|BWJ-Development)/[A-Za-z0-9._-]+?(\.git)?/?$'

function Get-PinBranchPrs {
    <#
        The PRs GitHub holds for head $Name in origin's repo, any state (#5001): an array of objects with
        number and state, or $null where GitHub could not be asked or its answer could not be read.
    #>
    param([string]$Origin, [string]$Name)
    $slug = [regex]::Match($Origin, '(DKJ-Solutions|BWJ-Development)/([A-Za-z0-9._-]+?)(\.git)?/?$')
    if (-not $slug.Success) { return $null }
    $repoSlug = "$($slug.Groups[1].Value)/$($slug.Groups[2].Value)"
    $prRead = Invoke-NativeCapture -FilePath 'gh' -Arguments @('pr', 'list', '--repo', $repoSlug, '--head', $Name, '--state', 'all', '--json', 'number,state', '--limit', '20') -DiscardStderr -TimeoutSeconds $NativeCaptureNetworkTimeoutSeconds
    if (-not ((Test-NativeExitMeasured -Capture $prRead) -and $prRead.ExitCode -eq 0)) { return $null }
    try {
        $parsed = (@($prRead.Output) -join "`n") | ConvertFrom-Json
        return ,@(foreach ($p in $parsed) { $p })
    } catch { return $null }
}

# A pin branch on origin without a PR is IN FLIGHT for this long (#5399): new-branch pushes it first, and ship-pr
# opens the PR only after the full local gates, measured at over two minutes. Generous, because a slow machine
# only has to outlast it once, and a branch that really was abandoned is still reported by the next run after it.
$PinBranchInFlightMinutes = 30

function Get-OriginBranchAgeMinutes {
    <#
        The age in minutes of the tip of $Name on origin, off its commit date (#5399), or $null where that could
        not be read. $LsRemote is the output of the ls-remote that found the branch. The tip is another run's
        commit, so it is fetched before its date is read.
    #>
    param([string]$Path, [string]$Name, [object[]]$LsRemote)
    $sha = ''
    foreach ($l in $LsRemote) { if ("$l" -match '^([0-9a-f]{40,64})\s+refs/heads/(.+?)\s*$' -and $Matches[2] -ceq $Name) { $sha = $Matches[1] } }
    if (-not $sha) { return $null }
    $fetch = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $Path, 'fetch', '--quiet', '--no-tags', 'origin', "refs/heads/$Name") -DiscardStderr -TimeoutSeconds $NativeCaptureNetworkTimeoutSeconds
    if (-not ((Test-NativeExitMeasured -Capture $fetch) -and $fetch.ExitCode -eq 0)) { return $null }
    $stamp = Get-GitLine -Path $Path -GitArgs @('show', '-s', '--format=%ct', $sha)
    if ($stamp -notmatch '^\d+$') { return $null }
    return ([DateTimeOffset]::UtcNow.ToUnixTimeSeconds() - [long]$stamp) / 60
}

function Invoke-ScriptsPinStep {
    <#
        THE PIN FOLLOWS THE RELEASE WITHOUT A PERSON (issue #4941, recurrence of #4829). A store's placed
        Asana workflows check the shared scripts out at 'ref: <sha> # vX.Y.Z', and Dependabot cannot move a
        'with: ref:' input. #4833 made a stale pin visible at session start and one command to move, and it
        was still left behind: the line sat among a dozen others. So the update that moves the plugin now
        moves the pin as well, and ships it as a PR that merges on green -- the route the owner chose on
        #4941: the pin brings in nothing that a release this checkout already runs has not shipped, so
        there is nothing new for anyone to judge by eye.

        ONLY A STORE OF THE TWO ORGANISATIONS (security review). Shipping runs the repo's own gates and
        pushes a PR under this account, so a fork or a clone of somebody else's repo is never shipped to:
        origin must be github.com/DKJ-Solutions/... or github.com/BWJ-Development/... ($PinOriginPattern).

        Returns the outcome: 'none' (nothing to move), 'left', 'skipped', 'warned' (a read failed, nothing
        written), 'shipped', or 'failed' -- only the last counts against this run's exit code.

        Bounded the way #1890 bounds this script: it writes only in this checkout, and only from a clean
        trunk. A checkout on a branch or with tracked changes is told the command and left alone. [LEFT]
        (a workflow differing from its template beyond the pin) is reported, never -TakeTemplate'd: taking
        that difference is the maintainer's call, exactly as move-scripts-pin says.

        FETCH FIRST (#5269). The probe reads the working tree, so a trunk behind origin judged a move origin
        already carried and the step then failed on the branch that move had left. Before the probe the trunk
        is fast-forwarded (Invoke-TrunkFastForward): fast-forwarded or current -> judge; origin unreachable ->
        'warned', nothing written; on the trunk but dirty or diverged -> 'skipped', not judged on a stale
        tree; off the trunk, or no origin/<trunk> to sync from -> unchanged (the later checks speak).
    #>
    param([object]$Bwj)
    Write-Host ""
    Write-Host "Step 2b -- the Asana workflows' scripts pin (dkj-repo-workflow-bwj, #4941):" -ForegroundColor Cyan
    if ($SkipScriptsPin) { Write-Host "  skipped -- -SkipScriptsPin."; return 'skipped' }
    if ($updateFailures -gt 0) { Write-Host "  skipped -- a plugin update above failed, so the pin target may be the old release." -ForegroundColor Yellow; return 'skipped' }
    # THE PIN TARGET IS THE CLONE'S RELEASE, NEVER THE RESOLVED COPY'S OWN (#5095). move-scripts-pin defaults
    # to its own plugin.json version, so a stale resolved copy reported "already pinned" at the old release
    # under a green line. The clone's version is passed as -Version, and a resolved copy that disagrees with
    # the clone is not run at all. Where the clone's version cannot be read, today's behaviour stands.
    if ($stuckNames.ContainsKey($Bwj.Name)) { Write-Host "  skipped -- the installed $($Bwj.Name) is stuck behind the clone (see [STUCK] above, #5095)." -ForegroundColor Yellow; return 'skipped' }
    $cloneVer = Get-CloneVersion -Name $Bwj.Name -Marketplace $Bwj.Marketplace
    if ($cloneVer) {
        $resolvedVer = Get-ResolvedVersion -Name $Bwj.Name -Marketplace $Bwj.Marketplace
        if ($resolvedVer -and $resolvedVer -ne $cloneVer) {
            Write-Host "  not run -- this checkout resolves $($Bwj.Name) v$resolvedVer but the marketplace clone holds v$cloneVer, and step 2b does not run a stale copy of move-scripts-pin (#5095). Nothing written." -ForegroundColor Yellow
            return 'warned'
        }
    }

    # A PIN BRANCH WHOSE PR ALREADY MERGED IS LEFT, NOT FINISHED (#5270). A checkout still standing on
    # fix/asana-scripts-pin-* after its PR merged was told the off-trunk route ("on a branch, then ship it
    # through the PR"), and following it pushed the merged-and-deleted branch back to origin. So that one
    # case is asked of GitHub before the probe -- which would read the branch's own tree, not the trunk's --
    # and gets the way back instead. Any other answer, an unanswered one included, falls through unchanged.
    $here = Get-GitLine -Path $repoRoot -GitArgs @('branch', '--show-current')
    if ($here -match '^fix/asana-scripts-pin-') {
        $hereOrigin = Get-GitLine -Path $repoRoot -GitArgs @('config', '--get', 'remote.origin.url')
        $herePrs = if ($hereOrigin -match $PinOriginPattern) { Get-PinBranchPrs -Origin $hereOrigin -Name $here } else { $null }
        $hereMerged = @(@($herePrs) | Where-Object { $_ -and $_.state -eq 'MERGED' })
        if ($hereMerged.Count -gt 0) {
            $hereTrunk = (Get-GitLine -Path $repoRoot -GitArgs @('symbolic-ref', '--quiet', '--short', 'refs/remotes/origin/HEAD')) -replace '^origin/', ''
            if (-not $hereTrunk) { $hereTrunk = '<trunk>' }
            Write-Host "  not moved -- the checkout is still on '$here', whose PR #$($hereMerged[0].number) already merged. Do not ship it again: that pushes the deleted branch back to origin (#5270)." -ForegroundColor Yellow
            Write-Host "    Go back: git checkout $hereTrunk, then prune-merged.ps1 to drop the merged branch, and run this again." -ForegroundColor Yellow
            return 'skipped'
        }
    }

    $pinScript = $PinScriptOverride
    if (-not $pinScript) {
        try {
            . (Join-Path $PSScriptRoot '..\lib\plugin-payload-lib.ps1')
            $pinScript = Resolve-PluginScript -RelativePath 'scripts\task\move-scripts-pin.ps1' -Plugin $Bwj.Name -Marketplace $Bwj.Marketplace -RepoRoot $repoRoot -PluginsRoot $pluginsRootArg
        } catch {
            Write-Host "  could not find move-scripts-pin in the installed $($Bwj.Name) -- nothing moved: $(Format-SafeProseToken -Value $_.Exception.Message)" -ForegroundColor Yellow
            return 'warned'
        }
    }
    # THE TRUNK IS BROUGHT UP TO ORIGIN BEFORE THE PIN IS JUDGED (#5269). move-scripts-pin reads the working
    # tree, so a trunk behind origin reported "pin moved" for a move origin already carried, then the step
    # failed on the branch that move had left behind. Only a trunk checkout of one of the two organisations
    # is fetched (the origin check below says why anything else is not moved); a checkout off its trunk
    # keeps today's path, and an origin with no remote-tracking trunk ref has nothing to sync from.
    $ffBranch = Get-GitLine -Path $repoRoot -GitArgs @('branch', '--show-current')
    $ffOrigin = Get-GitLine -Path $repoRoot -GitArgs @('config', '--get', 'remote.origin.url')
    if ($ffBranch -and $ffOrigin -match $PinOriginPattern) {
        if (Test-ClaudeDirDirty -Path $repoRoot) { [void](Restore-NoMeaningClaudeChange -Path $repoRoot) }
        $ff = Invoke-TrunkFastForward -RepoRoot $repoRoot -TimeoutSeconds $NativeCaptureNetworkTimeoutSeconds
        $onTrunk = $ff.Trunk -and ($ffBranch -eq $ff.Trunk)
        if ($ff.Outcome -eq 'synced') {
            Write-Host "  trunk '$($ff.Trunk)' fast-forwarded by $($ff.Behind) commit(s) to origin before the pin is judged (#5269)."
        } elseif ($ff.Outcome -eq 'failed') {
            Write-Host "  the pin is not judged -- origin could not be fetched ($(Format-SafeProseToken -Value $ff.Detail)), and a stale trunk would report a move origin may already carry (#5269). Nothing written." -ForegroundColor Yellow
            return 'warned'
        } elseif ($ff.Outcome -eq 'skipped' -and $onTrunk -and $ff.Detail -match '^(uncommitted changes|diverged)') {
            Write-Host "  the pin is not judged -- the trunk is behind origin and cannot be fast-forwarded ($(Format-SafeProseToken -Value $ff.Detail)); a stale tree would report a move origin may already carry (#5269). Nothing written." -ForegroundColor Yellow
            return 'skipped'
        }
    }
    $pinArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $pinScript, '-RepoRoot', $repoRoot)
    if ($cloneVer) { $pinArgs += @('-Version', $cloneVer) }
    $probe = Invoke-NativeCapture -FilePath 'powershell' -Arguments ($pinArgs + '-DryRun') -Utf8 -TimeoutSeconds $NativeCaptureNetworkTimeoutSeconds
    foreach ($line in @($probe.Output)) { Write-Host "  $line" }
    $would = @(@($probe.Output) | ForEach-Object { "$_" } | Where-Object { $_ -match '\[WOULD\]' })
    if ($probe.ExitCode -eq 1 -or ($probe.ExitCode -ne 0 -and $probe.ExitCode -ne 2)) {
        Write-Host "  move-scripts-pin could not judge the pin ($(Get-NativeExitLabel -Capture $probe)) -- nothing written; the session check reports it again." -ForegroundColor Yellow
        return 'warned'
    }
    if ($would.Count -eq 0) { return $(if ($probe.ExitCode -eq 2) { 'left' } else { 'none' }) }
    $vm = [regex]::Match(($would -join "`n"), '-> v(\d+\.\d+\.\d+)')
    if (-not $vm.Success) { Write-Host "  could not read the target release off move-scripts-pin's output -- nothing written." -ForegroundColor Yellow; return 'warned' }
    $version = $vm.Groups[1].Value
    $manual = "move-scripts-pin.ps1 on a branch in $repoRoot, then ship it through the PR"

    # A CLEAN TRUNK, or nothing is written: a mid-work branch is never touched (#1890), and a tracked
    # change would ride along into a PR nobody wrote. A .claude/ rewrite that changes no meaning (this
    # run's own step 2, #3979) is restored first rather than counted as a change.
    $branch = Get-GitLine -Path $repoRoot -GitArgs @('branch', '--show-current')
    $trunk = (Get-GitLine -Path $repoRoot -GitArgs @('symbolic-ref', '--quiet', '--short', 'refs/remotes/origin/HEAD')) -replace '^origin/', ''
    if (-not $trunk -or $branch -ne $trunk) {
        Write-Host "  not moved -- the checkout is not on its trunk$(if ($trunk) { " '$trunk'" }). Run $manual." -ForegroundColor Yellow
        return 'skipped'
    }
    if (Test-ClaudeDirDirty -Path $repoRoot) { [void](Restore-NoMeaningClaudeChange -Path $repoRoot) }
    $st = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $repoRoot, 'status', '--porcelain', '--untracked-files=no') -DiscardStderr
    if ($st.ExitCode -ne 0 -or @(@($st.Output) | Where-Object { "$_".Trim() }).Count -gt 0) {
        Write-Host "  not moved -- the trunk has uncommitted tracked changes (or git could not say). Run $manual." -ForegroundColor Yellow
        return 'skipped'
    }
    # The CONFIGURED url, not 'remote get-url', which applies url.<x>.insteadOf: who the repo is, as written.
    $origin = Get-GitLine -Path $repoRoot -GitArgs @('config', '--get', 'remote.origin.url')
    if ($origin -notmatch $PinOriginPattern) {
        Write-Host "  not moved -- origin is not a DKJ-Solutions or BWJ-Development repo on github.com, so nothing is pushed there. Run $manual." -ForegroundColor Yellow
        return 'skipped'
    }
    $name = "fix/asana-scripts-pin-$($version -replace '\.', '-')"
    $local = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $repoRoot, 'rev-parse', '--verify', '--quiet', "refs/heads/$name") -DiscardStderr
    $remote = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $repoRoot, 'ls-remote', '--heads', 'origin', $name) -DiscardStderr -TimeoutSeconds $NativeCaptureNetworkTimeoutSeconds
    # Only a POSITIVE measured 0 rules a remote branch out: an origin that did not answer is not asked again
    # by cutting one (#2081).
    if (-not ((Test-NativeExitMeasured -Capture $remote) -and $remote.ExitCode -eq 0)) {
        Write-Host "  not moved -- origin could not be asked whether '$name' exists ($(Get-NativeExitLabel -Capture $remote)). Re-run when it answers." -ForegroundColor Yellow
        return 'skipped'
    }
    if ($local.ExitCode -eq 0 -or @(@($remote.Output) | Where-Object { "$_".Trim() }).Count -gt 0) {
        # A BRANCH IS NOT A PR (#5001). A run that parked the branch and stopped before ship-pr leaves the
        # name behind with no PR at all, and 'likely still open' then sent every later run past it while
        # the pin stayed behind under a clean receipt. So GitHub is asked which it is before a line is chosen.
        $prs = Get-PinBranchPrs -Origin $origin -Name $name
        if ($null -eq $prs) {
            Write-Host "  not moved -- '$name' already exists, and GitHub could not be asked whether it has a PR. Re-run when it answers." -ForegroundColor Yellow
            return 'skipped'
        }
        $open = @($prs | Where-Object { $_.state -eq 'OPEN' })
        if ($open.Count -gt 0) {
            Write-Host "  not moved -- '$name' already exists, and its PR #$($open[0].number) is still open." -ForegroundColor Yellow
            return 'skipped'
        }
        $merged = @($prs | Where-Object { $_.state -eq 'MERGED' })
        if ($merged.Count -gt 0) {
            Write-Host "  FAILED -- '$name' already exists and its PR #$($merged[0].number) merged, yet the pin still reads behind. Look at that branch before running this again." -ForegroundColor Red
            return 'failed'
        }
        $closed = @($prs | Where-Object { $_.state -eq 'CLOSED' })
        # NO PR YET IS NOT NO PR EVER (#5399). Every machine is told to update right after a release, so another
        # run may be between its push and its PR, and telling this reader to ship or delete that branch damages
        # it. Only where the branch is NOT in this checkout: a local copy means an earlier run here parked it.
        # An age that cannot be read, or a tip dated further in the future than clock skew explains, stays FAILED.
        if ($closed.Count -eq 0 -and $local.ExitCode -ne 0) {
            $age = Get-OriginBranchAgeMinutes -Path $repoRoot -Name $name -LsRemote @($remote.Output)
            if ($null -ne $age -and [math]::Abs($age) -lt $PinBranchInFlightMinutes) {
                Write-Host "  not moved -- '$name' was pushed to origin $([math]::Max(0, [math]::Floor($age))) minute(s) ago and has no PR yet: another run is probably shipping this pin now (#5399). Leave that branch alone, and re-run this after $PinBranchInFlightMinutes minutes to check." -ForegroundColor Yellow
                return 'skipped'
            }
        }
        $why = if ($closed.Count -gt 0) { "its PR #$($closed[0].number) was closed unmerged" } else { 'it has no PR at all' }
        Write-Host "  FAILED -- '$name' already exists, but $why (#5001): an earlier run parked it and never shipped, so the pin is still behind." -ForegroundColor Red
        Write-Host "    Finish it: git checkout $name, then ship-pr -HandOff -NoResolves. If the branch holds no pin move, delete it on origin and run this again." -ForegroundColor Red
        return 'failed'
    }

    $prevProj = $env:CLAUDE_PROJECT_DIR
    $env:CLAUDE_PROJECT_DIR = $repoRoot
    Push-Location -LiteralPath $repoRoot
    try {
        $newBranch = if ($NewBranchScriptOverride) { $NewBranchScriptOverride } else { Join-Path $PSScriptRoot 'new-branch.ps1' }
        Write-Host "  opening $name"
        & powershell -NoProfile -ExecutionPolicy Bypass -File $newBranch -Name $name -Title "Asana workflows: shared scripts pin moved to v$version" -RepoRoot $repoRoot | ForEach-Object { Write-Host "    $_" }
        if ($LASTEXITCODE -ne 0) { Write-Host "  FAILED -- new-branch exited $LASTEXITCODE; nothing was moved." -ForegroundColor Red; return 'failed' }
        $doc = Get-GitLine -Path $repoRoot -GitArgs @('diff-tree', '--no-commit-id', '--name-only', '-r', 'HEAD')

        # 'Continue' for this one call: under the script's 'Stop', a stderr line from the child would throw
        # out of the step with the checkout on the new branch (code review).
        $eap = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            $moveOut = @(& powershell @pinArgs 2>&1 | ForEach-Object { "$_" })
            $moveCode = $LASTEXITCODE
        } finally { $ErrorActionPreference = $eap }
        foreach ($line in $moveOut) { Write-Host "    $line" }
        $moved = @($moveOut | ForEach-Object { [regex]::Match($_, '\[MOVED\]\s+(\S+)') } | Where-Object { $_.Success } | ForEach-Object { $_.Groups[1].Value })
        if (($moveCode -ne 0 -and $moveCode -ne 2) -or $moved.Count -eq 0) {
            Write-Host "  FAILED -- move-scripts-pin moved nothing on $name (exit $moveCode); the checkout is still on $name, which is parked on origin. Finish it by hand: $manual." -ForegroundColor Red
            return 'failed'
        }
        if (-not $doc -or -not (Test-Path -LiteralPath (Join-Path $repoRoot $doc) -PathType Leaf)) {
            Write-Host "  FAILED -- could not find the branch document new-branch wrote on $name; the pin is moved but uncommitted, and the checkout is still on $name." -ForegroundColor Red
            return 'failed'
        }
        Set-PinBranchDocument -Path (Join-Path $repoRoot $doc) -Version $version -Moved $moved
        $add = Invoke-NativeCapture -FilePath 'git' -Arguments (@('-C', $repoRoot, 'add', '--', $doc) + $moved) -DiscardStderr
        $commit = Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $repoRoot, 'commit', '-q', '-m', "fix: move the Asana workflows' scripts pin to v$version") -DiscardStderr
        if ($add.ExitCode -ne 0 -or $commit.ExitCode -ne 0) {
            Write-Host "  FAILED -- could not commit the pin move on $name; the checkout is still on $name. Finish it by hand: $manual." -ForegroundColor Red
            return 'failed'
        }

        # -HandOff: once the PR is armed and the checkout is back on the trunk, merge-on-green merges it
        # and fold-on-merge folds it, so this run does not sit through the store's CI (#4355).
        $ship = if ($ShipScriptOverride) { $ShipScriptOverride } else { Join-Path $PSScriptRoot '..\release\ship-pr.ps1' }
        Write-Host "  shipping $name (ship-pr -HandOff -NoResolves)"
        & powershell -NoProfile -ExecutionPolicy Bypass -File $ship -HandOff -NoResolves | ForEach-Object { Write-Host "    $_" }
        if ($LASTEXITCODE -ne 0) {
            Write-Host "  FAILED -- ship-pr exited $LASTEXITCODE; the pin move is committed on $name. Finish it with ship-pr in that checkout." -ForegroundColor Red
            return 'failed'
        }
        Write-Host "  shipped -- the pin moves to v$version once the PR's required check is green." -ForegroundColor Green
        return 'shipped'
    } finally {
        Pop-Location
        if ($null -eq $prevProj) { Remove-Item Env:\CLAUDE_PROJECT_DIR -ErrorAction SilentlyContinue }
        else { $env:CLAUDE_PROJECT_DIR = $prevProj }
    }
}

$pinOutcome = ''
$bwjTarget = @($targets | Where-Object { $_.Name -eq 'dkj-repo-workflow-bwj' } | Select-Object -First 1)
if ($bwjTarget.Count -gt 0) { $pinOutcome = Invoke-ScriptsPinStep -Bwj $bwjTarget[0] }

# --- step 3: the receipt -- plugin-versions.ps1, as a CHILD PROCESS ------------------------------
# Never dot-sourced: it ends in `exit 0` on every path, and dot-sourcing it would exit this script
# too. Start-Process -NoNewWindow -Wait is the pattern gate-lib.ps1 already uses for exactly this
# reason (live, coloured child output on the caller's own console rather than a buffered pipe).

Write-Host ""
Write-Host "Step 3/3 -- receipt:" -ForegroundColor Cyan
$receiptPath = if ($ReceiptScriptOverride) { $ReceiptScriptOverride } else { Join-Path $PSScriptRoot 'plugin-versions.ps1' }
$receiptArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $receiptPath + '"'))
if ($RootOverride) { $receiptArgs += @('-RootOverride', ('"' + $RootOverride + '"')) }
if ($UserHomeOverride) { $receiptArgs += @('-UserHomeOverride', ('"' + $UserHomeOverride + '"')) }
Start-Process -FilePath 'powershell' -ArgumentList $receiptArgs -NoNewWindow -Wait -WorkingDirectory (Get-Location).Path | Out-Null

Write-Host ""
$pinFailures = if ($pinOutcome -eq 'failed') { 1 } else { 0 }
$totalFailures = $marketplaceFailures + $updateFailures + $pinFailures + $stuckCount
if ($totalFailures -eq 0) {
    $extras = @()
    if ($siblings.Count -gt 0) { $extras += "$($siblings.Count) other-scope record(s) for this checkout" }
    if ($shadows.Count -gt 0) { $extras += "$($shadows.Count) path-less user-scope record(s)" }
    $shadowText = if ($extras.Count -gt 0) { " (plus $($extras -join ', '))" } else { '' }
    $installed = @($targets | Where-Object { $_.Verb -eq 'install' }).Count
    $installText = if ($installed -gt 0) { ", $installed installed into this checkout (it had no install record)" } else { '' }
    $currentText = if ($alreadyCurrent -gt 0) { ", $alreadyCurrent already at the latest version" } else { '' }
    $retiredText = if ($retiredIds.Count -gt 0) { ", $($retiredIds.Count) retired id(s) skipped" } else { '' }
    $mpCurrentText = if ($marketplaceCurrent -gt 0) { " ($marketplaceCurrent of them already current after a failed refresh)" } else { '' }
    $pinText = switch ($pinOutcome) {
        'shipped' { ', the Asana scripts pin moved and shipped' }
        'left'    { ', an Asana workflow left for the maintainer' }
        'skipped' { ', the Asana scripts pin not moved (see step 2b)' }
        'warned'  { ', the Asana scripts pin not judged (see step 2b)' }
        default   { '' }
    }
    Write-Host "update-plugins: $($marketplaces.Count) marketplace(s) refreshed$mpCurrentText,$($targets.Count - $installed - $alreadyCurrent) plugin(s) updated$shadowText$currentText$installText$retiredText$pinText, 0 failed." -ForegroundColor Green
    exit 0
}
$stuckText = if ($stuckCount -gt 0) { ", $stuckCount plugin record(s) still behind the clone after the update (see [STUCK])" } else { '' }
$pinFailText = if ($pinFailures -gt 0) { ', the Asana scripts pin move failed' } else { '' }
Write-Host "update-plugins: $marketplaceFailures marketplace refresh(es) failed, $updateFailures plugin update(s) failed$pinFailText$stuckText -- see FAILED lines above." -ForegroundColor Red
exit 1
