<#
.SYNOPSIS
    Enforce the machine-wide Chrome Incognito and Edge InPrivate availability policies.

.DESCRIPTION
    Checks or sets both machine-wide policy values to REG_DWORD 1. Browser URL allowlists can override them.
    Exit 0 requires all policy values to be verified. Exit 1 indicates drift or failure.

.NOTES
    Run context : SYSTEM (Run this script using the logged-on credentials = No)
    PowerShell  : 64-bit Windows PowerShell 5.1
    Pair        : Detect-DisablePrivateBrowsing.ps1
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
    foreach ($policy in $Policies) {
        if (Test-PolicyValue -Policy $policy) { continue }

        # RegistryKey.CreateSubKey opens an existing key without deleting its other values.
        $key = [Microsoft.Win32.Registry]::LocalMachine.CreateSubKey($policy.Path)
        if ($null -eq $key) { throw 'Could not open policy key for writing.' }
        try { $key.SetValue($policy.Name, $policy.Value, [Microsoft.Win32.RegistryValueKind]::DWord) }
        finally { $key.Dispose() }
    }

    $failed = @($Policies | Where-Object { -not (Test-PolicyValue -Policy $_) }).Count
    if ($failed) {
        Write-Output "Remediation failed: $failed browser availability policy values could not be verified."
        exit 1
    }

    Write-Output 'Remediated: Chrome and Edge availability registry policies set and verified.'
    exit 0
}
catch {
    Write-Output 'Remediation error: could not apply the required browser registry policies.'
    exit 1
}
