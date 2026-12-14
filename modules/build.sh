#!/bin/bash
# Build the board's external modules against the same kernel as modules_install.
set -euo pipefail
kdir=$1
staging=$2
release=$3
shift 3
src=$(cd "$(dirname "$0")" && pwd)
dest="$staging/lib/modules/$release"

if [[ ! -s "$kdir/Module.symvers" || ! -d "$dest/kernel" ||
      ! -f "$kdir/include/config/kernel.release" ||
      $(<"$kdir/include/config/kernel.release") != "$release" ]]; then
    echo "Missing or stale kernel build for $release. Run a full build first." >&2
    exit 1
fi

work=$(mktemp -d "$kdir/oot.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
mkdir "$work/extra"
for mod in "$@"; do
    echo ">>> Building $mod for $release..."
    cp -R "$src/$mod" "$work/$mod"
    # The source directories can contain objects from an older kernel.
    make -s -C "$kdir" M="$work/$mod" clean
    opts=()
    if [[ $mod == rtl8370mb ]]; then
        opts+=("KBUILD_EXTRA_SYMBOLS=$work/al_eth/Module.symvers")
    fi
    make -C "$kdir" M="$work/$mod" "${opts[@]}" modules
    for ko in "$work/$mod"/*.ko; do
        [[ $(modinfo -F vermagic "$ko") == "$release "* ]] || {
            echo "Unexpected kernel release for $ko" >&2
            exit 1
        }
        cp "$ko" "$work/extra/"
    done
done
mkdir -p "$dest/extra"
cp "$work/extra/"*.ko "$dest/extra/"
depmod -b "$staging" "$release"
