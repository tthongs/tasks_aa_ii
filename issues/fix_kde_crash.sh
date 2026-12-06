#!/usr/bin/env bash
# ==============================================================================
# Fix KDE Plasma / KWin Wayland Crash (Plasma 6.8.3 syncTabletWithMouse SIGSEGV)
# and Secondary Display/PowerDevil/XKB Issues on CachyOS
#
# Usage: sudo ./fix_kde_crash.sh
# ==============================================================================

set -euo pipefail

if [ "$EUID" -ne 0 ]; then
    echo "[-] Error: Please run this script with sudo or as root."
    echo "    Usage: sudo $0"
    exit 1
fi

REAL_USER="${SUDO_USER:-}"
if [ -z "$REAL_USER" ] || [ "$REAL_USER" = "root" ]; then
    echo "[-] Error: Could not determine non-root target user (SUDO_USER is empty)."
    exit 1
fi
REAL_HOME="$(getent passwd "$REAL_USER" | cut -d: -f6)"
if [ -z "$REAL_HOME" ] || [ ! -d "$REAL_HOME" ]; then
    echo "[-] Error: Could not resolve home directory for $REAL_USER."
    exit 1
fi

echo "[*] Step 1/5: Upgrading KDE Plasma/KWin (6.8.3 -> 6.8.4+), Qt6, Mesa, NVIDIA, and Kernel..."
pacman -Syu

echo "[*] Step 2/5: Verifying DKMS module state (NVIDIA open kernel modules)..."
if command -v dkms >/dev/null 2>&1; then
    dkms autoinstall || true
    dkms status
fi

echo "[*] Step 3/5: Ensuring $REAL_USER is in the 'i2c' group for PowerDevil/ddcutil..."
if getent group i2c >/dev/null 2>&1; then
    if id -nG "$REAL_USER" | grep -qw "i2c"; then
        echo "  [✓] $REAL_USER is already in group 'i2c'."
    else
        usermod -aG i2c "$REAL_USER"
        echo "  [✓] Added $REAL_USER to group 'i2c' (takes effect on next login/reboot)."
    fi
fi

echo "[*] Step 4/5: Syncing /etc/default/locale with /etc/locale.conf (en_IN.UTF-8)..."
cat << 'LOCALE_EOF' > /etc/default/locale
LANG=en_IN.UTF-8
LC_ADDRESS=en_IN.UTF-8
LC_IDENTIFICATION=en_IN.UTF-8
LC_MEASUREMENT=en_IN.UTF-8
LC_MONETARY=en_IN.UTF-8
LC_NAME=en_IN.UTF-8
LC_NUMERIC=en_IN.UTF-8
LC_PAPER=en_IN.UTF-8
LC_TELEPHONE=en_IN.UTF-8
LC_TIME=en_IN.UTF-8
LOCALE_EOF
locale-gen

echo "[*] Step 5/5: Clearing stale KDE/Qt6 shader & Sycoca caches and old KWin crash files..."
rm -rf \
    "$REAL_HOME"/.cache/ksycoca6* \
    "$REAL_HOME"/.cache/qtshadercache* \
    "$REAL_HOME"/.cache/plasma_theme_*.kcache \
    "$REAL_HOME"/.cache/kwin/* \
    "$REAL_HOME"/.cache/plasmashell/* \
    "$REAL_HOME"/.cache/drkonqi/crashes/kwin_wayland.*.ini
rm -f /var/lib/systemd/coredump/core.kwin_wayland.*.zst

if command -v kbuildsycoca6 >/dev/null 2>&1; then
    sudo -u "$REAL_USER" kbuildsycoca6 --noincremental || true
fi

echo ""
echo "[+] Installed KWin / Plasma versions:"
pacman -Q kwin plasma-desktop plasma-workspace plasma-login-manager qt6-base nvidia-open-dkms mesa
echo ""
echo "[+] Done. Please REBOOT now so the new kernel, NVIDIA driver, KWin 6.8.4+, and 'i2c' group take effect:"
echo "    sudo reboot"
