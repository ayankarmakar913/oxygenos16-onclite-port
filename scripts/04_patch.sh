#!/usr/bin/env bash
# 04_patch.sh — Apply CPH2621 (OxygenOS 16) -> Redmi Y3 (onclite) adaptations.
# Note: Both donor (SD695/Adreno 619) and target (SD632/Adreno 506) are Qualcomm Snapdragon,
# so NO MediaTek (mt6835 / ro.mediatek.*) cleanup rules are applied here.
set -euo pipefail

if [[ $# -ne 4 ]]; then
  echo "Usage: $0 <work_dir> <build_prop_overrides> <patches_dir> <overlays_dir>" >&2
  exit 1
fi

WORK_DIR="$1"
OVERRIDES_FILE="$2"
PATCHES_DIR="$3"
OVERLAYS_DIR="$4"

DONOR_FS_DIR="${WORK_DIR}/donor_fs"
BASE_IMG_DIR="${WORK_DIR}/base_images"
REPORT_FILE="${WORK_DIR}/patch_report.txt"

if [[ ! -d "${DONOR_FS_DIR}" ]]; then
  echo "ERROR: Donor filesystem directory not found: ${DONOR_FS_DIR}" >&2
  exit 1
fi

: > "${REPORT_FILE}"
log_report() {
  echo "$*" | tee -a "${REPORT_FILE}"
}

log_report "=== CPH2621 (OOS16) -> onclite Patch Report ==="
log_report "Stack: Qualcomm/Adreno -> Qualcomm/Adreno (no MediaTek prop stripping)"

# Helper: deduplicate and set key=value cleanly inside a build.prop file
set_prop() {
  local prop_file="$1"
  local key="$2"
  local value="$3"

  [[ -f "${prop_file}" ]] || return 0
  local tmp
  tmp="$(mktemp)"
  awk -v k="${key}" -v v="${value}" '
    BEGIN { found = 0 }
    index($0, k "=") == 1 {
      if (!found) {
        print k "=" v
        found = 1
      }
      next
    }
    { print }
    END {
      if (!found) {
        print k "=" v
      }
    }
  ' "${prop_file}" > "${tmp}"
  cat "${tmp}" > "${prop_file}"
  rm -f "${tmp}"
}

# Collect target build.prop files across system, system_ext, my_product, and my_manifest
TARGET_PROPS=()
for candidate in \
  "${DONOR_FS_DIR}/system/system/build.prop" \
  "${DONOR_FS_DIR}/system/build.prop" \
  "${DONOR_FS_DIR}/system_ext/etc/build.prop" \
  "${DONOR_FS_DIR}/system_ext/build.prop" \
  "${DONOR_FS_DIR}/my_product/build.prop" \
  "${DONOR_FS_DIR}/my_product/etc/build.prop" \
  "${DONOR_FS_DIR}/my_manifest/build.prop"; do
  if [[ -f "${candidate}" ]]; then
    TARGET_PROPS+=("${candidate}")
  fi
done

log_report "Target build.prop files:"
for pf in "${TARGET_PROPS[@]}"; do
  log_report "  - ${pf#"${DONOR_FS_DIR}/"}"
done

# 1. Apply build_prop_overrides.prop as single source of truth (zero duplicates)
if [[ -f "${OVERRIDES_FILE}" ]]; then
  log_report "Applying overrides from ${OVERRIDES_FILE}..."
  while IFS= read -r raw_line || [[ -n "${raw_line}" ]]; do
    line="${raw_line%%#*}"
    line="$(printf '%s' "${line}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
    [[ -z "${line}" || "${line}" != *=* ]] && continue
    key="${line%%=*}"
    val="${line#*=}"
    for pf in "${TARGET_PROPS[@]}"; do
      set_prop "${pf}" "${key}" "${val}"
    done
    log_report "  [PROP] ${key}=${val}"
  done < "${OVERRIDES_FILE}"
else
  echo "ERROR: Overrides file not found: ${OVERRIDES_FILE}" >&2
  exit 1
fi

# Verify no duplicate keys remain for any overridden property
for pf in "${TARGET_PROPS[@]}"; do
  dups="$(grep -E '^[A-Za-z0-9._-]+=' "${pf}" | cut -d= -f1 | sort | uniq -d || true)"
  if [[ -n "${dups}" ]]; then
    log_report "  [DUP-WARN] Duplicate prop keys in ${pf#"${DONOR_FS_DIR}/"}: $(echo "${dups}" | tr '\n' ' ')"
  else
    log_report "  [PROP-CHECK] Zero duplicate keys in ${pf#"${DONOR_FS_DIR}/"}"
  fi
done

# 2. Disable donor optical UDFPS & AOD overlays/rc hooks safely
log_report "Checking for optical UDFPS and AOD overlays/init hooks to disable..."
while IFS= read -r item; do
  [[ -n "${item}" ]] || continue
  log_report "  [DISABLE] ${item#"${DONOR_FS_DIR}/"}"
  rm -rf "${item}"
done < <(
  find "${DONOR_FS_DIR}" \
    \( -path '*/overlay/*' -o -path '*/etc/init/*' \) \
    \( -iname '*udfps*' -o -iname '*onscreenfingerprint*' -o -iname '*optical*fp*' -o -iname '*aod*' \) \
    2>/dev/null || true
)

# 3. Add initial boot SELinux permissive / display / blur debug init hook
INIT_DEST="${DONOR_FS_DIR}/system/system/etc/init"
[[ -d "${INIT_DEST}" ]] || INIT_DEST="${DONOR_FS_DIR}/system/etc/init"
if [[ -d "${INIT_DEST}" ]]; then
  cat > "${INIT_DEST}/99_onclite_debug.rc" <<'EOF'
# Temporary initial boot debug hooks for Redmi Y3 (onclite) OxygenOS 16 port.
# Remove or tighten once SELinux denials are resolved via logcat/dmesg.
on early-init
    write /sys/fs/selinux/enforce 0

on post-fs-data
    setprop ro.sf.lcd_density 320
    setprop persist.sys.oplus.aod.enable 0
    setprop persist.sys.sf.disable_blurs true
    setprop persist.sys.oplus.systemui.dynamic_blur 0
EOF
  chmod 0644 "${INIT_DEST}/99_onclite_debug.rc"
  log_report "Wrote init debug hook: ${INIT_DEST#"${DONOR_FS_DIR}/"}/99_onclite_debug.rc"
fi

if [[ -f "${BASE_IMG_DIR}/boot.img" ]]; then
  log_report "NOTE: For kernel 4.19 onclite, ensure boot.img cmdline includes 'androidboot.selinux=permissive' during initial bring-up (not binary-patched blindly here)."
fi

# 4. Merge custom init fragments from patches/init_fragments/*.rc if present
if [[ -d "${PATCHES_DIR}/init_fragments" && -d "${INIT_DEST}" ]]; then
  shopt -s nullglob
  for rc_file in "${PATCHES_DIR}/init_fragments/"*.rc; do
    cp -f "${rc_file}" "${INIT_DEST}/"
    chmod 0644 "${INIT_DEST}/$(basename "${rc_file}")"
    log_report "  [INIT] Copied $(basename "${rc_file}") -> ${INIT_DEST#"${DONOR_FS_DIR}/"}/"
  done
  shopt -u nullglob
fi

# 5. Copy custom patch files from patches/<partition>/... into donor_fs/<partition>/...
if [[ -d "${PATCHES_DIR}" ]]; then
  for part_dir in "${PATCHES_DIR}"/*; do
    [[ -d "${part_dir}" ]] || continue
    part_name="$(basename "${part_dir}")"
    [[ "${part_name}" == "init_fragments" ]] && continue
    if [[ -d "${DONOR_FS_DIR}/${part_name}" ]]; then
      cp -a "${part_dir}/." "${DONOR_FS_DIR}/${part_name}/"
      log_report "  [PATCH] Merged patches/${part_name}/ -> ${part_name}/"
    else
      log_report "  [SKIP] patches/${part_name}/ (partition not present in donor_fs)"
    fi
  done
fi

# 6. Copy custom RRO overlays from overlays/ (*.apk or partition subdirectories)
if [[ -d "${OVERLAYS_DIR}" ]]; then
  OVERLAY_TARGET="${DONOR_FS_DIR}/product/overlay"
  [[ -d "${OVERLAY_TARGET}" ]] || OVERLAY_TARGET="${DONOR_FS_DIR}/system_ext/overlay"
  mkdir -p "${OVERLAY_TARGET}"

  shopt -s nullglob
  for ovl in "${OVERLAYS_DIR}"/*.apk; do
    cp -f "${ovl}" "${OVERLAY_TARGET}/"
    chmod 0644 "${OVERLAY_TARGET}/$(basename "${ovl}")"
    log_report "  [OVERLAY] Copied $(basename "${ovl}") -> ${OVERLAY_TARGET#"${DONOR_FS_DIR}/"}/"
  done
  shopt -u nullglob

  for ovl_dir in "${OVERLAYS_DIR}"/*; do
    [[ -d "${ovl_dir}" ]] || continue
    ovl_name="$(basename "${ovl_dir}")"
    if [[ -d "${DONOR_FS_DIR}/${ovl_name}" ]]; then
      mkdir -p "${DONOR_FS_DIR}/${ovl_name}/overlay"
      # Copy APKs (skip src/ subdirectories cleanly)
      shopt -s nullglob
      for apk in "${ovl_dir}/"*.apk; do
        apk_base="$(basename "${apk}" .apk)"
        mkdir -p "${DONOR_FS_DIR}/${ovl_name}/overlay/${apk_base}"
        cp -f "${apk}" "${DONOR_FS_DIR}/${ovl_name}/overlay/${apk_base}/"
        chmod 0644 "${DONOR_FS_DIR}/${ovl_name}/overlay/${apk_base}/$(basename "${apk}")"
        log_report "  [OVERLAY] Installed ${ovl_name}/overlay/${apk_base}/$(basename "${apk}")"
      done
      shopt -u nullglob
    fi
  done
fi

# 7. Install oplus_hal_stub daemon (0 ms Binder stub for IOplusProject, IPerformance, ocenter)
if [[ -f "${PATCHES_DIR}/stub_daemon/oplus_hal_stub" ]]; then
  STUB_BIN_DIR="${DONOR_FS_DIR}/system_ext/bin"
  [[ -d "${STUB_BIN_DIR}" ]] || STUB_BIN_DIR="${DONOR_FS_DIR}/system/system_ext/bin"
  mkdir -p "${STUB_BIN_DIR}"
  cp -f "${PATCHES_DIR}/stub_daemon/oplus_hal_stub" "${STUB_BIN_DIR}/oplus_hal_stub"
  chmod 0755 "${STUB_BIN_DIR}/oplus_hal_stub"
  log_report "  [STUB] Installed oplus_hal_stub -> ${STUB_BIN_DIR#"${DONOR_FS_DIR}/"}/oplus_hal_stub"

  if [[ -d "${INIT_DEST}" ]]; then
    cat > "${INIT_DEST}/98_onclite_hal_stub.rc" <<'EOF'
# Note: u:r:shell:s0 exists on unrooted builds so init permits starting oplus_hal_stub in permissive mode.
service onclite_oplus_hal_stub /system_ext/bin/oplus_hal_stub
    class core
    user root
    group root system
    seclabel u:r:shell:s0
    disabled

on post-fs-data
    start onclite_oplus_hal_stub
EOF
    chmod 0644 "${INIT_DEST}/98_onclite_hal_stub.rc"
    log_report "  [INIT] Wrote 98_onclite_hal_stub.rc (0644)"
  fi
fi

# 7b. Trigger 'nonencrypted' on boot so class main/late_start (including installd) start
# when /data encryption is disabled (prevents StartPackageManagerService hanging on installd).
if [[ -d "${INIT_DEST}" ]]; then
  cat > "${INIT_DEST}/98_onclite_nonencrypted.rc" <<'EOF'
on boot
    trigger nonencrypted
EOF
  chmod 0644 "${INIT_DEST}/98_onclite_nonencrypted.rc"
  log_report "  [INIT] Wrote 98_onclite_nonencrypted.rc (0644)"
fi

# 8. Merge verified runtime XML fixes & native boot fixes
MOD_DIR="${PATCHES_DIR}/onclite_oos16_fixes"
if [[ -d "${MOD_DIR}/system" ]]; then
  for rel in \
    "system_ext/etc/display_brightness_config_default.xml" \
    "my_product/etc/audio_policy_configuration.xml" \
    "my_product/etc/permissions/product.feature.android.xml" \
    "my_product/etc/extension/com.oplus.app-features.xml" \
    "my_product/etc/extension/feature_com.android.systemui.xml" \
    "my_stock/etc/permissions/com.oplus.android-features.xml"; do
    src="${MOD_DIR}/system/${rel}"
    dst="${DONOR_FS_DIR}/${rel}"
    if [[ -f "${src}" ]]; then
      mkdir -p "$(dirname "${dst}")"
      cp -f "${src}" "${dst}"
      chmod 0644 "${dst}"
      log_report "  [FIX-XML] Merged ${rel} (0644)"
    fi
  done
fi
# Note: vendor/etc XML masks (thread_network.xml, btconfigstore-masked manifest.xml)
# are applied directly inside base_images/vendor.img by scripts/05_repack.sh.

# 8b. Remove OReality / AudioX feature permission and prop (Bug #3: AudioFlinger createEffect error -2 spam)
AUDIOX_PERM="${DONOR_FS_DIR}/my_product/etc/permissions/oplus.product.features_audiox.xml"
if [[ -f "${AUDIOX_PERM}" ]]; then
  rm -f "${AUDIOX_PERM}"
  log_report "  [FIX-AUDIOX] Removed my_product/etc/permissions/oplus.product.features_audiox.xml"
fi
for mp_prop in \
  "${DONOR_FS_DIR}/my_product/build.prop" \
  "${DONOR_FS_DIR}/my_product/etc/build.prop"; do
  if [[ -f "${mp_prop}" ]] && grep -q '^ro\.oplus\.audio\.effect\.type=audiox' "${mp_prop}"; then
    sed -i '/^ro\.oplus\.audio\.effect\.type=audiox/d' "${mp_prop}"
    log_report "  [FIX-AUDIOX] Removed ro.oplus.audio.effect.type=audiox from ${mp_prop#${DONOR_FS_DIR}/}"
  fi
done

# 8b2. Copy Sony Xperia 5 V Dolby Atmos system/ files (daxService, DolbySound, privapp/default/sysconfig XMLs)
DOLBY_SYS_DIR="${PATCHES_DIR}/dolby_atmos/system"
if [[ -d "${DOLBY_SYS_DIR}" ]]; then
  SYS_BASE="${DONOR_FS_DIR}/system/system"
  [[ -d "${SYS_BASE}" ]] || SYS_BASE="${DONOR_FS_DIR}/system"
  find "${DOLBY_SYS_DIR}" -type d | while read -r d; do
    rel="${d#${DOLBY_SYS_DIR}}"
    [[ -n "${rel}" ]] || continue
    mkdir -p "${SYS_BASE}${rel}"
    chmod 0755 "${SYS_BASE}${rel}"
  done
  find "${DOLBY_SYS_DIR}" -type f | while read -r f; do
    rel="${f#${DOLBY_SYS_DIR}}"
    cp -f "${f}" "${SYS_BASE}${rel}"
    chmod 0644 "${SYS_BASE}${rel}"
  done
  log_report "  [DOLBY] Integrated system/ files (daxService, DolbySound, XMLs; 0755 dirs, 0644 files)"
fi

# 8c. Install clean native boot script (no $MODDIR, no resetprop, no duplicate stub launch) + init trigger
NATIVE_SCRIPT="${PATCHES_DIR}/native/onclite_boot_fixes.sh"
if [[ -f "${NATIVE_SCRIPT}" ]]; then
  SCRIPT_DEST="${DONOR_FS_DIR}/system_ext/bin"
  [[ -d "${SCRIPT_DEST}" ]] || SCRIPT_DEST="${DONOR_FS_DIR}/system/system_ext/bin"
  mkdir -p "${SCRIPT_DEST}"
  cp -f "${NATIVE_SCRIPT}" "${SCRIPT_DEST}/onclite_boot_fixes.sh"
  chmod 0755 "${SCRIPT_DEST}/onclite_boot_fixes.sh"
  log_report "  [SCRIPT] Installed native onclite_boot_fixes.sh (0755)"

  if [[ -d "${INIT_DEST}" ]]; then
    cat > "${INIT_DEST}/99_onclite_boot_fixes.rc" <<'EOF'
# Native ROM boot fixes (settings, OplusGestureReceiver guard, perceptual 60 Hz brightness bridge, dim_bl)
service onclite_boot_fixes /system/bin/sh /system_ext/bin/onclite_boot_fixes.sh
    class late_start
    user root
    group root system shell log
    seclabel u:r:shell:s0
    oneshot
    disabled

on property:sys.boot_completed=1
    start onclite_boot_fixes
EOF
    chmod 0644 "${INIT_DEST}/99_onclite_boot_fixes.rc"
    log_report "  [INIT] Wrote 99_onclite_boot_fixes.rc (0644)"
  fi
fi

# 9. Apply preboot netd/BPF fixes for kernel 4.9.337 (all 3 bind-mounts on load-bpf-programs)
PREBOOT_DIR="${PATCHES_DIR}/preboot"
if [[ -d "${PREBOOT_DIR}" ]]; then
  BIN_DEST="${DONOR_FS_DIR}/system/system/bin"
  [[ -d "${BIN_DEST}" ]] || BIN_DEST="${DONOR_FS_DIR}/system/bin"
  LIB64_DEST="${DONOR_FS_DIR}/system/system/lib64"
  [[ -d "${LIB64_DEST}" ]] || LIB64_DEST="${DONOR_FS_DIR}/system/lib64"
  BPF_DEST="${DONOR_FS_DIR}/system/system/etc/bpf_onclite"
  [[ -d "${DONOR_FS_DIR}/system/system/etc" ]] || BPF_DEST="${DONOR_FS_DIR}/system/etc/bpf_onclite"

  BPF_MOUNTS=()
  if [[ -f "${PREBOOT_DIR}/netbpfload_onclite" && -d "${BIN_DEST}" ]]; then
    cp -f "${PREBOOT_DIR}/netbpfload_onclite" "${BIN_DEST}/netbpfload_onclite"
    chmod 0755 "${BIN_DEST}/netbpfload_onclite"
    BPF_MOUNTS+=("mount none /system/bin/netbpfload_onclite /apex/com.android.tethering/bin/netbpfload bind")
    log_report "  [PREBOOT] Installed netbpfload_onclite (0755)"
  fi
  if [[ -f "${PREBOOT_DIR}/libnetd_updatable_onclite.so" && -d "${LIB64_DEST}" ]]; then
    cp -f "${PREBOOT_DIR}/libnetd_updatable_onclite.so" "${LIB64_DEST}/libnetd_updatable_onclite.so"
    chmod 0644 "${LIB64_DEST}/libnetd_updatable_onclite.so"
    BPF_MOUNTS+=("mount none /system/lib64/libnetd_updatable_onclite.so /apex/com.android.tethering/lib64/libnetd_updatable.so bind")
    log_report "  [PREBOOT] Installed libnetd_updatable_onclite.so (0644)"
  fi
  if [[ -f "${PREBOOT_DIR}/netd_onclite.o" ]]; then
    mkdir -p "${BPF_DEST}"
    cp -f "${PREBOOT_DIR}/netd_onclite.o" "${BPF_DEST}/netd_onclite.o"
    chmod 0644 "${BPF_DEST}/netd_onclite.o"
    BPF_MOUNTS+=("mount none /system/etc/bpf_onclite/netd_onclite.o /apex/com.android.tethering/etc/bpf/mainline/netd.o bind")
    log_report "  [PREBOOT] Installed netd_onclite.o -> ${BPF_DEST#"${DONOR_FS_DIR}/"}/netd_onclite.o (0644)"
  fi

  if [[ ${#BPF_MOUNTS[@]} -gt 0 ]]; then
    # Prefer inserting right before 'exec_start bpfloader' inside init.rc to guarantee exact ordering;
    # fall back to 97_onclite_bpf.rc on load-bpf-programs if init.rc line isn't found.
    HW_INIT_RC="${INIT_DEST}/hw/init.rc"
    if [[ -f "${HW_INIT_RC}" ]] && grep -q '^[[:space:]]*exec_start bpfloader' "${HW_INIT_RC}" && ! grep -q 'netd_onclite\.o' "${HW_INIT_RC}"; then
      python3 - "${HW_INIT_RC}" "${BPF_MOUNTS[@]}" <<'PY'
import sys
rc_path = sys.argv[1]
mounts = [f"    {m}\n" for m in sys.argv[2:]]
with open(rc_path, "r", encoding="utf-8") as f:
    lines = f.readlines()
out = []
inserted = False
for line in lines:
    if not inserted and line.lstrip().startswith("exec_start bpfloader"):
        out.extend(mounts)
        inserted = True
    out.append(line)
with open(rc_path, "w", encoding="utf-8") as f:
    f.writelines(out)
print(f"Inserted {len(mounts)} BPF bind-mount(s) before 'exec_start bpfloader' in {rc_path}")
PY
      chmod 0644 "${HW_INIT_RC}"
      log_report "  [INIT] Patched ${HW_INIT_RC#"${DONOR_FS_DIR}/"} (load-bpf-programs ordering)"
    elif [[ -d "${INIT_DEST}" ]]; then
      {
        echo "on load-bpf-programs"
        for m in "${BPF_MOUNTS[@]}"; do
          echo "    ${m}"
        done
      } > "${INIT_DEST}/97_onclite_bpf.rc"
      chmod 0644 "${INIT_DEST}/97_onclite_bpf.rc"
      log_report "  [INIT] Wrote 97_onclite_bpf.rc on load-bpf-programs (0644)"
    fi
  fi
fi

# 9b. Bypass 'installkey /data' & encryption=Require/DeleteIfNecessary/Attempt across all .rc files
# (onclite kernel 4.9.337 lacks fscrypt ioctl -> enablefilecrypto_failed / set_policy_failed)
HW_INIT_RC="${INIT_DEST}/hw/init.rc"
if [[ -f "${HW_INIT_RC}" ]]; then
  if grep -q '^[[:space:]]*installkey[[:space:]]\+/data' "${HW_INIT_RC}"; then
    sed -i 's|^\([[:space:]]*\)\(installkey[[:space:]]\+/data\)|\1# onclite kernel 4.9.337 lacks fscrypt ioctl: \2|' "${HW_INIT_RC}"
    log_report "  [INIT] Commented out 'installkey /data' in ${HW_INIT_RC#"${DONOR_FS_DIR}/"}"
  fi
  chmod 0644 "${HW_INIT_RC}"
fi

RC_PATCHED=0
for rc_root in \
  "${DONOR_FS_DIR}/system/etc/init" \
  "${DONOR_FS_DIR}/system_ext/etc/init" \
  "${DONOR_FS_DIR}/system/system_ext/etc/init" \
  "${DONOR_FS_DIR}/product/etc/init" \
  "${DONOR_FS_DIR}/system/product/etc/init" \
  "${DONOR_FS_DIR}"/my_*/etc/init \
  "${DONOR_FS_DIR}"/system/my_*/etc/init; do
  [[ -d "${rc_root}" ]] || continue
  while IFS= read -r -d '' rc_file; do
    if grep -qE 'encryption=(Require|DeleteIfNecessary|Attempt)|key=per_boot_ref' "${rc_file}"; then
      sed -i -E 's/encryption=(Require|DeleteIfNecessary|Attempt)/encryption=None/g; s/[[:space:]]+key=per_boot_ref//g' "${rc_file}"
      chmod 0644 "${rc_file}"
      RC_PATCHED=$((RC_PATCHED + 1))
      log_report "  [INIT] Patched encryption flags -> None in ${rc_file#"${DONOR_FS_DIR}/"}"
    fi
  done < <(find "${rc_root}" -type f -name '*.rc' -print0)
done
log_report "  [INIT] Total .rc files patched for encryption=None: ${RC_PATCHED}"

# 10. Stage OncliteOos16Hooks.apk if present (optional Vector/LSPosed fallback)
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -f "${REPO_ROOT}/OncliteOos16Hooks.apk" ]]; then
  EXT_DEST="${DONOR_FS_DIR}/system_ext/etc/onclite_extras"
  [[ -d "${DONOR_FS_DIR}/system_ext/etc" ]] || EXT_DEST="${DONOR_FS_DIR}/system/system_ext/etc/onclite_extras"
  mkdir -p "${EXT_DEST}"
  cp -f "${REPO_ROOT}/OncliteOos16Hooks.apk" "${EXT_DEST}/OncliteOos16Hooks.apk"
  chmod 0644 "${EXT_DEST}/OncliteOos16Hooks.apk"
  log_report "  [HOOKS] Staged OncliteOos16Hooks.apk -> ${EXT_DEST#"${DONOR_FS_DIR}/"}/OncliteOos16Hooks.apk"
fi

# 10b. Deterministic native smali patches (sig bypass + all 4 HookEntry.java hooks).
# Enabled by default; auto-generates a build-time keystore if ONCLITE_SIGN_KEYSTORE is unset.
if [[ -f "${REPO_ROOT}/scripts/04e_patch_apks_smali.sh" ]]; then
  bash "${REPO_ROOT}/scripts/04e_patch_apks_smali.sh" "${DONOR_FS_DIR}" | tee -a "${REPORT_FILE}"
fi

log_report "=== Patching complete ==="
