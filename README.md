# Windows Endpoint Remediation Toolkit

A best-effort collection of Windows endpoint remediation, validation, and platform scripts designed for Microsoft Intune-managed environments.

This toolkit is intended to be adaptable across schools, corporate environments, and enterprise device fleets. The scripts are provided as practical examples and starting points, and may require review or modification to suit your own environment, policies, device configurations, and user requirements.

Contributions, fixes, improvements, and environment-specific adaptations are welcome.

---

## Remediations

Each folder holds a detection script, a remediation script, and a README with the full Intune deployment, validation, and rollback guide.

| Remediation | What it does | Run as | Writes to |
|---|---|---|---|
| [Disable Acrobat JavaScript](Remediations/Disable-AcrobatJavaScript) | Disables JavaScript in Adobe Acrobat and Acrobat Reader through FeatureLockDown policy. | System | `HKLM` |
| [Disable Chrome Incognito and Edge InPrivate](Remediations/Disable-PrivateBrowsing) | Backup enforcement for private browsing policies that a configuration profile missed. | System | `HKLM` |
| [Disable Sticky Keys](Remediations/Disable-StickyKeys) | Disables Sticky Keys at the sign-in screen, in every user profile, and for new users. | System | `HKU` (all profiles) |
| [Enforce en-AU with US keyboard](Remediations/Enforce-KeyboardLayout-enAU-US) | Removes UK keyboard layouts and resets users to English (Australia) with the US layout. | Logged-on user | `HKCU` |
| [Enforce Windows time zone](Remediations/Enforce-WindowsTimeZone) | Corrects devices that drift from the required time zone. Configurable for any region. | System | Time zone |

All remediations need **Run script in 64-bit PowerShell = Yes**.

See [ROADMAP.md](ROADMAP.md) for planned remediations and platform scripts.

---

## Script conventions

Every script in this repository follows the same rules, so they behave predictably in Intune:

- **Exit codes.** Detection exits `0` when the device is compliant and `1` when remediation is needed. Remediation exits `0` when it has applied and verified the change, and `1` when it failed.
- **One line of output.** Each script writes a single short line, which Intune shows in the **Pre-remediation detection output** and **Post-remediation detection output** columns.
- **Settings at the top.** Values you may need to change sit in a `$Settings` block at the top of the script. Keep the detection and remediation copies identical.
- **Fail closed.** Unexpected errors are caught and reported as non-compliant or failed, never as compliant.
- **Safe to re-run.** Remediations only set the required state, so running them again on every schedule is harmless.
- **Windows PowerShell 5.1.** Scripts use built-in cmdlets, .NET, and Windows APIs. Check each guide for Windows component requirements.
- **No environment-specific data.** Scripts and docs must not contain tenant IDs, hostnames, internal URLs, user names, or credentials.

To add a new remediation, copy [Templates/Remediation](Templates/Remediation) and see [CONTRIBUTING.md](CONTRIBUTING.md).

---

## Testing a script locally

Run detection from the script's documented account context in 64-bit Windows PowerShell and check the exit code:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Remediations\Disable-StickyKeys\Detect-DisableStickyKeys.ps1
$LASTEXITCODE
```

For **System** context scripts, run them as SYSTEM for a true test, for example with `psexec -s -i powershell.exe` from Sysinternals.

Always test remediation scripts on a pilot device before assigning them broadly.

---

## Disclaimer

These scripts and instructions are provided as-is, without warranty. Review and adapt them to suit your own environment, and test carefully before production deployment.

## License

Released under the [MIT License](LICENSE).
