# OxygenOS 16 (`CPH2621_16.0.5.1301(EX01)`) — Full Donor ROM Debloat & Service Audit

> **Source:** `cph2621-donor-inventory.zip` (`donor_inventory.txt`, read-only GitHub Actions dump from Blomp S3)
> **Status:** Read-only audit — nothing removed, disabled, or edited.
> **Profile:** Max-debloat / zero-OnePlus-feature-loss (`BlurService.apk` & all init RC services kept).
> **Status:** Read-only plan updated — no ROM images or build scripts modified yet.
> **Note:** Donor `vendor` and `odm` entries are listed for completeness, but `onclite` uses **LineageOS 23.2** `vendor`/`odm`.

## Summary Counts

- **Total APKs:** 440 (`338` **KEEP**, `102` **REMOVE**)
- **Total Init RC Services:** 953 (`953` **KEEP**, `0` **REMOVE**)
- **Estimated APK Space Saved (`REMOVE`):** **3801.44 MB** (3.71 GB)
- **Remaining APK Space (`KEEP`):** 4401.36 MB (4.30 GB)
- **Space Saved by Partition:** `my_product`: 2105.5 MB, `my_stock`: 1451.3 MB, `system_ext`: 238.9 MB, `system`: 5.6 MB, `product`: 0.1 MB

---

## 1. Core System / Boot-Critical (Must Keep)

### APKs (285)

