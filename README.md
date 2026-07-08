# LineageOS 18.1 (Android 11) для Samsung Galaxy Tab A7 LTE — `gta4l` (SM-T505)

Готовое дерево для сборки **LineageOS 18.1** на Galaxy Tab A7 LTE (кодовое имя **gta4l**, SoC
Snapdragon 662 / **SM6115 "bengal"**, GPU Adreno 610). Всё, что нужно, чтобы собрать прошивку заново
**без повторного бэкпорта и отладки** — все фиксы уже в этих репозиториях.

> Первая в мире работающая LOS 18.1 для этого устройства. Официально её не существует, потому что в
> LineageOS 18.1 **нет display-HAL для bengal** (появился только в 19.1/20) — и ещё десяток слоёв
> несовместимости A13→A11. Как это обойдено — см. «Playbook» ниже.

---

## Быстрая сборка (с нуля)

```bash
# 1. Окружение сборки AOSP (Ubuntu 22.04): openjdk, repo, git-lfs, зависимости AOSP.
mkdir -p ~/android/lineage18 && cd ~/android/lineage18

# 2. База LineageOS 18.1
repo init -u https://github.com/LineageOS/android.git -b lineage-18.1 --git-lfs

# 3. Наш local_manifest (замени YOURUSER на свой GitHub-логин в snippets/gta4l.xml!)
mkdir -p .repo/local_manifests
cp /path/to/gta4l-los18.1/snippets/gta4l.xml .repo/local_manifests/gta4l.xml

# 4. Синк (база LOS + наши 5 репо) и сборка
repo sync -c -j$(nproc)
source build/envsetup.sh
lunch lineage_gta4l-userdebug
mka bacon           # → out/target/product/gta4l/lineage-18.1-*-gta4l.zip
```

## Репозитории (5 source + этот мета)

| path | repo | что |
|---|---|---|
| `device/samsung/gta4l`        | `android_device_samsung_gta4l`        | дерево устройства (BoardConfig, manifest, RIL-блоб-лист) |
| `device/samsung/gta4l-common` | `android_device_samsung_gta4l-common` | общее дерево (sepolicy, init, vendor.prop, blob-лист) |
| `vendor/samsung/gta4l`        | `android_vendor_samsung_gta4l`        | блобы (device) — **держать private (DMCA)** |
| `vendor/samsung/gta4l-common` | `android_vendor_samsung_gta4l-common` | блобы (common) — **держать private** |
| `kernel/samsung/sm6115`       | `android_kernel_samsung_sm6115`       | ядро 4.19 + патчи (clang, dtbo `-@`) |

Все на ветке **`lineage-18.1`**. Блобы извлечены из стока A11 `SM-T505_SER_T505XXU3BVD8`.

---

## ⚠️ Важно про это устройство (A12 firmware + ARB)

Тестовый планшет стоит на **стоковой Android 12** (TZ `XF.5.1-654142-4`) с **активным anti-rollback**:
**откат прошивки A12→A11 = КИРПИЧ, делать НЕЛЬЗЯ.** Поэтому сборка сделана так, чтобы **A11-блобы
работали на A12-firmware** (прошивочные разделы TZ/modem/ABL при флеше не трогаются). Если твой девайс
на A11 — тоже соберётся/загрузится (блобы родные A11).

### Прошивка (OrangeFox / TWRP)
1. `Install` → `lineage-18.1-*-gta4l.zip` (TZ-ассерт уже принимает и A11, и A12-TZ — см. board-info.txt).
2. **`Wipe → Format Data`** (ввести `yes`) — **обязательно на первую установку.** Иначе BT-приложение
   падает (`SQLITE_CANTOPEN` / `unlabeled` SELinux в /data от грязного /data). Format Data пересоздаёт
   /data с верными метками.
3. `Reboot → System`. Первый boot 5–15 мин.

---

## Playbook: почему 18.1 не собиралась и как починено

Классы проблем ниже переносимы на **любой backport LOS20(A13)→18.1(A11)** на QTI/Snapdragon.

### A. Сборка (device tree / build)
1. **Нет bengal display-HAL в 18.1** → взяты **A11 prebuilt display-блобы** (gralloc4-стек: composer/
   allocator/mapper@4.0, gralloc.bengal, libsdm*, vendor.display.config…), source-сборка display убрана.
2. **Строгие проверки base 18.1**: `.apk` в PRODUCT_COPY_FILES → `-`-префикс (android_app_import);
   VINTF-xml → `-`-префикс (prebuilt_etc_xml).
3. **`opengles.deqp.level` (A12+)** — строка копирования убрана (в 18.1 только vulkan.deqp.level).
4. **VNDK v30** — собирается из исходников (в prebuilts/vndk только v27-29); снапшот-хак + patchelf
   `libutils→libutils-v30` / `libui→libui-v30` УБРАНЫ (A11-на-A11 линкует нативные VNDK-30).
5. **libbase путь**: в A11 `system/core/base` (в A12+ `system/libbase`) → recovery_updater.cpp:
   `LOCAL_HEADER_LIBRARIES := libbase_headers`.

### B. sepolicy (A12+ типы в A11-базе)
6. **odrefresh.te** — тип `odrefresh` A12+, файл удалён.
7. **A12+ property-типы**: `vts_status_prop`, `usb_control_prop`, `surfaceflinger_prop` (+ синтаксис
   `exact enum` в property_contexts) — убраны из device-sepolicy. Проверять ВСЕ `*_prop` против A11-базы
   И `device/qcom/sepolicy_vndr` (soc_id/radio/bluetooth уже там — не дублировать!).
