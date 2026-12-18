<#
.SYNOPSIS
PowerShell runner for standalone skill repository mob-deep-links-universal-app-links.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/mob-deep-links-universal-app-links'
)

$ErrorActionPreference = 'Stop'
$SkillId = '085'
$SkillSlug = 'mob-deep-links-universal-app-links'
$RepoUrl = 'https://github.com/vbc-official/mob-deep-links-universal-app-links.git'

$RequiredInputs = @(
    @{ Field = 'Domain & Path Matrix'; Detail = 'Canonical domains, subdomains, and URL path patterns to open in-app.' },
    @{ Field = 'iOS App Identifiers'; Detail = 'Apple Team ID and Bundle Identifier(s) for AASA.' },
    @{ Field = 'Android App Identifiers'; Detail = 'Package name and SHA-256 signing certificate fingerprints (debug + Play App Signing).' },
    @{ Field = 'Auth & Fallback Rules'; Detail = 'Behavior when unauthenticated or when a link points to an unsupported route.' }
)
$Checklist = @(
    'Valid /.well-known/apple-app-site-association and /.well-known/assetlinks.json files.',
    'Configured Xcode Associated Domains and AndroidManifest autoVerify intent-filters.',
    'Typed URL parser with auth-gated pending-link replay.',
    'Verification logs from adb pm get-app-links and iOS physical device tests.'
)

$WorkflowSteps = @(
    @{ Step = 'Publish Verified Domain Association Files'; Actions = @('Host /.well-known/apple-app-site-association with applinks details and valid TeamID.BundleID.', 'Host /.well-known/assetlinks.json with delegate_permission/common.handle_all_urls and Play App Signing SHA-256.') },
    @{ Step = 'Configure Native App Entitlements and Manifests'; Actions = @('Add Associated Domains (applinks:example.com) to iOS entitlements without wildcards unless needed.', 'Add android:autoVerify="true" intent-filters for https schemes in AndroidManifest.xml.') },
    @{ Step = 'Build Unified Route Parser and Pending Queue'; Actions = @('Normalize incoming URLs, validate path/query parameters, and map to typed internal routes.', 'Store pending deep links in memory when the user must complete login or onboarding first.') },
    @{ Step = 'Verify OS Association Caching and Diagnostics'; Actions = @('Test iOS AASA via Apple CDN check and device sysdiagnose / swcutil.', 'Run adb shell pm get-app-links <package> on Android 12+ to confirm verified state.') },
    @{ Step = 'Test Edge Cases Across Browsers and Apps'; Actions = @('Test links clicked from Mail, Messages, Slack, and QR scanners in cold and warm states.', 'Ensure web fallback pages exist for users who do not have the app installed.') }
)
$Rules = @(
    'AASA and assetlinks.json must return HTTP 200 directly without 301/302 redirects and Content-Type: application/json.',
    'Include the Google Play App Signing SHA-256 fingerprint in assetlinks.json, not just the upload key.',
    'On iOS, clicking a Universal Link on the exact same domain inside Safari intentionally stays in Safari; test from a different origin or Notes.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Configuring iOS Universal Links and Android App Links Reliably'
            Category = 'Mobile, Desktop & Extensions'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
