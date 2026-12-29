# OxygenOS 16 (`CPH2621_16.0.5.1301(EX01)`) → Redmi Y3 (`onclite`) — `PATCH_MANIFEST.md`

> **Audited:** `2026-12-21` (phone `d1d5d382` + tablet workspace parity verified 1:1 via SHA-256)
> **Target:** `onclite` (`msm8953` / Snapdragon 632, Adreno 506, `720×1520` @ `320 DPI`, 3 GB RAM, kernel `4.9.337-perf-g85afc68f4e12`, LineageOS 23.2 vendor, repartitioned 5 GB `/system`, A-only)
> **Root Manager on device:** APatch (`11456:APatch`), module dir `/data/adb/modules/onclite_oos16_fixes/` (`v3.1`, `versionCode=13`)
> **ROM Repo HEAD:** `c3067b0` (`main`) — `onclite-oos16-port/`
> **Free Space on device:** `/system` = `24M` free (`4.2G` used), `/data` = `18G` free (`2.6G` used), `/metadata` = `73M` free (`6.4M` used)

---

## 1. Pre-Boot / Recovery Flashable Patches (Baked Into Base System)

All saved under the session scratch dir (`/data/data/com.termux/files/home/.gemini/antigravity-cli/brain/6de8e358-e235-4085-bf38-fb8626548bbc/scratch/`):

| Artifact | Size | SHA-256 | Purpose |
|---|---|---|---|
| `apex_patch/OOS16_CPH2621_onclite_EXT4_APEX_patch.zip` | `161M` | `48101c224bab99b2ac76fb20463eaa60c98906d4552c620d832da4a9bea4c1d5` | Converts 7 EROFS APEXes (`i18n`, `runtime`, `virt`, `crashrecovery`, `profiling`, `compos`, `vndk.v34`) to journal-less EXT4 for kernel `4.9.337` (`+73.23 MiB` delta). |
| `patch32/OOS16_CPH2621_onclite_32BIT_HAL_patch.zip` | `15M` | `f829b797b993279580bc6a6b9530135b083fc938763b19fbe306110f3a04bdbd` | Closure C 32-bit vendor HAL support: EXT4 `com.android.runtime.apex` (`12.78 MiB`, `f3613063a5d5...`), `/system/bin/linker` symlink + 4 bootstrap libs + 3 i18n libs + 116 `/system/lib` libs (keeps `com.android.virt.apex` untouched). Also restores `init.qcom.rc`, `manifest.xml`, and original `audioserver`. |
| `sysns_fix/OOS16_CPH2621_onclite_32BIT_SYSNS_fix.zip` | `4.4M` | `b3f1b74002043b870d775a93a3c002524c5191c4d35efe7edf65c47b5c39a49a` | Adds 64 missing 32-bit libs (`9.17 MiB`) for Treble `system` namespace (`Missing in SYSTEM namespace (0)`). Workflow: `.github/workflows/build-32bit-sysns-fix.yml` (commit `c3067b0`). |

---

## 2. Live Partition Edits (Verified on Device)

| Target Path on Device | Size | SHA-256 (Live) | Tablet Backup / Source | Purpose |
|---|---|---|---|---|
| `/system/lib64/libnetd_updatable_onclite.so` | `103,160 B` | `207357159728fc1b0783d88b88c88e9a63b5baa6419207b13d45d528a06997bc` | `bpf_audit/libnetd_updatable_onclite.so` | Patched `0x9764` to stop `netd` `SIGABRT` cycles on kernel `4.9.337`. |
| `/apex/com.android.tethering/etc/bpf/mainline/netd.o` (bind-mounted via `init.rc`) | `460,272 B` | `5dd2c1d7b6c4836e37e30301bdea20730e16b7ebe69fe4cb4540afebf0e36cc2` | `bpf_audit/netd_onclite.o` | Kernel `4.9.337`-compatible BPF `netd.o` (clears `local_net_access` crash). |
| `/system/bin/netbpfload` (unused backup on tablet) | `102,400 B` | `df39f99add11edce891fa0ade65e5d64e1eb10b298aa5517e97bad56b760f803` | `bpf_audit/netbpfload_onclite` | Patched `netbpfload` artifact archived on tablet. |
| `/system/bin/audioserver` | `2,752,544 B` | `5305e169a86c21fef39701d397d43f5586b7f586a3af9cb3dd3dc2072fc4cf8d` | `audio_audit/audioserver` | **Restored original** after Closure C 32-bit HALs came up cleanly. |
| `/system/system_ext/priv-app/com.qualcomm.location/com.qualcomm.location.apk.disabled` | `840,094 B` | *(renamed `.apk` → `.apk.disabled`)* | Remove/rename in `03_debloat.sh` | Fixes uncaught Binder NPE `FlpServiceProviderIDLClient.updateXtraThrottle` causing ~50–60s `system_server` soft-reboot loop. |
| `/system/etc/init/hw/init.rc` | — | `13c8078da632b36379cab58f462735cacc07eb7b3029d424d733aa91b4befb7b` | `/metadata/init.rc.pre_*.bak` | Holds `netd_onclite.o` bind mount (strip any temporary `boot_logcat` debug hooks when baking final ROM). |
| `/vendor/etc/init/hw/init.qcom.rc` | — | `df46b0f6d4ecf512dcb0f4e12cdd3fc787d55ff64db2de5e1aecfb9f84849717` | `/metadata/init.qcom.rc.bak` | Restored original. |
| `/vendor/etc/vintf/manifest.xml` | — | `f9b12252b0a4d786273156b3a53e541b35899138c97f050f70219bae0966a3c5` | `/metadata/manifest.xml.bak` | Restored original. |

### One-Time `/data` & FRP Bring-Up Fixes (Not Needed in Clean ROM Flash)
- **Setup Wizard / FRP bypass (recovery ABX edits):** `device_provisioned=1`, `user_setup_complete=1`, `secure_frp_mode=0`, `frp_suw_enabled=0`; backed up `/dev/block/mmcblk0p7` (`65,536 B`) to `/metadata/frp_mmcblk0p7.bak` and zeroed `mmcblk0p7`.
- **Stale `fscrypt` `E` flag & keystore/spblob reset:** Replaced `/data/system_de/0` (`0770`) + `spblob/` (`0700`) and reset `locksettings.db*`, `spblob/*`, and `/data/misc/keystore/persistent.sqlite*` together so user 0 synthetic password re-initialized cleanly.

---

## 3. Systemless Module — `/data/adb/modules/onclite_oos16_fixes/` (`v3.1`, `versionCode=13`)

All **11 files** verified **1:1 identical (SHA-256)** between phone and tablet mirror (`scratch/onclite_oos16_fixes/`):

