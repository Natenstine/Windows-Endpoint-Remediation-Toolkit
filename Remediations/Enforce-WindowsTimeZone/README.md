# Intune Guide: Enforce Windows Time Zone

## Overview

This remediation provides Microsoft Intune detection and remediation scripts to enforce a required Windows time zone on managed Windows devices.

The solution can be used for **any supported Windows time zone** by updating a small settings section at the top of each script.

By default, the scripts are configured for Western Australia time:

```text
W. Australia Standard Time
```

This can be changed to another Windows time zone ID, such as:

```text
AUS Eastern Standard Time
E. Australia Standard Time
Cen. Australia Standard Time
New Zealand Standard Time
GMT Standard Time
Eastern Standard Time
Pacific Standard Time
```

This solution is intended for environments where Microsoft Intune configuration profiles are already used to configure device time zone settings, but some devices may not reliably adopt or retain the required configuration.

The solution uses the following Intune approach:

```text
Part 1: Detection script
Part 2: Remediation script
Part 3: Validation and Intune reporting
```

The detection script checks whether the Windows device time zone matches the configured target time zone.

The remediation script corrects the time zone where required and attempts a Windows Time resync.

Together, these controls provide both visibility and correction:

```text
Detection = checks the current time zone
Remediation = corrects the time zone if required
Configuration = Intune reporting confirms compliance status
```

---

## What this solution does

This solution is intended to:

- Detect whether a Windows device is configured for the required time zone.
- Identify devices where the time zone is incorrect.
- Remediate devices by setting the configured Windows time zone ID.
- Attempt a Windows Time service resync after remediation.
- Support deployment through Microsoft Intune Scripts and Remediations.
- Improve consistency across managed Windows devices.
- Provide a backup enforcement method where Intune configuration profiles may miss some devices.
- Support a repeatable deployment, validation, and support process.

---

## Included files

```text
Detect-WindowsTimeZone.ps1
Remediate-WindowsTimeZone.ps1
README.md
```

---

## Intended use

This guide is written for Intune administrators managing Windows devices that must use a specific Windows time zone.

It is suitable for education, enterprise, shared-device, staff-device, student-device, kiosk, lab, and managed endpoint environments.

This solution is best suited to environments where:

- Devices are enrolled and managed by Microsoft Intune.
- Devices should consistently use a specific time zone.
- An existing Intune configuration profile may not be applying reliably to all devices.
- A backup remediation method is required to detect and correct configuration drift.
- Administrators require reporting through Intune remediations.
- The same script logic may need to be reused for different regions or organisations.

---

## Important notes

These scripts are designed to run in the **system context**.

The Windows time zone setting is device-wide and should not normally be applied in the logged-on user context.

This solution may affect the following workflows:

- Devices currently configured for another time zone.
- Devices used across multiple regions.
- Devices where users or local administrators have manually changed the time zone.
- Devices with Windows Time service issues or network time sync restrictions.

Normal use of the device should continue as expected, but always validate against your own environment and user requirements.

Always test in a small pilot group before deploying broadly.

---

## Requirements

- Microsoft Intune.
- Windows 10 or later.
- Intune Scripts and Remediations support.
- Target devices enrolled and managed by Intune.
- Appropriate user or device groups for assignment.
- 64-bit PowerShell enabled.
- Administrator review before production deployment.

---

## Customising the target time zone

To use this solution for another region, update the settings section at the top of both scripts.

Example default configuration:

```powershell
$Settings = @{
    ExpectedTimeZoneId  = 'W. Australia Standard Time'
    ExpectedName        = 'Perth / Western Australia'
    TimeServiceName     = 'W32Time'
    DisableAutoTimeZone = $false
}
```

Change `ExpectedTimeZoneId` to the required Windows time zone ID.

Example for Australian Eastern time:

```powershell
$Settings = @{
    ExpectedTimeZoneId = "AUS Eastern Standard Time"
    ExpectedName       = "Australian Eastern Time"
    TimeServiceName    = "W32Time"
    DisableAutoTimeZone = $false
}
```

Example for New Zealand time:

```powershell
$Settings = @{
    ExpectedTimeZoneId = "New Zealand Standard Time"
    ExpectedName       = "New Zealand Time"
    TimeServiceName    = "W32Time"
    DisableAutoTimeZone = $false
}
```

To list available Windows time zone IDs on a Windows device, run:

