# LineageOS 18.1 build — Galaxy Tab A7 10.4 (SM-T505 / SM-T500)

**[Русский](#русский) · [English](#english)** · Готовые сборки / ROMs: [gta4l-gta4lwifi-roms](https://github.com/dolbaras/gta4l-gta4lwifi-roms)

---

## Русский

Всё для сборки LineageOS 18.1 (Android 11) для Galaxy Tab A7 10.4: **SM-T505** (LTE, gta4l) и **SM-T500** (Wi-Fi, gta4lwifi). Манифест репозиториев устройства, патчи платформы и инструкция.

**Статус:** проект завершён, выпуск 2026-12-18 — финальный. Исходники и инструкции остаются открытыми.

### Сборка
```bash
git clone https://github.com/dolbaras/gta4l-los18.1
mkdir los18 && cd los18
repo init -u https://github.com/LineageOS/android.git -b lineage-18.1 --git-lfs
mkdir -p .repo/local_manifests && cp ../gta4l-los18.1/snippets/gta4l.xml .repo/local_manifests/
repo sync -c -j$(nproc)
../gta4l-los18.1/apply-patches.sh .
source build/envsetup.sh
lunch lineage_gta4l-user                 # SM-T500: lineage_gta4lwifi-user
mka bacon
```
Готовый zip — в `out/target/product/<устройство>/`.

### Репозитории (ветка `lineage-18.1`)
| Репозиторий | Содержимое |
|---|---|
| [android_device_samsung_gta4l](https://github.com/dolbaras/android_device_samsung_gta4l) | дерево SM-T505 |
| [android_device_samsung_gta4lwifi](https://github.com/dolbaras/android_device_samsung_gta4lwifi) | дерево SM-T500 |
| [android_device_samsung_gta4l-common](https://github.com/dolbaras/android_device_samsung_gta4l-common) | общее дерево, Dolby Atmos |
| [android_vendor_samsung_gta4l](https://github.com/dolbaras/android_vendor_samsung_gta4l), [-common](https://github.com/dolbaras/android_vendor_samsung_gta4l-common), [gta4lwifi](https://github.com/dolbaras/android_vendor_samsung_gta4lwifi) | проприетарные файлы |
| [android_kernel_samsung_sm6115](https://github.com/dolbaras/android_kernel_samsung_sm6115) | ядро |

### Патчи платформы (`patches/`)
| Патч | Что исправляет |
|---|---|
| `system_vold` | после захода в рекавери Android 12 восстанавливает метки каталогов пользователя (Bluetooth, профили ART) |
| `hardware_qcom-caf_sm8250_media` | кодек записи экрана получает некэшируемые буферы: вдвое меньше нагрузка на процессор |
| `frameworks_base` | запись экрана в разрешении, которое поддерживает кодек |
| `external_perfetto` | трассировка не падает на событии f2fs с полем-массивом |

### Что адаптировано под Android 11
Дисплей, модем, Bluetooth и камера — модули стоковой прошивки Android 11; ядро собирается clang и dtc; политика SELinux без типов Android 12; звук через стоковый HAL `@6.0`. Рассчитано на устройство с последней официальной прошивкой Android 12.

---

## English

Everything to build LineageOS 18.1 (Android 11) for the Galaxy Tab A7 10.4: **SM-T505** (LTE, gta4l) and **SM-T500** (Wi-Fi, gta4lwifi). The device repository manifest, platform patches and instructions.

**Status:** the project is finished; the 2026-12-18 release is the final one. Sources and instructions stay available.

### Build
```bash
git clone https://github.com/dolbaras/gta4l-los18.1
mkdir los18 && cd los18
repo init -u https://github.com/LineageOS/android.git -b lineage-18.1 --git-lfs
mkdir -p .repo/local_manifests && cp ../gta4l-los18.1/snippets/gta4l.xml .repo/local_manifests/
repo sync -c -j$(nproc)
../gta4l-los18.1/apply-patches.sh .
source build/envsetup.sh
lunch lineage_gta4l-user                 # SM-T500: lineage_gta4lwifi-user
mka bacon
```
The zip is in `out/target/product/<device>/`.

### Repositories (branch `lineage-18.1`)
| Repository | Contents |
|---|---|
| [android_device_samsung_gta4l](https://github.com/dolbaras/android_device_samsung_gta4l) | SM-T505 device tree |
| [android_device_samsung_gta4lwifi](https://github.com/dolbaras/android_device_samsung_gta4lwifi) | SM-T500 device tree |
| [android_device_samsung_gta4l-common](https://github.com/dolbaras/android_device_samsung_gta4l-common) | common tree, Dolby Atmos |
| [android_vendor_samsung_gta4l](https://github.com/dolbaras/android_vendor_samsung_gta4l), [-common](https://github.com/dolbaras/android_vendor_samsung_gta4l-common), [gta4lwifi](https://github.com/dolbaras/android_vendor_samsung_gta4lwifi) | proprietary files |
| [android_kernel_samsung_sm6115](https://github.com/dolbaras/android_kernel_samsung_sm6115) | kernel |

### Platform patches (`patches/`)
| Patch | Fixes |
|---|---|
| `system_vold` | after a recovery visit, restores the user directory labels Android 12 changed (Bluetooth, ART profiles) |
| `hardware_qcom-caf_sm8250_media` | the screen recording encoder gets uncached buffers: half the CPU load |
| `frameworks_base` | screen recording at a resolution the encoder supports |
| `external_perfetto` | tracing no longer aborts on an f2fs event with an array field |

### Android 11 adaptation
Display, modem, Bluetooth and camera use the stock Android 11 modules; the kernel is built with clang and dtc; the SELinux policy has no Android 12 types; audio goes through the stock `@6.0` HAL. Meant for a device on the latest official Android 12 firmware.
