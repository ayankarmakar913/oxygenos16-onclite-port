#!/usr/bin/env bash
# 05_repack.sh — Repack modified donor partitions + untouched LineageOS 23.2 onclite base images
# into a flashable/fastboot zip, with optional <1.8 GB splitting for GitHub Releases.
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

DONOR_FS_DIR="${WORK_DIR}/donor_fs"
BASE_IMG_DIR="${WORK_DIR}/base_images"
STAGE_DIR="${WORK_DIR}/zip_stage"
BUILD_DATE="$(date -u +%Y%m%d)"
OUT_ZIP="${OUT_DIR}/OOS16_CPH2619_onclite_${BUILD_DATE}.zip"

mkdir -p "${OUT_DIR}" "${STAGE_DIR}/images" "${STAGE_DIR}/META-INF/com/google/android"

repack_ext4() {
  local src_dir="$1"
  local out_img="$2"
  local label="$3"

  local used_mb
  used_mb="$(du -sm "${src_dir}" | awk '{print $1}')"
  # Add generous headroom (~15% + 64 MB) so ext4 metadata and journal fit reliably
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

  echo "[repack:erofs] ${label}"
  mkfs.erofs -zlz4hc,9 -L "${label}" "${out_img}" "${src_dir}"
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

  rm -rf "${part_dir}"
  df -h /
done

# Copy untouched LineageOS 23.2 onclite hardware/kernel images
if [[ -d "${BASE_IMG_DIR}" ]]; then
  for img in "${BASE_IMG_DIR}"/*.img; do
    [[ -e "${img}" ]] || continue
    echo "[base] Including $(basename "${img}")"
    mv "${img}" "${STAGE_DIR}/images/"
  done
fi

# Include reports and flash metadata
cp -f "${WORK_DIR}/debloat_report.txt" "${STAGE_DIR}/" 2>/dev/null || true
cp -f "${WORK_DIR}/patch_report.txt" "${STAGE_DIR}/" 2>/dev/null || true

cat > "${STAGE_DIR}/PORT_INFO.txt" <<EOF
Port: OxygenOS 16 (CPH2619_16.0.5.1301(EX01)) -> Redmi Y3 (onclite)
Base: LineageOS 23.2 (Android 16) onclite (vendor, odm, boot, dtbo, kernel 4.19)
Build Date (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)
Repack Filesystem: ${FS_TYPE}

NOTE: This archive contains raw partition images under images/ plus an installer stub.
Review partition sizes and flash carefully on onclite (legacy partition layout).
Always keep a working LineageOS 23.2 recovery/fastboot backup before flashing.
EOF

cat > "${STAGE_DIR}/META-INF/com/google/android/update-binary" <<'EOF'
#!/sbin/sh
OUTFD="$2"
ui_print() { echo "ui_print $1" > "/proc/self/fd/${OUTFD}"; echo "ui_print" > "/proc/self/fd/${OUTFD}"; }
ui_print "OxygenOS 16 (CPH2619) port archive for Redmi Y3 (onclite)"
ui_print "ERROR: Automated recovery flashing is intentionally stubbed during bring-up."
ui_print "Extract images/ and flash/resize partitions manually after verifying layout."
exit 1
EOF
chmod 0755 "${STAGE_DIR}/META-INF/com/google/android/update-binary"

cat > "${STAGE_DIR}/META-INF/com/google/android/updater-script" <<'EOF'
# Dummy updater-script (logic resides in update-binary stub during initial bring-up)
EOF

echo "=== Packaging final zip: ${OUT_ZIP} ==="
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

echo "=== Repack complete ==="
df -h /
