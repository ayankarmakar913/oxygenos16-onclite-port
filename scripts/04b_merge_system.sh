#!/usr/bin/env bash
# 04b_merge_system.sh — Flatten/merge debloated donor partitions (system_ext, product, my_*)
# into a single A-only system-as-root tree under work/donor_fs/system, create top-level
# symlinks, and assemble a merged SELinux file_contexts file for mkfs.erofs.
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <work_dir>" >&2
  exit 1
fi

WORK_DIR="$(realpath "$1")"
DONOR_FS_DIR="${WORK_DIR}/donor_fs"
SYS_ROOT="${DONOR_FS_DIR}/system"
SYS_INNER="${SYS_ROOT}/system"
MERGED_FC="${WORK_DIR}/merged_file_contexts"
MERGE_REPORT="${WORK_DIR}/merge_report.txt"

if [[ ! -d "${SYS_ROOT}" ]]; then
  echo "ERROR: Missing donor system root: ${SYS_ROOT}" >&2
  exit 1
fi
if [[ ! -d "${SYS_INNER}" ]]; then
  echo "ERROR: Expected system-as-root layout (missing ${SYS_INNER})" >&2
  exit 1
fi

: > "${MERGE_REPORT}"
log() {
  echo "$*" | tee -a "${MERGE_REPORT}"
}

log "=== Donor system/ root BEFORE merge ==="
ls -la "${SYS_ROOT}" | tee -a "${MERGE_REPORT}"
log "=== Donor system/system/ BEFORE merge ==="
ls -la "${SYS_INNER}" | tee -a "${MERGE_REPORT}"

# Partitions to flatten into system/system/<part> with top-level symlink /<part> -> /system/<part>
MERGE_PARTS=(
  system_ext
  product
  my_product
  my_stock
  my_region
  my_bigball
  my_carrier
  my_engineering
  my_heytap
  my_manifest
)

for part in "${MERGE_PARTS[@]}"; do
  src="${DONOR_FS_DIR}/${part}"
  if [[ ! -d "${src}" ]]; then
    log "[MERGE-SKIP] ${part} (not present)"
    continue
  fi

  dest="${SYS_INNER}/${part}"
  top_link="${SYS_ROOT}/${part}"

  # Clear existing empty mountpoint/symlink at system/system/<part> before moving content in
  if [[ -L "${dest}" ]]; then
    rm -f "${dest}"
  elif [[ -d "${dest}" ]]; then
    if [[ -n "$(ls -A "${dest}" 2>/dev/null || true)" ]]; then
      log "[MERGE-COMBINE] ${part} -> system/system/${part} (destination non-empty, merging contents)"
      cp -a "${src}/." "${dest}/"
      rm -rf "${src}"
    else
      rmdir "${dest}"
      mv "${src}" "${dest}"
      log "[MERGE-MOVE] ${part} -> system/system/${part}"
    fi
  else
    mv "${src}" "${dest}"
    log "[MERGE-MOVE] ${part} -> system/system/${part}"
  fi

  # If cp path wasn't used and src still exists (impossible after mv), sanity guard
  if [[ -d "${src}" ]]; then
    cp -a "${src}/." "${dest}/"
    rm -rf "${src}"
  fi

  # Ensure top-level symlink inside system/ points /<part> -> /system/<part>
  if [[ -L "${top_link}" || -f "${top_link}" ]]; then
    rm -f "${top_link}"
  elif [[ -d "${top_link}" ]]; then
    rm -rf "${top_link}"
  fi
  ln -s "/system/${part}" "${top_link}"
  log "[SYMLINK] /${part} -> /system/${part}"
done

# Sanity check top-level system-as-root essentials
for essential in vendor odm my_company my_preload my_reserve; do
  if [[ ! -e "${SYS_ROOT}/${essential}" && ! -L "${SYS_ROOT}/${essential}" ]]; then
    mkdir -p "${SYS_ROOT}/${essential}"
    log "[MOUNTPOINT] Created /${essential}"
  fi
