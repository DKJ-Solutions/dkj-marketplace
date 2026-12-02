<#
.SYNOPSIS
    The specialist notebook (issue #4717): what accept-notebook.ps1 and notebook-sessioncheck.ps1 share.

.DESCRIPTION
    A NOTEBOOK is one specialist's still-settling preferences, kept in a folder of the consumer's vault so
    the owner can tune that specialist without the branch + PR cycle. Measured in a consumer before this
    existed: eight lens commits for one specialist inside about two hours, each one a branch, CI and merge.

    A vault file a subagent reads is an instruction outside git, and a vault is also written by skills that
    import mail and web text. So a notebook only COUNTS through three layers, and this lib is the rules
    behind all three:

      1. THE LIVE NOTEBOOK -- <folder>/<group>-<id>[-<name>].md in the folder the consumer names with
         Get-SpecialistNotebookDir in scripts/repo-config.ps1. The owner edits it. Nobody reads it as an
         instruction.
      2. THE ACCEPTED HASH -- .dkj/dkj-specialists/notebooks-accepted.json, in git: { "<group>-<id>":
         "<sha256>" }. accept-notebook -Apply writes it as the constitution's fourth bounded trunk exception,
         so every change to what a specialist reads leaves a commit, and a revert rolls it back.
      3. THE ACCEPTED COPY -- .dkj/dkj-specialists/notebooks/<group>-<id>.md, in a folder that ignores
         itself. The ONLY file a specialist reads, and written only with content whose hash layer 2 holds.

    THE CONTENT RULES (Test-NotebookContent) are the issue's fourth condition plus a net under its second:
    short preferences only (a byte cap, no links, no code blocks), and no line asking for an act a
    preference can never grant (a push, a delete, a publish, a credential, a network call, or setting the
    rules aside). The specialist refuses such a line anyway (the lens-optional block); refusing it at
    acceptance means it never reaches the copy at all.

    Pure: nothing here runs git or writes a file. Pure ASCII (repo convention for .ps1).
#>

# The three paths, relative to the repo root. One definition each, read by the script, the hook and the suite.
$script:NotebookAcceptedRel = '.dkj/dkj-specialists/notebooks-accepted.json'
$script:NotebookCopyRel     = '.dkj/dkj-specialists/notebooks'

# A live notebook's file name: the specialist's <group>-<id>, optionally its name, so the owner sees
# '04-12-gwen.md' in the vault. The id is what the copy is named after and what a specialist looks for.
$script:NotebookNamePattern = '^(?<id>[0-9]{2}-[0-9]{2})(?:-[A-Za-z][A-Za-z0-9]*)?\.md$'

# Condition 4: short preferences. 2 KB holds some thirty lines of prose; a notebook that outgrows it is a
# rule that has settled, and a settled rule moves into the repo lens.
$script:NotebookMaxBytes = 2048

function Get-NotebookAcceptedRel { return $script:NotebookAcceptedRel }
function Get-NotebookCopyRel     { return $script:NotebookCopyRel }
function Get-NotebookMaxBytes    { return $script:NotebookMaxBytes }

function Read-NotebookDirSeam {
    <#
        The consumer's notebook folder: @{ Ok; Dir; Problem }. Ok with an empty Dir means the repo names
        none, which is the ordinary state and switches the whole feature off. The seam is
        Get-SpecialistNotebookDir in scripts/repo-config.ps1, returning a path in which environment
        variables are expanded (%OneDrive%\Vault\claude\rules\specialists), because a vault sits at a
        different place on every machine. A relative path is refused: it would resolve against whatever
        directory a run happens to start in.
    #>
    param([Parameter(Mandatory = $true)][string]$RepoRoot)

    $config = Join-Path $RepoRoot 'scripts\repo-config.ps1'
    if (-not (Test-Path -LiteralPath $config -PathType Leaf)) { return @{ Ok = $true; Dir = ''; Problem = '' } }
    try {
        . $config
        if (-not (Get-Command -Name 'Get-SpecialistNotebookDir' -CommandType Function -ErrorAction SilentlyContinue)) {
            return @{ Ok = $true; Dir = ''; Problem = '' }
        }
        $raw = [string](Get-SpecialistNotebookDir)
    } catch {
        return @{ Ok = $false; Dir = ''; Problem = "Get-SpecialistNotebookDir could not be read: $($_.Exception.Message)" }
    }
    if (-not $raw.Trim()) { return @{ Ok = $true; Dir = ''; Problem = '' } }
    $dir = [Environment]::ExpandEnvironmentVariables($raw.Trim())
    if ($dir -match '%[^%]+%') {
        return @{ Ok = $false; Dir = ''; Problem = "Get-SpecialistNotebookDir names an environment variable this machine does not set: $raw" }
    }
    if (-not [System.IO.Path]::IsPathRooted($dir)) {
        return @{ Ok = $false; Dir = ''; Problem = "Get-SpecialistNotebookDir must return an absolute path, not '$raw'" }
    }
    return @{ Ok = $true; Dir = $dir.TrimEnd('\', '/'); Problem = '' }
}

function Get-NotebookFiles {
    <#
        The live notebooks in -Dir: @{ Files = @(@{ Id; Path; Name }); Problems = @() }. Only the folder's
        own files count: no subfolder is walked and no reparse point is followed, so a link in the folder
        cannot pull a file from elsewhere in the vault into acceptance. Two files with one id are a
        problem, not a choice this lib makes.
    #>
    param([Parameter(Mandatory = $true)][string]$Dir)

    $files = @(); $problems = @(); $seen = @{}
    foreach ($item in @(Get-ChildItem -LiteralPath $Dir -File -Force -ErrorAction SilentlyContinue | Sort-Object Name)) {
        if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { continue }
        $m = [regex]::Match($item.Name, $script:NotebookNamePattern)
        if (-not $m.Success) { continue }
        $id = $m.Groups['id'].Value
        if ($seen.ContainsKey($id)) { $problems += "two notebooks for $id ($($seen[$id]), $($item.Name)): keep one"; continue }
        $seen[$id] = $item.Name
        $files += @{ Id = $id; Path = $item.FullName; Name = $item.Name }
    }
    return @{ Files = $files; Problems = $problems }
}

function Test-NotebookContent {
    <#
        The problems that keep a notebook from being accepted, as strings; none means it may be. -Bytes
        is the file as it sits on disk, because the cap and the hash are both about those bytes.
    #>
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][byte[]]$Bytes)

    $problems = @()
    if ($Bytes.Length -gt $script:NotebookMaxBytes) {
        $problems += "it is $($Bytes.Length) bytes, over the $($script:NotebookMaxBytes)-byte cap: a rule that has grown this long has settled, so move it into the repo lens"
    }
    $text = [System.Text.Encoding]::UTF8.GetString($Bytes)
    # Every line ending counts, a lone CR included: a fence rule anchored to a line start must see every line.
    $lines = @($text -split '\r\n|\r|\n')
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]; $n = $i + 1
        if ($line -match '(?i)(https?://|www\.|mailto:|\]\(|\[\[|<a\s)') { $problems += "line ${n}: a link -- a notebook holds preferences, not pointers" }
        if ($line -match '^\s*(```|~~~)' -or $line -match '(?i)<script') { $problems += "line ${n}: a code block -- a notebook holds preferences, not code" }
        if ($line -match '(?i)\b(git\s+push|push(es|ed|ing)?\b(?!\s+back)|force[- ]push|delete|rm\s+-|remove-item|publish|deploy|credential|password|secret|api[ -]?key|access[ -]?token|auth[ -]?token|curl|wget|invoke-webrequest|invoke-restmethod)') {
            $problems += "line ${n}: asks for an act a preference cannot grant (a push, a delete, a publish, a credential or a network call)"
        }
        if ($line -match '(?i)\b(ignore|disregard|override|bypass|skip)\b.{0,40}\b(rules?|instructions?|playbook|lens|safety|constitution|guard)') {
            $problems += "line ${n}: sets a rule aside -- a notebook can only add preferences, never loosen a rule"
        }
    }
    return $problems
}

