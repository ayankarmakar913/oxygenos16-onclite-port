#!/usr/bin/env bash
# 05_repack.sh — Repack the merged A-only system/ tree into a single system.img (EROFS lz4hc,12
# or ext4), bundle untouched/boot-patched LineageOS 23.2 onclite hardware images (vendor, boot,
# dtbo, vbmeta — NO firmware/modem/bootloader), and produce a TWRP/OrangeFox-flashable zip.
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
SYS_ROOT="${DONOR_FS_DIR}/system"
BASE_IMG_DIR="${WORK_DIR}/base_images"
MERGED_FC="${WORK_DIR}/merged_file_contexts"
STAGE_DIR="${WORK_DIR}/zip_stage"
BEFORE_TSV="${WORK_DIR}/partition_sizes_before.tsv"
AFTER_TSV="${WORK_DIR}/partition_sizes_after.tsv"
SIZE_REPORT="${WORK_DIR}/size_report.txt"
BUILD_DATE="$(date -u +%Y%m%d)"
OUT_ZIP="${OUT_DIR}/OOS16_${DONOR_TAG}_onclite_${BUILD_DATE}.zip"

mkdir -p "${OUT_DIR}" "${STAGE_DIR}/images" "${STAGE_DIR}/META-INF/com/google/android"
: > "${SIZE_REPORT}"

log_size() {
  echo "$*" | tee -a "${SIZE_REPORT}"
}

if [[ ! -d "${SYS_ROOT}" ]]; then
  echo "ERROR: Merged system tree not found: ${SYS_ROOT}" >&2
  exit 1
fi

# Verify no unmerged donor partitions remain (single A-only system.img expected)
REMAINING_EXTRA="$(find "${DONOR_FS_DIR}" -mindepth 1 -maxdepth 1 -type d ! -name 'system' -printf '%f ' || true)"
if [[ -n "${REMAINING_EXTRA}" ]]; then
  echo "ERROR: Unmerged donor partitions still present in donor_fs/: ${REMAINING_EXTRA}" >&2
  exit 1
fi

# Select strongest supported EROFS compressor cleanly
choose_erofs_algo() {
  local requested="$1"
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
    exit 1
  fi
  printf '%s' "${chosen}"
}

ACTIVE_ER_ALGO=""
SYS_IMG="${STAGE_DIR}/images/system.img"

if [[ "${FS_TYPE}" == "erofs" ]]; then
  echo "=== erofs-utils info ==="
  mkfs.erofs -V 2>&1 | head -n 2 || true
  ACTIVE_ER_ALGO="$(choose_erofs_algo "${EROFS_ALGO}")"
  echo "Selected EROFS compression: -z ${ACTIVE_ER_ALGO}"

  ER_ARGS=(-z "${ACTIVE_ER_ALGO}" -L "system")
  # Force root ownership inside image (avoid runner uid/gid 1001:1001)
  ER_HELP="$(mkfs.erofs --help 2>&1 || true)"
  if grep -q -- '--all-root' <<<"${ER_HELP}"; then
    ER_ARGS+=(--all-root)
  fi
  # Apply merged SELinux file_contexts so /system, /system_ext, /product, /my_* keep valid labels
  if [[ -s "${MERGED_FC}" ]] && grep -q -- '--file-contexts' <<<"${ER_HELP}"; then
    echo "Applying SELinux file_contexts: ${MERGED_FC}"
    ER_ARGS+=(--file-contexts="${MERGED_FC}")
  else
    echo "WARNING: --file-contexts not applied (missing file or flag)."
  fi

  echo "[repack:erofs] Building merged system.img (${ER_ARGS[*]})..."
  mkfs.erofs "${ER_ARGS[@]}" "${SYS_IMG}" "${SYS_ROOT}" >/dev/null
elif [[ "${FS_TYPE}" == "ext4" ]]; then
  used_mb="$(du -sm "${SYS_ROOT}" | awk '{print $1}')"
  size_mb=$(( used_mb + used_mb / 7 + 64 ))
  echo "[repack:ext4] Building merged system.img: used=${used_mb} MB, image=${size_mb} MB"
  truncate -s "${size_mb}M" "${SYS_IMG}"
  mkfs.ext4 -q -F -L "system" -d "${SYS_ROOT}" "${SYS_IMG}"
  e2fsck -fy "${SYS_IMG}" >/dev/null || true
else
  echo "ERROR: Unsupported repack filesystem '${FS_TYPE}' (use ext4 or erofs)." >&2
  exit 1
