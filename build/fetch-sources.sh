#!/bin/bash
# Download everything the xun port needs but does not keep in the repository:
# the kernel tarball, the SM6225 patches, the tapas bring-up tree and its boot
# image, the Alpine tooling for the rootfs, and the tools used to regenerate
# the panel driver and the audio topology.
#
# Everything lands where build-xun.sh and the scripts expect it, and existing
# files are kept, so re-running only fetches what is missing.
#
# Firmware is not here: it is pulled from the tablet itself, see docs/BUILD.md.
set -eu
ROOT=$(cd "$(dirname "$0")" && pwd)
SRC=$ROOT/src
DL=$ROOT/downloads
mkdir -p "$SRC/patches" "$DL" "$ROOT/tools/bin" "$ROOT/tapas-images"

KERNEL=7.2.1
# Os espelhos podem ser trocados por variáveis de ambiente (o GitHub Actions
# usa os oficiais, mais rápidos fora da China).
KERNEL_URL=${KERNEL_URL:-"https://mirrors.tuna.tsinghua.edu.cn/kernel/v7.x/linux-$KERNEL.tar.xz"}
SM6225_URL="https://gitlab.postmarketos.org/sm6225-mainline/kernels/linux-v.$KERNEL"
ALPINE_URL=${ALPINE_URL:-"https://mirrors.tuna.tsinghua.edu.cn/alpine/latest-stable"}

# Commits of the sm6225-mainline stable-sm6225 branch that the plain kernel
# tarball needs to support xun, applied in this order. They are SM6225 SoC
# support (DPU/DSI/DSC, GPU, remoteprocs, GENI, WCN3990, PMIC). Patches for
# later kernels (ae725a2c, b8463e4b) do not apply to 7.2.1.
SM6225_COMMITS="
650f459de5b9eb6f4f73728fd935d34677074965
8b6545f79b5ff3e589436c0746fc3014739dc12c
f5a976a8334c7563137352eaafe8d49a2a3b8c6a
e127de2a6297931b1abce1fb5b13a415163c325e
"

# Bring-up tree for the Redmi Note 12 4G (tapas): its initramfs init, v4 boot
# shim and kernel base config are the starting point of this port.
TAPAS_REPO=https://github.com/Sype0/pmos-tapas.git
TAPAS_REV=5dee84cc5d7939a1042cf9daf2a21e67ab5c3579
TAPAS_IMAGE_URL=https://github.com/Sype0/pmos-tapas/releases/download/latest/boot-tapas-safe.img

# AudioReach m4 macros; mktplg.sh builds the sound card topology from them.
AUDIOREACH_REPO=https://github.com/linux-msm/audioreach-topology.git
AUDIOREACH_REV=d6bb205aca5f4b8fa6b2f44cf8b5f6a081cbf037

fetch() { # fetch <url> <file>
	[ -s "$2" ] && return 0
	echo "fetching $2"
	curl -L --fail --retry 3 --progress-bar -o "$2.part" "$1"
	mv "$2.part" "$2"
}

# --- kernel and SM6225 support -------------------------------------------
fetch "$KERNEL_URL" "$SRC/linux-$KERNEL.tar.xz"
if [ ! -d "$SRC/linux-$KERNEL" ]; then
	echo "extracting linux-$KERNEL"
	tar -xJf "$SRC/linux-$KERNEL.tar.xz" -C "$SRC"
fi
for sha in $SM6225_COMMITS; do
	fetch "$SM6225_URL/-/commit/$sha.patch" "$SRC/patches/${sha:0:8}.patch"
done

# --- tapas bring-up tree and its boot image (source of the shim) ---------
if [ ! -d "$ROOT/tapas-bringup" ]; then
	git clone "$TAPAS_REPO" "$ROOT/tapas-bringup"
	git -C "$ROOT/tapas-bringup" checkout -q "$TAPAS_REV"
fi
fetch "$TAPAS_IMAGE_URL" "$ROOT/tapas-images/boot-tapas-safe.img"

# --- tools ----------------------------------------------------------------
[ -d "$DL/audioreach-topology" ] ||
	git clone "$AUDIOREACH_REPO" "$DL/audioreach-topology"
git -C "$DL/audioreach-topology" checkout -q "$AUDIOREACH_REV"
# --- busybox for the initramfs ----------------------------------------
alpine_pkg() { # alpine_pkg <name>  -> the .apk file name on the mirror
	curl -s "$ALPINE_URL/main/${2:-x86_64}/" | grep -o "$1-[0-9][^\"]*\.apk" | head -n1
}

if [ ! -x "$ROOT/tools/bin/busybox.static" ]; then
	# busybox goes into the arm64 kernel initramfs, so it must be aarch64
	pkg=$(alpine_pkg busybox-static aarch64)
	fetch "$ALPINE_URL/main/aarch64/$pkg" "$ROOT/tools/busybox-static.apk"
	tar -xzf "$ROOT/tools/busybox-static.apk" -C "$ROOT/tools" bin/busybox.static
	chmod 755 "$ROOT/tools/bin/busybox.static"
fi
echo "sources are in place"
