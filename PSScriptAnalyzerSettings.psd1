@{
    Severity     = @('Error', 'Warning')
    ExcludeRules = @(
        # Intune scripts are not interactive and do not need -WhatIf/-Confirm support.
        'PSUseShouldProcessForStateChangingFunctions'
    )
}
