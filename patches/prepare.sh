#!/bin/bash
# Apply to a clean or already patched Linux 6.12.y source tree.
set -euo pipefail
tree=${1:?Usage: prepare.sh LINUX_SOURCE}
port=$(cd "$(dirname "$0")/.." && pwd)
cd "$tree"
diff="$port/patches/alpine-v2.patch"
if ! patch --fuzz=0 -p1 --reverse --force --dry-run < "$diff" >/dev/null 2>&1; then
    patch --force --fuzz=0 -p1 --dry-run < "$diff"
    patch --force --fuzz=0 -p1 < "$diff"
fi
cp "$port/patches/pcie-al-internal.c" drivers/pci/controller/
cp "$port"/configs/*_defconfig arch/arm64/configs/
cp "$port"/dts/alpine-v2-ubnt-*.dts arch/arm64/boot/dts/amazon/
