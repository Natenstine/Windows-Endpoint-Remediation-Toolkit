# Intune Guide: Disable Chrome Incognito and Edge InPrivate Browsing

## Overview

This remediation provides Microsoft Intune detection and remediation scripts to disable private browsing modes on managed Windows devices.

The solution targets:

```text
Google Chrome Incognito mode
Microsoft Edge InPrivate mode
```

It is intended for environments where private browsing should be restricted for security, compliance, classroom management, safeguarding, or operational reasons.

The solution uses the following Intune approach:

```text
Part 1: Detection
Part 2: Remediation
Part 3: Validation and support guidance
```

The detection script checks whether the required machine-wide browser policy registry values are present.

The remediation script creates or corrects the required machine-wide policy registry values where needed.

Together, these controls provide both visibility and correction:

```text
Detection = checks the current state
Remediation = corrects the state if required
```

---

## What this solution does

This solution is intended to:

- Detect whether Chrome Incognito mode is disabled.
- Detect whether Edge InPrivate mode is disabled.
- Identify devices where one or both policies are missing or incorrectly configured.
- Remediate missing or incorrect registry policy values.
- Apply the settings machine-wide using `HKLM`.
- Support deployment through Microsoft Intune Remediations.
- Improve consistency across managed Windows devices.
- Provide a backup enforcement method where Intune configuration profiles may not have applied successfully.

---

## Included files

```text
Detect-DisablePrivateBrowsing.ps1
Remediate-DisablePrivateBrowsing.ps1
README.md
```

---

## Intended use

This guide is written for Intune administrators managing Windows devices where Chrome Incognito and Edge InPrivate browsing should be disabled for all users on the device.

It can be adapted for education, enterprise, shared device, kiosk, lab, or managed user-device environments.

This solution is best suited to environments where a configuration profile is already being used, but a remediation script is required as a backup control to catch missed or drifted devices.

---

## Important notes

These scripts are designed to run in the **system context**.

The settings are written to machine-wide policy registry locations under:

```text
HKLM:\SOFTWARE\Policies\Google\Chrome
HKLM:\SOFTWARE\Policies\Microsoft\Edge
```

Because the settings are written to `HKLM`, they apply to the device rather than only the currently signed-in user.

This means the policy applies to student, staff, and other user profiles that use Chrome or Edge on the managed Windows device.

This solution may affect the following workflows:

- Chrome Incognito and Edge InPrivate are disabled when there is no effective URL allowlist for that mode. A configured `IncognitoModeUrlAllowlist` in Chrome or `InPrivateModeUrlAllowlist` in Edge can still permit private browsing for matching URLs.
- Browser sessions may need to be restarted before the policy is visibly applied.
- This does not restrict private browsing in other browsers unless separate controls are applied.

Normal use of Chrome and Edge should continue as expected outside of private browsing mode.

Always test in a small pilot group before deploying broadly.

---

## Requirements

- Microsoft Intune.
- Windows 10 or later.
- Intune Remediations support.
- Target devices enrolled and managed by Intune.
- Appropriate user or device groups for assignment.
- Scripts configured to run in the system context.
- 64-bit PowerShell enabled.
- Administrator review before production deployment.

---

## Registry settings enforced

### Google Chrome

```text
Path: HKLM:\SOFTWARE\Policies\Google\Chrome
Name: IncognitoModeAvailability
Type: REG_DWORD
Value: 1
```

Expected result:

```text
Chrome Incognito mode is disabled.
```

### Microsoft Edge

```text
Path: HKLM:\SOFTWARE\Policies\Microsoft\Edge
Name: InPrivateModeAvailability
Type: REG_DWORD
Value: 1
```

Expected result:

```text
Edge InPrivate mode is disabled.
```

---

## Disclaimer

These scripts and instructions are provided as-is.

Test carefully before production deployment. Review and adapt the scripts to suit your own environment, device management policies, compliance requirements, and user requirements.

---

## License

This project is released under the MIT License.

The MIT License allows others to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the project, provided the original copyright and license notice are included.

For the full license terms, see the [`LICENSE`](../../LICENSE) file included in this repository.

---

# Deployment guide

The following guide covers the Intune deployment process.

This deployment uses:

```text
Detection script
Remediation script
```

The detection script checks whether the required browser policy registry values are already present.

If either setting is missing or incorrect, the remediation script applies the required change.

---

# Phase 1: Intune scripts and remediations

The first phase uses the following items:

```text
Detection script: Detect-DisablePrivateBrowsing.ps1
Remediation script: Remediate-DisablePrivateBrowsing.ps1
```

The detection process checks whether both required registry values exist and are configured correctly.

If the required state is missing or incorrect, the device is marked as non-compliant and the remediation script is triggered.

---

## 1. Prepare the files

Create and save the required files locally.

### Detection script

Save the detection script as:

```text
Detect-DisablePrivateBrowsing.ps1
```

The expected detection behaviour is:

| Result | Meaning |
|---|---|
| Exit 0 | Compliant |
| Exit 1 | Non-compliant, remediation required |

---

### Remediation script

Save the remediation script as:

```text
Remediate-DisablePrivateBrowsing.ps1
```

The remediation script applies the required configuration:

```text
Chrome Incognito mode disabled
Edge InPrivate mode disabled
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
Name: WIN - Devices - Disable Chrome Incognito and Edge InPrivate

Description: Detects and remediates Chrome Incognito and Edge InPrivate browser policy settings using machine-wide registry policy values.
```

Then select **Next**.

---

## 4. Settings

Upload the detection script:

```text
Detect-DisablePrivateBrowsing.ps1
```

Upload the remediation script:

```text
Remediate-DisablePrivateBrowsing.ps1
```

Configure the script settings as follows:

