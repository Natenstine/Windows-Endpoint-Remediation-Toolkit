<#
.SYNOPSIS
    Disable Acrobat and Acrobat Reader DC JavaScript via FeatureLockDown.

.DESCRIPTION
    Checks or sets bDisableJavaScript as REG_DWORD 1 in the native and Adobe WOW policy paths.
    Exit 0 requires all policy values to be verified. Exit 1 indicates drift or failure.

.NOTES
    Run context : SYSTEM (Run this script using the logged-on credentials = No)
    PowerShell  : 64-bit Windows PowerShell 5.1
    Pair        : Detect-DisableAcrobatJavaScript.ps1
#>

$ErrorActionPreference = 'Stop'

$PolicyPaths = @(
    'SOFTWARE\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown'
    'SOFTWARE\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown'
    'SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown'
    'SOFTWARE\WOW6432Node\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown'
)
$Policies = foreach ($path in $PolicyPaths) {
    @{ Path = $path; Name = 'bDisableJavaScript'; Value = 1 }
}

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
        Write-Output "Remediation failed: $failed Acrobat JavaScript policy values could not be verified."
        exit 1
    }

    Write-Output 'Remediated: Acrobat JavaScript lock registry policies set and verified.'
    exit 0
}
catch {
    Write-Output 'Remediation error: could not apply the required Acrobat registry policies.'
    exit 1
}
