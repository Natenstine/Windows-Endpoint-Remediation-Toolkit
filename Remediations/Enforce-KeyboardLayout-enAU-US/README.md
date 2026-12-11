# Intune Guide: Enforce English Australia with US Keyboard Layout

## Overview

This remediation provides Microsoft Intune detection and remediation scripts for enforcing the English Australia language profile with the US keyboard layout on managed Windows devices.

It is intended for environments where users may accidentally or intentionally change their keyboard layout, commonly to an English UK keyboard layout. This can result in mismatched key mappings for symbols such as `@`, `"`, `#`, and other commonly used keys.

The solution uses a two-part Intune approach:

```text
Part 1: Scripts and remediations
Part 2: Configuration profile
```

The **Scripts and remediations** phase detects and corrects affected user profiles.

The **Configuration profile** phase helps reduce access to the Windows Settings areas commonly used to change language, region, keyboard, and typing settings.

Together, these controls provide both correction and prevention:

```text
Remediation = corrects the language and keyboard layout
Configuration profile = helps prevent the user changing it back
```

---

## What this solution does

This solution is intended to:

- Require English Australia to be the sole preferred language and the US layout to be its sole input method.
- Detect legacy United Kingdom and United Kingdom Extended entries in Preload and Substitutes.
- Remediate the logged-on user profile back to English Australia.
- Set the default input method to English Australia with the US keyboard layout.
- Remove stale keyboard preload entries from the user profile.
- Remove stale keyboard substitute entries that may point back to United Kingdom keyboard layouts.
- Disable legacy language and keyboard layout switching hotkeys, such as Alt + Shift and Ctrl + Shift.
- Support deployment through Microsoft Intune Remediations.
- Pair with an Intune configuration profile to help prevent users from changing the setting back through the normal Windows Settings interface.

---

## Included files

```text
Detect-KeyboardLayout-enAU-US.ps1
Remediate-KeyboardLayout-enAU-US.ps1
README.md
```

---

## Intended use

This guide is written for Intune administrators managing Windows devices where the English Australia language profile is required, but the US keyboard layout should be enforced.

It can be adapted for education, enterprise, shared device, kiosk, lab, or managed user-device environments.

---

## Important notes

These scripts are designed to run in the logged-on user context.

Keyboard layout and language preferences are user-profile settings. Running the remediation as SYSTEM may apply changes to the SYSTEM profile instead of the active logged-on user profile.

This solution helps enforce the required language and keyboard layout, but it does not make the setting impossible to change through every possible method. For best results, use the remediation scripts together with an Intune configuration profile that restricts access to the relevant language, region, keyboard, and typing settings.

The remediation also disables legacy language and keyboard layout switching hotkeys. This helps prevent accidental switching through Alt + Shift or Ctrl + Shift, but it does not disable Windows hotkeys globally and does not remove Win + Space.

If the preferred language list differs from the required state, remediation replaces it with en-AU and the US keyboard only. Other preferred languages and input methods are removed. Remediation preserves spelling and handwriting settings from an existing en-AU entry. Changing the preferred language list can change the display-language fallback after sign-out. If only the input override, legacy UK entries, or hotkeys have drifted, the preferred language list is left alone.

Always test in a small pilot group before deploying broadly.

---

## Requirements

- Microsoft Intune
- Windows 10 or later
- Intune Remediations licensing/support
- Target devices enrolled and managed by Intune
- Scripts deployed in the logged-on user context
- 64-bit PowerShell enabled for the remediation package

---

## Disclaimer

These scripts and instructions are provided as-is.

Test carefully before production deployment. Review and adapt the scripts to suit your own environment, device management policies, and user requirements.

---

## License

This project is released under the MIT License.

The MIT License allows others to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the project, provided the original copyright and license notice are included.

For the full license terms, see the [`LICENSE`](../../LICENSE) file included in this repository.

---

# Deployment guide

The following guide covers the Intune deployment process.

This deployment is split into two phases:

```text
Phase 1: Scripts and remediations
Phase 2: Configuration profile
```

The first phase detects and remediates the language and keyboard layout. The second phase helps reduce the chance of users changing the setting again through the normal Windows Settings interface.

---

# Phase 1: Scripts and remediations

The remediation phase uses two scripts:

```text
Detection script: Detect-KeyboardLayout-enAU-US.ps1
Remediation script: Remediate-KeyboardLayout-enAU-US.ps1
```

The detection script checks whether the user profile is using the required English Australia language profile with the US keyboard layout. If a United Kingdom keyboard layout is detected, the English Australia language profile is missing, the US keyboard layout is missing, the default input method override is incorrect, or stale UK keyboard entries or legacy switching hotkeys remain, the device is marked as non-compliant and the remediation script runs.

---

## 1. Prepare the scripts

Create and save the following PowerShell scripts locally.

### Detection script

Save the detection script as:

```text
Detect-KeyboardLayout-enAU-US.ps1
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
Remediate-KeyboardLayout-enAU-US.ps1
```

The remediation script should set the user language list to:

```text
en-AU
```

It should also enforce the default input method as:

```text
0c09:00000409
```

This ensures the user profile is set back to English Australia with the US keyboard layout.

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
Name: WIN - Users - Enforce en-AU with US Keyboard Layout