done
if [[ ! -e "${SYS_ROOT}/init" && ! -L "${SYS_ROOT}/init" ]]; then
  ln -s "/system/bin/init" "${SYS_ROOT}/init"
  log "[SYMLINK] /init -> /system/bin/init"
fi

# Merge stranded my_product/product_overlay/* -> system/system/product/*
# (Fixes unregistered OplusCamera OCS SDK jars/permissions on non-dynamic A-only layout;
#  copy without duplicating existing files and preserve 0644/0755 perms.)
POVL_SRC="${SYS_INNER}/my_product/product_overlay"
if [[ -d "${POVL_SRC}" ]]; then
  log "[MERGE-PRODUCT-OVERLAY] Copying my_product/product_overlay/* -> system/system/product/*"
  cp -rn "${POVL_SRC}/." "${SYS_INNER}/product/"
  # Normalize permissions (dirs 0755, files 0644)
  find "${SYS_INNER}/product/etc/permissions" -type f -exec chmod 0644 {} + 2>/dev/null || true
  find "${SYS_INNER}/product/framework" -type f -exec chmod 0644 {} + 2>/dev/null || true
  # Also repair malformed XML declarations (e.g. '<? xml' -> '<?xml') in merged permissions XMLs
  while IFS= read -r -d '' xml; do
    if grep -qE '^<\?[[:space:]]+xml' "${xml}" 2>/dev/null; then
      sed -i -E '1s/^<\?[[:space:]]+xml[[:space:]]+version[[:space:]]*=[[:space:]]*"([^"]+)"[[:space:]]+encoding[[:space:]]*=[[:space:]]*"([^"]+)"[[:space:]]*\?>/<?xml version="\1" encoding="\2"?>/' "${xml}"
      log "[XML-FIX] Normalized declaration in ${xml#"${SYS_ROOT}"}"
    fi
  done < <(find "${SYS_INNER}/product/etc/permissions" -type f -name '*.xml' -print0 2>/dev/null)
fi

# Defensive broken-symlink check across flattened my_* dirs
BROKEN_LINKS="$(find "${SYS_INNER}"/my_* -xtype l 2>/dev/null || true)"
if [[ -n "${BROKEN_LINKS}" ]]; then
  log "[WARN] Broken symlinks detected under my_*:"
  echo "${BROKEN_LINKS}" | tee -a "${MERGE_REPORT}"
else
  log "[SYMLINK-CHECK] 0 broken symlinks under /system/my_*"
fi

# ---------------------------------------------------------------------------
# App placement: promote KEEP del-apps to system app/, move uninstallable
# apps to my_stock/del-app/, and stage LineageOS Aperture if available.
# ---------------------------------------------------------------------------
MY_STOCK_APP="${SYS_INNER}/my_stock/app"
MY_STOCK_DEL="${SYS_INNER}/my_stock/del-app"
mkdir -p "${MY_STOCK_APP}" "${MY_STOCK_DEL}"

# Promote these 4 from my_stock/del-app -> my_stock/app so they stay system apps
for app in NewSoundRecorder OppoNote2 OPWidget Pictorial; do
  if [[ -d "${MY_STOCK_DEL}/${app}" && ! -d "${MY_STOCK_APP}/${app}" ]]; then
    mv "${MY_STOCK_DEL}/${app}" "${MY_STOCK_APP}/${app}"
    find "${MY_STOCK_APP}/${app}" -type d -exec chmod 0755 {} +
    find "${MY_STOCK_APP}/${app}" -type f -exec chmod 0644 {} +
    log "[APP-PROMOTE] my_stock/del-app/${app} -> my_stock/app/${app}"
  fi
done

