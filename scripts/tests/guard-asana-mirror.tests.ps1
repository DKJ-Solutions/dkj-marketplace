<#
.SYNOPSIS
    Tests for plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/hooks/guard-asana-mirror.ps1 and its lib,
    scripts/lib/asana-mirror-gate.ps1 -- the PreToolUse hook that refuses an Asana task mirroring a
    GitHub issue without the reach label (inbound #2482).

.DESCRIPTION
    THREE GROUPS.
      1. THE LIB, in-process: which URLs count as a mirror, and the three verdicts. 'unknown' is held
         apart from 'refuse' on purpose -- a failed read is not evidence the label is absent.
      2. THE HOOK, as a process, on every path that makes no network call: the cheap pre-gate, a URL on
         a repo report-issue does not admit, and an unparseable payload. Each must exit 0.
      3. THE REGISTRATION: hooks.json names the file and matches the Asana create-task tools, and only
         those -- a matcher that missed a tool would leave the gate a sentence again.

    THE TEST GAP, NAMED. The admit/refuse paths of the hook PROCESS need `gh` to answer about a real
    issue, so they are not run here -- this suite runs in CI without tracker credentials. The decision
    those paths take is group 1's Get-AsanaMirrorVerdict, and the branch that shipped this hook ran
    both live (smartwatchbanden#770 refused, #764 admitted).

    Pure ASCII (repo convention for .ps1).
#>
$ErrorActionPreference = 'Continue'
$RepoRoot   = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$PluginRoot = Join-Path $RepoRoot 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj'
$Hook       = Join-Path $PluginRoot 'hooks\guard-asana-mirror.ps1'
$HooksJson  = Join-Path $PluginRoot 'hooks\hooks.json'

. (Join-Path $PluginRoot 'scripts\lib\asana-mirror-gate.ps1')

$script:pass = 0
$script:fail = 0
function Assert-Equal {
    param($Expected, $Actual, [string]$Name)
    if ($Expected -eq $Actual) { $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Name`n         expected: '$Expected'`n         got:      '$Actual'" -ForegroundColor Red }
}
function Assert-True {
    param([bool]$Condition, [string]$Name)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Name" -ForegroundColor Red }
}

function Invoke-Hook {
    <# Runs the hook with $Payload on stdin; returns @{ Code; Err }. #>
    param([string]$Payload)
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'powershell'
    $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$Hook`""
    $psi.UseShellExecute = $false
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.CreateNoWindow = $true
    $p = [System.Diagnostics.Process]::Start($psi)
    $p.StandardInput.Write($Payload)
    $p.StandardInput.Close()
    $errTask = $p.StandardError.ReadToEndAsync()
    $null = $p.StandardOutput.ReadToEnd()
    $p.WaitForExit()
    return @{ Code = $p.ExitCode; Err = $errTask.Result }
}

# --- 1. The lib -------------------------------------------------------------------------------------
Write-Host 'the lib' -ForegroundColor Cyan

$refs = @(Get-MirroredIssueRefs -Text 'Tracked on GitHub: https://github.com/BWJ-Development/smartwatchbanden/issues/770')
Assert-Equal 1 $refs.Count 'a Tracked-on-GitHub line on an admitted repo is one mirrored issue'
Assert-Equal 'BWJ-Development/smartwatchbanden#770' $refs[0].Ref 'and its ref is owner/repo#n'
Assert-Equal 770 $refs[0].Number 'and its number is an int'

$both = 'notes: https://github.com/BWJ-Development/smartwatchbanden/issues/770 field: https://github.com/BWJ-Development/smartwatchbanden/issues/770'
Assert-Equal 1 @(Get-MirroredIssueRefs -Text $both).Count 'the same issue in the notes and the custom field counts once'

Assert-Equal 0 @(Get-MirroredIssueRefs -Text 'https://github.com/someone/other-repo/issues/5').Count 'an issue on a repo report-issue does not admit is not a mirror'
Assert-Equal 0 @(Get-MirroredIssueRefs -Text 'https://github.com/BWJ-Development/smartwatchbanden/pull/771').Count 'a pull request URL is not an issue'
Assert-Equal 1 @(Get-MirroredIssueRefs -Text 'https://github.com/DKJ-Solutions/DKJ-Claude-Plugins/issues/1').Count 'the repo name is matched case-insensitively'
Assert-Equal 2 @(Get-MirroredIssueRefs -Text 'https://github.com/a/xoxowildhearts/issues/1 https://github.com/b/smartwatchbanden/issues/2').Count 'two admitted repos in one task are two mirrored issues'
Assert-Equal 1 @(Get-MirroredIssueRefs -Text 'https://github.com/BWJ-Development/phone-factory/issues/3').Count 'phone-factory is admitted, for ticket handling (#2705)'
$skillAdmits = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot '..\..\plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\skills\report-issue\SKILL.md')
foreach ($name in $script:AsanaMirrorAdmittedRepos) {
    Assert-True ($skillAdmits.Contains("``$name``")) "report-issue's 'Before you start' names '$name', the list this gate matches on"
}
Assert-Equal 0 @(Get-MirroredIssueRefs -Text '').Count 'empty text is no mirror'
Assert-Equal 0 @(Get-MirroredIssueRefs -Text 'https://github.com/a/smartwatchbanden/issues/12345678901234567890').Count 'a digit run past Int32 is skipped, not cast into a throw (#2482 review)'
Assert-Equal 0 @(Get-MirroredIssueRefs -Text 'https://github.com/a/smartwatchbanden/issues/0').Count 'issue 0 does not exist and is not a mirror'

Assert-Equal 'admit'   (Get-AsanaMirrorVerdict -Labels @('documentation', 'minor') -ReachLabel 'minor') 'the reach label on the issue admits it'
Assert-Equal 'admit'   (Get-AsanaMirrorVerdict -Labels @('Minor') -ReachLabel 'minor') 'case-insensitively, as GitHub matches labels'
Assert-Equal 'admit'   (Get-AsanaMirrorVerdict -Labels @('tier-1') -ReachLabel 'tier-1') 'a repo that renamed its reach label is judged by its own name'
Assert-Equal 'refuse'  (Get-AsanaMirrorVerdict -Labels @('documentation') -ReachLabel 'minor') 'smartwatchbanden#770 -- documentation only -- is refused'
Assert-Equal 'refuse'  (Get-AsanaMirrorVerdict -Labels ([string[]]@()) -ReachLabel 'minor') 'an issue with no labels at all is refused'
Assert-Equal 'unknown' (Get-AsanaMirrorVerdict -Labels $null -ReachLabel 'minor') 'labels that could not be read are unknown, never refused'

# THE LABEL IS THE TARGET REPO'S (#4944).
Assert-Equal 'bwj'   (Get-RepoMirrorLabel -Repo 'dkj-marketplace' -SessionLabel 'minor') 'dkj-marketplace takes bwj whatever the session label'
Assert-Equal 'bwj'   (Get-RepoMirrorLabel -Repo 'DKJ-Solutions/DKJ-Marketplace' -SessionLabel 'minor') 'owner/name, any case, is read by its name'
Assert-Equal 'bwj'   (Get-RepoMirrorLabel -Repo 'dkj-claude-plugins' -SessionLabel 'minor') 'its retired name takes bwj too'
Assert-Equal 'minor' (Get-RepoMirrorLabel -Repo 'smartwatchbanden' -SessionLabel 'minor') 'a store takes the session label'
Assert-Equal 'tier-1' (Get-RepoMirrorLabel -Repo 'BWJ-Development/xoxowildhearts' -SessionLabel 'tier-1') 'whatever it is'
Assert-Equal 'minor' (Get-RepoMirrorLabel -Repo '' -SessionLabel 'minor') 'no repo falls back to the session label'
$ownCfg = & powershell -NoProfile -ExecutionPolicy Bypass -Command ". '$(Join-Path $RepoRoot 'scripts\repo-config.ps1')'; Get-AsanaMirrorLabel"
Assert-Equal 'bwj' (@($ownCfg)[-1]).ToString().Trim() 'the table agrees with this repo''s own Get-AsanaMirrorLabel'
Assert-Equal (@($ownCfg)[-1]).ToString().Trim() (Get-RepoMirrorLabel -Repo 'dkj-marketplace' -SessionLabel 'minor') 'and Get-RepoMirrorLabel answers what that seam answers'
Assert-Equal 'refuse' (Get-AsanaMirrorVerdict -Labels @('minor') -ReachLabel (Get-RepoMirrorLabel -Repo 'dkj-marketplace' -SessionLabel 'minor')) 'a dkj-marketplace issue carrying only minor is refused from a minor session'
Assert-Equal 'admit'  (Get-AsanaMirrorVerdict -Labels @('bwj') -ReachLabel (Get-RepoMirrorLabel -Repo 'dkj-marketplace' -SessionLabel 'minor')) 'and one carrying bwj is admitted'

$parsed = ConvertFrom-GhIssueLabels -Json '{"labels":[{"name":"documentation"},{"name":"minor"}]}'
Assert-Equal 'documentation,minor' ($parsed -join ',') 'gh --json labels output parses to label names'
$empty = ConvertFrom-GhIssueLabels -Json '{"labels":[]}'
Assert-True ($null -ne $empty -and @($empty).Count -eq 0) 'an issue with no labels parses to an EMPTY list, not to unknown'
Assert-True ($null -eq (ConvertFrom-GhIssueLabels -Json 'not json')) 'an unparseable reply is unknown'
Assert-True ($null -eq (ConvertFrom-GhIssueLabels -Json '{"state":"OPEN"}')) 'a reply without a labels field is unknown'
Assert-True ($null -eq (ConvertFrom-GhIssueLabels -Json '{"labels":null}')) 'a JSON null for labels is unknown, not an empty list (#2482 review)'

# ALREADY MIRRORED (#5280): the body's asana-task markers, out of the same reply.
$twice = ConvertFrom-GhIssueTaskMarkers -Json '{"labels":[{"name":"bwj"}],"body":"text\n<!-- asana-task: 1221650349736984 -->\nmore\n<!--asana-task:1221650176691652-->"}'
Assert-Equal '1221650349736984,1221650176691652' ($twice -join ',') 'both markers of the measured #5275 body are read, in order'
Assert-Equal '7' ((ConvertFrom-GhIssueTaskMarkers -Json '{"body":"<!-- asana-task: 7 --> again <!-- asana-task: 7 -->"}') -join ',') 'one task named twice is one task'
$none = ConvertFrom-GhIssueTaskMarkers -Json '{"labels":[],"body":"Asana: none yet, and asana-task without a marker"}'
Assert-True ($null -ne $none -and @($none).Count -eq 0) 'a body with no marker is an EMPTY list: not yet mirrored, so the create may go on'
Assert-True ($null -eq (ConvertFrom-GhIssueTaskMarkers -Json '{"labels":[]}')) 'a reply without a body field is unknown, never read as not mirrored'
Assert-True ($null -eq (ConvertFrom-GhIssueTaskMarkers -Json 'not json')) 'and so is an unparseable reply'
# Assigned first, as the hook does: the function returns its list wrapped, and @() around the call re-collects the wrapper.
$abc = ConvertFrom-GhIssueTaskMarkers -Json '{"body":"<!-- asana-task: abc -->"}'
Assert-True ($null -ne $abc -and @($abc).Count -eq 0) 'a marker that is not a numeric GID names no task'
$long = '9' * 21
$longGid = ConvertFrom-GhIssueTaskMarkers -Json "{`"body`":`"<!-- asana-task: $long -->`"}"
Assert-True ($null -ne $longGid -and @($longGid).Count -eq 0) 'nor does a digit run longer than a GID, so a body cannot flood stderr (Sebastian''s review, #5280)'

# THE ISSUE A TASK MIRRORS is its 'Tracked on GitHub:' line, not every URL it cites (Victor's review, #5280).
$trk = Get-TrackedIssueRefs -Text ('<body><strong>Tracked on GitHub:</strong> <a href="https://github.com/DKJ-Solutions/dkj-marketplace/issues/5275">x</a>' + "`n`nRelated: https://github.com/DKJ-Solutions/dkj-marketplace/issues/5274</body>")
Assert-Equal 'dkj-solutions/dkj-marketplace#5275' (@($trk) -join ',') 'the skeleton''s line names the mirrored issue across its markup, and a Related: link is not it'
Assert-Equal 'a/smartwatchbanden#9' (@(Get-TrackedIssueRefs -Text 'Tracked on GitHub: https://github.com/a/smartwatchbanden/issues/9') -join ',') 'the plain-text form too'
Assert-Equal 0 @(Get-TrackedIssueRefs -Text 'Related: https://github.com/a/smartwatchbanden/issues/9').Count 'a payload with no Tracked line tracks nothing, so a citation is never refused as a second task'

$ti = Get-AsanaMirrorToolInputText -Raw '{"tool_name":"x","tool_input":{"tasks":[{"notes":"https:\/\/github.com\/a\/smartwatchbanden\/issues\/9"}]}}'
Assert-Equal 1 @(Get-MirroredIssueRefs -Text $ti).Count 'an escaped URL in the payload is matched in its decoded form'
Assert-Equal '' (Get-AsanaMirrorToolInputText -Raw '{broken') 'an unparseable payload yields no text to search'

# THE PRIO-SCORE (#4054): the field state of a create-task call, and the seam it is judged against.
$u = 'https://github.com/a/smartwatchbanden/issues/9'
Assert-Equal 'set'     (Get-AsanaMirrorFieldState -ToolInputJson ('{"notes":"' + $u + '","custom_fields":{"77":4}}') -FieldGid '77') 'a number on the field is set'
Assert-Equal 'set'     (Get-AsanaMirrorFieldState -ToolInputJson ('{"notes":"' + $u + '","custom_fields":"{\"77\":3}"}') -FieldGid '77') 'custom_fields as one JSON string is read too'
Assert-Equal 'missing' (Get-AsanaMirrorFieldState -ToolInputJson ('{"notes":"' + $u + '"}') -FieldGid '77') 'no custom_fields at all is missing'
Assert-Equal 'missing' (Get-AsanaMirrorFieldState -ToolInputJson ('{"notes":"' + $u + '","custom_fields":{"88":"x"}}') -FieldGid '77') 'other fields but not this one is missing'
Assert-Equal 'missing' (Get-AsanaMirrorFieldState -ToolInputJson ('{"notes":"' + $u + '","custom_fields":{"77":null}}') -FieldGid '77') 'a null value is missing'
Assert-Equal 'missing' (Get-AsanaMirrorFieldState -ToolInputJson ('{"notes":"' + $u + '","custom_fields":{"77":""}}') -FieldGid '77') 'an empty string is missing'
Assert-Equal 'unknown' (Get-AsanaMirrorFieldState -ToolInputJson ('{"notes":"' + $u + '","custom_fields":"{broken"}') -FieldGid '77') 'a custom_fields string that does not parse is unknown, never missing'
$batch = '{"tasks":[{"name":"plain","notes":"no link"},{"name":"m","notes":"' + $u + '","custom_fields":{"77":2}}]}'
Assert-Equal 'set'     (Get-AsanaMirrorFieldState -ToolInputJson $batch -FieldGid '77') 'in a batch only the task that cites an issue must carry it'
$batchMiss = '{"tasks":[{"name":"m1","notes":"' + $u + '","custom_fields":{"77":2}},{"name":"m2","notes":"https://github.com/a/xoxowildhearts/issues/3"}]}'
Assert-Equal 'missing' (Get-AsanaMirrorFieldState -ToolInputJson $batchMiss -FieldGid '77') 'and one mirror in the batch without it is missing'
$batchOuter = '{"notes":"' + $u + '","tasks":[{"name":"a","custom_fields":{"77":1}}]}'
Assert-Equal 'set'     (Get-AsanaMirrorFieldState -ToolInputJson $batchOuter -FieldGid '77') 'a batch whose URL sits outside its tasks judges every task, not the wrapper (Victor''s review)'
Assert-Equal 'missing' (Get-AsanaMirrorFieldState -ToolInputJson ('{"notes":"' + $u + '","custom_fields":{"77":[]}}') -FieldGid '77') 'an empty array is no score'
Assert-Equal 'missing' (Get-AsanaMirrorFieldState -ToolInputJson ('{"notes":"' + $u + '","custom_fields":{"77":{}}}') -FieldGid '77') 'nor is an empty object'
Assert-Equal 'missing' (Get-AsanaMirrorFieldState -ToolInputJson ('{"notes":"' + $u + '","custom_fields":5}') -FieldGid '77') 'custom_fields as a number is missing, never a throw (Sebastian''s review)'
Set-StrictMode -Version Latest
try { $strict = Get-AsanaMirrorFieldState -ToolInputJson ('{"notes":"' + $u + '","custom_fields":true}') -FieldGid '77' } catch { $strict = 'threw' }
Set-StrictMode -Off
Assert-Equal 'missing' $strict 'and a boolean under StrictMode is missing too, so the hook''s trap is never the route past both gates'
$bomJson = '{"tool_name":"x","tool_input":{"notes":"' + $u + '"}}'
Assert-Equal 1 @(Get-MirroredIssueRefs -Text (Get-AsanaMirrorToolInputText -Raw ([string][char]0xFEFF + $bomJson))).Count 'a payload behind a BOM is still parsed (#4054)'
Assert-Equal 1 @(Get-MirroredIssueRefs -Text (Get-AsanaMirrorToolInputText -Raw (([string][char]0x00EF) + [char]0x00BB + [char]0x00BF + $bomJson))).Count 'and behind the BOM''s three bytes decoded as cp1252'

$cfgDir = Join-Path ([IO.Path]::GetTempPath()) ('gam-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path (Join-Path $cfgDir 'scripts') | Out-Null
Assert-Equal '' (Get-ProjectAsanaPrioFieldGid -ProjectDir $cfgDir).Gid 'no repo-config means no Prio-Score field, so nothing is required'
Set-Content -LiteralPath (Join-Path $cfgDir 'scripts\repo-config.ps1') -Value "function Get-AsanaPrioFieldGid { '1216777665779947' }`nfunction Get-ReachLabel { 'tier-1' }" -Encoding ASCII
Assert-Equal '1216777665779947' (Get-ProjectAsanaPrioFieldGid -ProjectDir $cfgDir).Gid 'the seam''s answer is the field GID'
Assert-Equal 'tier-1' (Get-ProjectReachLabel -ProjectDir $cfgDir).Label 'and the reach label is read through the same reader'
Assert-Equal 'tier-1' (Get-ProjectMirrorLabel -ProjectDir $cfgDir).Label 'unanswered, the mirror label IS the reach label, as in every store (#4665)'
Set-Content -LiteralPath (Join-Path $cfgDir 'scripts\repo-config.ps1') -Value "function Get-ReachLabel { 'minor' }`nfunction Get-AsanaMirrorLabel { 'bwj' }" -Encoding ASCII
Assert-Equal 'bwj' (Get-ProjectMirrorLabel -ProjectDir $cfgDir).Label 'answered, Get-AsanaMirrorLabel goes before the reach label (#4665)'
Assert-Equal 'minor' (Get-ProjectReachLabel -ProjectDir $cfgDir).Label 'and the reach label keeps its own answer'
Remove-Item -LiteralPath (Join-Path $cfgDir 'scripts\repo-config.ps1')
Assert-Equal 'minor' (Get-ProjectMirrorLabel -ProjectDir $cfgDir).Label 'with no config at all it is the default reach label'
Set-Content -LiteralPath (Join-Path $cfgDir 'scripts\repo-config.ps1') -Value "throw 'broken config'" -Encoding ASCII
$broken = Get-ProjectMirrorLabel -ProjectDir $cfgDir
Assert-True (($broken.Label -eq 'minor') -and $broken.ReadFailed) 'a config that throws reads as the default with ReadFailed set, so every caller warns (Victor''s review, #4665)'
Set-Content -LiteralPath (Join-Path $cfgDir 'scripts\repo-config.ps1') -Value "function Get-AsanaPrioFieldGid { '1216777665779947' }`nfunction Get-ReachLabel { 'tier-1' }" -Encoding ASCII

# --- 2. The hook, on the paths that make no network call --------------------------------------------
Write-Host 'the hook, network-free paths' -ForegroundColor Cyan

$r = Invoke-Hook '{"tool_name":"mcp__claude_ai_Asana__create_tasks","tool_input":{"tasks":[{"name":"Plan the offsite","notes":"no link here"}]}}'
Assert-Equal 0 $r.Code 'a task citing no GitHub issue passes'
Assert-Equal '' $r.Err.Trim() 'and passes silently'

$r = Invoke-Hook '{"tool_name":"mcp__claude_ai_Asana__create_tasks","tool_input":{"tasks":[{"name":"x","notes":"https://github.com/someone/other-repo/issues/5"}]}}'
Assert-Equal 0 $r.Code 'a task citing an issue on a repo report-issue does not admit passes'

$r = Invoke-Hook 'github.com/a/smartwatchbanden/issues/1 but not json'
Assert-Equal 0 $r.Code 'an unparseable payload passes rather than blocking every Asana write'

$r = Invoke-Hook '{"tool_name":"mcp__claude_ai_Asana__create_tasks","tool_input":{"tasks":[{"name":"x","notes":"https://github.com/a/smartwatchbanden/issues/12345678901234567890"}]}}'
Assert-Equal 0 $r.Code 'an oversized issue number exits 0, not the crash exit 1 (#2482 review)'
Assert-True ($r.Err -notmatch 'at line|\.ps1:') 'and prints no stack trace'

# The Prio-Score refusal needs no tracker, so it runs here: a project whose seam names the field, and a
# mirror that does not set it (#4054).
$savedProjectDir = $env:CLAUDE_PROJECT_DIR
$env:CLAUDE_PROJECT_DIR = $cfgDir
try {
    $r = Invoke-Hook '{"tool_name":"mcp__claude_ai_Asana__create_task","tool_input":{"name":"x","notes":"https://github.com/a/smartwatchbanden/issues/9"}}'
    Assert-Equal 2 $r.Code 'a mirror without the Prio-Score is refused where the seam names the field (#4054)'
    Assert-True ($r.Err -match 'sets no Prio-Score' -and $r.Err -match 'a/smartwatchbanden#9') 'and the refusal names the issue and the missing score'
    # A call that passes this check goes on to ask gh about the issue, so it is not run here; the lib's
    # 'set' and 'unknown' asserts above are that half.
} finally {
    $env:CLAUDE_PROJECT_DIR = $savedProjectDir
    Remove-Item -Recurse -Force -LiteralPath $cfgDir -ErrorAction SilentlyContinue
}

# The pre-gate runs on the RAW payload, before any decode, so it is read out of the hook's source and
# held against both spellings. A process run cannot show it: past the pre-gate, a real issue costs a gh
# call, and this suite makes none.
$hookText = Get-Content -Raw -LiteralPath $Hook
$preGate  = [regex]::Match($hookText, "if \(\`$raw -notmatch '([^']+)'\)").Groups[1].Value
Assert-True ($preGate -ne '') 'the hook carries a raw-payload pre-gate'
Assert-True ('"notes":"https:\/\/github.com\/a\/smartwatchbanden\/issues\/9"' -match $preGate) 'the pre-gate lets a JSON-escaped issue URL through to the lib (#2482 review)'
Assert-True ('"notes":"https://github.com/a/smartwatchbanden/issues/9"' -match $preGate) 'and a plain one'
Assert-True (-not ('"notes":"see github.com for details"' -match $preGate)) 'and still stops a payload naming no issue'
# The second-task refusal (#5280) rides the one gh read: the reply must carry the body, and be judged.
Assert-True ($hookText -match '--json labels,body') 'the hook asks gh for the body beside the labels, in the same one read'
Assert-True ($hookText -match 'ConvertFrom-GhIssueTaskMarkers -Json') 'and judges its asana-task markers'

# --- 3. The registration ----------------------------------------------------------------------------
Write-Host 'hooks.json registration' -ForegroundColor Cyan

Assert-True (Test-Path -LiteralPath $HooksJson -PathType Leaf) 'dkj-repo-workflow-bwj ships a hooks.json'
$manifest = Get-Content -Raw -LiteralPath $HooksJson | ConvertFrom-Json
$entry = @($manifest.hooks.PreToolUse | Where-Object { @($_.hooks | Where-Object { $_.command -match 'guard-asana-mirror\.ps1' }).Count -gt 0 })
Assert-Equal 1 $entry.Count 'guard-asana-mirror.ps1 is registered as a PreToolUse hook exactly once'
$matcher = '^(?:' + $entry[0].matcher + ')$'
foreach ($tool in @('mcp__claude_ai_Asana__create_tasks', 'mcp__claude_ai_Asana__create_task_preview_v4',
                    'mcp__claude_ai_Asana_2__create_tasks', 'mcp__asana__create_task')) {
    Assert-True ($tool -match $matcher) "the matcher covers $tool"
}
foreach ($tool in @('mcp__claude_ai_Asana__update_tasks', 'mcp__claude_ai_Asana__add_comment',
                    'mcp__claude_ai_Asana__create_project', 'Bash')) {
    Assert-True (-not ($tool -match $matcher)) "the matcher leaves $tool alone"
}

Write-Host ""
Write-Host "Summary: $script:pass passed, $script:fail failed" -ForegroundColor $(if ($script:fail -eq 0) { 'Green' } else { 'Red' })
if ($script:fail -gt 0) { exit 1 }
exit 0
