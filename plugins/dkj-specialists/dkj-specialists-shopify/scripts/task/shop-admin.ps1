<#
.SYNOPSIS
    Run one Admin GraphQL call against THIS repo's own Shopify store through 'shopify store execute'
    (#5151), held to the live-theme guard.

.DESCRIPTION
    The store is read from the repo's own scripts/repo-config.ps1 (Get-ShopifyThemeEstateStore, then
    Get-ShopifyStoreDomain), never taken as a parameter, so a session in one store repo cannot reach
    another repo's store. 'shopify store auth' keeps a session per store, so two store repos run side by
    side with no connector switch (#5144).

    WHAT IT DOES, IN ORDER:
      1. Resolves the store and refuses a repo that names none, a VUL-IN placeholder, or a value that is
         not a *.myshopify.com domain.
      2. Reads the query (-Query or -QueryFile) and the variables (-Variables or -VariableFile, which must
         parse as JSON). A mutation without -AllowMutations is refused here, before anything runs.
      3. Writes both to temp files and composes the 'shopify store execute' line. THE GUARD JUDGES THAT
         LINE FIRST: the harness's PreToolUse hook sees only this script's own command, never the query
         inside it, so the script pipes the composed line to guard-live-theme.ps1 as a hook payload and
         obeys its verdict. A themePublish, a theme write aimed at live, or a themeDelete without the
         repo's marker is refused exactly as a typed 'shopify store execute' is (rule 4, #2881, #3761).
         A guard that cannot be found or cannot run refuses the call (fail closed).
      4. Runs the CLI with --json, writing the result to a file, never with --verbose (it prints token
         fragments). No input is asked for through SHOPIFY_FLAG_NO_INPUT rather than --no-input, which
         Shopify CLI 4.8.2 refuses on these commands (#5373); SHOPIFY_FLAG_ALLOW_MUTATIONS and
         SHOPIFY_FLAG_VERBOSE are cleared for the call, so neither can arrive from the environment.
      5. Prints the result, or writes it to -OutputFile. On a failure that reads as a missing, expired or
         under-scoped session, it prints the one 'shopify store auth' line a PERSON runs, keeping the
         scopes already stored, because a re-auth replaces them.

    -AuthStatus and -AuthCommand ask about the session instead of calling the API. Neither prints a
    staff member's name or e-mail, and neither runs 'store auth' itself: that opens a browser login only
    a person can complete.

    Exit 0 on success, 1 on any refusal or failure.

.PARAMETER Query
    The GraphQL document as text. Mutually exclusive with -QueryFile.

.PARAMETER QueryFile
    A file holding the GraphQL document.

.PARAMETER Variables
    The variables as JSON text. Mutually exclusive with -VariableFile. Under 'powershell -File' a JSON
    argument loses its double quotes on the way in, so prefer -VariableFile for anything but a
    PowerShell caller.

.PARAMETER VariableFile
    A file holding the variables as JSON. Pass every value read from the store this way, never inside
    the query text.

.PARAMETER AllowMutations
    Pass --allow-mutations. Required for a mutation, and refused-by-default without it.

.PARAMETER Scopes
    Comma list of Admin API scopes the call needs, e.g. read_translations. Only used to word the
    re-auth line (with -AuthCommand, or after an auth failure).

.PARAMETER OutputFile
    Write the result here (UTF-8) instead of printing it. Use it for data with non-ASCII text in it:
    the console decodes with its own code page.

.PARAMETER ApiVersion
    Admin API version, e.g. 2026-10. Defaults to the CLI's latest stable.

.PARAMETER AuthStatus
    Show this store's stored session: scopes and expiry. Calls no API.

.PARAMETER AuthCommand
    Print the 'shopify store auth' line for -Scopes plus the scopes already stored. Runs nothing.

.PARAMETER DryRun
    Resolve, read, compose and run the guard, then stop before the CLI. Prints the line it would run.

.PARAMETER RootOverride
    A fixture root for the seam read; a consumer never types it.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File <plugin>/scripts/task/shop-admin.ps1 -Query 'query { shop { myshopifyDomain } }'

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File <plugin>/scripts/task/shop-admin.ps1 -QueryFile menu.graphql -VariableFile menu.json -AllowMutations -Scopes write_online_store_navigation

.NOTES
    Pure ASCII (repo convention for .ps1). The CLI call goes through Invoke-ShopifyCli (shopify-cli-lib),
    the one place a script here may invoke 'shopify'.
#>
[CmdletBinding()]
param(
    [string]$Query = '',
    [string]$QueryFile = '',
    [string]$Variables = '',
    [string]$VariableFile = '',
    [switch]$AllowMutations,
    [string[]]$Scopes = @(),
    [string]$OutputFile = '',
    [string]$ApiVersion = '',
    [switch]$AuthStatus,
    [switch]$AuthCommand,
    [switch]$DryRun,
    [string]$RootOverride = ''
)
$ErrorActionPreference = 'Stop'

$guardLib = Join-Path $PSScriptRoot '..\lib\source-repo-guard-lib.ps1'
if (Test-Path -LiteralPath $guardLib -PathType Leaf) { . $guardLib; Assert-OwnCopy -ScriptPath $PSCommandPath }

. (Join-Path $PSScriptRoot '..\lib\command-probe-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\comma-list.ps1')
. (Join-Path $PSScriptRoot '..\lib\shop-admin-rules.ps1')
. (Join-Path $PSScriptRoot '..\lib\shopify-cli-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\check-report-lib.ps1')

$NetworkTimeoutSeconds = 120

function Invoke-ShopAdminCli([string[]]$Arguments, [switch]$DiscardStderr) {
    # Every CLI call runs under Get-ShopifyCallEnvironment: no input, no mutations or verbosity from the
    # environment (#5144, #5373). The caller's own values come back afterwards.
    $saved = @{}
    $callEnv = Get-ShopifyCallEnvironment
    foreach ($n in $callEnv.Keys) {
        $saved[$n] = [Environment]::GetEnvironmentVariable($n, 'Process')
        [Environment]::SetEnvironmentVariable($n, $callEnv[$n], 'Process')
    }
    try {
        return Invoke-ShopifyCli -Arguments $Arguments -Quiet -DiscardStderr:$DiscardStderr -TimeoutSeconds $NetworkTimeoutSeconds
    } finally {
        foreach ($n in $saved.Keys) { [Environment]::SetEnvironmentVariable($n, $saved[$n], 'Process') }
    }
}

function Stop-Refused([string]$Message, [string[]]$More = @()) {
    Write-Host "REFUSED: $Message" -ForegroundColor Red
    foreach ($m in $More) { Write-Host "  $m" }
    Write-Host '  Nothing was sent to the store.'
    exit 1
}

$repoRoot = Resolve-RepoRootOrFail -Override $RootOverride -ScriptName 'shop-admin.ps1' -OverrideName '-RootOverride'
$repoRoot = ([string]$repoRoot).Trim() -replace '/', '\'

# A repo that publishes plugins is this script's SOURCE, not a store. Same one-file test archive-theme uses.
if (-not $RootOverride -and (Test-Path -LiteralPath (Join-Path $repoRoot '.claude-plugin\marketplace.json') -PathType Leaf)) {
    Stop-Refused 'this repo publishes plugins, so it is this script''s source rather than a Shopify store repo.'
}

# --- The store, from the repo's own seams -------------------------------------------------------------
# Child scope, StrictMode off, inside a try: repo-config.ps1 is the consumer's, and a fault in it degrades
# to "unanswered" rather than taking this script down.
$seam = & {
    Set-StrictMode -Off
    $answers = @{ Store = ''; NoStore = $false }
    $configPath = Join-Path $args[0] 'scripts\repo-config.ps1'
    if (Test-Path -LiteralPath $configPath -PathType Leaf) { try { . $configPath } catch { } }
    if (Test-FunctionDefined 'Get-ShopifyThemeEstateStore') { $answers.Store = ([string](Get-ShopifyThemeEstateStore)).Trim() }
    if (-not $answers.Store -and (Test-FunctionDefined 'Get-ShopifyStoreDomain')) { $answers.Store = ([string](Get-ShopifyStoreDomain)).Trim() }
    if (Test-FunctionDefined 'Get-ShopifyRepoHasNoStore') { $v = Get-ShopifyRepoHasNoStore; $answers.NoStore = ($v -is [bool]) -and $v }
    return $answers
} $repoRoot

$refusal = Get-ShopAdminStoreRefusal -Store $seam.Store -NoStore $seam.NoStore
if ($refusal) { Stop-Refused $refusal }
$store = $seam.Store.ToLowerInvariant()
$Scopes = @(Expand-CommaList -Value $Scopes)

function Get-StoredScopes {
    $r = Invoke-ShopAdminCli -Arguments @('store', 'auth', 'list', '--json', '--no-color') -DiscardStderr
    if ($r.ExitCode -ne 0) { return $null }
    return Get-StoreAuthSession -Json (@($r.Output) -join "`n") -Store $store
}

# --- Session questions ------------------------------------------------------------------------------------
if ($AuthStatus -or $AuthCommand) {
    $session = Get-StoredScopes
    if ($AuthStatus) {
        if ($null -eq $session) {
            Write-Host "No stored 'shopify store auth' session for $store on this machine (or the CLI did not answer)." -ForegroundColor Yellow
            Write-Host "  A person runs, once:  $(Get-StoreAuthCommand -Store $store -Scopes $Scopes)"
            exit 1
        }
        Write-Host "store:                 $($session.Store)"
        Write-Host "scopes:                $(@($session.Scopes) -join ',')"
        Write-Host "acquired:              $($session.AcquiredAt)"
        Write-Host "access token expires:  $($session.ExpiresAt)  (refreshed by the CLI itself)"
        $rt = if ($session.RefreshTokenExpiresAt) { $session.RefreshTokenExpiresAt } else { 'not reported by Shopify' }
        Write-Host "refresh token expires: $rt"
        exit 0
    }
    $existing = if ($session) { @($session.Scopes) } else { @() }
    Write-Host 'A person runs this once, in a browser signed in as staff of the store with the'
    Write-Host '"Apps and channels > Manage and install apps and channels" permission:'
    Write-Host "  $(Get-StoreAuthCommand -Store $store -Scopes $Scopes -Existing $existing)"
    exit 0
}

# --- The document and the variables -----------------------------------------------------------------------
if ($Query -and $QueryFile) { Stop-Refused 'pass -Query or -QueryFile, not both.' }
if ($Variables -and $VariableFile) { Stop-Refused 'pass -Variables or -VariableFile, not both.' }
$queryText = $Query
if ($QueryFile) {
    if (-not (Test-Path -LiteralPath $QueryFile -PathType Leaf)) { Stop-Refused "the query file cannot be found: $(Format-SafePathToken $QueryFile)" }
    $queryText = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $QueryFile).Path, [System.Text.Encoding]::UTF8)
}
if (-not ([string]$queryText).Trim()) { Stop-Refused 'no GraphQL document: pass -Query or -QueryFile.' }