# Ensure these 4 are staged in my_stock/del-app as uninstallable preloaded user apps
# (OOS16 scans /my_stock/del-app -> /system/my_stock/del-app on first boot into /data)
for app in AssistantScreen OppoTranslation OPBreathMode; do
  if [[ -d "${MY_STOCK_APP}/${app}" && ! -d "${MY_STOCK_DEL}/${app}" ]]; then
    mv "${MY_STOCK_APP}/${app}" "${MY_STOCK_DEL}/${app}"
    find "${MY_STOCK_DEL}/${app}" -type d -exec chmod 0755 {} +
    find "${MY_STOCK_DEL}/${app}" -type f -exec chmod 0644 {} +
    log "[DEL-APP] my_stock/app/${app} -> my_stock/del-app/${app}"
  elif [[ -d "${MY_STOCK_DEL}/${app}" ]]; then
    log "[DEL-APP] Verified ${app} present in my_stock/del-app/"
  else
    log "[DEL-APP-WARN] ${app} not found in my_stock/app/ or my_stock/del-app/"
  fi
done

# Stage LineageOS Aperture as stock system camera (replacing removed OplusCamera)
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APERTURE_DEST="${SYS_INNER}/product/app/Aperture"
APERTURE_SRC=""
for cand in \
  "${REPO_ROOT}/patches/aperture/Aperture.apk" \
  "${REPO_ROOT}/overlays/product/Aperture.apk" \
  "${WORK_DIR}/base_fs/product/app/Aperture/Aperture.apk" \
  "${WORK_DIR}/base_fs/system/product/app/Aperture/Aperture.apk"; do
  if [[ -f "${cand}" ]]; then
    APERTURE_SRC="${cand}"
    break
  fi
done
if [[ -n "${APERTURE_SRC}" ]]; then
  mkdir -p "${APERTURE_DEST}"
  cp -f "${APERTURE_SRC}" "${APERTURE_DEST}/Aperture.apk"
  chmod 0755 "${APERTURE_DEST}"
  chmod 0644 "${APERTURE_DEST}/Aperture.apk"
  log "[CAMERA] Staged LineageOS Aperture from ${APERTURE_SRC} -> /system/product/app/Aperture/Aperture.apk"
else
  log "[CAMERA-WARN] LineageOS Aperture.apk not found in repo or base_fs! Place it at patches/aperture/Aperture.apk"
fi

# ---------------------------------------------------------------------------
# Deferred replacement staging for OnePlus apps (ODialer & OnePlus Messages).
# Disabled by default (ENABLE_OPLUS_DIALER_MESSAGES=0) so GoogleDialer and
# Google Messages stay kept until ODialer/OplusMessages are re-enabled later.
# Keeps my_stock/priv-app/InCallUI and my_stock/app/COSA untouched.
# ---------------------------------------------------------------------------
stage_optional_replacement() {
  local label="$1"
  local dest_apk="$2"
  local remove_dir="$3"
  local env_url="$4"
  shift 4
  local src="" cand="" tmp_apk=""

  for cand in "$@"; do
    if [[ -f "${cand}" && -s "${cand}" ]]; then
      src="${cand}"
      break
    fi
  done

  if [[ -z "${src}" && -n "${env_url}" ]]; then
    tmp_apk="$(mktemp --suffix=.apk)"
    if curl -fsSL --retry 2 -o "${tmp_apk}" "${env_url}" && [[ -s "${tmp_apk}" ]]; then
      src="${tmp_apk}"
      log "[REPLACE] Downloaded ${label} from ${env_url}"
    else
      rm -f "${tmp_apk}"
      tmp_apk=""
      log "[REPLACE-WARN] Failed to download ${label} from ${env_url}; keeping existing Google app."
    fi
  fi

  if [[ -n "${src}" ]]; then
    mkdir -p "$(dirname "${dest_apk}")"
    cp -f "${src}" "${dest_apk}"
    chmod 0755 "$(dirname "${dest_apk}")"
    chmod 0644 "${dest_apk}"
    [[ -n "${tmp_apk}" ]] && rm -f "${tmp_apk}"
    log "[REPLACE] Staged ${label} -> ${dest_apk#"${SYS_ROOT}"}"
    if [[ -d "${remove_dir}" ]]; then
      rm -rf "${remove_dir}"
      log "[REPLACE] Removed ${remove_dir#"${SYS_ROOT}"} (replaced by ${label})"
    fi
  else
    log "[REPLACE-WARN] ${label} not found (checked local patches/ & URL env); keeping ${remove_dir#"${SYS_ROOT}"}"
  fi
}

