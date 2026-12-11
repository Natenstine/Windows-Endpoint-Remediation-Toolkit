<#
.SYNOPSIS
    Intune remediate: enforce a configured Windows time zone.

.DESCRIPTION
    Checks the Windows time-zone ID and, if enabled, the automatic time-zone startup mode.
    Exit 0 requires all configured settings to be verified. Exit 1 indicates drift or failure.

.NOTES
    Run context : SYSTEM (Run this script using the logged-on credentials = No)
    PowerShell  : 64-bit Windows PowerShell 5.1
    Pair        : Detect-WindowsTimeZone.ps1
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
    $target = Get-TimeZone -ListAvailable | Where-Object Id -eq $Settings.ExpectedTimeZoneId
    if (-not $target) {
        Write-Output 'Remediation failed: the configured Windows time-zone ID is invalid.'
        exit 1
    }

    if ($Settings.DisableAutoTimeZone -and -not (Test-AutoTimeZoneDisabled)) {
        $key = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($AutoTimeZoneKey, $true)
        if ($null -eq $key) {
            Write-Output 'Remediation failed: the automatic time-zone service key is missing.'
            exit 1
        }
        try { $key.SetValue('Start', 4, [Microsoft.Win32.RegistryValueKind]::DWord) }
        finally { $key.Dispose() }

        if (-not (Test-AutoTimeZoneDisabled)) {
            Write-Output 'Remediation failed: could not verify automatic time zone is disabled.'
            exit 1
        }
    }

    $before = (Get-TimeZone).Id
    if ($before -ne $target.Id) { Set-TimeZone -Id $target.Id }

    # Resync is best effort. /nowait acknowledges the request only.
    try {
        $service = Get-Service -Name $Settings.TimeServiceName
        if ($service.Status -ne 'Running') {
            Start-Service -Name $Settings.TimeServiceName
            $service.WaitForStatus('Running', [TimeSpan]::FromSeconds(15))
        }

        # Windows PowerShell 5.1 can turn redirected native stderr into a terminating error.
        $ErrorActionPreference = 'Continue'
        try {
            $null = & w32tm.exe /resync /nowait 2>&1
            $w32tmExit = $LASTEXITCODE
        }
        finally { $ErrorActionPreference = 'Stop' }
        $resync = if ($w32tmExit -eq 0) { 'resync requested' } else { "resync failed (w32tm exit $w32tmExit)" }
    }
    catch { $resync = 'resync request failed' }

    $after = (Get-TimeZone).Id
    if ($after -ne $target.Id -or ($Settings.DisableAutoTimeZone -and -not (Test-AutoTimeZoneDisabled))) {
        Write-Output 'Remediation failed: time-zone settings could not be verified.'
        exit 1
    }

    Write-Output "Remediated: time zone '$after' ($($Settings.ExpectedName)); $resync."
    exit 0
}
catch {
    Write-Output 'Remediation error: could not apply the configured time-zone settings.'
    exit 1
}
