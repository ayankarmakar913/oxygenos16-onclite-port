#!/usr/bin/env bash
# 04c_patch_boot.sh — Inspect/swap/patch base onclite boot.img:
#   1. Optionally replace boot.img with CUSTOM_BOOT_IMG or swap kernel from CUSTOM_KERNEL_PKG.
#   2. Check unpacked kernel for EROFS support strings (informational).
#   3. Patch /system in ramdisk fstab.qcom and system/etc/fstab.qcom to remove 'avb':
#        - REPACK_FS=ext4 : keep ext4, ro,barrier=1,discard, wait,first_stage_mount
#        - REPACK_FS=erofs: switch to erofs, ro, wait,first_stage_mount
#      Uses 'magiskboot cpio add' to preserve ramdisk ownership/modes/symlinks.
#      Leaves /cache and /userdata (f2fs) completely untouched.
#   4. Ensure androidboot.selinux=permissive is present in cmdline.
#   5. Repack and independently verify cmdline, /system fstab lines, and f2fs entries.
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <work_dir>" >&2
  exit 1
fi

WORK_DIR="$(realpath "$1")"
BASE_IMG_DIR="${WORK_DIR}/base_images"
BOOT_IMG="${BASE_IMG_DIR}/boot.img"
REPORT="${WORK_DIR}/boot_patch_report.txt"
REPACK_FS="${REPACK_FS:-ext4}"
CUSTOM_BOOT_IMG="${CUSTOM_BOOT_IMG:-}"
CUSTOM_KERNEL_PKG="${CUSTOM_KERNEL_PKG:-}"

if ! command -v magiskboot >/dev/null 2>&1; then
  echo "ERROR: magiskboot is required in PATH to inspect/patch boot.img." >&2
  exit 1
fi

: > "${REPORT}"
log() {
  echo "$*" | tee -a "${REPORT}"
}

# Optional Step 0: replace base boot.img outright if custom_boot_url was supplied
if [[ -n "${CUSTOM_BOOT_IMG}" ]]; then
  if [[ ! -f "${CUSTOM_BOOT_IMG}" ]]; then
    echo "ERROR: CUSTOM_BOOT_IMG does not exist: ${CUSTOM_BOOT_IMG}" >&2
    exit 1
  fi
  log "=== Replacing base boot.img with custom_boot_img ($(stat -c%s "${CUSTOM_BOOT_IMG}") bytes) ==="
  cp -f "${CUSTOM_BOOT_IMG}" "${BOOT_IMG}"
fi

if [[ ! -f "${BOOT_IMG}" ]]; then
  echo "ERROR: boot.img not found: ${BOOT_IMG}" >&2
  exit 1
fi

BOOT_WORK="$(mktemp -d)"
trap 'rm -rf "${BOOT_WORK}"' EXIT

cp -f "${BOOT_IMG}" "${BOOT_WORK}/boot.img"
(
  cd "${BOOT_WORK}"
  magiskboot unpack -h boot.img 2>&1 | tee -a "${REPORT}"
)

if [[ ! -f "${BOOT_WORK}/header" ]]; then
  echo "ERROR: magiskboot unpack did not produce header file." >&2
  exit 1
fi

