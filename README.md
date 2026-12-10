# Huawei WMI development

Experimental out-of-tree Huawei WMI driver development for battery charge control via firmware SBCM/GBCM methods.

**Repository status: incomplete source import. Do not install from this checkout yet.** The Ubuntu helper scripts and DKMS configuration have been imported unchanged. Driver sources, patches, and their license/attribution files still need to be imported from the original development directory.

## Verified baseline

- DKMS package: `huawei-wmi-charge/0.2`
- Tested Ubuntu kernel: `7.0.0-48-generic` (x86_64)
- Installed module srcversion: `F6FDFA2A70B7532FFAD2D4F`
- Original driver author: Ayman Bagabas; driver source declares SPDX GPL-2.0.
- Based on upstream SBCM/GBCM charge-mode work by Eren Özen, with local adaptations.
- The installed Ubuntu module was signed for the local Secure Boot setup. Charge thresholds 75/80 and charge mode 1 were observed.

## Compatibility

The current release is Ubuntu-specific: the DKMS configuration limits the kernel release and names the Ubuntu compiler, and the helper scripts depend on Debian package tools and Ubuntu kernel naming. Do not remove the kernel allowlist to force a build.

Arch Linux/Hyprland support is planned, not tested. Before porting, inspect the exact target kernel's Huawei WMI source for equivalent fixes, verify kernel API compatibility and build against matching headers. Use a separate DKMS configuration and kernel-specific checks, preserve the stock driver and a rollback path, and review module signing and initramfs requirements. A desktop environment is not required for the kernel module itself.

## Local files

Do not publish ACPI dumps, local logs, signing keys, kernel source archives, installed binaries, or intermediate module build artifacts.