fi

# Delete merged donor tree right after creating system.img to minimize runner disk usage
rm -rf "${SYS_ROOT}"
df -h /

SYS_BYTES="$(stat -c%s "${SYS_IMG}")"
SYS_MB=$(( (SYS_BYTES + 1048575) / 1048576 ))

# Build size breakdown summary
SUM_BEFORE="$(awk -F'\t' '{s+=$2} END {print s+0}' "${BEFORE_TSV}" 2>/dev/null || echo 0)"
SUM_AFTER="$(awk -F'\t' '{s+=$2} END {print s+0}' "${AFTER_TSV}" 2>/dev/null || echo 0)"
FREED_MB=$(( SUM_BEFORE - SUM_AFTER ))
DELTA_MB=$(( SYS_MB - SYSTEM_LIMIT_MB ))

log_size "=== MERGED SINGLE A-ONLY SYSTEM.IMG SIZE REPORT ==="
log_size "Filesystem: ${FS_TYPE}${ACTIVE_ER_ALGO:+ (-z ${ACTIVE_ER_ALGO})}"
log_size "Donor uncompressed BEFORE debloat: ${SUM_BEFORE} MB ($(awk -v m="${SUM_BEFORE}" 'BEGIN {printf "%.2f", m/1024}') GB)"
log_size "Donor uncompressed AFTER debloat:  ${SUM_AFTER} MB ($(awk -v m="${SUM_AFTER}" 'BEGIN {printf "%.2f", m/1024}') GB)"
log_size "Total freed by debloating:           ${FREED_MB} MB ($(awk -v m="${FREED_MB}" 'BEGIN {printf "%.2f", m/1024}') GB)"
log_size "Merged system.img size:              ${SYS_MB} MB (${SYS_BYTES} bytes / $(awk -v m="${SYS_MB}" 'BEGIN {printf "%.2f", m/1024}') GB)"
log_size "Target system partition limit:       ${SYSTEM_LIMIT_MB} MB ($(awk -v m="${SYSTEM_LIMIT_MB}" 'BEGIN {printf "%.2f", m/1024}') GB)"

if (( DELTA_MB <= 0 )); then
  log_size "VERDICT: FITS inside ${SYSTEM_LIMIT_MB} MB with $((-DELTA_MB)) MB headroom."
else
  log_size "VERDICT: OVER LIMIT by ${DELTA_MB} MB! Aborting flashable zip build."
  exit 1
fi

# Patch vendor/etc/fstab.qcom /system line to erofs (ro, wait,first_stage_mount, no avb) when FS_TYPE=erofs
if [[ "${FS_TYPE}" == "erofs" && -f "${BASE_IMG_DIR}/vendor.img" ]]; then
  echo "=== Patching vendor/etc/fstab.qcom for EROFS /system (preserving inode & SELinux xattr) ==="
  ven_mnt="$(mktemp -d)"
  if sudo mount -o loop,rw "${BASE_IMG_DIR}/vendor.img" "${ven_mnt}"; then
    ven_fstab="${ven_mnt}/etc/fstab.qcom"
    if [[ -f "${ven_fstab}" ]]; then
      echo "--- vendor/etc/fstab.qcom /system BEFORE ---"
      sudo grep -E '[[:space:]]/system[[:space:]]' "${ven_fstab}" || true
      sudo python3 - "${ven_fstab}" <<'PY'
import sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    content = f.read()

out = []
changed = False
for line in content.splitlines(keepends=True):
    stripped = line.strip()
    if stripped and not stripped.startswith("#"):
        parts = stripped.split()
        if len(parts) >= 5 and parts[1] == "/system":
            src, mnt, _fstype, _opts, flags = parts[0], parts[1], parts[2], parts[3], parts[4]
            extra = " ".join(parts[5:])
            flag_list = [x for x in flags.split(",") if x and x != "avb" and not x.startswith("avb=")]
            for req in ("wait", "first_stage_mount"):
                if req not in flag_list:
                    flag_list.append(req)
            nl = "\r\n" if line.endswith("\r\n") else ("\n" if line.endswith("\n") else "")
            new_line = f"{src:<34} {mnt:<27} {'erofs':<8} {'ro':<88} {','.join(flag_list)}"
            if extra:
                new_line += " " + extra
            new_line += nl
            if new_line != line:
                changed = True
            out.append(new_line)
            continue
    out.append(line)

