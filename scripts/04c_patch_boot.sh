#!/usr/bin/env bash
# 04c_patch_boot.sh — Inspect base onclite boot.img cmdline (and kernel EROFS support / ramdisk fstab),
# and ensure androidboot.selinux=permissive is set in the boot.img cmdline for initial bring-up.
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <work_dir>" >&2
  exit 1
fi

WORK_DIR="$(realpath "$1")"
BASE_IMG_DIR="${WORK_DIR}/base_images"
BOOT_IMG="${BASE_IMG_DIR}/boot.img"
REPORT="${WORK_DIR}/boot_patch_report.txt"

if [[ ! -f "${BOOT_IMG}" ]]; then
  echo "ERROR: Base boot.img not found: ${BOOT_IMG}" >&2
  exit 1
fi
if ! command -v magiskboot >/dev/null 2>&1; then
  echo "ERROR: magiskboot is required in PATH to inspect/patch boot.img." >&2
  exit 1
fi

: > "${REPORT}"
log() {
  echo "$*" | tee -a "${REPORT}"
}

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

log "=== Original boot.img header ==="
cat "${BOOT_WORK}/header" | tee -a "${REPORT}"

ORIG_CMDLINE="$(grep -E '^cmdline=' "${BOOT_WORK}/header" | head -n 1 | cut -d= -f2- || true)"
log "Original cmdline: ${ORIG_CMDLINE}"

# Inspect kernel for EROFS support (informational — critical for booting EROFS system.img!)
if [[ -f "${BOOT_WORK}/kernel" ]]; then
  log "=== Kernel EROFS support check ==="
  EROFS_HITS="$(strings "${BOOT_WORK}/kernel" 2>/dev/null | grep -iE 'erofs|fs_erofs|z_erofs' | head -n 10 || true)"
  if [[ -n "${EROFS_HITS}" ]]; then
    log "Kernel contains EROFS strings:"
    echo "${EROFS_HITS}" | sed 's/^/  /' | tee -a "${REPORT}"
  else
    log "WARNING: No EROFS strings found in unpacked kernel! Verify kernel 4.19 EROFS support before flashing EROFS system.img."
  fi
fi

# Inspect ramdisk fstab files if present
if [[ -f "${BOOT_WORK}/ramdisk.cpio" ]]; then
  mkdir -p "${BOOT_WORK}/rd"
  (
    cd "${BOOT_WORK}/rd"
    cpio -idm --quiet < "${BOOT_WORK}/ramdisk.cpio" 2>/dev/null || true
  )
  FSTABS="$(find "${BOOT_WORK}/rd" -iname '*fstab*' -type f 2>/dev/null || true)"
  if [[ -n "${FSTABS}" ]]; then
    log "=== Ramdisk fstab entries ==="
    for f in ${FSTABS}; do
      log "--- ${f#"${BOOT_WORK}/rd/"} ---"
      cat "${f}" | tee -a "${REPORT}"
    done
  else
    log "NOTE: No fstab found in boot ramdisk (typical for Android 10+ where fstab lives in vendor/etc/)."
  fi
fi

# Patch cmdline to include androidboot.selinux=permissive
PATCHED=0
if printf '%s' "${ORIG_CMDLINE}" | grep -qE '(^|[[:space:]])androidboot\.selinux=permissive([[:space:]]|$)'; then
  log "OK: boot.img cmdline already contains androidboot.selinux=permissive"
else
  if printf '%s' "${ORIG_CMDLINE}" | grep -qE '(^|[[:space:]])androidboot\.selinux=[^[:space:]]+'; then
    NEW_CMDLINE="$(printf '%s' "${ORIG_CMDLINE}" | sed -E 's/(^|[[:space:]])androidboot\.selinux=[^[:space:]]+/\1androidboot.selinux=permissive/')"
  elif [[ -n "${ORIG_CMDLINE}" ]]; then
    NEW_CMDLINE="${ORIG_CMDLINE} androidboot.selinux=permissive"
  else
    NEW_CMDLINE="androidboot.selinux=permissive"
  fi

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

  (
    cd "${BOOT_WORK}"
    magiskboot repack boot.img boot_patched.img 2>&1 | tee -a "${REPORT}"
  )

  # Verify repacked boot image header independently
  VERIFY_DIR="${BOOT_WORK}/verify"
  mkdir -p "${VERIFY_DIR}"
  cp -f "${BOOT_WORK}/boot_patched.img" "${VERIFY_DIR}/boot.img"
  (
    cd "${VERIFY_DIR}"
    magiskboot unpack -h boot.img >/dev/null 2>&1
  )
  VERIFY_CMDLINE="$(grep -E '^cmdline=' "${VERIFY_DIR}/header" | head -n 1 | cut -d= -f2- || true)"
  log "Verified repacked cmdline: ${VERIFY_CMDLINE}"
  if ! printf '%s' "${VERIFY_CMDLINE}" | grep -qE '(^|[[:space:]])androidboot\.selinux=permissive([[:space:]]|$)'; then
    echo "ERROR: Verification failed — androidboot.selinux=permissive missing after repack!" >&2
    exit 1
  fi

  mv -f "${BOOT_WORK}/boot_patched.img" "${BOOT_IMG}"
  PATCHED=1
  log "SUCCESS: Patched boot.img saved ($(stat -c%s "${BOOT_IMG}") bytes)"
fi

log "boot_patch_status: $( (( PATCHED == 1 )) && echo 'patched' || echo 'already_permissive' )"
