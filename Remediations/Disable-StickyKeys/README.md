# Intune Guide: Disable Sticky Keys

## Overview

This remediation provides Microsoft Intune detection and remediation scripts to disable **Sticky Keys** across managed Windows devices.

It is intended for environments where administrators want to reduce the risk of accessibility hotkey misuse at the Windows sign-in screen and ensure Sticky Keys is disabled consistently across device and user contexts.

The solution uses the following Intune approach:

```text
Part 1: Detection
Part 2: Remediation
Part 3: Validation and support guidance
```

The **detection script** checks whether Sticky Keys is disabled across the required Windows registry locations.

The **remediation script** applies the required Sticky Keys configuration where missing or incorrect.

Together, these scripts provide both visibility and correction:

```text
Detection = checks the current state
Remediation = corrects the state if required
```

---

## What this solution does

This solution is intended to:

- Detect whether Sticky Keys is disabled for the Windows sign-in screen.
- Detect whether Sticky Keys is disabled for currently loaded user profiles.
- Detect whether Sticky Keys is disabled for existing offline local user profiles.
- Detect whether Sticky Keys is disabled for the Default User profile used by future users.
- Remediate missing or incorrect Sticky Keys registry settings.
- Support deployment through Microsoft Intune Scripts and remediations.
- Improve consistency across managed Windows devices.
- Support security hardening and endpoint configuration baselines.
- Provide a repeatable deployment and support process.

---

## Included files

```text
Detect-DisableStickyKeys.ps1
Remediate-DisableStickyKeys.ps1
README.md
```

---

## Intended use

This guide is written for Intune administrators managing Windows devices where Sticky Keys should be disabled across both device-level and user-profile contexts.

It can be adapted for education, enterprise, shared device, kiosk, lab, or managed user-device environments.

This solution is best suited to environments where Windows devices are centrally managed and where administrators want to ensure Sticky Keys cannot be invoked from the sign-in screen or re-enabled within user profiles.

---

## Important notes

These scripts are designed to run in the **system context**.

The system context is required because the scripts need to access:

```text
HKEY_USERS\.DEFAULT
Loaded user registry hives
Offline local user profile hives
C:\Users\Default\NTUSER.DAT
```

The scripts configure Sticky Keys using the following registry path structure:

```text
Control Panel\Accessibility\StickyKeys
```

Both values are strings (`REG_SZ`).

```text
Flags        = 506
HotKeyActive = 0
```

The Flags value clears the Sticky Keys on bit and the five-Shift shortcut bit. The fixed value also replaces other Sticky Keys flags on targeted profiles.

This solution may affect the following workflows:

- Users who rely on Sticky Keys as an accessibility feature.
- Shared devices where users expect accessibility shortcuts to remain available.
- Devices used in support, lab, kiosk, or accessibility-specific scenarios.

Normal use of the device should continue as expected, but always validate against your own environment and user requirements.

Always test in a small pilot group before deploying broadly.

---

## Requirements

- Microsoft Intune.
- Windows 10 or later.
- Intune Scripts and remediations support.
- Target devices enrolled and managed by Intune.
- Appropriate user or device groups for assignment.
- 64-bit Windows PowerShell 5.1 and the Windows Offline Registry Library (`%SystemRoot%\System32\offreg.dll`). Validate the library and private hive access on your supported Windows builds.
- Administrator review before production deployment.

---

## Disclaimer

These scripts and instructions are provided as-is.

Test carefully before production deployment. Review and adapt the scripts to suit your own environment, device management policies, compliance requirements, accessibility requirements, and user requirements.

---

## License

This project is licensed under the MIT License.

For the full license terms, see the [`LICENSE`](../../LICENSE) file included in this repository.

---

# Deployment guide

The following guide covers the Microsoft Intune deployment process.

This deployment uses:

```text
Detection script: Detect-DisableStickyKeys.ps1
Remediation script: Remediate-DisableStickyKeys.ps1
```

The detection script checks whether Sticky Keys is disabled across the Windows sign-in screen, loaded user profiles, existing offline user profiles, and the Default User profile.

If Sticky Keys is enabled or incorrectly configured in any checked location, the remediation script applies the required registry settings.

---

# Phase 1: Scripts and remediations

The first phase uses the following items:

```text
Detection script: Detect-DisableStickyKeys.ps1
Remediation script: Remediate-DisableStickyKeys.ps1
```

The detection process checks whether Sticky Keys is disabled in the required registry locations.

If the required state is missing, incorrect, or cannot be verified, detection exits `1` and Intune can start remediation.

---

## 1. Prepare the files

Create and save the required files locally.

