#!/bin/bash
# setup_secure_boot.sh - Configure CachyOS (GRUB + NVIDIA DKMS + Windows 11) for UEFI Secure Boot
# MUST BE RUN WITH SUDO/ROOT PRIVILEGES.
#
# Usage:
#   sudo ./setup_secure_boot.sh             # Auto-detect phase (prepare / enroll / verify)
#   sudo ./setup_secure_boot.sh --prepare   # Phase 1: Install sbctl, rebuild GRUB, create & sign keys
#   sudo ./setup_secure_boot.sh --enroll    # Phase 2: Enroll keys (--microsoft) while UEFI is in Setup Mode
#   sudo ./setup_secure_boot.sh --verify    # Phase 3: Verify Secure Boot, signed files, and NVIDIA DKMS

set -euo pipefail

ESP_DIR="/boot/efi"
BOOTLOADER_ID="cachyos"
GRUB_CFG="/boot/grub/grub.cfg"

require_root() {
    if [ "$EUID" -ne 0 ]; then
        echo "[-] Error: Please run this script with sudo or as root."
        echo "    Usage: sudo $0 [--prepare|--enroll|--verify]"
        exit 1
    fi
}

get_efivar_byte() {
    local prefix="$1"
    local var_file
    var_file=$(compgen -G "/sys/firmware/efi/efivars/${prefix}-*" | head -n 1 || true)
    if [ -z "$var_file" ] || [ ! -r "$var_file" ]; then
        echo ""
        return
    fi
    od -An -t u1 "$var_file" | awk '{print $NF}'
}

is_secure_boot_enabled() {
    [ "$(get_efivar_byte SecureBoot)" = "1" ]
}

is_setup_mode() {
    [ "$(get_efivar_byte SetupMode)" = "1" ]
}

check_uefi_environment() {
    if [ ! -d /sys/firmware/efi/efivars ]; then
        echo "[-] Error: System is not booted in UEFI mode."
        exit 1
    fi
    if ! mountpoint -q "$ESP_DIR"; then
        echo "[-] Error: EFI System Partition is not mounted at $ESP_DIR."
        exit 1
    fi
}

install_sbctl() {
    if command -v sbctl >/dev/null 2>&1; then
        echo "[*] sbctl is already installed ($(sbctl version 2>/dev/null | head -n 1 || echo 'present'))."
    else
        echo "[+] Installing sbctl via pacman..."
        pacman -S --needed --noconfirm sbctl
    fi
}

configure_grub() {
    echo "[+] Reinstalling GRUB with TPM module and shim-lock disabled..."
    grub-install \
        --target=x86_64-efi \
        --efi-directory="$ESP_DIR" \
        --bootloader-id="$BOOTLOADER_ID" \
        --modules="tpm" \
        --disable-shim-lock

    echo "[+] Regenerating GRUB configuration ($GRUB_CFG)..."
    grub-mkconfig -o "$GRUB_CFG"
}

ensure_keys_created() {
    if [ -f /var/lib/sbctl/keys/PK/PK.key ] || [ -f /usr/share/secureboot/keys/PK/PK.key ]; then
        echo "[*] Custom Secure Boot keys already exist on disk."
    else
        echo "[+] Creating custom Secure Boot keys with sbctl..."
        sbctl create-keys
    fi
}

