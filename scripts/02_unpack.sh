#!/usr/bin/env bash
# 02_unpack.sh — Unpack donor (CPH2619 OxygenOS 16) and base (LineageOS 23.2 onclite) ROMs
# with immediate deletion of .zip, payload.bin, super.img, and raw source images to stay
# inside GitHub Actions disk limits.
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 <donor.zip> <base.zip> <work_dir>" >&2
  exit 1
fi

DONOR_ZIP="$1"
BASE_ZIP="$2"
WORK_DIR="$3"

DONOR_IMG_DIR="${WORK_DIR}/donor_images"
DONOR_FS_DIR="${WORK_DIR}/donor_fs"
BASE_IMG_DIR="${WORK_DIR}/base_images"
TMP_EXTRACT="${WORK_DIR}/tmp_extract"

mkdir -p "${DONOR_IMG_DIR}" "${DONOR_FS_DIR}" "${BASE_IMG_DIR}" "${TMP_EXTRACT}"

# Only dump partitions we actually need from the donor (~7.0 GB zip -> keep peak disk low)
DONOR_PARTS=(
  system
  system_ext
  product
  my_product
  my_heytap
  my_stock
  my_region
  my_carrier
  my_company
  my_bigball
  my_manifest
  my_engineering
)

# Only keep hardware/kernel partitions from the onclite LineageOS 23.2 base
# (system is briefly inspected for layout verification and immediately deleted)
BASE_PARTS=(
  vendor
  odm
  boot
  dtbo
  vbmeta
  system
)

detect_fs_type() {
  local img="$1"
  python3 - "$img" <<'PY'
import struct, sys
path = sys.argv[1]
with open(path, "rb") as f:
    f.seek(0)
    hdr = f.read(4)
    if hdr == b"\x3a\xff\x26\xed":
        print("sparse")
        sys.exit(0)
    f.seek(1024)
    erofs_magic = f.read(4)
    if erofs_magic == struct.pack("<I", 0xE0F5E1E2):
        print("erofs")
        sys.exit(0)
    f.seek(1080)
    ext4_magic = f.read(2)
    if ext4_magic == struct.pack("<H", 0xEF53):
        print("ext4")
        sys.exit(0)
print("unknown")
PY
}

convert_sdat_to_img() {
  local transfer_list="$1"
  local new_dat="$2"
  local out_img="$3"
  python3 - "$transfer_list" "$new_dat" "$out_img" <<'PY'
import sys

tl_path, dat_path, out_path = sys.argv[1], sys.argv[2], sys.argv[3]
BLOCK_SIZE = 4096

def parse_range(raw):
    nums = [int(x) for x in raw.split(",")]
    count = nums[0]
    if count != len(nums) - 1:
        raise ValueError(f"Range count mismatch: {raw}")
    return [(nums[i], nums[i + 1]) for i in range(1, count, 2)]

cmds = []
max_block = 0
with open(tl_path, "r", encoding="utf-8") as tl:
    version = int(tl.readline().strip())
    total_blocks = int(tl.readline().strip())
    if version >= 2:
        tl.readline()  # stash entries
        tl.readline()  # max simultaneous stash blocks
    for line in tl:
        parts = line.strip().split(" ")
        if not parts:
            continue
        cmd = parts[0]
        if cmd in ("erase", "new", "zero"):
            ranges = parse_range(parts[1])
            cmds.append((cmd, ranges))
            for _, end in ranges:
                if end > max_block:
                    max_block = end

max_block = max(max_block, total_blocks)
with open(out_path, "wb") as out, open(dat_path, "rb") as dat:
    out.truncate(max_block * BLOCK_SIZE)
    for cmd, ranges in cmds:
        if cmd != "new":
            continue
        for begin, end in ranges:
            out.seek(begin * BLOCK_SIZE)
            remaining = (end - begin) * BLOCK_SIZE
            while remaining > 0:
                chunk = dat.read(min(remaining, 4 * 1024 * 1024))
                if not chunk:
                    raise EOFError("Unexpected EOF in new.dat")
                out.write(chunk)
                remaining -= len(chunk)
print(f"Converted {dat_path} -> {out_path} ({max_block} blocks)")
PY
}