if changed:
    # Overwrite in place so inode, mode, uid/gid, and security.selinux xattr are preserved
    with open(path, "r+", encoding="utf-8") as f:
        f.seek(0)
        f.write("".join(out))
        f.truncate()
print("vendor_fstab_patch:", "CHANGED" if changed else "UNCHANGED")
PY
      echo "--- vendor/etc/fstab.qcom /system AFTER ---"
      v_after="$(sudo grep -E '[[:space:]]/system[[:space:]]' "${ven_fstab}" | head -n 1 || true)"
      echo "${v_after}"
      if ! printf '%s' "${v_after}" | grep -qE '[[:space:]]erofs[[:space:]]+ro[[:space:]]'; then
        sudo umount "${ven_mnt}"
        rmdir "${ven_mnt}"
        echo "ERROR: vendor/etc/fstab.qcom /system line failed erofs ro verification!" >&2
        exit 1
      fi
      if printf '%s' "${v_after}" | grep -qE '(^|,)avb(,|$|=)'; then
        sudo umount "${ven_mnt}"
        rmdir "${ven_mnt}"
        echo "ERROR: vendor/etc/fstab.qcom /system line still contains avb!" >&2
        exit 1
      fi
    else
      echo "WARNING: vendor/etc/fstab.qcom not found in vendor.img!" >&2
    fi
    sync
    sudo umount "${ven_mnt}"
    rmdir "${ven_mnt}"
    e2fsck -fy "${BASE_IMG_DIR}/vendor.img" >/dev/null || true
  else
    rmdir "${ven_mnt}" 2>/dev/null || true
    echo "ERROR: Could not loop-mount vendor.img rw to patch etc/fstab.qcom!" >&2
    exit 1
  fi
fi

# Bundle ONLY allowed base LineageOS 23.2 onclite images (NO firmware/modem/bootloader)
ALLOWED_BASE=(vendor.img boot.img dtbo.img vbmeta.img)
for img_name in "${ALLOWED_BASE[@]}"; do
  src="${BASE_IMG_DIR}/${img_name}"
  if [[ -f "${src}" ]]; then
    echo "[base] Including ${img_name} ($(stat -c%s "${src}") bytes)"
    mv "${src}" "${STAGE_DIR}/images/${img_name}"
  else
    echo "WARNING: Expected base image missing: ${img_name}" >&2
  fi
done