### Detection script

Save the detection script as:

```text
Detect-DisableStickyKeys.ps1
```

The expected detection behaviour is:

|Result|Meaning|
|---|---|
|Exit 0|Compliant|
|Exit 1|Non-compliant, remediation required|

---

### Remediation script

Save the remediation script as:

```text
Remediate-DisableStickyKeys.ps1
```

The remediation script applies the required Sticky Keys configuration across:

```text
Windows sign-in screen
Currently loaded user profiles
Existing offline local user profiles
Default User profile
```

Expected registry settings:

```text
Path: Control Panel\Accessibility\StickyKeys
Flags = 506
HotKeyActive = 0
```

---

## 2. Go to Scripts and remediations

In the Intune admin center, go to:

```text
Devices > Windows > Scripts and remediations
```

Then select:

```text
Create > Script package
```

---

## 3. Basics

Enter the following details:

```text
Name: WIN - Devices - Disable Sticky Keys
Description: Detects and disables Sticky Keys across sign-in screen, user profiles, and the Default User profile.
```

Then select **Next**.

---

## 4. Settings

Upload the detection script:

```text
Detect-DisableStickyKeys.ps1
```

Upload the remediation script:

```text
Remediate-DisableStickyKeys.ps1
```

Configure the script settings as follows:

|Setting|Recommended value|
|---|---|
|Run this script using the logged-on credentials|No|
|Enforce script signature check|No, unless scripts are signed|
|Run script in 64-bit PowerShell|Yes|

These scripts should run in the **system context** because they access device-level and user hive registry locations.

Then select **Next**.

---

## 5. Assignments

Assign the remediation package to the required device group.

Example:

```text
Included groups: Windows - Managed Devices
```

Avoid assigning the solution to users or devices where Sticky Keys or accessibility shortcuts are required for accessibility support or approved user accommodations.

Then select **Next**.

---

## 6. Schedule

Configure the remediation schedule.

Recommended schedule:

```text
Daily
```

If configuration drift is common or the setting is frequently changed, use a more frequent schedule.

Example:

```text
Every 2 hours
```

Then select **Next**.

---

## 7. Review + create

Review the configuration and select:

```text
Create
```

---

## Recommended remediation configuration

|Item|Recommended setting|
|---|---|
|Detection script|Detect-DisableStickyKeys.ps1|
|Remediation script|Remediate-DisableStickyKeys.ps1|
|Run as logged-on user|No|
|Run in 64-bit PowerShell|Yes|
|Assignment|Required device group/s|
|Schedule|Daily, or more frequent if required|

---

## Expected behaviour

When the remediation package runs, Intune first checks the current state.

If both string values are verified across all required locations, the result should be:

```text
Compliant
```

No remediation is required.

If Sticky Keys is enabled or incorrectly configured in one or more checked locations, the result should be:

```text
Non-Compliant
```

The remediation script then applies the required registry settings:

```text
Flags = 506
HotKeyActive = 0
```

Remediation exits `0` only after every required hive has been updated or already matches, and has been verified. A successful run should be followed by:

```text
Compliant
```

---

## Validation

After deployment has run, confirm the expected result.

### Validate the Windows sign-in screen registry location

Run PowerShell as administrator:

```powershell
Get-ItemProperty -Path "Registry::HKEY_USERS\.DEFAULT\Control Panel\Accessibility\StickyKeys" | Select-Object Flags, HotKeyActive
```

Expected result:

```text
Flags        : 506
HotKeyActive : 0
```

### Validate a loaded user profile

Run PowerShell as administrator:

```powershell
Get-ChildItem -Path "Registry::HKEY_USERS" |
    Where-Object {
        $_.PSChildName -match "^S-1-(5-21|12-1)-" -and
        $_.PSChildName -notmatch "_Classes$"
    } |
    ForEach-Object {
        $Path = "Registry::HKEY_USERS\$($_.PSChildName)\Control Panel\Accessibility\StickyKeys"
        Get-ItemProperty -Path $Path -ErrorAction SilentlyContinue |
            Select-Object @{Name = "SID"; Expression = { $_.PSPath } }, Flags, HotKeyActive
    }
```

Expected result:

```text
Flags        : 506
HotKeyActive : 0
```

Additional validation steps:

- Confirm the Intune remediation package reports the device as compliant.
- Confirm remediation logs show successful configuration.
- Confirm the change persists after restart.
- Confirm the change persists after user sign-out and sign-in.
- Confirm expected accessibility workflows are not required for targeted users.
- Confirm support teams are aware of the expected behaviour.

---

## Recommended testing

