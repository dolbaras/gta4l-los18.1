# LineageOS 18.1 (Android 11) — gta4l (SM-T505)

**[Русский](#русский) · [English](#english)**

---

## Русский

Готовое дерево для сборки LineageOS 18.1 на Galaxy Tab A7 LTE. Все правки уже в репозиториях — пересборка не требует ручных фиксов.

### Сборка
```bash
repo init -u https://github.com/LineageOS/android.git -b lineage-18.1 --git-lfs
mkdir -p .repo/local_manifests
cp snippets/gta4l.xml .repo/local_manifests/    # замени YOURUSER на свой логин
repo sync -c -j$(nproc)
for f in patches/*.patch; do d=$(basename $f .patch | tr _ /); git -C $d apply "$PWD/$f"; done   # платформенные правки / platform patches
source build/envsetup.sh && lunch lineage_gta4l-userdebug && mka bacon
```
Готовый zip — в `out/target/product/gta4l/`.

### Репозитории (ветка `lineage-18.1`)
- `android_device_samsung_gta4l`, `..._gta4l-common` — конфиг устройства
- `android_vendor_samsung_gta4l`, `..._gta4l-common` — блобы (private)
- `android_kernel_samsung_sm6115` — ядро

### Что адаптировано под A11 (кратко)
display-HAL и RIL/BT/камера-блобы из стока A11; ядро на clang + dtc (DTC_EXT, dtbo `-@`); sepolicy без A12+ типов; audio через стоковый `@6.0-impl`. Рассчитано на устройство с последней официальной прошивкой.

### Готовые сборки
[github.com/dolbaras/gta4l-roms](https://github.com/dolbaras/gta4l-roms)

---

## English

Ready-to-build tree for LineageOS 18.1 on the Galaxy Tab A7 LTE. All fixes are already in the repos — rebuilding needs no manual patching.

### Build
```bash
repo init -u https://github.com/LineageOS/android.git -b lineage-18.1 --git-lfs
mkdir -p .repo/local_manifests
cp snippets/gta4l.xml .repo/local_manifests/    # set your GitHub user instead of YOURUSER
repo sync -c -j$(nproc)
for f in patches/*.patch; do d=$(basename $f .patch | tr _ /); git -C $d apply "$PWD/$f"; done   # платформенные правки / platform patches
source build/envsetup.sh && lunch lineage_gta4l-userdebug && mka bacon
```
Output zip in `out/target/product/gta4l/`.

### Repos (branch `lineage-18.1`)
- `android_device_samsung_gta4l`, `..._gta4l-common` — device config
- `android_vendor_samsung_gta4l`, `..._gta4l-common` — blobs (private)
- `android_kernel_samsung_sm6115` — kernel

### A11 adaptation (short)
A11 stock display-HAL and RIL/BT/camera blobs; kernel built with clang + dtc (DTC_EXT, dtbo `-@`); sepolicy cleaned of A12+ types; audio via stock `@6.0-impl`. Meant for a device on the latest official firmware.

### Prebuilt ROMs
[github.com/dolbaras/gta4l-roms](https://github.com/dolbaras/gta4l-roms)
