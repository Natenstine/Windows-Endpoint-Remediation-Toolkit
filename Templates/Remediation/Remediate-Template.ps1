<#
.SYNOPSIS
    Intune remediation: <one line on what is changed>.

.DESCRIPTION
    <Every change the script makes, and anything users will notice.>

    Exit 0 = remediated and verified. Exit 1 = remediation failed.

.NOTES
    Run context : SYSTEM | LOGGED-ON USER
    PowerShell  : 64-bit
    Pair        : Detect-<Name>.ps1
    Rollback    : <how to undo the change>
#>

$ErrorActionPreference = 'Stop'

# ---------------------------------------------------------------------------
# Settings (keep identical in both scripts)
# ---------------------------------------------------------------------------
# $Settings = @{
#     ExampleValue = 1
# }

try {
    # 1. Apply the required state (safe to run repeatedly)

    # 2. Verify it, using the same logic as the detection script
    $verified = $true

    if (-not $verified) {
        Write-Output 'Remediation failed: <what did not apply>.'
        exit 1
    }

    Write-Output 'Remediated: <what changed>.'
    exit 0
}
catch {
    Write-Output "Remediation error: $($_.Exception.Message)"
    exit 1
}