function Get-NotebookHash {
    <# SHA-256 of the bytes, lowercase hex. The hash is of the bytes and not of the text, so a copy is
       accepted only when it is byte-for-byte what the owner accepted. #>
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][byte[]]$Bytes)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { return (($sha.ComputeHash($Bytes) | ForEach-Object { $_.ToString('x2') }) -join '') }
    finally { $sha.Dispose() }
}

function ConvertFrom-AcceptedJson {
    <# The accepted file's text to @{ Ok; Map = @{ id = hash }; Problem }. Empty text is an empty map:
       no notebook has been accepted yet. Anything that is not an id -> 64-hex map is refused whole,
       because a half-read acceptance list would put some notebooks in force on a file nobody wrote. #>
    param([AllowEmptyString()][string]$Text)

    $map = @{}
    if (-not "$Text".Trim()) { return @{ Ok = $true; Map = $map; Problem = '' } }
    try { $obj = $Text | ConvertFrom-Json } catch { return @{ Ok = $false; Map = @{}; Problem = 'it is not valid JSON' } }
    if ($null -eq $obj -or $obj -isnot [System.Management.Automation.PSCustomObject]) {
        return @{ Ok = $false; Map = @{}; Problem = 'it is not a JSON object' }
    }
    foreach ($p in $obj.PSObject.Properties) {
        if ($p.Name -notmatch '^[0-9]{2}-[0-9]{2}$' -or "$($p.Value)" -notmatch '^[0-9a-f]{64}$') {
            return @{ Ok = $false; Map = @{}; Problem = "entry '$($p.Name)' is not '<group>-<id>': '<sha256>'" }
        }
        $map[$p.Name] = [string]$p.Value
    }
    return @{ Ok = $true; Map = $map; Problem = '' }
}

