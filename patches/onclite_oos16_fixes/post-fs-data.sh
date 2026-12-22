#!/system/bin/sh
MODDIR="${0%/*}"

# Systemless early property overrides (no /system or /vendor edits)
resetprop -n ro.mediaserver.64b.enable true
resetprop -n ro.display.underscreen.lightsensor.support 0
resetprop -n ro.oplus.display.rc.size 48,48,48,48
resetprop -n sys.oplus.multibrightness 255
resetprop -n sys.oplus.multibrightness.min 1
resetprop -n persist.app.brightness.delay 0

resetprop -n ro.bluetooth.leaudio_offload.supported false
resetprop -n ro.bluetooth.a2dp_offload.supported false
resetprop -n bluetooth.leaudio.dual_bidirection_swb.supported false
resetprop -n persist.bluetooth.leaudio_offload.disabled true
resetprop -n persist.bluetooth.a2dp_offload.disabled true
resetprop -n persist.bluetooth.a2dp.lhdc false
resetprop -n persist.sys.oplus.bt.diagnose_tool_on false

# Systemlessly mask /vendor/etc/permissions/android.hardware.thread_network.xml (no /vendor edits)
if [ -f "$MODDIR/systemless_vendor/android.hardware.thread_network.xml" ] && [ -f /vendor/etc/permissions/android.hardware.thread_network.xml ]; then
  chcon u:object_r:vendor_configs_file:s0 "$MODDIR/systemless_vendor/android.hardware.thread_network.xml" 2>/dev/null || true
  mount -o bind "$MODDIR/systemless_vendor/android.hardware.thread_network.xml" /vendor/etc/permissions/android.hardware.thread_network.xml
fi

# Systemlessly mask missing vendor.qti.hardware.btconfigstore@1.0 in /vendor/etc/vintf/manifest.xml
# (prevents com.android.bluetooth from hanging in BLE_TURNING_ON waiting for nonexistent IBTConfigStore)
if [ -f "$MODDIR/systemless_vendor/manifest.xml" ] && [ -f /vendor/etc/vintf/manifest.xml ]; then
  chcon u:object_r:vendor_configs_file:s0 "$MODDIR/systemless_vendor/manifest.xml" 2>/dev/null || true
  mount -o bind "$MODDIR/systemless_vendor/manifest.xml" /vendor/etc/vintf/manifest.xml
fi