if [[ "${ENABLE_OPLUS_DIALER_MESSAGES:-0}" == "1" ]]; then
  ODIALER_SPLITS_DIR="${REPO_ROOT}/patches/oneplus_apps/ODialer_splits"
  if [[ -s "${ODIALER_SPLITS_DIR}/base.apk" ]]; then
    ODIALER_DEST_DIR="${SYS_INNER}/my_stock/priv-app/ODialer"
    rm -rf "${ODIALER_DEST_DIR}"
    mkdir -p "${ODIALER_DEST_DIR}"
    cp -f "${ODIALER_SPLITS_DIR}/base.apk" "${ODIALER_DEST_DIR}/ODialer.apk"
    chmod 0644 "${ODIALER_DEST_DIR}/ODialer.apk"
    for split_apk in "${ODIALER_SPLITS_DIR}"/split_config.*.apk; do
      [[ -f "${split_apk}" ]] || continue
      cp -f "${split_apk}" "${ODIALER_DEST_DIR}/$(basename "${split_apk}")"
      chmod 0644 "${ODIALER_DEST_DIR}/$(basename "${split_apk}")"
    done
    chmod 0755 "${ODIALER_DEST_DIR}"
    log "[REPLACE] Staged ODialer split bundle -> /system/my_stock/priv-app/ODialer/ ($(ls -1 "${ODIALER_DEST_DIR}" | tr '\n' ' '))"
    if [[ -d "${SYS_INNER}/my_product/priv-app/GoogleDialer" ]]; then
      rm -rf "${SYS_INNER}/my_product/priv-app/GoogleDialer"
      log "[REPLACE] Removed /system/my_product/priv-app/GoogleDialer (replaced by ODialer split bundle)"
    fi
  else
    stage_optional_replacement \
      "ODialer" \
      "${SYS_INNER}/my_stock/priv-app/ODialer/ODialer.apk" \
      "${SYS_INNER}/my_product/priv-app/GoogleDialer" \
      "${ODIALER_URL:-}" \
      "${REPO_ROOT}/patches/odialer/ODialer.apk" \
      "${REPO_ROOT}/patches/oneplus_apps/ODialer.apk"
  fi

  stage_optional_replacement \
    "OplusMessages" \
    "${SYS_INNER}/my_stock/priv-app/OplusMessages/OplusMessages.apk" \
    "${SYS_INNER}/my_product/priv-app/Messages" \
    "${OPLUS_MESSAGES_URL:-}" \
    "${REPO_ROOT}/patches/messages/Messages.apk" \
    "${REPO_ROOT}/patches/oneplus_apps/Messages.apk" \
    "${REPO_ROOT}/patches/messages/OplusMessages.apk" \
    "${REPO_ROOT}/patches/oneplus_apps/OplusMessages.apk"
else
  log "[REPLACE-SKIP] Deferring ODialer & OplusMessages (ENABLE_OPLUS_DIALER_MESSAGES!=1); keeping GoogleDialer & Google Messages."
fi

# Ensure executable bits on critical binaries (defensive check)
for bin_dir in "${SYS_INNER}/bin" "${SYS_INNER}/xbin" "${SYS_INNER}/system_ext/bin" "${SYS_INNER}/product/bin"; do
  if [[ -d "${bin_dir}" ]]; then
    find "${bin_dir}" -maxdepth 2 -type f -exec chmod 0755 {} + 2>/dev/null || true
  fi
done

