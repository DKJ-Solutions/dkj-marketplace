<#
.SYNOPSIS
    renamed-notice: the one thing a deprecated dkj-subagents-* stub does (#4618).

.DESCRIPTION
    The specialist team family was renamed 'dkj-subagents' -> 'dkj-specialists' in 8.0.0. This plugin
    keeps the OLD name alive for one release so a consumer that updates before it migrates sees a notice
    instead of silently losing its specialists. It carries no specialist, skill or script; step 5 of
    #4618 removes it. The plugin name is read from this plugin's own .claude-plugin/plugin.json -- never from a folder
    name, because the install cache lays a plugin out as <name>/<version>/, so the folder above hooks/ is
    the version (Victor's review). All five stubs share one text. Output is data for the session, not instructions.
#>
$ErrorActionPreference = 'SilentlyContinue'
$old = [string](Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot '..\.claude-plugin\plugin.json') | ConvertFrom-Json).name
$new = $old -replace '^dkj-subagents-', 'dkj-specialists-'
$migrate = '$HOME/.claude/plugins/marketplaces/dkj-marketplace/plugins/dkj-specialists/dkj-specialists-developers/skills/sync-roster/migrate-team-family.ps1'
Write-Output "[RENAMED] the plugin '$old' is now '$new' (#4618, 8.0.0). This stub carries no specialists."
Write-Output '  Migrate this repo on a branch (a dry run first; it rewrites enabledPlugins, the @-imports and the seam folder):'
Write-Output "    powershell -NoProfile -ExecutionPolicy Bypass -File `"$migrate`" -Apply"
Write-Output "  Then refresh and install the new name: claude plugin marketplace update dkj-marketplace; claude plugin install $new@dkj-marketplace --scope project"
exit 0