| Decision | APK / Name | Partition Path | Size | Description |
| --- | --- | --- | --- | --- |
| REMOVE | `AudioEffectCenter.apk` | `my_product/app/AudioEffectCenter/AudioEffectCenter.apk` | 5.6 MB | OReality/AudioX effect center (Bug #3: `AudioFlinger: createEffect() error -2` UUID `41f6c0f4-5d8f-11ec-bf63-0242ac130002` spam) |
| KEEP | `GoogleLocationHistory.apk` | `my_product/app/GoogleLocationHistory/GoogleLocationHistory.apk` | 2.6 MB | System app or framework component |
| KEEP | `SwitchAccess.apk` | `my_product/app/SwitchAccess/SwitchAccess.apk` | 11.6 MB | System app or framework component |
| KEEP | `TrichromeLibrary64.apk` | `my_product/app/TrichromeLibrary64/TrichromeLibrary64.apk` | 184.2 MB | Core system or Google service |
| KEEP | `WebViewGoogle64.apk` | `my_product/app/WebViewGoogle64/WebViewGoogle64.apk` | 77.3 MB | Core system or Google service |
| KEEP | `PayJoyAccess.apk` | `my_product/apps_extension/payjoy/priv-app/PayJoyAccess/PayJoyAccess.apk` | 4.7 MB | System app or framework component |
| KEEP | `GmsConfigOverlaySearchSelector.apk` | `my_product/cust/EU-EEA-Double/overlay/GmsConfigOverlaySearchSelector/GmsConfigOverlaySearchSelector.apk` | 8 KB | System overlay or framework resource |
| KEEP | `GmsConfigOverlaySearchSelector.apk` | `my_product/cust/EUEX-ALL-CUST/overlay/GmsConfigOverlaySearchSelector/GmsConfigOverlaySearchSelector.apk` | 8 KB | System overlay or framework resource |
| KEEP | `OplusGmsConfigOverlayCommon.apk` | `my_product/cust/EUEX-ALL-CUST/overlay/OplusGmsConfigOverlayCommon/OplusGmsConfigOverlayCommon.apk` | 12 KB | System overlay or framework resource |
| KEEP | `GmsConfigOverlaySearchSelector.apk` | `my_product/cust/EUEX/overlay/GmsConfigOverlaySearchSelector/GmsConfigOverlaySearchSelector.apk` | 8 KB | System overlay or framework resource |
| KEEP | `OplusGmsConfigOverlayCommon.apk` | `my_product/cust/EUEX/overlay/OplusGmsConfigOverlayCommon/OplusGmsConfigOverlayCommon.apk` | 12 KB | System overlay or framework resource |
| KEEP | `GmsConfigOverlaySearchSelector.apk` | `my_product/cust/GB/overlay/GmsConfigOverlaySearchSelector/GmsConfigOverlaySearchSelector.apk` | 8 KB | System overlay or framework resource |
| KEEP | `GmsConfigOverlaySearchSelector.apk` | `my_product/cust/IN/overlay/GmsConfigOverlaySearchSelector/GmsConfigOverlaySearchSelector.apk` | 8 KB | System overlay or framework resource |
| KEEP | `GmsConfigOverlaySearchSelector.apk` | `my_product/cust/JP/overlay/GmsConfigOverlaySearchSelector/GmsConfigOverlaySearchSelector.apk` | 8 KB | System overlay or framework resource |
| KEEP | `OplusGmsConfigOverlayCommon.apk` | `my_product/cust/ROW/overlay/OplusGmsConfigOverlayCommon/OplusGmsConfigOverlayCommon.apk` | 12 KB | System overlay or framework resource |
| KEEP | `OplusConfigOverlayCommsEx.apk` | `my_product/cust/RU/overlay/OplusConfigOverlayCommsEx/OplusConfigOverlayCommsEx.apk` | 8 KB | System overlay or framework resource |
| KEEP | `OplusConfigOverlayMms.apk` | `my_product/cust/RU/overlay/OplusConfigOverlayMms/OplusConfigOverlayMms.apk` | 8 KB | System overlay or framework resource |
| KEEP | `OplusConfigOverlayCommsEx.apk` | `my_product/cust/TH/overlay/OplusConfigOverlayCommsEx/OplusConfigOverlayCommsEx.apk` | 8 KB | System overlay or framework resource |
| KEEP | `OplusConfigOverlayCommsEx.apk` | `my_product/cust/TR/overlay/OplusConfigOverlayCommsEx/OplusConfigOverlayCommsEx.apk` | 8 KB | System overlay or framework resource |
| KEEP | `OplusConfigOverlayMms.apk` | `my_product/cust/TR/overlay/OplusConfigOverlayMms/OplusConfigOverlayMms.apk` | 8 KB | System overlay or framework resource |
| KEEP | `plugin-cloud_entity_extraction-187699205-1006-pall-export.apk` | `my_product/etc/aisubsystem/Plugin/plugin-cloud_entity_extraction-187699205-1006-pall-export.apk` | 2.2 MB | System app or framework component |
| KEEP | `GoogleExtShared.apk` | `my_product/non_overlay/app/GoogleExtShared/GoogleExtShared.apk` | 16 KB | Core system or Google service |
| KEEP | `GooglePrintRecommendationService.apk` | `my_product/non_overlay/app/GooglePrintRecommendationService/GooglePrintRecommendationService.apk` | 185 KB | System app or framework component |
| KEEP | `GooglePackageInstaller.apk` | `my_product/non_overlay/priv-app/GooglePackageInstaller/GooglePackageInstaller.apk` | 3.8 MB | Core system or Google service |
| KEEP | `GoogleServicesFramework.apk` | `my_product/non_overlay/priv-app/GoogleServicesFramework/GoogleServicesFramework.apk` | 4.2 MB | Core system or Google service |
| KEEP | `SetupWizard.apk` | `my_product/non_overlay/priv-app/SetupWizard/SetupWizard.apk` | 18.7 MB | Core system or Google service |
| KEEP | `CarrierConfigOverlay.platform.SM6375B.apk` | `my_product/overlay/CarrierConfigOverlay.platform.SM6375B.apk` | 12 KB | System app or framework component |
| KEEP | `CarrierConfigOverlay.product.23881B.apk` | `my_product/overlay/CarrierConfigOverlay.product.23881B.apk` | 24 KB | System app or framework component |
| KEEP | `GmsConfigOverlayASI_Features.apk` | `my_product/overlay/GmsConfigOverlayASI_Features/GmsConfigOverlayASI_Features.apk` | 12 KB | Core system or Google service |
| KEEP | `GmsConfigOverlayCommonEx.apk` | `my_product/overlay/GmsConfigOverlayCommonEx/GmsConfigOverlayCommonEx.apk` | 32 KB | Core system or Google service |
| KEEP | `GmsConfigOverlayComms.apk` | `my_product/overlay/GmsConfigOverlayComms/GmsConfigOverlayComms.apk` | 8 KB | Core system or Google service |
| KEEP | `GmsConfigOverlayGSA.apk` | `my_product/overlay/GmsConfigOverlayGSA/GmsConfigOverlayGSA.apk` | 8 KB | Core system or Google service |
| KEEP | `OplusAiConfigOverlayCircleToSearch.apk` | `my_product/overlay/OplusAiConfigOverlayCircleToSearch/OplusAiConfigOverlayCircleToSearch.apk` | 12 KB | System app or framework component |
| KEEP | `OplusAiConfigOverlayCommon.apk` | `my_product/overlay/OplusAiConfigOverlayCommon/OplusAiConfigOverlayCommon.apk` | 8 KB | System app or framework component |
| KEEP | `OplusCameraBigBallConfigOverlay.apk` | `my_product/overlay/OplusCameraBigBallConfigOverlay/OplusCameraBigBallConfigOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `OplusGmsConfigOverlayCommon.apk` | `my_product/overlay/OplusGmsConfigOverlayCommon/OplusGmsConfigOverlayCommon.apk` | 12 KB | Core system or Google service |
| KEEP | `SystemUIFingerprintRes_13_0_NONE.apk` | `my_product/overlay/SystemUIFingerprintRes_13_0_NONE.apk` | 286 KB | System app or framework component |
| KEEP | `SystemUIFingerprintRes_16_0_COSMOS.apk` | `my_product/overlay/SystemUIFingerprintRes_16_0_COSMOS.apk` | 8.4 MB | System app or framework component |
| KEEP | `SystemUIFingerprintRes_16_0_FIREWORKS.apk` | `my_product/overlay/SystemUIFingerprintRes_16_0_FIREWORKS.apk` | 4.4 MB | System app or framework component |
| KEEP | `SystemUIFingerprintRes_16_0_FY.apk` | `my_product/overlay/SystemUIFingerprintRes_16_0_FY.apk` | 4.1 MB | System app or framework component |
| KEEP | `SystemUIFingerprintRes_16_0_HY.apk` | `my_product/overlay/SystemUIFingerprintRes_16_0_HY.apk` | 1.6 MB | System app or framework component |
| KEEP | `SystemUIFingerprintRes_16_0_Halo.apk` | `my_product/overlay/SystemUIFingerprintRes_16_0_Halo.apk` | 2.7 MB | System app or framework component |
| KEEP | `SystemUIFingerprintRes_16_0_QY.apk` | `my_product/overlay/SystemUIFingerprintRes_16_0_QY.apk` | 4.0 MB | System app or framework component |
| KEEP | `SystemUIFingerprintRes_16_0_RIPPLE.apk` | `my_product/overlay/SystemUIFingerprintRes_16_0_RIPPLE.apk` | 2.9 MB | System app or framework component |
| KEEP | `SystemUIFingerprintRes_16_0_STRIPE.apk` | `my_product/overlay/SystemUIFingerprintRes_16_0_STRIPE.apk` | 1008 KB | System app or framework component |
| KEEP | `SystemUIFingerprintRes_16_0_SW.apk` | `my_product/overlay/SystemUIFingerprintRes_16_0_SW.apk` | 3.5 MB | System app or framework component |
| KEEP | `android_framework_res_overlay.display.product.23881.apk` | `my_product/overlay/android_framework_res_overlay.display.product.23881.apk` | 8 KB | System app or framework component |
| KEEP | `android_framework_res_rro_export_oneplus.apk` | `my_product/overlay/android_framework_res_rro_export_oneplus.apk` | 12 KB | System app or framework component |
| KEEP | `aon_framework_res_overlay.display.product.apk` | `my_product/overlay/aon_framework_res_overlay.display.product.apk` | 8 KB | System app or framework component |
| KEEP | `framework_res_overlay.23881.apk` | `my_product/overlay/framework_res_overlay.23881.apk` | 8 KB | System overlay or framework resource |
| KEEP | `framework_res_overlay.network.23881.apk` | `my_product/overlay/framework_res_overlay.network.23881.apk` | 8 KB | System overlay or framework resource |
| KEEP | `oplus_framework_res_overlay.display.product.23881.apk` | `my_product/overlay/oplus_framework_res_overlay.display.product.23881.apk` | 21 KB | System app or framework component |
| KEEP | `oplus_framework_res_rro_oneplus.apk` | `my_product/overlay/oplus_framework_res_rro_oneplus.apk` | 8 KB | System app or framework component |
| KEEP | `ConfigUpdater.apk` | `my_product/priv-app/ConfigUpdater/ConfigUpdater.apk` | 3.6 MB | System app or framework component |
| KEEP | `CrossDeviceServicesStub.apk` | `my_product/priv-app/CrossDeviceServicesStub/CrossDeviceServicesStub.apk` | 28 KB | System app or framework component |
| KEEP | `GmsCore.apk` | `my_product/priv-app/GmsCore/GmsCore.apk` | 223.8 MB | Core system or Google service |
| KEEP | `AndroidPlatformServices.apk` | `my_product/priv-app/GmsCore/m/independent/AndroidPlatformServices.apk` | 28.2 MB | Core system or Google service |
| KEEP | `GooglePartnerSetup.apk` | `my_product/priv-app/GooglePartnerSetup/GooglePartnerSetup.apk` | 1.6 MB | Core system or Google service |
| KEEP | `HotwordEnrollmentOKGoogleHEXAGON.apk` | `my_product/priv-app/HotwordEnrollmentOKGoogleHEXAGON.apk` | 282 KB | System app or framework component |
| KEEP | `HotwordEnrollmentXGoogleHEXAGON.apk` | `my_product/priv-app/HotwordEnrollmentXGoogleHEXAGON.apk` | 282 KB | System app or framework component |
| KEEP | `Phonesky.apk` | `my_product/priv-app/Phonesky/Phonesky.apk` | 99.8 MB | Core system or Google service |
| KEEP | `PlayAutoInstallConfig_OnePlus.apk` | `my_product/priv-app/PlayAutoInstallConfig_OnePlus/PlayAutoInstallConfig_OnePlus.apk` | 6 KB | System app or framework component |
| KEEP | `SOSHelper.apk` | `my_product/priv-app/SOSHelper/SOSHelper.apk` | 12.0 MB | System app or framework component |
| KEEP | `SearchSelector.apk` | `my_product/priv-app/SearchSelector/SearchSelector.apk` | 5.3 MB | System app or framework component |
| KEEP | `ImsServiceEntitlement.apk` | `my_region/priv-app/ImsServiceEntitlement/ImsServiceEntitlement.apk` | 6.6 MB | Core system or Google service |
| KEEP | `EmailPartnerProvider.apk` | `my_stock/app/EmailPartnerProvider/EmailPartnerProvider.apk` | 1.3 MB | Core system or Google service |
| KEEP | `PhoneNOAreaInquireProvider.apk` | `my_stock/app/PhoneNOAreaInquireProvider/PhoneNOAreaInquireProvider.apk` | 3.9 MB | Core system or Google service |
| KEEP | `WifiBackupRestore.apk` | `my_stock/app/WifiBackupRestore/WifiBackupRestore.apk` | 521 KB | Core system or Google service |
| KEEP | `OplusFwkResOverlay.apk` | `my_stock/overlay/OplusFwkResOverlay/OplusFwkResOverlay.apk` | 104 KB | System overlay or framework resource |
| KEEP | `OplusSystemuiResOverlay.apk` | `my_stock/overlay/OplusSystemuiResOverlay/OplusSystemuiResOverlay.apk` | 112 KB | System overlay or framework resource |
| KEEP | `OplusBootReg.apk` | `my_stock/priv-app/OplusBootReg/OplusBootReg.apk` | 49.6 MB | Core system or Google service |
| KEEP | `framework_res_overlay_Network.apk` | `odm/overlay/framework_res_overlay_Network.apk` | 8 KB | System overlay or framework resource |
| KEEP | `com.google.android.modulemetadata.apk` | `product/app/com.google.android.modulemetadata/com.google.android.modulemetadata.apk` | 49 KB | System app or framework component |
| KEEP | `com.google.mainline.adservices.apk` | `product/app/com.google.mainline.adservices/com.google.mainline.adservices.apk` | 21 KB | System app or framework component |
| KEEP | `datastatusnotification.apk` | `product/app/datastatusnotification/datastatusnotification.apk` | 28 KB | System app or framework component |
| KEEP | `uimgbaservice.apk` | `product/app/uimgbaservice/uimgbaservice.apk` | 24 KB | System app or framework component |
| KEEP | `uimremoteclient.apk` | `product/app/uimremoteclient/uimremoteclient.apk` | 124 KB | System app or framework component |
| KEEP | `uimremoteserver.apk` | `product/app/uimremoteserver/uimremoteserver.apk` | 112 KB | System app or framework component |
| KEEP | `CaptivePortalLoginFrameworkOverlay.apk` | `product/overlay/CaptivePortalLoginFrameworkOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `CarrierConfigResCommon_Sys.apk` | `product/overlay/CarrierConfigResCommon_Sys.apk` | 36 KB | System app or framework component |
| KEEP | `CellBroadcastReceiverResCommon_Sys.apk` | `product/overlay/CellBroadcastReceiverResCommon_Sys.apk` | 8 KB | System app or framework component |
| KEEP | `CompanionDeviceManager__nosdcard__auto_generated_characteristics_rro.apk` | `product/overlay/CompanionDeviceManager__nosdcard__auto_generated_characteristics_rro.apk` | 8 KB | System app or framework component |
| KEEP | `DisplayCutoutEmulationCornerOverlay.apk` | `product/overlay/DisplayCutoutEmulationCorner/DisplayCutoutEmulationCornerOverlay.apk` | 20 KB | System overlay or framework resource |
| KEEP | `DisplayCutoutEmulationDoubleOverlay.apk` | `product/overlay/DisplayCutoutEmulationDouble/DisplayCutoutEmulationDoubleOverlay.apk` | 20 KB | System overlay or framework resource |
| KEEP | `DisplayCutoutEmulationHoleOverlay.apk` | `product/overlay/DisplayCutoutEmulationHole/DisplayCutoutEmulationHoleOverlay.apk` | 24 KB | System overlay or framework resource |
| KEEP | `DisplayCutoutEmulationTallOverlay.apk` | `product/overlay/DisplayCutoutEmulationTall/DisplayCutoutEmulationTallOverlay.apk` | 20 KB | System overlay or framework resource |
| KEEP | `DisplayCutoutEmulationWaterfallOverlay.apk` | `product/overlay/DisplayCutoutEmulationWaterfall/DisplayCutoutEmulationWaterfallOverlay.apk` | 24 KB | System overlay or framework resource |
| KEEP | `FontNotoSerifSourceOverlay.apk` | `product/overlay/FontNotoSerifSource/FontNotoSerifSourceOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `FrameworksResCommon_Sys.apk` | `product/overlay/FrameworksResCommon_Sys.apk` | 28 KB | System overlay or framework resource |
| KEEP | `GoogleDocumentsUIOverlay.apk` | `product/overlay/GoogleDocumentsUIOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `GoogleExtServicesConfigOverlay.apk` | `product/overlay/GoogleExtServicesConfigOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `GoogleHealthFitnessFrameworkOverlay.apk` | `product/overlay/GoogleHealthFitnessFrameworkOverlay.apk` | 12 KB | System overlay or framework resource |
| KEEP | `GooglePermissionControllerFrameworkOverlay.apk` | `product/overlay/GooglePermissionControllerFrameworkOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `GooglePermissionControllerOverlay.apk` | `product/overlay/GooglePermissionControllerOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `ModuleMetadataGoogleOverlay.apk` | `product/overlay/ModuleMetadataGoogleOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `NavigationBarMode3ButtonOverlay.apk` | `product/overlay/NavigationBarMode3Button/NavigationBarMode3ButtonOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `NavigationBarModeGesturalOverlay.apk` | `product/overlay/NavigationBarModeGestural/NavigationBarModeGesturalOverlay.apk` | 12 KB | System overlay or framework resource |
| KEEP | `NcmTetheringResCommonGMS_Sys.apk` | `product/overlay/NcmTetheringResCommonGMS_Sys.apk` | 8 KB | Core system or Google service |
| KEEP | `NcmTetheringResCommon_Sys.apk` | `product/overlay/NcmTetheringResCommon_Sys.apk` | 8 KB | System app or framework component |
| KEEP | `NotesRoleEnabledOverlay.apk` | `product/overlay/NotesRoleEnabled/NotesRoleEnabledOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `OplusCarrierConfig.apk` | `product/overlay/OplusCarrierConfig.apk` | 167 KB | System app or framework component |
| KEEP | `SettingsResCommon_Sys.apk` | `product/overlay/SettingsResCommon_Sys.apk` | 16 KB | System app or framework component |
| KEEP | `SystemUIResCommon_Sys.apk` | `product/overlay/SystemUIResCommon_Sys.apk` | 8 KB | System app or framework component |
| KEEP | `TeleService__nosdcard__auto_generated_characteristics_rro.apk` | `product/overlay/TeleService__nosdcard__auto_generated_characteristics_rro.apk` | 21 KB | Core system or Google service |
| KEEP | `TelecommResCommon_Sys.apk` | `product/overlay/TelecommResCommon_Sys.apk` | 8 KB | Core system or Google service |
| KEEP | `TelephonyProvider__nosdcard__auto_generated_characteristics_rro.apk` | `product/overlay/TelephonyProvider__nosdcard__auto_generated_characteristics_rro.apk` | 410 KB | Core system or Google service |
| KEEP | `TelephonyResCommon_Sys.apk` | `product/overlay/TelephonyResCommon_Sys.apk` | 12 KB | System app or framework component |
| KEEP | `TransparentNavigationBarOverlay.apk` | `product/overlay/TransparentNavigationBar/TransparentNavigationBarOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `WifiResCommonMainline_Sys.apk` | `product/overlay/WifiResCommonMainline_Sys.apk` | 12 KB | Core system or Google service |
| KEEP | `WifiResCommon_Sys.apk` | `product/overlay/WifiResCommon_Sys.apk` | 12 KB | Core system or Google service |
| KEEP | `framework-res__nosdcard__auto_generated_characteristics_rro.apk` | `product/overlay/framework-res__nosdcard__auto_generated_characteristics_rro.apk` | 282 KB | System overlay or framework resource |
| KEEP | `BasicDreams.apk` | `system/system/app/BasicDreams/BasicDreams.apk` | 185 KB | System app or framework component |
| KEEP | `Bluetooth.apk` | `system/system/app/Bluetooth/Bluetooth.apk` | 14.3 MB | Core system or Google service |
| KEEP | `BluetoothMidiService.apk` | `system/system/app/BluetoothMidiService/BluetoothMidiService.apk` | 28 KB | Core system or Google service |
| KEEP | `BookmarkProvider.apk` | `system/system/app/BookmarkProvider/BookmarkProvider.apk` | 25 KB | Core system or Google service |
| KEEP | `CameraExtensionsProxy.apk` | `system/system/app/CameraExtensionsProxy/CameraExtensionsProxy.apk` | 156 KB | System app or framework component |
| KEEP | `CaptivePortalLoginGoogle-hdpi.apk` | `system/system/app/CaptivePortalLoginGoogle/CaptivePortalLoginGoogle-hdpi.apk` | 48 KB | System app or framework component |
| KEEP | `CaptivePortalLoginGoogle-ldpi.apk` | `system/system/app/CaptivePortalLoginGoogle/CaptivePortalLoginGoogle-ldpi.apk` | 44 KB | System app or framework component |
| KEEP | `CaptivePortalLoginGoogle-mdpi.apk` | `system/system/app/CaptivePortalLoginGoogle/CaptivePortalLoginGoogle-mdpi.apk` | 44 KB | System app or framework component |
| KEEP | `CaptivePortalLoginGoogle-tvdpi.apk` | `system/system/app/CaptivePortalLoginGoogle/CaptivePortalLoginGoogle-tvdpi.apk` | 68 KB | System app or framework component |
| KEEP | `CaptivePortalLoginGoogle-xhdpi.apk` | `system/system/app/CaptivePortalLoginGoogle/CaptivePortalLoginGoogle-xhdpi.apk` | 48 KB | System app or framework component |
| KEEP | `CaptivePortalLoginGoogle-xxhdpi.apk` | `system/system/app/CaptivePortalLoginGoogle/CaptivePortalLoginGoogle-xxhdpi.apk` | 57 KB | System app or framework component |
| KEEP | `CaptivePortalLoginGoogle-xxxhdpi.apk` | `system/system/app/CaptivePortalLoginGoogle/CaptivePortalLoginGoogle-xxxhdpi.apk` | 57 KB | System app or framework component |
| KEEP | `CaptivePortalLoginGoogle.apk` | `system/system/app/CaptivePortalLoginGoogle/CaptivePortalLoginGoogle.apk` | 1.5 MB | System app or framework component |
| KEEP | `CarrierDefaultApp.apk` | `system/system/app/CarrierDefaultApp/CarrierDefaultApp.apk` | 201 KB | System app or framework component |
| KEEP | `CompanionDeviceManager.apk` | `system/system/app/CompanionDeviceManager/CompanionDeviceManager.apk` | 1.4 MB | System app or framework component |
| KEEP | `CrossDeviceServiceBroker.apk` | `system/system/app/CrossDeviceServiceBroker/CrossDeviceServiceBroker.apk` | 32 KB | System app or framework component |
| KEEP | `EasterEgg.apk` | `system/system/app/EasterEgg/EasterEgg.apk` | 2.1 MB | System app or framework component |
| KEEP | `ExtensionsService.apk` | `system/system/app/ExtensionsService/ExtensionsService.apk` | 61 KB | System app or framework component |
| KEEP | `PacProcessor.apk` | `system/system/app/PacProcessor/PacProcessor.apk` | 16 KB | System app or framework component |
| KEEP | `SimAppDialog.apk` | `system/system/app/SimAppDialog/SimAppDialog.apk` | 432 KB | System app or framework component |
| KEEP | `BuildManifest.apk` | `system/system/etc/security/fsverity/BuildManifest.apk` | 20 KB | System app or framework component |
| KEEP | `framework-res.apk` | `system/system/framework/framework-res.apk` | 33.0 MB | System overlay or framework resource |
| KEEP | `CellBroadcastLegacyApp.apk` | `system/system/priv-app/CellBroadcastLegacyApp/CellBroadcastLegacyApp.apk` | 953 KB | System app or framework component |
| KEEP | `CredentialManager.apk` | `system/system/priv-app/CredentialManager/CredentialManager.apk` | 11.3 MB | System app or framework component |
| KEEP | `DeviceAsWebcam.apk` | `system/system/priv-app/DeviceAsWebcam/DeviceAsWebcam.apk` | 2.2 MB | System app or framework component |
| KEEP | `DeviceDiagnostics.apk` | `system/system/priv-app/DeviceDiagnostics/DeviceDiagnostics.apk` | 14.4 MB | System app or framework component |
| KEEP | `DocumentsUIGoogle-hdpi.apk` | `system/system/priv-app/DocumentsUIGoogle/DocumentsUIGoogle-hdpi.apk` | 76 KB | System app or framework component |
| KEEP | `DocumentsUIGoogle-ldpi.apk` | `system/system/priv-app/DocumentsUIGoogle/DocumentsUIGoogle-ldpi.apk` | 184 KB | System app or framework component |
| KEEP | `DocumentsUIGoogle-mdpi.apk` | `system/system/priv-app/DocumentsUIGoogle/DocumentsUIGoogle-mdpi.apk` | 72 KB | System app or framework component |
| KEEP | `DocumentsUIGoogle-tvdpi.apk` | `system/system/priv-app/DocumentsUIGoogle/DocumentsUIGoogle-tvdpi.apk` | 100 KB | System app or framework component |
| KEEP | `DocumentsUIGoogle-xhdpi.apk` | `system/system/priv-app/DocumentsUIGoogle/DocumentsUIGoogle-xhdpi.apk` | 80 KB | System app or framework component |
| KEEP | `DocumentsUIGoogle-xxhdpi.apk` | `system/system/priv-app/DocumentsUIGoogle/DocumentsUIGoogle-xxhdpi.apk` | 88 KB | System app or framework component |
| KEEP | `DocumentsUIGoogle-xxxhdpi.apk` | `system/system/priv-app/DocumentsUIGoogle/DocumentsUIGoogle-xxxhdpi.apk` | 88 KB | System app or framework component |
| KEEP | `DocumentsUIGoogle.apk` | `system/system/priv-app/DocumentsUIGoogle/DocumentsUIGoogle.apk` | 9.5 MB | System app or framework component |
| KEEP | `DownloadProviderUi.apk` | `system/system/priv-app/DownloadProviderUi/DownloadProviderUi.apk` | 249 KB | Core system or Google service |
| KEEP | `DynamicSystemInstallationService.apk` | `system/system/priv-app/DynamicSystemInstallationService/DynamicSystemInstallationService.apk` | 148 KB | System app or framework component |
| KEEP | `E2eeContactKeysProvider.apk` | `system/system/priv-app/E2eeContactKeysProvider/E2eeContactKeysProvider.apk` | 33 KB | Core system or Google service |
| KEEP | `ExternalStorageProvider.apk` | `system/system/priv-app/ExternalStorageProvider/ExternalStorageProvider.apk` | 60 KB | Core system or Google service |
| KEEP | `FusedLocation.apk` | `system/system/priv-app/FusedLocation/FusedLocation.apk` | 36 KB | System app or framework component |
| KEEP | `InputDevices.apk` | `system/system/priv-app/InputDevices/InputDevices.apk` | 313 KB | System app or framework component |
| KEEP | `IntentResolver.apk` | `system/system/priv-app/IntentResolver/IntentResolver.apk` | 7.5 MB | System app or framework component |
| KEEP | `LocalTransport.apk` | `system/system/priv-app/LocalTransport/LocalTransport.apk` | 32 KB | System app or framework component |
| KEEP | `ManagedProvisioning.apk` | `system/system/priv-app/ManagedProvisioning/ManagedProvisioning.apk` | 5.8 MB | System app or framework component |
| KEEP | `MediaProviderLegacy.apk` | `system/system/priv-app/MediaProviderLegacy/MediaProviderLegacy.apk` | 985 KB | Core system or Google service |
| KEEP | `MtpService.apk` | `system/system/priv-app/MtpService/MtpService.apk` | 1.2 MB | System app or framework component |
| KEEP | `NetworkStackGoogle-arm64_v8a.apk` | `system/system/priv-app/NetworkStackGoogle/NetworkStackGoogle-arm64_v8a.apk` | 495 KB | System app or framework component |
| KEEP | `NetworkStackGoogle.apk` | `system/system/priv-app/NetworkStackGoogle/NetworkStackGoogle.apk` | 1.2 MB | System app or framework component |
| KEEP | `NfcNci.apk` | `system/system/priv-app/NfcNci/NfcNci.apk` | 13.2 MB | Core system or Google service |
| KEEP | `ONS.apk` | `system/system/priv-app/ONS/ONS.apk` | 93 KB | System app or framework component |
| KEEP | `ProxyHandler.apk` | `system/system/priv-app/ProxyHandler/ProxyHandler.apk` | 20 KB | System app or framework component |
| KEEP | `SharedStorageBackup.apk` | `system/system/priv-app/SharedStorageBackup/SharedStorageBackup.apk` | 20 KB | System app or framework component |
| KEEP | `Shell.apk` | `system/system/priv-app/Shell/Shell.apk` | 537 KB | System app or framework component |
| KEEP | `Tag.apk` | `system/system/priv-app/Tag/Tag.apk` | 712 KB | System app or framework component |
| KEEP | `UserDictionaryProvider.apk` | `system/system/priv-app/UserDictionaryProvider/UserDictionaryProvider.apk` | 36 KB | Core system or Google service |
| KEEP | `AccessibilityMenu.apk` | `system_ext/app/AccessibilityMenu/AccessibilityMenu.apk` | 2.6 MB | System app or framework component |
| KEEP | `BTtestmode.apk` | `system_ext/app/BTtestmode/BTtestmode.apk` | 257 KB | System app or framework component |
| KEEP | `Battery.apk` | `system_ext/app/Battery/Battery.apk` | 21.8 MB | Oplus battery service (keep) |
| KEEP | `CertInstaller.apk` | `system_ext/app/CertInstaller/CertInstaller.apk` | 2.2 MB | System app or framework component |
| KEEP | `CrsVcrbtSwitch.apk` | `system_ext/app/CrsVcrbtSwitch/CrsVcrbtSwitch.apk` | 1.7 MB | System app or framework component |
| KEEP | `EidService.apk` | `system_ext/app/EidService/EidService.apk` | 24 KB | System app or framework component |
| KEEP | `Fido2Client.apk` | `system_ext/app/Fido2Client/Fido2Client.apk` | 9.1 MB | System app or framework component |
| KEEP | `FidoAsm.apk` | `system_ext/app/FidoAsm/FidoAsm.apk` | 382 KB | System app or framework component |
| KEEP | `FrameworksUtilsSysService.apk` | `system_ext/app/FrameworksUtilsSysService/FrameworksUtilsSysService.apk` | 80 KB | System overlay or framework resource |
| KEEP | `HTMLViewer.apk` | `system_ext/app/HTMLViewer/HTMLViewer.apk` | 12.0 MB | System app or framework component |
| KEEP | `ImsDataChannelService.apk` | `system_ext/app/ImsDataChannelService/ImsDataChannelService.apk` | 132 KB | Core system or Google service |
| KEEP | `KeyChain.apk` | `system_ext/app/KeyChain/KeyChain.apk` | 2.1 MB | System app or framework component |
| KEEP | `KeyguardClockBase.apk` | `system_ext/app/KeyguardClockBase/KeyguardClockBase.apk` | 7.8 MB | Core system or Google service |
| KEEP | `KeyguardPersonalityClocks.apk` | `system_ext/app/KeyguardPersonalityClocks/KeyguardPersonalityClocks.apk` | 9.2 MB | Core system or Google service |
| KEEP | `KeyguardStyleWidget.apk` | `system_ext/app/KeyguardStyleWidget/KeyguardStyleWidget.apk` | 10.0 MB | Core system or Google service |
| KEEP | `LFEHer.apk` | `system_ext/app/LFEHer/LFEHer.apk` | 286 KB | System app or framework component |
| KEEP | `NetworkSense_plugin_NetPrediction.apk` | `system_ext/app/NetworkSense_plugin_NetPrediction/NetworkSense_plugin_NetPrediction.apk` | 153 KB | System app or framework component |
| KEEP | `NetworkSense_plugin_NetScore.apk` | `system_ext/app/NetworkSense_plugin_NetScore/NetworkSense_plugin_NetScore.apk` | 815 KB | System app or framework component |
| KEEP | `NetworkSense_plugin_NetworkSense.apk` | `system_ext/app/NetworkSense_plugin_NetworkSense/NetworkSense_plugin_NetworkSense.apk` | 2.0 MB | System app or framework component |
| KEEP | `NetworkSense_plugin_NwEstimate.apk` | `system_ext/app/NetworkSense_plugin_NwEstimate/NetworkSense_plugin_NwEstimate.apk` | 174 KB | System app or framework component |
| KEEP | `NotificationCenter.apk` | `system_ext/app/NotificationCenter/NotificationCenter.apk` | 28.0 MB | System app or framework component |
| KEEP | `NtnSatApp.apk` | `system_ext/app/NtnSatApp/NtnSatApp.apk` | 88 KB | System app or framework component |
| KEEP | `Olc.apk` | `system_ext/app/Olc/Olc.apk` | 4.7 MB | System app or framework component |
| KEEP | `OplusAtlasService.apk` | `system_ext/app/OplusAtlasService/OplusAtlasService.apk` | 694 KB | System app or framework component |
| KEEP | `OplusEyeProtect.apk` | `system_ext/app/OplusEyeProtect/OplusEyeProtect.apk` | 13.7 MB | System app or framework component |
| KEEP | `OplusFlexibleWindowUI.apk` | `system_ext/app/OplusFlexibleWindowUI/OplusFlexibleWindowUI.apk` | 8.6 MB | System app or framework component |
| KEEP | `OplusGestureUI.apk` | `system_ext/app/OplusGestureUI/OplusGestureUI.apk` | 28.0 MB | Oplus gesture (currently disabled) |
| KEEP | `OplusLocationService.apk` | `system_ext/app/OplusLocationService/OplusLocationService.apk` | 4.8 MB | System app or framework component |
| KEEP | `OplusMediaController.apk` | `system_ext/app/OplusMediaController/OplusMediaController.apk` | 860 KB | System app or framework component |
| KEEP | `OplusMultiApp.apk` | `system_ext/app/OplusMultiApp/OplusMultiApp.apk` | 9.1 MB | System app or framework component |
| KEEP | `OplusQualityProtect.apk` | `system_ext/app/OplusQualityProtect/OplusQualityProtect.apk` | 1.5 MB | System app or framework component |
| KEEP | `OwkService.apk` | `system_ext/app/OwkService/OwkService.apk` | 57 KB | System app or framework component |
| KEEP | `PowerMonitor.apk` | `system_ext/app/PowerMonitor/PowerMonitor.apk` | 2.8 MB | System app or framework component |
| KEEP | `PowerSaveMode.apk` | `system_ext/app/PowerSaveMode/PowerSaveMode.apk` | 33 KB | System app or framework component |
| KEEP | `QCC.apk` | `system_ext/app/QCC/QCC.apk` | 1.1 MB | System app or framework component |
| KEEP | `QtiTelephonyService.apk` | `system_ext/app/QtiTelephonyService/QtiTelephonyService.apk` | 60 KB | System app or framework component |
| KEEP | `SAUHelper.apk` | `system_ext/app/SAUHelper/SAUHelper.apk` | 33 KB | System app or framework component |
| KEEP | `SafeCenter.apk` | `system_ext/app/SafeCenter/SafeCenter.apk` | 28.4 MB | System app or framework component |
| KEEP | `SecureElement.apk` | `system_ext/app/SecureElement/SecureElement.apk` | 613 KB | System app or framework component |
| KEEP | `SecurityPermission.apk` | `system_ext/app/SecurityPermission/SecurityPermission.apk` | 10.9 MB | System app or framework component |
| KEEP | `SoterService.apk` | `system_ext/app/SoterService/SoterService.apk` | 73 KB | System app or framework component |
| KEEP | `Stk.apk` | `system_ext/app/Stk/Stk.apk` | 7.4 MB | System app or framework component |
| KEEP | `SubsysPlugins_plugin_AppSense.apk` | `system_ext/app/SubsysPlugins_plugin_AppSense/SubsysPlugins_plugin_AppSense.apk` | 321 KB | System app or framework component |
| KEEP | `SubsysPlugins_plugin_BorderPreSearch.apk` | `system_ext/app/SubsysPlugins_plugin_BorderPreSearch/SubsysPlugins_plugin_BorderPreSearch.apk` | 61 KB | System app or framework component |
| KEEP | `SubsysPlugins_plugin_CellMap.apk` | `system_ext/app/SubsysPlugins_plugin_CellMap/SubsysPlugins_plugin_CellMap.apk` | 157 KB | System app or framework component |
| KEEP | `SubsysPlugins_plugin_CellularQoe.apk` | `system_ext/app/SubsysPlugins_plugin_CellularQoe/SubsysPlugins_plugin_CellularQoe.apk` | 1.4 MB | System app or framework component |
| KEEP | `SubsysPlugins_plugin_MotionSense.apk` | `system_ext/app/SubsysPlugins_plugin_MotionSense/SubsysPlugins_plugin_MotionSense.apk` | 557 KB | System app or framework component |
| KEEP | `SubsysPlugins_plugin_WifiQoe.apk` | `system_ext/app/SubsysPlugins_plugin_WifiQoe/SubsysPlugins_plugin_WifiQoe.apk` | 405 KB | Core system or Google service |
| KEEP | `SubsystemApp.apk` | `system_ext/app/SubsystemApp/SubsystemApp.apk` | 1.3 MB | System app or framework component |
| KEEP | `SystemAppUpdateService.apk` | `system_ext/app/SystemAppUpdateService/SystemAppUpdateService.apk` | 7.3 MB | System app or framework component |
| KEEP | `SystemUIPlugin.apk` | `system_ext/app/SystemUIPlugin/SystemUIPlugin.apk` | 7.7 MB | System app or framework component |
| KEEP | `TTSatelliteAuth.apk` | `system_ext/app/TTSatelliteAuth/TTSatelliteAuth.apk` | 37 KB | System app or framework component |
| KEEP | `UAFClient.apk` | `system_ext/app/UAFClient/UAFClient.apk` | 493 KB | System app or framework component |
| KEEP | `UXDesign.apk` | `system_ext/app/UXDesign/UXDesign.apk` | 16.9 MB | System app or framework component |
| KEEP | `WapiCertManage.apk` | `system_ext/app/WapiCertManage/WapiCertManage.apk` | 113 KB | System app or framework component |
| KEEP | `atfwd.apk` | `system_ext/app/atfwd/atfwd.apk` | 56 KB | System app or framework component |
| KEEP | `workloadclassifier.apk` | `system_ext/app/workloadclassifier/workloadclassifier.apk` | 80 KB | System app or framework component |
| KEEP | `BuildManifestSystemExt.apk` | `system_ext/etc/security/fsverity/BuildManifestSystemExt.apk` | 24 KB | System app or framework component |
| KEEP | `oplus-framework-res.apk` | `system_ext/framework/oplus-framework-res.apk` | 11.4 MB | System overlay or framework resource |
| KEEP | `CellBroadcastReceiverModuleOverlay.apk` | `system_ext/overlay/CellBroadcastReceiverModuleOverlay/CellBroadcastReceiverModuleOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `CellBroadcastServiceModuleOverlay.apk` | `system_ext/overlay/CellBroadcastServiceModuleOverlay/CellBroadcastServiceModuleOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `ConnectivityBaseOverlay.apk` | `system_ext/overlay/ConnectivityBaseOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `NetworkStackOverlay.apk` | `system_ext/overlay/NetworkStackOverlay.apk` | 72 KB | System overlay or framework resource |
| KEEP | `OplusBluetoothResource.apk` | `system_ext/overlay/OplusBluetoothResource.apk` | 608 KB | Core system or Google service |
| KEEP | `OplusFrameworkBluetoothResource.apk` | `system_ext/overlay/OplusFrameworkBluetoothResource.apk` | 8 KB | Core system or Google service |
| KEEP | `OplusPermissionControllerOverlay.apk` | `system_ext/overlay/OplusPermissionControllerOverlay/OplusPermissionControllerOverlay.apk` | 25 KB | System overlay or framework resource |
| KEEP | `OplusWifiResourceEx.apk` | `system_ext/overlay/OplusWifiResourceEx.apk` | 25 KB | Core system or Google service |
| KEEP | `SafetyCenterResourcesOverlay.apk` | `system_ext/overlay/SafetyCenterResourcesOverlay/SafetyCenterResourcesOverlay.apk` | 41 KB | System overlay or framework resource |
| KEEP | `SafetyCenterStylesOverlay.apk` | `system_ext/overlay/SafetyCenterStylesOverlay/SafetyCenterStylesOverlay.apk` | 17 KB | System overlay or framework resource |
| KEEP | `ServiceConnectivityResourcesOverlay.apk` | `system_ext/overlay/ServiceConnectivityResourcesOverlay.apk` | 8 KB | System overlay or framework resource |
| KEEP | `framework_res_overlay_Network.apk` | `system_ext/overlay/framework_res_overlay_Network.apk` | 12 KB | System overlay or framework resource |
| KEEP | `AppBooster.apk` | `system_ext/priv-app/AppBooster/AppBooster.apk` | 3.9 MB | System app or framework component |
| KEEP | `AvatarPicker.apk` | `system_ext/priv-app/AvatarPicker/AvatarPicker.apk` | 6.7 MB | System app or framework component |
| KEEP | `BlockedNumberProvider.apk` | `system_ext/priv-app/BlockedNumberProvider/BlockedNumberProvider.apk` | 1.9 MB | Core system or Google service |
| KEEP | `BlurService.apk` | `system_ext/priv-app/BlurService/BlurService.apk` | 1.0 MB | System app or framework component |
| KEEP | `CalendarProvider.apk` | `system_ext/priv-app/CalendarProvider/CalendarProvider.apk` | 1.6 MB | Core system or Google service |
| KEEP | `CallLogBackup.apk` | `system_ext/priv-app/CallLogBackup/CallLogBackup.apk` | 41 KB | System app or framework component |
| KEEP | `CarrierConfig.apk` | `system_ext/priv-app/CarrierConfig/CarrierConfig.apk` | 299 KB | System app or framework component |
| KEEP | `ContactsProvider.apk` | `system_ext/priv-app/ContactsProvider/ContactsProvider.apk` | 20.5 MB | Core system or Google service |
| KEEP | `DFS.apk` | `system_ext/priv-app/DFS/DFS.apk` | 9.2 MB | System app or framework component |
| KEEP | `DownloadProvider.apk` | `system_ext/priv-app/DownloadProvider/DownloadProvider.apk` | 542 KB | Core system or Google service |
| KEEP | `MmsService.apk` | `system_ext/priv-app/MmsService/MmsService.apk` | 2.0 MB | System app or framework component |
| KEEP | `MoseyApp.apk` | `system_ext/priv-app/MoseyApp/MoseyApp.apk` | 3.9 MB | System app or framework component |
| KEEP | `OplusAppPlatform.apk` | `system_ext/priv-app/OplusAppPlatform/OplusAppPlatform.apk` | 606 KB | System app or framework component |
| KEEP | `OplusExSystemService.apk` | `system_ext/priv-app/OplusExSystemService/OplusExSystemService.apk` | 19.6 MB | System app or framework component |
| KEEP | `OplusLauncher.apk` | `system_ext/priv-app/OplusLauncher/OplusLauncher.apk` | 92.3 MB | Core system or Google service |
| KEEP | `OplusNearComm.apk` | `system_ext/priv-app/OplusNearComm/OplusNearComm.apk` | 708 KB | System app or framework component |
| KEEP | `OplusNrMode.apk` | `system_ext/priv-app/OplusNrMode/OplusNrMode.apk` | 84 KB | System app or framework component |
| KEEP | `OplusVirtualComm.apk` | `system_ext/priv-app/OplusVirtualComm/OplusVirtualComm.apk` | 1.3 MB | System app or framework component |
| KEEP | `Settings.apk` | `system_ext/priv-app/Settings/Settings.apk` | 234.0 MB | System overlay or framework resource |
| KEEP | `SettingsIntelligence.apk` | `system_ext/priv-app/SettingsIntelligence/SettingsIntelligence.apk` | 7.2 MB | System app or framework component |
| KEEP | `SettingsProvider.apk` | `system_ext/priv-app/SettingsProvider/SettingsProvider.apk` | 5.7 MB | System overlay or framework resource |
| KEEP | `StatementService.apk` | `system_ext/priv-app/StatementService/StatementService.apk` | 1.9 MB | System app or framework component |
| KEEP | `StdID.apk` | `system_ext/priv-app/StdID/StdID.apk` | 1.0 MB | System app or framework component |
| KEEP | `StorageManager.apk` | `system_ext/priv-app/StorageManager/StorageManager.apk` | 11.3 MB | System app or framework component |
| KEEP | `SubsysInterfacePlugin.apk` | `system_ext/priv-app/SubsysInterfacePlugin/SubsysInterfacePlugin.apk` | 3.4 MB | System app or framework component |
| KEEP | `SystemUI.apk` | `system_ext/priv-app/SystemUI/SystemUI.apk` | 104.9 MB | System overlay or framework resource |
| KEEP | `TeleService.apk` | `system_ext/priv-app/TeleService/TeleService.apk` | 29.5 MB | Core system or Google service |
| KEEP | `Telecom.apk` | `system_ext/priv-app/Telecom/Telecom.apk` | 15.7 MB | Core system or Google service |
| KEEP | `TelephonyProvider.apk` | `system_ext/priv-app/TelephonyProvider/TelephonyProvider.apk` | 1.8 MB | Core system or Google service |
| KEEP | `TrafficMonitor.apk` | `system_ext/priv-app/TrafficMonitor/TrafficMonitor.apk` | 14.4 MB | System app or framework component |
| KEEP | `VirtualCommService.apk` | `system_ext/priv-app/VirtualCommService/VirtualCommService.apk` | 3.4 MB | System app or framework component |
| KEEP | `VpnDialogs.apk` | `system_ext/priv-app/VpnDialogs/VpnDialogs.apk` | 209 KB | System app or framework component |
| KEEP | `WfdService.apk` | `system_ext/priv-app/WfdService/WfdService.apk` | 133 KB | System app or framework component |
| KEEP | `WirelessSettings.apk` | `system_ext/priv-app/WirelessSettings/WirelessSettings.apk` | 21.5 MB | System app or framework component |
| KEEP | `dcf.apk` | `system_ext/priv-app/dcf/dcf.apk` | 16 KB | System app or framework component |
| KEEP | `dpmserviceapp.apk` | `system_ext/priv-app/dpmserviceapp/dpmserviceapp.apk` | 76 KB | System app or framework component |
| KEEP | `ims.apk` | `system_ext/priv-app/ims/ims.apk` | 1.6 MB | Core system or Google service |
| KEEP | `qcrilmsgtunnel.apk` | `system_ext/priv-app/qcrilmsgtunnel/qcrilmsgtunnel.apk` | 88 KB | System app or framework component |
| KEEP | `xrcbservice.apk` | `system_ext/priv-app/xrcbservice/xrcbservice.apk` | 49 KB | System app or framework component |
| KEEP | `xrvdservice.apk` | `system_ext/priv-app/xrvdservice/xrvdservice.apk` | 85 KB | System app or framework component |
| KEEP | `CACertService.apk` | `vendor/app/CACertService/CACertService.apk` | 44 KB | Donor vendor/odm (replaced by LOS23) |
| KEEP | `CneApp.apk` | `vendor/app/CneApp/CneApp.apk` | 320 KB | Donor vendor/odm (replaced by LOS23) |
| KEEP | `IWlanService.apk` | `vendor/app/IWlanService/IWlanService.apk` | 400 KB | Donor vendor/odm (replaced by LOS23) |
| KEEP | `TimeService.apk` | `vendor/app/TimeService/TimeService.apk` | 16 KB | Donor vendor/odm (replaced by LOS23) |
| KEEP | `TrustZoneAccessService.apk` | `vendor/app/TrustZoneAccessService/TrustZoneAccessService.apk` | 48 KB | Donor vendor/odm (replaced by LOS23) |
| KEEP | `FrameworksResTarget_Vendor.apk` | `vendor/overlay/FrameworksResTarget_Vendor.apk` | 12 KB | System overlay or framework resource |
| KEEP | `SecureElementResTarget_Vendor.apk` | `vendor/overlay/SecureElementResTarget_Vendor.apk` | 8 KB | Donor vendor/odm (replaced by LOS23) |
| KEEP | `WifiResMainlineTarget.apk` | `vendor/overlay/WifiResMainlineTarget.apk` | 12 KB | Donor vendor/odm (replaced by LOS23) |
| KEEP | `WifiResTarget.apk` | `vendor/overlay/WifiResTarget.apk` | 12 KB | Donor vendor/odm (replaced by LOS23) |

### Init RC Services (869)

| Decision | Service Name | Partition RC Path | Description |
| --- | --- | --- | --- |
| KEEP | `vendor.power.stats` | `odm/etc/init/android.hardware.power.stats-service.oplus.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus.esim-1-0` | `odm/etc/init/esim@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `bsp_debug` | `odm/etc/init/hw/init.oplus.bsp_debug.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `bsp_us_dump` | `odm/etc/init/hw/init.oplus.bsp_debug.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `WifibdfVersion` | `odm/etc/init/hw/init.oplus.wifi.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `bsp_debug` | `odm/etc/init/hw/init.oplus.wifi.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `execute_ipcb_trace` | `odm/etc/init/hw/init.oplus.wifi.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus_dump_netcfg` | `odm/etc/init/hw/init.oplus.wifi.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifisar` | `odm/etc/init/hw/init.oplus.wifi.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifiserver` | `odm/etc/init/hw/init.oplus.wifi.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifitestdiag` | `odm/etc/init/hw/init.oplus.wifi.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus_diag_mdlog_nrt` | `odm/etc/init/init.network.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus_diag_mdlog_start` | `odm/etc/init/init.network.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus_diag_mdlog_stop` | `odm/etc/init/init.network.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `omcf-radio-sh` | `odm/etc/init/init.omcf.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `omcf-root-sh` | `odm/etc/init/init.omcf.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `omcf-system-sh` | `odm/etc/init/init.omcf.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `changessrfileperm` | `odm/etc/init/init.oplus.bt.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qti-hsuart-debug` | `odm/etc/init/init.oplus.bt.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus_sensor_fb` | `odm/etc/init/init.oplus.sensor.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `touchDaemon` | `odm/etc/init/init.touchDaemon.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `clearWifiDumpFile` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `disableRAControlInULLMode` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `disablebtclog` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `disablefixrate` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `enableRAControlInULLMode` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `enablebtclog` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `enablefixrate` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `pciSpeedHigh` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `pciSpeedNormal` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `rusWifiObjsPreUpgrade` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `rusWifiPreBootCheck` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `setBeamSwitchGPIOHigh` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `setBeamSwitchGPIOLow` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `triggerwifidump` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifiDriverReload` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifiFixedTxpower` | `odm/etc/init/init.vendor.oplus.connectivity.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `soccp_logger_qxdm` | `odm/etc/init/init.vendor.soccp_logger_daemon.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `kpoc_log` | `odm/etc/init/kpoc_log.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `read_feature_map` | `odm/etc/init/mdm_feature.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `update_feature_link` | `odm/etc/init/mdm_feature.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `update_feature_map` | `odm/etc/init/mdm_feature.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `update_single_sim_config` | `odm/etc/init/mdm_feature.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.nfc_hal_service` | `odm/etc/init/nfc-service-nxp.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `occe_create` | `odm/etc/init/occe_create.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `lowram_device_setup` | `odm/etc/init/oplus_performance.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.oplus.ormsHalService-aidl-default` | `odm/etc/init/ormsHalService-default.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `copyDcsOlog` | `odm/etc/init/subsys_daemon.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `mtk-modem-daemon-0` | `odm/etc/init/subsys_daemon.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qti-modem-daemon-0` | `odm/etc/init/subsys_daemon.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qti-modem-daemon-1` | `odm/etc/init/subsys_daemon.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `subsys-sh` | `odm/etc/init/subsys_daemon.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.misc-aidl-1` | `odm/etc/init/vendor-oplus-hardware-misc-V1-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.oplusSensor-aidl-1` | `odm/etc/init/vendor-oplus-hardware-oplusSensor-V1-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus.performance.hal.service-1-0` | `odm/etc/init/vendor-oplus-hardware-performance-V1-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus.powermonitor.hal.service-1-0` | `odm/etc/init/vendor-oplus-hardware-power-powermonitor-V1-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.touch-aidl-1` | `odm/etc/init/vendor-oplus-hardware-touch-V2-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus.transfer-1-0` | `odm/etc/init/vendor-oplus-hardware-transfer@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `transmessage-V1` | `odm/etc/init/vendor-oplus-hardware-transmessage-V1-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `face_hal` | `odm/etc/init/vendor.oplus.hardware.biometrics.face@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `fps_hal` | `odm/etc/init/vendor.oplus.hardware.biometrics.fingerprint@2.1-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `fpay_hal` | `odm/etc/init/vendor.oplus.hardware.biometrics.fingerprintpay@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus.cammidasservice-1-0` | `odm/etc/init/vendor.oplus.hardware.cammidasservice@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `gauged` | `odm/etc/init/vendor.oplus.hardware.charger-V11-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus_charger_hal_service` | `odm/etc/init/vendor.oplus.hardware.charger-V11-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ufcsd` | `odm/etc/init/vendor.oplus.hardware.charger-V11-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wlschgd` | `odm/etc/init/vendor.oplus.hardware.charger-V11-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `hal_cryptoeng_oplus` | `odm/etc/init/vendor.oplus.hardware.cryptoeng@1.0-service_FDE.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `displaypanelfeature-service` | `odm/etc/init/vendor.oplus.hardware.displaypanelfeature-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `fido2ca` | `odm/etc/init/vendor.oplus.hardware.fido.fido2ca@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `fidoca` | `odm/etc/init/vendor.oplus.hardware.fido.fidoca@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `gameopt_hal_service-1-0` | `odm/etc/init/vendor.oplus.hardware.gameopt-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `opluslocation_aidl_hal_service` | `odm/etc/init/vendor.oplus.hardware.location_aidl-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `nfcExtnsService` | `odm/etc/init/vendor.oplus.hardware.nfcExtns-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplusnfc_aidl_hal_service` | `odm/etc/init/vendor.oplus.hardware.nfc_aidl-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus.hardware.olc-2-0` | `odm/etc/init/vendor.oplus.hardware.olc2-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `riskdetect` | `odm/etc/init/vendor.oplus.hardware.riskdetect-V1-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus.rpmh.hal.service-1-0` | `odm/etc/init/vendor.oplus.hardware.rpmh-V1-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.urcc-hal-aidl` | `odm/etc/init/vendor.oplus.hardware.urcc-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oplus_wifi_aidl_service` | `odm/etc/init/vendor.oplus.hardware.wifi-aidl-service-qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `OplusSysDaemon` | `odm/etc/init/vendor_engineermode.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `startDiagSocket` | `odm/etc/init/vendor_engineermode.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `stopDiagSocket` | `odm/etc/init/vendor_engineermode.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.oplus.vibrator` | `odm/etc/init/vibrator-default.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `init.oplus.nandswap.sh` | `product/etc/init/init.oplus.nandswap.rc` | Core Android/Oplus init daemon |
| KEEP | `init.oplus.nandswap_post-fs-data.sh` | `product/etc/init/init.oplus.nandswap.rc` | Core Android/Oplus init daemon |
| KEEP | `vendor_sys_qti_display` | `product/etc/init/init.qti.display.rc` | Core Android/Oplus init daemon |
| KEEP | `vendor.qvirtservice` | `product/etc/init/vendor.qti.qvirt-service.rc` | Core Android/Oplus init daemon |
| KEEP | `vendor.qvirtservice_rs` | `product/etc/init/vendor.qti.qvirt-service_rs.rc` | Core Android/Oplus init daemon |
| KEEP | `system_aconfigd_platform_init` | `system/system/etc/init/aconfigd.rc` | Core Android/Oplus init daemon |
| KEEP | `system_aconfigd_socket_service` | `system/system/etc/init/aconfigd.rc` | Core Android/Oplus init daemon |
| KEEP | `system_suspend` | `system/system/etc/init/android.system.suspend-service.rc` | Core Android/Oplus init daemon |
| KEEP | `apexd` | `system/system/etc/init/apexd.rc` | Core Android/Oplus init daemon |
| KEEP | `apexd-bootstrap` | `system/system/etc/init/apexd.rc` | Core Android/Oplus init daemon |
| KEEP | `apexd-snapshotde` | `system/system/etc/init/apexd.rc` | Core Android/Oplus init daemon |
| KEEP | `audioserver` | `system/system/etc/init/audioserver.rc` | Core Android/Oplus init daemon |
| KEEP | `blank_screen` | `system/system/etc/init/blank_screen.rc` | Core Android/Oplus init daemon |
| KEEP | `cameraserver` | `system/system/etc/init/cameraserver.rc` | Core Android/Oplus init daemon |
| KEEP | `cppreopts` | `system/system/etc/init/cppreopts.rc` | Core Android/Oplus init daemon |
| KEEP | `credstore` | `system/system/etc/init/credstore.rc` | Core Android/Oplus init daemon |
| KEEP | `dmesgd` | `system/system/etc/init/dmesgd.rc` | Core Android/Oplus init daemon |
| KEEP | `drm` | `system/system/etc/init/drmserver.rc` | Core Android/Oplus init daemon |
| KEEP | `drm64` | `system/system/etc/init/drmserver.rc` | Core Android/Oplus init daemon |
| KEEP | `gatekeeperd` | `system/system/etc/init/gatekeeperd.rc` | Core Android/Oplus init daemon |
| KEEP | `gpu` | `system/system/etc/init/gpuservice.rc` | Core Android/Oplus init daemon |
| KEEP | `gsid` | `system/system/etc/init/gsid.rc` | Core Android/Oplus init daemon |
| KEEP | `heapprofd` | `system/system/etc/init/heapprofd.rc` | Core Android/Oplus init daemon |
| KEEP | `heapprofd_secondary` | `system/system/etc/init/heapprofd.rc` | Core Android/Oplus init daemon |
| KEEP | `boringssl_self_test32` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `boringssl_self_test64` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `boringssl_self_test_apex32` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `boringssl_self_test_apex64` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `bspFwUpdate` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `console` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `horae` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `ioscheduler_switch` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `quickboot` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `rf_ddr_aging_sys` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `storaged_RecordEndIoinfo` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `storaged_RecordStartIoinfo` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `sys_opex_postinstall` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `ueventd` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `vnd_opex_postinstall` | `system/system/etc/init/hw/init.rc` | Core Android/Oplus init daemon |
| KEEP | `adbd` | `system/system/etc/init/hw/init.usb.rc` | Core Android/Oplus init daemon |
| KEEP | `zygote` | `system/system/etc/init/hw/init.zygote32.rc` | Core Android/Oplus init daemon |
| KEEP | `zygote` | `system/system/etc/init/hw/init.zygote64.rc` | Core Android/Oplus init daemon |
| KEEP | `media64` | `system/system/etc/init/hw/mediaserver.zygote64.rc` | Core Android/Oplus init daemon |
| KEEP | `media32` | `system/system/etc/init/hw/mediaserver.zygote64_32.rc` | Core Android/Oplus init daemon |
| KEEP | `media` | `system/system/etc/init/hw/mediaserverwrapper.rc` | Core Android/Oplus init daemon |
| KEEP | `idmap2d` | `system/system/etc/init/idmap2d.rc` | Core Android/Oplus init daemon |
| KEEP | `incidentd` | `system/system/etc/init/incidentd.rc` | Core Android/Oplus init daemon |
| KEEP | `installd` | `system/system/etc/init/installd.rc` | Core Android/Oplus init daemon |
| KEEP | `keystore2` | `system/system/etc/init/keystore2.rc` | Core Android/Oplus init daemon |
| KEEP | `llkd-0` | `system/system/etc/init/llkd.rc` | Core Android/Oplus init daemon |
| KEEP | `lmkd` | `system/system/etc/init/lmkd.rc` | Core Android/Oplus init daemon |
| KEEP | `lpdumpd` | `system/system/etc/init/lpdumpd.rc` | Core Android/Oplus init daemon |
| KEEP | `mdnsd` | `system/system/etc/init/mdnsd.rc` | Core Android/Oplus init daemon |
| KEEP | `mediaextractor` | `system/system/etc/init/mediaextractor.rc` | Core Android/Oplus init daemon |
| KEEP | `mediametrics` | `system/system/etc/init/mediametrics.rc` | Core Android/Oplus init daemon |
| KEEP | `misctrl` | `system/system/etc/init/misctrl.rc` | Core Android/Oplus init daemon |
| KEEP | `bpfloader` | `system/system/etc/init/netbpfload.rc` | Core Android/Oplus init daemon |
| KEEP | `netd` | `system/system/etc/init/netd.rc` | Core Android/Oplus init daemon |
| KEEP | `odsign` | `system/system/etc/init/odsign.rc` | Core Android/Oplus init daemon |
| KEEP | `prefetch_record` | `system/system/etc/init/prefetch.rc` | Core Android/Oplus init daemon |
| KEEP | `prefetch_replay` | `system/system/etc/init/prefetch.rc` | Core Android/Oplus init daemon |
| KEEP | `prng_seeder` | `system/system/etc/init/prng_seeder.rc` | Core Android/Oplus init daemon |
| KEEP | `rss_hwm_reset` | `system/system/etc/init/rss_hwm_reset.rc` | Core Android/Oplus init daemon |
| KEEP | `servicemanager` | `system/system/etc/init/servicemanager.rc` | Core Android/Oplus init daemon |
| KEEP | `snapuserd` | `system/system/etc/init/snapuserd.rc` | Core Android/Oplus init daemon |
| KEEP | `snapuserd_proxy` | `system/system/etc/init/snapuserd.rc` | Core Android/Oplus init daemon |
| KEEP | `storaged` | `system/system/etc/init/storaged.rc` | Core Android/Oplus init daemon |
| KEEP | `surfaceflinger` | `system/system/etc/init/surfaceflinger.rc` | Core Android/Oplus init daemon |
| KEEP | `tombstoned` | `system/system/etc/init/tombstoned.rc` | Core Android/Oplus init daemon |
| KEEP | `clear-bcb` | `system/system/etc/init/uncrypt.rc` | Core Android/Oplus init daemon |
| KEEP | `setup-bcb` | `system/system/etc/init/uncrypt.rc` | Core Android/Oplus init daemon |
| KEEP | `uncrypt` | `system/system/etc/init/uncrypt.rc` | Core Android/Oplus init daemon |
| KEEP | `update_verifier` | `system/system/etc/init/update_verifier.rc` | Core Android/Oplus init daemon |
| KEEP | `usbd` | `system/system/etc/init/usbd.rc` | Core Android/Oplus init daemon |
| KEEP | `virtual_camera` | `system/system/etc/init/virtual_camera.hal.rc` | Core Android/Oplus init daemon |
| KEEP | `vendor.virtual_keyboard` | `system/system/etc/init/virtual_keyboard.rc` | Core Android/Oplus init daemon |
| KEEP | `vold` | `system/system/etc/init/vold.rc` | Core Android/Oplus init daemon |
| KEEP | `wificond` | `system/system/etc/init/wificond.rc` | Core Android/Oplus init daemon |
| KEEP | `hidl_memory` | `system_ext/etc/init/android.hidl.allocator@1.0-service.rc` | Core Android/Oplus init daemon |
| KEEP | `atlasservice` | `system_ext/etc/init/atlasservice.rc` | Core Android/Oplus init daemon |
| KEEP | `audiodumpinfo` | `system_ext/etc/init/audiodumpinfo.rc` | Core Android/Oplus init daemon |
| KEEP | `sigmahal` | `system_ext/etc/init/com.qualcomm.qti.sigma_miracast@1.0-service.rc` | Core Android/Oplus init daemon |
| KEEP | `sigmahal64` | `system_ext/etc/init/com.qualcomm.qti.sigma_miracast@1.0-service.rc` | Core Android/Oplus init daemon |
| KEEP | `datafree` | `system_ext/etc/init/datafree.rc` | Core Android/Oplus init daemon |
| KEEP | `cleanlog` | `system_ext/etc/init/debuglog_common.rc` | Core Android/Oplus init daemon |
| KEEP | `copy_aging_resource` | `system_ext/etc/init/debuglog_common.rc` | Core Android/Oplus init daemon |
| KEEP | `debug_assert_tip` | `system_ext/etc/init/debuglog_common.rc` | Core Android/Oplus init daemon |
| KEEP | `dump_mem_info` | `system_ext/etc/init/debuglog_common.rc` | Core Android/Oplus init daemon |
| KEEP | `log_observer` | `system_ext/etc/init/debuglog_common.rc` | Core Android/Oplus init daemon |
| KEEP | `reserve_collect` | `system_ext/etc/init/debuglog_common.rc` | Core Android/Oplus init daemon |
| KEEP | `chmod_customer_path` | `system_ext/etc/init/debuglog_customer.rc` | Core Android/Oplus init daemon |
| KEEP | `customer_event` | `system_ext/etc/init/debuglog_customer.rc` | Core Android/Oplus init daemon |
| KEEP | `customer_kernel` | `system_ext/etc/init/debuglog_customer.rc` | Core Android/Oplus init daemon |
| KEEP | `customer_radio` | `system_ext/etc/init/debuglog_customer.rc` | Core Android/Oplus init daemon |
| KEEP | `audioLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `audioLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `bluetoothLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `bluetoothLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `cameraLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `cameraLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `chargeLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `chargeLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `fingerprintLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `fingerprintLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `gpsLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `gpsLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `inputLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `inputLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `networkLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `networkLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `perfLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `perfLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `powerLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `powerLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `sensorLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `sensorLogOffAlways` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `sensorLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `sensorLogOnAlways` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `stabilityLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `stabilityLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `thirdpartLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `thirdpartLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `touchscreenLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `touchscreenLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `wlanLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `wlanLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_defrag` | `system_ext/etc/init/defrag.rc` | Core Android/Oplus init daemon |
| KEEP | `dpmd` | `system_ext/etc/init/dpmd.rc` | Core Android/Oplus init daemon |
| KEEP | `hans` | `system_ext/etc/init/hans.rc` | Core Android/Oplus init daemon |
| KEEP | `horae` | `system_ext/etc/init/horae.rc` | Core Android/Oplus init daemon |
| KEEP | `hwservicemanager` | `system_ext/etc/init/hwservicemanager.rc` | Core Android/Oplus init daemon |
| KEEP | `ofm-service` | `system_ext/etc/init/init.ofm.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_addcgroup_normal` | `system_ext/etc/init/init.oplus.addcgroup.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_addcgroup_special` | `system_ext/etc/init/init.oplus.addcgroup.rc` | Core Android/Oplus init daemon |
| KEEP | `replace_splash_logo` | `system_ext/etc/init/init.oplus.custom_logo.rc` | Core Android/Oplus init daemon |
| KEEP | `adspglink` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `backup_minidumplog` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `binder_infos_capture` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `binderinfocapture` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `binderthreadfullcapture` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `cameraloginit` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `catSuspendMode` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `catchBattertFccForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `catchBinderInfoForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `catchClockForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `catchInterruptsInfoForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `catchTimerfdInfoForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `catchTopInfoForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `catchViolatorInfo` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `catchWXlogForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `catch_nfw_info` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `cdspglink` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `checkAndResetSuspendMode` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `copyBrowserXlogForMemLeak` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `copyEapBinderInfo` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `copyTheiaBinderInfo` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `copyWXlogForMemLeak` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `copyXlogForTheia` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `copybinderinfo` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `create_black_bright_check_file` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `customdmesg` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `disableClkDebugSuspend` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `disableRegulatorDebugSuspend` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `disableSmptpStats` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `disableSystemServerFreezeOrder` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `disableTimerfdStats` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `displayLog` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dmaprocsforhealth` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dump_switch_from_ssr_to_minidump` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dump_switch_modemssr` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dump_switch_off` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dump_switch_on` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dump_wm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dumpenvironment` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dumpoff` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dumpon` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dumpsysBatterystatsCheckinForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dumpsysBatterystatsForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dumpsysBatterystatsOplusCheckinForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dumpsysHansHistoryForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dumpsysMediaForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dumpsysSensorserviceForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `dumpsysSurfaceFlingerForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `eapCopyWXlog` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `enableClkDebugSuspend` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `enableRegulatorDebugSuspend` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `enableSmptpStats` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `enableSystemServerFreezeOrder` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `enableTimerfdStats` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `eventcache` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `fingerprintcache` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `fingerprintlog` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `fplogcache` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `fplogqess` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `generate_runtime_prop` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `getPropForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `gettpinfo` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `gettpserviceinfo` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `initcache` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `initopluslog` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `inittpdebug` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `kernelcache` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `logcuschmod` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `logcusevent` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `logcusqmistart` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `logcusqmistop` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `logcusradio` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `meminfoforhealth` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `modemglink` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `modemqrtr` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `npuqrtr` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oidtlogs` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `olcpackupminidump` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `onbootlog` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_compact_memory` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplussync` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `opmgetcpufreq` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `opmgetdmesg` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `opmgetps` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `packupminidump` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `perf_record` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `qmilogoff` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `qmilogon` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `qrtrlookupforopm` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `radiocache` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `readdump` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `receiverinfocapture` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `resetSmptpStats` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `resetlogpath` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `sensorAdspLogOn` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `sensorSlpiLogOn` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `sensorqrtr` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `settplevel` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `slabinfoforhealth` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `slpiglink` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `slpiqrtr` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `ssrSlpiDump` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `startSsLogPower` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `storesveltelog` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `svelteforhealth` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `thermal_top` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `tranferPowerRelated` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `tranfer_anr` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `tranfer_tomb` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `wifi_minidump` | `system_ext/etc/init/init.oplus.debug.rc` | Core Android/Oplus init daemon |
| KEEP | `onbootlog` | `system_ext/etc/init/init.oplus.rootdir.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_app_data` | `system_ext/etc/init/init.oplus.rootdir.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_sensor_fb` | `system_ext/etc/init/init.oplus.rootdir.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_system_clear` | `system_ext/etc/init/init.oplus.rootdir.rc` | Core Android/Oplus init daemon |
| KEEP | `qmi_master_stats_service` | `system_ext/etc/init/init.oplus.rootdir.rc` | Core Android/Oplus init daemon |
| KEEP | `rbr_rescue_party` | `system_ext/etc/init/init.oplus.rootdir.rc` | Core Android/Oplus init daemon |
| KEEP | `zygote_c` | `system_ext/etc/init/init.oplus.rootdir.rc` | Core Android/Oplus init daemon |
| KEEP | `zygote_ocomp` | `system_ext/etc/init/init.oplus.rootdir.rc` | Core Android/Oplus init daemon |
| KEEP | `initupgradebeta` | `system_ext/etc/init/init.oplus.upgradebeta.rc` | Core Android/Oplus init daemon |
| KEEP | `resetusertype` | `system_ext/etc/init/init.oplus.upgradebeta.rc` | Core Android/Oplus init daemon |
| KEEP | `videologmtkc2off` | `system_ext/etc/init/init.oplus.video.rc` | Core Android/Oplus init daemon |
| KEEP | `videologmtkc2on` | `system_ext/etc/init/init.oplus.video.rc` | Core Android/Oplus init daemon |
| KEEP | `videologqcomc2off` | `system_ext/etc/init/init.oplus.video.rc` | Core Android/Oplus init daemon |
| KEEP | `videologqcomc2on` | `system_ext/etc/init/init.oplus.video.rc` | Core Android/Oplus init daemon |
| KEEP | `zygote_tango` | `system_ext/etc/init/init.otranslator.zygote.rc` | Core Android/Oplus init daemon |
| KEEP | `captureWifiAndroidLog` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `collectBtSwitchLog` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `collectWifiSwitchLog` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `collectwifidmesg` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `collectwifidmesgrooot` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `collectwifidmesgroootwifiswitch` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `copyPreloadGattDB` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `copySnifferLogToSdcard` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `countAlwaysOnHciLog` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `countCachedHciLog` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `disablewifidump` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `enablewifidump` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_dump_netconfig` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_dump_owm` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_dump_selfcure` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `packBtSwitchLog` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `packWifiSwitchLog` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `rusWifiBootCheck` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `rusWifiFileTransfer` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `rusWifiObjsUpgrade` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `stopWifiAndroidLog` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `touchwifidumpfinishfile` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `uploadBtSSRDump` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `uploadCachedHciLog` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `wifi_cool_reset` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Core Android/Oplus init daemon |
| KEEP | `mem_test_tools` | `system_ext/etc/init/init.sys.oplus.mem.rc` | Core Android/Oplus init daemon |
| KEEP | `mm_cont_pte_hugepage` | `system_ext/etc/init/init.sys.oplus.mem.rc` | Core Android/Oplus init daemon |
| KEEP | `mm_dynamic_readahead` | `system_ext/etc/init/init.sys.oplus.mem.rc` | Core Android/Oplus init daemon |
| KEEP | `mm_set_feature_disable1` | `system_ext/etc/init/init.sys.oplus.mem.rc` | Core Android/Oplus init daemon |
| KEEP | `mm_uxmem_opt` | `system_ext/etc/init/init.sys.oplus.mem.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_mm_configure` | `system_ext/etc/init/init.sys.oplus.mm.rc` | Core Android/Oplus init daemon |
| KEEP | `iopgp` | `system_ext/etc/init/iopgp.rc` | Core Android/Oplus init daemon |
| KEEP | `kswapdstatd` | `system_ext/etc/init/kswapdstatd.rc` | Core Android/Oplus init daemon |
| KEEP | `mempressured` | `system_ext/etc/init/mempressured.rc` | Core Android/Oplus init daemon |
| KEEP | `midasd` | `system_ext/etc/init/midasd.rc` | Core Android/Oplus init daemon |
| KEEP | `ostats_bds` | `system_ext/etc/init/midasd.rc` | Core Android/Oplus init daemon |
| KEEP | `mmlistservice` | `system_ext/etc/init/mmlistservice.rc` | Core Android/Oplus init daemon |
| KEEP | `oiface` | `system_ext/etc/init/oiface.rc` | Core Android/Oplus init daemon |
| KEEP | `ood` | `system_ext/etc/init/ood.rc` | Core Android/Oplus init daemon |
| KEEP | `oplusHmbirdBpfManager` | `system_ext/etc/init/oplusHmbirdBpfManager.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_kswapd_profile` | `system_ext/etc/init/oplus_kswapd_profile.rc` | Core Android/Oplus init daemon |
| KEEP | `get_touchpanel_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_copy_logs` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_deal_log_too_large` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_aplog` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_audio_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_bt_hci_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_bt_ssrdump_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_events_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_hecate_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_kernel_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_minidump_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_mtk_rebootdb_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_nwatchcall_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_phoenix_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_radio_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_shutdown_detect_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_storage_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_system_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_tee_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `olc_get_theia_log` | `system_ext/etc/init/oplus_log_olc.rc` | Core Android/Oplus init daemon |
| KEEP | `bmcpu_openmp_disable` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `bmcpu_openmp_enable` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `default_cpuset` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_read_cpuset_mt6895` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_read_cpuset_mt6983` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_read_cpuset_sm6225` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_read_cpuset_sm6375` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_read_cpuset_sm7325` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_read_cpuset_sm7675` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_read_cpuset_sm8250` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_read_cpuset_sm8550` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_write_cpuset_mt6895` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_write_cpuset_mt6983` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_write_cpuset_sm6225` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_write_cpuset_sm6375` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_write_cpuset_sm7325` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_write_cpuset_sm7675` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_write_cpuset_sm8250` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `random_write_cpuset_sm8550` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `thpoff` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `thpon` | `system_ext/etc/init/oplus_performance_bench.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_binder_async_ux_disable` | `system_ext/etc/init/oplus_system_debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_binder_async_ux_enable` | `system_ext/etc/init/oplus_system_debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_cpuctl_extension_disable` | `system_ext/etc/init/oplus_system_debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_cpuctl_extension_enable` | `system_ext/etc/init/oplus_system_debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_cpuctl_extension_get` | `system_ext/etc/init/oplus_system_debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_fulldump_disable` | `system_ext/etc/init/oplus_system_debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_fulldump_enable` | `system_ext/etc/init/oplus_system_debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_fulldump_get` | `system_ext/etc/init/oplus_system_debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_page_owner_disable` | `system_ext/etc/init/oplus_system_debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_page_owner_enable` | `system_ext/etc/init/oplus_system_debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_page_owner_get` | `system_ext/etc/init/oplus_system_debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_system_debug_clear` | `system_ext/etc/init/oplus_system_debug.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_system_debug_get` | `system_ext/etc/init/oplus_system_debug.rc` | Core Android/Oplus init daemon |
| KEEP | `opluscvtmanager` | `system_ext/etc/init/opluscvt.rc` | Core Android/Oplus init daemon |
| KEEP | `opluscvtunwind` | `system_ext/etc/init/opluscvt.rc` | Core Android/Oplus init daemon |
| KEEP | `ordump_clean` | `system_ext/etc/init/ordump_init.rc` | Core Android/Oplus init daemon |
| KEEP | `ordump_create` | `system_ext/etc/init/ordump_init.rc` | Core Android/Oplus init daemon |
| KEEP | `ordump_init` | `system_ext/etc/init/ordump_init.rc` | Core Android/Oplus init daemon |
| KEEP | `ostats_pullerd` | `system_ext/etc/init/ostats_pullerd.rc` | Core Android/Oplus init daemon |
| KEEP | `ostats_tpd` | `system_ext/etc/init/ostats_tpd.rc` | Core Android/Oplus init daemon |
| KEEP | `vendor.perfservice` | `system_ext/etc/init/perfservice.rc` | Core Android/Oplus init daemon |
| KEEP | `clear_pmic_history` | `system_ext/etc/init/pmic_history_clear.rc` | Core Android/Oplus init daemon |
| KEEP | `qsguard` | `system_ext/etc/init/qsguard.rc` | Core Android/Oplus init daemon |
| KEEP | `vendor.qspmsvc` | `system_ext/etc/init/qspmsvc.rc` | Core Android/Oplus init daemon |
| KEEP | `rad` | `system_ext/etc/init/rad.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_abnormal_reboot_records` | `system_ext/etc/init/self_init_abnormal_reboot_record.rc` | Core Android/Oplus init daemon |
| KEEP | `bsp_kevent` | `system_ext/etc/init/self_init_bsp_kevent.rc` | Core Android/Oplus init daemon |
| KEEP | `hephaestus` | `system_ext/etc/init/self_init_hephaestus.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_last_boot_reasons` | `system_ext/etc/init/self_init_last_boot_reason.rc` | Core Android/Oplus init daemon |
| KEEP | `rebootdetectcapture` | `system_ext/etc/init/self_init_last_boot_reason.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_suspend_resume_monitors` | `system_ext/etc/init/self_init_theia.rc` | Core Android/Oplus init daemon |
| KEEP | `oplus_theias` | `system_ext/etc/init/self_init_theia.rc` | Core Android/Oplus init daemon |
| KEEP | `theia_screen_monitor` | `system_ext/etc/init/self_init_theia_screen_monitor.rc` | Core Android/Oplus init daemon |
| KEEP | `storage_tracing` | `system_ext/etc/init/storage_tracing.rc` | Core Android/Oplus init daemon |
| KEEP | `supersize` | `system_ext/etc/init/supersize.rc` | Core Android/Oplus init daemon |
| KEEP | `vendor.sxrauxd` | `system_ext/etc/init/sxrauxd_ext.rc` | Core Android/Oplus init daemon |
| KEEP | `tcmd` | `system_ext/etc/init/tcmd.rc` | Core Android/Oplus init daemon |
| KEEP | `vendor.usbudev` | `system_ext/etc/init/usbudev.rc` | Core Android/Oplus init daemon |
| KEEP | `qccsyshal@1.2-service` | `system_ext/etc/init/vendor.qti.hardware.qccsyshal@1.2-service.rc` | Core Android/Oplus init daemon |
| KEEP | `wfdservice` | `system_ext/etc/init/wfdservice.rc` | Core Android/Oplus init daemon |
| KEEP | `wfdservice64` | `system_ext/etc/init/wfdservice.rc` | Core Android/Oplus init daemon |
| KEEP | `vendor.audio-hal` | `vendor/etc/init/android.hardware.audio.service_64.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.bluetooth-1-0-qti` | `vendor/etc/init/android.hardware.bluetooth@1.0-service-qti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.boot-qti` | `vendor/etc/init/android.hardware.boot-service.qti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.drm-clearkey-service` | `vendor/etc/init/android.hardware.drm-service.clearkey.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wfdhdcphalservice` | `vendor/etc/init/android.hardware.drm@1.1-service.wfdhdcp.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.gatekeeper_default` | `vendor/etc/init/android.hardware.gatekeeper-service-qti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `gnss_service` | `vendor/etc/init/android.hardware.gnss-aidl-service-qti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.charger` | `vendor/etc/init/android.hardware.health-service.qti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.health-default` | `vendor/etc/init/android.hardware.health-service.qti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.identity` | `vendor/etc/init/android.hardware.identity-service-qti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.power` | `vendor/etc/init/android.hardware.power-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.keymint-qti` | `vendor/etc/init/android.hardware.security.keymint-service-qti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.sensors-hal-multihal` | `vendor/etc/init/android.hardware.sensors-service-multihal.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.thermal-hal` | `vendor/etc/init/android.hardware.thermal-service.qti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.usb-hal` | `vendor/etc/init/android.hardware.usb-service.qti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.wifi_hal_legacy` | `vendor/etc/init/android.hardware.wifi-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wpa_supplicant` | `vendor/etc/init/android.hardware.wifi.supplicant-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `boringssl_self_test32_vendor` | `vendor/etc/init/boringssl_self_test.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `boringssl_self_test64_vendor` | `vendor/etc/init/boringssl_self_test.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.cas-default` | `vendor/etc/init/cas-default.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.cnd` | `vendor/etc/init/cnd.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifidisplayhalservice` | `vendor/etc/init/com.qualcomm.qti.wifidisplayhal@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.dataadpl` | `vendor/etc/init/dataadpl.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.dataqti` | `vendor/etc/init/dataqti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.diagcommd` | `vendor/etc/init/diagcommd.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.dlsc` | `vendor/etc/init/dlsc.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dpmQmiMgr` | `vendor/etc/init/dpmQmiMgr.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `feature_enabler_client` | `vendor/etc/init/feature_enabler_client.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `hostapd` | `vendor/etc/init/hostapd.android.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `WifibdfVersion` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `battery_monitor` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `bugreport` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `charger` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `cnss-daemon` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_bond0` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_bt-pan` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_p2p` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_wigig0` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_wlan0` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `diag_mdlog_start` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `diag_mdlog_stop` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `esepmdaemon` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `hostapd_fst` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iop` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_bond0` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_bt-pan` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_p2p` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_wigig0` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_wlan0` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `irsc_util` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `loc_launcher` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `mlid` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `nqnfcinfo` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `poweroffhandler` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `profiler_daemon` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ptt_ffbm` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ptt_socket_app` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcom-c_core-sh` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcom-c_main-sh` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcom-post-boot` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcom-sh` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcomsysd` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qlogd` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qmiproxy` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qseeproxydaemon` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qti-testscripts` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qvop-daemon` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ssgqmigd` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `time_daemon` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.LKCore-dbg` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.LKCore-rel` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.atfwd` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio-hal` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.hbtp` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.move_wifi_data` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.msm_irqbal_lb` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.msm_irqbalance` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.msm_irqbl_sdm630` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.power_off_alarm` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qrtr-ns` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ril-daemon2` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ril-daemon3` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.sensingdaemon` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ss_ramdump` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ssr_diag` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ssr_setup` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.wigig_supplicant` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vm_bms` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi-crda` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi-sdio-on` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi_diag_stop` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi_ftm` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi_ftmd` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wififtm` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifihwftm` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifirfmodetest` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifiserver` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifitestdiag` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wigignpt` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wpa_supplicant` | `vendor/etc/init/hw/init.at.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.mdm_launcher` | `vendor/etc/init/hw/init.at.target.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.pd_mapper` | `vendor/etc/init/hw/init.at.target.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.per_mgr` | `vendor/etc/init/hw/init.at.target.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.per_proxy` | `vendor/etc/init/hw/init.at.target.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `fastmmi` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `mmi_diag` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc1` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc101` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc102` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc103` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc104` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc11` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc16` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc17` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc18` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc19` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc2` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc20` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc21` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc222` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc225` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc228` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc229` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc230` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc246` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc247` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc250` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc251` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc252` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc253` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc3` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc333` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc334` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc335` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc336` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc337` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc338` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc4` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc5` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc51` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc53` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio_tc56` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.mmid` | `vendor/etc/init/hw/init.qcom.factory.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `battery_monitor` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `bugreport` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `cnss-daemon` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_bond0` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_bt-pan` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_p2p` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_wigig0` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_wlan0` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `diag_mdlog_start` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `diag_mdlog_stop` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `esepmdaemon` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `hostapd_fst` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iop` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_bond0` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_bt-pan` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_p2p` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_wigig0` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_wlan0` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `irsc_util` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `loc_launcher` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `mlid` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `nqnfcinfo` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `poweroffhandler` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `profiler_daemon` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ptt_ffbm` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ptt_socket_app` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcom-c_core-sh` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcom-c_main-sh` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcom-post-boot` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcom-sh` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcomsysd` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qlogd` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qmiproxy` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qseeproxydaemon` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qti-testscripts` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qvop-daemon` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ssgqmigd` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `time_daemon` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.LKCore-dbg` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.LKCore-rel` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.atfwd` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.hbtp` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.move_wifi_data` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.msm_irqbal_lb` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.msm_irqbalance` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.msm_irqbl_sdm630` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.power_off_alarm` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ril-daemon2` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ril-daemon3` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.sensingdaemon` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ss_ramdump` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ssr_diag` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ssr_setup` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.wigig_supplicant` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vm_bms` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi-crda` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi-sdio-on` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi_ftmd` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wigignpt` | `vendor/etc/init/hw/init.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `gki.modprobe` | `vendor/etc/init/hw/init.qti.kernel.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `kernel-boot` | `vendor/etc/init/hw/init.qti.kernel.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `kernel-post-boot` | `vendor/etc/init/hw/init.qti.kernel.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.modprobe` | `vendor/etc/init/hw/init.qti.kernel.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.msm_irqbalance` | `vendor/etc/init/hw/init.qti.kernel.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.mdm_launcher` | `vendor/etc/init/hw/init.target.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.pd_mapper` | `vendor/etc/init/hw/init.target.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.per_mgr` | `vendor/etc/init/hw/init.target.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.per_proxy` | `vendor/etc/init/hw/init.target.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `WifibdfVersion` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `battery_monitor` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `bugreport` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `charger` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `charger_monitor` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `chre` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `cnss-daemon` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `crashdata-sh` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_bond0` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_bt-pan` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_p2p` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_wigig0` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `dhcpcd_wlan0` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `diag_mdlog_start` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `diag_mdlog_stop` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `drmdiag` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `esepmdaemon` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `fstman` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `fstman_wlan0` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ftmd` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `hostapd_fst` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `hvdcp` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ims_regmanager` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iop` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_bond0` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_bt-pan` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_p2p` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_wigig0` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iprenew_wlan0` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `irsc_util` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `loc_launcher` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `logdumpd` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `mlid` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `nqnfcinfo` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `poweroffhandler` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `profiler_daemon` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ptt_ffbm` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ptt_socket_app` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qbcharger` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcom-c_core-sh` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcom-c_main-sh` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcom-post-boot` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcom-sh` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qcomsysd` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qlogd` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qmiproxy` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qseeproxydaemon` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qti-testscripts` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qvop-daemon` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `seemp_healthd` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ssgqmigd` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ssgtzd` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `time_daemon` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor-sensor-sh` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.LKCore-dbg` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.LKCore-rel` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.atfwd` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audio-hal-2-0` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.bt-dun` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.bt_logger` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.contexthub-hal-1-0` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.move_time_data` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.move_wifi_data` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.msm_irqbal_lb` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.msm_irqbalance` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.msm_irqbl_sdm630` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.power_off_alarm` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qrtr-ns` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ril-daemon2` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ril-daemon3` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.rmt_storage` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.sensingdaemon` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.sensors` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.sensors.qti` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ss_ramdump` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ssr_diag` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ssr_setup` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.tftp_server` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.wigig_hostapd` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.wigig_supplicant` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vm_bms` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi-crda` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi-sdio-on` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi_diag_stop` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi_ftm` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi_ftmd` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wififtm` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifihwftm` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifirfmodetest` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifiserver` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifitestdiag` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wigignpt` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wpa_supplicant` | `vendor/etc/init/hw/init.wlan.qcom.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.mdm_helper` | `vendor/etc/init/hw/init.wlan.target.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.mdm_launcher` | `vendor/etc/init/hw/init.wlan.target.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.pd_mapper` | `vendor/etc/init/hw/init.wlan.target.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.per_mgr` | `vendor/etc/init/hw/init.wlan.target.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.per_proxy` | `vendor/etc/init/hw/init.wlan.target.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `at-post-boot` | `vendor/etc/init/hw/vendor.oem_ftm.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `factory` | `vendor/etc/init/hw/vendor.oem_ftm.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `ftm_power_config` | `vendor/etc/init/hw/vendor.oem_ftm.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `klogd_loose` | `vendor/etc/init/hw/vendor.oem_ftm.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `logcat_loose` | `vendor/etc/init/hw/vendor.oem_ftm.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `pcba_diag` | `vendor/etc/init/hw/vendor.oem_ftm.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wcnss-service-f` | `vendor/etc/init/hw/vendor.oem_ftm.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wifi_action_remove_driver` | `vendor/etc/init/hw/vendor.oem_ftm.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wififtm` | `vendor/etc/init/hw/vendor.oem_ftm.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `audioserver` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `biometrics_face_service` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `cameraserver` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `console` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `feature_enabler_client` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iorapd` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `oemasserttip` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `surfaceflinger` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.cdsprpcd` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.fps_hal` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.imsdaemon` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.light-hal-2-0` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.oneplus.cwb-1-0` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qti.hardware.display.composer` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.vppservice` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `zygote` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `zygote_secondary` | `vendor/etc/init/hw/vendor.oem_ftm_svc_disable.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ims-dataservice-daemon` | `vendor/etc/init/ims-dataservice-daemon.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ims_rtp_daemon` | `vendor/etc/init/ims_rtp_daemon.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.imsdaemon` | `vendor/etc/init/imsdaemon.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.embmsslServer` | `vendor/etc/init/init.embmssl_server.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qcc-vendor` | `vendor/etc/init/init.qccvendor.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qti_display_boot` | `vendor/etc/init/init.qti.display_boot.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `fm_dl` | `vendor/etc/init/init.qti.fm.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qti-media` | `vendor/etc/init/init.qti.media.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `time_daemon` | `vendor/etc/init/init.time_daemon.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `thermal-engine` | `vendor/etc/init/init_thermal-engine-v2.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ipacm-diag` | `vendor/etc/init/ipacm-diag.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ipacm` | `vendor/etc/init/ipacm.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `loc_launcher` | `vendor/etc/init/loc-launcher.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qti.hardware.memtrack` | `vendor/etc/init/memtrack_qti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.nicmd` | `vendor/etc/init/nicmd.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.port-bridge` | `vendor/etc/init/port-bridge.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qconfig` | `vendor/etc/init/qconfig.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qcrild` | `vendor/etc/init/qcrilNrd.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qcrild2` | `vendor/etc/init/qcrilNrd.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qcrild3` | `vendor/etc/init/qcrilNrd.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qdcmss` | `vendor/etc/init/qdcmss.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qguard` | `vendor/etc/init/qguard.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qmipriod` | `vendor/etc/init/qmipriod.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qms` | `vendor/etc/init/qms.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qseecomd` | `vendor/etc/init/qseecomd.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qwesd` | `vendor/etc/init/qwesd.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.shsusrd` | `vendor/etc/init/shsusrd.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.ssgtzd` | `vendor/etc/init/ssgtzd.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.dpmd` | `vendor/etc/init/vendor.dpmd.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qsap.qapeservice` | `vendor/etc/init/vendor.qsap.qapeservice.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.adsprpcd` | `vendor/etc/init/vendor.qti.adsprpc-guestos-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.audioadsprpcd_audiopd` | `vendor/etc/init/vendor.qti.audio-adsprpc-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qti.battery_stats` | `vendor/etc/init/vendor.qti.battery_stats.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.camera-provider` | `vendor/etc/init/vendor.qti.camera.provider-service_64.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.cdsprpcd` | `vendor/etc/init/vendor.qti.cdsprpc-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.diag-router` | `vendor/etc/init/vendor.qti.diag.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qti.hardware.alarm-service` | `vendor/etc/init/vendor.qti.hardware.alarm-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.capabilityconfigstore` | `vendor/etc/init/vendor.qti.hardware.capabilityconfigstore@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.hvdcp_opti` | `vendor/etc/init/vendor.qti.hardware.charger_monitor@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qti-chg-policy-sh` | `vendor/etc/init/vendor.qti.hardware.charger_monitor@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qti.hardware.display.allocator` | `vendor/etc/init/vendor.qti.hardware.display.allocator-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qti.hardware.display.color-service` | `vendor/etc/init/vendor.qti.hardware.display.color-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qti.hardware.display.composer` | `vendor/etc/init/vendor.qti.hardware.display.composer-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.dspservice` | `vendor/etc/init/vendor.qti.hardware.dsp@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qti.hardware.factory-service` | `vendor/etc/init/vendor.qti.hardware.factory-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor-factory-hal-1-0` | `vendor/etc/init/vendor.qti.hardware.factory@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `iop-hal-2-0` | `vendor/etc/init/vendor.qti.hardware.iop@2.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qti.light` | `vendor/etc/init/vendor.qti.hardware.lights.service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.limits-hal` | `vendor/etc/init/vendor.qti.hardware.limits-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `perf2-hal-1-0` | `vendor/etc/init/vendor.qti.hardware.perf2-hal-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qseecom-service` | `vendor/etc/init/vendor.qti.hardware.qseecom@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qteeconnector-hal-1-0` | `vendor/etc/init/vendor.qti.hardware.qteeconnector@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.qti.hardware.sensorscalibrate-service` | `vendor/etc/init/vendor.qti.hardware.sensorscalibrate-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.servicetrackeraidl` | `vendor/etc/init/vendor.qti.hardware.servicetrackeraidl-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.soter` | `vendor/etc/init/vendor.qti.hardware.soter-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.wifilearner` | `vendor/etc/init/vendor.qti.hardware.wifi.wifilearner@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor-qti-media-c2-hal-1-0` | `vendor/etc/init/vendor.qti.media.c2@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor-qti-media-c2audio-hal-1-0` | `vendor/etc/init/vendor.qti.media.c2audio@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `psiclient` | `vendor/etc/init/vendor.qti.psiclient@1.0-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `qspmhal` | `vendor/etc/init/vendor.qti.qspmhal-service.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.rmt_storage` | `vendor/etc/init/vendor.qti.rmt_storage.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.tftp_server` | `vendor/etc/init/vendor.qti.tftp.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor-sensor-sh` | `vendor/etc/init/vendor.sensors.qti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.sensors.qti` | `vendor/etc/init/vendor.sensors.qti.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vendor.sensors` | `vendor/etc/init/vendor.sensors.sscrpcd.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `vndservicemanager` | `vendor/etc/init/vndservicemanager.rc` | Donor vendor/odm service (LOS23) |
| KEEP | `wfdvndservice` | `vendor/etc/init/wfdvndservice.rc` | Donor vendor/odm service (LOS23) |

## 2. Main User Apps (Dialer, Messages, Calculator, Clock, Camera, Gallery, etc.)

### APKs (28)

| Decision | APK / Name | Partition Path | Size | Description |
| --- | --- | --- | --- | --- |
| REMOVE | `CalendarGoogle.apk` | `my_product/app/CalendarGoogle/CalendarGoogle.apk` | 29.2 MB | Google Calendar app |
| REMOVE | `Chrome64.apk` | `my_product/app/Chrome64/Chrome64.apk` | 51.8 MB | Google Chrome web browser |
| REMOVE | `GPay3.apk` | `my_product/app/GPay3/GPay3.apk` | 69.5 MB | Google Pay wallet app |
| REMOVE | `Gmail2.apk` | `my_product/app/Gmail2/Gmail2.apk` | 152.8 MB | Google Gmail email client |
| REMOVE | `GoogleContacts.apk` | `my_product/app/GoogleContacts/GoogleContacts.apk` | 21.9 MB | Google Contacts manager app |
| KEEP | `GoogleLens.apk` | `my_product/app/GoogleLens/GoogleLens.apk` | 3.2 MB | Google Lens visual search (restored for Circle to Search) |
| REMOVE | `GoogleWallet.apk` | `my_product/app/GoogleWallet/GoogleWallet.apk` | 17.4 MB | Google Wallet NFC app |
| KEEP | `LatinImeGoogle.apk` | `my_product/app/LatinImeGoogle/LatinImeGoogle.apk` | 77.0 MB | Gboard Google keyboard app |
| REMOVE | `Maps.apk` | `my_product/app/Maps/Maps.apk` | 155.7 MB | Google Maps navigation app |
| REMOVE | `Meet.apk` | `my_product/app/Meet/Meet.apk` | 110.7 MB | Google Meet video calling |
| KEEP | `OplusCamera.apk` | `my_product/app/OplusCamera/OplusCamera.apk` | 154.1 MB | Stock OnePlus Camera app (kept for bring-up/debugging) |
| REMOVE | `Photos.apk` | `my_product/app/Photos/Photos.apk` | 153.5 MB | Google Photos gallery app |
| REMOVE | `YouTube.apk` | `my_product/app/YouTube/YouTube.apk` | 114.5 MB | Google YouTube video app |
| KEEP | `GoogleDialer.apk` | `my_product/priv-app/GoogleDialer/GoogleDialer.apk` | 83.0 MB | Google Phone dialer app |
| REMOVE | `GoogleFiles.apk` | `my_product/priv-app/GoogleFiles/GoogleFiles.apk` | 26.1 MB | Files by Google app |
| KEEP | `Messages.apk` | `my_product/priv-app/Messages/Messages.apk` | 158.9 MB | Google Messages SMS/RCS app |
| KEEP | `Wellbeing.apk` | `my_product/priv-app/Wellbeing/Wellbeing.apk` | 24.4 MB | Digital Wellbeing usage app |
| REMOVE | `Browser.apk` | `my_stock/app/Browser/Browser.apk` | 234.4 MB | Stock OnePlus web browser |
| KEEP | `Calculator2.apk` | `my_stock/app/Calculator2/Calculator2.apk` | 16.5 MB | OnePlus Calculator app |
| KEEP | `Clock.apk` | `my_stock/app/Clock/Clock.apk` | 35.3 MB | Clock, alarm, timer app |
| KEEP | `FileManager.apk` | `my_stock/app/FileManager/FileManager.apk` | 44.6 MB | OnePlus File Manager app |
| KEEP | `OppoCompass2.apk` | `my_stock/app/OppoCompass2/OppoCompass2.apk` | 10.4 MB | OnePlus Compass utility app |
| KEEP | `OppoWeather2.apk` | `my_stock/app/OppoWeather2/OppoWeather2.apk` | 58.9 MB | OnePlus Weather forecast app |
| KEEP | `Contacts.apk` | `my_stock/priv-app/Contacts/Contacts.apk` | 61.3 MB | Stock Oplus Contacts app |
| KEEP | `OplusScreenRecorder.apk` | `my_stock/priv-app/OplusScreenRecorder/OplusScreenRecorder.apk` | 17.2 MB | OnePlus Screen Recorder app |
| KEEP | `OppoGallery2.apk` | `my_stock/priv-app/OppoGallery2/OppoGallery2.apk` | 335.4 MB | OnePlus Photos gallery app |
| KEEP | `Screenshot.apk` | `my_stock/priv-app/Screenshot/Screenshot.apk` | 51.0 MB | System screenshot capture app |
| KEEP | `VideoGallery.apk` | `my_stock/priv-app/VideoGallery/VideoGallery.apk` | 79.5 MB | OnePlus Video player app |

## 3. OnePlus Extras, Store, Preloads, and AI Features (Candidates to Remove)

### APKs (102)

| Decision | APK / Name | Partition Path | Size | Description |
| --- | --- | --- | --- | --- |
| REMOVE | `AONService.apk` | `my_product/app/AONService/AONService.apk` | 21.2 MB | Always-On sensing AI service |
| REMOVE | `Facebook-appmanager.apk` | `my_product/app/Facebook-appmanager/Facebook-appmanager.apk` | 8.2 MB | Facebook preloaded bloat app |
| KEEP | `GoogleAssistantShell.apk` | `my_product/app/GoogleAssistantShell/GoogleAssistantShell.apk` | 2.3 MB | Google Assistant shell app (restored for Circle to Search) |
| KEEP | `SpeechServicesByGoogle.apk` | `my_product/app/SpeechServicesByGoogle/SpeechServicesByGoogle.apk` | 73.6 MB | Google speech TTS/STT engine |
| REMOVE | `clouddpc.apk` | `my_product/app/clouddpc/clouddpc.apk` | 22.4 MB | Enterprise cloud DPC app |
| REMOVE | `talkback.apk` | `my_product/app/talkback/talkback.apk` | 42.4 MB | Google TalkBack screen reader |
| REMOVE | `Drive.apk` | `my_product/del-app-pre/Drive_del/Drive.apk` | 60.8 MB | Preloaded removable stub app |
| REMOVE | `Facebook.apk` | `my_product/del-app-pre/Facebook/Facebook.apk` | 292 KB | Facebook preloaded bloat app |
| REMOVE | `GoogleFindMyDevice.apk` | `my_product/del-app-pre/GoogleFindMyDevice/GoogleFindMyDevice.apk` | 15.6 MB | Preloaded removable stub app |
| REMOVE | `GoogleFitbit.apk` | `my_product/del-app-pre/GoogleFitbit/GoogleFitbit.apk` | 49.4 MB | Preloaded removable stub app |
| REMOVE | `GoogleHome.apk` | `my_product/del-app-pre/GoogleHome/GoogleHome.apk` | 117.3 MB | Preloaded removable stub app |
| REMOVE | `GoogleOne.apk` | `my_product/del-app-pre/GoogleOne/GoogleOne.apk` | 25.5 MB | Preloaded removable stub app |
| REMOVE | `Videos.apk` | `my_product/del-app-pre/Videos_del/Videos.apk` | 28.0 MB | Preloaded removable stub app |
| REMOVE | `YTMusic.apk` | `my_product/del-app-pre/YTMusic_del/YTMusic.apk` | 64.0 MB | Preloaded removable stub app |
| REMOVE | `AndroidAutoStub.apk` | `my_product/priv-app/AndroidAutoStub/AndroidAutoStub.apk` | 3.8 MB | Android Auto stub app |
| REMOVE | `AndroidSystemIntelligence_Features.apk` | `my_product/priv-app/AndroidSystemIntelligence_Features/AndroidSystemIntelligence_Features.apk` | 58.3 MB | Google AI intelligence features |
| REMOVE | `Facebook-installer.apk` | `my_product/priv-app/Facebook-installer/Facebook-installer.apk` | 533 KB | Facebook preloaded bloat app |
| REMOVE | `Facebook-services.apk` | `my_product/priv-app/Facebook-services/Facebook-services.apk` | 10.0 MB | Facebook preloaded bloat app |
| REMOVE | `FamilyLinkParentalControls.apk` | `my_product/priv-app/FamilyLinkParentalControls/FamilyLinkParentalControls.apk` | 28.0 MB | Google Family Link controls |
| REMOVE | `GoogleOneTimeInitializer.apk` | `my_product/priv-app/GoogleOneTimeInitializer/GoogleOneTimeInitializer.apk` | 1.0 MB | Google one-time setup extra |
| KEEP | `GoogleRestore.apk` | `my_product/priv-app/GoogleRestore/GoogleRestore.apk` | 29.7 MB | Google cloud restore wizard |
| KEEP | `GoogleVelvet_CTS.apk` | `my_product/priv-app/GoogleVelvet_CTS/GoogleVelvet_CTS.apk` | 298.6 MB | Google Search / Assistant app (restored for Circle to Search) |
| REMOVE | `PrivateComputeServices.apk` | `my_product/priv-app/PrivateComputeServices/PrivateComputeServices.apk` | 35.5 MB | Google Private Compute AI |
| REMOVE | `Instant.apk` | `my_region/app/Instant/Instant.apk` | 54.1 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `NOTIFICATION.apk` | `my_region/priv-app/NOTIFICATION/NOTIFICATION.apk` | 5.0 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `AIMemory.apk` | `my_stock/app/AIMemory/AIMemory.apk` | 88.1 MB | OnePlus AI Memory feature |
| KEEP | `AIWriter.apk` | `my_stock/app/AIWriter/AIWriter.apk` | 28.7 MB | OnePlus AI Writer feature |
| REMOVE | `ARCore.apk` | `my_stock/app/ARCore/ARCore.apk` | 1.1 MB | OnePlus/ColorOS stock extra app |
| KEEP | `Aod.apk` | `my_stock/app/Aod/Aod.apk` | 41.1 MB | Always-On Display (unused LCD) |
| DEL-APP | `AssistantScreen.apk` | `my_stock/app/AssistantScreen/AssistantScreen.apk` | 51.2 MB | OnePlus Shelf / Assistant screen |
| REMOVE | `BeaconLink.apk` | `my_stock/app/BeaconLink/BeaconLink.apk` | 35.4 MB | OnePlus offline call extra |
| REMOVE | `COSA.apk` | `my_stock/app/COSA/COSA.apk` | 11.7 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `ChildrenSpace.apk` | `my_stock/app/ChildrenSpace/ChildrenSpace.apk` | 37.2 MB | OnePlus Kids Space mode |
| REMOVE | `ChromePartnerProvider.apk` | `my_stock/app/ChromePartnerProvider/ChromePartnerProvider.apk` | 1.3 MB | Chrome partner bookmarks provider |
| REMOVE | `ColorAccessibilityAssistant.apk` | `my_stock/app/ColorAccessibilityAssistant/ColorAccessibilityAssistant.apk` | 50.9 MB | ColorOS accessibility extra |
| REMOVE | `ColorDirectService.apk` | `my_stock/app/ColorDirectService/ColorDirectService.apk` | 64.0 MB | ColorOS direct service extra |
| REMOVE | `Colorx.apk` | `my_stock/app/Colorx/Colorx.apk` | 19.0 MB | OnePlus/ColorOS stock extra app |
| KEEP | `FileEncryption.apk` | `my_stock/app/FileEncryption/FileEncryption.apk` | 12.3 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `FloatAssistant.apk` | `my_stock/app/FloatAssistant/FloatAssistant.apk` | 35.5 MB | OnePlus Assistive Ball extra |
| REMOVE | `LocationProxy.apk` | `my_stock/app/LocationProxy/LocationProxy.apk` | 7.5 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `MCS.apk` | `my_stock/app/MCS/MCS.apk` | 26.0 MB | OnePlus cloud messaging push |
| REMOVE | `MSPService.apk` | `my_stock/app/MSPService/MSPService.apk` | 10.2 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `Melody.apk` | `my_stock/app/Melody/Melody.apk` | 30.8 MB | OnePlus ringtone/melody extra |
| REMOVE | `OcrScanner.apk` | `my_stock/app/OcrScanner/OcrScanner.apk` | 67.1 MB | OnePlus OCR text scanner |
| REMOVE | `OpenCapabilityService.apk` | `my_stock/app/OpenCapabilityService/OpenCapabilityService.apk` | 6.0 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `OplusOperationManual.apk` | `my_stock/app/OplusOperationManual/OplusOperationManual.apk` | 24.0 MB | OnePlus user manual app |
| REMOVE | `OplusPhoneActivation.apk` | `my_stock/app/OplusPhoneActivation/OplusPhoneActivation.apk` | 9.1 MB | OnePlus/ColorOS stock extra app |
| KEEP | `OplusSecurityKeyboard.apk` | `my_stock/app/OplusSecurityKeyboard/OplusSecurityKeyboard.apk` | 630 KB | OnePlus/ColorOS stock extra app |
| KEEP | `OppoWeatherService.apk` | `my_stock/app/OppoWeatherService/OppoWeatherService.apk` | 13.9 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `RomUpdate.apk` | `my_stock/app/RomUpdate/RomUpdate.apk` | 2.3 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `SceneMode.apk` | `my_stock/app/SceneMode/SceneMode.apk` | 15.2 MB | OnePlus Zen/Scene mode extra |
| REMOVE | `SecurePay.apk` | `my_stock/app/SecurePay/SecurePay.apk` | 14.6 MB | OnePlus Secure Pay extra |
| KEEP | `SmartEngine.apk` | `my_stock/app/SmartEngine/SmartEngine.apk` | 22.2 MB | OnePlus Smart Engine service (restored in safe_strip.txt) |
| KEEP | `SmartSideBar.apk` | `my_stock/app/SmartSideBar/SmartSideBar.apk` | 26.9 MB | OnePlus Smart Sidebar panel |
| REMOVE | `StdSP.apk` | `my_stock/app/StdSP/StdSP.apk` | 102.6 MB | OnePlus extra service app |
| REMOVE | `VariUIEngine.apk` | `my_stock/app/VariUIEngine/VariUIEngine.apk` | 12.5 MB | OnePlus UI theme engine |
| KEEP | `WallpaperChooser.apk` | `my_stock/app/WallpaperChooser/WallpaperChooser.apk` | 52.2 MB | OnePlus wallpaper picker app |
| REMOVE | `ambientalert.apk` | `my_stock/app/ambientalert/ambientalert.apk` | 14.7 MB | Ambient alert notification extra |
| KEEP | `BackupAndRestore.apk` | `my_stock/del-app/BackupAndRestore/BackupAndRestore.apk` | 28.6 MB | Preloaded removable stub app |
| REMOVE | `EAOnePlusStore.apk` | `my_stock/del-app/EAOnePlusStore/EAOnePlusStore.apk` | 50.3 MB | Preloaded removable stub app |
| KEEP | `NewSoundRecorder.apk` | `my_stock/del-app/NewSoundRecorder/NewSoundRecorder.apk` | 51.2 MB | Preloaded removable stub app |
| KEEP | `OPBreathMode.apk` | `my_stock/del-app/OPBreathMode/OPBreathMode.apk` | 57.4 MB | Preloaded removable stub app |
| REMOVE | `OPForum.apk` | `my_stock/del-app/OPForum/OPForum.apk` | 29.7 MB | Preloaded removable stub app |
| KEEP | `OPWidget.apk` | `my_stock/del-app/OPWidget/OPWidget.apk` | 791 KB | Preloaded removable stub app |
| KEEP | `OppoNote2.apk` | `my_stock/del-app/OppoNote2/OppoNote2.apk` | 244.8 MB | Preloaded removable stub app |
| DEL-APP | `OppoTranslation.apk` | `my_stock/del-app/OppoTranslation/OppoTranslation.apk` | 70.2 MB | Preloaded removable stub app |
| KEEP | `Pictorial.apk` | `my_stock/del-app/Pictorial/Pictorial.apk` | 58.3 MB | Preloaded removable stub app |
| REMOVE | `RiderMode.apk` | `my_stock/del-app/RiderMode/RiderMode.apk` | 11.7 MB | Preloaded removable stub app |
| REMOVE | `OBrain.apk` | `my_stock/non_overlay/app/OBrain/OBrain.apk` | 1.9 MB | Oplus AI brain engine |
| REMOVE | `AIUnit.apk` | `my_stock/priv-app/AIUnit/AIUnit.apk` | 82.9 MB | OnePlus AI engine service |
| REMOVE | `AccessoryFramework.apk` | `my_stock/priv-app/AccessoryFramework/AccessoryFramework.apk` | 56.8 MB | OnePlus accessory companion |
| REMOVE | `BlackListApp.apk` | `my_stock/priv-app/BlackListApp/BlackListApp.apk` | 14.3 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `ColorfulEngine.apk` | `my_stock/priv-app/ColorfulEngine/ColorfulEngine.apk` | 32.5 MB | OnePlus theme color engine |
| KEEP | `ContentPortal.apk` | `my_stock/priv-app/ContentPortal/ContentPortal.apk` | 17.7 MB | OnePlus Content Portal (restored in safe_strip.txt) |
| REMOVE | `DRS.apk` | `my_stock/priv-app/DRS/DRS.apk` | 3.2 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `DSF.apk` | `my_stock/priv-app/DSF/DSF.apk` | 8.9 MB | OnePlus/ColorOS stock extra app |
| KEEP | `DeviceIntegrationService.apk` | `my_stock/priv-app/DeviceIntegrationService/DeviceIntegrationService.apk` | 3.0 MB | Device Connect service (restored in safe_strip.txt) |
| KEEP | `GlobalSearch.apk` | `my_stock/priv-app/GlobalSearch/GlobalSearch.apk` | 74.2 MB | OnePlus Global Search extra |
| KEEP | `HeyCast.apk` | `my_stock/priv-app/HeyCast/HeyCast.apk` | 12.8 MB | HeyTap screen casting app |
| REMOVE | `InCallUI.apk` | `my_stock/priv-app/InCallUI/InCallUI.apk` | 22.3 MB | OnePlus/ColorOS stock extra app |
| KEEP | `KeKeUserCenter.apk` | `my_stock/priv-app/KeKeUserCenter/KeKeUserCenter.apk` | 53.2 MB | OnePlus/HeyTap account center |
| REMOVE | `LinktoWindows.apk` | `my_stock/priv-app/LinktoWindows/LinktoWindows.apk` | 91.4 MB | Microsoft Link to Windows |
| REMOVE | `LockAssistant.apk` | `my_stock/priv-app/LockAssistant/LockAssistant.apk` | 12.1 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `MDSService.apk` | `my_stock/priv-app/MDSService/MDSService.apk` | 6.3 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `MediaTurbo.apk` | `my_stock/priv-app/MediaTurbo/MediaTurbo.apk` | 6.5 MB | OnePlus/ColorOS stock extra app |
| REMOVE | `Metis.apk` | `my_stock/priv-app/Metis/Metis.apk` | 21.6 MB | Oplus AI context engine (Live Alerts / Fluid Cloud skipped) |
| KEEP | `MyDevices.apk` | `my_stock/priv-app/MyDevices/MyDevices.apk` | 27.2 MB | OnePlus My Devices hub |
| REMOVE | `OPMemberShip.apk` | `my_stock/priv-app/OPMemberShip/OPMemberShip.apk` | 32.2 MB | OnePlus membership store app |
| KEEP | `OPSynergy.apk` | `my_stock/priv-app/OPSynergy/OPSynergy.apk` | 57.3 MB | OnePlus multi-screen synergy |
| KEEP | `OShare.apk` | `my_stock/priv-app/OShare/OShare.apk` | 23.1 MB | OnePlus file sharing app |
| REMOVE | `Omacp.apk` | `my_stock/priv-app/Omacp/Omacp.apk` | 6.9 MB | OnePlus/ColorOS stock extra app |
| KEEP | `OplusGames.apk` | `my_stock/priv-app/OplusGames/OplusGames.apk` | 146.8 MB | OnePlus Games hub app |
| KEEP | `OppoTranslationService.apk` | `my_stock/priv-app/OppoTranslationService/OppoTranslationService.apk` | 45 KB | OnePlus/ColorOS stock extra app |
| KEEP | `PhoneManager.apk` | `my_stock/priv-app/PhoneManager/PhoneManager.apk` | 106.8 MB | OnePlus Phone Manager cleaner |
| REMOVE | `SandboxRuntime.apk` | `my_stock/priv-app/SandboxRuntime/SandboxRuntime.apk` | 225 KB | OnePlus/ColorOS stock extra app |
| REMOVE | `SecurityGuard.apk` | `my_stock/priv-app/SecurityGuard/SecurityGuard.apk` | 6.0 MB | OnePlus/ColorOS stock extra app |
| KEEP | `UMS.apk` | `my_stock/priv-app/UMS/UMS.apk` | 88.0 MB | Oplus user management / Live Alerts service (restored in safe_strip.txt) |
| KEEP | `Wallpapers.apk` | `my_stock/priv-app/Wallpapers/Wallpapers.apk` | 87.7 MB | OnePlus live wallpapers pack |
| REMOVE | `dmp.apk` | `my_stock/priv-app/dmp/dmp.apk` | 61.1 MB | Oplus data mining AI |
| KEEP | `MusicFX.apk` | `system/system/priv-app/MusicFX/MusicFX.apk` | 358 KB | Audio equalizer FX app |
| REMOVE | `RsmcSatelliteAuth.apk` | `system_ext/app/RsmcSatelliteAuth/RsmcSatelliteAuth.apk` | 37 KB | OnePlus cloud messaging push |
| REMOVE | `DeepThinker.apk` | `system_ext/priv-app/DeepThinker/DeepThinker.apk` | 21.3 MB | Oplus AI behavior engine |

### Init RC Services (20)

| Decision | Service Name | Partition RC Path | Description |
| --- | --- | --- | --- |
| KEEP | `system_aconfigd_mainline_init` | `system/system/etc/init/aconfigd.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `bootanim` | `system/system/etc/init/bootanim.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `rbootanim` | `system/system/etc/init/bootanim.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `oplus_otapreopt_slot` | `system/system/etc/init/oplus_update_preopt.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `oplus_update_preopt_mainline` | `system/system/etc/init/oplus_update_preopt.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `update_engine` | `system/system/etc/init/update_engine.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `sigmahal_aidl` | `system_ext/etc/init/com.qualcomm.qti.sigma_miracast_aidl-service.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `cotad` | `system_ext/etc/init/cotad.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `cotad-boot` | `system_ext/etc/init/cotad.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `customer_main` | `system_ext/etc/init/debuglog_customer.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `logcusmain` | `system_ext/etc/init/init.oplus.debug.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `factory_rm_bt_cfg` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `mm_aizerofs` | `system_ext/etc/init/init.sys.oplus.mem.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `minidumpraise2olc` | `system_ext/etc/init/minidump_raise_to_olc.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `olc_get_main_log` | `system_ext/etc/init/oplus_log_olc.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `save_version_ota` | `system_ext/etc/init/ordump_init.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `AccessCpuInfo` | `system_ext/etc/init/system_engineermode.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `switchByMC` | `system_ext/etc/init/system_engineermode.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `qccsyshal_aidl-service` | `system_ext/etc/init/vendor.qti.qccsyshal_aidl-service.rc` | OnePlus/AI/OTA background daemon |
| KEEP | `voldraise2olc` | `system_ext/etc/init/vold_raise_to_olc.rc` | OnePlus/AI/OTA background daemon |

## 4. Background Services & Telemetry

### APKs (25)

| Decision | APK / Name | Partition Path | Size | Description |
| --- | --- | --- | --- | --- |
| REMOVE | `GoogleFeedback.apk` | `my_product/non_overlay/priv-app/GoogleFeedback/GoogleFeedback.apk` | 516 KB | Google feedback bug reporter |
| REMOVE | `Cota.apk` | `my_stock/priv-app/Cota/Cota.apk` | 11.8 MB | System OTA update service |
| REMOVE | `DCS.apk` | `my_stock/priv-app/DCS/DCS.apk` | 12.2 MB | Oplus data collection telemetry |
| REMOVE | `DeviceStatisticsService.apk` | `product/app/DeviceStatisticsService/DeviceStatisticsService.apk` | 76 KB | Google device statistics telemetry |
| REMOVE | `com.google.mainline.telemetry.apk` | `product/app/com.google.mainline.telemetry/com.google.mainline.telemetry.apk` | 20 KB | Background telemetry service |
| REMOVE | `Traceur.apk` | `system/system/app/Traceur/Traceur.apk` | 5.6 MB | System tracing debug service |
| REMOVE | `WallpaperBackup.apk` | `system/system/app/WallpaperBackup/WallpaperBackup.apk` | 32 KB | Wallpaper backup background service |
| REMOVE | `BackupRestoreConfirmation.apk` | `system/system/priv-app/BackupRestoreConfirmation/BackupRestoreConfirmation.apk` | 437 KB | Backup restore confirmation dialog |
| REMOVE | `Athena.apk` | `system_ext/app/Athena/Athena.apk` | 2.6 MB | Oplus background memory manager |
| REMOVE | `CrashBox.apk` | `system_ext/app/CrashBox/CrashBox.apk` | 3.9 MB | Oplus crash report uploader |
| REMOVE | `HealthService.apk` | `system_ext/app/HealthService/HealthService.apk` | 554 KB | Oplus health telemetry service |
| REMOVE | `LogKit.apk` | `system_ext/app/LogKit/LogKit.apk` | 25.6 MB | Oplus debug logging tool |
| REMOVE | `NetworkHealthService.apk` | `system_ext/app/NetworkHealthService/NetworkHealthService.apk` | 4.0 MB | Oplus health telemetry service |
| REMOVE | `NfcEngineerTest.apk` | `system_ext/app/NfcEngineerTest/NfcEngineerTest.apk` | 322 KB | Factory engineering test utility |
| KEEP | `OTA.apk` | `system_ext/app/OTA/OTA.apk` | 16.2 MB | System OTA / Software Update app (restored: used by Settings → About device `OtaUpdateController`) |
| REMOVE | `OTrace.apk` | `system_ext/app/OTrace/OTrace.apk` | 4.7 MB | System tracing debug service |
| REMOVE | `OplusCommercialEngineerCamera.apk` | `system_ext/app/OplusCommercialEngineerCamera/OplusCommercialEngineerCamera.apk` | 32.6 MB | Factory engineering test utility |
| REMOVE | `OplusCommercialEngineerMode.apk` | `system_ext/app/OplusCommercialEngineerMode/OplusCommercialEngineerMode.apk` | 27.3 MB | Factory engineering test utility |
| REMOVE | `OplusEngineerNetwork.apk` | `system_ext/app/OplusEngineerNetwork/OplusEngineerNetwork.apk` | 19.4 MB | Factory engineering test utility |
| REMOVE | `PostmanService.apk` | `system_ext/app/PostmanService/PostmanService.apk` | 33.3 MB | Oplus feedback & log uploader |
| KEEP | `PrintSpooler.apk` | `system_ext/app/PrintSpooler/PrintSpooler.apk` | 8.4 MB | Android print spooler service |
| KEEP | `BuiltInPrintService.apk` | `system_ext/priv-app/BuiltInPrintService/BuiltInPrintService.apk` | 7.6 MB | Built-in printer discovery service |
| REMOVE | `UpgradeGuide.apk` | `system_ext/priv-app/UpgradeGuide/UpgradeGuide.apk` | 22.4 MB | System upgrade guide service |
| REMOVE | `VDCService.apk` | `system_ext/priv-app/VDCService/VDCService.apk` | 12.7 MB | Oplus data collection telemetry |
| REMOVE | `com.qualcomm.location.apk` | `system_ext/priv-app/com.qualcomm.location/com.qualcomm.location.apk` | 820 KB | Qualcomm location (soft-reboot loop) |

### Init RC Services (64)

| Decision | Service Name | Partition RC Path | Description |
| --- | --- | --- | --- |
| KEEP | `boottrace` | `system/system/etc/init/atrace.rc` | Logging, crash, or telemetry daemon |
| KEEP | `bugreportd` | `system/system/etc/init/dumpstate.rc` | Logging, crash, or telemetry daemon |
| KEEP | `dumpstate` | `system/system/etc/init/dumpstate.rc` | Logging, crash, or telemetry daemon |
| KEEP | `dumpstate_display_trace` | `system/system/etc/init/dumpstate.rc` | Logging, crash, or telemetry daemon |
| KEEP | `dumpstate_nwatchcall` | `system/system/etc/init/dumpstate.rc` | Logging, crash, or telemetry daemon |
| KEEP | `dumpstate_ocsp_bugreport` | `system/system/etc/init/dumpstate.rc` | Logging, crash, or telemetry daemon |
| KEEP | `dumpstate_reboot` | `system/system/etc/init/dumpstate.rc` | Logging, crash, or telemetry daemon |
| KEEP | `dumpstate_sf_hang` | `system/system/etc/init/dumpstate.rc` | Logging, crash, or telemetry daemon |
| KEEP | `dumpstate_theia` | `system/system/etc/init/dumpstate.rc` | Logging, crash, or telemetry daemon |
| KEEP | `dumpstatez` | `system/system/etc/init/dumpstate.rc` | Logging, crash, or telemetry daemon |
| KEEP | `saupwklogdump` | `system/system/etc/init/dumpstate.rc` | Logging, crash, or telemetry daemon |
| KEEP | `logd` | `system/system/etc/init/logd.rc` | Logging, crash, or telemetry daemon |
| KEEP | `logd-auditctl` | `system/system/etc/init/logd.rc` | Logging, crash, or telemetry daemon |
| KEEP | `logd-reinit` | `system/system/etc/init/logd.rc` | Logging, crash, or telemetry daemon |
| KEEP | `perfetto_persistent_sysui_tracing_for_bugreport` | `system/system/etc/init/perfetto.rc` | Logging, crash, or telemetry daemon |
| KEEP | `perfetto_trace_on_boot` | `system/system/etc/init/perfetto.rc` | Logging, crash, or telemetry daemon |
| KEEP | `traced` | `system/system/etc/init/perfetto.rc` | Logging, crash, or telemetry daemon |
| KEEP | `traced_probes` | `system/system/etc/init/perfetto.rc` | Logging, crash, or telemetry daemon |
| KEEP | `traced_relay` | `system/system/etc/init/perfetto.rc` | Logging, crash, or telemetry daemon |
| KEEP | `traced_perf` | `system/system/etc/init/traced_perf.rc` | Logging, crash, or telemetry daemon |
| KEEP | `criticallog` | `system_ext/etc/init/debuglog_common.rc` | Logging, crash, or telemetry daemon |
| KEEP | `dump_bugreport` | `system_ext/etc/init/debuglog_common.rc` | Logging, crash, or telemetry daemon |
| KEEP | `gaia_dumpLog` | `system_ext/etc/init/debuglog_common.rc` | Logging, crash, or telemetry daemon |
| KEEP | `customer_tcpdump` | `system_ext/etc/init/debuglog_customer.rc` | Logging, crash, or telemetry daemon |
| KEEP | `onetraceLogOff` | `system_ext/etc/init/debuglog_manager.rc` | Logging, crash, or telemetry daemon |
| KEEP | `onetraceLogOn` | `system_ext/etc/init/debuglog_manager.rc` | Logging, crash, or telemetry daemon |
| KEEP | `sensorLogDump` | `system_ext/etc/init/debuglog_manager.rc` | Logging, crash, or telemetry daemon |
| KEEP | `sensorLogDumpAlways` | `system_ext/etc/init/debuglog_manager.rc` | Logging, crash, or telemetry daemon |
| KEEP | `binder_smart_trace_capture` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `bugreportandtransfer` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `captureTcpdumpLog` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `catchQQlogForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `chmoddcsenpath` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `copyCamDcsLog` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `customdiaglog` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `logcatEventCacheForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `logcatMainCacheForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `logcatRadioCacheForOpm` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `logcatSsLog` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `logcatcache` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `logcatuefi` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `logcustcpdump` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `manualCaptureTcpdumpLog` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `tcpdumpcache` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `tcpdumplog` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `wifidriverlog_always_on` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `wifidriverlog_off` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `wifidriverlog_on` | `system_ext/etc/init/init.oplus.debug.rc` | Logging, crash, or telemetry daemon |
| KEEP | `collectSSRDumpLogcat` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Logging, crash, or telemetry daemon |
| KEEP | `wifi_trace_log_catch` | `system_ext/etc/init/init.sys.oplus.connectivity.rc` | Logging, crash, or telemetry daemon |
| KEEP | `kill_labmode_data_ostats_continuous_trace` | `system_ext/etc/init/midasd.rc` | Logging, crash, or telemetry daemon |
| KEEP | `labmode_data_ostats_continuous_trace` | `system_ext/etc/init/midasd.rc` | Logging, crash, or telemetry daemon |
| KEEP | `labmode_data_ostats_trigger_trace` | `system_ext/etc/init/midasd.rc` | Logging, crash, or telemetry daemon |
| KEEP | `perfetto_data_ostats_trace_trigger` | `system_ext/etc/init/midasd.rc` | Logging, crash, or telemetry daemon |
| KEEP | `perfetto_labmode_sys_ostats_trigger_trace` | `system_ext/etc/init/midasd.rc` | Logging, crash, or telemetry daemon |
| KEEP | `perfetto_ostats_trace_trigger` | `system_ext/etc/init/midasd.rc` | Logging, crash, or telemetry daemon |
| KEEP | `oplus_gaia` | `system_ext/etc/init/oplus_gaia.rc` | Logging, crash, or telemetry daemon |
| KEEP | `oplus_trace` | `system_ext/etc/init/oplus_trace.rc` | Logging, crash, or telemetry daemon |
| KEEP | `dump_layer_trace` | `system_ext/etc/init/oplus_winscope_init.rc` | Logging, crash, or telemetry daemon |
| KEEP | `start_layer_trace` | `system_ext/etc/init/oplus_winscope_init.rc` | Logging, crash, or telemetry daemon |
| KEEP | `stop_layer_trace` | `system_ext/etc/init/oplus_winscope_init.rc` | Logging, crash, or telemetry daemon |
| KEEP | `opluscvttraced` | `system_ext/etc/init/opluscvt.rc` | Logging, crash, or telemetry daemon |
| KEEP | `ostatsd` | `system_ext/etc/init/ostatsd.rc` | Logging, crash, or telemetry daemon |
| KEEP | `oplus_kevents` | `system_ext/etc/init/self_init_kevent.rc` | Logging, crash, or telemetry daemon |

