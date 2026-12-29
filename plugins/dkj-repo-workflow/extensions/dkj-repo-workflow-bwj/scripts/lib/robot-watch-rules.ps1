<#
.SYNOPSIS
    The rules of robot-watch.ps1 (#5481): which Asana card the next robot round is for, what the state
    file remembers, and how the round is started.

.DESCRIPTION
    Everything here is pure or injectable: the Asana reader (-Get), the checkout readiness check, the
    round runner and the clock are passed in, so scripts/tests/bwj-robot-watch.tests.ps1 runs without a
    network, without claude and without the Task Scheduler.

    THE STATE, one record per card GID:
      pending     'todo' | 'review' | ''  -- the round the card is waiting for
      mark        activity older than this was seen by the last round (its start)
      roundEnd    the end of that round: the account's own system stories before it are the round's
      activityAt  the newest activity already counted
      modifiedAt  the card's modified_at at the last read; stories are read only when it differs
      offered     the repo slugs that already had the card in this cycle
      claimedBy   the slug whose failed round claimed the card: no other store gets it
      attempts, retryAfter, lastExit
    Beside the cards: checkouts (why one is not ready), boards (each checkout's last known slug, board and
    review code, for when its config may not be loaded), rounds (the last 24 hours, for the caps, which
    activity never resets) and capped (the cap lines already logged).

    NO CARD TEXT leaves this file: the prompt, the command line, the state and the log carry GIDs only.

    Pure ASCII (repo convention for .ps1).
#>

. (Join-Path $PSScriptRoot 'asana-section-lib.ps1')

$script:RobotRetryMinutes = 125
$script:RobotMaxAttempts = 3
$script:RobotMaxRoundsPerCardPerDay = 5
$script:RobotDkjSlug = 'DKJ-Solutions/dkj-marketplace'
$script:RobotLogKeep = 500

# --- preconditions, lock, state, log ------------------------------------------------------------------

function Get-RobotPreconditionProblem {
    <# Pure: every reason no tick may run, as lines. Only presence is judged; no value is echoed. #>
    param([string]$Marker = '', [bool]$HasApiKey = $false, [bool]$HasToken = $false, [string]$TokenProblem = '')
    if ($Marker -ne '1') { 'DKJ_ROBOT_MACHINE is not 1: this is not the robot machine (robot-machine, requirement 11).' }
    if (-not $HasApiKey) { 'ANTHROPIC_API_KEY is not set: the robot runs on a Console API key, never on a subscription login.' }
    if (-not $HasToken) {
        if ($TokenProblem) { $TokenProblem }
        else { 'ASANA_ROBOT_PAT is missing: put the token of the robot''s Asana account in the environment or in the cloud secrets file.' }
    }
}

function Enter-RobotLock {
    <# The open lock stream, or $null when another tick holds it. A crash releases it with the handle. #>
    param([Parameter(Mandatory = $true)][string]$StateDir)
    if (-not (Test-Path -LiteralPath $StateDir -PathType Container)) { [void](New-Item -ItemType Directory -Path $StateDir -Force) }
    try {
        return [System.IO.File]::Open((Join-Path $StateDir 'lock'), [System.IO.FileMode]::OpenOrCreate, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None)
    } catch [System.IO.IOException] {
        return $null
    }
}

function New-RobotState { return @{ cards = @{}; checkouts = @{}; boards = @{}; rounds = @(); capped = @{} } }

function ConvertTo-RobotStateJson {
    param([Parameter(Mandatory = $true)][hashtable]$State)
    return (ConvertTo-Json -InputObject @{ version = 1; cards = $State.cards; checkouts = $State.checkouts
            boards = $State.boards; rounds = @($State.rounds); capped = $State.capped } -Depth 6)
}

function Read-RobotState {
    <# The state file, or a new state where there is none. A file that cannot be read as state THROWS:
       starting over would restart paid rounds. #>
    param([Parameter(Mandatory = $true)][string]$StateDir)
    $path = Join-Path $StateDir 'state.json'
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return (New-RobotState) }
    $bad = "The state file $path is corrupt. Repair or delete it by hand; deleting it offers every card to the robot again, which costs rounds."
    try { $data = ConvertFrom-Json -InputObject ([System.IO.File]::ReadAllText($path)) } catch { throw $bad }
    if ($null -eq $data -or -not $data.PSObject.Properties['version'] -or -not $data.PSObject.Properties['cards'] -or $data.version -ne 1) { throw $bad }
    $state = New-RobotState
    foreach ($p in @($data.cards.PSObject.Properties)) {
        $card = New-RobotCardRecord
        foreach ($f in @($card.Keys)) {
            if ($p.Value.PSObject.Properties[$f]) { $card[$f] = $p.Value.$f }
        }
        # PowerShell 7 reads an ISO string back as a DateTime; the record keeps strings.
        foreach ($f in @('mark', 'roundEnd', 'activityAt', 'modifiedAt', 'retryAfter')) { $card[$f] = ConvertTo-RobotStamp $card[$f] }
        $card.offered = @(@($card.offered) | Where-Object { $_ })
        $state.cards[$p.Name] = $card
    }
    if ($data.PSObject.Properties['checkouts'] -and $data.checkouts) {
        foreach ($p in @($data.checkouts.PSObject.Properties)) { $state.checkouts[$p.Name] = [string]$p.Value }
    }
    if ($data.PSObject.Properties['boards'] -and $data.boards) {
        foreach ($p in @($data.boards.PSObject.Properties)) {
            $state.boards[$p.Name] = @{ slug = [string]$p.Value.slug; board = [string]$p.Value.board; review = [string]$p.Value.review }
        }
    }
    if ($data.PSObject.Properties['rounds']) {
        $state.rounds = @(foreach ($r in @($data.rounds)) { if ($r) { @{ at = ConvertTo-RobotStamp $r.at; cards = @($r.cards) } } })
    }
    if ($data.PSObject.Properties['capped'] -and $data.capped) {
        foreach ($p in @($data.capped.PSObject.Properties)) { $state.capped[$p.Name] = [string]$p.Value }
    }
    return $state
}

