<#
.SYNOPSIS
    Regression tests for the SessionStart check secrets-env-sessioncheck.ps1 (issue #4626).

.DESCRIPTION
    Dependency-free: only PowerShell.

        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/tests/secrets-env-sessioncheck.tests.ps1

    Each case builds a fixture secrets file and a fixture env file, so no real OneDrive file is read.
    The check runs in a child interpreter, so its exit code is the real one. Pure ASCII.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$Hook     = Join-Path $RepoRoot 'plugins/dkj-repo-workflow/hooks/secrets-env-sessioncheck.ps1'

$script:pass  = 0
$script:fail  = 0
$script:trees = @()

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Message" -ForegroundColor DarkGreen }
    else { $script:fail++; Write-Host "  [FAIL] $Message" -ForegroundColor Red }
}

function New-Case {
    $dir = Join-Path ([System.IO.Path]::GetTempPath()) ("secrets-$PID-" + [guid]::NewGuid().ToString('N').Substring(0, 6))
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    $script:trees += $dir
    return [pscustomobject]@{ Secrets = (Join-Path $dir 'secrets.env'); EnvFile = (Join-Path $dir 'claude-env.sh') }
}

function Invoke-Hook($Case, [switch]$NoEnvFile, [switch]$Lookup, [hashtable]$MachineEnv = @{}) {
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Hook)
    if (-not $Lookup) { $a += @('-SecretsFileOverride', $Case.Secrets) }
    if (-not $NoEnvFile) { $a += @('-EnvFileOverride', $Case.EnvFile) }
    $saved = @{}
    foreach ($k in @('ASANA_PAT', 'CLOUDFLARE_API_TOKEN', 'CLAUDE_ENV_FILE', 'DKJ_SECRETS_FILE', 'OneDrive', 'OneDriveCommercial')) {
        $saved[$k] = [Environment]::GetEnvironmentVariable($k)
        [Environment]::SetEnvironmentVariable($k, $null)
    }
    foreach ($k in $MachineEnv.Keys) { [Environment]::SetEnvironmentVariable($k, $MachineEnv[$k]) }
    try { $out = & powershell.exe @a 2>&1 }
    finally { foreach ($k in $saved.Keys) { [Environment]::SetEnvironmentVariable($k, $saved[$k]) } }
    $envText = if (Test-Path -LiteralPath $Case.EnvFile) { [System.IO.File]::ReadAllText($Case.EnvFile) } else { '' }
    return [pscustomobject]@{ Code = $LASTEXITCODE; Out = ($out -join "`n"); Env = $envText }
}

