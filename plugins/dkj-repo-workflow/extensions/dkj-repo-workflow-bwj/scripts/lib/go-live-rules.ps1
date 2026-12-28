<#
.SYNOPSIS
    The decisions go-live.ps1 makes, without a network: which steps run in which order, what the app-deploy
    switch on the line means, how the required checks read, which files the live theme is verified on, how a
    pulled file is compared, and how a skipped app deploy is written into the live-push record.

.DESCRIPTION
    WHY A LIB (#4402). go-live reaches git, gh, the Shopify CLI and a real store at every step, and a suite
    must not be able to reach a store. So everything that can be judged from data alone is here, and
    scripts/tests/bwj-go-live.tests.ps1 asserts it; the script itself only runs commands and reads this.

    Dependency-free and no strict mode, like the other rules libs of this extension: dot-sourcing it defines
    functions and nothing else. Pure ASCII (repo convention for .ps1).
#>

function Get-GoLiveSteps {
    <# The steps, in the order they run. -ResumeFrom names one of the last five. #>
    return @('preflight', 'promote', 'checks', 'merge', 'verify', 'app', 'cut', 'notify', 'sweep')
}

function Get-GoLiveResumeSteps {
    <# The steps a run may resume from: each one after the merge, the point past which nothing re-runs. #>
    return @('verify', 'app', 'cut', 'notify', 'sweep')
}

function Test-GoLiveVersion {
    <# X.Y.Z of ASCII digits, an optional leading 'v'. [0-9], not \d: .NET's \d is every Unicode digit. #>
    param([AllowEmptyString()][string]$Version)
    return ([string]$Version).Trim() -cmatch '\Av?[0-9]+\.[0-9]+\.[0-9]+\z'
}

function Get-GoLiveAppDecision {
    <#
        What the app-deploy switch on the go-live line means. The owner's decision on #4402: the app deploy
        rides inside the one go-live word as a REQUIRED switch on that same line, so the line says, visibly,
        whether a new app version is released. Returns { Ok; Mode = 'deploy' | 'hold' | 'none'; Message }.

          both switches                      refused -- the line contradicts itself;
          an app root, neither switch        refused -- the choice is the owner's and has to be on the line;
          an app root, -AppDeploy            deploy;
          an app root, -SkipAppDeploy        hold -- the record's app lines become 'hold';
          no app root, -AppDeploy            refused -- there is no app to deploy;
          no app root, otherwise             none.

        -AppChanged false (the range touched no file under the app root) turns deploy and hold into none:
        there is nothing to release and nothing to hold, and the run says so rather than refusing.
    #>
    param(
        [AllowEmptyString()][string]$AppRoot = '',
        [switch]$AppDeploy,
        [switch]$SkipAppDeploy,
        [bool]$AppChanged = $true
    )
    $root = ([string]$AppRoot).Trim()
    if ($AppDeploy -and $SkipAppDeploy) {
        return [pscustomobject]@{ Ok = $false; Mode = ''; Message = 'the line carries both -AppDeploy and -SkipAppDeploy. Keep the one you mean.' }
    }
    if (-not $root) {
        if ($AppDeploy) {
            return [pscustomobject]@{ Ok = $false; Mode = ''; Message = 'the line asks for -AppDeploy, but this repo answers no Get-ShopifyAppRoot, so there is no app to deploy. Drop the switch.' }
        }
        return [pscustomobject]@{ Ok = $true; Mode = 'none'; Message = 'this repo ships no app (Get-ShopifyAppRoot is unanswered).' }
    }
    if (-not $AppDeploy -and -not $SkipAppDeploy) {
        return [pscustomobject]@{ Ok = $false; Mode = ''; Message = "this repo ships an app under '$root', so the go-live line has to say whether its deploy runs: add -AppDeploy or -SkipAppDeploy." }
    }
    if (-not $AppChanged) {
        return [pscustomobject]@{ Ok = $true; Mode = 'none'; Message = "the release changes no file under '$root', so there is no app deploy to run or hold." }
    }
    if ($AppDeploy) {
        return [pscustomobject]@{ Ok = $true; Mode = 'deploy'; Message = "the app under '$root' is deployed after the live theme is verified." }
    }
    return [pscustomobject]@{ Ok = $true; Mode = 'hold'; Message = "the app deploy is skipped: its files are written as 'hold' in the live-push record, so the cut and notify-live treat them as not live." }
}

function Get-GoLiveAsanaTokenState {
    <#
        Whether notify-live -Post will have the token it needs (#5344). notify-live is step 8, AFTER the release
        is live and cut, and it refuses without ASANA_PAT -- so a missing token surfaced only when the tasks
        were already owed their message. Checked before the promotion instead. Returns { Ok; State; Message }.

          no board (ProjectGid empty or VUL-IN)   none     -- notify-live owes nothing, Ok;
          a board, a non-empty Pat                present  -- Ok;
          a board, an empty or blank Pat          missing  -- not Ok.

        PRESENCE ONLY: validity is Asana's to judge, and the value is never put in a message.
    #>
    param(
        [AllowEmptyString()][string]$ProjectGid = '',
        [AllowEmptyString()][string]$Pat = ''
    )
    $gid = ([string]$ProjectGid).Trim()
    if (-not $gid -or $gid -match 'VUL-IN') {
        return [pscustomobject]@{ Ok = $true; State = 'none'; Message = 'this repo answers no Asana board (Get-AsanaProjectGid), so notify-live owes no message.' }
    }
    if (-not ([string]$Pat).Trim()) {
        return [pscustomobject]@{ Ok = $false; State = 'missing'; Message = 'ASANA_PAT is not set, and notify-live -Post refuses at the end of release day without it. Set ASANA_PAT in the cloud secrets file (DKJ_SECRETS_FILE or %OneDrive%\.dkj\secrets.env), which secrets-env-sessioncheck loads at session start, and start the scripts from the Bash tool so they inherit it (#5344).' }
    }
    return [pscustomobject]@{ Ok = $true; State = 'present'; Message = 'ASANA_PAT is set, so notify-live -Post can tell the tasks.' }
}

function Get-GoLiveRequiredContexts {
    <#
        The status-check contexts the deploy branch requires, from 'gh api repos/{owner}/{repo}/rules/branches/<b>'
        (every active ruleset rule on the branch). $null when the answer cannot be read -- which a caller must
        not read as "none required".
    #>
    param([AllowEmptyString()][string]$RulesJson)
    # Windows PowerShell 5.1's ConvertFrom-Json hands a JSON array back as ONE object, so @() around it
    # holds one element; 'foreach' over the parsed value enumerates the rules themselves.
    try { $parsed = ConvertFrom-Json -InputObject ([string]$RulesJson) } catch { return $null }
    $rules = @(foreach ($x in $parsed) { $x })
    $out = New-Object System.Collections.Generic.List[string]
    foreach ($r in $rules) {
        if ($null -eq $r -or [string]$r.type -ne 'required_status_checks') { continue }
        foreach ($c in @($r.parameters.required_status_checks)) {
            $ctx = ([string]$c.context).Trim()
            if ($ctx -and -not $out.Contains($ctx)) { $out.Add($ctx) }
        }
    }
    return , [string[]]@($out)
}

function Get-GoLiveCheckState {
    <#
        One state for the required checks, from 'gh pr checks --required --json name,bucket': 'fail' when any
        check failed or was cancelled, 'pending' while any is still running, 'pass' when every one passed or
        was skipped, 'none' when there are none. A bucket this does not know reads as pending, so an unknown
        state is waited on rather than merged over.

        -Required names the contexts the deploy branch's rules require. 'gh pr checks' lists only checks that
        have REPORTED, so a required one that has not started yet is absent rather than pending (Victor's
        review of #4402): each required context missing from -Checks reads as pending, never as 'none'.
    #>
    param(
        [AllowNull()][AllowEmptyCollection()][object[]]$Checks = @(),
        [AllowNull()][AllowEmptyCollection()][string[]]$Required = @()
    )
    $all = @(@($Checks) | Where-Object { $null -ne $_ })
    $names = @($all | ForEach-Object { ([string]$_.name).Trim().ToLower() })
    foreach ($ctx in @($Required)) {
        if ($ctx -and ($names -notcontains ([string]$ctx).Trim().ToLower())) { return 'pending' }
    }
    if ($all.Count -eq 0) { return 'none' }
    $buckets = @($all | ForEach-Object { ([string]$_.bucket).Trim().ToLower() })
    if (@($buckets | Where-Object { $_ -in @('fail', 'cancel') }).Count -gt 0) { return 'fail' }
    if (@($buckets | Where-Object { $_ -notin @('pass', 'skipping') }).Count -gt 0) { return 'pending' }
    return 'pass'
}

function Test-GoLiveUnderAppRoot {
    param([string]$Path, [AllowEmptyString()][string]$AppRoot)
    $root = (([string]$AppRoot).Trim() -replace '\\', '/').TrimEnd('/')
    if (-not $root) { return $false }
    $p = ([string]$Path).Trim() -replace '\\', '/'
    return $p.StartsWith("$root/", [System.StringComparison]::OrdinalIgnoreCase)
}

function Get-GoLiveVerifyPaths {
    <#
        The paths the live theme is verified on: every 'live' line of the record that is not under the app
        root. An app file is on no theme, and a 'hold' file is by definition not what the trunk holds.
    #>
    param(
        [AllowNull()][AllowEmptyCollection()][string[]]$Live = @(),
        [AllowEmptyString()][string]$AppRoot = ''
    )
    return @(@($Live) | Where-Object { $_ -and -not (Test-GoLiveUnderAppRoot -Path $_ -AppRoot $AppRoot) })
}

function Test-GoLiveGlobPath {
    <# A path 'theme pull --only' would read as a glob, not literally ('templates/product.[handle].json'). #>
    param([string]$Path)
    return ([string]$Path) -match '[\[\]{}*?!]'
}

function Split-GoLiveChunks {
    <#
        The verify paths in groups of -Size, one 'theme pull' each: one '--only' per path, and a few hundred
        of them overrun the Windows command line through the shopify.cmd shim (Victor's review of #4402).
    #>
    # Each chunk is an object with a Paths array: a bare string[] per chunk is flattened by @() in the
    # caller whenever there is only one, and the pull would then run once per path.
    param([AllowNull()][AllowEmptyCollection()][string[]]$Paths = @(), [int]$Size = 40)
    $all = @(@($Paths) | Where-Object { $_ })
    for ($i = 0; $i -lt $all.Count; $i += $Size) {
        [pscustomobject]@{ Paths = [string[]]@($all[$i..([Math]::Min($i + $Size, $all.Count) - 1)]) }
    }
}

function Compare-GoLiveTheme {
    <#
        The paths where the live theme does not yet hold what the promoted commit holds. -Expected and
        -Actual map a path to a git blob id, and '' means absent: a file the range deletes is expected
        absent, so a pulled copy of it is a mismatch. Compared ignoring case on the id only.

        BY CONTENT HASH, NOT BY TEXT (#4402). Measured on a release day: a text compare through the console
        mis-decoded non-ASCII and read 'differs' on a file that matched, while 'git hash-object' of the pulled
        file against the commit's blob id was reliable. A path missing from -Actual reads as absent.
    #>
    param([hashtable]$Expected, [hashtable]$Actual)
    $out = New-Object System.Collections.Generic.List[string]
    foreach ($p in @($Expected.Keys | Sort-Object)) {
        $want = ([string]$Expected[$p]).Trim().ToLower()
        $have = if ($Actual.ContainsKey($p)) { ([string]$Actual[$p]).Trim().ToLower() } else { '' }
        if ($want -ne $have) { $out.Add([string]$p) }
    }
    return @($out)
}

function Test-GoLiveJsonThemePath {
    <#
        True for a theme file Shopify writes as JSON and may re-serialise: templates/*.json (subfolders too),
        sections/*.json, config/settings_data*.json. Matched on the whole path, case-sensitively, so
        'sections/x.json.liquid' and 'assets/templates/a.json' are not. Used only when the hash differs (#4611).
    #>
    param([string]$Path)
    $p = ([string]$Path).Trim() -replace '\\', '/'
    return ($p -cmatch '\Atemplates/([^/]+/)*[^/]+\.json\z') -or ($p -cmatch '\Asections/[^/]+\.json\z') -or ($p -cmatch '\Aconfig/settings_data[^/]*\.json\z')
}

function Test-GoLiveDefaultTolerantPath {
    <# The JSON theme files that carry sections.<key>.{type,settings,blocks}: templates and section groups, not settings_data (#4611). #>
    param([string]$Path)
    $p = ([string]$Path).Trim() -replace '\\', '/'
    return ($p -cmatch '\Atemplates/([^/]+/)*[^/]+\.json\z') -or ($p -cmatch '\Asections/[^/]+\.json\z')
}

function ConvertFrom-GoLiveJsonText {
    <#
        Parses a JSON theme file, after dropping a BOM and the leading /* ... */ comment block Shopify prepends
        to the files it writes (#4611). Returns { Ok; Value }: a holder, because a bare parsed array would be
        unrolled by the pipeline. Windows PowerShell 5.1's ConvertFrom-Json refuses some valid JSON (empty-string
        keys, keys differing only in case), and that reads as Ok = $false, never as an error.
    #>
    param([AllowEmptyString()][string]$Text)
    $ws = [char[]]@(0xFEFF, 32, 9, 13, 10)
    $t = ([string]$Text).TrimStart($ws)
    while ($t.StartsWith('/*')) {
        $end = $t.IndexOf('*/')
        if ($end -lt 0) { return [pscustomobject]@{ Ok = $false; Value = $null } }
        $t = $t.Substring($end + 2).TrimStart($ws)
    }
    try { $v = ConvertFrom-Json -InputObject $t } catch { return [pscustomobject]@{ Ok = $false; Value = $null } }
    return [pscustomobject]@{ Ok = $true; Value = $v }
}

function Test-GoLiveJsonEqual {
    <#
        Deep JSON equality: object key order ignored (keys compared case-sensitively), array order significant,
        strings, booleans and null by value, numbers by numeric value (1 equals 1.0). Works on what
        ConvertFrom-Json returns (PSCustomObject, object[], scalars) (#4611: Shopify reformatted
        templates/page.advent.json, equal as parsed JSON).
    #>
    param($A, $B)
    if ($null -eq $A -or $null -eq $B) { return ($null -eq $A -and $null -eq $B) }
    if ($A -is [System.Management.Automation.PSCustomObject]) {
        if ($B -isnot [System.Management.Automation.PSCustomObject]) { return $false }
        $na = @($A.PSObject.Properties | ForEach-Object { $_.Name })
        $nb = @($B.PSObject.Properties | ForEach-Object { $_.Name })
        if ($na.Count -ne $nb.Count) { return $false }
        foreach ($n in $na) {
            if ($nb -cnotcontains $n) { return $false }
            if (-not (Test-GoLiveJsonEqual $A.PSObject.Properties[$n].Value $B.PSObject.Properties[$n].Value)) { return $false }
        }
        return $true
    }
    if ($A -is [System.Array]) {
        if ($B -isnot [System.Array] -or $A.Count -ne $B.Count) { return $false }
        for ($i = 0; $i -lt $A.Count; $i++) {
            if (-not (Test-GoLiveJsonEqual $A[$i] $B[$i])) { return $false }
        }
        return $true
    }
    if ($A -is [string]) { return ($B -is [string]) -and ($A -ceq $B) }
    if ($A -is [bool]) { return ($B -is [bool]) -and ($A -eq $B) }
    $numeric = @([int], [long], [double], [decimal], [single])
    $aNum = @($numeric | Where-Object { $A -is $_ }).Count -gt 0
    $bNum = @($numeric | Where-Object { $B -is $_ }).Count -gt 0
    if ($aNum -or $bNum) { return $aNum -and $bNum -and ([double]$A -eq [double]$B) }
    return ([string]$A -ceq [string]$B)
}

function Get-GoLiveSchemaDefaults {
    <#
        The setting defaults of a section's Liquid file, from the JSON between the schema tags (#4611). Returns
        { Settings = id -> default; Blocks = type -> (id -> default) } holding only settings that declare a
        'default', or $null when the schema is absent or does not parse: no default tolerance then.
    #>
    param([AllowEmptyString()][string]$LiquidText)
    $m = [regex]::Match([string]$LiquidText, '\{%-?\s*schema\s*-?%\}(.*?)\{%-?\s*endschema\s*-?%\}', 'Singleline')
    if (-not $m.Success) { return $null }
    try { $schema = ConvertFrom-Json -InputObject $m.Groups[1].Value } catch { return $null }
    if ($schema -isnot [System.Management.Automation.PSCustomObject]) { return $null }
    $readSettings = {
        param($List)
        $h = @{}
        foreach ($s in @($List)) {
            if ($s -is [System.Management.Automation.PSCustomObject] -and $s.PSObject.Properties['id'] -and $s.PSObject.Properties['default']) {
                $h[[string]$s.id] = $s.default
            }
        }
        return , $h
    }
    $blocks = @{}
    foreach ($b in @($schema.blocks)) {
        if ($b -is [System.Management.Automation.PSCustomObject] -and $b.PSObject.Properties['type']) {
            $blocks[[string]$b.type] = & $readSettings $b.settings
        }
    }
    return [pscustomobject]@{ Settings = (& $readSettings $schema.settings); Blocks = $blocks }
}

function Remove-GoLiveDroppedDefaults {
    <#
        Mutates the parsed -Expected (the promoted file): for each section and block present on both sides with
        the same 'type', a setting that LIVE lacks and whose promoted value equals the schema default is removed
        from -Expected and named in -Dropped (#4611: Shopify dropped announcement-bar's ann_layout 'marquee', the
        default of swb-announce-v2). -GetSchema is called with a section type and returns Get-GoLiveSchemaDefaults'
        answer or $null. Only a missing setting is tolerated; a present one must still be equal.
    #>
    param($Expected, $Live, [scriptblock]$GetSchema, $Dropped)
    $drop = {
        param($E, $L, $Defaults, [string]$Label)
        $es = $E.PSObject.Properties['settings']
        if ($null -eq $es -or $es.Value -isnot [System.Management.Automation.PSCustomObject]) { return }
        $ls = $L.PSObject.Properties['settings']
        if ($null -ne $ls -and $ls.Value -isnot [System.Management.Automation.PSCustomObject]) { return }
        foreach ($p in @($es.Value.PSObject.Properties)) {
            if ($null -ne $ls -and $null -ne $ls.Value.PSObject.Properties[$p.Name]) { continue }
            if ($Defaults.ContainsKey($p.Name) -and (Test-GoLiveJsonEqual $p.Value $Defaults[$p.Name])) {
                [void]$es.Value.PSObject.Properties.Remove($p.Name)
                $Dropped.Add("$Label.settings.$($p.Name)")
            }
        }
        if ($null -eq $ls -and @($es.Value.PSObject.Properties).Count -eq 0) { [void]$E.PSObject.Properties.Remove('settings') }
    }
    $expSecs = $Expected.PSObject.Properties['sections']
    $liveSecs = $Live.PSObject.Properties['sections']
    if ($null -eq $expSecs -or $null -eq $liveSecs) { return }
    if ($expSecs.Value -isnot [System.Management.Automation.PSCustomObject] -or $liveSecs.Value -isnot [System.Management.Automation.PSCustomObject]) { return }
    foreach ($sp in @($expSecs.Value.PSObject.Properties)) {
        $lp = $liveSecs.Value.PSObject.Properties[$sp.Name]
        if ($null -eq $lp -or $sp.Value -isnot [System.Management.Automation.PSCustomObject] -or $lp.Value -isnot [System.Management.Automation.PSCustomObject]) { continue }
        $type = [string]$sp.Value.type
        if (-not $type -or $type -cne [string]$lp.Value.type) { continue }
        $schema = & $GetSchema $type
        if ($null -eq $schema) { continue }
        & $drop $sp.Value $lp.Value $schema.Settings "sections.$($sp.Name)"
        $eb = $sp.Value.PSObject.Properties['blocks']
        $lb = $lp.Value.PSObject.Properties['blocks']
        if ($null -eq $eb -or $null -eq $lb -or $eb.Value -isnot [System.Management.Automation.PSCustomObject] -or $lb.Value -isnot [System.Management.Automation.PSCustomObject]) { continue }
        foreach ($bp in @($eb.Value.PSObject.Properties)) {
            $lbp = $lb.Value.PSObject.Properties[$bp.Name]
            if ($null -eq $lbp -or $bp.Value -isnot [System.Management.Automation.PSCustomObject] -or $lbp.Value -isnot [System.Management.Automation.PSCustomObject]) { continue }
            $bt = [string]$bp.Value.type
            if (-not $bt -or $bt -cne [string]$lbp.Value.type -or -not $schema.Blocks.ContainsKey($bt)) { continue }
            & $drop $bp.Value $lbp.Value $schema.Blocks[$bt] "sections.$($sp.Name).blocks.$($bp.Name)"
        }
    }
}

function Compare-GoLiveThemeJson {
    <#
        Whether a JSON theme file that failed the hash check is still the promoted content (#4611, measured on a
        release day: 2 of 101 files could never match, one reformatted by Shopify, one with a default-valued
        setting dropped). Both texts are parsed (leading comment stripped) and compared as JSON, key order
        ignored. For templates and section groups, a setting LIVE lacks counts as equal when the promoted value
        is the schema default (-GetSchema, see Remove-GoLiveDroppedDefaults); an unreadable schema stays strict.
        Returns { Equal; Dropped (the defaulted settings tolerated) }. Any parse failure is not equal.
    #>
    param([string]$Path, [AllowEmptyString()][string]$ExpectedText, [AllowEmptyString()][string]$LiveText, [scriptblock]$GetSchema = $null)
    $no = [pscustomobject]@{ Equal = $false; Dropped = @() }
    if (-not (Test-GoLiveJsonThemePath $Path)) { return $no }
    $e = ConvertFrom-GoLiveJsonText $ExpectedText
    $l = ConvertFrom-GoLiveJsonText $LiveText
    if (-not $e.Ok -or -not $l.Ok) { return $no }
    $dropped = New-Object System.Collections.Generic.List[string]
    if ($GetSchema -and (Test-GoLiveDefaultTolerantPath $Path)) {
        Remove-GoLiveDroppedDefaults -Expected $e.Value -Live $l.Value -GetSchema $GetSchema -Dropped $dropped
    }
    if (-not (Test-GoLiveJsonEqual $e.Value $l.Value)) { return $no }
    return [pscustomobject]@{ Equal = $true; Dropped = @($dropped) }
}

function Set-GoLiveRecordAppHold {
    <#
        The record's text with every 'live <path>' under the app root turned into 'hold <path>', for a run
        whose line said -SkipAppDeploy -- so the record never needs the hand edit the preflight asks for.
        Every other line, comments included, is kept byte for byte. Hard LF in, hard LF out.
    #>
    param([AllowEmptyString()][string]$Text, [AllowEmptyString()][string]$AppRoot)
    $lines = @(([string]$Text -replace "`r`n", "`n") -split "`n")
    $out = foreach ($line in $lines) {
        $m = [regex]::Match($line, '^(\s*)live(\s+)(\S.*)$')
        if ($m.Success -and (Test-GoLiveUnderAppRoot -Path $m.Groups[3].Value -AppRoot $AppRoot)) {
            "$($m.Groups[1].Value)hold$($m.Groups[2].Value)$($m.Groups[3].Value)"
        } else { $line }
    }
    return (@($out) -join "`n")
}

function Format-GoLiveResumeLine {
    <#
        The go-live line to run again from -From, for a person to add the marker to. It never carries the
        marker -- the line a person authorises is theirs to write, the rule live-preflight keeps for the push.
        Every value is validated before it is printed. The record path is single-quoted with any quote
        doubled, so a TEMP under an 8.3 name ('DAVEK_~2') or a non-ASCII user folder still resumes; only a
        path with a control character is left out (Victor's review of #4402).
    #>
    param(
        [Parameter(Mandatory)][string]$From,
        [Parameter(Mandatory)][string]$RecordPath,
        [string]$Version = '',
        [string]$AppSwitch = ''
    )
    $parts = @('go-live.ps1')
    if (Test-GoLiveVersion $Version) { $parts += "-Version $(([string]$Version).Trim().TrimStart('v'))" }
    if ($From -in (Get-GoLiveResumeSteps)) { $parts += "-ResumeFrom $From" }
    if ($RecordPath -and $RecordPath -notmatch '[\x00-\x1F\x7F]') { $parts += "-LivePushRecord '$($RecordPath -replace "'", "''")'" }
    if ($AppSwitch -in @('-AppDeploy', '-SkipAppDeploy')) { $parts += $AppSwitch }
    return ($parts -join ' ')
}

function Get-GoLiveCutPlace {
    <#
        Where steps 7-9 (cut, notify, sweep) run (#5426). cut-release refuses off the trunk, and the checkout's
        HEAD can have moved since go-live started: a second session on a release day switched it to a feature
        branch while the irreversible half was done, and the store sat live but uncut. So: on the trunk, the
        steps run 'here' (in place); on any other branch, or a detached HEAD, they run in a temporary
        'worktree' on the trunk and the checkout is left alone. -Head is the checkout's current branch
        ('git symbolic-ref --short -q HEAD', empty when detached). The comparison is case-sensitive: branch
        names are, and cut-release's own check is. Message is empty for 'here'.
    #>
    param(
        [AllowEmptyString()][AllowNull()][string]$Head = '',
        [Parameter(Mandatory)][string]$Trunk
    )
    $h = ([string]$Head).Trim()
    if ($h -ceq $Trunk) { return [pscustomobject]@{ Mode = 'here'; Message = '' } }
    $on = if ($h) { "'$h'" } else { 'a detached HEAD' }
    return [pscustomobject]@{
        Mode    = 'worktree'
        Message = "the checkout is on $on, not '$Trunk', so steps 7-9 (cut, notify, sweep) run in a temporary worktree on '$Trunk' and the checkout is left alone."
    }
}

function Get-GoLiveAppInstallState {
    <#
        Is the app's npm install in place before the app deploy runs (#5343)? A store whose app sits under
        Get-ShopifyAppRoot builds it with 'shopify app deploy', which needs the app's node_modules. Without
        them it does not say so: it fails with "Type reference ... could not be found / wrong
        @shopify/ui-extensions version", and on go-live that happened at step 6, AFTER the promotion merged
        and the theme was already live. So the install is judged BEFORE the promotion, from the files alone:
        no package.json = nothing to install ('none'); no node_modules = 'missing'; a package-lock.json newer
        than node_modules\.package-lock.json (npm 7+'s record of its last install), or that record absent,
        = 'stale'; otherwise 'ok'. It never runs npm: installing on release day is a person's act.
        -AppRoot is the relative root, for the message only.
    #>
    param(
        [Parameter(Mandatory)][string]$AppDir,
        [string]$AppRoot = ''
    )
    $shown = if ($AppRoot) { $AppRoot } else { $AppDir }
    $fix = "Run 'npm ci' in '$shown/' on the machine that runs the day. (shopify app deploy's 'wrong @shopify/ui-extensions version' error is what a missing install produces, #5343.)"
    $pkg = Join-Path $AppDir 'package.json'
    if (-not (Test-Path -LiteralPath $pkg -PathType Leaf)) {
        return [pscustomobject]@{ Ok = $true; State = 'none'; Message = "No package.json in '$shown/', so there is no npm install to check." }
    }
    $modules = Join-Path $AppDir 'node_modules'
    if (-not (Test-Path -LiteralPath $modules -PathType Container)) {
        return [pscustomobject]@{ Ok = $false; State = 'missing'; Message = "The app's dependencies are not installed: '$shown/node_modules' does not exist. $fix" }
    }
    $lock = Join-Path $AppDir 'package-lock.json'
    if (Test-Path -LiteralPath $lock -PathType Leaf) {
        $installed = Join-Path $modules '.package-lock.json'
        if (-not (Test-Path -LiteralPath $installed -PathType Leaf)) {
            return [pscustomobject]@{ Ok = $false; State = 'stale'; Message = "The app's install is not recorded: '$shown/node_modules/.package-lock.json' does not exist, so the install cannot be shown to match package-lock.json. $fix" }
        }
        if ((Get-Item -LiteralPath $installed).LastWriteTimeUtc -lt (Get-Item -LiteralPath $lock).LastWriteTimeUtc) {
            return [pscustomobject]@{ Ok = $false; State = 'stale'; Message = "The app's install is older than its lock file: '$shown/package-lock.json' changed after the last install into node_modules. $fix" }
        }
    }
    return [pscustomobject]@{ Ok = $true; State = 'ok'; Message = "The app's dependencies in '$shown/' are installed." }
}
