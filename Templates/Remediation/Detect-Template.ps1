<#
.SYNOPSIS
    Intune detection: <one line on what is checked>.

.DESCRIPTION
    <What compliant looks like, and every condition that makes the device non-compliant.>

    Exit 0 = compliant. Exit 1 = non-compliant (remediation required) or detection error.

.NOTES
    Run context : SYSTEM | LOGGED-ON USER
    PowerShell  : 64-bit
    Pair        : Remediate-<Name>.ps1
#>

$ErrorActionPreference = 'Stop'

# ---------------------------------------------------------------------------
# Settings (keep identical in both scripts)
# ---------------------------------------------------------------------------
# $Settings = @{
#     ExampleValue = 1
# }

try {
    $problems = @()

    # if (<check fails>) { $problems += '<short description>' }

    if ($problems) {
        Write-Output "Non-compliant: $($problems -join '; ')"
        exit 1
    }

    Write-Output 'Compliant: <short description>.'
    exit 0
}
catch {
    Write-Output "Detection error: $($_.Exception.Message)"
    exit 1
}
