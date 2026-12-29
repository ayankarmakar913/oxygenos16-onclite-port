#!/usr/bin/env bash
# 03_debloat.sh — Inventory donor partitions, aggressively strip non-core bloat listed in
# configs/debloat_lists/safe_strip.txt with strict boot-critical keep-list protection,
# and record before/after uncompressed MB per partition for 05_repack.sh.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <work_dir> <debloat_list_file>" >&2
  exit 1
fi

WORK_DIR="$1"
LIST_FILE="$2"
DONOR_FS_DIR="${WORK_DIR}/donor_fs"
REPORT_FILE="${WORK_DIR}/debloat_report.txt"
BEFORE_TSV="${WORK_DIR}/partition_sizes_before.tsv"
AFTER_TSV="${WORK_DIR}/partition_sizes_after.tsv"

if [[ ! -d "${DONOR_FS_DIR}" ]]; then
  echo "ERROR: Donor filesystem directory not found: ${DONOR_FS_DIR}" >&2
  exit 1
fi
if [[ ! -f "${LIST_FILE}" ]]; then
  echo "ERROR: Debloat list file not found: ${LIST_FILE}" >&2
  exit 1
fi

: > "${REPORT_FILE}"
: > "${BEFORE_TSV}"
: > "${AFTER_TSV}"

log() {
  echo "$*" | tee -a "${REPORT_FILE}"
}

