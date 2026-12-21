<#
.SYNOPSIS
    Tests for dkj-specialists-shopify's shop-admin (#5151): the pure rules in
    scripts/lib/shop-admin-rules.ps1 and the script's refusals, driven with -DryRun.

.DESCRIPTION
    Dependency-free: no Pester needed, only PowerShell. Exit code 0 if everything passes, 1 on a failure.

        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/tests/shopify-shop-admin.tests.ps1

    No network and no store: -DryRun stops before the CLI, after the real guard-live-theme.ps1 has judged
    the composed line, so the guard half is exercised for real. Made-up fixtures only (this repo is
    public): no real store name, domain or theme id.

    Pure ASCII (repo convention for .ps1).
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Plugin   = Join-Path $RepoRoot 'plugins\dkj-specialists\dkj-specialists-shopify'
$Script   = Join-Path $Plugin 'scripts\task\shop-admin.ps1'
. (Join-Path $Plugin 'scripts\lib\shop-admin-rules.ps1')

$script:pass = 0
$script:fail = 0
function Assert-True {
    param([bool]$Condition, [string]$Label)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label" -ForegroundColor Red }
}
function Assert-Equal {
    param($Expected, $Actual, [string]$Label)
    if ("$Expected" -eq "$Actual") { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label`n         expected: '$Expected'`n         got:      '$Actual'" -ForegroundColor Red }
}
function Write-Group { param([string]$Title) Write-Host ""; Write-Host "== $Title" -ForegroundColor Cyan }

Write-Group '1. Get-ShopAdminStoreRefusal'
Assert-Equal '' (Get-ShopAdminStoreRefusal -Store 'example-store.myshopify.com') 'a myshopify domain is accepted'
Assert-Equal '' (Get-ShopAdminStoreRefusal -Store ' Example-Store.myshopify.com ') 'case and surrounding space do not matter'
Assert-True ((Get-ShopAdminStoreRefusal -Store '') -match 'names no store') 'empty: names no store'
Assert-True ((Get-ShopAdminStoreRefusal -Store 'VUL-IN.myshopify.com') -match 'VUL-IN') 'the scaffold placeholder is refused'
Assert-True ((Get-ShopAdminStoreRefusal -Store 'shop.example.com') -match 'myshopify') 'a custom domain is refused'
Assert-True ((Get-ShopAdminStoreRefusal -Store 'https://example-store.myshopify.com') -match 'myshopify') 'a URL is refused'
Assert-True ((Get-ShopAdminStoreRefusal -Store 'example-store.myshopify.com' -NoStore $true) -match 'declares no store') 'a repo without a store is refused whatever it answers'

Write-Group '2. Test-GraphqlIsMutation'
Assert-True (-not (Test-GraphqlIsMutation 'query { shop { name } }')) 'a named query is a read'
Assert-True (-not (Test-GraphqlIsMutation '{ shop { name } }')) 'an anonymous query is a read'
Assert-True (Test-GraphqlIsMutation 'mutation { menuCreate(title: "x") { menu { id } } }') 'a mutation is a write'
Assert-True (Test-GraphqlIsMutation "  # a comment`nmutation Foo(`$id: ID!) { x }") 'a named mutation after a comment is a write'
Assert-True (-not (Test-GraphqlIsMutation 'query { products(query: "mutation") { nodes { id } } }')) 'the word inside a string does not make a read a write'
Assert-True (-not (Test-GraphqlIsMutation "# mutation`nquery { shop { name } }")) 'the word inside a comment does not either'
Assert-True (Test-GraphqlIsMutation "query { a }`nmutation { b }") 'a document holding both is a write'
Assert-True (-not (Test-GraphqlIsMutation '')) 'an empty document is not a mutation'

Write-Group '3. Get-StoreExecuteArgs and the guard line'
$a = Get-StoreExecuteArgs -Store 'x.myshopify.com' -QueryFile 'C:\t\q.graphql' -OutputFile 'C:\t\r.json'
Assert-Equal 'store execute --store x.myshopify.com --query-file C:\t\q.graphql --output-file C:\t\r.json --json --no-color' ($a -join ' ') 'a read: files, json, no mutations flag'
Assert-True ($a -notcontains '--verbose') 'never --verbose (it prints token fragments)'
Assert-True ($a -notcontains '--no-input') 'never --no-input as an argument: CLI 4.8.2 refuses it (#5373)'
$envMap = Get-ShopifyCallEnvironment
Assert-Equal 'true' $envMap['SHOPIFY_FLAG_NO_INPUT'] 'no input goes through the environment instead (#5373)'
Assert-True ($envMap.Contains('SHOPIFY_FLAG_ALLOW_MUTATIONS') -and $null -eq $envMap['SHOPIFY_FLAG_ALLOW_MUTATIONS']) 'mutations cannot arrive from the environment'
Assert-True ($envMap.Contains('SHOPIFY_FLAG_VERBOSE') -and $null -eq $envMap['SHOPIFY_FLAG_VERBOSE']) 'verbosity cannot arrive from the environment'
$shopAdminText = [System.IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\..\plugins\dkj-specialists\dkj-specialists-shopify\scripts\task\shop-admin.ps1'))
Assert-True ($shopAdminText -notmatch "'--no-input'") 'shop-admin.ps1 passes --no-input to no call, store auth list included (#5373)'
$a = Get-StoreExecuteArgs -Store 'x.myshopify.com' -QueryFile 'q' -VariableFile 'v' -OutputFile 'r' -AllowMutations -ApiVersion '2026-10'
Assert-True (($a -join ' ') -match '--variable-file v ') 'variables go by file'
Assert-True (($a -join ' ') -match '--version 2026-10') 'the API version is passed when asked'
Assert-Equal '--allow-mutations' $a[-1] 'the mutations flag only when asked'
$line = Get-StoreExecuteGuardCommand -Arguments @('store', 'execute', '--store', 'x.myshopify.com', '--query-file', 'C:\a b\q.graphql')
Assert-Equal 'shopify store execute --store "x.myshopify.com" --query-file "C:\a b\q.graphql"' $line 'the guard line quotes every value'

Write-Group '4. Test-StoreAuthFailure'
Assert-True (Test-StoreAuthFailure @('No stored app authentication found for x.myshopify.com. Run shopify store auth.')) 'a missing session'
Assert-True (Test-StoreAuthFailure @('Error: 401 Unauthorized')) 'a 401'
Assert-True (Test-StoreAuthFailure @('Access denied for translatableResource field. Required access: read_translations')) 'a missing scope'
Assert-True (-not (Test-StoreAuthFailure @("Field 'nosuchfield' doesn't exist on type 'Shop'"))) 'a GraphQL error is not an auth failure'
Assert-True (-not (Test-StoreAuthFailure @())) 'no lines, no auth failure'

Write-Group '5. Get-StoreAuthCommand'
Assert-Equal 'shopify store auth --store x.myshopify.com --scopes read_products,read_themes,read_translations' (Get-StoreAuthCommand -Store 'x.myshopify.com' -Scopes @('read_translations') -Existing @('read_themes', 'read_products')) 'keeps the stored scopes, sorted and joined'
Assert-Equal 'shopify store auth --store x.myshopify.com --scopes read_themes' (Get-StoreAuthCommand -Store 'x.myshopify.com' -Scopes @('READ_THEMES', ' read_themes ') -Existing @('read_themes')) 'de-duplicated, case-folded'
Assert-True ((Get-StoreAuthCommand -Store 'x.myshopify.com' -Scopes @('rm -rf', 'read_themes;x')) -match 'scope table') 'a value that is not a scope is dropped, never printed'
Assert-True ((Get-StoreAuthCommand -Store 'x.myshopify.com') -match '<scopes: see') 'no scope known: a placeholder, not a guess'

Write-Group '6. Get-StoreAuthSession'
$json = '{"sessions":[{"subdomain":"a","connected":"x","store":"a.myshopify.com","scopes":["read_themes"],"acquiredAt":"t0","expiresAt":"t1","associatedUser":{"id":1,"email":"someone@example.invalid","firstName":"Ann"}},{"subdomain":"b","connected":"x","store":"b.myshopify.com","scopes":["read_products","read_themes"],"expiresAt":"t2"}]}'
$s = Get-StoreAuthSession -Json $json -Store 'B.myshopify.com'
Assert-Equal 'read_products,read_themes' (@($s.Scopes) -join ',') 'picks the store asked for, case-insensitively'
Assert-Equal 't2' $s.ExpiresAt 'with its expiry'
$s = Get-StoreAuthSession -Json $json -Store 'a.myshopify.com'
Assert-True (-not (($s | ConvertTo-Json) -match 'example\.invalid|Ann')) 'the staff member''s name and e-mail are dropped'
Assert-True ($null -eq (Get-StoreAuthSession -Json $json -Store 'c.myshopify.com')) 'an unknown store: null'
Assert-True ($null -eq (Get-StoreAuthSession -Json 'not json' -Store 'a.myshopify.com')) 'unreadable text: null'

Write-Group '7. The script, driven with -DryRun (real guard, no CLI)'
$Fixture = Join-Path ([System.IO.Path]::GetTempPath()) "shop-admin-tests-$PID-$([guid]::NewGuid().ToString('n'))"
function New-FixtureRepo([string]$Name, [string]$Config) {
    $root = Join-Path $Fixture $Name
    New-Item -ItemType Directory -Path (Join-Path $root 'scripts') -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $root 'scripts\repo-config.ps1'), $Config, (New-Object System.Text.UTF8Encoding($false)))
    return $root
}
function Invoke-ShopAdmin([string]$Root, [string[]]$More) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Script -RootOverride $Root -DryRun @More 2>&1 | ForEach-Object { "$_" }); $code = $LASTEXITCODE }
    finally { $ErrorActionPreference = $prev }
    return [pscustomobject]@{ Code = $code; Text = ($out -join "`n") }
}
try {
    $ok   = New-FixtureRepo 'ok' "function Get-ShopifyThemeEstateStore { 'example-store.myshopify.com' }`nfunction Get-ShopifyLiveThemeId { '111222333' }"
    $dom  = New-FixtureRepo 'domain' "function Get-ShopifyThemeEstateStore { '' }`nfunction Get-ShopifyStoreDomain { 'other-store.myshopify.com' }`nfunction Get-ShopifyLiveThemeId { '111222333' }"
    $none = New-FixtureRepo 'none' "function Get-ShopifyRepoHasNoStore { `$true }"
    $vul  = New-FixtureRepo 'vul' "function Get-ShopifyThemeEstateStore { 'VUL-IN' }"
    $nolive = New-FixtureRepo 'nolive' "function Get-ShopifyThemeEstateStore { 'example-store.myshopify.com' }"

    $r = Invoke-ShopAdmin $ok @('-Query', 'query { shop { name } }')
    Assert-Equal 0 $r.Code 'a read passes the guard'
    Assert-True ($r.Text -match '--store "example-store\.myshopify\.com"') 'against the estate seam''s store'
    Assert-True ($r.Text -notmatch '--allow-mutations') 'without the mutations flag'

    $r = Invoke-ShopAdmin $dom @('-Query', 'query { shop { name } }')
    Assert-True ($r.Text -match 'other-store\.myshopify\.com') 'an empty estate seam falls through to Get-ShopifyStoreDomain'

    $r = Invoke-ShopAdmin $none @('-Query', 'query { shop { name } }')
    Assert-Equal 1 $r.Code 'a repo without a store is refused'
    $r = Invoke-ShopAdmin $vul @('-Query', 'query { shop { name } }')
    Assert-True ($r.Code -eq 1 -and $r.Text -match 'VUL-IN') 'a VUL-IN store is refused'

    $r = Invoke-ShopAdmin $ok @('-Query', 'mutation { menuCreate(title: "x", handle: "x", items: []) { menu { id } } }')
    Assert-True ($r.Code -eq 1 -and $r.Text -match 'AllowMutations') 'a mutation without -AllowMutations is refused before the guard'
    $r = Invoke-ShopAdmin $ok @('-Query', 'mutation { menuCreate(title: "x", handle: "x", items: []) { menu { id } } }', '-AllowMutations')
    Assert-True ($r.Code -eq 0 -and $r.Text -match '--allow-mutations') 'a non-theme mutation with the flag passes, flag and all'

    $r = Invoke-ShopAdmin $ok @('-Query', 'mutation { themePublish(id: "gid://shopify/OnlineStoreTheme/5") { theme { id } } }', '-AllowMutations')
    Assert-True ($r.Code -eq 1 -and $r.Text -match 'BLOCKED \(guard-live-theme\)') 'a themePublish is refused by the guard through the wrapper'
    $r = Invoke-ShopAdmin $ok @('-Query', 'mutation { themeFilesUpsert(themeId: "gid://shopify/OnlineStoreTheme/111222333", files: []) { job { id } } }', '-AllowMutations')
    Assert-True ($r.Code -eq 1 -and $r.Text -match 'live theme') 'a theme write aimed at live is refused'
    $r = Invoke-ShopAdmin $ok @('-Query', 'mutation { themeFilesUpsert(themeId: "gid://shopify/OnlineStoreTheme/444", files: []) { job { id } } }', '-AllowMutations')
    Assert-Equal 0 $r.Code 'a theme write to a preview passes, as a typed store execute does'
    $r = Invoke-ShopAdmin $nolive @('-Query', 'mutation { themeFilesUpsert(themeId: "gid://shopify/OnlineStoreTheme/444", files: []) { job { id } } }', '-AllowMutations')
    Assert-Equal 1 $r.Code 'with no live id configured, every theme write is refused'

    # The live id in a VARIABLE, not the query: the guard reads the variable file the script wrote.
    $vf = Join-Path $Fixture 'vars.json'
    [System.IO.File]::WriteAllText($vf, '{"id":"gid://shopify/OnlineStoreTheme/111222333"}')
    $r = Invoke-ShopAdmin $ok @('-Query', 'mutation ($id: ID!) { themeFilesUpsert(themeId: $id, files: []) { job { id } } }', '-VariableFile', $vf, '-AllowMutations')
    Assert-True ($r.Code -eq 1 -and $r.Text -match 'live theme') 'the live id passed as a variable is still seen by the guard'

    $r = Invoke-ShopAdmin $ok @('-Query', 'query { shop { name } }', '-Variables', '{not json')
    Assert-True ($r.Code -eq 1 -and $r.Text -match 'not valid JSON') 'variables that are not JSON are refused'
    $r = Invoke-ShopAdmin $ok @('-Query', 'query { a }', '-QueryFile', 'x.graphql')
    Assert-Equal 1 $r.Code '-Query and -QueryFile together are refused'
    $r = Invoke-ShopAdmin $ok @()
    Assert-True ($r.Code -eq 1 -and $r.Text -match 'no GraphQL document') 'no document is refused'
} finally {
    Remove-Item -LiteralPath $Fixture -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host "shopify-shop-admin: $script:pass passed, $script:fail failed"
if ($script:fail -gt 0) { exit 1 }
exit 0
