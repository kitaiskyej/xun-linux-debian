# Debian 13 + GNOME для Redmi Pad SE (xun) — экспериментально

Проверено только на 8 ГБ. Образы для 4 и 6 ГБ **не тестировались**.
Прошивка стирает все данные. Нужен разблокированный загрузчик.

Сборка: Actions → Build Debian for xun. Результат появится в черновике Releases.

Распакуйте `debian-xun.img.xz` (7-Zip), затем (вместо 8gb — ваш объём ОЗУ):

    fastboot flash boot_b boot-debian-8gb.img
    fastboot flash userdata debian-xun.img
    fastboot set_active b
    fastboot reboot

Пользователь `xun`, пароль `xun`. **Сразу смените: `passwd`** (и `sudo passwd root`).

Основа: EngenhariaDPG/linux-redmi-pad-se, Classity-Real/nura_xun, Sype0/pmos-tapas.
Образы содержат закрытые прошивки Xiaomi.
