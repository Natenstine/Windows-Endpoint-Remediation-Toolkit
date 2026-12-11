<#
.SYNOPSIS
    Enforce the machine-wide Chrome Incognito and Edge InPrivate availability policies.

.DESCRIPTION
    Checks or sets both machine-wide policy values to REG_DWORD 1. Browser URL allowlists can override them.
    Exit 0 requires all policy values to be verified. Exit 1 indicates drift or failure.

.NOTES
    Run context : SYSTEM (Run this script using the logged-on credentials = No)
    PowerShell  : 64-bit Windows PowerShell 5.1
    Pair        : Remediate-DisablePrivateBrowsing.ps1
#>

$ErrorActionPreference = 'Stop'

$Policies = @(
    @{ Path = 'SOFTWARE\Policies\Google\Chrome'; Name = 'IncognitoModeAvailability'; Value = 1 }
    @{ Path = 'SOFTWARE\Policies\Microsoft\Edge'; Name = 'InPrivateModeAvailability'; Value = 1 }
)

function Test-PolicyValue {
    param([hashtable]$Policy)

    $key = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($Policy.Path)
    if ($null -eq $key) { return $false }
    try {
        $value = $key.GetValue($Policy.Name, $null)
        return ($null -ne $value -and
            $key.GetValueKind($Policy.Name) -eq [Microsoft.Win32.RegistryValueKind]::DWord -and
            $value -eq $Policy.Value)
    }
    finally { $key.Dispose() }
}

try {
    $failed = @($Policies | Where-Object { -not (Test-PolicyValue -Policy $_) }).Count
    if ($failed) {
        Write-Output "Non-compliant: $failed of $($Policies.Count) browser availability policy values are missing or incorrect."
        exit 1
    }

    Write-Output 'Compliant: Chrome and Edge availability registry policies verified.'
    exit 0
}
catch {
    Write-Output 'Detection error: could not read the required browser registry policies.'
    exit 1
}