| Relative Path | Size | Mode:UID:GID | SELinux Context | SHA-256 | Role / Version |
|---|---:|---|---|---|---|
| `module.prop` | `517 B` | `644:0:0` | `u:object_r:system_file:s0` | `c59b10618d466eac11c2d4345fa9ae23b15a91e0fbcd2de33dec0b2556610b0c` | Module metadata (`v3.1`, `versionCode=13`). |
| `oplus_hal_stub` | `8,760 B` | `755:0:0` | `u:object_r:system_file:s0` | `d7bcfd7d0bed965eadd8b573754b9aaee23d6e62fd9047f1ca75df39de7531f8` | **`v2.5` (updated):** Tiny ARM64 `libbinder_ndk.so` daemon (`~3.9 MB` RSS). Returns `STATUS_UNKNOWN_TRANSACTION` (`-74`) in 0 ms for `IOplusProject/default` and `IPerformance/default`, and registers `ocenter` with exact descriptor **`"com.oplus.ocenter.api.IOCenter"`** returning `STATUS_OK` (`0`) + two `int32_t(0)` (`EX_NONE`, default return value `0`) — fixes `system_server` `oplus.io` `IllegalArgumentException` in `IOCenter$Stub$Proxy.registerEventSubscriber` ← `OplusWmBlackDetector`. Source: `patches/stub_daemon/oplus_hal_stub.c`. |
| `post-fs-data.sh` | `1,809 B` | `755:0:0` | `u:object_r:system_file:s0` | `268f1721be40ba9b2dde8c2e3bb76efe17d4378ec5c4b05b4f096cefb1361d53` | Early `resetprop` overrides (incl. `a2dp_offload` disabled) + bind-mounts empty `android.hardware.thread_network.xml` and cleaned `manifest.xml`. |
| `service.sh` | `6,438 B` | `755:0:0` | `u:object_r:system_file:s0` | `3a87a784440b8f4e9f1dcbbeba732ecbb1c22a3558ee5dd77baa6c99bd22a78c` | **`v2.3`–`v2.8` (updated):** Starts `oplus_hal_stub` when `servicemanager` is up; persists Power menu & charging-limit popup suppression settings; **enables `system_material_blur_enable=1`** (static/material blur with real-time GPU blur props OFF); **enables DT2W** (`echo 1 > /sys/android_touch/wakeup_gesture_enable`); **disables only `com.oplus.gesture/.receiver.OplusGestureReceiver` and `com.oplus.gesture/.server.ScreenOffGestureService`** (keeping Gestures & motions menu working while stopping pre-unlock CE-storage crash loops); zero-subshell 60 Hz `1..255` brightness bridge with **perceptual `map_bl()` curve** (`0.25*linear + 0.75*quadratic`, ≈ γ `1.8`), **pre-sleep `dim_bl()` (`DIM_BL=12` on `policy:2` / `->dim,`)**, and dim-safe wake restore. Native ROM copy: `patches/native/onclite_boot_fixes.sh` (`5,488 B`, SHA-256 `868799fff3fbe485b5d1a61db82173b3a16b7a4e89e8ec9acb1b72af5c07f249`). |
| `system.prop` | `681 B` | `644:0:0` | `u:object_r:system_file:s0` | `d53e16aae1da00405114d67cb13983d60bdecfaabb4e1de72232f7eb963dce11` | Brightness/display, BT/A2DP non-offload flags, and `ro.mediaserver.64b.enable=true`. |
| `system/my_product/etc/audio_policy_configuration.xml` | `38,099 B` | `644:0:0` | `u:object_r:system_file:s0` | `b7a0e9c768d01672081128f6e50c89495cb31df0af68db52ec43bc0c6cfc356c` | **`v3.0`:** Strips A2DP offload ports/routes from `<module name="primary">` and replaces `<module name="bluetooth_qti">` with `<xi:include href="/vendor/etc/bluetooth_audio_policy_configuration_7_0.xml"/>` (fixes `audio_hw_primary: A2DP profile is not ready`). Orig: `scratch/mod_v30/my_product_apc.xml`. |
| `system/my_product/etc/extension/com.oplus.app-features.xml` | `1,566 B` | `644:0:0` | `u:object_r:system_file:s0` | `b522fde995fd4a48e4b7fc7333b04605b5ebfc27dd075ffae488979026af0bc9` | Sets `com.oplus.wallpapers.wallpaper_blur` `int:0` → `int:1` (static/wallpaper blur enabled while real-time GPU blur props remain OFF). |
| `system/my_product/etc/extension/feature_com.android.systemui.xml` | `433 B` | `644:0:0` | `u:object_r:system_file:s0` | `86b62c6cabb934394942f1b21aad94a496b7215232934f69b760b5d7422bffb2` | Removes `com.android.systemui.disable_volume_blur` and `com.android.systemui.gauss_blur_disabled` to allow static/material blur. |
| `system/my_product/etc/permissions/product.feature.android.xml` | `821 B` | `644:0:0` | `u:object_r:system_file:s0` | `4ee27cf598fa00bd7be1e8b9fad07053772d0db5ffe6a3a1f9e9b81f6000b4f1` | Comments out `oppo.face.closeeye.detect` & `android.hardware.biometrics.face` (stops 1s `face.virtualhal` polling). Orig: `scratch/mod_v2/product.feature.android.xml.orig`. |
| `system/my_stock/etc/permissions/com.oplus.android-features.xml` | `1,484 B` | `644:0:0` | `u:object_r:system_file:s0` | `6a0c75419b5cc6e03cc69adc22cb8e3fe4d43c28e519867bc10644b9201929da` | Comments out `android.hardware.biometrics.face` (2nd declaration). Orig: `scratch/mod_v2/com.oplus.android-features.xml.orig`. |
| `system/product/etc/permissions/com.oplus.camera.unit.sdk_product.xml` | `557 B` | `644:0:0` | `u:object_r:system_file:s0` | `08ed043b4aeeb99c070c1d663d81dec2b8a90787c4eae57637a4f4cb1b175aa7` | **`v3.1`:** Fixed XML declaration (`<?xml`) registering `com.oplus.camera.unit.sdk`, `com.oppo.camera.unit.sdk`, `com.oplus.camera.unit.sdk.adapter`, and `androidx.camera.extensions.impl`. |
| `system/product/framework/com.oplus.camera.unit.sdk.jar` | `4,926,415 B` | `644:0:0` | `u:object_r:system_file:s0` | `f031bf8a7e7bfbe1d4887a13592240d09d3d2f1b35d010f8efec863c94e9906d` | **`v3.1`:** Copied from `/system/my_product/product_overlay/framework/` (no symlink for clean overlayfs/SELinux access). |
| `system/product/framework/com.oplus.camera.unit.sdk.adapter.jar` | `2,968,519 B` | `644:0:0` | `u:object_r:system_file:s0` | `a10e4bf5e78fdea6bd3b250293e8699b32a5da439fc38d20385399cda27050f1` | **`v3.1`:** Copied from `/system/my_product/product_overlay/framework/` (provides `CameraAdapterUtils`). |
| `system/product/overlay/OncliteDisplayOverlay/OncliteDisplayOverlay.apk` | `8,537 B` | `644:0:0` | `u:object_r:system_file:s0` | `6f4acd4aa6c05b1be4abe1b63e02e07bbb9707b62c7a0b6a33ca777418ac054b` | RRO `org.onclite.overlay.display` (`targetPackage="android"`, `priority=999`, `isStatic=true`): `112×56` waterdrop cutout, `64px`/`48px` status bar, `36px` corners, brightness ints `1/255/128/10`. |
| `system/product/overlay/OncliteOplusDisplayOverlay/OncliteOplusDisplayOverlay.apk` | `13,510 B` | `644:0:0` | `u:object_r:system_file:s0` | `57fb0dbefa9b91136aebcafd505f1d44196e51af765f48c723d2106dd6d12329` | **`v2.5`:** RRO `org.onclite.overlay.oplus.display` (`targetPackage="oplus"`, `priority=999`, `isStatic=true`): replaces all 5 `oplus_rc_*` punch-hole & `230×230` corner PNGs with transparent `1×1` PNGs. Build dir: `scratch/mod_v25/oplus_rro/`. |
| `system/system_ext/etc/display_brightness_config_default.xml` | `12,844 B` | `644:0:0` | `u:object_r:system_file:s0` | `e3ce3f23ba2a21059fddf14b70d8adf8175ad7f7ee115a5263dd9fb55feae245` | Linear `1..255` brightness table matching `/sys/class/leds/lcd-backlight/max_brightness=255`. Orig: `scratch/mod_v2/display_brightness_config_default.xml.full`. |
| `systemless_vendor/android.hardware.thread_network.xml` | `133 B` | `644:0:0` | `u:object_r:vendor_configs_file:s0` | `d85f13d48a71a5958b689c15630d097ebc9f8577b967dc642faee6b42569b383` | Empty `<permissions/>` bind-mounted over `/vendor/etc/permissions/android.hardware.thread_network.xml` (stops 1s `IThreadChip` polling). Orig: `scratch/mod_v2/android.hardware.thread_network.xml.orig`. |
| `systemless_vendor/manifest.xml` | `11,619 B` | `644:0:0` | `u:object_r:vendor_configs_file:s0` | `3c06f7f5ce7f6b30cdb337c1db2879bb36ffb1e03c3b130f60132e797adc8c53` | **`v2.9`:** Vendor VINTF manifest with only `vendor.qti.hardware.btconfigstore@1.0` commented out (stops `com.android.bluetooth` `BLE_TURNING_ON` hang waiting for nonexistent `IBTConfigStore`). Orig: `scratch/mod_v2/vendor_manifest.xml.orig`. |