sign_boot_binaries() {
    echo "[+] Signing GRUB and Linux kernel images with sbctl..."
    local targets=(
        "$ESP_DIR/EFI/$BOOTLOADER_ID/grubx64.efi"
        "$ESP_DIR/EFI/BOOT/BOOTX64.EFI"
    )
    for k in /boot/vmlinuz-*; do
        [ -f "$k" ] && targets+=("$k")
    done

    for f in "${targets[@]}"; do
        if [ -f "$f" ]; then
            echo "    Signing: $f"
            sbctl sign -s "$f"
        fi
    done

    # Sign any remaining unsigned files reported by sbctl verify (excluding Microsoft binaries)
    local unsigned
    unsigned=$(sbctl verify 2>/dev/null | sed -nE 's|^.* (/[^ ]+) is not signed$|\1|p' || true)
    if [ -n "$unsigned" ]; then
        while IFS= read -r extra_file; do
            case "$extra_file" in
                */Microsoft/*)
                    echo "    Skipping Microsoft binary: $extra_file"
                    ;;
                *)
                    echo "    Signing extra EFI/boot file: $extra_file"
                    sbctl sign -s "$extra_file"
                    ;;
            esac
        done <<< "$unsigned"
    fi
}

print_acer_setup_mode_instructions() {
    cat <<'EOF'

========================================================================
[NEXT STEP - USER ACTION REQUIRED IN ACER UEFI/BIOS]
========================================================================
CachyOS GRUB and kernels are now prepared and signed for Secure Boot.
Your firmware is currently in User Mode (SetupMode=0), so keys cannot
be enrolled yet. Complete these steps in Acer InsydeH2O BIOS:

  1. Reboot into UEFI/BIOS Setup:
       sudo systemctl reboot --firmware-setup
     (or press F2 during boot)
  2. Go to the "Security" tab -> "Set Supervisor Password" (required by
     Acer BIOS before Secure Boot key management options unlock).
  3. Clear factory keys to enter Setup Mode:
       - In "Security", select "Erase all Secure Boot Settings"
         (or "Restore Secure Boot to Factory Default" -> Clear).
       - In "Boot", ensure "Secure Boot" is temporarily Disabled so
         CachyOS can boot once more for key enrollment.
  4. Press F10 to Save & Exit, and boot back into CachyOS.
  5. Run Phase 2 to enroll your keys (keeping Windows 11 support):
       sudo ./setup_secure_boot.sh --enroll
========================================================================
EOF
}

print_acer_enable_sb_instructions() {
    cat <<'EOF'

========================================================================
[FINAL STEP - ENABLE SECURE BOOT IN ACER UEFI/BIOS]
========================================================================
Custom keys + Microsoft keys are enrolled and all boot files are signed.

  1. Reboot into UEFI/BIOS Setup:
       sudo systemctl reboot --firmware-setup
  2. Go to the "Boot" tab and set "Secure Boot" to "Enabled".
  3. (Optional) In "Security", you may keep or clear the Supervisor Password.
  4. Press F10 to Save & Exit and boot CachyOS.
  5. Verify Secure Boot & NVIDIA DKMS are active:
       sudo ./setup_secure_boot.sh --verify
========================================================================
EOF
}

phase_prepare() {
    echo "[+] === Phase 1: Preparing CachyOS for Secure Boot ==="
    check_uefi_environment
    install_sbctl
    configure_grub
    ensure_keys_created
    sign_boot_binaries
    echo "[+] Current sbctl verify status:"
    sbctl verify || true
    print_acer_setup_mode_instructions
}

phase_enroll() {
    echo "[+] === Phase 2: Enrolling Secure Boot Keys (Setup Mode) ==="
    check_uefi_environment
    if ! is_setup_mode; then
        echo "[-] Error: Firmware is NOT in Setup Mode (SetupMode != 1)."
        echo "    Enter BIOS (F2), clear Secure Boot keys ('Erase all Secure Boot Settings'),"
        echo "    boot back into CachyOS, and re-run: sudo $0 --enroll"
        exit 1
    fi

    install_sbctl
    ensure_keys_created
    sign_boot_binaries

    echo "[+] Enrolling custom keys + Microsoft keys (--microsoft for Windows 11 dual-boot)..."
    if ! sbctl enroll-keys --microsoft; then
        echo "[!] Standard '--microsoft' enrollment returned an error (possible OpROM check)."
        echo "    Review the sbctl message above. If Option ROM certs from firmware are needed,"
        echo "    you can retry manually with:"
        echo "      sudo sbctl enroll-keys --microsoft --firmware-builtin"
        exit 1
    fi

    echo "[+] Verifying all signed boot files..."
    sbctl verify
    sbctl status
    print_acer_enable_sb_instructions
}

phase_verify() {
    echo "[+] === Phase 3: Verifying Secure Boot Runtime State ==="
    check_uefi_environment
    echo "--- Firmware Variables ---"
    echo "SecureBoot: $(get_efivar_byte SecureBoot)"
    echo "SetupMode:  $(get_efivar_byte SetupMode)"

    if command -v sbctl >/dev/null 2>&1; then
        echo "--- sbctl status ---"
        sbctl status
        echo "--- sbctl verify ---"
        sbctl verify
    fi

    echo "--- bootctl status (summary) ---"
    bootctl status | grep -E "Secure Boot:|Product:|Firmware:" || true

    echo "--- DKMS & NVIDIA ---"
    dkms status || true
    if command -v nvidia-smi >/dev/null 2>&1; then
        nvidia-smi --query-gpu=name,driver_version --format=csv,noheader || true
    fi
}

main() {
    require_root
    local mode="${1:-auto}"
    case "$mode" in
        --prepare)
            phase_prepare
            ;;
        --enroll)
            phase_enroll
            ;;
        --verify)
            phase_verify
            ;;
        auto)
            if is_secure_boot_enabled; then
                phase_verify
            elif is_setup_mode; then
                install_sbctl
                configure_grub
                phase_enroll
            else
                phase_prepare
            fi
            ;;
        *)
            echo "Usage: sudo $0 [--prepare|--enroll|--verify]"
            exit 1
            ;;
    esac
}

main "$@"