record_partition_sizes() {
  local tsv="$1"
  : > "${tsv}"
  for part_dir in "${DONOR_FS_DIR}"/*; do
    [[ -d "${part_dir}" ]] || continue
    local part mb
    part="$(basename "${part_dir}")"
    mb="$(du -sm "${part_dir}" | awk '{print $1}')"
    printf '%s\t%s\n' "${part}" "${mb}" >> "${tsv}"
  done
}

# 1. Record BEFORE sizes per partition
log "=== Donor size BEFORE debloat ==="
record_partition_sizes "${BEFORE_TSV}"
cat "${BEFORE_TSV}" | tee -a "${REPORT_FILE}"
BEFORE_TOTAL_MB="$(awk -F'\t' '{s+=$2} END {print s+0}' "${BEFORE_TSV}")"
log "TOTAL BEFORE: ${BEFORE_TOTAL_MB} MB"

# 2. Inventory: top 50 largest directories & top 50 largest files in key donor partitions
INV_PARTS=()
for p in my_product my_stock system_ext product; do
  if [[ -d "${DONOR_FS_DIR}/${p}" ]]; then
    INV_PARTS+=("${DONOR_FS_DIR}/${p}")
  fi
done

if [[ ${#INV_PARTS[@]} -gt 0 ]]; then
  log ""
  log "=== INVENTORY: Top 50 largest directories (my_product, my_stock, system_ext, product) ==="
  du -m --max-depth=3 "${INV_PARTS[@]}" 2>/dev/null \
    | sort -rn \
    | awk 'NR<=50' \
    | sed "s|${DONOR_FS_DIR}/||" \
    | tee -a "${REPORT_FILE}"

  log ""
  log "=== INVENTORY: Top 50 largest APKs / model / media files ==="
  find "${INV_PARTS[@]}" -type f \
    \( -iname '*.apk' -o -iname '*.bin' -o -iname '*.tflite' -o -iname '*.onnx' -o -iname '*.gguf' -o -iname '*.mp4' -o -iname '*.zip' -o -iname '*.dat' -o -iname '*.so' -o -iname '*.pb' \) \
    -printf '%s\t%p\n' 2>/dev/null \
    | sort -rn \
    | awk 'NR<=50' \
    | awk -F'\t' -v base="${DONOR_FS_DIR}/" '{sub(base, "", $2); printf "%7.1f MB\t%s\n", $1/1048576, $2}' \
    | tee -a "${REPORT_FILE}"

  log ""
  log "=== INVENTORY: All app/priv-app/del-app/preload/media dirs (my_product, my_stock, product, system_ext) ==="
  find "${INV_PARTS[@]}" -maxdepth 3 -type d \
    \( -path '*/app/*' -o -path '*/priv-app/*' -o -path '*/del-app/*' -o -path '*/preload/*' -o -path '*/media/*' \) \
    -exec du -sm {} + 2>/dev/null \
    | sort -rn \
    | awk 'NR<=120' \
    | sed "s|${DONOR_FS_DIR}/||" \
    | tee -a "${REPORT_FILE}"

  log ""
  log "=== INVENTORY: Dialer / Contacts / Messages / Launcher / GMS / Play Store packages ==="
  find "${DONOR_FS_DIR}" -maxdepth 4 \( -type d -o -type f -name '*.apk' \) \
    \( -iname '*dialer*' -o -iname '*incall*' -o -iname '*telecom*' -o -iname '*teleservice*' \
       -o -iname '*contact*' -o -iname '*message*' -o -iname '*mms*' -o -iname '*bugle*' \
       -o -iname '*launcher*' -o -iname '*gmscore*' -o -iname '*phonesky*' -o -iname '*gsf*' \
       -o -iname '*googleservicesframework*' -o -iname '*webview*' -o -iname '*trichrome*' \) \
    2>/dev/null | sed "s|^${DONOR_FS_DIR}/|  [CORE-CHECK] |" | sort | tee -a "${REPORT_FILE}" || true
fi

# 3. Hard protection guard: never let glob/bare rules delete boot-critical, GMS core,
#    launcher, telephony, WebView, or Dialer/Contacts/Messages packages.
is_protected_path() {
  local rel_path="$1"
  local lower
  lower="$(printf '%s' "${rel_path}" | tr '[:upper:]' '[:lower:]')"

  # Never delete inside core framework/lib/bin/vendor dirs via bare/glob rules
  if [[ "${lower}" == */framework/* || "${lower}" == system/system/framework/* || \
        "${lower}" == */lib/* || "${lower}" == */lib64/* ]]; then
    return 0
  fi

  local base
  base="$(basename "${rel_path}" | tr '[:upper:]' '[:lower:]')"

  # Boot-critical UI, Settings, Launcher, GMS Play Store, Telephony, Dialer/Contacts/Messages
  case "${base}" in
    *systemui*|*settings*|*keyguard*|*packageinstaller*|*permissioncontroller*|*documentsui*| \
    *webview*|*trichrome*|*gmscore*|*prebuiltgmscore*|*googleservicesframework*|*phonesky*| \
    *googleextservices*|*googleextshared*|*googlepartnersetup*|*modulemetadata*| \
    *systemlauncher*|*opluslauncher*|*launcher*| \
    *teleservice*|*telecom*|*incallui*|*telephony*|*ims*|*qti*|*qualcomm*|*adreno*| \
    *wifi*|*bluetooth*|*nfc*| \
    *dialer*|*contacts*|*mms*|*messages*|*bugle*| \
    *calendarprovider*|*contactsprovider*|*mediaprovider*|*downloadprovider*| \
    *telephonyprovider*|*blockednumberprovider*|*userdictionaryprovider*| \
    *externalstorageprovider*|*calllogbackup*|*carrierconfig*|*cellbroadcast*| \
    *inputmethod*|*latinime*|*gboard*|*opluskeyboard*)
      return 0
      ;;
  esac
  return 1
}

removed_count=0

remove_path() {
  local target="$1"
  local bypass_guard="${2:-0}"
  [[ -e "${target}" || -L "${target}" ]] || return 0
  local rel="${target#"${DONOR_FS_DIR}/"}"

  if (( bypass_guard == 0 )) && is_protected_path "${rel}"; then
    log "  [PROTECTED-SKIP] ${rel}"
    return 0
  fi

  local sz_mb=0
  sz_mb="$(du -sm "${target}" 2>/dev/null | awk '{print $1}' || echo 0)"
  log "  [STRIP ${sz_mb} MB] ${rel}"
  rm -rf "${target}"
  removed_count=$(( removed_count + 1 ))
}

log ""
log "=== Processing debloat list: ${LIST_FILE} ==="
while IFS= read -r raw_line || [[ -n "${raw_line}" ]]; do
  line="${raw_line%%#*}"
  line="$(printf '%s' "${line}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  [[ -z "${line}" ]] && continue

  if [[ "${line}" == *".."* || "${line}" == "/" || "${line}" == "*" ]]; then
    log "WARNING: Refusing unsafe debloat pattern: '${line}'"
    continue
  fi

  # Format A: file-ext:<ext> — remove matching model files inside safe donor partitions
  if [[ "${line}" == file-ext:* ]]; then
    ext="${line#file-ext:}"
    ext="${ext#.}"
    [[ -n "${ext}" ]] || continue
    if [[ ${#INV_PARTS[@]} -gt 0 ]]; then
      while IFS= read -r found; do
        [[ -n "${found}" ]] || continue
        remove_path "${found}" 1
      done < <(find "${INV_PARTS[@]}" -type f -iname "*.${ext}" 2>/dev/null || true)
    fi
    continue
  fi

  # Format B: partition:relative/path — explicit path/glob inside one partition
  if [[ "${line}" == *:* ]]; then
    part="${line%%:*}"
    rel="${line#*:}"
    rel="${rel#/}"
    if [[ -z "${part}" || -z "${rel}" ]]; then
      log "WARNING: Skipping malformed entry: '${line}'"
      continue
    fi
    # Wildcard partition:path still respects guard; exact path without glob bypasses guard intentionally
    bypass=1
    if [[ "${rel}" == *"*"* || "${rel}" == *"?"* || "${rel}" == *"["* ]]; then
      bypass=0
    fi
    target_glob="${DONOR_FS_DIR}/${part}/${rel}"
    shopt -s nullglob
    matches=( ${target_glob} )
    shopt -u nullglob
    for m in "${matches[@]}"; do
      remove_path "${m}" "${bypass}"
    done
    continue
  fi

  # Format C: bare name/glob matched safely inside app/, priv-app/, del-app/, preload/, overlay/
  while IFS= read -r found; do
    [[ -n "${found}" ]] || continue
    remove_path "${found}" 0
  done < <(
    find "${DONOR_FS_DIR}" -maxdepth 5 \
      \( -path '*/app/*' -o -path '*/priv-app/*' -o -path '*/del-app/*' -o -path '*/preload/*' -o -path '*/overlay/*' \) \
      -iname "${line}" 2>/dev/null || true
  )
done < "${LIST_FILE}"

# 4. Remaining AOD / optical UDFPS candidates check
log ""
log "=== Remaining AOD / optical UDFPS candidates ==="
find "${DONOR_FS_DIR}" -maxdepth 5 \
  \( -iname '*aod*' -o -iname '*udfps*' -o -iname '*onscreenfingerprint*' -o -iname '*fod*' \) \
  ! -iname '*SystemUI*' ! -iname '*framework*' \
  2>/dev/null | sed "s|^${DONOR_FS_DIR}/|  [CANDIDATE] |" | tee -a "${REPORT_FILE}" || true

# 5. Core stack survival sanity check
log ""
log "=== Core stack survival check ==="
for check_glob in '*SystemUI*' '*Settings*' '*GmsCore*' '*Phonesky*' '*GoogleServicesFramework*' '*Launcher*' '*Dialer*' '*InCallUI*' '*Contact*' '*Mms*' '*Message*'; do
  hits="$(find "${DONOR_FS_DIR}" -maxdepth 4 -iname "${check_glob}" \( -type d -o -name '*.apk' \) 2>/dev/null | head -n 5 | sed "s|^${DONOR_FS_DIR}/||" | tr '\n' ',' | sed 's/,$//')"
  log "  [KEEP-CHECK] ${check_glob}: ${hits:-NONE FOUND!}"
done

# 6. Record AFTER sizes per partition
log ""
log "=== Donor size AFTER debloat ==="
record_partition_sizes "${AFTER_TSV}"
cat "${AFTER_TSV}" | tee -a "${REPORT_FILE}"
AFTER_TOTAL_MB="$(awk -F'\t' '{s+=$2} END {print s+0}' "${AFTER_TSV}")"
FREED_MB=$(( BEFORE_TOTAL_MB - AFTER_TOTAL_MB ))
log "Removed ${removed_count} item(s). TOTAL: ${BEFORE_TOTAL_MB} MB -> ${AFTER_TOTAL_MB} MB (freed ${FREED_MB} MB)"
