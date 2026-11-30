<#
.SYNOPSIS
    SessionStart check of the workflow plugin: loads a named allow-list of tokens from a cloud-synced
    secrets file into the session, and says which are present (issue #4626).

.DESCRIPTION
    WHY. The shared scripts read their credentials from the session environment only -- ASANA_PAT
    (notify-live, build-backlog-page, move-asana-task, report-issue's mirror) and CLOUDFLARE_API_TOKEN
    (publish-page). That rule stays: never a seam answer, never a file in a repo. But nothing put them
    INTO the environment, so every machine needed them set by hand and they drifted. Measured on a
    release day (November 30, 2026): ASANA_PAT on the machine was an expired token and
    CLOUDFLARE_API_TOKEN was absent, while both current values sat in the owner's OneDrive-synced file.
    The source of truth was already in the cloud; this check is the last metre.

    WHERE THE FILE IS, first hit wins:
      1. DKJ_SECRETS_FILE -- a user-level environment variable naming the file (any synced folder).
      2. %OneDrive%\.dkj\secrets.env
      3. %OneDriveCommercial%\.dkj\secrets.env
    A set DKJ_SECRETS_FILE that names no file is reported, never silently replaced by the OneDrive one.
    A file inside a git working tree is refused: one 'git add -A' would publish every token. No file at
    all is one quiet line, not an error.

    THE FORMAT is a plain .env: KEY=value per line, an optional leading 'export ', optional matching
    quotes around the value, '#' comment lines and blank lines ignored, and an unquoted value cut at an
    inline ' #'. The last line for a key decides.

    WHAT IT LOADS: only the keys in Get-SecretEnvKeys below, never the whole file. A value carrying a
    control character (a newline could forge a second line in the env file) is skipped and named.

    PRECEDENCE: the file wins over a variable already set on the machine, because the stale machine
    variable is exactly what failed in the measurement.

    HOW IT REACHES THE SESSION: Claude Code hands a SessionStart hook CLAUDE_ENV_FILE, a shell script
    it sources before every Bash tool command. Each key is appended there as export KEY='value', with a
    single quote escaped the POSIX way, so the shell never expands it. Only the Bash tool sources that
    file: the shared scripts are normally started from Bash (powershell -File ...), so they inherit the
    values; the PowerShell tool does not. The check runs again on resume, clear and compact, and may
    append the same lines again, which is harmless: the last export wins with the same value. Without
    CLAUDE_ENV_FILE (run by hand, or an older harness) nothing is written and the report says so.

    THE COST, stated: the tokens are ambient to every Bash command, so anything that echoes its
    environment (env, printenv, set -x) would put one in the transcript. That is why the allow-list holds
    only the keys a shared script reads, and why widening it is a decision, not a convenience.

    A VALUE NEVER REACHES OUTPUT. The report names keys and the file's path only. A value is read into
    memory and written to CLAUDE_ENV_FILE, and nowhere else.

    The script ALWAYS ends with exit 0 -- a session start must never strand here.

.PARAMETER SecretsFileOverride
    (Optional, for tests) The secrets file instead of the lookup above.

.PARAMETER EnvFileOverride
    (Optional, for tests) The file to append to instead of CLAUDE_ENV_FILE.
#>
[CmdletBinding()]
param(
    [string]$SecretsFileOverride = '',
    [string]$EnvFileOverride = ''
)

Set-StrictMode -Version Latest

# The keys the shared scripts read. Adding one here is the whole change for a new token.
function Get-SecretEnvKeys { return @('ASANA_PAT', 'CLOUDFLARE_API_TOKEN') }

function Format-SafeText([string]$Text, [int]$Max = 300) {
    $s = ((((($Text) -replace '\s+', ' ') -replace '\p{C}', '') -replace '\[', '(') -replace '\]', ')').Trim()
    if ($s.Length -gt $Max) { $s = $s.Substring(0, $Max) + '...' }
    return $s
}

function Resolve-SecretsFile {
    if ($SecretsFileOverride) { return $SecretsFileOverride }
    # A set DKJ_SECRETS_FILE is the person's explicit choice: it is used even when it names nothing, and the
    # report says so, rather than silently falling back to a OneDrive file they chose not to use.
    if ($env:DKJ_SECRETS_FILE) { return $env:DKJ_SECRETS_FILE }
    foreach ($root in @($env:OneDrive, $env:OneDriveCommercial)) {
        if (-not $root) { continue }
        $p = Join-Path $root '.dkj\secrets.env'
        if (Test-Path -LiteralPath $p -PathType Leaf) { return $p }
    }
    return ''
}

# True when the file sits inside a git working tree -- where one 'git add -A' would commit every token.
# A walk up the parents for '.git' (a directory, or a worktree's file), so no git process is started.
function Test-InsideGitTree([string]$Path) {
    $dir = [System.IO.Path]::GetDirectoryName([System.IO.Path]::GetFullPath($Path))
    while ($dir) {
        if (Test-Path -LiteralPath (Join-Path $dir '.git')) { return $true }
        $dir = [System.IO.Path]::GetDirectoryName($dir)
    }
    return $false
}

# Reads KEY=value pairs for the allow-listed keys only. Returns @{ Values = @{}; Rejected = @() }.
function Read-SecretsFile([string]$Path, [string[]]$Keys) {
    $values = @{}
    $rejected = New-Object System.Collections.Generic.List[string]
    foreach ($line in [System.IO.File]::ReadAllLines($Path)) {
        $t = $line.Trim()
        if (-not $t -or $t.StartsWith('#')) { continue }
        $t = $t -replace '^export\s+', ''
        $eq = $t.IndexOf('=')
        if ($eq -lt 1) { continue }
        $k = $t.Substring(0, $eq).Trim()
        if ($Keys -cnotcontains $k) { continue }
        $v = $t.Substring($eq + 1).Trim()
        if ($v.Length -ge 2 -and (($v[0] -eq '"' -and $v[-1] -eq '"') -or ($v[0] -eq "'" -and $v[-1] -eq "'"))) {
            $v = $v.Substring(1, $v.Length - 2)
        } else {
            # An unquoted value ends at ' #', the usual .env inline comment; a token never holds one.
            $v = ($v -replace '\s+#.*$', '').Trim()
        }
        if (-not $v) { continue }
        # The LAST line for a key decides, and a refused value drops any earlier one rather than keeping it.
        if ($v -match '\p{C}') { $values.Remove($k); if (-not $rejected.Contains($k)) { $rejected.Add($k) }; continue }
        $values[$k] = $v
        [void]$rejected.Remove($k)
    }
    return @{ Values = $values; Rejected = @($rejected) }
}

try {
    $keys = @(Get-SecretEnvKeys)
    $path = Resolve-SecretsFile
    $envFile = if ($EnvFileOverride) { $EnvFileOverride } else { "$env:CLAUDE_ENV_FILE" }

    $refusal = ''
    if ($path -and -not (Test-Path -LiteralPath $path -PathType Leaf)) {
        $refusal = "$(Format-SafeText $path) does not exist -- nothing loaded."
    } elseif ($path -and (Test-InsideGitTree $path)) {
        $refusal = "$(Format-SafeText $path) sits inside a git working tree, where a commit would publish every token -- refused, nothing loaded. Move it to a synced folder outside any repo."
    }
    if (-not $path -or $refusal) {
        $set = @($keys | Where-Object { [Environment]::GetEnvironmentVariable($_) })
        $missing = @($keys | Where-Object { $set -notcontains $_ })
        $line = if ($refusal) { "secrets-env-sessioncheck: $refusal" }
                else { 'secrets-env-sessioncheck: no cloud secrets file (DKJ_SECRETS_FILE, or %OneDrive%\.dkj\secrets.env) -- nothing loaded.' }
        if ($missing.Count -gt 0) { $line += ' Not set on this machine: ' + ($missing -join ', ') + '.' }
        Write-Host $line
        exit 0
    }

    $read = Read-SecretsFile -Path $path -Keys $keys
    $loaded = @($keys | Where-Object { $read.Values.ContainsKey($_) })
    $fromMachine = @($keys | Where-Object { -not $read.Values.ContainsKey($_) -and [Environment]::GetEnvironmentVariable($_) })
    $missing = @($keys | Where-Object { $loaded -notcontains $_ -and $fromMachine -notcontains $_ })

    $written = $false
    if ($loaded.Count -gt 0 -and $envFile) {
        $sb = New-Object System.Text.StringBuilder
        foreach ($k in $loaded) {
            $q = $read.Values[$k] -replace "'", "'\''"
            [void]$sb.Append("export $k='$q'`n")
        }
        # Appended, never overwritten: another SessionStart hook may write to the same file.
        [System.IO.File]::AppendAllText($envFile, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))
        $written = $true
    }

    $safePath = Format-SafeText $path
    if ($loaded.Count -gt 0 -and $written) {
        $line = "secrets-env-sessioncheck: loaded $($loaded -join ', ') from $safePath for this session's Bash commands."
    } elseif ($loaded.Count -gt 0) {
        $line = "secrets-env-sessioncheck: $($loaded -join ', ') found in $safePath, but no CLAUDE_ENV_FILE to load them into -- nothing loaded."
    } else {
        $line = "secrets-env-sessioncheck: $safePath holds none of $($keys -join ', ')."
    }
    if ($fromMachine.Count -gt 0) { $line += ' From the machine instead: ' + ($fromMachine -join ', ') + '.' }
    Write-Host $line
    if ($read.Rejected.Count -gt 0) {
        Write-Host ('  [WARN] skipped ' + ($read.Rejected -join ', ') + ': the value carries a control character.')
    }
    if ($missing.Count -gt 0) {
        Write-Host ('  [WARN] missing everywhere: ' + ($missing -join ', ') + " -- add it to $safePath (KEY=value).")
    }
} catch {
    $safe = (((($_.Exception.Message) -replace '\s+', ' ') -replace '\p{C}', '') -replace '\[', '(') -replace '\]', ')'
    Write-Host ('secrets-env-sessioncheck skipped due to an error: ' + $safe.Trim())
}
exit 0