$varText = $Variables
if ($VariableFile) {
    if (-not (Test-Path -LiteralPath $VariableFile -PathType Leaf)) { Stop-Refused "the variable file cannot be found: $(Format-SafePathToken $VariableFile)" }
    $varText = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $VariableFile).Path, [System.Text.Encoding]::UTF8)
}
if (([string]$varText).Trim()) {
    try { $null = $varText | ConvertFrom-Json } catch { Stop-Refused 'the variables are not valid JSON.' }
}

$isMutation = Test-GraphqlIsMutation $queryText
if ($isMutation -and -not $AllowMutations) {
    Stop-Refused 'the document is a mutation, and -AllowMutations was not passed.' @('A write is passed explicitly, never by default: re-run with -AllowMutations if this write is intended.')
}

# --- Compose, then let the guard judge the exact line -------------------------------------------------
$work = Join-Path ([System.IO.Path]::GetTempPath()) ("shop-admin-$PID-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work -Force | Out-Null
$utf8 = New-Object System.Text.UTF8Encoding($false)
function Invoke-ShopAdminCall {
    $qFile = Join-Path $work 'query.graphql'
    [System.IO.File]::WriteAllText($qFile, $queryText, $utf8)
    $vFile = ''
    if (([string]$varText).Trim()) { $vFile = Join-Path $work 'variables.json'; [System.IO.File]::WriteAllText($vFile, $varText, $utf8) }
    $rFile = Join-Path $work 'result.json'

    $cliArgs = Get-StoreExecuteArgs -Store $store -QueryFile $qFile -VariableFile $vFile -OutputFile $rFile -AllowMutations:$AllowMutations -ApiVersion $ApiVersion
    $line = Get-StoreExecuteGuardCommand -Arguments $cliArgs

    $guard = Join-Path $PSScriptRoot '..\..\hooks\guard-live-theme.ps1'
    if (-not (Test-Path -LiteralPath $guard -PathType Leaf)) {
        Stop-Refused 'guard-live-theme.ps1 is not beside this plugin, so no theme write could be ruled out.' @('Reinstall or update dkj-specialists-shopify.')
    }
    $payload = @{ tool_name = 'PowerShell'; tool_input = @{ command = $line } } | ConvertTo-Json -Compress -Depth 4
    $prevEap = $ErrorActionPreference
    $prevProject = $env:CLAUDE_PROJECT_DIR
    try {
        $ErrorActionPreference = 'Continue'
        $env:CLAUDE_PROJECT_DIR = $repoRoot
        $guardOut = @($payload | & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $guard 2>&1 | ForEach-Object { Get-ShopifyLineText $_ })
        $guardCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEap
        if ($null -eq $prevProject) { Remove-Item Env:\CLAUDE_PROJECT_DIR -ErrorAction SilentlyContinue } else { $env:CLAUDE_PROJECT_DIR = $prevProject }
    }
    if ($guardCode -eq 2) {
        Stop-Refused 'guard-live-theme refused this call:' @($guardOut | Where-Object { $_ -match '^BLOCKED' })
    }
    if ($guardCode -ne 0) {
        Stop-Refused "guard-live-theme could not judge this call (exit $guardCode), so a theme write cannot be ruled out." @('Retry once; if it persists, run the call by hand as a typed shopify store execute.')
    }

    if ($DryRun) {
        Write-Host "DRY RUN: the guard passed. Would run against ${store}:"
        Write-Host "  $line"
        return 0
    }

    # --- Run it -------------------------------------------------------------------------------------------
    $r = Invoke-ShopAdminCli -Arguments $cliArgs

    $messages = @($r.Output)
    if ($r.TimedOut) {
        Write-Host "FAILED: shopify store execute did not answer within $NetworkTimeoutSeconds s against $store." -ForegroundColor Red
        Write-Host '  A write may or may not have landed: read the state back before you retry a mutation.'
        return 1
    }
    if ($r.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $rFile -PathType Leaf)) {
        Write-Host "FAILED: shopify store execute exited $($r.ExitCode) against $store." -ForegroundColor Red
        foreach ($m in $messages) { if ($m.Trim()) { Write-Host "  $(Format-SafeProseToken -Value $m)" } }
        if (Test-StoreAuthFailure -Lines $messages) {
            $session = Get-StoredScopes
            $existing = if ($session) { @($session.Scopes) } else { @() }
            Write-Host ''
            Write-Host 'This reads as a missing, expired or under-scoped store session. A person runs, once:' -ForegroundColor Yellow
            Write-Host "  $(Get-StoreAuthCommand -Store $store -Scopes $Scopes -Existing $existing)"
            Write-Host '  (staff permission needed on the store: Apps and channels > Manage and install apps and channels)'
        }
        return 1
    }

    if ($OutputFile) {
        Copy-Item -LiteralPath $rFile -Destination $OutputFile -Force
        Write-Host "OK: result for $store written to $(Format-SafePathToken $OutputFile)."
    } else {
        Write-Host ([System.IO.File]::ReadAllText($rFile, [System.Text.Encoding]::UTF8))
    }
    return 0
}

$exitCode = 1
try { $exitCode = [int](Invoke-ShopAdminCall | Select-Object -Last 1) }
finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
exit $exitCode
