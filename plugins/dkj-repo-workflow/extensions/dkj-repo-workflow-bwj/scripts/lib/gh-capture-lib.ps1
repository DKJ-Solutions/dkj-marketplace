<#
.SYNOPSIS
    The one gh runner the Asana CI scripts share: Invoke-GhCapture, which retries a transient failure,
    and Test-GhTransientFailure, the pure classifier it retries on.

.DESCRIPTION
    ISSUE #5112, December 14, 2026. asana-closed-message's run for the close of #5093 read the issue's
    comments ONCE, got 'gh: No server is currently available to service your request. (HTTP 503)', and
    took that as a definitive failure: the Asana task was told "the result message follows" instead of
    getting the go-live block that sat on the issue, and the issue was labelled result-owed, so every
    later session opened on an [ERROR] asking for a message that already existed. A single 5xx is the
    commonest failure there is and is almost always gone seconds later, so Invoke-GhCapture now retries
    one with a short backoff, and only a read that KEEPS failing reaches the fail-safe paths.

    ONE COPY, LOADED. Invoke-GhCapture was a copy in asana-closed-message.ps1, asana-open-section.ps1
    and asana-prio-label.ps1, held equal by the suite. All three load asana-task-lib.ps1, which loads
    this file, so the retry lands in all three at once and no copy is left to drift (the #4366
    direction: loaded, not copied).

    WHY NOT pr-issues-lib's Test-GhMutationTransient. It answers the same question for the workflow's
    own scripts, but it lives in dkj-repo-workflow's scripts/lib, which a store's pinned sparse-checkout
    does not fetch. Its patterns are reused here, with its discipline: a pattern is gh's or GitHub's own
    wording for a server error or a transport failure, never a guess at what sounds transient.

    A 4xx IS AN ANSWER, so it is one attempt: GitHub read the request and refused it, and asking again
    would get the same refusal. Every caller's request is a read, or a label POST that is idempotent, so
    repeating one that may have landed changes nothing.

    Pure ASCII (repo convention for .ps1).
#>

function Test-GhTransientFailure {
    <#
        Pure: whether a failed gh call's stderr names a server error (5xx) or a transport failure in
        front of one -- true means "ask again", false means gh read an answer (a 4xx, an auth refusal)
        or printed something this does not recognise. A 4xx status wins over every other pattern.
    #>
    param([AllowNull()][AllowEmptyString()][string]$Message)

    if (-not $Message -or -not $Message.Trim()) { return $false }
    if ($Message -match '(?i)HTTP\s+4\d\d\b') { return $false }

    # A server error, however gh printed it (the patterns of pr-issues-lib's Test-GhMutationTransient).
    if ($Message -match '(?i)HTTP\s+5\d\d\b') { return $true }
    if ($Message -match '(?i)status code:\s*5\d\d\b') { return $true }
    if ($Message -match '(?i)(Bad Gateway|Service Unavailable|Internal Server Error|Gateway Time-?out|No server is currently available)') { return $true }
    if ($Message -match '(?i)unexpected end of JSON input') { return $true }

    # A transport failure: gh's own 'error connecting to <host>', and Go's net wording beneath it.
    if ($Message -match '(?i)(error connecting to|connection reset by peer|connection refused|i/o timeout|TLS handshake timeout|unexpected EOF)') { return $true }

    return $false
}

function Invoke-GhCapture {
    <#
        Run gh with these arguments and keep both streams apart: Out (the stdout lines), ExitCode, and
        Error (gh's own stderr, or a placeholder when it wrote none). Shared by every read, so a failed
        read is reported the same way in each (#2875).

        A failure Test-GhTransientFailure calls transient is tried again after each delay in
        -RetryDelaysSeconds (#5112), so the default makes four attempts over about 17 seconds. The
        result is the last attempt's; where more than one was made, Error says how many.
    #>
    param(
        [Parameter(Mandatory = $true)][string[]]$GhArgs,
        [int[]]$RetryDelaysSeconds = @(2, 5, 10)
    )

    $attempt = 0
    while ($true) {
        $attempt++
        $prev = $ErrorActionPreference
        try {
            $ErrorActionPreference = 'Continue'
            $all  = @(& gh @GhArgs 2>&1)
            $code = $LASTEXITCODE
        } finally { $ErrorActionPreference = $prev }
        $out = @($all | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] } | ForEach-Object { [string]$_ })
        $err = (@($all | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] } | ForEach-Object { $_.ToString() }) -join ' ').Trim()

        $retriesLeft = @($RetryDelaysSeconds).Count - ($attempt - 1)
        if ($code -eq 0 -or $retriesLeft -le 0 -or -not (Test-GhTransientFailure -Message $err)) { break }
        Start-Sleep -Seconds @($RetryDelaysSeconds)[$attempt - 1]
    }

    $errorText = $(if ($err) { $err } else { '(gh wrote nothing to stderr)' })
    if ($code -ne 0 -and $attempt -gt 1) { $errorText = "$errorText (after $attempt attempts)" }
    return [pscustomobject]@{ Out = $out; ExitCode = $code; Error = $errorText; Attempts = $attempt }
}