function Save-RobotState {
    <# Atomic: a temp file, then a replace. #>
    param([Parameter(Mandatory = $true)][string]$StateDir, [Parameter(Mandatory = $true)][hashtable]$State)
    $path = Join-Path $StateDir 'state.json'
    $temp = "$path.tmp"
    [System.IO.File]::WriteAllText($temp, (ConvertTo-RobotStateJson -State $State), (New-Object System.Text.UTF8Encoding($false)))
    if (Test-Path -LiteralPath $path -PathType Leaf) { [System.IO.File]::Replace($temp, $path, [NullString]::Value) }
    else { [System.IO.File]::Move($temp, $path) }
}

function Add-RobotLogLine {
    <# One line, stamped. The file is cut back to the newest lines once it holds twice as many.
       -Once leaves it out when the last line already says the same. #>
    param([Parameter(Mandatory = $true)][string]$StateDir, [Parameter(Mandatory = $true)][string]$Message, [switch]$Once)
    if (-not (Test-Path -LiteralPath $StateDir -PathType Container)) { [void](New-Item -ItemType Directory -Path $StateDir -Force) }
    $path = Join-Path $StateDir 'robot-watch.log'
    $text = ($Message -replace '\p{C}', ' ').Trim()
    $lines = @()
    if (Test-Path -LiteralPath $path -PathType Leaf) { $lines = @([System.IO.File]::ReadAllLines($path)) }
    if ($Once -and $lines.Count -gt 0 -and ($lines[-1] -replace '^\S+ ', '') -ceq $text) { return }
    $lines += "$(([DateTime]::UtcNow).ToString('yyyy-MM-ddTHH:mm:ssZ')) $text"
    if ($lines.Count -gt 2 * $script:RobotLogKeep) { $lines = $lines[($lines.Count - $script:RobotLogKeep)..($lines.Count - 1)] }
    [System.IO.File]::WriteAllLines($path, [string[]]$lines, (New-Object System.Text.UTF8Encoding($false)))
}

function New-RobotCardRecord {
    return @{ pending = ''; mark = ''; roundEnd = ''; activityAt = ''; modifiedAt = ''; offered = @(); claimedBy = ''; attempts = 0; retryAfter = ''; lastExit = $null }
}

function ConvertTo-RobotStamp {
    <# Any timestamp as a UTC ISO string with milliseconds, or ''. #>
    param($Value)
    $at = ConvertTo-AsanaInstant -Value $Value
    if ($null -eq $at) { return '' }
    return $at.ToString('yyyy-MM-ddTHH:mm:ss.fffZ', [System.Globalization.CultureInfo]::InvariantCulture)
}

# --- routing and stories ------------------------------------------------------------------------------

function Get-RobotRepoSlug {
    <# owner/repo of a GitHub remote URL, or ''. #>
    param([AllowEmptyString()][string]$Url = '')
    $m = [regex]::Match([string]$Url, 'github\.com[:/]([A-Za-z0-9._-]+)/([A-Za-z0-9._-]+?)(?:\.git)?/?\s*$')
    if (-not $m.Success) { return '' }
    return "$($m.Groups[1].Value)/$($m.Groups[2].Value)"
}

function Get-RobotTrackedSlug {
    <# owner/repo of the issue a card's 'Tracked on GitHub:' first line links, or ''. #>
    param([AllowEmptyString()][string]$Notes = '')
    $first = @(([string]$Notes).TrimStart() -split "`r?`n")[0]
    if (-not $first.StartsWith('Tracked on GitHub:', [System.StringComparison]::OrdinalIgnoreCase)) { return '' }
    $m = [regex]::Match($first, 'github\.com/([A-Za-z0-9._-]+)/([A-Za-z0-9._-]+)/issues/[0-9]+')
    if (-not $m.Success) { return '' }
    return "$($m.Groups[1].Value)/$($m.Groups[2].Value)"
}

function Get-RobotCandidates {
    <# The checkouts that may be offered this card, in their order: the tracked repo's checkout alone, or
       every store checkout of the card's board. -Checkouts carry Slug and Board; one whose board is not
       known yet ('') counts for every board, so a card is never judged without it. #>
    param([AllowEmptyString()][string]$Notes = '', [AllowEmptyString()][string]$Board = '', [AllowEmptyCollection()][object[]]$Checkouts = @())
    $slug = Get-RobotTrackedSlug -Notes $Notes
    foreach ($c in @($Checkouts)) {
        if ($c.Board -and $c.Board -ne $Board) { continue }
        if ($slug) { if ($c.Slug -ieq $slug) { $c } }
        elseif ($c.Slug -ine $script:RobotDkjSlug) { $c }
    }
}

