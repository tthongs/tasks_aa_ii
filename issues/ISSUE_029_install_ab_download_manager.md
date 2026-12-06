# [TASK] Install AB Download Manager (IDM Alternative) on CachyOS / KDE Plasma

**Status**: In Progress (Installer script prepared; awaiting `sudo ./install_ab_download_manager.sh` execution)
**Priority**: Medium
**Affected Directory**: `/usr/bin/`, `/usr/share/applications/`

## Description
User requested a Windows Internet Download Manager (IDM)-style download manager on CachyOS Linux (KDE Plasma / Wayland). While `kget` (`26.08.3-1.1`) and `persepolis` (`5.2.0-3`) were already installed, the user selected **AB Download Manager** (`cachyos/ab-download-manager`, `1.11.4-1`) as a modern open-source (`Apache-2.0`) replacement offering multi-connection download acceleration, file categorization, download queues/scheduling, speed limiting, tray support, and browser extension integration.

## Technical Details & Environment Findings
1. **Repository Availability (`cachyos` repo)**:
   - `cachyos/ab-download-manager 1.11.4-1` is natively packaged in the official `cachyos` repository.
   - Dependencies: `libxrender`, `libxtst`, `harfbuzz`, `fontconfig`, `gtk3`.
   - Optional tray dependency: `libappindicator-gtk3` (already satisfied by `extra/libappindicator 12.10.1-2`, which provides `libappindicator-gtk3=12.10.1`).
2. **Existing System Context**:
   - Session: `XDG_SESSION_TYPE=wayland`, `XDG_CURRENT_DESKTOP=KDE`.
   - Browser detected: `google-chrome` (`158.0.8127.36-1` at `/usr/bin/google-chrome-stable`).
   - Already-installed download managers observed via `pacman -Qs`: `kget 26.08.3-1.1`, `persepolis 5.2.0-3`.
3. **Automated Installer**:
   - Authored `install_ab_download_manager.sh` to install `ab-download-manager` and `libappindicator` via `pacman -S --needed --noconfirm`, verify installed binary/desktop entries (`pacman -Ql`), and refresh desktop/KDE caches (`update-desktop-database` and `kbuildsycoca6 --noincremental`).

## Proposed Solution / Action Items
- [x] Audited installed download managers (`kget`, `persepolis`), browsers (`google-chrome`), and available CachyOS/AUR packages (`ab-download-manager`, `freedownloadmanager`, `xdm-app`).
- [x] Confirmed user selection of **AB Download Manager** (`cachyos/ab-download-manager 1.11.4-1`).
- [x] Created `install_ab_download_manager.sh` and verified syntax with `bash -n`.
- [ ] Run `sudo ./install_ab_download_manager.sh` (blocked in non-interactive agent shell because `sudo` requires password authentication).
- [ ] Install the **AB Download Manager Browser Integration** extension in Google Chrome and enable browser integration in AB Download Manager Settings.

## Verification (Pre-Execution)
- `pacman -Si ab-download-manager` confirmed `cachyos/ab-download-manager 1.11.4-1` is available (`76.50 MiB` download / `157.45 MiB` installed).
- `pacman -Qi libappindicator` confirmed `libappindicator 12.10.1-2` (providing `libappindicator-gtk3=12.10.1`) is already installed.
- `bash -n ./install_ab_download_manager.sh` passed (`SYNTAX_OK`).
- `sudo -n true` confirmed interactive password entry is required before `pacman -S` can execute.
