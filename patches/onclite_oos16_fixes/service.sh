#!/system/bin/sh
MODDIR="${0%/*}"

# Start lightweight no-op Binder stub daemon as soon as servicemanager is ready
# (eliminates 5s waitForService timeouts for IOplusProject, IPerformance, ocenter)
(
  i=0
  while [ -z "$(pidof servicemanager)" ] && [ "$i" -lt 60 ]; do
    sleep 0.5
    i=$((i + 1))
  done
  if [ -x "$MODDIR/oplus_hal_stub" ] && [ -z "$(pidof oplus_hal_stub)" ]; then
    "$MODDIR/oplus_hal_stub" >/data/local/tmp/oplus_hal_stub.log 2>&1 &
  fi
) >/dev/null 2>&1 &

# Wait until boot completes
while [ "$(getprop sys.boot_completed)" != "1" ]; do
  sleep 2
done
sleep 3

# Ensure stub daemon stayed up after boot
if [ -x "$MODDIR/oplus_hal_stub" ] && [ -z "$(pidof oplus_hal_stub)" ]; then
  "$MODDIR/oplus_hal_stub" >/data/local/tmp/oplus_hal_stub.log 2>&1 &
fi

resetprop -n sys.oplus.multibrightness 255
resetprop -n sys.oplus.multibrightness.min 1
resetprop -n persist.app.brightness.delay 0

# Long-press Power button -> Global Actions (reboot/power menu)
settings put global power_button_long_press 1 >/dev/null 2>&1 || true
settings put system quick_turn_on_voice_assistant 0 >/dev/null 2>&1 || true
settings put secure disable_google_asssist_power_wakeup 1 >/dev/null 2>&1 || true

# Suppress recurring "Set charging limit to 80%" popup (missing ICharger HAL)
# Keeps normal charging untouched; fully reversible via settings delete.
settings put system regular_charge_protection_switch_state 1 >/dev/null 2>&1 || true
settings put system regular_charge_protection_open_power_level 80 >/dev/null 2>&1 || true
settings put global smart_long_charge_protection_guide_open_pop_up 1 >/dev/null 2>&1 || true
settings put global smart_long_charge_protection_guide_open_times 99 >/dev/null 2>&1 || true
settings put global smart_long_charge_protect_guide_open_is_open 1 >/dev/null 2>&1 || true
settings put global smart_long_charge_protection_guide_open_time 4102444800000 >/dev/null 2>&1 || true

# Enable static/material blur while keeping real-time GPU blur props OFF
settings put system system_material_blur_enable 1 >/dev/null 2>&1 || true

# Enable Double-Tap to Wake (DT2W) on Goodix touchscreen (goodix-ts advertises KEY_WAKEUP)
[ -w /sys/android_touch/wakeup_gesture_enable ] && echo 1 > /sys/android_touch/wakeup_gesture_enable 2>/dev/null || true

# Keep com.oplus.gesture enabled for Settings -> Gestures & motions,
# but disable its directBootAware boot receiver & pre-unlock service to avoid CE-storage crashes.
pm disable com.oplus.gesture/com.oplus.gesture.receiver.OplusGestureReceiver >/dev/null 2>&1 || true
pm disable com.oplus.gesture/com.oplus.gesture.server.ScreenOffGestureService >/dev/null 2>&1 || true

BL="/sys/class/leds/lcd-backlight/brightness"

# Perceptual brightness curve (0.25*linear + 0.75*quadratic, approx gamma ~1.8):
# Smooth even steps from 1..255 without a flat top half or sudden cliff at the bottom.
map_bl() {
  _x="$1"
  [ "$_x" -le 1 ] && { MAPPED=1; return; }
  [ "$_x" -ge 255 ] && { MAPPED=255; return; }
  _t=$((_x - 1))
  _q=$(((_t * _t) / 254))
  MAPPED=$((1 + (_t + 3 * _q + 2) / 4))
  [ "$MAPPED" -lt 1 ] && MAPPED=1
  [ "$MAPPED" -gt 255 ] && MAPPED=255
}

CUR="$(settings get system screen_brightness 2>/dev/null)"
case "$CUR" in
  ''|*[!0-9]*) CUR=128 ;;