function Test-RobotAutomationHeader {
    param([AllowEmptyString()][string]$Line = '')
    return ($Line.TrimStart().StartsWith([string][char]0x2014) -and $Line -match '(Claude Code|GitHub) automation')
}

function Get-RobotCommentKind {
    <# 'robot' (one of the automation's own comments, under its header), 'bare' (the same opening without
       a header) or 'person'. #>
    param([AllowEmptyString()][string]$Text = '')
    $lines = @(([string]$Text) -split "`r?`n" | Where-Object { $_.Trim() })
    if ($lines.Count -eq 0) { return 'person' }
    $header = Test-RobotAutomationHeader -Line $lines[0]
    $at = if ($header) { 1 } else { 0 }
    if ($lines.Count -le $at) { return 'person' }
    $body = $lines[$at].TrimStart()
    foreach ($p in @('Robot has started', 'Robot has stopped unexpectedly', 'Robot started on ', 'ROBOT STARTED', 'Robot finished on ', 'ROBOT RESULT', 'GitHub issue ')) {
        if ($body.StartsWith($p, [System.StringComparison]::Ordinal)) { return $(if ($header) { 'robot' } else { 'bare' }) }
    }
    return 'person'
}

function ConvertFrom-RobotStory {
    <# One API story as At (UTC, or $null), Author, IsComment, Kind, Subtype, IntoTodo. #>
    param([Parameter(Mandatory = $true)]$Story, [AllowEmptyString()][string]$Me = '')
    $value = { param($o, $n) if ($o -and $o.PSObject.Properties[$n]) { $o.$n } else { $null } }
    $by = & $value $Story 'created_by'
    $author = [string](& $value $by 'gid')
    $sub = [string](& $value $Story 'resource_subtype')
    $isComment = ($sub -eq 'comment_added') -or ([string](& $value $Story 'type') -eq 'comment')
    $kind = ''
    if ($isComment) {
        $kind = Get-RobotCommentKind -Text ([string](& $value $Story 'text'))
        # Under the header the comment is automation whoever's token posted it (a CI workflow may use
        # another account). Without one only the robot's own account can be the robot.
        if ($kind -eq 'bare') { $kind = if ($author -eq $Me) { 'robot' } else { 'person' } }
    }
    $section = & $value $Story 'new_section'
    return [pscustomobject]@{
        At        = ConvertTo-AsanaInstant -Value (& $value $Story 'created_at')
        Author    = $author
        IsComment = $isComment
        Kind      = $kind
        Subtype   = $sub
        IntoTodo  = ($sub -eq 'section_changed' -and (Get-SectionCode -Name ([string](& $value $section 'name'))) -eq '1')
    }
}

function Get-RobotActivityTime {
    <#
        The newest moment on this card that asks for a round again, or $null. A person's comment counts,
        from any account. In the Todo column so does a system story by another account, and by the
        robot's own account only an assignment or a move into 1. Todo made after the round ended: the
        round and the Asana workflows write under that account too.
    #>
    param(
        [AllowEmptyCollection()][object[]]$Stories = @(),
        [Parameter(Mandatory = $true)][hashtable]$Card,
        [AllowEmptyString()][string]$Me = '',
        [switch]$Review
    )
    $mark = ConvertTo-AsanaInstant -Value $Card.mark
    $seen = ConvertTo-AsanaInstant -Value $Card.activityAt
    if ($null -ne $seen -and ($null -eq $mark -or $seen -gt $mark)) { $mark = $seen }
    $end = ConvertTo-AsanaInstant -Value $Card.roundEnd
    $newest = $null
    foreach ($s in @($Stories)) {
        if ($null -eq $s.At -or ($null -ne $mark -and $s.At -le $mark)) { continue }
        $counts = $false
        if ($s.IsComment) { $counts = ($s.Kind -eq 'person') }
        elseif (-not $Review -and $s.Author) {
            if ($s.Author -ne $Me) { $counts = $true }
            elseif ($s.IntoTodo -or $s.Subtype -eq 'assigned') { $counts = ($null -eq $end -or $s.At -gt $end.AddMinutes(2)) }
        }
        if ($counts -and ($null -eq $newest -or $s.At -gt $newest)) { $newest = $s.At }
    }
    return $newest
}

function Test-RobotCommentSince {
    <# Whether the robot's own account posted a robot comment since -Since (with two minutes for clock
       skew): the round took the card. #>
    param([AllowEmptyCollection()][object[]]$Stories = @(), $Since, [AllowEmptyString()][string]$Me = '')
    $from = ConvertTo-AsanaInstant -Value $Since
    if ($null -eq $from) { return $false }
    foreach ($s in @($Stories)) {
        if ($s.IsComment -and $s.Kind -eq 'robot' -and $s.Author -eq $Me -and $null -ne $s.At -and $s.At -ge $from.AddMinutes(-2)) { return $true }
    }
    return $false
}

