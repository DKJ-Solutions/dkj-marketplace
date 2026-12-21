<#
.SYNOPSIS
    The pure rules behind dkj-specialists-shopify's shop-admin script (#5151): which store a call may
    reach, whether a GraphQL document is a mutation, the CLI arguments, the command line the live-theme
    guard judges, and the store-auth re-auth line.

.DESCRIPTION
    Every function here reads its arguments and runs nothing: no CLI, no network, no file outside what it
    is handed. That is what lets scripts/tests/shopify-shop-admin.tests.ps1 hold them without a store.

    WHY THE ROUTE EXISTS (#5144, measured on both BWJ stores, December 15, 2026). The claude.ai Shopify
    connector is bound to one store per account and is switched by a person's /mcp re-auth
    (check-shop-connector, #2879, #5142). 'shopify store auth' keeps a session PER STORE, several stores
    side by side, and refreshes an expired access token without a browser. So a session in one store repo
    can call its own store's Admin API without logging out a session in another.

    Pure ASCII (repo convention for .ps1). No Set-StrictMode: dot-sourcing would change the caller's.
#>

# A store domain this route accepts: the shop's own *.myshopify.com name. 'store execute --store' takes
# exactly that, and a custom domain or a URL would be the CLI's error, later and less clearly.
$ShopAdminStorePattern = '^[a-z0-9][a-z0-9-]*\.myshopify\.com$'

function Get-ShopAdminStoreRefusal {
    <#
        '' when $Store is a store this route may call, otherwise the reason it may not.
        $NoStore is the repo's Get-ShopifyRepoHasNoStore answer: a repo that declared no store has no
        Admin API to reach, whatever else it answers.
    #>
    param([AllowEmptyString()][string]$Store = '', [bool]$NoStore = $false)
    if ($NoStore) { return 'this repo declares no store (Get-ShopifyRepoHasNoStore answers $true), so there is no Admin API to call' }
    $s = ([string]$Store).Trim()
    if (-not $s) { return 'this repo names no store: answer Get-ShopifyThemeEstateStore (or Get-ShopifyStoreDomain) in scripts/repo-config.ps1' }
    if ($s -match 'VUL-IN') { return 'the store seam still holds its VUL-IN placeholder: fill in the *.myshopify.com domain in scripts/repo-config.ps1' }
    if ($s.ToLowerInvariant() -notmatch $ShopAdminStorePattern) { return 'the store seam does not answer a *.myshopify.com domain, which is what shopify store execute --store takes' }
    return ''
}

function Remove-GraphqlNoise {
    <#
        The document with '#' comments and string literals blanked out, so a word inside either cannot
        decide what kind of operation it is. Internal to this lib.
    #>
    param([AllowEmptyString()][string]$Text = '')
    $t = [regex]::Replace([string]$Text, '"""[\s\S]*?"""', '""')
    $t = [regex]::Replace($t, '"(?:\\.|[^"\\])*"', '""')
    $t = [regex]::Replace($t, '#[^\r\n]*', '')
    return $t
}

function Test-GraphqlIsMutation {
    <#
        $true when the document holds a mutation operation. Read on the document with its comments and
        strings removed, so a translation value that says 'mutation' does not make a read a write, and a
        comment cannot hide one. A document this cannot read as anything (empty) is not a mutation; the
        CLI refuses an empty query itself.
    #>
    param([AllowEmptyString()][string]$Text = '')
    $t = Remove-GraphqlNoise $Text
    return [bool]($t -match '(^|[\s}])mutation\b')
}

function Get-StoreExecuteArgs {
    <#
        The argument list for 'shopify store execute'. Always files, never --query/--variables text:
        Windows PowerShell 5.1 mangles the double quotes inside a JSON argument on its way to a native
        command, and a file also keeps a value read from the store (a translation, say) out of any
        command line. Never --verbose: it prints token fragments (#5144). No --no-input either, although
        no session can answer a browser login: Shopify CLI 4.8.2 refuses that flag on 'store execute' and
        'store auth list' ('Nonexistent flag', #5373), so the caller sets SHOPIFY_FLAG_NO_INPUT for the
        call instead (Get-ShopifyCallEnvironment), which a CLI that has the flag reads and one that lacks
        it ignores.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Store,
        [Parameter(Mandatory = $true)][string]$QueryFile,
        [AllowEmptyString()][string]$VariableFile = '',
        [Parameter(Mandatory = $true)][string]$OutputFile,
        [switch]$AllowMutations,
        [AllowEmptyString()][string]$ApiVersion = ''
    )
    $a = @('store', 'execute', '--store', $Store, '--query-file', $QueryFile)
    if ($VariableFile) { $a += @('--variable-file', $VariableFile) }
    $a += @('--output-file', $OutputFile, '--json', '--no-color')
    if ($ApiVersion) { $a += @('--version', $ApiVersion) }
    if ($AllowMutations) { $a += '--allow-mutations' }
    return , $a
}

function Get-ShopifyCallEnvironment {
    <#
        The process environment every shop-admin CLI call runs under, as name -> value ($null clears it).
        SHOPIFY_FLAG_NO_INPUT carries --no-input where the flag itself cannot go: CLI 4.8.2 refuses the
        flag on 'store execute' and 'store auth list' (#5373), while an environment variable a CLI does
        not know is ignored. SHOPIFY_FLAG_ALLOW_MUTATIONS and SHOPIFY_FLAG_VERBOSE are cleared, so neither
        can arrive from the environment (#5144); a mutation is allowed by the --allow-mutations argument
        alone.
    #>
    return [ordered]@{
        SHOPIFY_FLAG_NO_INPUT        = 'true'
        SHOPIFY_FLAG_ALLOW_MUTATIONS = $null
        SHOPIFY_FLAG_VERBOSE         = $null
    }
}

function Get-StoreExecuteGuardCommand {
    <#
        The same call as ONE command line, the shape guard-live-theme reads from a PreToolUse payload.
        The script runs the CLI itself, so the harness's hook sees only 'powershell -File shop-admin.ps1'
        and never the query: the script therefore hands this line to the guard and obeys its verdict, so
        a theme write through this route meets rule 4 exactly as a typed 'shopify store execute' does.
        Every argument is double-quoted; the guard reads --query-file and --variable-file paths in that
        quoting and reads the files.
    #>
    param([Parameter(Mandatory = $true)][string[]]$Arguments)
    $quoted = $Arguments | ForEach-Object {
        $v = [string]$_
        if ($v -match '^--?[a-z-]+$' -or $v -match '^[a-z]+$') { $v } else { '"' + $v + '"' }
    }
    return 'shopify ' + ($quoted -join ' ')
}

function Test-StoreAuthFailure {
    <#
        $true when the CLI's own lines say the stored session is missing, expired or short of a scope --
        the failures a person's 'shopify store auth' repairs. Read on the CLI's message lines, never on a
        result: a result is store data, and a product titled 'unauthorized' is not an auth failure.
    #>
    param([AllowEmptyCollection()][string[]]$Lines = @())
    $t = (@($Lines) -join "`n")
    return [bool]($t -match '(?i)store auth|no stored|not authenticated|authenticat(e|ion) (is )?required|access token|invalid.{0,20}token|expired|\b401\b|\b403\b|unauthori[sz]ed|access denied|required access|scope')
}

function Get-StoreAuthCommand {
    <#
        The one-time line a PERSON runs to grant this store's session the scopes a call needs. A re-auth
        replaces the stored scopes rather than adding to them, so the scopes already stored ($Existing,
        read from 'shopify store auth list --json') are kept in the line, joined with the ones asked
        for, de-duplicated and sorted so the line is stable. With no scope known at all the line names a
        placeholder and the skill's scope table rather than guessing.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Store,
        [AllowEmptyCollection()][string[]]$Scopes = @(),
        [AllowEmptyCollection()][string[]]$Existing = @()
    )
    $all = @(@($Existing) + @($Scopes) | ForEach-Object { ([string]$_).Trim().ToLowerInvariant() } |
        Where-Object { $_ -match '^(read|write|unauthenticated_read|unauthenticated_write)_[a-z_]+$' } | Sort-Object -Unique)
    $list = if ($all.Count) { $all -join ',' } else { '<scopes: see the shop-admin skill''s scope table>' }
    return "shopify store auth --store $Store --scopes $list"
}

function Get-StoreAuthSession {
    <#
        This store's session out of 'shopify store auth list --json' text, reduced to the fields a
        reader needs: store, scopes, acquiredAt, expiresAt, refreshTokenExpiresAt. The associatedUser
        block (a staff member's name and e-mail) is dropped on purpose -- it is personal data and says
        nothing about whether a call can run. $null when the text is not that JSON or names no such store.
    #>
    param([AllowEmptyString()][string]$Json = '', [Parameter(Mandatory = $true)][string]$Store)
    try { $doc = $Json | ConvertFrom-Json } catch { return $null }
    if ($null -eq $doc -or $null -eq $doc.sessions) { return $null }
    foreach ($s in @($doc.sessions)) {
        if (([string]$s.store).ToLowerInvariant() -ne $Store.ToLowerInvariant()) { continue }
        return [pscustomobject]@{
            Store                 = [string]$s.store
            Scopes                = @($s.scopes | ForEach-Object { [string]$_ })
            AcquiredAt            = [string]$s.acquiredAt
            ExpiresAt             = [string]$s.expiresAt
            RefreshTokenExpiresAt = [string]$s.refreshTokenExpiresAt
        }
    }
    return $null
}