# Optional Step 1: swap kernel from custom_kernel_url (AnyKernel3 zip or raw Image/Image.gz-dtb)
KERNEL_SWAPPED=0
if [[ -n "${CUSTOM_KERNEL_PKG}" ]]; then
  if [[ ! -f "${CUSTOM_KERNEL_PKG}" ]]; then
    echo "ERROR: CUSTOM_KERNEL_PKG does not exist: ${CUSTOM_KERNEL_PKG}" >&2
    exit 1
  fi
  log "=== Swapping kernel from custom package: $(basename "${CUSTOM_KERNEL_PKG}") ==="
  K_DIR="${BOOT_WORK}/custom_kernel"
  mkdir -p "${K_DIR}"

  NEW_K=""
  NEW_DTB=""
  if file "${CUSTOM_KERNEL_PKG}" 2>/dev/null | grep -qi 'zip archive' || [[ "${CUSTOM_KERNEL_PKG}" == *.zip ]]; then
    unzip -q -o "${CUSTOM_KERNEL_PKG}" -d "${K_DIR}"
    for cand in Image.gz-dtb Image.lz4-dtb Image.gz Image.lz4 Image zImage; do
      hit="$(find "${K_DIR}" -maxdepth 3 -type f -name "${cand}" | head -n 1 || true)"
      if [[ -n "${hit}" ]]; then
        NEW_K="${hit}"
        break
      fi
    done
    NEW_DTB="$(find "${K_DIR}" -maxdepth 3 -type f \( -name 'dtb' -o -name 'dtb.img' \) | head -n 1 || true)"
    NEW_DTBO="$(find "${K_DIR}" -maxdepth 3 -type f -name 'dtbo.img' | head -n 1 || true)"
    if [[ -n "${NEW_DTBO}" && -f "${BASE_IMG_DIR}/dtbo.img" ]]; then
      cp -f "${NEW_DTBO}" "${BASE_IMG_DIR}/dtbo.img"
      log "Also updated base dtbo.img from AnyKernel3 package."
    fi
  else
    NEW_K="${CUSTOM_KERNEL_PKG}"
  fi

  if [[ -z "${NEW_K}" || ! -f "${NEW_K}" ]]; then
    echo "ERROR: Could not locate kernel image inside CUSTOM_KERNEL_PKG." >&2
    exit 1
  fi

  log "Using custom kernel image: $(basename "${NEW_K}") ($(stat -c%s "${NEW_K}") bytes)"
  cp -f "${NEW_K}" "${BOOT_WORK}/new_kernel"
  (
    cd "${BOOT_WORK}"
    if magiskboot split new_kernel 2>/dev/null && [[ -f kernel && -f kernel_dtb ]]; then
      log "Split appended DTB from custom kernel via magiskboot split."
    else
      mv -f new_kernel kernel
      if [[ -n "${NEW_DTB}" ]]; then
        cp -f "${NEW_DTB}" kernel_dtb
        log "Replaced kernel_dtb from custom package: $(basename "${NEW_DTB}")"
      else
        log "Kept existing kernel_dtb (custom kernel had no separate dtb)."
      fi
    fi
    rm -f new_kernel
  )
  KERNEL_SWAPPED=1
fi

log "=== Original boot.img header ==="
cat "${BOOT_WORK}/header" | tee -a "${REPORT}"

ORIG_CMDLINE="$(grep -E '^cmdline=' "${BOOT_WORK}/header" | head -n 1 | cut -d= -f2- || true)"
log "Original cmdline: ${ORIG_CMDLINE}"

# Step 2: Check unpacked kernel version banner & EROFS support
if [[ -f "${BOOT_WORK}/kernel" ]]; then
  log "=== Kernel info ==="
  KBANNER="$(strings "${BOOT_WORK}/kernel" 2>/dev/null | grep -m1 -E '^Linux version ' || true)"
  log "Kernel banner: ${KBANNER:-unknown}"
  EROFS_HITS="$(strings "${BOOT_WORK}/kernel" 2>/dev/null | grep -iE 'erofs|z_erofs|fs_erofs' | head -n 8 || true)"
  if [[ -n "${EROFS_HITS}" ]]; then
    log "Kernel EROFS strings present:"
    echo "${EROFS_HITS}" | sed 's/^/  /' | tee -a "${REPORT}"
  else
    log "Kernel EROFS strings: none (normal for stock LineageOS 23.2 ext4 kernel)"
  fi
fi

# Helper: patch /system line inside an fstab.qcom (always removes avb; switches ext4->erofs only when requested)
patch_fstab_system() {
  local fstab_path="$1"
  local target_fs="$2"
  python3 - "${fstab_path}" "${target_fs}" <<'PY'
import sys

path, target_fs = sys.argv[1], sys.argv[2]
with open(path, "r", encoding="utf-8") as f:
    lines = f.read().splitlines(keepends=True)

changed = False
out = []
for line in lines:
    stripped = line.strip()
    if stripped and not stripped.startswith("#"):
        parts = stripped.split()
        if len(parts) >= 5 and parts[1] == "/system":
            src, mnt, _fstype, opts, flags = parts[0], parts[1], parts[2], parts[3], parts[4]
            extra = " ".join(parts[5:])
            if target_fs == "erofs":
                new_fs = "erofs"
                new_opts = "ro"
            else:
                new_fs = "ext4"
                new_opts = "ro,barrier=1,discard"
            # Remove avb / avb=... from fs_mgr_flags while keeping wait,first_stage_mount
            flag_list = [x for x in flags.split(",") if x and x != "avb" and not x.startswith("avb=")]
            for req in ("wait", "first_stage_mount"):
                if req not in flag_list:
                    flag_list.append(req)
            new_flags = ",".join(flag_list)
            newline = "\r\n" if line.endswith("\r\n") else ("\n" if line.endswith("\n") else "")
            new_line = f"{src:<34} {mnt:<27} {new_fs:<8} {new_opts:<88} {new_flags}"
            if extra:
                new_line += " " + extra
            new_line += newline
            if new_line != line:
                changed = True
            out.append(new_line)
            continue
    out.append(line)

if changed:
    with open(path, "w", encoding="utf-8") as f:
        f.writelines(out)
print("CHANGED" if changed else "UNCHANGED")
PY
}