*(Note: `test.jks` signing key for both RRO APKs is saved at `scratch/mod_v2/rro_build/test.jks`.)*

---

## 4. Property Overrides, Settings & Disabled Packages

### Properties (Live & in `system.prop` / `post-fs-data.sh`)
```ini
# Media (fixes media/mediadrm/mediaextractor crash loop & 5s flags_health_check spam)
ro.mediaserver.64b.enable=true

# Brightness & display
sys.oplus.multibrightness=255
sys.oplus.multibrightness.min=1
ro.display.underscreen.lightsensor.support=0
persist.app.brightness.delay=0
ro.oplus.display.rc.size=48,48,48,48

# Bluetooth feature flags (unsupported on SD632/pronto; force software A2DP)
ro.bluetooth.leaudio_offload.supported=false
ro.bluetooth.a2dp_offload.supported=false
bluetooth.leaudio.dual_bidirection_swb.supported=false
persist.bluetooth.leaudio_offload.disabled=true
persist.bluetooth.a2dp_offload.disabled=true
persist.bluetooth.a2dp.lhdc=false
persist.sys.oplus.bt.diagnose_tool_on=false

# Bring-up SELinux (still Permissive; tighten only after AVC policy pass)
ro.boot.selinux=permissive
```

### Settings (Live & Persisted via `service.sh`)
- `global/power_button_long_press=1` (`LONG_PRESS_POWER_GLOBAL_ACTIONS`)
- `system/quick_turn_on_voice_assistant=0` (prevents OOS16 from launching stripped `com.heytap.speechassist/.core.SpeechService`)
- `secure/disable_google_asssist_power_wakeup=1`
- `system/regular_charge_protection_switch_state=1` & `system/regular_charge_protection_open_power_level=80`
- `global/smart_long_charge_protection_guide_open_pop_up=1`, `global/smart_long_charge_protection_guide_open_times=99`, `global/smart_long_charge_protect_guide_open_is_open=1`, `global/smart_long_charge_protection_guide_open_time=4102444800000` (suppresses recurring "Set charging limit to 80%" prompt caused by missing `ICharger` HAL; reversible via `settings delete`, does not affect charging)

### Disabled Packages & Components (`pm list packages -d` / `pm disable`)
- `com.oplus.gesture` — **package ENABLED**; only `com.oplus.gesture/com.oplus.gesture.receiver.OplusGestureReceiver` (`directBootAware="true"` boot receiver) and `com.oplus.gesture/com.oplus.gesture.server.ScreenOffGestureService` (pre-unlock CE-storage crash loop) are disabled (persisted in `service.sh` and `patches/native/onclite_boot_fixes.sh`) so **Settings → Accessibility & convenience → Gestures & motions** works without crashes.
- `com.google.android.devicelockcontroller` — disabled.
- `com.android.nfc` — disabled (no NFC hardware on `onclite`).

---

## 5. On-Device Backups (`/metadata/*.bak`)
- `audioserver.rc.bak` (`4,776 B`)
- `frp_mmcblk0p7.bak` (`65,536 B`)
- `init.qcom.rc.bak` (`24,841 B`)
- `init.rc.pre_diag.bak` (`117,598 B`), `init.rc.pre_netd.bak` (`117,265 B`), `init.rc.pre_netdo.bak` (`118,173 B`)
- `keystore_persistent.sqlite.bak` (`106,496 B`)
- `locksettings.db.pre_fix.bak` (`20,480 B`), `locksettings.db-journal.pre_fix.bak` (`0 B`)
- `manifest.xml.bak` (`11,522 B`)
- `settings_global.xml.pre_frp.bak` (`19,647 B`), `settings_global.xml.pre_suw.bak` (`19,605 B`)
- `settings_secure.xml.pre_frp.bak` (`28,473 B`), `settings_secure.xml.pre_suw.bak` (`28,225 B`)

---

## 6. Verified Working Hardware / Features
- Boot to Home Screen, Quick Settings, notifications, Wi-Fi, RIL (`HSPA+` / IN_SERVICE)
- 60 Hz continuous brightness dragging (`1..255` matching hardware `max_brightness=255`) + dim-safe wake restore (`v2.7`)
- Instant physical Power button sleep/wake (`~100–260 ms`) + working Power/Reboot menu (`v2.5`)
- Waterdrop cutout & transparent corner RROs (`org.onclite.overlay.display` + `org.onclite.overlay.oplus.display`)
- Instant ringtone playback & normal speaker audio (`aw87329` amp)
- 64-bit `mediaserver` (`0` restarting services, `0` `flags_health_check` spam)
- All 3 stubbed Oplus AIDL services `found` (`oplus_hal_stub` `PID 1538`, `~3.9 MB` RSS)
- `face.virtualhal` and `IThreadChip` 1s polling = `0`

---