try {
    # both keys in the file -> both loaded, values never in output
    $c = New-Case
    [System.IO.File]::WriteAllText($c.Secrets, "# comment`nASANA_PAT=pat-SECRET-1`nexport CLOUDFLARE_API_TOKEN=`"cf-SECRET-2`"`nOTHER=leak-SECRET-3`n")
    $r = Invoke-Hook $c
    Assert-True ($r.Code -eq 0 -and $r.Out -match 'loaded ASANA_PAT, CLOUDFLARE_API_TOKEN') 'both keys loaded, exit 0'
    Assert-True ($r.Out -cnotmatch 'SECRET-\d') 'no value reaches output'
    Assert-True ($r.Env -match "export ASANA_PAT='pat-SECRET-1'" -and $r.Env -match "export CLOUDFLARE_API_TOKEN='cf-SECRET-2'") 'values written to the env file, quotes stripped'
    Assert-True ($r.Env -notmatch 'OTHER' -and $r.Env -notmatch 'leak') 'a key off the allow-list is never written'

    # the file wins over a stale machine variable
    $c = New-Case
    [System.IO.File]::WriteAllText($c.Secrets, "ASANA_PAT=fresh`n")
    $r = Invoke-Hook $c -MachineEnv @{ ASANA_PAT = 'stale' }
    Assert-True ($r.Env -match "export ASANA_PAT='fresh'") 'the file wins over a set variable'
    Assert-True ($r.Out -match 'missing everywhere: CLOUDFLARE_API_TOKEN') 'a key in neither place is named as missing'

    # machine variable fills a key the file lacks -> reported, not missing
    $c = New-Case
    [System.IO.File]::WriteAllText($c.Secrets, "ASANA_PAT=x`n")
    $r = Invoke-Hook $c -MachineEnv @{ CLOUDFLARE_API_TOKEN = 'm' }
    Assert-True ($r.Out -match 'From the machine instead: CLOUDFLARE_API_TOKEN' -and $r.Out -notmatch 'missing everywhere') 'a machine-only key is reported as such'

    # a single quote in a value is escaped for the shell
    $c = New-Case
    [System.IO.File]::WriteAllText($c.Secrets, "ASANA_PAT=a'b`n")
    $r = Invoke-Hook $c
    Assert-True ($r.Env -match [regex]::Escape("export ASANA_PAT='a'\''b'")) 'a single quote is POSIX-escaped'

    # a control character in a value is skipped and named
    $c = New-Case
    [System.IO.File]::WriteAllText($c.Secrets, "ASANA_PAT=a" + [char]0x07 + "b`n")
    $r = Invoke-Hook $c
    Assert-True ($r.Env -notmatch 'ASANA_PAT' -and $r.Out -match 'skipped ASANA_PAT') 'a control character is refused and named'

    # existing env-file content is kept (append, not overwrite)
    $c = New-Case
    [System.IO.File]::WriteAllText($c.EnvFile, "export KEEP=1`n")
    [System.IO.File]::WriteAllText($c.Secrets, "ASANA_PAT=x`n")
    $r = Invoke-Hook $c
    Assert-True ($r.Env -match 'export KEEP=1' -and $r.Env -match 'ASANA_PAT') 'the env file is appended to, not overwritten'

    # no CLAUDE_ENV_FILE -> nothing written, says so
    $c = New-Case
    [System.IO.File]::WriteAllText($c.Secrets, "ASANA_PAT=x`n")
    $r = Invoke-Hook $c -NoEnvFile
    Assert-True ($r.Code -eq 0 -and $r.Out -match 'no CLAUDE_ENV_FILE' -and -not (Test-Path -LiteralPath $c.EnvFile)) 'without CLAUDE_ENV_FILE nothing is written'

    # inline comment, lowercase key, CRLF, and a later refused line dropping an earlier value
    $c = New-Case
    [System.IO.File]::WriteAllText($c.Secrets, "asana_pat=lower`r`nCLOUDFLARE_API_TOKEN=cf # note`r`nASANA_PAT=ok`r`nASANA_PAT=a" + [char]0x07 + "b`r`n")
    $r = Invoke-Hook $c
    Assert-True ($r.Env -match "export CLOUDFLARE_API_TOKEN='cf'`n") 'an unquoted inline # comment is cut off, CRLF tolerated'
    Assert-True ($r.Env -notmatch 'lower') 'a lowercase key is not the allow-listed key'
    Assert-True ($r.Env -notmatch 'ASANA_PAT' -and $r.Out -match 'skipped ASANA_PAT') 'a refused later line drops the earlier value'

    # lookup: DKJ_SECRETS_FILE is used without the override
    $c = New-Case
    [System.IO.File]::WriteAllText($c.Secrets, "ASANA_PAT=via-var`n")
    $r = Invoke-Hook $c -Lookup -MachineEnv @{ DKJ_SECRETS_FILE = $c.Secrets }
    Assert-True ($r.Env -match "ASANA_PAT='via-var'") 'DKJ_SECRETS_FILE names the file'

    # lookup: %OneDrive%\.dkj\secrets.env when DKJ_SECRETS_FILE is unset
    $c = New-Case
    $od = Join-Path (Split-Path $c.Secrets) 'OneDrive'
    New-Item -ItemType Directory -Path (Join-Path $od '.dkj') -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $od '.dkj\secrets.env'), "ASANA_PAT=via-onedrive`n")
    $r = Invoke-Hook $c -Lookup -MachineEnv @{ OneDrive = $od }
    Assert-True ($r.Env -match "ASANA_PAT='via-onedrive'") '%OneDrive% is the default location'

    # lookup: a DKJ_SECRETS_FILE naming nothing is reported, not silently replaced by OneDrive
    Remove-Item -LiteralPath $c.EnvFile -Force
    $r = Invoke-Hook $c -Lookup -MachineEnv @{ OneDrive = $od; DKJ_SECRETS_FILE = (Join-Path $od 'nope.env') }
    Assert-True ($r.Out -match 'nope\.env does not exist' -and $r.Env -notmatch 'via-onedrive') 'a dangling DKJ_SECRETS_FILE is named, never shadowed'

    # a file inside a git working tree is refused
    $c = New-Case
    $repo = Join-Path (Split-Path $c.Secrets) 'repo'
    New-Item -ItemType Directory -Path (Join-Path $repo '.git') -Force | Out-Null
    $c.Secrets = Join-Path $repo 'secrets.env'
    [System.IO.File]::WriteAllText($c.Secrets, "ASANA_PAT=in-repo`n")
    $r = Invoke-Hook $c
    Assert-True ($r.Code -eq 0 -and $r.Out -match 'inside a git working tree' -and $r.Env -notmatch 'in-repo') 'a secrets file inside a repo is refused'

    # no secrets file anywhere -> one quiet line, exit 0
    $c = New-Case
    $r = Invoke-Hook $c -Lookup
    Assert-True ($r.Code -eq 0 -and $r.Out -match 'no cloud secrets file' -and ($r.Out -split "`n").Count -eq 1) 'missing file is one quiet line'
} finally {
    foreach ($t in $script:trees) { Remove-Item -LiteralPath $t -Recurse -Force -ErrorAction SilentlyContinue }
}

Write-Host ''
Write-Host "secrets-env-sessioncheck: $script:pass passed, $script:fail failed"
if ($script:fail -gt 0) { exit 1 }
exit 0
