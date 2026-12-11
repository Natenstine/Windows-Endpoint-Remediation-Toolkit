# Roadmap

Planned additions to the toolkit. Contributions toward any of these are welcome.

## Remediations

### Windows health

| Script | Purpose | Status |
|---|---|---|
| Intune Management Extension health | Ensures IME exists, is running, and can process scripts and apps. | Planned |
| Pending reboot detection | Reports devices needing a reboot after updates, installs, or servicing. | Planned |
| Low disk space cleanup | Cleans safe temp and cache locations when free space drops below a threshold. | Planned |
| Windows Time / NTP health | Checks the time sync service, source, and recent sync status. | Planned |
| Time zone correction | Corrects devices that fail to keep the required time zone. | [Done](Remediations/Enforce-WindowsTimeZone) |
| Windows activation status | Reports devices with activation problems. | Planned |
| Battery health reporting | Reports battery degradation for fleet maintenance. | Planned |

### Security and compliance

| Script | Purpose | Status |
|---|---|---|
| Local Administrators audit/removal | Detects unexpected local admin membership and optionally removes it. | Planned |
| Defender status validation | Reports if Defender is disabled or unhealthy. Does not replace Endpoint Security policy. | Planned |
| Firewall status validation | Reports firewall drift. Does not replace Endpoint Security firewall policy. | Planned |
| BitLocker status validation | Reports encryption and protection state. Does not replace disk encryption policy. | Planned |
| Certificate presence/expiry validation | Confirms required certificates exist and are current. | Planned |
| Blocked app detection | Finds unwanted apps such as proxy tools, VPN tools, portable browsers, or game launchers. | Planned |
| Disable Acrobat JavaScript | Disables JavaScript in Acrobat and Acrobat Reader through policy. | [Done](Remediations/Disable-AcrobatJavaScript) |

### App and service health

| Script | Purpose | Status |
|---|---|---|
| Company Portal presence | Detects and repairs a missing Company Portal where app deployment missed. | Planned |
| Required app presence | Confirms core apps are installed. | Planned |
| Teams health | Detects broken or missing Teams installs, or old installer remnants. | Planned |
| Office licensing/sign-in health | Reports Office activation or sign-in problems. | Planned |
| VPN client health | Checks VPN client service and config health beyond the VPN profile itself. | Planned |
| Web filtering agent health | Confirms the filtering client is installed, running, and configured. | Planned |
| Remote support tool health | Ensures the remote support agent is installed and running. | Planned |
| Print client health | Repairs print client, service, or queue issues where policy deployment is not enough. | Planned |
| Disable Sticky Keys | Prevents accessibility shortcut prompts and closes a sign-in screen bypass. | [Done](Remediations/Disable-StickyKeys) |

### Education and shared devices

| Script | Purpose | Status |
|---|---|---|
| Keyboard layout enforcement | Removes unwanted UK and extra keyboard layouts and keeps the approved layout. | [Done](Remediations/Enforce-KeyboardLayout-enAU-US) |
| Private browsing backup enforcement | Disables Chrome Incognito and Edge InPrivate where policy missed. | [Done](Remediations/Disable-PrivateBrowsing) |
| Stale profile cleanup | Removes old profiles from shared or reassigned devices. | Planned |
| Downloads/Desktop storage cleanup | Cleans or reports excessive local storage use. | Planned |
| Exam readiness check | Confirms the required testing app, version, lockdown state, and no conflicting apps. | Planned |
| OneDrive known folder/sync health | Checks that file sync is actually working after policy applies. | Planned |

## Platform scripts

Platform scripts are only used where they are setup helpers, one-time migration tasks, or deployment support. Anything better handled by policy or a recurring remediation belongs there instead.

| Script | Purpose | Status |
|---|---|---|
| One-time app cleanup/migration | Removes legacy app versions before Intune installs the supported version. | Planned |
| Legacy profile/data migration helper | Moves known files and folders from old paths to supported locations. | Planned |
| Registry cleanup after old GPO/config | Removes deprecated registry keys left behind by old management methods. | Planned |
| Exam preparation setup | One-time setup before exam windows, while a remediation handles readiness checks. | Planned |
| Print client bootstrap | Installs or prepares a print client where native Intune or Universal Print is not enough. | Planned |
| Support information bootstrap | Adds local support folders, a logs path, or standard troubleshooting files. | Planned |
| Scheduled task for local maintenance | Creates a scheduled task where a remediation schedule is not suitable. | Planned |