## 7. Open Items (Pending Fixes)
1. **Bluetooth (`v2.9` + `v3.0`) — FIXED & VERIFIED:** `v2.9` fixed turning ON & connecting (masked missing `vendor.qti.hardware.btconfigstore@1.0` in `systemless_vendor/manifest.xml`). `v3.0` fixed A2DP audio routing by stripping offload ports/routes from `primary`, switching `bluetooth_qti` → `/vendor/etc/bluetooth_audio_policy_configuration_7_0.xml` in `system/my_product/etc/audio_policy_configuration.xml`, and setting `ro.bluetooth.a2dp_offload.supported=false` / `persist.bluetooth.a2dp_offload.disabled=true`.
2. **Status bar charging icon & `"Set charging limit to 80%"` popup (`com.oplus.battery`):**
   - Lockscreen charging animation works (`ACTION_BATTERY_CHANGED`/`PlugType`), but status bar icon stays uncharged because `OplusBatteryService` misses `ICharger` HAL (`BatteryControllerImpl.mCharging=false`, `getIChargerService fail` spam, hardware fields `-1`).
   - **Recurring `"Set charging limit to 80%"` popup (`v2.8` audit proven from `Battery.apk` bytecode):** `v2.8`'s `smart_long_charge_protection_guide_open_*` settings only suppress `Lo7/j;->Q0()` (the *smart* long-charge guide). The actual `"Set charging limit to 80%"` dialog (`0x7f1102aa`, `regular_charge_protect_recommend_alert_title`) is `Lo7/j;->M0()` (`classes2.dex`, `code_off=1483260`), called by `Lo7/j;->e()` → `Lo7/h` → `Lo7/j;->d()` → `Lo7/j;->n0()` → `Lo7/j;->M0()`. It reads `intent.getIntExtra("notifycode", ...)` and checks **only** `Lj5/b;->w()` (`ActivityManager.getCurrentUser() == 0`)—no `Settings` key or `SharedPreferences` flag suppresses it. `Battery.apk` uses `sharedUserId="android.uid.system"`, so it must **not** be blindly re-signed with a non-platform key.
   - **Built LSPosed/Vector module (`OncliteOos16Hooks.apk`, `v1.2`, `versionCode=3`):**
     - Path: `onclite-oos16-port/OncliteOos16Hooks.apk` (`16,850 B`, SHA-256 `d85f900bc6b735284bf66237e784373d30589ed07ddee7d4a2c5d5ba75f72c6e`, signed v3 with `test.jks`, alias `onclite`, source in `onclite-oos16-port/xposed_hook/src/org/onclite/oos16fixes/HookEntry.java`).
     - Scope (`xposed_scope`): `com.oplus.battery`, `com.android.systemui`, `com.oplus.uxdesign`, `com.android.launcher`.
     - Hooks:
       1. `com.oplus.battery` → `o7.j.M0()V` replaced with `XC_MethodReplacement.DO_NOTHING` (verified working: stops `"Set charging limit to 80%"` dialog).
       2. `com.android.systemui` → `OplusAddBatteryStatus.updateIntent(int, Intent)` + `getBatteryCharging()` fallback: sets `batteryCharging = true` whenever `plugged != 0 && status == 2` (feeds OOS16's `ChargeStateModel` → `StatBatteryMeterView` status bar charging bolt).
       3. `com.android.systemui` → `BatteryControllerImpl.onReceive(Context, Intent)` (`afterHookedMethod`): keeps `mCharging = true` for legacy callbacks.
       4. `com.oplus.uxdesign` → `androidx.appcompat.app.i.a(Object)` replaced with `XC_MethodReplacement.DO_NOTHING` (guarded by `isStatic` + `void` return check; fixes R8 dead-cast `ClassCastException` on `id/image_container` in `PersonalCard.d()` when opening Settings → "Home screen, Lock screen & style").
       5. `com.android.launcher` → `OplusMBAStartActivityHelper.checkAppAvailable(Context, String)` returns `true` for `"com.oplus.athena"`, and `KillAppWrapper.clearAllTasksExcept(Context, String, Task[])` calls `ActivityManagerWrapper.getInstance().getRecentTasks(100, 0)` + `removeTask(taskId)` (skipping excepted tasks; **verified working: Recents "Clear all / Close all" fixed without restoring `Athena`**).
3. **Stock `OplusCamera` (`com.oplus.camera`) — SKIP (requires OnePlus `/odm` camera stack):** All 4 camera sensors (`0–3`) register cleanly in `dumpsys media.camera`, and `v3.1` successfully registered all 4 SDK libraries (`com.oplus.camera.unit.sdk`, `com.oppo.camera.unit.sdk`, `com.oplus.camera.unit.sdk.adapter`, `androidx.camera.extensions.impl`). However, `OplusCamera` v6.020 crashes in `FeatureManager.e()` (`NullPointerException`) after missing OnePlus-only `/odm` dependencies (`libOplusStringJNI.so`, `libAPSClient-alog-jni.so`, `/odm/etc/camera/config/oplus_camera_config`, and `Urcc` HAL). Use **GCam / Open Camera (Camera2)** instead.
4. **AudioX effect spam (FIXED — Bug #3):** Stripped `my_product:app/AudioEffectCenter`, removed `my_product/etc/permissions/oplus.product.features_audiox.xml`, and deleted `ro.oplus.audio.effect.type=audiox` from `my_product/build.prop` (`com.oplus.persist.multimedia` / `AEC.AudioxService` UUID `41f6c0f4-5d8f-11ec-bf63-0242ac130002` `createEffect() error -2`).
5. **`.qtidataservices`:** One harmless `IllegalArgumentException: NetworkCallback was not registered` in `DataCallAgent`.
6. **SELinux enforcing pass:** Currently `Permissive`; top AVCs include `atlasservice -> sysfs_kgsl_snapshot`, `hal_graphics_composer_default -> sysfs (fb0/idle_time)`, `*_app -> vendor_system_prop`, `mediaserver -> hal_perf_default`.
7. **Vendor/ROM minor cosmetic:** `vendor.light-default` float rounding occasionally lands `sysfs` at `val - 1` (`254`/`138`, ~99.6% indistinguishable).

---

## 8. `my_*` Partition & Stranded Path Audit (Non-Dynamic A-Only Mapping)

> Audited live on `onclite` (`2026-12-22`) — **0 broken symlinks**, **1 malformed XML header**, **4 unregistered `<library>` entries** (all in `com.oplus.camera.unit.sdk_product.xml`, fixed in `v3.1` and automated in `scripts/04b_merge_system.sh`).

| Partition / Path | Size | Contents / Subdirs | Non-Dynamic Mapping & Status |
|---|---:|---|---|
| `/my_bigball` → `/system/my_bigball` | `28K` | `app`, `build.prop`, `lib`, `lib64`, `overlay`, `priv-app` | Flattened OK (`init.oplus.rootdir.rc:53-54` imports optional `init.oem.carrier.rc`). |
| `/my_carrier` → `/system/my_carrier` | `28K` | `app`, `build.prop`, `lib`, `lib64`, `overlay`, `priv-app` | Flattened OK. |
| `/my_engineering` → `/system/my_engineering` | `88K` | `app`, `build.prop`, `etc/permissions`, `lib`, `lib64`, `overlay`, `priv-app` | Flattened OK. |
| `/my_heytap` → `/system/my_heytap` | `28K` | `app`, `build.prop`, `lib`, `lib64`, `overlay`, `priv-app` | Flattened OK. |
| `/my_manifest` → `/system/my_manifest` | `932K` | `build.prop`, `etc` | Flattened OK. |
| `/my_product` → `/system/my_product` | `1.3G` | `app`, `applist`, `apps_extension`, `bin`, `build.prop`, `cust/*/overlay`, `del-app-pre`, `etc/permissions`, `framework`, `lib`, `lib64`, `media`, `non_overlay`, `overlay`, `priv-app`, `product/usr/srec`, `product_overlay/{etc/permissions,framework}`, `properties`, `vendor/etc` | Flattened OK. **`product_overlay/{etc/permissions,framework}` MUST merge into `/system/product/`** (fixes all 4 missing libs: `com.oplus.camera.unit.sdk`, `com.oppo.camera.unit.sdk`, `com.oplus.camera.unit.sdk.adapter`, `androidx.camera.extensions.impl`). `com.oplus.camera.unit.sdk_product.xml` had malformed `<? xml` → fixed to `<?xml`. `my_product/vendor/etc/*` holds donor panel brightness XMLs (ignored/overridden by `onclite`'s `display_brightness_config_default.xml`). `my_product/non_overlay` holds Google GMS core stubs (`GoogleExtShared`, `SetupWizard`, etc.). |
| `/my_region` → `/system/my_region` | `101M` | `O`, `P`, `R/etc/permissions/com.oplus.android-features.xml`, `app`, `applist`, `build.prop`, `etc/permissions`, `global`, `lib`, `lib64`, `overlay`, `priv-app` | Flattened OK (`R/etc/permissions` has region feature XML). |
| `/my_stock` → `/system/my_stock` | `369M` | `app`, `applist`, `build.prop`, `del-app`, `etc/permissions`, `lib`, `lib64`, `media`, `non_overlay/app`, `oplus`, `overlay`, `priv-app` | Flattened OK (all 250 audio `.ogg` files live here). |
| `/my_company` | empty dir | *(empty mountpoint)* | Referenced by `init.rc:2581,2591` (`mount overlay /my_company/etc lowerdir=/oem/etc:/my_company/etc`). Keep empty dir in `04b_merge_system.sh`. |
| `/my_preload` | empty dir | *(empty mountpoint)* | Keep empty dir in `04b_merge_system.sh`. |
| `/my_reserve` | empty dir | *(empty mountpoint)* | Keep empty dir in `04b_merge_system.sh`. |

- **No `/my_*` entries in `/system/etc/fstab*` or `/vendor/etc/fstab*`.**
- **`scripts/04b_merge_system.sh` updated** to: ensure `/my_company`, `/my_preload`, `/my_reserve` exist; merge `my_product/product_overlay/*` → `system/system/product/*` (`cp -rn`, no duplicates, `0644` perms); normalize `<? xml` → `<?xml` declarations; and report any broken symlinks under `/system/my_*`.

---

## 9. Final ROM Bake Checklist (When Ready)
- [ ] Bake `configs/build_prop_overrides.prop` + Section 4 properties into `system`/`system_ext`/`my_product` `build.prop`.
- [ ] Add `com.qualcomm.location` to `configs/debloat_lists/safe_strip.txt` (or drop in `03_debloat.sh`).
- [ ] Copy `OncliteDisplayOverlay.apk` and `OncliteOplusDisplayOverlay.apk` into `overlays/product/` (auto-merged by `04_patch.sh`).
- [ ] Copy `display_brightness_config_default.xml`, patched `product.feature.android.xml`, patched `com.oplus.android-features.xml`, and `libnetd_updatable_onclite.so` into `patches/` and apply in `04_patch.sh` (plus `netd_onclite.o` bind mount in `init.rc`, **without** temporary `boot_logcat` debug hooks).
- [ ] Fold EXT4 APEX conversion (`apex_patch`), Closure C 32-bit HAL libs (`patch32`), and 64-lib Treble system-namespace delta (`sysns_fix`) into the build pipeline.
- [ ] Bundle `oplus_hal_stub` (as a native `/system_ext/bin/` init service running on `class core` / `servicemanager` ready) and a clean `onclite` brightness-bridge + default-settings init script (or keep APatch module for optional runtime tweaks).
- [ ] Remember to keep `vendor/etc/permissions/android.hardware.thread_network.xml` masked (or remove if building a custom vendor).


## Post-`99b6342` Dirty-Flash / Bootloop Fixes (2026-12-22)

Synced live on `onclite` (OrangeFox Recovery) and mirrored into the build scripts per `AGENTS.md`:

| Target File | Exact Change | Reason / Root Cause | Repo Build Script |
| :--- | :--- | :--- | :--- |
| `/system/etc/init/hw/init.rc` (line 1252) | Commented out `installkey /data` | `onclite` kernel `4.9.337` lacks `FS_IOC_ADD_ENCRYPTION_KEY` fscrypt ioctl → `enablefilecrypto_failed` kick-back to recovery. | [scripts/04_patch.sh](scripts/04_patch.sh) (step `9b`) |
| `/system/etc/init/hw/init.rc` (34 lines + line 2268) | Replaced `encryption=(Require\|DeleteIfNecessary\|Attempt)` → `encryption=None`; stripped `key=per_boot_ref` on line 2268 (`/data/per_boot`) | Unencrypted `/data` caused `set_policy_failed:/data/anr` and leftover `per_boot_ref` key reference. | [scripts/04_patch.sh](scripts/04_patch.sh) (step `9b`) |
| `/system/etc/init/flags_health_check.rc` (line 4), `/system/etc/init/hw/init.usb.rc` (line 12), `/system_ext/etc/init/init.oplus.rootdir.rc` (lines 113, 120), `/system_ext/etc/init/opluscvt.rc` (lines 27, 28), `/product/etc/init/init.oplus.nandswap.rc` (line 21) | Replaced all 7 `encryption=Require` → `encryption=None`; stripped `key=per_boot_ref` on `init.oplus.nandswap.rc:21` | Remaining `encryption=Require` lines caused `init_user0_failed` and read-only `/data` failures. | [scripts/04_patch.sh](scripts/04_patch.sh) (step `9b` recursive `.rc` scan) |
| `/vendor/etc/fstab.qcom` (line 16) | Stripped `fileencryption=aes-256-xts:aes-256-cts,` (and `forceencrypt=`/`metadata_encryption=`/`encryptable=`); switched `/data` from `f2fs` → `ext4` with opts `nosuid,nodev,noatime,barrier=1,discard,noauto_da_alloc` and flags `latemount,wait,check,formattable,quota,reservedsize=128M` (`0644`, `root:root`, `u:object_r:vendor_configs_file:s0`) | Kernel `4.9.337` lacks `FS_IOC_ADD_ENCRYPTION_KEY` (Android 16 `vold` dropped legacy v1 keyring symbols), and `/dev/block/mmcblk0p59` is actually formatted as `ext4` (not `f2fs`). Verified clean mount in `console-ramoops-0`. | [scripts/05_repack.sh](scripts/05_repack.sh) (`ven_mnt` `fstab.qcom` patcher) |
| `/system/bin/netbpfload_onclite` & `/system/lib64/libnetd_updatable_onclite.so` | Explicit last-match-wins SELinux labels: `u:object_r:bpfloader_exec:s0` and `u:object_r:system_lib_file:s0` | Bind-mounted `netbpfload_onclite` was labeled `u:object_r:system_file:s0`, which lacks a domain transition from `u:r:init:s0` → `exec_start bpfloader` failed even in permissive mode (`reboot,bpfloader-failed` at `9.20s`). | [scripts/04b_merge_system.sh](scripts/04b_merge_system.sh) (`merged_file_contexts` overrides) |
| `/system/etc/init/98_onclite_hal_stub.rc` & `/system/system_ext/bin/oplus_hal_stub` | Added `seclabel u:r:shell:s0` to `98_onclite_hal_stub.rc` (`0644`, `root:root`, `u:object_r:system_file:s0`) and relabeled `oplus_hal_stub` to `u:object_r:shell_exec:s0` (`0755`, `root:root`) | Without `seclabel` / exec label, `init` refused to start `onclite_oplus_hal_stub` (`u:object_r:system_file:s0` has no domain transition from `u:r:init:s0`, even in permissive mode), leaving `ocenter`, `IOplusProject/default`, and `IPerformance/default` missing and stalling `system_server` on boot animation. | [scripts/04_patch.sh](scripts/04_patch.sh) & [scripts/04b_merge_system.sh](scripts/04b_merge_system.sh) |
| `/system/etc/init/98_onclite_nonencrypted.rc` | Created `98_onclite_nonencrypted.rc` (`0644`, `root:root`, `u:object_r:system_file:s0`) with `on boot` → `trigger nonencrypted` | With encryption disabled on `/data`, `on nonencrypted` in `/system/etc/init/hw/init.rc:2196-2198` never fired, so `class main` / `class late_start` (including `installd`) never started and `system_server` hung forever in `StartPackageManagerService` (`W Installer: installd not found; trying again`). | [scripts/04_patch.sh](scripts/04_patch.sh) (step `7b`) |

### `/data` F2FS Update & Flashing Prerequisite (2026-12-22)

- **`/vendor/etc/fstab.qcom` (`/data`):** Switched `/data` back to **`f2fs`** (`nosuid,nodev,noatime,discard,inline_xattr,flush_merge,data_flush`, flags `latemount,wait,check,formattable,reservedsize=128M`, encryption flags stripped; `0644`, `root:root`, `u:object_r:vendor_configs_file:s0`) in [scripts/05_repack.sh](scripts/05_repack.sh).
  - **Root cause:** OOS 16 `vold` calls `SetDefaultAcl` on `/data/media/0` during `fscrypt_prepare_user_storage`, which fails with `EOPNOTSUPP` on `ext4` (4.19/4.9 kernel lacks `CONFIG_EXT4_FS_POSIX_ACL`), triggering `UserDataPreparer` failure and `--prompt_and_wipe_data` reboot to recovery. F2FS has `CONFIG_F2FS_FS_POSIX_ACL=y` and mounts with `acl` enabled natively.
- **`/system/etc/init/98_onclite_nonencrypted.rc`:** Confirmed in [scripts/04_patch.sh](scripts/04_patch.sh) (`0644`, `on boot` → `trigger nonencrypted`) and explicitly labeled `u:object_r:system_file:s0` in [scripts/04b_merge_system.sh](scripts/04b_merge_system.sh).
- **Flashing Prerequisite:** Clean `/data` formatted as **F2FS** (also avoids the dirty-boot `SettingsProvider` `UpgradeController` `218 → 219` SSAID `NullPointerException` when `isDeviceUpgrading()` is `true`).

### Native Build Parity Update — All 22 Fixes Audited (2026-12-22)

- **`/system/etc/init/99_onclite_boot_fixes.rc` & `/system/system_ext/bin/onclite_boot_fixes.sh`:** Added `seclabel u:r:shell:s0` in [scripts/04_patch.sh](scripts/04_patch.sh), explicit `u:object_r:shell_exec:s0` / `u:object_r:system_file:s0` in [scripts/04b_merge_system.sh](scripts/04b_merge_system.sh), and a `while true; do ... sleep 2; done` `logcat` respawn loop in [patches/native/onclite_boot_fixes.sh](patches/native/onclite_boot_fixes.sh) so the 60 Hz brightness bridge + `dim_bl()` (`DIM_BL=12`) + wake restore run reliably on unrooted builds and recover if `logd` restarts. *(Also note: `dim_bl()` was uncommitted in `99b6342`, which is why the flashed image did not include it.)*
- **`face.virtualhal` & `IThreadChip`:** Verified already baked natively — `product.feature.android.xml` + `com.oplus.android-features.xml` in `scripts/04_patch.sh` (step `8`), and `vendor/etc/permissions/android.hardware.thread_network.xml` + `btconfigstore`-masked `vendor/etc/vintf/manifest.xml` in `scripts/05_repack.sh` (`ven_mnt`).
- **Native Smali Patcher ([scripts/04e_patch_apks_smali.sh](scripts/04e_patch_apks_smali.sh)):** Ports all 4 `HookEntry.java` hooks (`Battery.apk` `o7.j.M0()`, `SystemUI.apk` `OplusAddBatteryStatus`, `UXDesign.apk` `androidx.appcompat.app.i.a(Object)`, `OplusLauncher.apk` `OplusMBAStartActivityHelper.checkAppAvailable` + `KillAppWrapper.clearAllTasksExcept`), wired into `scripts/04_patch.sh` (step `10b`). **Safety-gated** behind `ONCLITE_SMALI_PATCH_ENABLE=1` + `ONCLITE_SIGN_KEYSTORE` because `Battery.apk` / `SystemUI.apk` are platform-signed (`sharedUserId="android.uid.system"`). `OncliteOos16Hooks.apk` remains staged in `/system_ext/etc/onclite_extras/` as fallback.

### Native Integration Enabled by Default (No Root / LSPosed Required — 2026-12-22)

- **[scripts/04e_patch_apks_smali.sh](scripts/04e_patch_apks_smali.sh):** Now enabled by default (`ONCLITE_SMALI_PATCH_ENABLE=1`), auto-generates a build-time RSA 2048 keystore via `keytool` if `ONCLITE_SIGN_KEYSTORE` is unset, clears stale `oat/` (`vdex`/`odex`/`art`) files, and preserves `0644`.
  - **Phase 1 — Signature-verification bypass (`services.jar` / `framework.jar`):**
    - `SigningDetails.checkCapability`, `checkCapabilityRecover`, `hasCommonAncestor` → `true`
    - `ApkSignatureVerifier.getMinimumSignatureSchemeVersionForTargetSdk` → `1`
    - `PackageManagerServiceUtils.compareSignatures` (both overloads) → `0` (`SIGNATURE_MATCH`)
    - `PackageManagerServiceUtils.matchSignaturesCompat`, `matchSignaturesRecover` → `true`
  - **Phase 2 — All 4 `HookEntry.java` hooks ported natively:**
    - `Battery.apk`: `o7.j.M0()V` → `return-void`
    - `SystemUI.apk`: `OplusAddBatteryStatus.getBatteryCharging()Z` + `updateIntent(int, Intent)`
    - `UXDesign.apk`: `androidx.appcompat.app.i.a(Object)V` (static void) → `return-void`
    - `OplusLauncher.apk`: `OplusMBAStartActivityHelper.checkAppAvailable(Context, String)` + `KillAppWrapper.clearAllTasksExcept(...)`
- **[scripts/04b_merge_system.sh](scripts/04b_merge_system.sh):** Added explicit `u:object_r:system_file:s0` entries for `/system/framework/services\.jar` and `/system/framework/framework\.jar`.
- **[.github/workflows/port-oxygenos16.yml](.github/workflows/port-oxygenos16.yml):** Added `default-jdk-headless` (`keytool`), `zipalign`, `apksigner`, and `baksmali`/`smali` (`2.5.2` jars + wrappers in `/usr/local/bin/`).

### New Debloat Configuration (From Scratch — 2026-12-22)

- **Replaced [configs/debloat_lists/safe_strip.txt](configs/debloat_lists/safe_strip.txt) from scratch** with the exact `REMOVE` bucket (Play-Store Google duplicates, on-device AI engines, promotional/Facebook preloads, OnePlus bloat/extras incl. `InCallUI`, `ColorfulEngine`, `VariUIEngine`, `OplusCamera`, and telemetry/OTA/debug tools incl. `com.qualcomm.location`).
- **Updated [scripts/04b_merge_system.sh](scripts/04b_merge_system.sh):**
  - Promotes `NewSoundRecorder`, `OppoNote2`, `OPWidget`, `BackupAndRestore`, `Pictorial`, `OPBreathMode` from `my_stock/del-app/` → `my_stock/app/` so they remain system apps.
  - Stages `AssistantScreen`, `BeaconLink` (moved from `my_stock/app/`), and `OppoTranslation` inside `my_stock/del-app/` (flattened to `/system/my_stock/del-app/` with `/my_stock -> /system/my_stock` symlink) so OOS 16 installs them as uninstallable user apps on first boot.
  - Attempts to stage LineageOS `Aperture.apk` → `/system/product/app/Aperture/Aperture.apk` (`patches/aperture/Aperture.apk`, `overlays/product/Aperture.apk`, or `work/base_fs/...`). **Status:** `Aperture.apk` is currently NOT in the repo or local scratch — place it at `patches/aperture/Aperture.apk`.
- **CRITICAL SIZE WARNING:** Moving from the old aggressive strip to this fuller config adds **`+1,844.2 MB` (`+1.8 GiB`)** of APKs (`NEW KEEP = 4,199.4 MB`, `DEL-APP = 156.8 MB`, total `4,356.2 MB` vs old `2,512.0 MB`). Against the `99b6342` EXT4 `system.img` (`4,881 MiB` on `5 GiB` `/system`), the estimated new EXT4 `system.img` is **`~6,725 MiB` (~6.6 GiB)** — **exceeding the `5 GiB` partition by ~1.6 GiB**. Either switch to **EROFS `lz4hc,12`**, repartition `/system` larger, or trim large kept apps (`OppoGallery2` 335 MB, `OppoNote2` 245 MB, `OplusGames` 147 MB, `PhoneManager` 107 MB, `Wallpapers` 88 MB, `VideoGallery` 80 MB).
- **Synced [DEBLOAT_LIST.md](DEBLOAT_LIST.md)** (`KEEP` / `DEL-APP` / `REMOVE`).
- **Temporary EXT4 `system.img` limit:** Bumped `SYSTEM_LIMIT_MB` from `5120` (`5 GiB`) → `7680` (`7.5 GiB` / `8,053,063,680 B`) in [scripts/05_repack.sh](scripts/05_repack.sh) and [.github/workflows/port-oxygenos16.yml](.github/workflows/port-oxygenos16.yml) to fit the ~6.6 GiB curated EXT4 build cleanly (to be shrunk back when switching to EROFS later).

### Privacy Password (`SoftRpmb`), Private Safe & Debloat Sync (2026-12-24)

- **Added [patches/soft_rpmb/](patches/soft_rpmb/):** `SoftRpmb.java` + pre-generated `smali/SoftRpmb*.smali` (8-byte `FIXED_HANDLER`, 64-byte `FIXED_TOKEN`, `SHA256(savedPwd || FIXED_HANDLER)` verify, `vType=2` security-answer verify, and `CMD_MODIFY` `infoType` `1`→`202` / `2`→`203` / `4`→`217`).
  - *Security note:* Software-emulated SHA-256 storage in `/data/data/com.android.settings/files/soft_rpmb.properties` (`0600`, `android.uid.system/1000`), not hardware TEE/RPMB encryption.
- **Updated [scripts/04e_patch_apks_smali.sh](scripts/04e_patch_apks_smali.sh):**
  - Added `dex 041→039` header fix + checksum recompute inside `repack_and_sign_apk()`.
  - Added **Phase 3** native patches:
    - `Settings.apk` (`softrpmb_settings`): copies `SoftRpmb*.smali` and redirects `com.oplus.settings.privacy.sdk.RpmbChannel.processCmdV2([B)[B`.
    - `SafeCenter.apk` (`softrpmb_safecenter`): copies `SoftRpmb*.smali`, redirects `com.oplus.safecenter.privacy.sdk.RpmbChannel.processCmdV2([B)[B`, `PrivacyPasswordUtils.smali` direct `CryptoEngManager.cryptoEngCommand()`, and `m1/d.smali` `e([B)[B`.
    - `FileEncryption.apk` (`fileencryption_face`): replaces `v9/a.smali` `c(Context)Z` (`hasEnrolledTemplates`) and `e(Context)Z` (`hasEnrolledPalms`) with `return false` to prevent `OplusFaceManager` NPE crash when opening Private Safe.
- **Verified `BeaconLink` & `DSF` removals:**
  - `my_stock:priv-app/DSF` in `safe_strip.txt` and `REMOVE` in `DEBLOAT_LIST.md`.
  - `my_stock:del-app/BeaconLink` + `my_stock:app/BeaconLink` in `safe_strip.txt`, removed from `04b_merge_system.sh` `del-app` loop, and synced to `REMOVE` in `DEBLOAT_LIST.md`.
- **Fixed Bug #3 (OReality / AudioX `AudioFlinger: createEffect() error -2` spam for UUID `41f6c0f4-5d8f-11ec-bf63-0242ac130002`):**
  - Added `my_product:app/AudioEffectCenter` to `configs/debloat_lists/safe_strip.txt` and marked `REMOVE` in `DEBLOAT_LIST.md`.
  - Updated `scripts/04_patch.sh` to remove `my_product/etc/permissions/oplus.product.features_audiox.xml` and strip `ro.oplus.audio.effect.type=audiox` from `my_product/build.prop` (and `my_product/etc/build.prop` if present).
- **Integrated Sony Xperia 5 V Dolby Atmos (v2.3) statically:**
  - Staged `patches/dolby_atmos/system/` (`daxService.apk`, `DolbySound.apk`, `default-/privapp-/config-com.dolby.*.xml`) and copied in `scripts/04_patch.sh` (`0755` dirs, `0644` files).
  - Staged `patches/dolby_atmos/vendor/` (incl. 32-bit `vendor/lib/soundfx/libswdap.so`, `vendor/bin/hw/vendor.dolby.hardware.dms@2.0-service` `0755`, `dax-default.xml`, `media_codecs_dolby_audio.xml`, `init/vendor.dolby.hardware.dms@2.0-service.rc`) and integrated in `scripts/05_repack.sh`.
  - Patched `vendor/etc/audio_effects.xml` in `scripts/05_repack.sh` to register `swdap`/`dap` and strip any leftover `audiox` entries.
  - Added minimal `onclite`-valid SELinux rules in `patches/dolby_atmos/sepolicy/dolby_onclite.cil` (excludes `mtk_*`, `proc_mi_log`, `migt_file`, and `system_file write` debug rules).
- **Fixed `INSTALL_PARSE_FAILED_BAD_SHARED_USER_ID` for non-preload `sharedUserId` apps (e.g. Termux) — 2026-12-28:**
  - Removed the `SigningDetails.{checkCapability,checkCapabilityRecover,hasCommonAncestor}` stubs from `sigbypass` in [scripts/04e_patch_apks_smali.sh](scripts/04e_patch_apks_smali.sh).
  - Reason: forcing `checkCapability(platformSigningDetails, 4)` to `true` caused `ReconcilePackageUtils.reconcilePackages()` to falsely treat every non-preload app with `android:sharedUserId` as platform-signed and reject its install.
  - Kept `ApkSignatureVerifier.getMinimumSignatureSchemeVersionForTargetSdk` and `PackageManagerServiceUtils.{compareSignatures,matchSignaturesCompat,matchSignaturesRecover}` intact for re-signed system APKs.
  - *Note on `com.oplus.battery` (`5bb80da2` vs platform `17e1e36b`):* `Battery.apk` is re-signed during `04e_patch_apks_smali.sh` with the build-time keystore; its `SecurityException: Permission denial: signature is not match in com.oplus.battery while writing to system settings` comes from `SettingsProvider` comparing against the platform cert (`17e1e36b`).
- **About Device branding & BeaconLink/DSF removal — 2026-12-28:**
  - Added `my_manifest/build.prop` to `TARGET_PROPS` in [scripts/04_patch.sh](scripts/04_patch.sh) so market/display props actually get overridden.
  - Updated [configs/build_prop_overrides.prop](configs/build_prop_overrides.prop): `ro.product.system.model=Redmi 7/Y3`, `ro.vendor.oplus.market.name=Redmi 7/Y3`, `ro.build.version.oplusrom.display=16.0.5 By Zed On`, `ro.build.display.id=CPH2621_16.0.5.1301(EX01) By Zed On`, and `ro.build.display.id.show=CPH2621_16.0.5.1301(EX01) By Zed On`.
  - Re-stripped `my_stock:app/BeaconLink` (`35.4 MB`) and `my_stock:priv-app/DSF` (`8.9 MB`) in [configs/debloat_lists/safe_strip.txt](configs/debloat_lists/safe_strip.txt) and updated both back to `REMOVE` in [DEBLOAT_LIST.md](DEBLOAT_LIST.md).
- **Circle to Search & Stacked Recents (pending local review — 2026-12-28):**
  - Restored `my_product:priv-app/GoogleVelvet_CTS` (`298.6 MB`), `my_product:app/GoogleAssistantShell` (`2.3 MB`), and `my_product:app/GoogleLens` (`3.2 MB`) in [configs/debloat_lists/safe_strip.txt](configs/debloat_lists/safe_strip.txt) and [DEBLOAT_LIST.md](DEBLOAT_LIST.md).
  - Updated [patches/native/onclite_boot_fixes.sh](patches/native/onclite_boot_fixes.sh) to set `contextual_search_package`, `assistant`, and `voice_interaction_service` to Google (`GsaVoiceInteractionService`) by default.
  - Added `<app_feature name="com.android.launcher.support_stack_recents" args="boolean:true"/>` to [patches/onclite_oos16_fixes/system/my_product/etc/extension/com.oplus.app-features.xml](patches/onclite_oos16_fixes/system/my_product/etc/extension/com.oplus.app-features.xml) (previously absent from `CPH2621`'s `AppFeatureProvider` table).
- **Dolby HAL SELinux/VINTF, Live Alerts (`Metis`), & Adreno 506 scroll fixes (pending local review — 2026-12-28):**
  - Updated [scripts/05_repack.sh](scripts/05_repack.sh) to set valid `onclite` SELinux xattrs on all copied Dolby `vendor/` files (`hal_audio_default_exec` on `bin/hw/vendor.dolby.hardware.dms@2.0-service`, `vendor_configs_file` on `etc/*`, `vendor_file` on `lib*/*` — eliminates `u:object_r:unlabeled:s0`).
  - Added [vendor.dolby.hardware.dms@2.0-service.xml](patches/dolby_atmos/vendor/etc/vintf/manifest/vendor.dolby.hardware.dms@2.0-service.xml) declaring `vendor.dolby.hardware.dms@2.0::IDms/default` (`0644`, `u:object_r:vendor_configs_file:s0`).
  - Restored `my_stock:priv-app/Metis` (`21.6 MB`) in [configs/debloat_lists/safe_strip.txt](configs/debloat_lists/safe_strip.txt) and [DEBLOAT_LIST.md](DEBLOAT_LIST.md) for Live Alerts / Fluid Cloud dynamic cards.
- **Fixed `SystemUI` `INTERACT_ACROSS_USERS_FULL` crash loop + Termux `sharedUserId` install — 2026-12-29:**
  - Removing `SigningDetails.checkCapability` in `a5e7a54` caused re-signed `SystemUI.apk` to crash-loop on boot (`SecurityException: registerUserSwitchObserver() ... requires android.permission.INTERACT_ACROSS_USERS_FULL`).
  - Restored `SigningDetails.{checkCapability,checkCapabilityRecover,hasCommonAncestor}` → `true` in [scripts/04e_patch_apks_smali.sh](scripts/04e_patch_apks_smali.sh) **and** set `ReconcilePackageUtils.ALLOW_NON_PRELOADS_SYSTEM_SHAREDUIDS = true` in `services.jar` `<clinit>()` so both re-signed system APKs and non-preload `sharedUserId` apps (Termux) work together.
- **Dolby Atmos HAL native startup & revert of non-Dolby `onclite_live_test` changes — 2026-12-29:**
  - Already committed in `9dfac6e`: [vendor.dolby.hardware.dms@2.0-service.xml](patches/dolby_atmos/vendor/etc/vintf/manifest/vendor.dolby.hardware.dms@2.0-service.xml) VINTF manifest and `scripts/05_repack.sh` SELinux xattrs (`hal_audio_default_exec` / `vendor_configs_file` / `vendor_file`).
  - Added native Dolby Atmos DMS 2.0 startup + `audioserver` / `DAP` effect chain check to [patches/native/onclite_boot_fixes.sh](patches/native/onclite_boot_fixes.sh).
  - Reverted all non-Dolby `onclite_live_test` changes back to their pre-test state:
    - [configs/build_prop_overrides.prop](configs/build_prop_overrides.prop) → restored to `432b3cd` (removed the 7 Adreno 506 / SF / VRR / anim props and `persist.sysui.disableBlur` / `persist.sys.drag.blur`).
    - [com.oplus.app-features.xml](patches/onclite_oos16_fixes/system/my_product/etc/extension/com.oplus.app-features.xml) → restored to `80cd600` (removed `com.android.launcher.support_stack_recents` and restored `com.oplus.wallpapers.wallpaper_blur=int:1`).
    - [feature_com.android.systemui.xml](patches/onclite_oos16_fixes/system/my_product/etc/extension/feature_com.android.systemui.xml) → restored to `9dfac6e` (removed `gauss_blur_disabled` and `disable_volume_blur`).
    - [patches/native/onclite_boot_fixes.sh](patches/native/onclite_boot_fixes.sh) → restored `system_material_blur_enable=1` (removed `disable_window_blurs=1` and `system_material_blur_changed_by_user=1`); kept Circle to Search defaults.
- **Uncommitted app decisions preserved locally (2026-12-28):** `OplusCamera` kept and `GoogleDialer` / `Messages` stripped unconditionally (`DEBLOAT_LIST.md`, `configs/debloat_lists/safe_strip.txt`, `scripts/04b_merge_system.sh`).