Before broad deployment, test against a small pilot group.

Recommended pilot checks:

- Confirm detection works before remediation.
- Confirm remediation applies the expected registry settings.
- Confirm a second detection run reports compliant.
- Confirm there are no unexpected user-experience issues.
- Confirm the change works after restart.
- Confirm the change works after sign-out and sign-in.
- Confirm reporting in Intune matches the expected result.
- Test local, AD, and Entra ID profiles, both signed in and offline. Verify Default User by creating a test profile after deployment. Include a locked or unreadable test profile and confirm the package reports failure without a profile identifier.
- Test on a shared device if this will be deployed to shared environments.
- Test any known accessibility or support workflows.

---

## Remediation notes

This remediation should run in the **system context**.

The setting is stored under user registry hives, including:

```text
HKEY_USERS\.DEFAULT
HKEY_USERS\<User SID>
Offline user NTUSER.DAT files
C:\Users\Default\NTUSER.DAT
```

The remediation script attempts to configure:

- The Windows sign-in screen context.
- Currently loaded user profiles.
- Existing offline local user profiles.
- The Default User profile for future users.

The detection script checks the same scope and returns non-compliant if any required location is missing or incorrectly configured.

Required targets are the sign-in hive (`.DEFAULT`), Default User, and the union of currently loaded and registered local, AD, and Entra ID user profiles (`S-1-5-21-*` and `S-1-12-1-*`). The Default User location comes from the `ProfileList` registry configuration. A registered offline profile with a missing or unreadable hive remains a failure.

Detection reads offline files through the Windows Offline Registry Library with no global hive mount or writes to the profile. Remediation uses a process-private application hive, closes its handles explicitly, and verifies the file with the same offline reader. When a profile changes state during access, the scripts recheck the loaded SID and retry once. A missing, corrupt, locked, or unsupported required hive makes the package exit `1`. Intune output contains counts without profile SIDs or paths.

This solution helps reduce configuration drift but may not prevent every possible manual change if a user or administrator later reconfigures accessibility settings.

This solution should be reviewed if Windows accessibility behaviour, organisational requirements, or security standards change.

---

## What this will and will not do

This will:

- Disable Sticky Keys for the Windows sign-in screen.
- Disable Sticky Keys for currently loaded user profiles.
- Disable Sticky Keys for registered offline profiles that Windows can open and verify. Report failures for required profiles that could not be processed.
- Disable Sticky Keys for the Default User profile used by future users.
- Provide Intune-compatible detection and remediation.
- Return meaningful exit codes for compliance and remediation reporting.

This will not:

- Remove Windows accessibility features from the operating system.
- Prevent all possible offline tampering scenarios by itself.
- Replace BitLocker, Secure Boot, endpoint protection, or broader device security controls.
- Guarantee compliance on devices where user hives cannot be loaded due to corruption, permissions, or profile issues.
- Account for approved accessibility exceptions unless those devices or users are excluded from assignment.

---

## Rollback

Remove the remediation assignment first, then restore the prior `Flags` and `HotKeyActive` values in each affected hive, including Default User. Retain a record of the previous value and type for any profile that needs rollback.

Rollback should only be used where Sticky Keys is required and the associated risk or operational impact has been accepted.

Example rollback action:

```text
Remove the Intune remediation assignment or exclude the required device/user group.
```

Example rollback command for the Windows sign-in screen:

```powershell
Set-ItemProperty -Path "Registry::HKEY_USERS\.DEFAULT\Control Panel\Accessibility\StickyKeys" -Name "Flags" -Value "510"
Set-ItemProperty -Path "Registry::HKEY_USERS\.DEFAULT\Control Panel\Accessibility\StickyKeys" -Name "HotKeyActive" -Value "1"
```

Administrators should confirm the required rollback values for their own Windows build and accessibility requirements before applying rollback broadly.

---

## Support notes

Use this section for internal support guidance.

Suggested details to include:

```text
Owner: ICT
Deployment type: Intune Scripts and remediations
Target group: Windows managed device group
User impact: Sticky Keys hotkey/accessibility shortcut disabled
Exception process: Exclude approved accessibility users or devices from the assignment
Rollback process: Remove assignment or deploy approved rollback configuration
```

Support teams should check the following when troubleshooting:

- Whether the device is included in the assigned Intune group.
- Whether the device has received the remediation package.
- Whether the remediation ran in the system context.
- Whether 64-bit PowerShell was enabled.
- Whether Intune reports detection or remediation failure.
- Whether local user profile hives could be loaded.
- Whether the Default User hive exists and can be loaded.
- Whether an accessibility exception is required.
