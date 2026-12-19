# [TASK] Remove Neat Download Manager (NDM) & Extensions on Windows 11

**Status**: In Progress (App & leftovers removed; Chrome extension lock requires clicking Remove in Chrome UI)
**Priority**: Medium
**Affected Directory**: `%APPDATA%\NeatDM`, `HKCU:\Software\NeatDM`, Chrome `Default` Profile

## Description
User requested removing **Neat Download Manager (NDM)** and all of its browser extensions on Windows 11 (superseding `ISSUE_030`).

## Audit & Removal Summary
1. **Desktop Application**:
   - Already uninstalled prior to cleanup: `C:\Program Files (x86)\Neat Download Manager\`, Start Menu shortcut, and `HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall` entry are all absent.
2. **Removed Leftovers**:
   - Startup entry: `HKCU:\Software\Microsoft\Windows\CurrentVersion\Run\NeatDM` (`NeatDM.exe -autostart`)
   - Registry key: `HKCU:\Software\NeatDM` (`AppAutoStart`, `ChromePanel`, `FoxPanel`, `EdgePanel`, `LastDownloadID`)
   - AppData folder: `C:\Users\tthhongs\AppData\Roaming\NeatDM` (`NeatDB.db`, download logs, segment files)
   - Chrome extension folder: `C:\Users\tthhongs\AppData\Local\Google\Chrome\User Data\Default\Extensions\cpcifbdmkopohnnofedkjghjiclmhdah`
3. **Remaining Locked Item (Chrome Running)**:
   - `C:\Users\tthhongs\AppData\Local\Google\Chrome\User Data\Default\Local Extension Settings\cpcifbdmkopohnnofedkjghjiclmhdah` (`000003.log` locked by running Chrome process).
   - Chrome `Default\Preferences` and `Default\Secure Preferences` still reference `cpcifbdmkopohnnofedkjghjiclmhdah` (not force-edited while Chrome is running / HMAC-protected).
4. **Other Browsers & Profiles Audited (Clean)**:
   - Chrome `Profile 1`, `Profile 7`, Edge, Brave, Opera, Vivaldi, and Firefox contain no Neat Download Manager extensions or native messaging hosts.
   - `HKCU:\Software\Google\Chrome\Extensions\efaidnbmnnnibpcajpcglclefindmkaj` is Adobe Acrobat (left untouched).

## Action Items
- [x] Verify Neat Download Manager desktop application is uninstalled.
- [x] Remove `HKCU\...\Run\NeatDM`, `HKCU:\Software\NeatDM`, and `%APPDATA%\NeatDM`.
- [x] Remove Chrome extension directory `cpcifbdmkopohnnofedkjghjiclmhdah`.
- [ ] User action: Open `chrome://extensions/?id=cpcifbdmkopohnnofedkjghjiclmhdah` in Chrome and click **Remove** to clear `Secure Preferences`, release the `Local Extension Settings` file lock, and prevent Chrome Sync from reinstalling it.
