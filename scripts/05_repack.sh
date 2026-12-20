#!/usr/bin/env bash
# 05_repack.sh — Repack debloated/patched donor partitions with strong EROFS compression
# (or ext4) alongside untouched LineageOS 23.2 onclite base images, print a full size
# breakdown vs. the 3,584 MB (3.5 GB) system partition limit, and print SHA256SUMS.txt.
set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "Usage: $0 <work_dir> <out_dir> <ext4|erofs> [--split]" >&2
  exit 1
fi

WORK_DIR="$(realpath "$1")"
OUT_DIR="$(mkdir -p "$2" && realpath "$2")"
FS_TYPE="$3"
SPLIT_ARCHIVE=0
if [[ "${4:-}" == "--split" ]]; then
  SPLIT_ARCHIVE=1
fi

DONOR_TAG="${DONOR_TAG:-CPH2621}"
EROFS_ALGO="${EROFS_ALGO:-lz4hc,12}"
SYSTEM_LIMIT_MB="${SYSTEM_LIMIT_MB:-3584}"

DONOR_FS_DIR="${WORK_DIR}/donor_fs"
BASE_IMG_DIR="${WORK_DIR}/base_images"
STAGE_DIR="${WORK_DIR}/zip_stage"
BEFORE_TSV="${WORK_DIR}/partition_sizes_before.tsv"
AFTER_TSV="${WORK_DIR}/partition_sizes_after.tsv"
REPACK_TSV="${WORK_DIR}/partition_sizes_repacked.tsv"
SIZE_REPORT="${WORK_DIR}/size_report.txt"
BUILD_DATE="$(date -u +%Y%m%d)"
OUT_ZIP="${OUT_DIR}/OOS16_${DONOR_TAG}_onclite_${BUILD_DATE}.zip"

mkdir -p "${OUT_DIR}" "${STAGE_DIR}/images"
: > "${REPACK_TSV}"
: > "${SIZE_REPORT}"

log_size() {
  echo "$*" | tee -a "${SIZE_REPORT}"
}

lookup_tsv_mb() {
  local file="$1"
  local key="$2"
  if [[ -f "${file}" ]]; then
    awk -F'\t' -v k="${key}" '$1 == k {print $2; exit}' "${file}"
  fi
}

# Print top 20 largest remaining directories inside my_product and my_stock before repacking
for p in my_product my_stock; do
  if [[ -d "${DONOR_FS_DIR}/${p}" ]]; then
    log_size "=== Top 20 largest remaining directories in ${p} ==="
    du -m --max-depth=3 "${DONOR_FS_DIR}/${p}" 2>/dev/null \
      | sort -rn \
      | head -n 20 \
      | sed "s|${DONOR_FS_DIR}/||" \
      | tee -a "${SIZE_REPORT}"
    log_size ""
  fi
done

# Select strongest supported EROFS compressor cleanly
choose_erofs_algo() {
  local requested="$1"
  local help_out
  help_out="$(mkfs.erofs --help 2>&1 || true)"
  local tmp_dir tmp_img
  tmp_dir="$(mktemp -d)"
  tmp_img="$(mktemp -u).erofs"
  echo "test" > "${tmp_dir}/probe.txt"

  local candidates=("${requested}")
  if [[ "${requested}" == "lzma" ]]; then
    candidates=("lzma,9" "lzma" "lz4hc,12" "lz4hc,9")
  elif [[ "${requested}" == "lz4hc,12" ]]; then
    candidates=("lz4hc,12" "lz4hc,9")
  fi

  local chosen=""
  for algo in "${candidates[@]}"; do
    if mkfs.erofs -z "${algo}" "${tmp_img}" "${tmp_dir}" >/dev/null 2>&1; then
      chosen="${algo}"
      break
    fi
  done
  rm -rf "${tmp_dir}" "${tmp_img}"

  if [[ -z "${chosen}" ]]; then
    echo "ERROR: No working mkfs.erofs compressor found among: ${candidates[*]}" >&2
    echo "${help_out}" >&2
    exit 1
  fi
  printf '%s' "${chosen}"
}

