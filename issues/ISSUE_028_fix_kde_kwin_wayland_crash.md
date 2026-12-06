# [BUG] KDE Plasma / KWin Wayland Crash (`syncTabletWithMouse` SIGSEGV) & Display/PowerDevil Errors

**Status**: In Progress (Fix script prepared; awaiting `sudo ./fix_kde_crash.sh` execution and reboot)
**Priority**: High
**Affected Directory**: `/usr/bin/kwin_wayland`, `/etc/default/locale`, `/dev/i2c-*`, `~/.cache/`

## Description
KDE Plasma (`6.8.3-1.1`) experienced a `kwin_wayland` crash (`SIGSEGV`) during session startup on boot `bc5adb329f594e6d9450413f4e009292` (Dec 06 `15:11:10 IST`), with DrKonqi re-processing the coredump on login in the subsequent boot `f4052a7889bd45c5aedb48fd0172be2b` (Dec 06 `19:49:55 IST`).

Additionally, the current session on `tty7` (session `5`) lost DRM master (`Atomic commit failed: EACCESS`, `drmModeListLessees() failed: Permission denied`, `Number of Screens: 0`) when VT switching to `tty4` (session `6`, currently active), and journal logs revealed secondary PowerDevil `/dev/i2c-*` permission stalls and XKB locale warnings.

## Root Cause Analysis
1. **Primary Crash (`kwin_wayland` 6.8.3 `SIGSEGV`):**
   `coredumpctl info 1276` confirmed `/usr/bin/kwin_wayland` (PID `1276`) crashed with signal `11 (SEGV)` during `InputRedirection::setupInputBackends()`:
   ```text
   #4  KWin::InputRedirection::syncTabletWithMouse() const (libkwin.so.6 + 0x2fdc64)
   #5  KWin::PointerInputRedirection::processMotion(...) (libkwin.so.6 + 0x3cb242)
   #7  KWin::InputDevice::pointerMotion(...) (libkwin.so.6 + 0x1e4c72)
   #8  KWin::LibInput::Connection::processEvents() (libkwin.so.6 + 0x6190df)
   #9  KWin::InputRedirection::addInputBackend(...) (libkwin.so.6 + 0x3014fe)
   #10 KWin::InputRedirection::setupInputBackends() (libkwin.so.6 + 0x301708)
   ```
   This is a known upstream **KDE Plasma 6.8.3** regression (KDE Bugs `#528824` / `#529060`) where early pointer motion events flushed by `libinput` during backend initialization hit an uninitialized tablet input state in `syncTabletWithMouse()`. Fixed upstream in **KWin / Plasma 6.8.4** (`kwin 6.8.4-1.1` pending via `checkupdates`, along with `plasma-desktop 6.8.4-1.1`, `plasma-workspace 6.8.4-1.1`, `qt6-base 6.12.1-1.1`, `mesa 3:26.3.1-5`, `nvidia-open-dkms 620.85.02-1`, and `linux-cachyos 7.3.7-2`).

2. **PowerDevil / `libddcutil` `/dev/i2c-12` & `/dev/i2c-13` `EACCES` Stalls:**
   `org_kde_powerdevil` (`ddcutil 3.0.2`) logged `Open failed for /dev/i2c-12, errno=EACCES(-13): Permission denied` and `WARNING: Current user tthhongs is NOT a member of group i2c`, spending ~3.1s retrying on display hotplug/VT events.

3. **Unqualified Locale in `/etc/default/locale`:**
   While `/etc/locale.conf` specifies `en_IN.UTF-8` (from `ISSUE_017`), `/etc/default/locale` still contained `LANG=en_IN` / `LC_*=en_IN` without `.UTF-8`, triggering `XKB: [XKB-679] No Compose file for locale "en_IN.ISO8859-1"` in `plasmalogin` and `kwin_wayland`.

## Proposed Solution / Action Items
- [x] Diagnosed `kwin_wayland` coredump (`PID 1276`), active VT/session state (`tty4` vs `tty7`), `qdbus6 org.kde.KWin /KWin supportInformation`, and pending repository updates (`checkupdates`).
- [x] Created automated fix script `/home/tthhongs/build_tthhongs/tasks_aa_ii/issues/fix_kde_crash.sh` (`bash -n` verified).
- [ ] Run `sudo ./fix_kde_crash.sh` (blocked in non-interactive agent shell because `sudo` requires password authentication) to:
  1. Upgrade Plasma/KWin (`6.8.3 -> 6.8.4`), Qt6 (`6.12.0 -> 6.12.1`), Mesa (`26.3.1-4 -> 26.3.1-5`), NVIDIA (`620.70.06 -> 620.85.02`), and Linux (`7.3.4 -> 7.3.7-2`).
  2. Verify `dkms autoinstall` / `dkms status`.
  3. Add `tthhongs` to the `i2c` group.
  4. Sync `/etc/default/locale` to `en_IN.UTF-8` and run `locale-gen`.
  5. Clear stale KDE/Qt6/DrKonqi caches and rebuild `kbuildsycoca6 --noincremental`.
- [ ] Reboot (`sudo reboot`) and verify `kwin_wayland --version`, `coredumpctl list`, and `journalctl -b -p err`.

## Verification (Diagnostic State Prior to User Execution)
- `bash -n ./fix_kde_crash.sh` passed (`Syntax OK`).
- `checkupdates` confirmed `kwin 6.8.3-1.1 -> 6.8.4-1.1` (among 370 pending updates) is available.
- `sudo -n true` confirmed interactive password entry is required before `pacman -Syu`, `usermod`, and `/etc/default/locale` modifications can run.
