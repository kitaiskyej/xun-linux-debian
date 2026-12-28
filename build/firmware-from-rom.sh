#!/bin/sh
# Assemble build/firmware/ from the official Xiaomi fastboot ROM.
#   ./build/firmware-from-rom.sh <rom.tgz | extracted images/ directory>
# Runs in an Alpine container; nothing is mounted. Sources:
#   NON-HLOS.bin  ADSP, modem, Wi-Fi     BTFM.bin  Bluetooth
#   super.img     touch firmware         firmware-xiaomi-spes  GPU
set -eu
ROM=${1:?usage: $0 <rom.tgz | images/ directory>}
BUILD=$(cd "$(dirname "$0")" && pwd)
FW=$BUILD/firmware
XUN=$FW/qcom/sm6225/xiaomi/xun
SPES_REPO=${SPES_REPO:-https://gitlab.postmarketos.org/sm6225-mainline/firmwares/firmware-xiaomi-spes.git}
WORK=${WORK:-$BUILD/work/rom}

need() {	# install missing tools
	command -v apk >/dev/null || return 0
	apk add --no-cache "$@" >/dev/null
}
need android-tools-lpunpack android-tools-simg2img \
	erofs-utils e2fsprogs e2fsprogs-extra mtools git tar gzip

mkdir -p "$WORK" "$XUN" "$FW/qca"

# fatcp <FAT image> <dir> <destination> <pattern>...
fatcp() {
	img=$1 dir=$2 dst=$3
	shift 3
	for name in $(mdir -b -i "$img" "::$dir" 2>/dev/null | sed 's|.*/||'); do
		for pat in "$@"; do
			# shellcheck disable=SC2254
			case "$name" in $pat)
				mcopy -n -o -i "$img" "::$dir/$name" "$dst/" ;;
			esac
		done
	done
}

# --- 1. only the images that are needed ---
if [ -d "$ROM" ]; then
	IMG=$(cd "$ROM" && pwd)
else
	IMG=$WORK/images
	mkdir -p "$IMG"
	echo "extracting images from $ROM"
	tar -xzf "$ROM" -C "$IMG" --strip-components=2 --wildcards \
		'*/images/NON-HLOS.bin' '*/images/BTFM.bin' '*/images/super.img'
fi
for f in NON-HLOS.bin BTFM.bin super.img; do
	[ -s "$IMG/$f" ] || { echo "images/$f is missing from the ROM" >&2; exit 1; }
done

# --- 2. modem / ADSP / Wi-Fi ---
fatcp "$IMG/NON-HLOS.bin" image "$XUN" 'adsp.*' 'modem.*' wlanmdsp.mbn \
	'bdwlan*' 'bd84*'
ls "$XUN"/adsp.mdt "$XUN"/modem.mdt "$XUN"/wlanmdsp.mbn >/dev/null

# --- 3. Bluetooth ---
mcopy -n -o -i "$IMG/BTFM.bin" ::image/cmbtfw13.tlv "$FW/qca/crbtfw13.tlv"
mcopy -n -o -i "$IMG/BTFM.bin" ::image/cmnv13.bin "$FW/qca/crnv13.bin"

# --- 4. touch firmware from super ---
SUPER=$IMG/super.img
# lpunpack needs a raw image
if [ "$(od -An -tx1 -N4 "$SUPER" | tr -d ' \n')" = "3aff26ed" ]; then
	echo "converting super.img sparse -> raw"
	simg2img "$SUPER" "$WORK/super.raw"
	SUPER=$WORK/super.raw
fi
# Search whole partitions: the file is not always in vendor/firmware
for part in vendor_a odm_a vendor_dlkm_a; do
	lpunpack -p "$part" "$SUPER" "$WORK" || { echo "no partition $part"; continue; }
	img=$WORK/$part.img
	OUTV=$WORK/x-$part
	rm -rf "$OUTV" && mkdir -p "$OUTV"
	if [ "$(od -An -tx1 -j1080 -N2 "$img" | tr -d ' \n')" = "53ef" ]; then
		debugfs -R "rdump / $OUTV" "$img" >/dev/null 2>&1 || true
	else
		fsck.erofs --extract="$OUTV" "$img" >/dev/null || echo "extract failed: $part"
	fi
	echo "$part: $(find "$OUTV" -type f | wc -l) files; touch-related:"
	find "$OUTV" \( -iname '*ft8*' -o -iname '*focal*' -o -iname '*fts*' \) | sed "s|^$OUTV|  |"
	find "$OUTV" -type f -iname 'focaltech*ft8203*.bin' -exec cp {} "$FW/" \;
	rm -rf "$img" "$OUTV"
done
[ "$SUPER" = "$WORK/super.raw" ] && rm -f "$WORK/super.raw"
[ -s "$FW/focaltech_ts_fw_boe_ft8203.bin" ] || {
	echo "ERROR: focaltech_ts_fw_boe_ft8203.bin not found in this ROM" >&2
	exit 1
}

# --- 5. GPU (Adreno 610) ---
SPES=$WORK/firmware-xiaomi-spes
[ -d "$SPES" ] || git clone -q --depth 1 "$SPES_REPO" "$SPES"
cp "$SPES"/qcom/sm6225/XIAOMI/SPES/a610_zap.mdt \
	"$SPES"/qcom/sm6225/XIAOMI/SPES/a610_zap.b0? \
	"$SPES"/qcom/sm6225/XIAOMI/SPES/a630_sqe.fw "$FW/qcom/"

echo "firmware ready in $FW:"
find "$FW" -type f | sed "s|^$FW/|  |" | sort
