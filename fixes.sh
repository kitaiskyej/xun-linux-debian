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

echo "Отметка слота / Marking the boot slot..."
cat >/etc/systemd/system/xun-boot-ok.service <<'UNIT'
[Unit]
Description=Mark the current boot slot successful
After=multi-user.target

[Service]
Type=oneshot
ExecStart=/bin/sh -c 's=$$(qbootctl 2>/dev/null | sed -n "s/^Current slot: _//p"); [ -n "$$s" ] && qbootctl -m "$$s"'

[Install]
WantedBy=graphical.target
UNIT
systemctl daemon-reload
systemctl enable xun-boot-ok.service
systemctl start xun-boot-ok.service ||
	echo "ВНИМАНИЕ: слот не отмечен / WARNING: slot not marked (journalctl -u xun-boot-ok)"

echo "Вход по паролю / Password login..."
conf=/etc/gdm3/daemon.conf
sed -i 's/^AutomaticLoginEnable *=.*/AutomaticLoginEnable=false/' "$conf"
if id -nG xun | grep -qw nopasswdlogin; then
	gpasswd -d xun nopasswdlogin
fi
systemctl set-default graphical.target
systemctl enable gdm3 2>/dev/null || true
echo "Задайте новый пароль для xun (или Enter дважды - оставить старый)"
echo "New password for xun (or press Enter twice to keep the old one):"
passwd xun || echo "Пароль не изменён / Password unchanged"

sync
df -h /
echo "Готово, перезагрузка через 10 секунд / Done, rebooting in 10 s (Ctrl+C - отмена / cancel)"
sleep 10
systemctl reboot
