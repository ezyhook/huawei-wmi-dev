#!/usr/bin/env bash
set -euo pipefail

project="$(cd -- "$(dirname -- "$0")" && pwd)"

kver="${1:-$(uname -r)}"
action="${2:---check}"

module="huawei-wmi-charge"
version="0.2"

if [[ ! "$kver" =~ ^[0-9]+\.[0-9]+\.[0-9]+-[0-9]+-generic$ ]]; then
    echo "Unsupported kernel: $kver" >&2
    exit 1
fi

case "$action" in
    --check|--install) ;;
    *)
        echo "Usage: $0 KERNEL [--check|--install]"
        exit 1
        ;;
esac

echo "========== SOURCE CHECK =========="

"$project/check-kernel.sh" "$kver"

echo "========== HEADERS =========="

if [[ ! -f "/lib/modules/$kver/build/Makefile" ]]; then
    echo "Kernel headers not found" >&2
    exit 1
fi

echo "Kernel headers: OK"

echo "========== DKMS SOURCE =========="

for file in huawei-wmi.c Makefile dkms.conf; do
    cmp \
        "$project/release-$version/$file" \
        "/usr/src/$module-$version/$file"
done

echo "DKMS sources: OK"

echo "========== CURRENT STATUS =========="

status="$(dkms status -m "$module" \
    -v "$version" -k "$kver")"

echo "$status"

if [[ "$status" == *": installed"* ]]; then
    echo "Module is already installed"
    modinfo -k "$kver" -n huawei_wmi
    modinfo -k "$kver" -F signer huawei_wmi
    exit 0
fi

if [[ "$action" == "--check" ]]; then
    echo "Source and headers checks passed"
    echo "No system changes made"
    exit 0
fi

echo "========== ALLOW KERNEL =========="

override="/etc/dkms/$module-$version-$kver.conf"

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

printf 'BUILD_EXCLUSIVE_KERNEL="^%s$"\n' \
    "${kver//./[.]}" > "$tmp"

if sudo test -e "$override"; then
    sudo cmp "$tmp" "$override"
else
    sudo install -o root -g root -m 644 \
        "$tmp" "$override"
fi

echo "========== BUILD =========="

sudo dkms build \
    -m "$module" \
    -v "$version" \
    -k "$kver"

echo "========== INSTALL =========="

sudo dkms install \
    -m "$module" \
    -v "$version" \
    -k "$kver"

echo "========== VERIFY =========="

dkms status -m "$module" -v "$version" -k "$kver"

modinfo -k "$kver" huawei_wmi |
    grep -E 'filename:|srcversion:|vermagic:|signer:|sig_key:'

echo "========== INITRAMFS =========="

if [[ -f "/boot/initrd.img-$kver" ]]; then
    if lsinitramfs "/boot/initrd.img-$kver" |
        grep -E 'huawei[-_]wmi\.ko'; then
        echo "WARNING: check initramfs before reboot"
    else
        echo "Huawei WMI not found in initramfs"
    fi
fi

echo "Done"
