<#
.SYNOPSIS
    Intune detect: enforce a configured Windows time zone.

.DESCRIPTION
    Checks the Windows time-zone ID and, if enabled, the automatic time-zone startup mode.
    Exit 0 requires all configured settings to be verified. Exit 1 indicates drift or failure.

.NOTES
    Run context : SYSTEM (Run this script using the logged-on credentials = No)
    PowerShell  : 64-bit Windows PowerShell 5.1
    Pair        : Remediate-WindowsTimeZone.ps1
#>

$ErrorActionPreference = 'Stop'

# Keep these settings identical in both scripts.
$Settings = @{
    ExpectedTimeZoneId  = 'W. Australia Standard Time'
    ExpectedName        = 'Perth / Western Australia'
    TimeServiceName     = 'W32Time'
    DisableAutoTimeZone = $false
}

$AutoTimeZoneKey = 'SYSTEM\CurrentControlSet\Services\tzautoupdate'

function Test-AutoTimeZoneDisabled {
    $key = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($AutoTimeZoneKey)
    if ($null -eq $key) { return $false }
    try {
        $start = $key.GetValue('Start', $null)
        return ($start -is [int] -and $start -eq 4 -and
            $key.GetValueKind('Start') -eq [Microsoft.Win32.RegistryValueKind]::DWord)
    }
    finally { $key.Dispose() }
}

try {
    $current = (Get-TimeZone).Id
    $problems = @()
    if ($current -ne $Settings.ExpectedTimeZoneId) { $problems += "time zone is '$current'" }
    if ($Settings.DisableAutoTimeZone -and -not (Test-AutoTimeZoneDisabled)) {
        $problems += 'automatic time zone is not verified disabled'
    }

    if ($problems) {
        Write-Output "Non-compliant: $($problems -join '; ')."
        exit 1
    }

    Write-Output "Compliant: time zone '$current' ($($Settings.ExpectedName))."
    exit 0
}
catch {
    Write-Output 'Detection error: could not verify time-zone settings.'
    exit 1
}
