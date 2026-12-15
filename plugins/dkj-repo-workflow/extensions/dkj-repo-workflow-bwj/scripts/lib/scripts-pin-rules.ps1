<#
.SYNOPSIS
    The one definition of the shared-scripts pin in a placed Asana workflow (#4351, #4829): what a pin
    line looks like, which release it names, and how it is rewritten.

.DESCRIPTION
    A placed workflow checks DKJ-Solutions/dkj-marketplace out at 'ref: <40-hex sha> # vX.Y.Z' (or a bare
    tag 'vX.Y.Z', or 'main' where the release could not be read, and always in the plugin's own source
    repo, whose copy follows the tree's template and so must run the tree's script, #5139); its template carries
    'ref: @@SCRIPTS_REF@@'. closed-message-sessioncheck compares a placed copy with the pin taken out and
    reports a pin older than the plugin, and move-scripts-pin rewrites it. Both read this file, so the
    two cannot disagree on what a pin is.

    Dependabot does not move this line (#4829): it updates 'uses:' references, and the pin is a
    'with: ref:' input to actions/checkout. So the plugin moves it itself.

    Pure ASCII (repo convention for .ps1). Pure functions: nothing here reads git or the network.
#>

# The pin line, with the value in group 2. Any other 'ref:' line is not a pin and is compared as it stands.
$script:ScriptsPinPattern = '(?m)^([ \t]*ref:)[ \t]*(@@SCRIPTS_REF@@|[0-9a-f]{40}(?:[ \t]*#[^\r\n]*)?|v\d+\.\d+\.\d+|main)[ \t]*(?=\r?$)'

function Get-PinNeutralText {
    <# A workflow's text, LF line endings, with the pin value replaced by '<pin>' so only the pin may differ. #>
    param([string]$Text)
    return (($Text -replace "`r`n", "`n") -replace $script:ScriptsPinPattern, '$1 <pin>')
}

function Get-ScriptsPinVersion {
    <#
        The release a placed workflow's pins name, as a [version], or $null where none can be read: no pin
        line, a pin of 'main', a SHA whose comment is not exactly '# vX.Y.Z' (a note that merely mentions a
        release names none), or pins naming different releases.
    #>
    param([string]$Text)
    $versions = @()
    foreach ($m in [regex]::Matches($Text, $script:ScriptsPinPattern)) {
        $v = [regex]::Match($m.Groups[2].Value.Trim(), '^(?:[0-9a-f]{40}[ \t]*#[ \t]*)?v(\d+\.\d+\.\d+)$')
        if (-not $v.Success) { return $null }
        $versions += $v.Groups[1].Value
    }
    $distinct = @($versions | Sort-Object -Unique)
    if ($distinct.Count -ne 1) { return $null }
    return [version]$distinct[0]
}

function Get-ScriptsPinRef {
    <#
        The git ref a placed workflow's pins check out -- the 40-hex SHA, or the bare tag 'vX.Y.Z' -- or ''
        where none can be read: no pin line, a pin of 'main' (it tracks the tree, so its template is the
        current one) or of the template placeholder, or pins naming different refs (#5137).
    #>
    param([string]$Text)
    $refs = @()
    foreach ($m in [regex]::Matches($Text, $script:ScriptsPinPattern)) {
        $v = [regex]::Match($m.Groups[2].Value.Trim(), '^([0-9a-f]{40}|v\d+\.\d+\.\d+)(?:[ \t]*#.*)?$')
        if (-not $v.Success) { return '' }
        $refs += $v.Groups[1].Value
    }
    $distinct = @($refs | Sort-Object -Unique)
    if ($distinct.Count -ne 1) { return '' }
    return [string]$distinct[0]
}

function Set-ScriptsPin {
    <# The text with every pin line set to 'ref: <Commit> # v<Version>', its line endings kept. #>
    param([string]$Text, [string]$Commit, [string]$Version)
    $value = "$Commit # v$Version"
    return [regex]::Replace($Text, $script:ScriptsPinPattern, { param($m) "$($m.Groups[1].Value) $value" })
}
