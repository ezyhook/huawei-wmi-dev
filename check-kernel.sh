#!/usr/bin/env bash
set -euo pipefail

project="$(cd -- "$(dirname -- "$0")" && pwd)"
kver="${1:-$(uname -r)}"

if [[ ! "$kver" =~ ^[0-9]+\.[0-9]+\.[0-9]+-[0-9]+-generic$ ]]; then
    echo "Unsupported kernel name: $kver" >&2
    exit 1
fi

package="linux-modules-$kver"

source_name="$(dpkg-query -W \
    -f='${source:Package}' "$package")"

source_version="$(dpkg-query -W \
    -f='${source:Version}' "$package")"

base="${kver%%-*}"
source_package="linux-source-$base"

if [[ "$source_name" != "linux" ]]; then
    echo "Unsupported source package: $source_name" >&2
    exit 1
fi

echo "Kernel:         $kver"
echo "Source:         $source_name"
echo "Source version: $source_version"

work="$project/kernel-sources/$kver/$source_version"
mkdir -p "$work"
cd "$work"

deb="${source_package}_${source_version}_all.deb"

if [[ ! -f "$deb" ]]; then
    if [[ -f "$project/$deb" ]]; then
        cp "$project/$deb" "$deb"
    else
        apt download "$source_package=$source_version"
    fi
fi

[[ "$(dpkg-deb -f "$deb" Version)" == "$source_version" ]]
[[ "$(dpkg-deb -f "$deb" Package)" == "$source_package" ]]

dpkg-deb -x "$deb" extracted

archive="$(find extracted -type f \
    -name 'linux-source*.tar*' -print -quit)"

[[ -n "$archive" ]]

tar -xOf "$archive" \
    --wildcards '*/drivers/platform/x86/huawei-wmi.c' \
    > huawei-wmi.c

[[ -s huawei-wmi.c ]]

echo
echo "========== SHA256 =========="

sha256sum \
    "$project/original/huawei-wmi.c" \
    huawei-wmi.c

echo
echo "========== COMPARISON =========="

if cmp -s "$project/original/huawei-wmi.c" huawei-wmi.c; then
    echo "MATCH: original driver unchanged"
    echo "DKMS 0.2 can be considered for this kernel."
else
    echo "CHANGED: manual review required"

    diff -u "$project/original/huawei-wmi.c" \
        huawei-wmi.c > source-changes.patch || :

    echo "Diff: $work/source-changes.patch"

    grep -nE 'BATTERY_CHARGE_MODE|charge_mode_available' \
        huawei-wmi.c || :

    exit 2
fi
