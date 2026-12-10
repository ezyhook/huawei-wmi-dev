# Huawei WMI development

Experimental out-of-tree Huawei WMI driver development for battery charge control via firmware SBCM/GBCM methods.

**Status:** original sources and Ubuntu release 0.2 archived. Arch Linux support is not yet implemented or tested. This is not a general-purpose replacement for the kernel's Huawei WMI driver.

## Verified baseline

- DKMS package: `huawei-wmi-charge/0.2`
- Tested Ubuntu kernel: `7.0.0-48-generic` (x86_64)
- Installed module srcversion: `F6FDFA2A70B7532FFAD2D4F`
- Original driver author: Ayman Bagabas; driver source declares SPDX GPL-2.0.
- Based on upstream SBCM/GBCM charge-mode work by Eren Özen, with local adaptations.
- The installed Ubuntu module was signed for the local Secure Boot setup. Charge thresholds 75/80 and charge mode 1 were observed.

## Source layout

- `original/huawei-wmi.c`: unmodified Ubuntu baseline.
- `release-0.1/`: historical experimental driver, local patch and Makefile.
- `release-0.2/`: tested driver, local patch, original upstream patch and mail, Makefile, DKMS configuration.
- `check-kernel.sh`: compares the exact Ubuntu kernel package's source against the original baseline. Downloads/extracts source packages if needed.
- `install-for-kernel.sh`: checks source, headers and previously registered DKMS sources, then optionally builds and installs for an explicitly selected Ubuntu kernel.
- `SHA256SUMS`: checksums of the 15 original exported files.
- `LICENSE`: GPL v2 license text for the driver.

The imported source files are byte-for-byte identical to the supplied export. Both local patches were independently applied to the original driver and reproduced their respective release sources exactly. Bash syntax checks passed. No new hardware test or kernel build was performed during this import.

## Attribution

The driver retains the original copyright and SPDX notice. The upstream patch, signed-off-by, and original public mailing-list message are preserved in release 0.2. See [upstream-message.txt](release-0.2/upstream-message.txt) and [upstream.mbox](release-0.2/upstream.mbox). The local patch records adaptations to the baseline. This is an independent development archive, not an official Huawei or Linux kernel release.

## Verify the checkout

```bash
sha256sum -c SHA256SUMS
bash -n check-kernel.sh
bash -n install-for-kernel.sh
```

## Ubuntu usage and limitations

The current release is deliberately restricted to the tested kernel. The helper scripts assume Ubuntu's generic kernel names and Debian package tooling. The install helper also expects the exact release files to have already been registered in `/usr/src/huawei-wmi-charge-0.2`; it is not a complete fresh-install bootstrap.

For an existing, correctly registered DKMS installation, run the diagnostic check first:

```bash
./install-for-kernel.sh "$(uname -r)" --check
```

This checks local state and may download/extract the matching source package in the checkout, but does not install a module. Do not use the installation mode on a different kernel until its source, kernel API, module signing and recovery path are reviewed. Preserve the stock module and a known-good boot option. Do not reuse compiled modules from another kernel or disable Secure Boot to bypass signature checks.

## Arch Linux / Hyprland

The kernel module does not require GNOME. Arch support needs a separate port: inspect the exact target kernel's Huawei WMI driver for equivalent upstream fixes, check kernel API compatibility, adapt compiler and DKMS configuration and kernel allowlisting, review signing and initramfs requirements, and build against matching headers. Do not remove the existing allowlist to force installation on Arch. If the stock driver already supports the required charge mode, prefer it over an out-of-tree replacement.

## Local files

Do not publish ACPI dumps, local logs, signing keys, kernel source archives, installed binaries, or intermediate module build artifacts.
