#!/usr/bin/env bash
# 04_patch.sh — Apply CPH2619 (OxygenOS 16) -> Redmi Y3 (onclite) adaptations.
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

log_report "=== CPH2619 (OOS16) -> onclite Patch Report ==="
log_report "Stack: Qualcomm/Adreno -> Qualcomm/Adreno (no MediaTek prop stripping)"

# Helper: update or append key=value inside a build.prop file
set_prop() {
  local prop_file="$1"
  local key="$2"
  local value="$3"

  [[ -f "${prop_file}" ]] || return 0
  if grep -qE "^${key}=" "${prop_file}"; then
    sed -i "s|^${key}=.*|${key}=${value}|" "${prop_file}"
  else
    printf '\n%s=%s\n' "${key}" "${value}" >> "${prop_file}"
  fi
}

# Collect target build.prop files across system, system_ext, and my_product
TARGET_PROPS=()
for candidate in \
  "${DONOR_FS_DIR}/system/system/build.prop" \
  "${DONOR_FS_DIR}/system/build.prop" \
  "${DONOR_FS_DIR}/system_ext/etc/build.prop" \
  "${DONOR_FS_DIR}/system_ext/build.prop" \
  "${DONOR_FS_DIR}/my_product/build.prop" \
  "${DONOR_FS_DIR}/my_product/etc/build.prop"; do
  if [[ -f "${candidate}" ]]; then
    TARGET_PROPS+=("${candidate}")
  fi
done

log_report "Target build.prop files:"
for pf in "${TARGET_PROPS[@]}"; do
  log_report "  - ${pf#"${DONOR_FS_DIR}/"}"
done

# 1. Apply build_prop_overrides.prop to system, system_ext, and my_product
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
  log_report "WARNING: Overrides file not found: ${OVERRIDES_FILE}"
fi

# 2. Explicitly enforce critical onclite display, RAM, and SELinux test properties
for pf in "${TARGET_PROPS[@]}"; do
  set_prop "${pf}" "ro.sf.lcd_density" "320"
  set_prop "${pf}" "ro.config.low_ram" "false"
  set_prop "${pf}" "ro.boot.selinux" "permissive"
  # Disable AOD / optical UDFPS flags so 720p IPS LCD + rear capacitive FP are respected
  set_prop "${pf}" "ro.vendor.oplus.aod.support" "0"
  set_prop "${pf}" "persist.sys.oplus.aod.enable" "0"
  set_prop "${pf}" "ro.hardware.fp.fod" "false"
  set_prop "${pf}" "persist.sys.fp.udfps.enable" "0"
done
log_report "Enforced ro.sf.lcd_density=320, ro.config.low_ram=false, AOD/UDFPS off, and ro.boot.selinux=permissive"

# 3. Disable donor optical UDFPS & AOD overlays/rc hooks safely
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

# 4. Add initial boot SELinux permissive note / init hook (primary switch is boot.img cmdline!)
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
EOF
  log_report "Wrote init debug hook: ${INIT_DEST#"${DONOR_FS_DIR}/"}/99_onclite_debug.rc"
fi

if [[ -f "${BASE_IMG_DIR}/boot.img" ]]; then
  log_report "NOTE: For kernel 4.19 onclite, ensure boot.img cmdline includes 'androidboot.selinux=permissive' during initial bring-up (not binary-patched blindly here)."
fi

# 5. Merge custom init fragments from patches/init_fragments/*.rc if present
if [[ -d "${PATCHES_DIR}/init_fragments" && -d "${INIT_DEST}" ]]; then
  shopt -s nullglob
  for rc_file in "${PATCHES_DIR}/init_fragments/"*.rc; do
    cp -f "${rc_file}" "${INIT_DEST}/"
    log_report "  [INIT] Copied $(basename "${rc_file}") -> ${INIT_DEST#"${DONOR_FS_DIR}/"}/"
  done
  shopt -u nullglob
fi

# 6. Copy custom patch files from patches/<partition>/... into donor_fs/<partition>/...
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

# 7. Copy custom RRO overlays from overlays/ (*.apk or partition subdirectories)
if [[ -d "${OVERLAYS_DIR}" ]]; then
  OVERLAY_TARGET="${DONOR_FS_DIR}/product/overlay"
  [[ -d "${OVERLAY_TARGET}" ]] || OVERLAY_TARGET="${DONOR_FS_DIR}/system_ext/overlay"
  mkdir -p "${OVERLAY_TARGET}"

  shopt -s nullglob
  for ovl in "${OVERLAYS_DIR}"/*.apk; do
    cp -f "${ovl}" "${OVERLAY_TARGET}/"
    log_report "  [OVERLAY] Copied $(basename "${ovl}") -> ${OVERLAY_TARGET#"${DONOR_FS_DIR}/"}/"
  done
  shopt -u nullglob

  for ovl_dir in "${OVERLAYS_DIR}"/*; do
    [[ -d "${ovl_dir}" ]] || continue
    ovl_name="$(basename "${ovl_dir}")"
    if [[ -d "${DONOR_FS_DIR}/${ovl_name}" ]]; then
      mkdir -p "${DONOR_FS_DIR}/${ovl_name}/overlay"
      cp -a "${ovl_dir}/." "${DONOR_FS_DIR}/${ovl_name}/overlay/"
      log_report "  [OVERLAY] Merged overlays/${ovl_name}/ -> ${ovl_name}/overlay/"
    fi
  done
fi

log_report "=== Patching complete ==="
