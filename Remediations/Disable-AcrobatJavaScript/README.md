# Intune Guide: Disable Acrobat JavaScript

## Overview

This remediation provides Microsoft Intune detection and remediation scripts for disabling JavaScript in Adobe Acrobat and Adobe Acrobat Reader on managed Windows devices.

It is intended for environments where Acrobat JavaScript should be disabled as part of security hardening, compliance, or Microsoft security recommendations.

The solution uses a two-part Intune approach:

```text
Part 1: Detection script
Part 2: Remediation script
```

The **Detection script** checks whether Acrobat JavaScript has already been disabled through policy registry settings.

The **Remediation script** creates or updates the required policy registry setting to disable Acrobat JavaScript.

Together, these scripts provide both detection and correction:

```text
Detection = checks whether Acrobat JavaScript is disabled
Remediation = disables Acrobat JavaScript if required
```

---

## What this solution does

This solution is intended to:

- Detect whether Adobe Acrobat JavaScript is disabled.
- Detect whether Adobe Acrobat Reader JavaScript is disabled.
- Remediate missing or incorrect Acrobat JavaScript policy settings.
- Apply the setting using Adobe FeatureLockDown policy registry keys.
- Support deployment through Microsoft Intune Remediations.
- Help reduce the risk of JavaScript-based PDF attack techniques.
- Support security hardening and compliance requirements.

---

## Included files

```text
Detect-DisableAcrobatJavaScript.ps1
Remediate-DisableAcrobatJavaScript.ps1
README.md
```

---

## Intended use

This guide is written for Intune administrators managing Windows devices where Adobe Acrobat JavaScript should be disabled.

It can be adapted for education, enterprise, shared device, lab, kiosk, or managed user-device environments.

This remediation is best suited to environments where PDF JavaScript is not required for normal business workflows, or where the security risk of allowing embedded JavaScript in PDF files outweighs the need for interactive PDF scripting features.

---

## Important notes

These scripts are designed to run in the system context.

The setting is applied under the local machine policy registry area, so it should be deployed using system-level permissions.

This solution targets the DC (Continuous) product branches of Acrobat and Acrobat Reader. For unified 64-bit Acrobat, including Reader mode, validate the Acrobat branch. For installations using Adobe's explicit WOW policy locations, validate the applicable WOW branch. Classic track releases use a different version segment. It is not intended to configure Adobe Creative Cloud Desktop or other Adobe applications such as Photoshop, Illustrator, InDesign, Premiere Pro, After Effects, or Lightroom.

Disabling Acrobat JavaScript may affect some interactive PDF forms or scripted PDF workflows.

Examples of features that may be affected include:

- Dynamic PDF forms.
- Calculated PDF form fields.
- Scripted form validation.
- PDF submit or reset buttons.
- Legacy PDF workflows that rely on embedded JavaScript.
- PDFs that show, hide, or update fields using Acrobat JavaScript.

Normal PDF viewing, printing, commenting, signing, combining, and exporting should generally continue to function as expected.

Always test in a small pilot group before deploying broadly.

---

## Requirements

- Microsoft Intune.
- Windows 10 or later.
- Intune Remediations licensing/support.
- Target devices enrolled and managed by Intune.
- Adobe Acrobat DC and/or Adobe Acrobat Reader DC.
- Scripts deployed in the system context.
- 64-bit PowerShell enabled for the remediation package.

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

This deployment uses Microsoft Intune Remediations:

```text
Detection script
Remediation script
```

The detection script checks whether Acrobat JavaScript is already disabled.

If the setting is missing or incorrect, the device is marked as non-compliant and the remediation script runs.

---

# Scripts and remediations

The remediation package uses two scripts:

```text
Detection script: Detect-DisableAcrobatJavaScript.ps1
Remediation script: Remediate-DisableAcrobatJavaScript.ps1
```

The detection script checks whether the required registry settings exist and are correctly configured.

The remediation script creates or updates the required registry settings.

---

## 1. Prepare the scripts

Create and save the following PowerShell scripts locally.

### Detection script

Save the detection script as:

```text
Detect-DisableAcrobatJavaScript.ps1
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
Remediate-DisableAcrobatJavaScript.ps1
```

The remediation script should apply the required policy value to disable Acrobat JavaScript.

The expected policy value is:

```text
bDisableJavaScript = 1
```

---

## 2. Registry settings

The scripts require `bDisableJavaScript` as `REG_DWORD 1` at all four paths. This preconfigures the policy for either DC product and for installations that use Adobe's explicit WOW paths. Windows PowerShell runs in 64-bit mode and addresses each path explicitly.

```text
HKLM:\SOFTWARE\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown
HKLM:\SOFTWARE\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown
HKLM:\SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown
HKLM:\SOFTWARE\WOW6432Node\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown
```