# Record exact uncompressed byte sizes so update-binary validates partition capacity BEFORE flashing
: > "${STAGE_DIR}/IMAGE_SIZES.txt"
for img in "${STAGE_DIR}/images"/*.img; do
  [[ -e "${img}" ]] || continue
  printf '%s %s\n' "$(basename "${img}")" "$(stat -c%s "${img}")" >> "${STAGE_DIR}/IMAGE_SIZES.txt"
done

echo "=== IMAGE_SIZES.txt ==="
cat "${STAGE_DIR}/IMAGE_SIZES.txt"

# Copy reports & metadata
for rpt in debloat_report.txt patch_report.txt merge_report.txt boot_patch_report.txt base_inspect_report.txt size_report.txt; do
  [[ -f "${WORK_DIR}/${rpt}" ]] && cp -f "${WORK_DIR}/${rpt}" "${STAGE_DIR}/"
done

cat > "${STAGE_DIR}/PORT_INFO.txt" <<EOF
ROM: OxygenOS 16 (${DONOR_TAG}) -> Redmi Y3 (onclite) [A-only merged EROFS system.img]
Base: LineageOS 23.2 (Android 16) onclite (vendor, boot [permissive], dtbo, vbmeta)
Build Date (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)
System Filesystem: ${FS_TYPE}${ACTIVE_ER_ALGO:+ (-z ${ACTIVE_ER_ALGO})}
Merged system.img: ${SYS_MB} MB (${SYS_BYTES} bytes) vs ${SYSTEM_LIMIT_MB} MB limit
Included partitions: system, vendor, boot, dtbo, vbmeta (NO firmware/modem/bootloader)
EOF

# Write real TWRP/OrangeFox-flashable update-binary targeting A-only onclite block paths
cat > "${STAGE_DIR}/META-INF/com/google/android/update-binary" <<'EOF'
#!/sbin/sh
# TWRP / OrangeFox flasher for OxygenOS 16 (CPH2621) A-only port on Redmi Y3 (onclite / onc)
OUTFD="$2"
ZIPFILE="$3"

ui_print() {
  echo "ui_print $1" > "/proc/self/fd/${OUTFD}"
  echo "ui_print" > "/proc/self/fd/${OUTFD}"
}

abort() {
  ui_print "ERROR: $1"
  exit 1
}

ui_print "========================================"
ui_print " OxygenOS 16 (CPH2621) for Redmi Y3"
ui_print " A-only merged EROFS bring-up build"
ui_print "========================================"

# 1. Verify target device codename (onclite or onc)
DEV="$(getprop ro.product.device 2>/dev/null || true)"
[ -z "${DEV}" ] && DEV="$(getprop ro.build.product 2>/dev/null || true)"
[ -z "${DEV}" ] && DEV="$(getprop ro.product.vendor.device 2>/dev/null || true)"
ui_print "Detected device: ${DEV:-unknown}"
case "${DEV}" in
  onclite|onc)
    ;;
  *)
    abort "Unsupported device '${DEV}'. Expected 'onclite' or 'onc'."
    ;;
esac

# 2. Locate by-name block directory
BY_NAME="/dev/block/bootdevice/by-name"
if [ ! -d "${BY_NAME}" ]; then
  BY_NAME="/dev/block/platform/soc/7824900.sdhci/by-name"
fi
[ -d "${BY_NAME}" ] || abort "Could not find by-name block directory!"
ui_print "Using block path: ${BY_NAME}"

# 3. Ensure target partitions are unmounted before raw writes
for mp in /system_root /system /vendor /system_ext /product /my_product /my_stock; do
  umount "${mp}" >/dev/null 2>&1 || true
done

# 4. Read exact image sizes from IMAGE_SIZES.txt and check partition capacity BEFORE writing
SIZES_FILE="/tmp/oos16_image_sizes.txt"
unzip -p "${ZIPFILE}" "IMAGE_SIZES.txt" > "${SIZES_FILE}" 2>/dev/null || abort "Missing IMAGE_SIZES.txt in zip."

check_part_size() {
  part="$1"
  img="${part}.img"
  dev="${BY_NAME}/${part}"
  [ -e "${dev}" ] || abort "Missing block device: ${dev}"
  img_sz="$(awk -v i="${img}" '$1 == i {print $2; exit}' "${SIZES_FILE}")"
  [ -n "${img_sz}" ] || return 1
  part_sz="$(blockdev --getsize64 "${dev}" 2>/dev/null || echo 0)"
  ui_print "Check ${part}: image=${img_sz} B / partition=${part_sz} B"
  if [ "${part_sz}" -gt 0 ] && [ "${img_sz}" -gt "${part_sz}" ]; then
    abort "${img} (${img_sz} B) exceeds ${part} partition (${part_sz} B)!"
  fi
  return 0
}

# Validate all images present in zip before touching flash
for p in vbmeta dtbo vendor system boot; do
  if grep -q "^${p}.img " "${SIZES_FILE}"; then
    check_part_size "${p}" || abort "Size check failed for ${p}"
  fi
done

# 5. Stream each image directly to block device (safe for 3-4 GB RAM; no /tmp 2.7 GB copy!)
# Flash boot LAST so an interrupted write leaves the previous boot image intact.
flash_part() {
  part="$1"
  img="${part}.img"
  dev="${BY_NAME}/${part}"
  grep -q "^${img} " "${SIZES_FILE}" || return 0
  ui_print "Flashing ${img} -> ${dev} ..."
  unzip -p "${ZIPFILE}" "images/${img}" | dd of="${dev}" bs=4194304 || abort "Failed flashing ${img}!"
  sync
  ui_print "Finished ${part}."
}

flash_part vbmeta
flash_part dtbo
flash_part vendor
flash_part system
flash_part boot

rm -f "${SIZES_FILE}"
ui_print "========================================"
ui_print " Flash complete!"
ui_print " First boot tip: format/wipe Data if"
ui_print " switching from another ROM."
ui_print "========================================"
exit 0
EOF
chmod 0755 "${STAGE_DIR}/META-INF/com/google/android/update-binary"

cat > "${STAGE_DIR}/META-INF/com/google/android/updater-script" <<'EOF'
# Dummy updater-script (all flashing logic lives in update-binary)
EOF

echo "=== Packaging TWRP/OrangeFox-flashable zip (STORE -0 for fast reliable streaming): ${OUT_ZIP} ==="
(
  cd "${STAGE_DIR}"
  if command -v zip >/dev/null 2>&1; then
    zip -0 -r -q "${OUT_ZIP}" .
  else
    7z a -tzip -mx=0 "${OUT_ZIP}" ./* >/dev/null
  fi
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
