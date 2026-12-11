<#
.SYNOPSIS
    Intune detection: checks that Sticky Keys and its shortcut are disabled for all required profiles.

.DESCRIPTION
    Checks the sign-in hive, loaded local, AD and Entra ID profiles, registered offline
    profiles, and Default User. Both Flags and HotKeyActive must be REG_SZ.
    Errors or required hives that cannot be checked are failures.

.NOTES
    Run context : SYSTEM (Run this script using the logged-on credentials = No)
    PowerShell  : 64-bit Windows PowerShell 5.1
    Pair        : Remediate-DisableStickyKeys.ps1
#>

$ErrorActionPreference = 'Stop'

$Settings = @{
    SubKey = 'Control Panel\Accessibility\StickyKeys'
    Values = [ordered]@{ Flags = '506'; HotKeyActive = '0' }
    SidRegex = '^(S-1-5-21|S-1-12-1)(-\d+){4}$'
}
$ProfileListKey = 'SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList'

$OfflineRegistrySource = @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Text;

namespace EndpointRemediation
{
    public static class OfflineStickyKeys
    {
        private const uint FileNotFound = 2;
        private const uint PathNotFound = 3;
        private const uint MoreData = 234;
        private const uint RegistryString = 1;

        [DllImport("offreg.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
        private static extern uint OROpenHive(string path, out IntPtr hive);

        [DllImport("offreg.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
        private static extern uint ORGetValue(IntPtr hive, string subKey, string name,
            out uint kind, [Out] byte[] data, ref uint size);

        [DllImport("offreg.dll", ExactSpelling = true)]
        private static extern uint ORCloseHive(IntPtr hive);

        public static bool Matches(string path, string subKey, string flags, string hotkey)
        {
            IntPtr hive;
            uint result = OROpenHive(path, out hive);
            if (result != 0)
                throw new Win32Exception((int)result);

            try
            {
                return HasString(hive, subKey, "Flags", flags) &&
                    HasString(hive, subKey, "HotKeyActive", hotkey);
            }
            finally
            {
                result = ORCloseHive(hive);
                if (result != 0)
                    throw new Win32Exception((int)result);
            }
        }

        private static bool HasString(IntPtr hive, string subKey, string name, string expected)
        {
            byte[] data = new byte[(expected.Length + 1) * 2];
            uint size = (uint)data.Length;
            uint kind;
            uint result = ORGetValue(hive, subKey, name, out kind, data, ref size);
            if (result == FileNotFound || result == PathNotFound || result == MoreData)
                return false;
            if (result != 0)
                throw new Win32Exception((int)result);

            return kind == RegistryString && size == data.Length &&
                Encoding.Unicode.GetString(data) == expected + "\0";
        }
    }
}
'@

function Get-ProfileHiveFile {
    param($Directory)

    if ([string]::IsNullOrWhiteSpace($Directory)) { return }
    $expanded = [Environment]::ExpandEnvironmentVariables($Directory)
    return [IO.Path]::Combine($expanded, 'NTUSER.DAT')
}

function Get-ProfileTarget {
    $targets = @{}
    $profiles = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($ProfileListKey)
    if ($null -eq $profiles) { throw 'ProfileList is missing.' }
    try {
        foreach ($sid in $profiles.GetSubKeyNames()) {
            if ($sid -notmatch $Settings.SidRegex) { continue }
            $entry = $profiles.OpenSubKey($sid)
            $profileFile = $null
            if ($null -ne $entry) {
                try { $profileFile = Get-ProfileHiveFile -Directory $entry.GetValue('ProfileImagePath') }
                finally { $entry.Dispose() }
            }
            $targets[$sid] = @{ Hive = $sid; File = $profileFile }
        }

        $defaultFile = Get-ProfileHiveFile -Directory $profiles.GetValue('Default')
    }
    finally { $profiles.Dispose() }

    foreach ($sid in [Microsoft.Win32.Registry]::Users.GetSubKeyNames()) {
        if ($sid -match $Settings.SidRegex -and -not $targets.ContainsKey($sid)) {
            $targets[$sid] = @{ Hive = $sid; File = $null }
        }
    }

    @{ Hive = '.DEFAULT'; File = $null }
    @{ Hive = $null; File = $defaultFile }
    $targets.Values
}

function Test-StickyKeysSetting {
    param([Microsoft.Win32.RegistryKey]$Root)

    $key = $Root.OpenSubKey($Settings.SubKey)
    if ($null -eq $key) { return $false }
    try {
        foreach ($name in $Settings.Values.Keys) {
            $value = $key.GetValue($name, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
            if ($value -isnot [string] -or $value -cne $Settings.Values[$name] -or
                $key.GetValueKind($name) -ne [Microsoft.Win32.RegistryValueKind]::String) {
                return $false
            }
        }
        return $true
    }
    finally { $key.Dispose() }
}

function Test-OfflineStickyKeysSetting {
    param([string]$File)

    return [EndpointRemediation.OfflineStickyKeys]::Matches(
        $File, $Settings.SubKey, $Settings.Values.Flags, $Settings.Values.HotKeyActive)
}

function Test-ProfileStickyKeysSetting {
    param([hashtable]$Target)

    for ($attempt = 0; $attempt -lt 2; $attempt++) {
        try {
            if ($Target.Hive) {
                $root = [Microsoft.Win32.Registry]::Users.OpenSubKey($Target.Hive)
                if ($null -ne $root) {
                    try { return (Test-StickyKeysSetting -Root $root) }
                    finally { $root.Dispose() }
                }
            }
            if ($Target.File) { return (Test-OfflineStickyKeysSetting -File $Target.File) }
            throw 'Required hive or profile path is missing.'
        }
        catch {
            if ($attempt -eq 1) { throw }
            Start-Sleep -Milliseconds 200
        }
    }
}

try {
    Add-Type -TypeDefinition $OfflineRegistrySource -WarningAction SilentlyContinue
    $targets = @(Get-ProfileTarget)
    $wrong = 0
    $unreadable = 0

    foreach ($target in $targets) {
        try {
            if (-not (Test-ProfileStickyKeysSetting -Target $target)) { $wrong++ }
        }
        catch { $unreadable++ }
    }

    if ($wrong -or $unreadable) {
        Write-Output "Non-compliant: Sticky Keys drift=$wrong, unreadable required hives=$unreadable."
        exit 1
    }

    Write-Output "Compliant: Sticky Keys disabled in $($targets.Count) required hives."
    exit 0
}
catch {
    Write-Output 'Detection error: could not initialize the registry reader or enumerate profiles.'
    exit 1
}