esac
[ "$CUR" -lt 1 ] && CUR=128
[ "$CUR" -gt 255 ] && CUR=255
map_bl "$CUR"
IFS= read -r CUR_BL < "$BL" 2>/dev/null || CUR_BL=0
[ "$CUR_BL" != "0" ] && echo "$MAPPED" > "$BL" 2>/dev/null || true

# Zero-subshell event-driven 60 Hz brightness bridge (0% CPU idle, dim-safe wake restore)
(
  LAST="$CUR"
  IS_DIM=0

  clamp_val() {
    case "$1" in
      ''|*[!0-9]*) CLAMPED=""; return 1 ;;
    esac
    V="$1"
    [ "$V" -lt 1 ] && V=1
    [ "$V" -gt 255 ] && V=255
    CLAMPED="$V"
    return 0
  }

  apply_bl() {
    clamp_val "$1" || return
    [ "$CLAMPED" = "$LAST" ] && return
    CUR_BL=""
    IFS= read -r CUR_BL < "$BL" 2>/dev/null || return
    [ "$CUR_BL" = "0" ] && return
    LAST="$CLAMPED"
    map_bl "$CLAMPED"
    echo "$MAPPED" > "$BL" 2>/dev/null || true
  }

  restore_bl() {
    case "$LAST" in
      ''|*[!0-9]*) return ;;
    esac
    CUR_BL=""
    IFS= read -r CUR_BL < "$BL" 2>/dev/null || return
    [ "$CUR_BL" = "0" ] && return
    map_bl "$LAST"
    [ "$CUR_BL" = "$MAPPED" ] && return
    echo "$MAPPED" > "$BL" 2>/dev/null || true
  }

  dim_bl() {
    DIM_BL=12
    CUR_BL=""
    IFS= read -r CUR_BL < "$BL" 2>/dev/null || return
    [ "$CUR_BL" = "0" ] && return
    case "$CUR_BL" in
      ''|*[!0-9]*) return ;;
    esac
    # Only dim if currently brighter than DIM_BL; never overwrite LAST.
    [ "$CUR_BL" -gt "$DIM_BL" ] && echo "$DIM_BL" > "$BL" 2>/dev/null || true
  }

  logcat -T 1 -b main,system -s 'DpcExtImpl[display=0]:D' 'SystemUi--QuickSettings:D' 'PowerManagerService:D' 2>/dev/null | \
  while IFS= read -r line; do
    case "$line" in
      *"RECORD:onUpdatePowerState policy:3 state:2 brightness:"*)
        IS_DIM=0
        RAW="${line#*brightness:}"
        VAL="${RAW%% *}"
        VAL="${VAL%%.*}"
        VAL="${VAL%%,*}"
        if clamp_val "$VAL"; then
          LAST="$CLAMPED"
          restore_bl
        fi
        ;;
      *"RECORD:onUpdatePowerState policy:2 "*)
        IS_DIM=1
        dim_bl
        ;;
      *"RECORD:onUpdatePowerState policy:0 "*|*"RECORD:onUpdatePowerState policy:1 "*|*"Going to sleep"*|*"Animation finished when screen is off"*)
        IS_DIM=1
        ;;
      *"MSG_SET_TEMPORARY_BRIGHTNESS "*)
        IS_DIM=0
        RAW="${line#*MSG_SET_TEMPORARY_BRIGHTNESS }"
        VAL="${RAW%%.*}"
        apply_bl "$VAL"
        ;;
      *"multi bits setBrightness:"*)
        IS_DIM=0
        RAW="${line#*setBrightness: }"
        VAL="${RAW%% *}"
        apply_bl "$VAL"
        ;;
      *"Animating brightness: hdrBrightness target="*)
        case "$line" in
          *"->dim,"*)
            IS_DIM=1
            dim_bl
            ;;
          *"->manual,"*|*"->auto,"*|*"->boost,"*)
            IS_DIM=0
            RAW="${line#*brightness from dpc = }"
            VAL="${RAW%%.*}"
            apply_bl "$VAL"
            ;;
          *)
            if [ "$IS_DIM" = "0" ]; then
              RAW="${line#*brightness from dpc = }"
              VAL="${RAW%%.*}"
              apply_bl "$VAL"
            fi
            ;;
        esac
        ;;
      *"Waking up from"*|*"ScreenOnUnblocker, onScreenOn"*|*"policy=BRIGHT"*)
        IS_DIM=0
        restore_bl
        ;;
    esac
  done
) >/dev/null 2>&1 &