# Step 3: Patch /system in ramdisk fstabs for BOTH ext4 and erofs (remove avb; leave cache/data f2fs intact)
RAMDISK_PATCHED=0
if [[ -f "${BOOT_WORK}/ramdisk.cpio" ]]; then
  RD_TMP="${BOOT_WORK}/rd_extract"
  mkdir -p "${RD_TMP}"
  (
    cd "${RD_TMP}"
    cpio -idm --quiet < "${BOOT_WORK}/ramdisk.cpio" 2>/dev/null || true
  )

  for rel_fstab in fstab.qcom system/etc/fstab.qcom; do
    f_path="${RD_TMP}/${rel_fstab}"
    [[ -f "${f_path}" ]] || continue

    log "=== Ramdisk ${rel_fstab} BEFORE ==="
    grep -E '[[:space:]]/(system|cache|data)[[:space:]]' "${f_path}" | tee -a "${REPORT}" || true

    orig_mode="$(stat -c '%a' "${f_path}")"
    result="$(patch_fstab_system "${f_path}" "${REPACK_FS}")"
    log "Ramdisk ${rel_fstab} patch result (${REPACK_FS}): ${result}"

    log "=== Ramdisk ${rel_fstab} AFTER ==="
    grep -E '[[:space:]]/(system|cache|data)[[:space:]]' "${f_path}" | tee -a "${REPORT}" || true

    if [[ "${result}" == "CHANGED" ]]; then
      (
        cd "${BOOT_WORK}"
        magiskboot cpio ramdisk.cpio "add 0${orig_mode} ${rel_fstab} ${f_path}" >/dev/null
      )
      RAMDISK_PATCHED=1
    fi
  done
fi

# Step 4: Patch cmdline to include BOTH androidboot.selinux=permissive and printk.devkmsg=on
CMDLINE_PATCHED=0
NEW_CMDLINE="${ORIG_CMDLINE}"

if printf '%s' "${NEW_CMDLINE}" | grep -qE '(^|[[:space:]])androidboot\.selinux=permissive([[:space:]]|$)'; then
  log "OK: boot.img cmdline already contains androidboot.selinux=permissive"
else
  if printf '%s' "${NEW_CMDLINE}" | grep -qE '(^|[[:space:]])androidboot\.selinux=[^[:space:]]+'; then
    NEW_CMDLINE="$(printf '%s' "${NEW_CMDLINE}" | sed -E 's/(^|[[:space:]])androidboot\.selinux=[^[:space:]]+/\1androidboot.selinux=permissive/')"
  elif [[ -n "${NEW_CMDLINE}" ]]; then
    NEW_CMDLINE="${NEW_CMDLINE} androidboot.selinux=permissive"
  else
    NEW_CMDLINE="androidboot.selinux=permissive"
  fi
  CMDLINE_PATCHED=1
fi

if printf '%s' "${NEW_CMDLINE}" | grep -qE '(^|[[:space:]])printk\.devkmsg=on([[:space:]]|$)'; then
  log "OK: boot.img cmdline already contains printk.devkmsg=on"
else
  if printf '%s' "${NEW_CMDLINE}" | grep -qE '(^|[[:space:]])printk\.devkmsg=[^[:space:]]+'; then
    NEW_CMDLINE="$(printf '%s' "${NEW_CMDLINE}" | sed -E 's/(^|[[:space:]])printk\.devkmsg=[^[:space:]]+/\1printk.devkmsg=on/')"
  elif [[ -n "${NEW_CMDLINE}" ]]; then
    NEW_CMDLINE="${NEW_CMDLINE} printk.devkmsg=on"
  else
    NEW_CMDLINE="printk.devkmsg=on"
  fi
  CMDLINE_PATCHED=1
fi

if (( CMDLINE_PATCHED == 1 )); then
  log "Patching cmdline -> ${NEW_CMDLINE}"
  python3 - "${BOOT_WORK}/header" "${NEW_CMDLINE}" <<'PY'
import sys
path, new_cmd = sys.argv[1], sys.argv[2]
with open(path, "r", encoding="utf-8") as f:
    lines = f.read().splitlines()