8. **Камера-HAL и default_prop/system_prop**: `get_prop` НЕЛЬЗЯ — neverallow `compatible_property_only`
   (property.te:396, vendor↛core_property_type). Правильно — relabel конкретных пропов в vendor-тип.

### C. Ядро (kernel/samsung/sm6115)
9. **GCC 4.9 «too old»** → `TARGET_KERNEL_CLANG_COMPILE := true` (BoardConfigCommon.mk); в 18.1 дефолт
   false, в LOS20 true. Собирается clang-r383902b (clang-11, максимум в 18.1).
10. **DTC**: НЕ `DTC=`, а **`DTC_EXT=$(pwd)/prebuilts/misc/linux-x86/dtc/dtc`** в
    TARGET_KERNEL_ADDITIONAL_FLAGS. `DTC=` не выставляет DTC_EXT → ядро добавляет `-Wno-simple_bus_reg`,
    а старый dtc 1.4.2 не знает эту проверку → "Unrecognized check name". `DTC_EXT=` и указывает dtc,
    И пропускает те флаги.
11. **DT-overlay (.dtbo)** `generate_fixups` assert: QTI-overlay'и (`fragment+target=<0xffffffff>` без
    `/plugin/;`) требуют fixup-режим. Добавлен **`DTC_FLAGS += -@`** в scripts/Makefile.lib (QTI-dtc по
    `-@` генерит __fixups__/__symbols__). NB: собственный upstream scripts/dtc по `-@` даёт только
    symbols — потому и используется QTI-prebuilt dtc через DTC_EXT.

### D. HAL / блобы (метод: `CANNOT LINK`/`Failed to link` → readelf DT_NEEDED → добить зависимость)
12. **audio HAL**: device-форк был A13-сток (`COMMON_TYPES_FILE_VERSION` — A12+ макросы, в A11
    VersionMacro.h только FILE_VERSION). Заменён на **стоковый A11 `android.hardware.audio@6.0-impl`**
    (форк-Android.bp отключён; Samsung-логика звука — в vendor-блобе audio.primary.*.so).
13. **RIL** (3 слоя): (а) AOSP libril без символа `rilc_configure_thread_pool` → Samsung `libril.so`
    блоб; (б) отсутствовала `liblqe.so` (нужна libsec-ril) → rild exit 1 → добавлена;
    (в) vintf-manifest объявлял `IRadio@1.5`, Samsung rild отдаёт **@1.4** → com.android.phone виснет
    в getService(@1.5), phoneId=-1 → manifest **@1.5→@1.4**.
14. **Bluetooth**: HAL читает NON-persist `vendor.qcom.bluetooth.soc`, был только `persist.` → дефолт
    "pronto" → /dev/smd3 (нет на bengal) → Controller not ready. Фикс: `vendor.qcom.bluetooth.soc=cherokee`
    в vendor.prop.
15. **Камера**: `cameraserver` **32-битный** → его in-process gralloc dlopen'ит **32-бит**
    `libcamxexternalformatutils.so` за `CamxFormatUtil_GetStrideInBytes`; в блобах был только lib64 →
    "Failed to link" → буферы не считаются → камера не открывается. Добавлен `vendor/lib/libcamxexternalformatutils.so`.
    (Сенсоры пробятся нормально; GPIO-65-конфликт afc↔cam-sensor3 в логах — фантомный сенсор3, шум.)

### E. Firmware-mismatch (A11-блобы на A12-firmware, ARB-устройство)
16. **TZ-ассерт** (releasetools.py verify_trustzone, читает XBL `by-name/tz`, маркер
    `QC_IMAGE_VERSION_STRING=TZ.`, ПРЕФИКСНОЕ сравнение): `board-info.txt` →
    `require version-trustzone=XF.5.1-654142-4|XF.5.1-01015-1` (A12 устройства + A11 запас).
17. **vaultkeeper** (Samsung Knox security-TA): A11 vaultkeeperd отвергнут A12-TZ (`Error TA side -10004`)
    → бесконечный крэш-цикл → `updatable_crashing` («краш перед рабочим столом»). Не чинится (ARB).
    **ОТКЛЮЧЁН** — не ставим `vaultkeeper_common.rc` + vintf-фрагмент (в proprietary-files закомментировано).

---

## Статус функций
✅ дисплей, тач, WiFi, аудио, сенсоры (акс/гиро/магнит/свет), **Bluetooth**, **RIL/SIM/IMEI/сеть**,
**камера** (обе; camera2 **LEVEL_3** — RAW/MANUAL_SENSOR/reprocessing), GPS-HAL, вибро, зарядка, **zram 2ГБ**.

**Косметика (не влияет):** опц. LineageOS `trust IUsbRestrict` не реализован; безвредные denial'ы камеры
(`service.camera.client`, system_prop — камера стримит).

## Хост-сборки (Ubuntu 22.04)
- **Отключи `systemd-oomd`** (`systemctl disable --now systemd-oomd` + `mask`): он убивает тяжёлую
  сборку (`mka`, clang -j) по ложному PSI-давлению 50%, снося весь terminal-scope.
- Своп для сборки: 16-24 ГБ (у нас 4→20 ГБ).

## Credits
Backport и отладка: serj + Claude (Opus 4.8). База: LineageOS. Блобы: Samsung/Qualcomm (проприетарно).
