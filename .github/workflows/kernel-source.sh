#!/bin/bash
# A stable tag can precede publication of the kernel.org tarball.
set -euo pipefail
version=${1:?Missing kernel version}
[[ $version =~ ^6\.12\.[0-9]+$ ]]
name="linux-$version"
if curl -fL --retry 2 -o "$name.tar.xz" "https://cdn.kernel.org/pub/linux/kernel/v6.x/$name.tar.xz"; then
    exit 0
fi
echo "Fetching v$version from the upstream stable Git repository"
repo=$(mktemp -d "$PWD/.stable.XXXXXXXX")
trap 'rm -rf "$repo"' EXIT
git init -q --bare "$repo"
git -C "$repo" fetch --depth=1 --no-tags https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git "refs/tags/v$version"
git -C "$repo" archive --prefix="$name/" FETCH_HEAD | xz -1 -T2 > "$name.tar.xz"