See Adobe's [JavaScript preference reference](https://www.adobe.com/devnet-docs/acrobatetk/tools/PrefRef/Windows/JSPrefs.html) and [unified 64-bit installer guide](https://www.adobe.com/devnet-docs/acrobatetk/tools/VirtualizationGuide/singleinstaller.html).

---

## 3. Go to Scripts and remediations

In the Intune admin center, go to:

```text
Devices > Windows > Scripts and remediations
```

Then select:

```text
Create > Script package
```

---

## 4. Basics

Enter the following details:

```text
Name: WIN - Devices - Disable Acrobat JavaScript

Description: Detects and remediates managed Windows devices where Adobe Acrobat or Adobe Acrobat Reader JavaScript has not been disabled through policy. Applies the bDisableJavaScript FeatureLockDown registry setting.
```

Then select **Next**.

---

## 5. Settings

Upload the detection script:

```text
Detect-DisableAcrobatJavaScript.ps1
```

Upload the remediation script:

```text
Remediate-DisableAcrobatJavaScript.ps1
```

Configure the script settings as follows:

|Setting|Recommended value|
|---|---|
|Run this script using the logged-on credentials|No|
|Enforce script signature check|No|
|Run script in 64-bit PowerShell|Yes|

The scripts should run in the system context because the setting is written under the local machine policy registry area.

Running in 64-bit PowerShell is recommended because the registry path is under:

```text
HKLM:\SOFTWARE\Policies
```

Then select **Next**.

---

## 6. Assignments

Assign the remediation package to the required device group.

Example:

```text
Included groups: Windows managed devices
```

Avoid assigning the remediation to devices where Acrobat JavaScript is required for known business workflows, unless testing has confirmed there is no impact.

Then select **Next**.

---

## 7. Schedule

Configure the remediation schedule.

Recommended schedule:

```text
Daily
```

If the setting is being changed or removed frequently, use a more frequent schedule.

Example:

```text
Every 2 hours
```

Then select **Next**.

---

## 8. Review + create

Review the configuration and select:

```text
Create
```

---

## Recommended remediation configuration

|Item|Recommended setting|
|---|---|
|Detection script|Detect-DisableAcrobatJavaScript.ps1|
|Remediation script|Remediate-DisableAcrobatJavaScript.ps1|
|Run as logged-on user|No|
|Run in 64-bit PowerShell|Yes|
|Assignment|Required device group/s|
|Schedule|Daily, or more frequent if required|

---

## Expected remediation behaviour

When the remediation runs, Intune first runs the detection script.

If Acrobat JavaScript is already disabled, the detection script returns:

```text
Compliant
```

No remediation is required.

If the policy value is missing or incorrect, the detection script returns:

```text
Non-Compliant
```

The remediation script then runs and configures the policy value:

```text
bDisableJavaScript = 1
```

---

## Validation

Run the detection script in 64-bit Windows PowerShell and confirm exit `0`. It checks the value and type at all four registry paths. Then restart Acrobat or Reader and confirm the JavaScript preference is locked and a trusted pilot PDF with a harmless JavaScript action does not execute that action. Repeat this application-level check on each DC product and architecture in the deployment, including Reader mode if you use the unified installer.

---

## Recommended testing

Before broad deployment, test against a small pilot group.

Recommended pilot checks:

- Open standard PDF documents.
- Print PDF documents.
- Use Acrobat commenting tools.
- Digitally sign a PDF.
- Combine or export a PDF if those workflows are used.
- Open known business PDF forms.
- Test any PDF forms that include calculations, submit buttons, validation, or dynamic fields.
- Confirm Intune reports devices as remediated.

---

## Remediation notes

This remediation should be run in the system context, not the logged-on user context.

The policy is machine-based. The scripts use the native and explicit WOW policy locations listed under Registry settings.

This setting is designed to reduce the risk associated with embedded JavaScript inside PDF files.

It does not uninstall Acrobat, remove Creative Cloud, or disable JavaScript in other Adobe Creative Cloud applications.

---

## What this will and will not do

This will disable JavaScript execution in Adobe Acrobat and Adobe Acrobat Reader through policy.

It will help reduce the attack surface associated with JavaScript embedded in PDF files.

It will not remove Adobe Acrobat or Adobe Acrobat Reader.

It will not disable Adobe Creative Cloud Desktop.

It will not disable JavaScript in Photoshop, Illustrator, InDesign, Premiere Pro, After Effects, Lightroom, or other Adobe Creative Cloud applications.

It may affect PDF forms or business workflows that rely on Acrobat JavaScript.

---

## Rollback

Remove the remediation assignment before rollback. Restore the previous `bDisableJavaScript` value at each of the four paths, or remove the value where it did not exist before deployment. If JavaScript should be explicitly allowed, set the value to `REG_DWORD 0`. Leave other FeatureLockDown settings intact.

Rollback should only be used where Acrobat JavaScript is required and the associated risk has been accepted.

Example rollback value:

```text
bDisableJavaScript = 0
```