| Setting | Recommended value |
|---|---|
| Run this script using the logged-on credentials | No |
| Enforce script signature check | No, unless scripts are signed |
| Run script in 64-bit PowerShell | Yes |

These scripts should run as **System** because the settings are written to `HKLM` and apply machine-wide.

Then select **Next**.

---

## 5. Assignments

Assign the remediation package to the required device group.

Example:

```text
Included groups: All managed Windows student devices
```

Avoid assigning the solution to devices where Chrome Incognito or Edge InPrivate browsing is intentionally allowed.

Then select **Next**.

---

## 6. Schedule

Configure the remediation schedule.

Recommended schedule:

```text
Daily
```

If this remediation is being used to clean up missed or drifted devices, a more frequent temporary schedule may be useful during rollout.

Example:

```text
Every 2 hours
```

After the environment is stable, reduce the schedule back to daily or another suitable interval.

Then select **Next**.

---

## 7. Review + create

Review the configuration and select:

```text
Create
```

---

## Recommended remediation configuration

| Item | Recommended setting |
|---|---|
| Detection script | Detect-DisablePrivateBrowsing.ps1 |
| Remediation script | Remediate-DisablePrivateBrowsing.ps1 |
| Run as logged-on user | No |
| Run in 64-bit PowerShell | Yes |
| Assignment | Required Windows device group |
| Schedule | Daily, or more frequent during initial rollout |

---

## Expected behaviour

When the remediation runs, Intune first checks the current state.

If the device is already configured correctly, the result should be:

```text
Compliant
```

No remediation is required.

If one or both required registry values are missing or incorrect, the result should be:

```text
Non-compliant
```

The remediation then applies the required settings:

```text
Chrome IncognitoModeAvailability = 1
Edge InPrivateModeAvailability = 1
```

After remediation, the next detection should report the device as compliant.

---

## Validation

After deployment has run, confirm the expected result.

### Registry validation

Run the following commands in an elevated PowerShell session:

```powershell
Get-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Google\Chrome" -Name "IncognitoModeAvailability"

Get-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "InPrivateModeAvailability"
```

Expected result:

```text
IncognitoModeAvailability = 1
InPrivateModeAvailability = 1
```

---

### Browser policy validation

Open Chrome and browse to:

```text
chrome://policy
```

Confirm the following policy is present:

```text
IncognitoModeAvailability = 1
```

Open Microsoft Edge and browse to:

```text
edge://policy
```

Confirm the following policy is present:

```text
InPrivateModeAvailability = 1
```

Open each policy page in a representative managed user profile. Check the policy status and effective value. For a complete disable, confirm Chrome has no effective `IncognitoModeUrlAllowlist` and Edge has no effective `InPrivateModeUrlAllowlist`. Clear any active allowlist at its management source before deployment. The remediation package checks the two local machine availability values and leaves existing URL allowlists in place.

If the policy does not appear immediately, close and reopen the browser.

---

## Recommended testing

Before broad deployment, test against a small pilot group.

Recommended pilot checks:

- Confirm detection reports non-compliant when the registry values are missing.
- Confirm remediation creates the required registry paths and values.
- Confirm a second detection run reports compliant.
- Confirm Chrome Incognito mode is unavailable.
- Confirm Edge InPrivate mode is unavailable.
- Confirm the setting applies for student profiles and other standard users.
- Confirm the setting persists after restart.
- Confirm Intune reporting matches the expected result.
- Confirm normal browsing remains available.
- Test any known business-critical browser workflows.

---

## Remediation notes

- This remediation should run in the **system context**.
- The settings are stored under `HKLM`, not `HKCU`.
- The policy applies at the device level and is not limited to the currently signed-in user.
- This solution helps reduce configuration drift but should not be treated as the only browser control in the environment.
- This solution does not uninstall browsers or prevent normal browsing.
- This solution does not restrict private browsing in browsers other than Google Chrome and Microsoft Edge.
- This solution should be reviewed if Google, Microsoft, Windows, Intune, or organisational requirements change.

---

## What this will and will not do

This will:

- Disable Chrome Incognito mode using a machine-wide policy registry value.
- Disable Edge InPrivate mode using a machine-wide policy registry value.
- Set machine-wide availability policies. Verify effective policies in managed browser profiles when you require a complete disable.
- Help remediate devices missed by configuration profiles or affected by configuration drift.

This will not:

- Disable private browsing in other browsers.
- Prevent users from clearing normal browsing history.
- Replace web filtering, DNS filtering, endpoint protection, or student monitoring tools.
- Apply to unmanaged or non-Intune devices.
- Apply to non-Windows platforms.
- Remove existing browser profiles or browser data.

---

## Rollback

If rollback is required, remove the policy values or set the relevant policy values back to the desired state.

Rollback should only be used where private browsing is intentionally allowed and the associated risk or operational impact has been accepted.

Example rollback command:

```powershell
Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Google\Chrome" -Name "IncognitoModeAvailability" -ErrorAction SilentlyContinue

Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "InPrivateModeAvailability" -ErrorAction SilentlyContinue
```

Alternatively, set the values to `0` if your environment requires the policy to explicitly allow private browsing:

```powershell
New-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Google\Chrome" -Name "IncognitoModeAvailability" -PropertyType DWord -Value 0 -Force

New-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "InPrivateModeAvailability" -PropertyType DWord -Value 0 -Force
```

After rollback, restart Chrome and Edge or restart the device.

---

## Support notes

Use this section for internal support guidance.

Suggested details to maintain:

- Solution owner.
- Target device group.
- Pilot group.
- Deployment date.
- Known exclusions.
- Known user impact.
- Rollback process.
- Link to internal ticket or change record.
- Link to Intune remediation package.
