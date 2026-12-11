# Contributing

Fixes, improvements, and new remediations are welcome.

## Adding a remediation

1. Copy `Templates/Remediation` to `Remediations/<Verb-Name>`, for example `Remediations/Disable-Something`.
2. Rename the scripts to `Detect-<Name>.ps1` and `Remediate-<Name>.ps1`.
3. Fill in the comment-based help, including the run context and a rollback note.
4. Follow the [script conventions](README.md#script-conventions).
5. Add a `README.md` covering what it does, the Intune settings, validation, testing, and rollback. The existing remediations are good examples.
6. Add a row to the table in the main [README](README.md) and update [ROADMAP.md](ROADMAP.md).

## Before opening a pull request

- Test detection and remediation on a real device in the run context the script is meant for.
- Check that a second detection run after remediation reports compliant.
- Make sure the PSScriptAnalyzer check passes. It runs automatically on every pull request, or locally with:

  ```powershell
  Install-Module PSScriptAnalyzer -Scope CurrentUser
  Invoke-ScriptAnalyzer -Path . -Recurse -Settings .\PSScriptAnalyzerSettings.psd1
  ```

- Remove anything specific to your environment: tenant IDs, hostnames, internal URLs, group names, user names, and credentials.
- Keep scripts ASCII-only to avoid encoding problems when they are uploaded to Intune.

## Reporting a problem

Open an issue with the script name, Windows version and build, run context, and the script output shown in Intune. Remove any identifying device or user details first.