ACTIVE_ER_ALGO=""
if [[ "${FS_TYPE}" == "erofs" ]]; then
  echo "=== erofs-utils info ==="
  mkfs.erofs -V 2>&1 | head -n 2 || true
  ACTIVE_ER_ALGO="$(choose_erofs_algo "${EROFS_ALGO}")"
  echo "Selected EROFS compression: -z ${ACTIVE_ER_ALGO}"
  if [[ "${ACTIVE_ER_ALGO}" == lzma* ]]; then
    echo "NOTE: microLZMA requires Linux kernel 5.16+ or explicit backport on onclite 4.19; verify kernel support before booting."
  fi
fi

repack_ext4() {
  local src_dir="$1"
  local out_img="$2"
  local label="$3"

  local used_mb
  used_mb="$(du -sm "${src_dir}" | awk '{print $1}')"
  local size_mb=$(( used_mb + used_mb / 7 + 64 ))
  (( size_mb < 64 )) && size_mb=64

  echo "[repack:ext4] ${label}: used=${used_mb} MB, image=${size_mb} MB"
  truncate -s "${size_mb}M" "${out_img}"
  mkfs.ext4 -q -F -L "${label}" -d "${src_dir}" "${out_img}"
  e2fsck -fy "${out_img}" >/dev/null || true
}

repack_erofs() {
  local src_dir="$1"
  local out_img="$2"
  local label="$3"

  echo "[repack:erofs] ${label} (-z ${ACTIVE_ER_ALGO})"
  mkfs.erofs -z "${ACTIVE_ER_ALGO}" -L "${label}" "${out_img}" "${src_dir}" >/dev/null
}

