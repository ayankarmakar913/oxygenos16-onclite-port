#!/usr/bin/env bash
# 03_debloat.sh — Strip AOD, optical UDFPS, heavy AI daemons, telemetry, and non-essential
# preloads listed in configs/debloat_lists/safe_strip.txt from donor partitions.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <work_dir> <debloat_list_file>" >&2
  exit 1
fi

WORK_DIR="$1"
LIST_FILE="$2"
DONOR_FS_DIR="${WORK_DIR}/donor_fs"
REPORT_FILE="${WORK_DIR}/debloat_report.txt"

if [[ ! -d "${DONOR_FS_DIR}" ]]; then
  echo "ERROR: Donor filesystem directory not found: ${DONOR_FS_DIR}" >&2
  exit 1
fi
if [[ ! -f "${LIST_FILE}" ]]; then
  echo "ERROR: Debloat list file not found: ${LIST_FILE}" >&2
  exit 1
fi

echo "=== Donor size BEFORE debloat ==="
du -sh "${DONOR_FS_DIR}" | tee "${REPORT_FILE}"

removed_count=0

remove_path() {
  local target="$1"
  if [[ -e "${target}" || -L "${target}" ]]; then
    echo "  [STRIP] ${target#"${DONOR_FS_DIR}/"}" | tee -a "${REPORT_FILE}"
    rm -rf "${target}"
    removed_count=$(( removed_count + 1 ))
  fi
}

echo "Processing debloat list: ${LIST_FILE}"
while IFS= read -r raw_line || [[ -n "${raw_line}" ]]; do
  # Strip inline comments and trim whitespace
  line="${raw_line%%#*}"
  line="$(printf '%s' "${line}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  [[ -z "${line}" ]] && continue

  # Safety guards against dangerous paths
  if [[ "${line}" == *".."* || "${line}" == "/" || "${line}" == "*" ]]; then
    echo "WARNING: Refusing unsafe debloat pattern: '${line}'" >&2
    continue
  fi

  # Format A: partition:relative/path (e.g. my_product:app/SomeApp)
  if [[ "${line}" == *:* ]]; then
    part="${line%%:*}"
    rel="${line#*:}"
    rel="${rel#/}"
    if [[ -z "${part}" || -z "${rel}" ]]; then
      echo "WARNING: Skipping malformed entry: '${line}'" >&2
      continue
    fi
    target_glob="${DONOR_FS_DIR}/${part}/${rel}"
    shopt -s nullglob
    matches=( ${target_glob} )
    shopt -u nullglob
    for m in "${matches[@]}"; do
      remove_path "${m}"
    done
    continue
  fi

  # Format B: bare directory/apk name matched safely inside app/, priv-app/, overlay/
  while IFS= read -r found; do
    [[ -n "${found}" ]] || continue
    remove_path "${found}"
  done < <(
    find "${DONOR_FS_DIR}" \
      \( -path '*/app/*' -o -path '*/priv-app/*' -o -path '*/del-app/*' -o -path '*/overlay/*' \) \
      -iname "${line}" 2>/dev/null || true
  )
done < "${LIST_FILE}"

# Targeted safety inventory for AOD and optical UDFPS artifacts (never deletes SystemUI/framework)
echo "=== Scanning remaining AOD / optical UDFPS candidates (for manual verification) ===" | tee -a "${REPORT_FILE}"
find "${DONOR_FS_DIR}" -maxdepth 5 \
  \( -iname '*aod*' -o -iname '*udfps*' -o -iname '*onscreenfingerprint*' -o -iname '*fod*' \) \
  ! -iname '*SystemUI*' ! -iname '*framework*' \
  2>/dev/null | sed "s|^${DONOR_FS_DIR}/|  [CANDIDATE] |" | tee -a "${REPORT_FILE}" || true

echo "Removed ${removed_count} item(s)."
echo "=== Donor size AFTER debloat ==="
du -sh "${DONOR_FS_DIR}" | tee -a "${REPORT_FILE}"
