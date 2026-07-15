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
source build/envsetup.sh && lunch lineage_gta4l-userdebug && mka bacon
```
Готовый zip — в `out/target/product/gta4l/`.

### Репозитории (ветка `lineage-18.1`)
- `android_device_samsung_gta4l`, `..._gta4l-common` — конфиг устройства
- `android_vendor_samsung_gta4l`, `..._gta4l-common` — блобы (private)
- `android_kernel_samsung_sm6115` — ядро

### Особенности сборки
- **Dolby Atmos** — рабочий (DAP FULL). Рецепт публичный (`gta4l-common/dolby/`), а сами Dolby-блобы (`dolby/vendor/`, `dolby/priv-app/`) проприетарные и в приватном vendor-репо: положи их локально по путям из `dolby/dolby.mk`. Стоковые `libswdap`/`dax-default` убраны из vendor-copy-листа, чтобы не перекрывали пакет.
- **System Tweaks** — приложение для смены разрешения рендера и записи экрана на лету (900/1080/1200p), по умолчанию — родное.

### Что адаптировано под A11 (кратко)
display-HAL и RIL/BT/камера-блобы из стока A11; ядро на clang + dtc (DTC_EXT, dtbo `-@`); sepolicy без A12+ типов; audio через стоковый `@6.0-impl`. Рассчитано на устройство с последней официальной прошивкой.

### Готовые сборки
[github.com/dolbaras/gta4l-gta4lwifi-roms](https://github.com/dolbaras/gta4l-gta4lwifi-roms)

---

## English

Ready-to-build tree for LineageOS 18.1 on the Galaxy Tab A7 LTE. All fixes are already in the repos — rebuilding needs no manual patching.

### Build
```bash
repo init -u https://github.com/LineageOS/android.git -b lineage-18.1 --git-lfs
mkdir -p .repo/local_manifests
cp snippets/gta4l.xml .repo/local_manifests/    # set your GitHub user instead of YOURUSER
repo sync -c -j$(nproc)
source build/envsetup.sh && lunch lineage_gta4l-userdebug && mka bacon
```
Output zip in `out/target/product/gta4l/`.

### Repos (branch `lineage-18.1`)
- `android_device_samsung_gta4l`, `..._gta4l-common` — device config
- `android_vendor_samsung_gta4l`, `..._gta4l-common` — blobs (private)
- `android_kernel_samsung_sm6115` — kernel

### Build notes
- **Dolby Atmos** — working (DAP FULL). The recipe is public (`gta4l-common/dolby/`); the Dolby blobs themselves (`dolby/vendor/`, `dolby/priv-app/`) are proprietary and live in the private vendor repo — drop them locally at the paths listed in `dolby/dolby.mk`. Stock `libswdap`/`dax-default` are removed from the vendor copy list so they don't shadow the package.
- **System Tweaks** — app to change render + screen-record resolution on the fly (900/1080/1200p), native by default.

### A11 adaptation (short)
A11 stock display-HAL and RIL/BT/camera blobs; kernel built with clang + dtc (DTC_EXT, dtbo `-@`); sepolicy cleaned of A12+ types; audio via stock `@6.0-impl`. Meant for a device on the latest official firmware.

### Prebuilt ROMs
[github.com/dolbaras/gta4l-gta4lwifi-roms](https://github.com/dolbaras/gta4l-gta4lwifi-roms)