# Repack each donor partition and immediately delete its extracted tree to save runner disk
for part_dir in "${DONOR_FS_DIR}"/*; do
  [[ -d "${part_dir}" ]] || continue
  part="$(basename "${part_dir}")"
  out_img="${STAGE_DIR}/images/${part}.img"

  case "${FS_TYPE}" in
    ext4)
      repack_ext4 "${part_dir}" "${out_img}" "${part}"
      ;;
    erofs)
      repack_erofs "${part_dir}" "${out_img}" "${part}"
      ;;
    *)
      echo "ERROR: Unsupported repack filesystem '${FS_TYPE}' (use ext4 or erofs)." >&2
      exit 1
      ;;
  esac

  img_bytes="$(stat -c%s "${out_img}")"
  img_mb=$(( (img_bytes + 1048575) / 1048576 ))
  printf '%s\t%s\t%s\n' "${part}" "${img_mb}" "${img_bytes}" >> "${REPACK_TSV}"
  echo "[repack] ${part}.img = ${img_mb} MB (${img_bytes} bytes)"

  rm -rf "${part_dir}"
  df -h /
done

# Build clear size breakdown table vs. 3,584 MB (3.5 GB) limit
log_size "=== SIZE BREAKDOWN TABLE (${FS_TYPE}${ACTIVE_ER_ALGO:+ -z ${ACTIVE_ER_ALGO}}) ==="
log_size "$(printf '%-18s | %11s | %10s | %12s' 'Partition' 'Before (MB)' 'After (MB)' 'Repacked (MB)')"
log_size "-------------------|-------------|------------|--------------"

sum_before=0
sum_after=0
sum_repacked=0

while IFS=$'\t' read -r part rep_mb _bytes; do
  b_mb="$(lookup_tsv_mb "${BEFORE_TSV}" "${part}")"
  a_mb="$(lookup_tsv_mb "${AFTER_TSV}" "${part}")"
  b_mb="${b_mb:-0}"
  a_mb="${a_mb:-0}"
  sum_before=$(( sum_before + b_mb ))
  sum_after=$(( sum_after + a_mb ))
  sum_repacked=$(( sum_repacked + rep_mb ))
  log_size "$(printf '%-18s | %11d | %10d | %12d' "${part}" "${b_mb}" "${a_mb}" "${rep_mb}")"
done < "${REPACK_TSV}"

freed_mb=$(( sum_before - sum_after ))
delta_mb=$(( sum_repacked - SYSTEM_LIMIT_MB ))
log_size "-------------------|-------------|------------|--------------"
log_size "$(printf '%-18s | %11d | %10d | %12d' 'COMBINED DONOR' "${sum_before}" "${sum_after}" "${sum_repacked}")"
log_size ""
log_size "Total freed by debloating (uncompressed): ${freed_mb} MB ($(awk -v m="${freed_mb}" 'BEGIN {printf "%.2f", m/1024}') GB)"
log_size "Combined donor ${FS_TYPE} total: ${sum_repacked} MB ($(awk -v m="${sum_repacked}" 'BEGIN {printf "%.2f", m/1024}') GB)"
log_size "Target system partition limit: ${SYSTEM_LIMIT_MB} MB ($(awk -v m="${SYSTEM_LIMIT_MB}" 'BEGIN {printf "%.2f", m/1024}') GB)"
if (( delta_mb <= 0 )); then
  log_size "VERDICT: FITS inside ${SYSTEM_LIMIT_MB} MB with $((-delta_mb)) MB headroom."
else
  log_size "VERDICT: OVER LIMIT by ${delta_mb} MB ($(awk -v m="${delta_mb}" 'BEGIN {printf "%.2f", m/1024}') GB) — further debloat or repartition required."
fi

# Copy untouched LineageOS 23.2 onclite hardware/kernel images
if [[ -d "${BASE_IMG_DIR}" ]]; then
  for img in "${BASE_IMG_DIR}"/*.img; do
    [[ -e "${img}" ]] || continue
    echo "[base] Including $(basename "${img}")"
    mv "${img}" "${STAGE_DIR}/images/"
  done
fi

# Include reports and non-flashable bring-up metadata (no recovery flasher zip yet)
cp -f "${WORK_DIR}/debloat_report.txt" "${STAGE_DIR}/" 2>/dev/null || true
cp -f "${WORK_DIR}/patch_report.txt" "${STAGE_DIR}/" 2>/dev/null || true
cp -f "${SIZE_REPORT}" "${STAGE_DIR}/" 2>/dev/null || true

cat > "${STAGE_DIR}/PORT_INFO.txt" <<EOF
Archive: OxygenOS 16 (${DONOR_TAG}) -> Redmi Y3 (onclite) [Bring-up images ONLY — NOT a flashable recovery zip]
Base: LineageOS 23.2 (Android 16) onclite (vendor, odm, boot, dtbo, vbmeta, kernel 4.19)
Build Date (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)
Repack Filesystem: ${FS_TYPE}${ACTIVE_ER_ALGO:+ (-z ${ACTIVE_ER_ALGO})}
Combined Donor Size: ${sum_repacked} MB vs ${SYSTEM_LIMIT_MB} MB limit

NOTE: This archive stores raw partition images under images/ plus reports.
Do not flash directly as a recovery zip; review size_report.txt and partition layout first.
EOF

echo "=== Packaging output archive: ${OUT_ZIP} ==="
(
  cd "${STAGE_DIR}"
  7z a -tzip -mx=1 "${OUT_ZIP}" ./* >/dev/null
)
rm -rf "${STAGE_DIR}"
ls -lh "${OUT_ZIP}"

if (( SPLIT_ARCHIVE == 1 )); then
  echo "=== Splitting output into <1.8 GB chunks for GitHub Releases ==="
  (
    cd "${OUT_DIR}"
    base_name="$(basename "${OUT_ZIP}")"
    sha256sum "${base_name}" > SHA256SUMS.txt
    split -b 1800m -d -a 2 "${base_name}" "${base_name}.part"
    rm -f "${base_name}"
    sha256sum "${base_name}".part* >> SHA256SUMS.txt
  )
  ls -lh "${OUT_DIR}"
else
  (
    cd "${OUT_DIR}"
    sha256sum "$(basename "${OUT_ZIP}")" > SHA256SUMS.txt
  )
fi

echo "=== SHA256SUMS.txt ==="
cat "${OUT_DIR}/SHA256SUMS.txt"

echo "=== Repack complete ==="
df -h /
