#!/bin/sh
# Debian для xun: расширение диска и журнал ext4. Запуск: sudo sh fixes.sh
# Expands the root filesystem and adds the ext4 journal.
set -eu
PATH=/usr/sbin:/usr/bin:/sbin:/bin

[ "$(id -u)" = 0 ] || { echo "Запустите через sudo / Run with sudo" >&2; exit 1; }

dev=$(findmnt -no SOURCE /)
[ -b "$dev" ] && [ "$(findmnt -no FSTYPE /)" = ext4 ] &&
	[ "$(findmnt -no LABEL /)" = tapas_root ] || {
	echo "Это не система xun, ничего не меняю / Not a xun system, nothing changed" >&2
	exit 1
}

echo "[1/2] Расширяю диск / Expanding the disk..."
resize2fs "$dev"

echo "[2/2] Журнал / Journal..."
features=$(dumpe2fs -h "$dev" 2>/dev/null | grep '^Filesystem features:')
case " $features " in
*has_journal*) echo "уже есть / already present" ;;
*) tune2fs -j "$dev" ;;
esac

sync
df -h /
echo "Готово, перезагрузка через 10 секунд / Done, rebooting in 10 s (Ctrl+C - отмена / cancel)"
sleep 10
systemctl reboot