# Build merged SELinux file_contexts so mkfs.erofs preserves valid contexts on all merged paths.
# IMPORTANT: libselinux uses LAST-match-wins semantics, so put generic fallbacks FIRST and
# append official plat/system_ext/product file_contexts AFTER them so specific labels win!
cat > "${MERGED_FC}" <<'EOF'
# Merged A-only system-as-root fallback labels (generated by 04b_merge_system.sh)
/(system/)?system_ext(/.*)?        u:object_r:system_file:s0
/(system/)?product(/.*)?           u:object_r:system_file:s0
/(system/)?my_product(/.*)?        u:object_r:system_file:s0
/(system/)?my_stock(/.*)?          u:object_r:system_file:s0
/(system/)?my_region(/.*)?         u:object_r:system_file:s0
/(system/)?my_bigball(/.*)?        u:object_r:system_file:s0
/(system/)?my_carrier(/.*)?        u:object_r:system_file:s0
/(system/)?my_engineering(/.*)?    u:object_r:system_file:s0
/(system/)?my_heytap(/.*)?         u:object_r:system_file:s0
/(system/)?my_manifest(/.*)?       u:object_r:system_file:s0
/my_product                        u:object_r:system_file:s0
/my_stock                          u:object_r:system_file:s0
/my_region                         u:object_r:system_file:s0
/my_bigball                        u:object_r:system_file:s0
/my_carrier                        u:object_r:system_file:s0
/my_engineering                    u:object_r:system_file:s0
/my_heytap                         u:object_r:system_file:s0
/my_manifest                       u:object_r:system_file:s0
EOF

append_fc() {
  local fc_file="$1"
  [[ -f "${fc_file}" ]] || return 0
  log "[FC] Adding ${fc_file#"${SYS_ROOT}"}"
  awk 'NF >= 2 && $1 !~ /^#/' "${fc_file}" >> "${MERGED_FC}"
  echo "" >> "${MERGED_FC}"
}

append_fc "${SYS_INNER}/etc/selinux/plat_file_contexts"
append_fc "${SYS_INNER}/system_ext/etc/selinux/system_ext_file_contexts"
append_fc "${SYS_INNER}/product/etc/selinux/product_file_contexts"

# Explicit overrides (LAST-match-wins) for onclite bind-mounted BPF replacements
# and oplus_hal_stub so init permits launching them from u:r:init:s0.
cat >> "${MERGED_FC}" <<'EOF'
/system/bin/netbpfload_onclite                  u:object_r:bpfloader_exec:s0
/system/lib64/libnetd_updatable_onclite\.so     u:object_r:system_lib_file:s0
/system/system_ext/bin/oplus_hal_stub           u:object_r:shell_exec:s0
/system/system_ext/bin/onclite_boot_fixes\.sh   u:object_r:shell_exec:s0
/system/etc/init/98_onclite_nonencrypted\.rc    u:object_r:system_file:s0
/system/etc/init/99_onclite_boot_fixes\.rc      u:object_r:system_file:s0
/system/framework/services\.jar                 u:object_r:system_file:s0
/system/framework/framework\.jar                u:object_r:system_file:s0
EOF

# Strip blank lines while keeping fallback rules FIRST and official plat/system_ext/product rules
# AFTER them (libselinux / erofs-utils / 05_repack.sh all apply LAST-match-wins).
awk 'NF >= 2' "${MERGED_FC}" > "${MERGED_FC}.clean"
mv "${MERGED_FC}.clean" "${MERGED_FC}"
log "[FC] Merged file_contexts lines: $(wc -l < "${MERGED_FC}")"

log "=== Donor system/ root AFTER merge ==="
ls -la "${SYS_ROOT}" | tee -a "${MERGE_REPORT}"
log "=== Donor system/system/ AFTER merge ==="
ls -la "${SYS_INNER}" | tee -a "${MERGE_REPORT}"

log "=== Uncompressed merged system/ total ==="
du -sm "${SYS_ROOT}" | tee -a "${MERGE_REPORT}"
log "=== Remaining top-level dirs under donor_fs/ ==="
ls -la "${DONOR_FS_DIR}" | tee -a "${MERGE_REPORT}"