Description: Detects and remediates managed Windows devices where the keyboard layout has changed from the required English Australia with US keyboard layout configuration. Enforces en-AU and the US keyboard layout for the logged-on user.
```

Then select **Next**.

---

## 4. Settings

Upload the detection script:

```text
Detect-KeyboardLayout-enAU-US.ps1
```

Upload the remediation script:

```text
Remediate-KeyboardLayout-enAU-US.ps1
```

Configure the script settings as follows:

|Setting|Recommended value|
|---|---|
|Run this script using the logged-on credentials|Yes|
|Enforce script signature check|No|
|Run script in 64-bit PowerShell|Yes|

The scripts need to run in the logged-on user context because keyboard layout and language settings are stored against the user profile.

Then select **Next**.

---

## 5. Assignments

Assign the remediation package to the required user group, device group, or user/device group combination.

Example:

```text
Included groups: Windows user devices
```

Avoid assigning the remediation to users or devices that do not require the same keyboard enforcement.

Then select **Next**.

---

## 6. Schedule

Configure the remediation schedule.

Recommended schedule:

```text
Daily
```

If the issue is occurring frequently, use a more frequent schedule.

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
|Detection script|Detect-KeyboardLayout-enAU-US.ps1|
|Remediation script|Remediate-KeyboardLayout-enAU-US.ps1|
|Run as logged-on user|Yes|
|Run in 64-bit PowerShell|Yes|
|Assignment|Required user group/s or user device/s|
|Schedule|Daily, or more frequent if required|

---

## Expected remediation behaviour

When the remediation runs, Intune first runs the detection script.

If the user profile is already configured correctly, the detection script returns:

```text
Compliant
```

No remediation is required.

If the preferred list contains anything other than one en-AU entry with one US TIP, the override differs, or UK legacy registry entries or enabled legacy hotkeys remain, the detection script returns:

```text
Non-Compliant
```

The remediation script then runs and resets the user profile to:

```text
Language: en-AU
Keyboard layout: 0c09:00000409
Default input method: English Australia with US keyboard
```

Remediation also removes legacy UK and UK Extended Preload entries, including references to UK entries in Substitutes, then removes the unused UK mappings. It sets the three legacy switching hotkey values to `REG_SZ 3` when `DisableHotkeys` is enabled. Exit `0` requires all the same checks as detection.

---

## Remediation notes

This remediation should be run in the user context, not the system context.

Running in the system context may apply the change to the SYSTEM profile instead of the logged-on user profile.

This remediation should be used alongside the Intune Settings Catalog policy in Phase 2. The configuration profile helps prevent users from accessing the normal Windows Settings pages used to change language, region, keyboard, and typing settings.

---

# Phase 2: Intune configuration profile

The configuration profile helps reduce access to the Windows Settings areas used to change language, region, keyboard, and typing settings.

This does not replace the remediation script. It should be deployed alongside the remediation package.

---

## 1. Go to Intune configuration profiles

In the Intune admin center, go to:

```text
Devices > Windows > Configuration > Create > New policy
```

Use the following profile options:

```text
Platform: Windows 10 and later
Profile type: Settings catalog
```

Then select **Create**.

---

## 2. Basics

Use the following details:

```text
Name: WIN - Users - Hide Language and Keyboard Settings

Description: Hides Windows Settings pages and options that allow users to change language, region, keyboard, and typing configuration. Used with Intune keyboard remediation enforcing en-AU / US keyboard.
```

---

## 3. Configuration settings

Select **Add settings** and search for **Settings Page Visibility**. Configure the user-scope version under **Administrative Templates > Control Panel**. Enter the following visibility list:

```text
hide:regionlanguage;regionformatting;typing;keyboard;keyboard-advanced
```

This affects access to the listed Settings pages, including other controls hosted on them. On each supported Windows build, test the Settings app and direct `ms-settings:` links as an assigned user. See Microsoft's [Settings Page Visibility policy](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-settings#pagevisibilitylist) and [Settings URI reference](https://learn.microsoft.com/en-us/windows/apps/develop/launch/launch-settings).

---

## 4. Assignments

Assign the policy to your desired user group, device group, or user/device group combination.

---

## 5. Validate on a pilot group

Confirm the assigned user cannot open the listed pages. Verify the user's preferred languages, keyboard, and sign-in experience before expanding the assignment.

---

## 6. Review + create

Select:

```text
Create
```

---

## Important deployment pairing

Keep the remediation script configured as:

```text
Run this script using the logged-on credentials: Yes
Run script in 64-bit PowerShell: Yes
```

Then co-launch this Settings Catalog policy to the same required user group/s or user device/s.

Recommended configuration:

|Item|Recommended setting|
|---|---|
|Detection script|User context|
|Remediation script|User context|
|Settings visibility policy|Device/user configuration profile|
|Assignment|Required user group/s or user device/s|
|Schedule|Daily, or more frequent if this is a common issue|

---

## What this will and will not do

This will help prevent users from using the normal Windows Settings interface to change language, region, keyboard, and typing settings.

It will not make the setting impossible to change through every possible method, but for managed Windows devices it provides a practical control when paired with recurring Intune detection and remediation.


---

## Rollback

Before deployment, record the user's preferred language list and default input override using `Get-WinUserLanguageList` and `Get-WinDefaultInputMethodOverride`. Record any values the deployment will change under `HKCU\Keyboard Layout\Preload`, `Substitutes`, and `Toggle`, including which were absent.

Remove the remediation assignment. In the user's session, restore the previous preferred language list with `Set-WinUserLanguageList` and the prior input override with `Set-WinDefaultInputMethodOverride`. If there was no override, run that cmdlet without `-InputTip` to clear it. Restore the individual legacy registry values saved before deployment and remove any of the three hotkey values that the deployment added. Remove the Settings Page Visibility assignment if users need those pages again. Sign out and back in, then validate the restored input settings.