function Test-RobotUnansweredComment {
    <# First sight of a review card: a person's comment by another account after the last comment of the
       robot's own account. An automation comment under another account (a CI token) neither counts nor
       hides one. #>
    param([AllowEmptyCollection()][object[]]$Stories = @(), [AllowEmptyString()][string]$Me = '')
    $last = $null
    foreach ($s in @($Stories)) {
        if ($s.IsComment -and $s.Author -eq $Me -and $null -ne $s.At -and ($null -eq $last -or $s.At -gt $last)) { $last = $s.At }
    }
    foreach ($s in @($Stories)) {
        if ($s.IsComment -and $s.Kind -eq 'person' -and $s.Author -ne $Me -and ($null -eq $last -or $s.At -gt $last)) { return $true }
    }
    return $false
}

# --- the board ----------------------------------------------------------------------------------------

function Read-RobotPages {
    <# Every item of a paginated Asana list, through -Get (param Uri). #>
    param([Parameter(Mandatory = $true)][scriptblock]$Get, [Parameter(Mandatory = $true)][string]$Uri)
    $offset = ''
    do {
        $reply = & $Get "$Uri&limit=100$(if ($offset) { "&offset=$([uri]::EscapeDataString($offset))" })"
        foreach ($item in @($reply.data)) { if ($item) { $item } }
        $offset = ''
        if ($reply.PSObject.Properties['next_page'] -and $reply.next_page) { $offset = [string]$reply.next_page.offset }
    } while ($offset)
}

function Read-RobotStories {
    param([Parameter(Mandatory = $true)][scriptblock]$Get, [Parameter(Mandatory = $true)][string]$Gid, [AllowEmptyString()][string]$Me = '')
    if ($Gid -notmatch '\A[0-9]+\z') { throw "Not an Asana task GID: '$Gid'." }
    $uri = "$script:AsanaApiBase/tasks/$Gid/stories?opt_fields=created_at,created_by.gid,type,resource_subtype,text,new_section.name"
    @(Read-RobotPages -Get $Get -Uri $uri | ForEach-Object { ConvertFrom-RobotStory -Story $_ -Me $Me })
}

function ConvertTo-RobotTask {
    <# The open card of the robot's account, or nothing. #>
    param([Parameter(Mandatory = $true)]$Task, [string]$Me, [string]$Board, [string]$Column, [int]$Order)
    $gid = [string]$Task.gid
    if ($gid -notmatch '\A[0-9]+\z' -or [bool]$Task.completed -or -not $Task.assignee -or [string]$Task.assignee.gid -ne $Me) { return }
    $score = $null
    if ($Task.PSObject.Properties['custom_fields']) {
        foreach ($f in @($Task.custom_fields)) {
            if ($f -and [string]$f.name -eq 'Prio-Score' -and $null -ne $f.number_value) { $score = [double]$f.number_value }
        }
    }
    return [pscustomobject]@{
        Gid = $gid; Board = $Board; Column = $Column; Order = $Order; Score = $score
        Notes = [string]$Task.notes; ModifiedAt = ConvertTo-RobotStamp $Task.modified_at; Candidates = @()
    }
}

function Read-RobotBoard {
    <# The robot's open cards in 1. Todo and in the review section of one board. #>
    param(
        [Parameter(Mandatory = $true)][scriptblock]$Get,
        [Parameter(Mandatory = $true)][string]$Board,
        [Parameter(Mandatory = $true)][string]$Me,
        [string]$ReviewCode = '3'
    )
    if ($Board -notmatch '\A[0-9]+\z') { throw "The board's project GID is not numeric: '$Board'." }
    $reply = & $Get "$script:AsanaApiBase/projects/$Board/sections?opt_fields=name&limit=100"
    $sections = @(@($reply.data) | ForEach-Object { [pscustomobject]@{ Gid = [string]$_.gid; Name = [string]$_.name } })
    $columns = [ordered]@{ todo = (Find-SectionGid -Sections $sections -Code '1') }
    if (@($sections | Where-Object { (Get-SectionCode -Name $_.Name) -ieq $ReviewCode }).Count -eq 1) {
        $columns['review'] = Find-SectionGid -Sections $sections -Code $ReviewCode
    }
    foreach ($column in @($columns.Keys)) {
        $uri = "$script:AsanaApiBase/sections/$($columns[$column])/tasks?opt_fields=name,assignee.gid,completed,modified_at,notes,custom_fields.name,custom_fields.number_value"
        $order = 0
        foreach ($task in @(Read-RobotPages -Get $Get -Uri $uri)) {
            $order++
            ConvertTo-RobotTask -Task $task -Me $Me -Board $Board -Column $column -Order $order
        }
    }
}

