# [TASK] Configure CachyOS Linux (GRUB + NVIDIA DKMS + Windows 11 Dual-Boot) for UEFI Secure Boot

**Status**: In Progress (Automation script `setup_secure_boot.sh` created and syntax-checked; awaiting `sudo ./setup_secure_boot.sh` execution and Acer BIOS Setup Mode toggle)
**Priority**: High
**Affected Directory**: `/boot/efi`, `/boot/grub`, `/etc/default/grub`

## Description
Configure this CachyOS Linux installation (`aspire79g`, Acer Aspire A715-79G, BIOS `1.14RA1`) so it can boot with **UEFI Secure Boot enabled**, while preserving **Windows 11 dual-boot** and **NVIDIA Open DKMS (`nvidia-open-dkms 620.85.02-1`)** functionality.

## Technical Findings & Pre-Flight Audit
1. **UEFI & Secure Boot State**:
   - `bootctl status`: `Secure Boot: disabled`, `TPM2 Support: yes`, `Boot into FW: supported`.
   - `/sys/firmware/efi/efivars/SecureBoot-*`: `0` (disabled).
   - `/sys/firmware/efi/efivars/SetupMode-*`: `0` (User Mode; factory keys present, BIOS Setup Mode required before enrolling custom keys).
2. **Disk & Bootloader Layout**:
   - CachyOS ESP: `nvme1n1p1` (`vfat`, `UUID=AECE-A6B7`, `PARTUUID=6ec4579e-9693-493b-9449-59393079cdab`) mounted at `/boot/efi` -> `Boot0002* cachyos` (`\EFI\cachyos\grubx64.efi`).
   - Windows 11 ESP: `nvme0n1p1` (`vfat`, `UUID=E066-9A7F`, `PARTUUID=57672856-8d65-4a86-b2ac-fa2e9dc4dbb0`) -> `Boot0001* Windows Boot Manager` (`\EFI\Microsoft\Boot\bootmgfw.efi`).
   - Installed GRUB package: `grub 2:2.16-1.1` (note: running EFI binary reported `Product: GRUB 2.14`, so `grub-install` refresh is needed).
   - Installed kernels: `7.3.8-1-cachyos` (`/boot/vmlinuz-linux-cachyos`) and `6.18.67-1-cachyos-lts` (`/boot/vmlinuz-linux-cachyos-lts`).
3. **Why `sbctl` + GRUB `--modules="tpm" --disable-shim-lock`**:
   - `cachyos-extra-v3/sbctl 0.18-2.1` is available in official repos and provides automatic pacman-hook re-signing for future kernel/GRUB updates once files are registered with `sbctl sign -s`.
   - Reinstalling GRUB with `--modules="tpm" --disable-shim-lock` allows GRUB to boot under Secure Boot using custom enrolled keys without triggering `shim_lock` / `prohibited by secure boot policy` errors.
   - Enrolling keys with `sbctl enroll-keys --microsoft` preserves Microsoft's UEFI CA certificates in `db` so Windows 11 (`bootmgfw.efi`) and Microsoft-signed hardware Option ROMs remain trusted.
4. **NVIDIA Open DKMS Compatibility**:
   - `dkms status`: `nvidia/620.85.02` installed for both `6.18.67-1-cachyos-lts` and `7.3.8-1-cachyos`.
   - `modinfo nvidia`: `/lib/modules/7.3.8-1-cachyos/updates/dkms/nvidia.ko.zst` is already signed with DKMS key (`/var/lib/dkms/mok.key` & `mok.pub`).
   - `/proc/config.gz`: `CONFIG_LOCK_DOWN_KERNEL_FORCE_NONE=y`, `# CONFIG_MODULE_SIG_FORCE is not set`, `# CONFIG_IMA is not set`, meaning CachyOS does not reject DKMS-signed NVIDIA modules when UEFI Secure Boot is enabled.

## Proposed Solution / Action Items
- [x] Audited UEFI variables (`SecureBoot`, `SetupMode`), `efibootmgr -v`, `lsblk -f`, `grub`, `dkms status`, `/proc/config.gz`, and `sbctl 0.18-2.1` availability.
- [x] Created `setup_secure_boot.sh` supporting `--prepare`, `--enroll`, `--verify`, and auto-detection.
- [ ] Run Phase 1 (`sudo ./setup_secure_boot.sh --prepare`) to install `sbctl`, reinstall GRUB (`--modules="tpm" --disable-shim-lock`), regenerate `/boot/grub/grub.cfg`, create custom keys, and sign EFI/kernel binaries.
- [ ] Reboot into Acer InsydeH2O BIOS (`sudo systemctl reboot --firmware-setup` or `F2`), set a **Supervisor Password** under **Security**, clear keys (**Erase all Secure Boot Settings**) to enter **Setup Mode**, and boot back into CachyOS.
- [ ] Run Phase 2 (`sudo ./setup_secure_boot.sh --enroll`) to enroll custom + Microsoft keys (`sbctl enroll-keys --microsoft`) and verify all signed binaries.
- [ ] Reboot into BIOS (`F2`), set **Secure Boot: Enabled**, boot CachyOS, and run Phase 3 (`sudo ./setup_secure_boot.sh --verify`) plus test Windows 11 from GRUB.

## Verification (Pre-Execution)
- `bash -n ./setup_secure_boot.sh` verified clean syntax.
- `sudo -n true` confirmed interactive password entry is required; BIOS Setup Mode transition also requires interactive physical/UEFI access at boot.
