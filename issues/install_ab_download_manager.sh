#!/usr/bin/env bash
# ==============================================================================
# install_ab_download_manager.sh
# Installs and verifies AB Download Manager (IDM-style multi-connection download
# manager) on CachyOS / KDE Plasma (Wayland).
#
# Usage: sudo ./install_ab_download_manager.sh
# ==============================================================================

set -euo pipefail

if [ "$EUID" -ne 0 ]; then
    echo "[-] Error: Please run this script with sudo or as root."
    echo "    Usage: sudo $0"
    exit 1
fi

REAL_USER="${SUDO_USER:-}"
PACKAGES=(
    "ab-download-manager"
    "libappindicator"
)

echo "[*] Step 1/4: Installing AB Download Manager and tray indicator support..."
echo "    Packages: ${PACKAGES[*]}"
pacman -S --needed --noconfirm "${PACKAGES[@]}"

echo "[*] Step 2/4: Verifying installed package, binary, and desktop entry..."
pacman -Q ab-download-manager
echo "[+] Installed launcher/binary paths:"
pacman -Ql ab-download-manager | grep -E 'bin/|\.desktop$' || true

echo "[*] Step 3/4: Refreshing desktop MIME database and KDE Sycoca6 cache..."
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q /usr/share/applications || true
fi
if command -v kbuildsycoca6 >/dev/null 2>&1; then
    if [ -n "$REAL_USER" ] && [ "$REAL_USER" != "root" ]; then
        sudo -u "$REAL_USER" kbuildsycoca6 --noincremental 2>/dev/null || true
    else
        echo "  [!] Skipping user-level kbuildsycoca6 (SUDO_USER not set)."
    fi
fi

echo "[*] Step 4/4: Browser integration note..."
echo "  - Launch 'AB Download Manager' from KDE Application Launcher (or run its binary)."
echo "  - For Google Chrome download interception, install the official"
echo "    'AB Download Manager Browser Integration' extension from the Chrome Web Store"
echo "    and ensure Browser Integration is enabled in AB Download Manager Settings."
echo ""
echo "[✓] AB Download Manager installation completed successfully."