function Update-RobotCard {
    <# Brings one card's record up to what the board shows now. #>
    param(
        [Parameter(Mandatory = $true)][hashtable]$State,
        [Parameter(Mandatory = $true)]$Task,
        [Parameter(Mandatory = $true)][scriptblock]$Get,
        [Parameter(Mandatory = $true)][string]$Me,
        [Parameter(Mandatory = $true)][datetime]$Now
    )
    $card = $State.cards[$Task.Gid]
    if ($null -eq $card) {
        $card = New-RobotCardRecord
        if ($Task.Column -eq 'todo') { $card.pending = 'todo' }
        else {
            $stories = @(Read-RobotStories -Get $Get -Gid $Task.Gid -Me $Me)
            if (Test-RobotUnansweredComment -Stories $stories -Me $Me) { $card.pending = 'review' }
            else { $card.mark = ConvertTo-RobotStamp $Now }
        }
        $card.modifiedAt = $Task.ModifiedAt
        $State.cards[$Task.Gid] = $card
        return
    }
    if ($card.modifiedAt -ceq $Task.ModifiedAt) { return }
    $stories = @(Read-RobotStories -Get $Get -Gid $Task.Gid -Me $Me)
    $activity = Get-RobotActivityTime -Stories $stories -Card $card -Me $Me -Review:($Task.Column -eq 'review')
    if ($null -ne $activity) {
        $card.pending = $Task.Column
        # retryAfter stays: inside it a new round would meet the standing claim and drop the card.
        $card.offered = @(); $card.claimedBy = ''; $card.attempts = 0
        $card.activityAt = ConvertTo-RobotStamp $activity
    } elseif ($card.pending -and @($card.offered).Count -gt 0 -and $card.attempts -eq 0 -and (Test-RobotCommentSince -Stories $stories -Since $card.mark -Me $Me)) {
        # The stories could not be read right after the round: judged now.
        $card.pending = ''
    }
    $card.modifiedAt = $Task.ModifiedAt
}

function Select-RobotDueCards {
    <# The cards waiting in one column that may run now, in the order they are taken: highest Prio-Score
       first, none last, then board order. -Now holds back a failed card until its retry time. #>
    param([Parameter(Mandatory = $true)][hashtable]$State, [AllowEmptyCollection()][object[]]$Tasks = @(), [string]$Column, [datetime]$Now)
    $due = foreach ($t in @($Tasks)) {
        if ($t.Column -ne $Column) { continue }
        $card = $State.cards[$t.Gid]
        if ($null -eq $card -or $card.pending -ne $Column) { continue }
        $retry = ConvertTo-AsanaInstant -Value $card.retryAfter
        if ($null -ne $retry -and $Now -lt $retry) { continue }
        $t
    }
    @($due | Sort-Object -Property @{ Expression = { if ($null -eq $_.Score) { 1 } else { 0 } } },
        @{ Expression = { $_.Score }; Descending = $true }, @{ Expression = { $_.Order } })
}

# --- the round ----------------------------------------------------------------------------------------

function Get-RobotPromptBody {
    <# The versioned task prompt without its frontmatter. #>
    param([Parameter(Mandatory = $true)][AllowEmptyString()][string]$Text)
    $m = [regex]::Match($Text, '\A---\r?\n.*?\r?\n---\r?\n', [System.Text.RegularExpressions.RegexOptions]::Singleline)
    if (-not $m.Success) { throw 'The task prompt has no frontmatter.' }
    return $Text.Substring($m.Length).Trim()
}

function Get-RobotPromptName {
    param([Parameter(Mandatory = $true)][string]$Slug)
    if ($Slug -ieq $script:RobotDkjSlug) { return 'dkj-asana-robot.md' }
    return 'bwj-asana-sweep.md'
}

function New-RobotPrompt {
    <# The body plus what this run was started for. Digits only: no card text ever goes in. #>
    param(
        [Parameter(Mandatory = $true)][string]$Body,
        [Parameter(Mandatory = $true)][ValidateSet('todo', 'review')][string]$Kind,
        [string]$Gid = ''
    )
    if ($Kind -eq 'review') {
        $extra = 'This run was started by robot-watch for new activity in the review section. Treat the column `1. Todo` as empty and run step 2''s review part once, then stop.'
    } else {
        if ($Gid -notmatch '\A[0-9]+\z') { throw 'A round is named by a numeric card GID.' }
        $extra = "This run was started by robot-watch for the card with GID $Gid. In step 2 consider that card alone, never another one. Every skip rule still holds; when it is skipped, stop there without the review section."
    }
    return "$Body`n`n## This run`n`n$extra`n"
}

function Get-RobotClaudeArguments {
    <# Never a bypass flag: dontAsk denies whatever no allow rule grants. #>
    param([Parameter(Mandatory = $true)][double]$MaxBudgetUsd)
    return @('-p', '--permission-mode', 'dontAsk', '--output-format', 'json', '--max-budget-usd',
        $MaxBudgetUsd.ToString([System.Globalization.CultureInfo]::InvariantCulture))
}

function New-RobotStartInfo {
    <# The ProcessStartInfo of a round. The child inherits no Asana token; -SetEnv adds what the robot's
       account holds but this process does not. #>
    param(
        [Parameter(Mandatory = $true)][string]$ClaudePath,
        [Parameter(Mandatory = $true)][string[]]$Arguments,
        [Parameter(Mandatory = $true)][string]$WorkingDirectory,
        [hashtable]$SetEnv = @{}
    )
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    # The arguments are this file's own flags and a number, so nothing needs quoting.
    if ($ClaudePath -match '\.(cmd|bat)$') {
        $psi.FileName = Join-Path $env:SystemRoot 'System32\cmd.exe'
        $psi.Arguments = "/d /s /c `"`"$ClaudePath`" $($Arguments -join ' ')`""
    } else {
        $psi.FileName = $ClaudePath
        $psi.Arguments = $Arguments -join ' '
    }
    $psi.WorkingDirectory = $WorkingDirectory
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $psi.StandardErrorEncoding = [System.Text.Encoding]::UTF8
    foreach ($name in @($SetEnv.Keys)) { $psi.EnvironmentVariables[$name] = [string]$SetEnv[$name] }
    # cmd.exe and the tools a round starts must not run a program out of the checkout by name.
    $psi.EnvironmentVariables['NoDefaultCurrentDirectoryInExePath'] = '1'
    foreach ($name in @('ASANA_ROBOT_PAT', 'ASANA_PAT', 'CLAUDECODE', 'CLAUDE_PROJECT_DIR', 'CLAUDE_ENV_FILE')) {
        $psi.EnvironmentVariables.Remove($name)
    }
    return $psi
}

