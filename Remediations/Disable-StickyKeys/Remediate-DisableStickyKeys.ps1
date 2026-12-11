<#
.SYNOPSIS
    Intune remediation: ensures Sticky Keys and its shortcut are disabled for all required profiles.

.DESCRIPTION
    Checks the sign-in hive, loaded local, AD and Entra ID profiles, registered offline
    profiles, and Default User. Both Flags and HotKeyActive must be REG_SZ.
    Errors or required hives that cannot be checked are failures.

.NOTES
    Run context : SYSTEM (Run this script using the logged-on credentials = No)
    PowerShell  : 64-bit Windows PowerShell 5.1
    Pair        : Detect-DisableStickyKeys.ps1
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

$PrivateHiveSource = @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
using Microsoft.Win32;
using Microsoft.Win32.SafeHandles;

namespace EndpointRemediation
{
    public static class PrivateProfileHive
    {
        private const uint ShareReadWrite = 3;
        private const uint OpenExisting = 3;
        private const int KeyReadWrite = 0x2001f;
        private const int ProcessAppKey = 1;

        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, ExactSpelling = true, SetLastError = true)]
        private static extern SafeFileHandle CreateFileW(string path, uint access, uint share,
            IntPtr security, uint disposition, uint flags, IntPtr template);

        [DllImport("advapi32.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
        private static extern int RegLoadAppKeyW(string path, out SafeRegistryHandle key,
            int access, int options, int reserved);

        public static RegistryKey Open(string path)
        {
            // Pin the existing file against deletion without requesting data access.
            // RegLoadAppKey would otherwise create an empty hive if the file disappeared.
            using (SafeFileHandle file = CreateFileW(path, 0, ShareReadWrite, IntPtr.Zero,
                OpenExisting, 0, IntPtr.Zero))
            {
                if (file.IsInvalid)
                    throw new Win32Exception(Marshal.GetLastWin32Error());

                SafeRegistryHandle key;
                int result = RegLoadAppKeyW(path, out key, KeyReadWrite, ProcessAppKey, 0);
                if (result != 0)
                {
                    if (key != null)
                        key.Dispose();
                    throw new Win32Exception(result);
                }

                try
                {
                    return RegistryKey.FromHandle(key);
                }
                catch
                {
                    key.Dispose();
                    throw;
                }
            }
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

function Set-StickyKeysSetting {
    param([Microsoft.Win32.RegistryKey]$Root)

    if (Test-StickyKeysSetting -Root $Root) { return }

    $key = $Root.CreateSubKey($Settings.SubKey)
    if ($null -eq $key) { throw 'Cannot open the Sticky Keys key for writing.' }
    try {
        foreach ($name in $Settings.Values.Keys) {
            $key.SetValue($name, $Settings.Values[$name], [Microsoft.Win32.RegistryValueKind]::String)
        }
        $key.Flush()
    }
    finally { $key.Dispose() }

    if (-not (Test-StickyKeysSetting -Root $Root)) { throw 'Sticky Keys verification failed.' }
}

function Set-ProfileStickyKeysSetting {
    param([hashtable]$Target)

    for ($attempt = 0; $attempt -lt 2; $attempt++) {
        try {
            if ($Target.Hive) {
                # Open the existing SID root before creating anything below it.
                $root = [Microsoft.Win32.Registry]::Users.OpenSubKey($Target.Hive, $true)
                if ($null -ne $root) {
                    try { Set-StickyKeysSetting -Root $root }
                    finally { $root.Dispose() }
                    return
                }
            }
            if (-not $Target.File) { throw 'Required hive or profile path is missing.' }

            $root = [EndpointRemediation.PrivateProfileHive]::Open($Target.File)
            try { Set-StickyKeysSetting -Root $root }
            finally { $root.Dispose() }

            if (-not (Test-OfflineStickyKeysSetting -File $Target.File)) {
                throw 'Offline hive verification failed.'
            }
            return
        }
        catch {
            if ($attempt -eq 1) { throw }
            Start-Sleep -Milliseconds 200
        }
    }
}

try {
    Add-Type -TypeDefinition $OfflineRegistrySource -WarningAction SilentlyContinue
    Add-Type -TypeDefinition $PrivateHiveSource -WarningAction SilentlyContinue
    $targets = @(Get-ProfileTarget)
    $failed = 0

    foreach ($target in $targets) {
        try { Set-ProfileStickyKeysSetting -Target $target }
        catch { $failed++ }
    }

    if ($failed) {
        Write-Output "Remediation failed: $failed of $($targets.Count) required hives could not be updated and verified."
        exit 1
    }

    Write-Output "Remediated: Sticky Keys disabled and verified in $($targets.Count) required hives."
    exit 0
}
catch {
    Write-Output 'Remediation error: could not initialize registry access or enumerate profiles.'
    exit 1
}