out = []
replaced = False
for line in lines:
    if line.startswith("cmdline="):
        out.append("cmdline=" + new_cmd)
        replaced = True
    else:
        out.append(line)
if not replaced:
    out.append("cmdline=" + new_cmd)
with open(path, "w", encoding="utf-8") as f:
    f.write("\n".join(out) + "\n")
PY
fi

# Step 5: Repack & independently verify
if (( KERNEL_SWAPPED == 1 || RAMDISK_PATCHED == 1 || CMDLINE_PATCHED == 1 )); then
  (
    cd "${BOOT_WORK}"
    magiskboot repack boot.img boot_patched.img 2>&1 | tee -a "${REPORT}"
  )

  VERIFY_DIR="${BOOT_WORK}/verify"
  mkdir -p "${VERIFY_DIR}/rd"
  cp -f "${BOOT_WORK}/boot_patched.img" "${VERIFY_DIR}/boot.img"
  (
    cd "${VERIFY_DIR}"
    magiskboot unpack -h boot.img >/dev/null 2>&1
    if [[ -f ramdisk.cpio ]]; then
      cd rd
      cpio -idm --quiet < ../ramdisk.cpio 2>/dev/null || true
    fi
  )

  VERIFY_CMDLINE="$(grep -E '^cmdline=' "${VERIFY_DIR}/header" | head -n 1 | cut -d= -f2- || true)"
  log "Verified repacked cmdline: ${VERIFY_CMDLINE}"
  if ! printf '%s' "${VERIFY_CMDLINE}" | grep -qE '(^|[[:space:]])androidboot\.selinux=permissive([[:space:]]|$)'; then
    echo "ERROR: Verification failed — androidboot.selinux=permissive missing after repack!" >&2
    exit 1
  fi
  if ! printf '%s' "${VERIFY_CMDLINE}" | grep -qE '(^|[[:space:]])printk\.devkmsg=on([[:space:]]|$)'; then
    echo "ERROR: Verification failed — printk.devkmsg=on missing after repack!" >&2
    exit 1
  fi

  for rel_fstab in fstab.qcom system/etc/fstab.qcom; do
    vf="${VERIFY_DIR}/rd/${rel_fstab}"
    [[ -f "${vf}" ]] || continue
    vline="$(grep -E '[[:space:]]/system[[:space:]]' "${vf}" | head -n 1 || true)"
    log "Verified ramdisk ${rel_fstab} /system: ${vline}"
    if printf '%s' "${vline}" | grep -qE '(^|,)avb(,|$|=)'; then
      echo "ERROR: Verification failed — ${rel_fstab} /system still contains 'avb'!" >&2
      exit 1
    fi
    if [[ "${REPACK_FS}" == "erofs" ]]; then
      printf '%s' "${vline}" | grep -qE '[[:space:]]erofs[[:space:]]+ro[[:space:]]' || { echo "ERROR: ${rel_fstab} not erofs ro!" >&2; exit 1; }
    else
      printf '%s' "${vline}" | grep -qE '[[:space:]]ext4[[:space:]]+ro,barrier=1,discard[[:space:]]' || { echo "ERROR: ${rel_fstab} not ext4 ro,barrier=1,discard!" >&2; exit 1; }
    fi
    printf '%s' "${vline}" | grep -qE 'wait.*first_stage_mount|first_stage_mount.*wait' || { echo "ERROR: ${rel_fstab} missing wait,first_stage_mount!" >&2; exit 1; }
    # Confirm /cache and /data remain f2fs
    for mp in cache data; do
      mline="$(grep -E "[[:space:]]/${mp}[[:space:]]" "${vf}" | head -n 1 || true)"
      if [[ -n "${mline}" ]] && ! printf '%s' "${mline}" | grep -qE '[[:space:]]f2fs[[:space:]]'; then
        echo "ERROR: ${rel_fstab} /${mp} is no longer f2fs: ${mline}" >&2
        exit 1
      fi
    done
  done

  mv -f "${BOOT_WORK}/boot_patched.img" "${BOOT_IMG}"
  log "SUCCESS: Repacked boot.img saved ($(stat -c%s "${BOOT_IMG}") bytes)"
else
  log "OK: boot.img already matches requested kernel, cmdline, and fstab."
fi

log "boot_patch_status: kernel_swapped=${KERNEL_SWAPPED} ramdisk_patched=${RAMDISK_PATCHED} cmdline_patched=${CMDLINE_PATCHED} repack_fs=${REPACK_FS}"