function Invoke-RobotProcess {
    <# Runs a round: the prompt over stdin as UTF-8, bounded. On timeout only the tree started here is
       killed (Stop-NativeProcessTree, native-capture-lib). Returns ExitCode, TimedOut, Out. #>
    param(
        [Parameter(Mandatory = $true)][System.Diagnostics.ProcessStartInfo]$StartInfo,
        [Parameter(Mandatory = $true)][string]$Prompt,
        [Parameter(Mandatory = $true)][int]$TimeoutSeconds
    )
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    # .NET Framework builds the stdin writer on the console's input encoding and writes its preamble, so
    # a UTF-8 console would put a BOM before the prompt. Changed only then, and put back at once: the
    # setting is console-wide. Without a console there is nothing to set.
    $previous = $null
    try {
        if ([Console]::InputEncoding.GetPreamble().Length) { $previous = [Console]::InputEncoding; [Console]::InputEncoding = $utf8 }
    } catch { }
    try { $p = [System.Diagnostics.Process]::Start($StartInfo) }
    finally { if ($previous) { try { [Console]::InputEncoding = $previous } catch { } } }
    try {
        $out = $p.StandardOutput.ReadToEndAsync()
        $err = $p.StandardError.ReadToEndAsync()
        $clock = [System.Diagnostics.Stopwatch]::StartNew()
        try {
            $bytes = $utf8.GetBytes($Prompt)
            [void]$p.StandardInput.BaseStream.WriteAsync($bytes, 0, $bytes.Length).Wait(60000)
            $p.StandardInput.Close()
        } catch { }
        $left = [int][Math]::Max(0, ($TimeoutSeconds * 1000) - $clock.ElapsedMilliseconds)
        $timedOut = -not $p.WaitForExit($left)
        if ($timedOut) {
            Stop-NativeProcessTree -ProcessId $p.Id
            [void]$p.WaitForExit(5000)
        }
        $text = ''
        if ($out.Wait(10000)) { $text = [string]$out.Result }
        [void]$err.Wait(1000)
        $code = if ($timedOut -or -not $p.HasExited) { 124 } else { $p.ExitCode }
        return [pscustomobject]@{ ExitCode = $code; TimedOut = $timedOut; Out = $text }
    } finally {
        $p.Dispose()
    }
}

function Get-RobotRoundResult {
    <# Ok, ExitCode, Cost and Denials of a finished round. A reply that reports an error fails it even on
       exit 0 (a spent budget, say). #>
    param([Parameter(Mandatory = $true)]$Run)
    $json = $null
    try { $json = ConvertFrom-Json -InputObject ([string]$Run.Out) } catch { }
    $cost = '?'; $denials = 0; $failed = $false
    if ($json) {
        if ($json.PSObject.Properties['total_cost_usd'] -and $null -ne $json.total_cost_usd) {
            $cost = ([double]$json.total_cost_usd).ToString('0.00', [System.Globalization.CultureInfo]::InvariantCulture)
        }
        if ($json.PSObject.Properties['permission_denials']) { $denials = @($json.permission_denials | Where-Object { $_ }).Count }
        if ($json.PSObject.Properties['is_error']) { $failed = [bool]$json.is_error }
    }
    return [pscustomobject]@{ Ok = ($Run.ExitCode -eq 0 -and -not $failed); ExitCode = $Run.ExitCode; Cost = $cost; Denials = $denials }
}

function Get-RobotRoundCount {
    <# Rounds started in the 24 hours before -Now, all of them or those that took -Gid. #>
    param([Parameter(Mandatory = $true)][hashtable]$State, [Parameter(Mandatory = $true)][datetime]$Now, [string]$Gid = '')
    $from = $Now.AddHours(-24)
    return @($State.rounds | Where-Object {
            $at = ConvertTo-AsanaInstant -Value $_.at
            $null -ne $at -and $at -gt $from -and (-not $Gid -or @($_.cards) -contains $Gid)
        }).Count
}

function Set-RobotCap {
    <# Logs a reached cap once; forgets it once the count is under it again. #>
    param([hashtable]$State, [string]$StateDir, [string]$Key, [bool]$Reached, [string]$Message, [switch]$DryRun)
    if (-not $Reached) { $State.capped.Remove($Key); return }
    if ($DryRun -or $State.capped.ContainsKey($Key)) { return }
    Add-RobotLogLine -StateDir $StateDir -Message $Message
    $State.capped[$Key] = '1'
}

