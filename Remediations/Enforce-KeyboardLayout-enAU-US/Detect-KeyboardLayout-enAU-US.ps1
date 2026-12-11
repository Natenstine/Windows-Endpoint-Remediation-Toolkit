<#
.SYNOPSIS
    Intune detect: enforce en-AU with only the US keyboard for the current user.

.DESCRIPTION
    Requires en-AU as the sole preferred language with only TIP 0C09:00000409,
    the same default input override, no legacy UK layout entries and, by default,
    disabled legacy language and keyboard switching hotkeys.

.NOTES
    Run context : LOGGED-ON USER (Run this script using the logged-on credentials = Yes)
    PowerShell  : 64-bit Windows PowerShell 5.1
    Pair        : Remediate-KeyboardLayout-enAU-US.ps1
#>

$ErrorActionPreference = 'Stop'

# Keep these settings identical in both scripts.
$Settings = @{
    LanguageTag    = 'en-AU'
    InputTip       = '0C09:00000409'
    BlockedKlids   = @('00000809', '00000452')
    DisableHotkeys = $true
}

$PreloadKey = 'Keyboard Layout\Preload'
$SubstitutesKey = 'Keyboard Layout\Substitutes'
$ToggleKey = 'Keyboard Layout\Toggle'
$HotkeyNames = 'Hotkey', 'Language Hotkey', 'Layout Hotkey'

function Get-KeyboardRegistryValue {
    param([string]$Path)

    $values = @{}
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($Path)
    if ($null -eq $key) { return $values }
    try {
        foreach ($name in $key.GetValueNames()) {
            if (-not $name) { continue }
            $values[$name] = @{
                Data = $key.GetValue($name, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
                Kind = $key.GetValueKind($name)
            }
        }
        return $values
    }
    finally { $key.Dispose() }
}

function Get-KeyboardState {
    $languages = @(Get-WinUserLanguageList)
    $preferred = $languages | Where-Object LanguageTag -eq $Settings.LanguageTag | Select-Object -First 1
    $tips = @($preferred.InputMethodTips)
    $override = Get-WinDefaultInputMethodOverride

    $preload = Get-KeyboardRegistryValue -Path $PreloadKey
    $substitutes = Get-KeyboardRegistryValue -Path $SubstitutesKey
    $ukSubstitutes = @{}
    foreach ($name in $substitutes.Keys) {
        if ($substitutes[$name].Data -in $Settings.BlockedKlids) {
            $ukSubstitutes[$name] = $substitutes[$name].Data
        }
    }

    $ukPreload = @{}
    foreach ($name in $preload.Keys) {
        $klid = $preload[$name].Data
        if ($klid -isnot [string]) { continue }
        if ($klid -in $Settings.BlockedKlids -or $ukSubstitutes.ContainsKey($klid) -or
            ($klid -match '^d[0-9a-f]{3}0809$' -and -not $substitutes.ContainsKey($klid))) {
            $ukPreload[$name] = $klid
        }
    }

    $wrongHotkeys = @()
    if ($Settings.DisableHotkeys) {
        $hotkeys = Get-KeyboardRegistryValue -Path $ToggleKey
        $wrongHotkeys = @($HotkeyNames | Where-Object {
            $hotkeys[$_].Kind -ne [Microsoft.Win32.RegistryValueKind]::String -or $hotkeys[$_].Data -cne '3'
        })
    }

    return @{
        Preferred     = $preferred
        LanguageDrift = ($languages.Count -ne 1 -or -not $preferred -or
                         $tips.Count -ne 1 -or $tips[0] -ne $Settings.InputTip)
        OverrideDrift = ($override.InputMethodTip -ne $Settings.InputTip)
        UkPreload     = $ukPreload
        UkSubstitutes = $ukSubstitutes
        WrongHotkeys  = $wrongHotkeys
    }
}

function Get-KeyboardProblem {
    param([hashtable]$State)

    if ($State.LanguageDrift) { 'expected en-AU with only the US TIP' }
    if ($State.OverrideDrift) { 'incorrect input override' }
    if ($State.UkPreload.Count -or $State.UkSubstitutes.Count) { 'legacy UK registry entries' }
    if ($State.WrongHotkeys.Count) { 'incorrect legacy hotkey settings' }
}

try {
    $problems = @(Get-KeyboardProblem -State (Get-KeyboardState))
    if ($problems.Count) {
        Write-Output "Non-compliant: $($problems -join '; ')."
        exit 1
    }

    Write-Output "Compliant: $($Settings.LanguageTag) with only the US keyboard ($($Settings.InputTip))."
    exit 0
}
catch {
    Write-Output 'Detection error: could not verify current-user keyboard settings.'
    exit 1
}