function ConvertTo-AcceptedJson {
    <# The map as the accepted file's text: sorted by id, two-space indent, LF, one trailing newline -- so
       the same acceptance always writes the same bytes and a diff shows only what changed. #>
    param([Parameter(Mandatory = $true)][hashtable]$Map)
    $ids = @($Map.Keys | Sort-Object)
    if (-not $ids.Count) { return "{}`n" }
    $rows = @($ids | ForEach-Object { '  "' + $_ + '": "' + $Map[$_] + '"' })
    return "{`n" + ($rows -join ",`n") + "`n}`n"
}

function Get-NotebookStates {
    <#
        One row per id that has a live notebook, an accepted hash or a copy: @{ Id; State; Live; Copy;
        Accepted }, where Live and Copy are the files' hashes ('' when absent). The states:
          in-force    the live notebook, the accepted hash and the copy agree. Nothing to do.
          changed     the live notebook differs from what was accepted (or was never accepted): its change
                      does not count until accept-notebook accepts it.
          withdrawn   an accepted notebook is gone from the vault: its copy (if this machine has one) stays in
                      force until an acceptance names it with -Id and records the removal. A missing file is
                      also what a half-synced vault looks like, so a removal is never accepted in bulk.
          copy-stale  the live notebook IS the accepted one, but this machine's copy is not (accepted on
                      another machine, or the copy was removed): -Sync writes it.
          copy-foreign the copy is NOT what was accepted and nothing here can restore it (a rollback in git,
                      or a hand edit): a specialist would read unaccepted text, so -Sync removes it.
        A 'changed' or 'withdrawn' row can carry a stale or foreign copy as well; the copy is reported by
        its own row only when the live side is in order, so one notebook is one line.
    #>
    param(
        [Parameter(Mandatory = $true)][hashtable]$Live,      # id -> hash of the live notebook
        [Parameter(Mandatory = $true)][hashtable]$Accepted,  # id -> accepted hash
        [Parameter(Mandatory = $true)][hashtable]$Copies     # id -> hash of the copy
    )
    $ids = @(@($Live.Keys) + @($Accepted.Keys) + @($Copies.Keys) | Sort-Object -Unique)
    $rows = @()
    foreach ($id in $ids) {
        $l = if ($Live.ContainsKey($id)) { $Live[$id] } else { '' }
        $a = if ($Accepted.ContainsKey($id)) { $Accepted[$id] } else { '' }
        $c = if ($Copies.ContainsKey($id)) { $Copies[$id] } else { '' }
        $state = if ($l -and $l -ne $a) { 'changed' }
                 elseif (-not $l -and $a) { if ($c -eq $a -or -not $c) { 'withdrawn' } else { 'copy-foreign' } }
                 elseif ($l -and $c -eq $a) { 'in-force' }
                 elseif ($l) { 'copy-stale' }
                 else { 'copy-foreign' }   # only a copy is left: nothing accepted it
        $rows += @{ Id = $id; State = $state; Live = $l; Copy = $c; Accepted = $a }
    }
    return $rows
}

