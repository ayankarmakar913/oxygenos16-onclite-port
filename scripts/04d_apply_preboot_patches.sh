#!/usr/bin/env bash
# 04d_apply_preboot_patches.sh — Apply EXT4 APEX conversion, Closure C 32-bit HAL support,
# and 32-bit Treble system-namespace delta directly into the merged A-only system tree
# (work/donor_fs/system/system) before 05_repack.sh packs system.img.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <work_dir> <preboot_dir>" >&2
  exit 1
fi

WORK_DIR="$(realpath "$1")"
PREBOOT_DIR="$(realpath "$2")"
SYS_ROOT="${WORK_DIR}/donor_fs/system"
SYS_INNER="${SYS_ROOT}/system"
REPORT="${WORK_DIR}/preboot_apply_report.txt"

if [[ ! -d "${SYS_INNER}" ]]; then
  echo "ERROR: Merged system tree not found: ${SYS_INNER}" >&2
  exit 1
fi

: > "${REPORT}"
log() {
  echo "$*" | tee -a "${REPORT}"
}

APEX_ZIP="${APEX_PATCH_ZIP:-${PREBOOT_DIR}/OOS16_CPH2621_onclite_EXT4_APEX_patch.zip}"
PATCH32_ZIP="${PATCH32_ZIP:-${PREBOOT_DIR}/OOS16_CPH2621_onclite_32BIT_HAL_patch.zip}"
SYSNS_ZIP="${SYSNS_FIX_ZIP:-${PREBOOT_DIR}/OOS16_CPH2621_onclite_32BIT_SYSNS_fix.zip}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

# 1. EXT4 APEX patch (replaces 7 EROFS APEXes with journal-less EXT4 for kernel 4.9.337)
if [[ -f "${APEX_ZIP}" ]]; then
  log "=== Applying EXT4 APEX patch: $(basename "${APEX_ZIP}") ==="
  mkdir -p "${TMP_DIR}/apex"
  unzip -q -o "${APEX_ZIP}" "apex/*" -d "${TMP_DIR}/apex"
  for sub in system_apex system_ext_apex; do
    src_dir="${TMP_DIR}/apex/apex/${sub}"
    [[ -d "${src_dir}" ]] || continue
    if [[ "${sub}" == "system_apex" ]]; then
      dst_dir="${SYS_INNER}/apex"
    else
      dst_dir="${SYS_INNER}/system_ext/apex"
    fi
    mkdir -p "${dst_dir}"
    for apex_file in "${src_dir}/"*.apex; do
      [[ -f "${apex_file}" ]] || continue
      base="$(basename "${apex_file}")"
      cp -f "${apex_file}" "${dst_dir}/${base}"
      chmod 0644 "${dst_dir}/${base}"
      log "  [APEX-EXT4] ${base} -> ${dst_dir#"${SYS_ROOT}"}/${base}"
    done
  done
else
  log "ERROR: Missing EXT4 APEX patch zip: ${APEX_ZIP}"
  [[ "${REQUIRE_PREBOOT:-1}" == "1" ]] && exit 1
fi

# 2. Closure C 32-bit vendor HAL patch (journal-less EXT4 runtime.apex + linker + 4 bionic symlinks + libs)
if [[ -f "${PATCH32_ZIP}" ]]; then
  log "=== Applying 32-bit HAL patch (Closure C): $(basename "${PATCH32_ZIP}") ==="
  mkdir -p "${TMP_DIR}/p32"
  unzip -q -o "${PATCH32_ZIP}" "apex/*" "lib/*" -d "${TMP_DIR}/p32"
  if [[ -f "${TMP_DIR}/p32/apex/com.android.runtime.apex" ]]; then
    mkdir -p "${SYS_INNER}/apex"
    cp -f "${TMP_DIR}/p32/apex/com.android.runtime.apex" "${SYS_INNER}/apex/com.android.runtime.apex"
    chmod 0644 "${SYS_INNER}/apex/com.android.runtime.apex"
    log "  [PATCH32] Installed 32+64-bit com.android.runtime.apex"
  fi
  if [[ -d "${TMP_DIR}/p32/lib" ]]; then
    mkdir -p "${SYS_INNER}/lib"
    cnt=0
    for so in "${TMP_DIR}/p32/lib/"*.so; do
      [[ -f "${so}" ]] || continue
      cp -f "${so}" "${SYS_INNER}/lib/$(basename "${so}")"
      chmod 0644 "${SYS_INNER}/lib/$(basename "${so}")"
      cnt=$((cnt + 1))
    done
    log "  [PATCH32] Installed ${cnt} 32-bit lib(s) -> /system/lib/"
  fi
  # Ensure /system/bin/linker symlink
  mkdir -p "${SYS_INNER}/bin"
  ln -sfn "/apex/com.android.runtime/bin/linker" "${SYS_INNER}/bin/linker"
  log "  [PATCH32] Symlink /system/bin/linker -> /apex/com.android.runtime/bin/linker"
  # Ensure the 4 bionic symlinks in /system/lib/
  for blib in libc.so libdl.so libdl_android.so libm.so; do
    ln -sfn "/apex/com.android.runtime/lib/bionic/${blib}" "${SYS_INNER}/lib/${blib}"
    log "  [PATCH32] Symlink /system/lib/${blib} -> /apex/com.android.runtime/lib/bionic/${blib}"
  done
else
  log "ERROR: Missing 32-bit HAL patch zip: ${PATCH32_ZIP}"
  [[ "${REQUIRE_PREBOOT:-1}" == "1" ]] && exit 1
fi

# 3. 32-bit Treble system-namespace delta fix (64 missing /system/lib/*.so)
if [[ -f "${SYSNS_ZIP}" ]]; then
  log "=== Applying 32-bit SYSNS delta fix: $(basename "${SYSNS_ZIP}") ==="
  mkdir -p "${TMP_DIR}/sysns"
  unzip -q -o "${SYSNS_ZIP}" "lib/*" -d "${TMP_DIR}/sysns" || true
  if [[ -d "${TMP_DIR}/sysns/lib" ]]; then
    mkdir -p "${SYS_INNER}/lib"
    cnt=0
    for so in "${TMP_DIR}/sysns/lib/"*.so; do
      [[ -f "${so}" ]] || continue
      cp -f "${so}" "${SYS_INNER}/lib/$(basename "${so}")"
      chmod 0644 "${SYS_INNER}/lib/$(basename "${so}")"
      cnt=$((cnt + 1))
    done
    log "  [SYSNS] Installed ${cnt} missing 32-bit system-namespace lib(s) -> /system/lib/"
  fi
else
  log "ERROR: Missing 32-bit SYSNS fix zip: ${SYSNS_ZIP}"
  [[ "${REQUIRE_PREBOOT:-1}" == "1" ]] && exit 1
fi

log "=== Preboot patches applied successfully ==="
