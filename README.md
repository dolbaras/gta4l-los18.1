# LineageOS 18.1 (Android 11) — gta4l (SM-T505)

🇷🇺 Готовое дерево для сборки LineageOS 18.1 на Galaxy Tab A7 LTE. Все правки уже в репозиториях —
пересборка не требует ручных фиксов.
🇬🇧 Ready-to-build tree for LineageOS 18.1 on the Galaxy Tab A7 LTE. All fixes are already in the repos —
rebuilding needs no manual patching.

## Сборка / Build
```bash
repo init -u https://github.com/LineageOS/android.git -b lineage-18.1 --git-lfs
mkdir -p .repo/local_manifests
cp snippets/gta4l.xml .repo/local_manifests/    # замени YOURUSER на свой логин / set your GitHub user
repo sync -c -j$(nproc)
source build/envsetup.sh && lunch lineage_gta4l-userdebug && mka bacon
```
Готовый zip: `out/target/product/gta4l/`. / Output zip in `out/target/product/gta4l/`.

## Репозитории / Repos (ветка / branch `lineage-18.1`)
- `android_device_samsung_gta4l`, `android_device_samsung_gta4l-common` — конфиг устройства / device config
- `android_vendor_samsung_gta4l`, `android_vendor_samsung_gta4l-common` — блобы / blobs (private)
- `android_kernel_samsung_sm6115` — ядро / kernel

## Что адаптировано под A11 / A11 adaptation (кратко / short)
🇷🇺 display-HAL и RIL/BT/камера-блобы из стока A11; сборка ядра на clang + dtc (DTC_EXT, dtbo `-@`);
sepolicy почищен от A12+ типов; audio через стоковый `@6.0-impl`. Прошивка рассчитана на устройство с
последней официальной прошивкой.
🇬🇧 A11 stock display-HAL and RIL/BT/camera blobs; kernel built with clang + dtc (DTC_EXT, dtbo `-@`);
sepolicy cleaned of A12+ types; audio via stock `@6.0-impl`. Meant for a device on the latest official firmware.

## Готовые сборки / Prebuilt ROMs
[github.com/dolbaras/gta4l-roms](https://github.com/dolbaras/gta4l-roms)
