# Debian 13 + GNOME для Redmi Pad SE (xun)

**Проверял только на 8 ГБ ОЗУ. Образы для 4 и 6 ГБ ОЗУ **не тестировались**.
Прошивка стирает все данные. Нужен разблокированный загрузчик**

Распакуйте `debian-xun.img.xz` (7-Zip), затем boot-debian-(?)gb.img (вместо (?)gb — ваш объём ОЗУ):

    fastboot flash boot_b boot-debian-8gb.img #если вы делали дуалбут с Windows 11 от ARS, вместо LOS24 можно прошить Debian, так как Windows на слоте а и имеет свои разделы не трогая userdata или boot_b*
    fastboot flash userdata debian-xun.img
    fastboot set_active b
    fastboot reboot

*Если прошить boot_b при дуалбуте, **у вас не выйдет попасть в recovery** (оно нужно для переключения на слот а), надо самостоятельно менять слот (fastboot --set-active=a) для выбора между Windows и Debian
*Без дуалбута чтобы попасть в Recovery: fastboot boot recovery.img

Пользователь `xun`, пароль `xun`. **Сразу смените через: `passwd`** (и `sudo passwd root`).

При первом запуске доступно около 10гб памяти, чинить через скрипт (который я ещё не сделал) или использовать 
sudo sh -c 'd=$(findmnt -no SOURCE /); echo u >/proc/sysrq-trigger; sleep 3; tune2fs -f -O ^has_journal $d; e2fsck -fy $d; sleep 20; echo b >/proc/sysrq-trigger'
потом
sudo tune2fs -j $(findmnt -no SOURCE /)
sudo reboot
Я не уверен ли это только у меня такая проблема с диском

Если есть проблемы с тачем (он может быть смещён) попробуйте это echo 'ENV{ID_INPUT_TOUCHSCREEN}=="1", ENV{LIBINPUT_CALIBRATION_MATRIX}="1.0198 0 -0.0185 0 1 0"' | sudo tee /etc/udev/rules.d/99-touch.rules
sudo reboot

Если у вас что то не работает, делайте форк этого репозитория (или те что ниже) и собирайте сами со своими правками, rootfs и подобное

Планшет маломощен, но линукс дает ему жизнь в плане сервера под например Ad guard home, Docker, подобное. Или просто **простая** замена ноутбуку

Основа: EngenhariaDPG/linux-redmi-pad-se, Classity-Real/nura_xun, Sype0/pmos-tapas.
Образы содержат закрытые прошивки Xiaomi.

**Я не беру отвественость за ваши устройства, делайте все на свой страх и риск!!**

#Debian 13 + GNOME for Redmi Pad SE (xun)
**Tested only on 8 GB RAM. Images for 4 and 6 GB RAM were not tested.
Flashing erases all data. An unlocked bootloader is required**

Extract debian-xun.img.xz (7-Zip), then boot-debian-(?)gb.img (replace (?)gb with your RAM size):

fastboot flash boot_b boot-debian-?gb.img # if you set up dual boot with Windows 11 from ARS, you can flash Debian instead of LOS24, since Windows is on slot a and has its own partitions without touching userdata or boot_b*
fastboot flash userdata debian-xun.img
fastboot set_active b
fastboot reboot
*If you flash boot_b in dual-boot, you won't be able to get into recovery (it is needed to switch to slot_a); you must change the slot manually (fastboot --set-active=a) to choose between Windows and Debian.
*Without dual-boot, to get into Recovery: fastboot boot recovery.img

User xun, password xun. Change it immediately via: passwd (and sudo passwd root).

On first boot, about 10 GB of storage is available; fix it with a script (which I haven't made yet) or use:

sudo sh -c 'd=$(findmnt -no SOURCE /); echo u >/proc/sysrq-trigger; sleep 3; tune2fs -f -O ^has_journal $d; e2fsck -fy $d; sleep 20; echo b >/proc/sysrq-trigger'
then
sudo tune2fs -j $(findmnt -no SOURCE /)
sudo reboot
I'm not sure whether this disk problem is only on my device.

If there are touchscreen problems (it may be offset), try this:

echo 'ENV{ID_INPUT_TOUCHSCREEN}=="1", ENV{LIBINPUT_CALIBRATION_MATRIX}="1.0198 0 -0.0185 0 1 0"' | sudo tee /etc/udev/rules.d/99-touch.rules
sudo reboot

If something doesn't work for you, fork this repository (or the ones below) and build it yourself with your own fixes, rootfs, and similar.

The tablet is low-powered, but Linux gives it life as a server for, for example, AdGuard Home, Docker, and similar. Or simply as a simple laptop replacement.

Based on: EngenhariaDPG/linux-redmi-pad-se, Classity-Real/nura_xun, Sype0/pmos-tapas.
The images contain proprietary Xiaomi firmware.

I take no responsibility for your devices, do everything at your own risk!!