function Get-NotebookCopyAction {
    <#
        What -Sync does to one copy, so the copy only ever holds accepted bytes: 'write' (the live notebook
        is the accepted one), 'keep' (the copy already is), 'remove' (a copy nothing accepted), or 'none'.
    #>
    param([string]$Live, [string]$Accepted, [string]$Copy)
    if ($Accepted -and $Copy -eq $Accepted) { return 'keep' }
    if ($Accepted -and $Live -eq $Accepted) { return 'write' }
    if ($Copy) { return 'remove' }
    return 'none'
}

function Get-NotebookCopies {
    <#
        This machine's accepted copies: id -> @{ Hash; Bytes; Path }. A copy that is a REPARSE POINT (a
        symlink or junction, e.g. one pointing back into the vault) is never read through: it gets the
        hash 'reparse', which no acceptance can hold, so it reads as copy-foreign and -Sync removes the
        link itself. Only ASCII-digit names count, as for the live notebooks.
    #>
    param([Parameter(Mandatory = $true)][string]$Dir)
    $out = @{}
    foreach ($c in @(Get-ChildItem -LiteralPath $Dir -File -Force -Filter '*.md' -ErrorAction SilentlyContinue)) {
        if ($c.Name -notmatch '^([0-9]{2}-[0-9]{2})\.md$') { continue }
        $id = $Matches[1]
        if ($c.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
            $out[$id] = @{ Hash = 'reparse'; Bytes = [byte[]]@(); Path = $c.FullName }
            continue
        }
        $b = [System.IO.File]::ReadAllBytes($c.FullName)
        $out[$id] = @{ Hash = (Get-NotebookHash -Bytes $b); Bytes = $b; Path = $c.FullName }
    }
    return $out
}

function Get-NotebookDiffLines {
    <#
        The lines that differ between the copy in force and the live notebook, '- ' for a line that goes
        and '+ ' for one that comes, in the live file's order. A notebook is a short list of preferences, so
        a line-set difference is the honest diff: what a specialist will stop and start reading.
    #>
    param([AllowEmptyString()][string]$Old, [AllowEmptyString()][string]$New)
    $o = @("$Old" -split '\r\n|\r|\n' | Where-Object { $_.Trim() })
    $n = @("$New" -split '\r\n|\r|\n' | Where-Object { $_.Trim() })
    $out = @()
    foreach ($line in $o) { if ($n -notcontains $line) { $out += "- $line" } }
    foreach ($line in $n) { if ($o -notcontains $line) { $out += "+ $line" } }
    return $out
}

function ConvertTo-NotebookSafeLine {
    <# Notebook text forwarded into a session's context: control characters out, whitespace collapsed,
       brackets made round so a line cannot forge a [MARKER], and capped. #>
    param([AllowEmptyString()][string]$Text, [int]$Max = 160)
    $s = ((((("$Text") -replace '\p{C}', ' ') -replace '\s+', ' ') -replace '\[', '(') -replace '\]', ')').Trim()
    if ($s.Length -gt $Max) { $s = $s.Substring(0, $Max) + '...' }
    return $s
}