```powershell
Get-TimeZone -ListAvailable
```

To search for a specific region:

```powershell
Get-TimeZone -ListAvailable | Where-Object DisplayName -like "*Perth*"
```

### Optional: stop Windows changing the time zone automatically

If **Set time zone automatically** is turned on, Windows can move a device back to a different time zone after remediation, for example based on its network location.

Set `DisableAutoTimeZone = $true` in both scripts to require `Start = 4` as a `REG_DWORD` at `HKLM:\SYSTEM\CurrentControlSet\Services\tzautoupdate`. An absent service key fails this check. Record the previous Start value and type before deployment if you enable the option.

Leave it as `$false` (the default) if any targeted devices legitimately move between time zones.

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
Intune Scripts and Remediations reporting
```

The detection script checks whether the required time zone is already configured.

If the time zone is missing or incorrect, the remediation script applies the required change.

---

# Phase 1: Scripts and remediations

The first phase uses the following items:

```text
Detection script: Detect-WindowsTimeZone.ps1
Remediation script: Remediate-WindowsTimeZone.ps1
```

The detection process checks whether the Windows time zone ID matches the value configured in the script.

Default value:

```text
W. Australia Standard Time
```

If the required state is missing or incorrect, the device is marked as non-compliant and the remediation script is triggered.

---

## 1. Prepare the files

Create and save the required files locally.

### Detection script

Save the detection script as:

```text
Detect-WindowsTimeZone.ps1
```

The expected detection behaviour is:

|Result|Meaning|
|---|---|
|Exit 0|Compliant|
|Exit 1|Non-compliant, remediation required|

The detection script checks the current Windows time zone using:

```powershell
Get-TimeZone
```

---

### Remediation script

Save the remediation script as:

```text
Remediate-WindowsTimeZone.ps1
```

The remediation script applies the configured time zone using:

```powershell
Set-TimeZone -Id "<Windows time zone ID>"
```

The remediation script also attempts to resync Windows Time using:

```powershell
w32tm.exe /resync
```

The resync step is treated as best-effort. The primary compliance check is whether the device time zone is correctly set after remediation.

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
Name: WIN - Devices - Enforce Windows Time Zone

Description: Detects and remediates Windows devices where the time zone does not match the configured target time zone.
```

Then select **Next**.

---

## 4. Settings

Upload the detection script:

```text
Detect-WindowsTimeZone.ps1
```

Upload the remediation script:

```text
Remediate-WindowsTimeZone.ps1
```

Configure the script settings as follows:

|Setting|Recommended value|
|---|---|
|Run this script using the logged-on credentials|No|
|Enforce script signature check|No, unless scripts are signed|
|Run script in 64-bit PowerShell|Yes|

Use the system context because the Windows time zone is a device-level setting.

Then select **Next**.

---

## 5. Assignments

Assign the remediation package to the required device group.

Example:

```text
Included groups: Windows - Managed Devices
```

Avoid assigning the solution to devices where the configured time zone is not required.

Then select **Next**.

---

## 6. Schedule

Configure the remediation schedule.

Recommended schedule:

```text
Daily
```

If the issue occurs frequently or configuration drift is common, use a more frequent schedule during initial rollout.

Example:

```text
Every 2 hours
```

Once the environment has stabilised, consider reducing the schedule to daily.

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
|Detection script|Detect-WindowsTimeZone.ps1|
|Remediation script|Remediate-WindowsTimeZone.ps1|
|Run as logged-on user|No|
|Run in 64-bit PowerShell|Yes|
|Enforce script signature check|No, unless scripts are signed|
|Assignment|Required Windows device group|
|Schedule|Daily, or more frequent during initial rollout|

---

## Expected behaviour

When the remediation package runs, Intune first checks the current device time zone.

If the device is already configured correctly, the result should be:

```text
Compliant
```

No remediation is required.

If the device time zone is missing or incorrect, the result should be:

```text
Non-Compliant
```

The remediation script then applies the required time zone.

After remediation, a follow-up detection should report the device as compliant.

---

## Validation

After deployment has run, confirm the expected result on a test device.

Run the following command:

```powershell
Get-TimeZone
```

Confirm that the `Id` value matches the configured target time zone. If `DisableAutoTimeZone` is enabled, also check that the `tzautoupdate` service key has `Start` of type `REG_DWORD` and value `4`.

Example expected result for Western Australia:

```text
Id                         : W. Australia Standard Time
DisplayName                : (UTC+08:00) Perth
StandardName               : W. Australia Standard Time
DaylightName               : W. Australia Daylight Time
BaseUtcOffset              : 08:00:00
SupportsDaylightSavingTime : False
```

You can also validate only the time zone ID:

```powershell
(Get-TimeZone).Id
```

Example expected output:

```text
W. Australia Standard Time
```

Optional Windows Time validation:

```powershell
w32tm /query /status
```

Additional validation steps:

- Confirm the device appears as compliant in Intune.
- Confirm remediation runs successfully on a device with the wrong time zone.
- Confirm a second detection run reports compliant.
- Confirm the setting persists after restart.
- Confirm expected user workflows still operate correctly.
- Confirm devices that require a different time zone are excluded if required.

---

## Recommended testing

Before broad deployment, test against a small pilot group.

Recommended pilot checks:

- Confirm the target time zone ID is correct.
- Manually set a test device to another time zone.
- Run the detection script and confirm it exits as non-compliant.
- Run the remediation script and confirm it sets the correct time zone.
- Run the detection script again and confirm it exits as compliant.
- Confirm Intune reporting matches the expected result.
- Restart the device and confirm the time zone remains correct.
- Confirm there are no unexpected user-experience issues.
- Confirm any existing configuration profile and remediation do not conflict.

---

## Remediation notes

This remediation should run in the **system context**.

The Windows time zone is a device-level configuration.

The default Windows time zone ID used by this repository is:

```text
W. Australia Standard Time
```

The remediation uses:

```powershell
Set-TimeZone -Id $Settings.ExpectedTimeZoneId
```

The Windows Time resync step is included to help correct time synchronisation after the time zone has been changed.

The resync step should not be treated as the primary compliance condition. A device may successfully set the correct time zone while the resync step fails due to temporary network, service, or domain time-source issues.

This solution helps reduce configuration drift but may not prevent every possible manual change.

This solution should be reviewed if Microsoft changes Windows time zone IDs, Intune remediation behaviour, or organisational time zone requirements.

---

## What this will and will not do

This will:

- Detect whether a Windows device is using the configured target time zone.
- Remediate devices by setting the configured Windows time zone ID.
- Attempt to resync Windows Time after remediation.
- Provide Intune reporting for compliant and non-compliant devices.
- Help catch devices missed by existing Intune configuration profiles.
- Allow reuse for different regions by changing the script settings.

This will not:

- Automatically determine the correct time zone based on device location.
- Prevent users or administrators from manually changing the time zone after remediation has run.
- Replace a properly configured Intune configuration profile.
- Guarantee Windows Time resync succeeds in all network conditions.
- Fix domain, NTP, firewall, proxy, or Windows Time source issues.
- Apply different time zones to different devices unless separate assignments or script versions are used.

---

## Rollback

If rollback is required, remove the remediation package assignment from Intune.

If devices need to be returned to another time zone, deploy an alternative remediation or configuration profile with the required time zone ID. If this deployment disabled automatic time zone, restore the previous `tzautoupdate\Start` value and type. Windows uses `REG_DWORD 3` for the enabled automatic time-zone setting.

Example rollback action:

```text
Remove the Intune remediation assignment or replace the target time zone with the required organisational value.
```

Example rollback command:

```powershell
Set-TimeZone -Id "AUS Eastern Standard Time"
```

Only use the rollback command if that time zone is appropriate for the target devices.

---

# Phase 2: Optional supporting configuration profile

This remediation can be used as a backup enforcement method alongside an existing Intune configuration profile.

If using a supporting Intune configuration profile, deploy it to the same relevant target group unless there is a specific reason to separate assignments.

Recommended pairing:

|Item|Recommended setting|
|---|---|
|Detection script|System context|
|Remediation script|System context|
|Supporting policy|Existing time zone configuration profile|
|Assignment|Required Windows device group|
|Schedule|Daily, or more frequent during initial rollout|

---

## Support notes

Suggested internal support details:

- Owner: ICT
- Target devices: Managed Windows devices requiring a specific time zone
- Default time zone ID: `W. Australia Standard Time`
- Intune location: `Devices > Windows > Scripts and remediations`
- User impact: Minimal
- Restart required: No
- Known exceptions: Devices intentionally configured for another time zone
- Rollback: Remove assignment or deploy an alternative time zone setting