extract_zip_to_images() {
  local zip_file="$1"
  local out_dir="$2"
  local label="$3"
  shift 3
  local wanted_parts=("$@")

  echo "=== Extracting ${label}: ${zip_file} ==="
  local listing
  listing="$(7z l -ba "${zip_file}")"

  rm -rf "${TMP_EXTRACT:?}"/*

  # Case 1: A/B OTA payload.bin
  if grep -qE '[[:space:]]payload\.bin$' <<<"${listing}"; then
    echo "[${label}] Detected payload.bin OTA"
    7z e -y "${zip_file}" payload.bin -o"${TMP_EXTRACT}" >/dev/null
    echo "[${label}] Deleting source archive immediately to reclaim disk space..."
    rm -f "${zip_file}"
    df -h /

    local part_csv
    part_csv="$(IFS=,; echo "${wanted_parts[*]}")"
    echo "[${label}] Running payload-dumper-go for: ${part_csv}"
    payload-dumper-go -o "${out_dir}" -p "${part_csv}" "${TMP_EXTRACT}/payload.bin" || \
      payload-dumper-go -o "${out_dir}" "${TMP_EXTRACT}/payload.bin"

    echo "[${label}] Deleting payload.bin immediately..."
    rm -f "${TMP_EXTRACT}/payload.bin"
    df -h /

    # Prune unwanted partitions if fallback full dump ran
    for img in "${out_dir}"/*.img; do
      [[ -e "${img}" ]] || continue
      local base keep=0
      base="$(basename "${img}" .img)"
      for w in "${wanted_parts[@]}"; do
        if [[ "${base}" == "${w}" ]]; then
          keep=1
          break
        fi
      done
      if (( keep == 0 )); then
        echo "[${label}] Removing unneeded partition image: ${base}.img"
        rm -f "${img}"
      fi
    done
    return 0
  fi

  # Case 2: super.img (raw or sparse)
  if grep -qE 'super\.img(\.zst|\.xz)?$' <<<"${listing}"; then
    echo "[${label}] Detected super.img package"
    7z e -y "${zip_file}" '*super.img*' -o"${TMP_EXTRACT}" >/dev/null
    rm -f "${zip_file}"
    df -h /

    local super_file
    super_file="$(find "${TMP_EXTRACT}" -maxdepth 1 -type f -name 'super.img*' | head -n 1)"
    if [[ "${super_file}" == *.zst ]]; then
      unzstd -d --rm "${super_file}"
      super_file="${super_file%.zst}"
    elif [[ "${super_file}" == *.xz ]]; then
      unxz "${super_file}"
      super_file="${super_file%.xz}"
    fi

    if [[ "$(detect_fs_type "${super_file}")" == "sparse" ]]; then
      echo "[${label}] Converting sparse super.img -> super.raw.img"
      simg2img "${super_file}" "${TMP_EXTRACT}/super.raw.img"
      rm -f "${super_file}"
      super_file="${TMP_EXTRACT}/super.raw.img"
    fi

    echo "[${label}] Unpacking super.img with lpunpack..."
    lpunpack "${super_file}" "${out_dir}"
    rm -f "${super_file}"
    df -h /

    # Keep only wanted partitions (handle _a suffix if present)
    for img in "${out_dir}"/*.img; do
      [[ -e "${img}" ]] || continue
      local name base keep=0
      name="$(basename "${img}" .img)"
      base="${name%_a}"
      for w in "${wanted_parts[@]}"; do
        if [[ "${name}" == "${w}" || "${base}" == "${w}" ]]; then
          keep=1
          if [[ "${name}" != "${base}" ]]; then
            mv "${img}" "${out_dir}/${base}.img"
          fi
          break
        fi
      done
      if (( keep == 0 )); then
        rm -f "${img}"
      fi
    done
    return 0
  fi

  # Case 3: Standard LineageOS / legacy recovery zip (*.new.dat.br, *.new.dat, *.img)
  echo "[${label}] Detected recovery-style zip"
  7z x -y "${zip_file}" -o"${TMP_EXTRACT}" >/dev/null
  echo "[${label}] Deleting source archive immediately..."
  rm -f "${zip_file}"
  df -h /

  for part in "${wanted_parts[@]}"; do
    if [[ -f "${TMP_EXTRACT}/${part}.img" ]]; then
      mv "${TMP_EXTRACT}/${part}.img" "${out_dir}/${part}.img"
    elif [[ -f "${TMP_EXTRACT}/images/${part}.img" ]]; then
      mv "${TMP_EXTRACT}/images/${part}.img" "${out_dir}/${part}.img"
    elif [[ -f "${TMP_EXTRACT}/${part}.new.dat.br" && -f "${TMP_EXTRACT}/${part}.transfer.list" ]]; then
      echo "[${label}] Decompressing ${part}.new.dat.br..."
      brotli -d -o "${TMP_EXTRACT}/${part}.new.dat" "${TMP_EXTRACT}/${part}.new.dat.br"
      rm -f "${TMP_EXTRACT}/${part}.new.dat.br"
      convert_sdat_to_img "${TMP_EXTRACT}/${part}.transfer.list" "${TMP_EXTRACT}/${part}.new.dat" "${out_dir}/${part}.img"
      rm -f "${TMP_EXTRACT}/${part}.new.dat" "${TMP_EXTRACT}/${part}.transfer.list"
    elif [[ -f "${TMP_EXTRACT}/${part}.new.dat" && -f "${TMP_EXTRACT}/${part}.transfer.list" ]]; then
      convert_sdat_to_img "${TMP_EXTRACT}/${part}.transfer.list" "${TMP_EXTRACT}/${part}.new.dat" "${out_dir}/${part}.img"
      rm -f "${TMP_EXTRACT}/${part}.new.dat" "${TMP_EXTRACT}/${part}.transfer.list"
    fi
  done

  rm -rf "${TMP_EXTRACT:?}"/*
  df -h /
}

extract_fs_image() {
  local img="$1"
  local part
  part="$(basename "${img}" .img)"
  local dest="${DONOR_FS_DIR}/${part}"

  rm -rf "${dest}"
  mkdir -p "${dest}"

  local fstype
  fstype="$(detect_fs_type "${img}")"
  if [[ "${fstype}" == "sparse" ]]; then
    echo "[fs] Converting sparse ${part}.img to raw..."
    local raw="${img}.raw"
    simg2img "${img}" "${raw}"
    mv "${raw}" "${img}"
    fstype="$(detect_fs_type "${img}")"
  fi

  echo "[fs] Extracting ${part}.img (detected: ${fstype}) -> ${dest}"
  case "${fstype}" in
    erofs)
      fsck.erofs --extract="${dest}" --force "${img}"
      ;;
    ext4)
      local mnt_dir
      mnt_dir="$(mktemp -d)"
      if sudo mount -o loop,ro "${img}" "${mnt_dir}" 2>/dev/null; then
        sudo cp -a "${mnt_dir}/." "${dest}/"
        sudo chown -R "$(id -u):$(id -g)" "${dest}"
        sudo umount "${mnt_dir}"
        rmdir "${mnt_dir}"
      else
        rmdir "${mnt_dir}"
        echo "[fs] Loop mount unavailable, falling back to debugfs rdump for ${part}.img..."
        debugfs -R "rdump / ${dest}" "${img}" >/dev/null
      fi
      ;;
    *)
      echo "WARNING: Unrecognized filesystem '${fstype}' for ${part}.img — skipping fs extraction." >&2
      rmdir "${dest}" 2>/dev/null || true
      return 0
      ;;
  esac

  echo "[fs] Deleting raw image ${part}.img immediately after extraction..."
  rm -f "${img}"
}

# 1. Extract donor zip -> partition images -> immediately extract filesystems & delete raw images
extract_zip_to_images "${DONOR_ZIP}" "${DONOR_IMG_DIR}" "donor" "${DONOR_PARTS[@]}"
echo "=== Donor partition images extracted ==="
ls -lh "${DONOR_IMG_DIR}"

for img in "${DONOR_IMG_DIR}"/*.img; do
  [[ -e "${img}" ]] || continue
  extract_fs_image "${img}"
done
rm -rf "${DONOR_IMG_DIR}"
df -h /

# 2. Extract base zip -> keep raw hardware/kernel images intact (vendor, odm, boot, dtbo, vbmeta)
extract_zip_to_images "${BASE_ZIP}" "${BASE_IMG_DIR}" "base" "${BASE_PARTS[@]}"
echo "=== Base partition images extracted ==="
ls -lh "${BASE_IMG_DIR}"

# 2b. Inspect base LineageOS 23.2 system layout & vendor fstab, then immediately delete base system.img
BASE_INSPECT="${WORK_DIR}/base_inspect_report.txt"
: > "${BASE_INSPECT}"
log_base() { echo "$*" | tee -a "${BASE_INSPECT}"; }

if [[ -f "${BASE_IMG_DIR}/system.img" ]]; then
  base_sys_fs="$(detect_fs_type "${BASE_IMG_DIR}/system.img")"
  log_base "=== Base LineageOS 23.2 system.img layout (fs=${base_sys_fs}) ==="
  if [[ "${base_sys_fs}" == "ext4" ]]; then
    debugfs -R "ls -l /" "${BASE_IMG_DIR}/system.img" 2>/dev/null | head -n 45 | tee -a "${BASE_INSPECT}" || true
    log_base "--- Base /system contents ---"
    debugfs -R "ls -l /system" "${BASE_IMG_DIR}/system.img" 2>/dev/null | head -n 45 | tee -a "${BASE_INSPECT}" || true
  elif [[ "${base_sys_fs}" == "erofs" ]]; then
    log_base "(erofs base system detected)"
  fi
  rm -f "${BASE_IMG_DIR}/system.img"
  log_base "Deleted base system.img immediately after layout inspection."
fi

if [[ -f "${BASE_IMG_DIR}/vendor.img" ]]; then
  base_ven_fs="$(detect_fs_type "${BASE_IMG_DIR}/vendor.img")"
  log_base "=== Base LineageOS 23.2 vendor.img (fs=${base_ven_fs}) fstab inspection ==="
  if [[ "${base_ven_fs}" == "ext4" ]]; then
    ven_mnt="$(mktemp -d)"
    if sudo mount -o loop,ro "${BASE_IMG_DIR}/vendor.img" "${ven_mnt}" 2>/dev/null; then
      for fstab in "${ven_mnt}"/etc/fstab*; do
        [[ -f "${fstab}" ]] || continue
        log_base "--- vendor/etc/$(basename "${fstab}") ---"
        cat "${fstab}" | tee -a "${BASE_INSPECT}"
      done
      sudo umount "${ven_mnt}"
    else
      debugfs -R "ls -l /etc" "${BASE_IMG_DIR}/vendor.img" 2>/dev/null | grep -i fstab | tee -a "${BASE_INSPECT}" || true
    fi
    rmdir "${ven_mnt}" 2>/dev/null || true
  fi
fi

echo "=== Base partition images retained ==="
ls -lh "${BASE_IMG_DIR}"

rm -rf "${TMP_EXTRACT}"

# Basic sanity checks
for required in system system_ext product; do
  if [[ ! -d "${DONOR_FS_DIR}/${required}" ]]; then
    echo "ERROR: Missing required donor partition tree: ${DONOR_FS_DIR}/${required}" >&2
    exit 1
  fi
done
for required in vendor boot dtbo; do
  if [[ ! -f "${BASE_IMG_DIR}/${required}.img" ]]; then
    echo "WARNING: Expected base image missing: ${BASE_IMG_DIR}/${required}.img" >&2
  fi
done

echo "=== Unpack complete ==="
du -sh "${DONOR_FS_DIR}"/* "${BASE_IMG_DIR}" || true
df -h /