function Invoke-RobotTick {
    <#
        One tick: read the board(s), start at most one round, record it. -Get reads Asana (param Uri),
        -GetReadiness answers '' or why a checkout cannot take a round (param Checkout), -Run runs a round
        (params Checkout, Kind, Gid; answers ExitCode, TimedOut, Out), -Clock the time. -Checkouts carry
        Path, Slug, Board, ReviewCode; the last two are '' where the checkout's config was not loaded.
        Returns the lines to print. -DryRun writes and starts nothing.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$StateDir,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]]$Checkouts,
        [Parameter(Mandatory = $true)][scriptblock]$Get,
        [Parameter(Mandatory = $true)][scriptblock]$GetReadiness,
        [Parameter(Mandatory = $true)][scriptblock]$Run,
        [scriptblock]$Clock = { [DateTime]::UtcNow },
        [int]$MaxRoundsPerDay = 24,
        [switch]$DryRun
    )
    $state = Read-RobotState -StateDir $StateDir
    $before = ConvertTo-RobotStateJson -State $state
    $now = & $Clock

    # Readiness first, for every checkout; one whose config was not loaded keeps its last known board.
    $ready = @{}
    $all = @(foreach ($c in @($Checkouts)) {
            $problem = [string](& $GetReadiness $c)
            $ready[$c.Path] = $problem
            if ([string]$state.checkouts[$c.Path] -cne $problem) {
                if (-not $DryRun) {
                    $note = if ($problem) { "not ready, no round starts there: $problem" } else { 'ready again' }
                    Add-RobotLogLine -StateDir $StateDir -Message "checkout $($c.Path) $note"
                }
                if ($problem) { $state.checkouts[$c.Path] = $problem } else { $state.checkouts.Remove($c.Path) }
            }
            if ($DryRun -and $problem) { Write-Host "not ready: $($c.Path): $problem" }
            $known = $state.boards[$c.Path]
            $slug = [string]$c.Slug
            $board = [string]$c.Board
            $review = [string]$c.ReviewCode
            if ($known) {
                if (-not $slug) { $slug = $known.slug }
                if (-not $board -and $known.board -match '\A[0-9]+\z') { $board = $known.board }
                if (-not $review -and $known.review -match '\A[0-9]+[A-Za-z]?\z') { $review = $known.review }
            }
            if (-not $slug) { $slug = $c.Path }
            if ($c.Board) { $state.boards[$c.Path] = @{ slug = $slug; board = $board; review = $review } }
            [pscustomobject]@{ Path = $c.Path; Slug = $slug; Board = $board; ReviewCode = $review }
        })
    foreach ($c in $all) {
        if ($c.Board) { continue }
        $twin = @($all | Where-Object { $_.Board -and $_.Slug -ieq $c.Slug })
        if ($twin.Count) { $c.Board = $twin[0].Board; $c.ReviewCode = $twin[0].ReviewCode }
    }

    $me = [string](& $Get "$script:AsanaApiBase/users/me?opt_fields=gid").data.gid
    if ($me -notmatch '\A[0-9]+\z') { throw 'Asana did not say which account the token is.' }

    $tasks = @()
    foreach ($board in @($all | ForEach-Object { $_.Board } | Where-Object { $_ } | Select-Object -Unique)) {
        $on = @($all | Where-Object { $_.Board -eq $board })
        $stores = @($on | Where-Object { $_.Slug -ine $script:RobotDkjSlug })
        $code = if ($stores.Count) { $stores[0].ReviewCode } else { $on[0].ReviewCode }
        if (-not $code) { $code = '3' }
        foreach ($t in @(Read-RobotBoard -Get $Get -Board $board -Me $me -ReviewCode $code)) {
            # One candidate per repo: its first ready checkout, else its first one.
            $routed = @(Get-RobotCandidates -Notes $t.Notes -Board $board -Checkouts $all)
            $t.Candidates = @(foreach ($slug in @($routed | ForEach-Object { $_.Slug.ToLowerInvariant() } | Select-Object -Unique)) {
                    $same = @($routed | Where-Object { $_.Slug -ieq $slug })
                    $usable = @($same | Where-Object { -not $ready[$_.Path] })
                    if ($usable.Count) { $usable[0] } else { $same[0] }
                })
            # Only the sweep prompt reads the review section.
            if ($t.Column -eq 'review') { $t.Candidates = @($t.Candidates | Where-Object { $_.Slug -ine $script:RobotDkjSlug }) }
            if ($t.Candidates.Count -eq 0) { continue }
            # No checkout available: the card's record is left as it is.
            if (@($t.Candidates | Where-Object { -not $ready[$_.Path] }).Count -eq 0) { continue }
            Update-RobotCard -State $state -Task $t -Get $Get -Me $me -Now $now
            $tasks += $t
        }
    }

    $dayFull = (Get-RobotRoundCount -State $state -Now $now) -ge $MaxRoundsPerDay
    $held = $false
    $pick = $null
    $kind = ''
    foreach ($column in @('todo', 'review')) {
        foreach ($t in @(Select-RobotDueCards -State $state -Tasks $tasks -Column $column -Now $now)) {
            $card = $state.cards[$t.Gid]
            $left = @($t.Candidates | Where-Object { @($card.offered) -notcontains $_.Slug -and (-not $card.claimedBy -or $_.Slug -ieq $card.claimedBy) })
            if ($left.Count -eq 0) { $card.pending = ''; continue }
            $usable = @($left | Where-Object { -not $ready[$_.Path] })
            if ($usable.Count -eq 0) { continue }
            if ($dayFull) { $held = $true; continue }
            $full = (Get-RobotRoundCount -State $state -Now $now -Gid $t.Gid) -ge $script:RobotMaxRoundsPerCardPerDay
            Set-RobotCap -State $state -StateDir $StateDir -Key $t.Gid -Reached $full -DryRun:$DryRun -Message "cap: card $($t.Gid) had $($script:RobotMaxRoundsPerCardPerDay) rounds in 24 hours and waits"
            if ($full) { if ($DryRun) { "cap reached for card $($t.Gid)" }; continue }
            $pick = [pscustomobject]@{ Task = $t; Checkout = $usable[0] }
            $kind = $column
            break
        }
        if ($pick) { break }
    }
    Set-RobotCap -State $state -StateDir $StateDir -Key 'all' -Reached $held -DryRun:$DryRun -Message "cap: $MaxRoundsPerDay rounds in 24 hours, no round starts until one is older"

    if (-not $pick) {
        if ($DryRun) { if ($held) { 'the daily cap is reached.' }; 'nothing would start.' }
        elseif ((ConvertTo-RobotStateJson -State $state) -cne $before) { Save-RobotState -StateDir $StateDir -State $state }
        return
    }
    $checkout = $pick.Checkout
    $gid = $pick.Task.Gid
    if ($DryRun) { "would start: $kind round, card $gid, checkout $($checkout.Path)"; return }

    # A review round reads the whole review section of its checkout, so it takes every card waiting there.
    $round = @($pick.Task)
    if ($kind -eq 'review') {
        $round = @(Select-RobotDueCards -State $state -Tasks $tasks -Column 'review' -Now $now | Where-Object {
                @($_.Candidates | ForEach-Object { $_.Path }) -contains $checkout.Path -and @($state.cards[$_.Gid].offered) -notcontains $checkout.Slug -and
                (Get-RobotRoundCount -State $state -Now $now -Gid $_.Gid) -lt $script:RobotMaxRoundsPerCardPerDay
            })
    }

    # Counted, and recorded as a failure, BEFORE the round, so a machine that dies mid-round does not
    # start it again at once. modifiedAt is emptied so the next tick reads what happened during the round.
    $start = & $Clock
    $recent = @($state.rounds | Where-Object { $at = ConvertTo-AsanaInstant -Value $_.at; $null -ne $at -and $at -gt $start.AddHours(-24) })
    $state.rounds = @($recent) + @(@{ at = ConvertTo-RobotStamp $start; cards = @($round | ForEach-Object { $_.Gid }) })
    foreach ($t in $round) {
        $card = $state.cards[$t.Gid]
        $card.mark = ConvertTo-RobotStamp $start
        $card.roundEnd = ''
        $card.modifiedAt = ''
        $card.attempts = [int]$card.attempts + 1
        $card.retryAfter = ConvertTo-RobotStamp ($start.AddMinutes($script:RobotRetryMinutes))
    }
    Save-RobotState -StateDir $StateDir -State $state

    $result = $null
    try { $result = Get-RobotRoundResult -Run (& $Run $checkout $kind $gid) }
    catch {
        Add-RobotLogLine -StateDir $StateDir -Message "the round could not be started: $($_.Exception.Message)"
        $result = [pscustomobject]@{ Ok = $false; ExitCode = -1; Cost = '?'; Denials = 0 }
    }
    $end = & $Clock

    $claims = @{}
    foreach ($t in $round) {
        $claims[$t.Gid] = $false
        try { $claims[$t.Gid] = Test-RobotCommentSince -Stories @(Read-RobotStories -Get $Get -Gid $t.Gid -Me $me) -Since $start -Me $me } catch { }
    }
    $claimed = @($claims.Values | Where-Object { $_ }).Count -gt 0
    # Exit 0 with denials and no claim: the round was refused what it needed and did nothing.
    $ok = $result.Ok -and -not ($result.Denials -gt 0 -and -not $claimed)

    foreach ($t in $round) {
        $card = $state.cards[$t.Gid]
        $card.roundEnd = ConvertTo-RobotStamp $end
        $card.lastExit = $result.ExitCode
        if ($ok) {
            $card.attempts = 0
            $card.retryAfter = ''
            $card.offered = @(@($card.offered) + $checkout.Slug)
            if ($claims[$t.Gid] -or @($t.Candidates | Where-Object { @($card.offered) -notcontains $_.Slug }).Count -eq 0) { $card.pending = '' }
            continue
        }
        if ($claims[$t.Gid]) { $card.claimedBy = $checkout.Slug }
        if ($card.attempts -ge $script:RobotMaxAttempts) {
            $card.offered = @(@($card.offered) + $checkout.Slug)
            $card.attempts = 0
            if ($card.claimedBy -or @($t.Candidates | Where-Object { @($card.offered) -notcontains $_.Slug }).Count -eq 0) { $card.pending = '' }
        }
    }
    Save-RobotState -StateDir $StateDir -State $state

    $minutes = ([int][Math]::Round(($end - $start).TotalMinutes))
    $line = "round card=$gid checkout=$($checkout.Path) kind=$kind exit=$($result.ExitCode) ok=$(if ($ok) { 'yes' } else { 'no' }) claimed=$(if ($claimed) { 'yes' } else { 'no' }) minutes=$minutes cost_usd=$($result.Cost) denied=$($result.Denials)"
    Add-RobotLogLine -StateDir $StateDir -Message $line
    $line
}
