[Русский](#ru) · [English](#en)

<a id="ru"></a>
# Debian 13 + GNOME для Redmi Pad SE (xun)

**Проверялось только на 8 ГБ ОЗУ. Образы для 4 и 6 ГБ ОЗУ не тестировались.**

**Прошивка стирает все данные. Нужен разблокированный загрузчик.**

## Установка

Распакуйте `debian-xun.img.xz` (7-Zip). Вместо `8gb` берите образ под ваш объём ОЗУ.

```
fastboot flash boot_b boot-debian-8gb.img
fastboot erase userdata
fastboot flash userdata debian-xun.img
fastboot set_active b
fastboot reboot
```

**Дуалбут с Windows 11 от ARS:** вместо LOS24 можно прошить Debian, так как Windows стоит на слоте a и имеет свои разделы. Заранее сделайте копию важных данных.

- Если прошить `boot_b` при дуалбуте, **в recovery попасть не выйдет** (оно нужно для переключения на слот a). Меняйте слот вручную: `fastboot --set-active=a` (Windows) или `fastboot --set-active=b` (Debian).
- Без дуалбута в recovery можно попасть так: `fastboot boot recovery.img`

Пользователь `xun`, пароль `xun`. **Сразу смените:** `passwd` (и `sudo passwd root`).
SSH по паролю работает только через USB.

## Расширение диска

При первом запуске доступно около 10 ГБ. Подключитесь к Wi-Fi и выполните в терминале:

```
curl -fLO https://raw.githubusercontent.com/kitaiskyej/xun-linux-debian-4-6-8/main/fixes.sh
sudo sh fixes.sh
```

## Если смещён тач

```
echo 'ENV{ID_INPUT_TOUCHSCREEN}=="1", ENV{LIBINPUT_CALIBRATION_MATRIX}="1.0198 0 -0.0185 0 1 0"' | sudo tee /etc/udev/rules.d/99-touch.rules
sudo reboot
```

## Что пока не работает

- Динамики: играют только два из четырёх.
- Зарядка через хаб.
- Камеры и датчики (автоповорот).
- Хаб может не оживать после сна.
- список не полный! 

Если что-то не работает, сделайте форк этого репозитория (или тех, что ниже) и соберите со своими правками.

Планшет маломощен, но Linux даёт ему жизнь как серверу (AdGuard Home, Docker и подобное) или как **простой** замене ноутбуку.

**Я не беру ответственность за ваши устройства, делайте на свой страх и риск!**

---

<a id="en"></a>
# Debian 13 + GNOME for Redmi Pad SE (xun)

**Tested only on 8 GB RAM. Images for 4 and 6 GB RAM were not tested.**

**Flashing erases all data. An unlocked bootloader is required.**

## Installation

Extract `debian-xun.img.xz` (7-Zip). Replace `8gb` with the image for your RAM size.

```
fastboot flash boot_b boot-debian-8gb.img
fastboot erase userdata
fastboot flash userdata debian-xun.img
fastboot set_active b
fastboot reboot
```

**Dual boot with Windows 11 from ARS:** you can flash Debian instead of LOS24, since Windows is on slot a and has its own partitions. Back up important data first.

- If you flash `boot_b` in dual boot, **you won't be able to get into recovery** (it is needed to switch to slot a). Change the slot manually: `fastboot --set-active=a` (Windows) or `fastboot --set-active=b` (Debian).
- Without dual boot, you can get into recovery with `fastboot boot recovery.img`

User `xun`, password `xun`. **Change it immediately:** `passwd` (and `sudo passwd root`).
SSH password login works over USB only.

## Expanding the disk

About 10 GB is available on first boot. Connect to Wi-Fi and run in a terminal:

```
curl -fLO https://raw.githubusercontent.com/kitaiskyej/xun-linux-debian-4-6-8/main/fixes.sh
sudo sh fixes.sh
```

## If the touchscreen is offset

```
echo 'ENV{ID_INPUT_TOUCHSCREEN}=="1", ENV{LIBINPUT_CALIBRATION_MATRIX}="1.0198 0 -0.0185 0 1 0"' | sudo tee /etc/udev/rules.d/99-touch.rules
sudo reboot
```

## Not working yet

- Speakers: only two of the four play.
- Charging through a hub.
- Cameras and sensors (auto-rotation).
- The hub may not come back after sleep.
- list is not full! 

If something doesn't work for you, fork this repository (or the ones below) and build it with your own fixes.

The tablet is low-powered, but Linux gives it a new life as a server (AdGuard Home, Docker and the like) or as a **simple** laptop replacement.

**I take no responsibility for your devices, do everything at your own risk!**

---

Основа / Based on: [EngenhariaDPG/linux-redmi-pad-se](https://github.com/EngenhariaDPG/linux-redmi-pad-se), [Classity-Real/nura_xun](https://github.com/Classity-Real/nura_xun), [Sype0/pmos-tapas](https://github.com/Sype0/pmos-tapas).

Образы содержат закрытые прошивки Xiaomi. / The images contain proprietary Xiaomi firmware.
