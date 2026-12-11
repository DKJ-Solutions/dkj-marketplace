<#
.SYNOPSIS
    The pure half of hooks/guard-subject-label.ps1: the verdict on one 'gh issue create' call whose
    title or body names the BWJ extension (Get-SubjectLabelVerdict).

.DESCRIPTION
    INBOUND #5068 (December 11, 2026): an issue concerning BWJ carries the label 'bwj' and is filed
    through the report-issue skill, which gives it a card on BWJ's Asana board (#4665). Nothing held it
    at filing: twice on 2026-12-11 (#5046, #5058) a session ran a plain 'gh issue create' titled
    'dkj-repo-workflow-bwj: ...' without --label bwj, and the card was born late, after the work.

    MEASURED over the 208 issues filed in the source repo since 2026-12-01: 4 name the extension in the
    TITLE and all 4 carry 'bwj' (both misses included), so a title is a reliable subject. 9 name it in
    the BODY only, and 2 of those (#5049, #4821) are not BWJ issues, so a body is only a hint. Hence:
      - the TITLE names the subject and the call lacks the repo's mirror label: REFUSED;
      - only the BODY names it: PASSES with a warning;
      - the subject token per repo is $script:AsanaMirrorSubjectTokens, beside the fixed-label table in
        asana-mirror-gate.ps1, and the label is that table's Get-RepoMirrorLabel; a repo with no token
        is never judged. No second copy of the repo list lives here.

    FAILS OPEN where the call cannot be read: labels or title built at run time, or a body source
    outside the command (a template, the browser, an editor, --recover), give 'unchecked'.

    THE CALLS are read by reach-reason-rules.ps1's Get-GhIssueLabelCall, the parser the other guards use.
    ONLY A CREATE IS JUDGED: giving an old issue its label is the repair the workflow asks for.

    Pure ASCII (repo convention for .ps1). Tested by scripts/tests/guard-subject-label.tests.ps1 in the
    source repo -- change one, run the other.
#>

. (Join-Path $PSScriptRoot 'reach-reason-rules.ps1')
. (Join-Path $PSScriptRoot 'asana-mirror-gate.ps1')

function Get-SubjectLabelVerdict {
    <#
        Pure: the verdict on one call from Get-GhIssueLabelCall against repo -Repo (owner/name or a name),
        as Verdict ('pass' | 'refuse' | 'warn' | 'unchecked'), Label (the mirror label the call would need,
        '' where the repo has no subject token) and Field ('title' | 'body' | '' -- which one names the
        subject). -BodyText is the body the caller could read (inline text or a file's content), '' if none.
    #>
    param([Parameter(Mandatory = $true)]$Call, [string]$Repo = '', [AllowEmptyString()][string]$BodyText = '')

    $result = { param($v, $l, $f) [pscustomobject]@{ Verdict = $v; Label = $l; Field = $f } }
    if ($Call.Kind -cne 'create') { return (& $result 'pass' '' '') }

    $name = (([string]$Repo).Trim() -split '/')[-1].ToLowerInvariant()
    if (-not $name -or -not $script:AsanaMirrorSubjectTokens.ContainsKey($name)) { return (& $result 'pass' '' '') }
    $token = [string]$script:AsanaMirrorSubjectTokens[$name]
    $label = [string](Get-RepoMirrorLabel -Repo $name)
    if (-not $label) { return (& $result 'pass' '' '') }

    if (@($Call.Labels) -icontains $label) { return (& $result 'pass' $label '') }

    # Unchecked only where the unreadable part could still change the answer: a title built at run time,
    # no title in the command (a template, the browser or an editor sets it), or labels built at run time
    # under a title that does name the subject.
    $cannotRead = ($Call.BodySource -eq 'elsewhere' -and -not [string]$Call.Title)
    if ($Call.TitleDynamic -or $cannotRead) { return (& $result 'unchecked' $label '') }

    if (([string]$Call.Title).IndexOf($token, [StringComparison]::OrdinalIgnoreCase) -ge 0) {
        if ($Call.LabelsDynamic -or $Call.BodySource -eq 'elsewhere') { return (& $result 'unchecked' $label 'title') }
        return (& $result 'refuse' $label 'title')
    }
    if (([string]$BodyText).IndexOf($token, [StringComparison]::OrdinalIgnoreCase) -ge 0) {
        if ($Call.LabelsDynamic) { return (& $result 'unchecked' $label 'body') }
        return (& $result 'warn' $label 'body')
    }
    return (& $result 'pass' $label '')
}
