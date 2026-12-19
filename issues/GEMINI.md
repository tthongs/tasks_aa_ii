# Project Issues & Task Management

## Directory Overview
This directory (`issues/`) serves as the centralized hub for tracking bugs,
feature requests, and administrative tasks across the entire repository. Given
the diverse nature of this workspace—which includes FPGA documentation,
hardware designs (Verilog), Digital Signal Processing (DSP) notes, and Unix
scripting—this directory ensures that all developmental and maintenance hurdles
are documented and resolved systematically.

## Repository Context
The broader repository contains several specialized sub-projects:
*   **aujus_ug/**: Technical documentation and summaries for Xilinx 7 Series
    FPGAs (UG470-UG474, UG888).
*   **dsp/**: Comprehensive notes on Digital Signal Processing concepts.
*   **uart/ & fsm/**: Hardware implementation files in Verilog.
*   **unix_scripting/**: Practice scripts for `awk` and `sed`.
*   **project_report/**: Finalized project documentation and reports.

## Current Issues & Tasks
*   **ISSUE_002**: Browsers (Chrome/Brave) show "did not shut down properly". [RESOLVED]
*   **ISSUE_003**: Further Boot Optimization: Service Level Bottlenecks. [RESOLVED]
*   **ISSUE_004**: Further Boot Optimization: Loader Phase Bottleneck. [RESOLVED]
*   **ISSUE_005**: System Maintenance and Upgrade. [RESOLVED]
*   **ISSUE_006**: AUR Malware Audit (June 2026). [RESOLVED]
*   **ISSUE_007**: SSD Mount Issues and Intermittent Disconnections. [IN PROGRESS]
*   **ISSUE_008**: RQuickShare Discovery Failure on Android Devices. [RESOLVED]
*   **ISSUE_009**: Bluetooth Firmware Loading Failure (MT7922). [RESOLVED]
*   **ISSUE_010**: Fix Tekken 8 Lag on Hybrid Graphics Laptop. [RESOLVED]
*   **ISSUE_011**: Fix Microphone Static Noise & Audio Driver Calibration. [RESOLVED]
*   **ISSUE_012**: KDE Connect Availability & UFW Firewall Configuration. [RESOLVED]
*   **ISSUE_013**: Automatic Git Repository Push on Logged Issue. [RESOLVED]
*   **ISSUE_014**: Update GRUB Bootloader Timeout to 50 Seconds. [RESOLVED]
*   **ISSUE_015**: Add Custom Power Off Entry to GRUB Menu. [RESOLVED]
*   **ISSUE_016**: NVIDIA Open Driver Deadlock & Boot Crash Recovery. [RESOLVED]
*   **ISSUE_017**: Fix Locale Encoding & XKB Compose Table Warning. [RESOLVED]
*   **ISSUE_018**: Systemd Modules Load Stall & Early Boot Start Job Hang. [RESOLVED]
*   **ISSUE_019**: Configure /etc/fstab for OS-Labelled NTFS Partition Automount. [RESOLVED]
*   **ISSUE_020**: Configure Bash-Insulter to Insult on Every Command Not Found Error. [RESOLVED]
*   **ISSUE_021**: Rename GRUB Boot Entry from Windows Boot Manager to Windows 11. [RESOLVED]
*   **ISSUE_022**: Configure OpenSSH Server, UFW Firewall, and Remote Access. [RESOLVED]
*   **REPORT_006**: OpenSSH Server Deployment, UFW Firewall Integration, Tailscale Mesh Tunnel, and Cross-Platform Client Access. [COMPLETED]
*   **ISSUE_023**: Disable Automatic EFI BootNext Entries in GRUB Menu. [RESOLVED]
*   **ISSUE_024**: Install and Configure LibreOffice Suite on CachyOS / KDE Plasma. [RESOLVED]
*   **ISSUE_025**: Configure /etc/fstab and Udev for SanDisk SD Card Automount. [RESOLVED]
*   **ISSUE_026**: Verify and Fix OS Drive Read/Write Permissions. [RESOLVED]
*   **ISSUE_027**: Install and Configure zrok CLI (v2.0.11) for Remote SSH. [RESOLVED]
*   **ISSUE_028**: KDE Plasma / KWin Wayland Crash (syncTabletWithMouse SIGSEGV) & Display/PowerDevil Errors. [IN PROGRESS]
*   **ISSUE_029**: Install AB Download Manager (IDM Alternative) on CachyOS / KDE Plasma. [IN PROGRESS]
*   **ISSUE_030**: Install Neat Download Manager (IDM Alternative) on Windows 11. [RESOLVED]
*   **ISSUE_031**: Configure CachyOS Linux (GRUB + NVIDIA DKMS + Windows 11 Dual-Boot) for UEFI Secure Boot. [IN PROGRESS]
*   **ISSUE_032**: Install Xtreme Download Manager (v9.0.13) & Audit Free Download Manager on Windows 11. [RESOLVED]
*   **ISSUE_033**: Remove Neat Download Manager (NDM) & Extensions on Windows 11. [IN PROGRESS]



## Usage
To maintain consistency, please follow these guidelines when creating or
managing issues:

1.  **File Naming**: Use the format `ISSUE_XXX_description.md`.
    *   Example: `ISSUE_001_fix_uart_baud_rate.md`
2.  **Issue Categories**:
    *   `[BUG]`: For errors in code or documentation.
    *   `[TASK]`: For general maintenance or planned improvements.
    *   `[DOCS]`: For issues specifically related to the technical user guides.
3.  **Cross-Referencing**: Always specify which sub-directory the issue
    pertains to so that context-specific tools can be applied correctly.

## Issue Template
When creating a new issue, use the following structure:

```markdown
# Issue Title (e.g., [BUG] Fix UART Parity Check)

**Status**: Open / In Progress / Resolved
**Priority**: Low / Medium / High
**Affected Directory**: (e.g., /uart)

## Description
A clear and concise description of the issue or task.

## Steps to Reproduce (if applicable)
1. ...
2. ...

## Proposed Solution / Action Items
- [ ] Task 1
- [ ] Task 2

## Notes
Any additional context or references to external documentation (e.g., UG470).
```

## Development Conventions
*   **Surgical Edits**: When fixing bugs identified here, prioritize minimal,
    high-impact changes to the relevant sub-directories.
*   **Verification**: All resolved issues should include a brief note on how
    the fix was verified (e.g., "Ran `uart_rx.v` through testbench").
*   **Mandatory Issue & Command Logging Directive**: Every time any system modification, bug fix, or task is executed:
    1. Create/update a dedicated issue log (`ISSUE_XXX_description.md` or `REPORT_XXX_description.md`) in `issues/`.
    2. Append any new or updated Unix commands (with context, breakdown, and rationale) to `unix_issues_cmds.txt`.
    3. Update `GEMINI.md` to reflect the new issue status.
    4. Commit changes and push to remote repository (`git commit` automatically triggers `.githooks/post-commit` auto-push).
