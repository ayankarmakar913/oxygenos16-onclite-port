#!/usr/bin/env bash
# 05_repack.sh — Repack the merged A-only system/ tree into a single system.img (tight ext4
# with -m 0 for 5 GB repartitioned /system, or EROFS lz4hc,12), verify root symlinks,
# patch vendor/etc/fstab.qcom to remove avb, check/patch vbmeta.img AVB0 flags=3, and build
# a TWRP/OrangeFox-flashable zip (zip -0 direct stream, NO firmware/modem/bootloader).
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
SYSTEM_LIMIT_MB="${SYSTEM_LIMIT_MB:-8192}"
PACKAGE_FORMAT="${PACKAGE_FORMAT:-img}"
DECIMAL_5GB_BYTES=5000000000
BINARY_5GIB_BYTES=$(( SYSTEM_LIMIT_MB * 1024 * 1024 ))

DONOR_FS_DIR="${WORK_DIR}/donor_fs"
SYS_ROOT="${DONOR_FS_DIR}/system"
BASE_IMG_DIR="${WORK_DIR}/base_images"
MERGED_FC="${WORK_DIR}/merged_file_contexts"
STAGE_DIR="${WORK_DIR}/zip_stage"
BEFORE_TSV="${WORK_DIR}/partition_sizes_before.tsv"
AFTER_TSV="${WORK_DIR}/partition_sizes_after.tsv"
SIZE_REPORT="${WORK_DIR}/size_report.txt"
BUILD_DATE="$(date -u +%Y%m%d)"
if [[ "${PACKAGE_FORMAT}" == "datbr" ]]; then
  OUT_ZIP="${OUT_DIR}/OOS16_${DONOR_TAG}_onclite_${BUILD_DATE}_datbr.zip"
else
  OUT_ZIP="${OUT_DIR}/OOS16_${DONOR_TAG}_onclite_${BUILD_DATE}.zip"
fi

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

# Pre-pack Safety Check 1: Root symlink sanity check
REQUIRED_SYMLINKS=(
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

log_size "=== Root symlink sanity check (${SYS_ROOT}) ==="
ls -la "${SYS_ROOT}" | tee -a "${SIZE_REPORT}"
for sym in "${REQUIRED_SYMLINKS[@]}"; do
  sym_path="${SYS_ROOT}/${sym}"
  expected_target="/system/${sym}"
  if [[ ! -L "${sym_path}" ]]; then
    echo "ERROR: /${sym} is NOT a symlink at ${sym_path} (possible leftover directory blocking it)!" >&2
    exit 1
  fi
  actual_target="$(readlink "${sym_path}")"
  if [[ "${actual_target}" != "${expected_target}" ]]; then
    echo "ERROR: /${sym} points to '${actual_target}', expected '${expected_target}'!" >&2
    exit 1
  fi
  log_size "  [OK] /${sym} -> ${actual_target}"
done

# Pre-pack Safety Check 1b: Patch vendor.img (fstab.qcom, strip nlmsg rules, compile precompiled_sepolicy -c 30, sync all 3 .sha256 files)
# Runs BEFORE deleting ${SYS_ROOT} so secilc and sha256 sync read directly from the merged system tree.
if [[ -f "${BASE_IMG_DIR}/vendor.img" ]]; then
  echo ""
  echo "=== Patching vendor.img (fstab.qcom + SELinux nlmsg strip + precompiled_sepolicy -c 30 + 3x .sha256 sync) ==="
  ven_mnt="$(mktemp -d)"
  if sudo mount -o loop,rw "${BASE_IMG_DIR}/vendor.img" "${ven_mnt}"; then
    ven_fstab="${ven_mnt}/etc/fstab.qcom"
    if [[ -f "${ven_fstab}" ]]; then
      echo "--- vendor/etc/fstab.qcom BEFORE (/system, /cache, /data) ---"
      sudo grep -E '[[:space:]]/(system|cache|data)[[:space:]]' "${ven_fstab}" || true
      sudo python3 - "${ven_fstab}" "${FS_TYPE}" <<'PY'
import sys

path, target_fs = sys.argv[1], sys.argv[2]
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
            if target_fs == "erofs":
                new_fs = "erofs"
                new_opts = "ro"
            else:
                new_fs = "ext4"
                new_opts = "ro,barrier=1,discard"
            flag_list = [x for x in flags.split(",") if x and x != "avb" and not x.startswith("avb=")]
            for req in ("wait", "first_stage_mount"):
                if req not in flag_list:
                    flag_list.append(req)
            nl = "\r\n" if line.endswith("\r\n") else ("\n" if line.endswith("\n") else "")
            new_line = f"{src:<34} {mnt:<27} {new_fs:<8} {new_opts:<88} {','.join(flag_list)}"
            if extra:
                new_line += " " + extra
            new_line += nl
            if new_line != line:
                changed = True
            out.append(new_line)
            continue
        if len(parts) >= 5 and parts[1] == "/data":
            src, mnt = parts[0], parts[1]
            extra = " ".join(parts[5:])
            # Match onclite's working F2FS /data config (CONFIG_F2FS_FS_POSIX_ACL=y avoids SetDefaultAcl EOPNOTSUPP on ext4)
            # and strip all encryption flags (kernel 4.9.337 lacks FS_IOC_ADD_ENCRYPTION_KEY).
            new_fs = "f2fs"
            new_opts = "nosuid,nodev,noatime,discard,inline_xattr,flush_merge,data_flush"
            new_flags = "latemount,wait,check,formattable,reservedsize=128M"
            nl = "\r\n" if line.endswith("\r\n") else ("\n" if line.endswith("\n") else "")
            new_line = f"{src:<34} {mnt:<27} {new_fs:<8} {new_opts:<88} {new_flags}"
            if extra:
                new_line += " " + extra
            new_line += nl
            if new_line != line:
                changed = True
            out.append(new_line)
            continue
    out.append(line)

if changed:
    with open(path, "r+", encoding="utf-8") as f:
        f.seek(0)
        f.write("".join(out))
        f.truncate()
print("vendor_fstab_patch:", "CHANGED" if changed else "UNCHANGED")
PY
      echo "--- vendor/etc/fstab.qcom AFTER (/system, /cache, /data) ---"
      sudo grep -E '[[:space:]]/(system|cache|data)[[:space:]]' "${ven_fstab}" || true
      v_after="$(sudo grep -E '[[:space:]]/system[[:space:]]' "${ven_fstab}" | head -n 1 || true)"
      if printf '%s' "${v_after}" | grep -qE '(^|,)avb(,|$|=)'; then
        sudo umount "${ven_mnt}"; rmdir "${ven_mnt}"
        echo "ERROR: vendor/etc/fstab.qcom /system line still contains avb!" >&2
        exit 1
      fi
      if [[ "${FS_TYPE}" == "erofs" ]]; then
        printf '%s' "${v_after}" | grep -qE '[[:space:]]erofs[[:space:]]+ro[[:space:]]' || { sudo umount "${ven_mnt}"; rmdir "${ven_mnt}"; echo "ERROR: vendor fstab not erofs ro!" >&2; exit 1; }
      else
        printf '%s' "${v_after}" | grep -qE '[[:space:]]ext4[[:space:]]+ro,barrier=1,discard[[:space:]]' || { sudo umount "${ven_mnt}"; rmdir "${ven_mnt}"; echo "ERROR: vendor fstab not ext4 ro,barrier=1,discard!" >&2; exit 1; }
      fi
      sudo chown 0:0 "${ven_fstab}"
      sudo chmod 0644 "${ven_fstab}"
      sudo setfattr -n security.selinux -v u:object_r:vendor_configs_file:s0 "${ven_fstab}" 2>/dev/null || true
      cache_line="$(sudo grep -E '[[:space:]]/cache[[:space:]]' "${ven_fstab}" | head -n 1 || true)"
      if [[ -n "${cache_line}" ]] && ! printf '%s' "${cache_line}" | grep -qE '[[:space:]]f2fs[[:space:]]'; then
        sudo umount "${ven_mnt}"; rmdir "${ven_mnt}"
        echo "ERROR: vendor/etc/fstab.qcom /cache is no longer f2fs!" >&2
        exit 1
      fi
      data_line="$(sudo grep -E '[[:space:]]/data[[:space:]]' "${ven_fstab}" | head -n 1 || true)"
      if [[ -n "${data_line}" ]]; then
        if ! printf '%s' "${data_line}" | grep -qE '[[:space:]]f2fs[[:space:]]'; then
          sudo umount "${ven_mnt}"; rmdir "${ven_mnt}"
          echo "ERROR: vendor/etc/fstab.qcom /data is not f2fs!" >&2
          exit 1
        fi
        if printf '%s' "${data_line}" | grep -qE 'fileencryption=|forceencrypt=|metadata_encryption=|encryptable='; then
          sudo umount "${ven_mnt}"; rmdir "${ven_mnt}"
          echo "ERROR: vendor/etc/fstab.qcom /data still contains encryption flags!" >&2
          exit 1
        fi
      fi
    else
      echo "WARNING: vendor/etc/fstab.qcom not found in vendor.img!" >&2
    fi

    # Apply vendor XML masks in-place to preserve inode + u:object_r:vendor_configs_file:s0 xattr
    REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
    VEN_MASKS_DIR="${REPO_ROOT}/patches/onclite_oos16_fixes/systemless_vendor"
    for vpair in \
      "android.hardware.thread_network.xml:etc/permissions/android.hardware.thread_network.xml" \
      "manifest.xml:etc/vintf/manifest.xml"; do
      vsrc="${VEN_MASKS_DIR}/${vpair%%:*}"
      vrel="${vpair#*:}"
      vdst="${ven_mnt}/${vrel}"
      if [[ -f "${vsrc}" ]]; then
        sudo mkdir -p "$(dirname "${vdst}")"
        if [[ -f "${vdst}" ]]; then
          sudo python3 - "${vsrc}" "${vdst}" <<'PY'
import sys
src, dst = sys.argv[1], sys.argv[2]
with open(src, "rb") as f:
    data = f.read()
with open(dst, "r+b") as f:
    f.seek(0)
    f.write(data)
    f.truncate()
PY
        else
          sudo cp -f "${vsrc}" "${vdst}"
        fi
        sudo chmod 0644 "${vdst}"
        sudo setfattr -h -n security.selinux -v "u:object_r:vendor_configs_file:s0" "${vdst}" 2>/dev/null || true
        echo "  [VENDOR-MASK] Applied ${vrel} (0644, vendor_configs_file)" | tee -a "${SIZE_REPORT}"
      fi
    done

    # Integrate Sony Xperia 5 V Dolby Atmos vendor/ files & patch audio_effects.xml
    DOLBY_VEN_DIR="${REPO_ROOT}/patches/dolby_atmos/vendor"
    if [[ -d "${DOLBY_VEN_DIR}" ]]; then
      sudo mkdir -p "${ven_mnt}"
      sudo chmod 0755 "${ven_mnt}"
      while IFS= read -r d; do
        rel="${d#${DOLBY_VEN_DIR}}"
        [[ -n "${rel}" ]] || continue
        sudo mkdir -p "${ven_mnt}${rel}"
        sudo chmod 0755 "${ven_mnt}${rel}"
        if [[ "${rel}" == /etc* ]]; then
          sudo setfattr -h -n security.selinux -v "u:object_r:vendor_configs_file:s0" "${ven_mnt}${rel}" 2>/dev/null || true
        else
          sudo setfattr -h -n security.selinux -v "u:object_r:vendor_file:s0" "${ven_mnt}${rel}" 2>/dev/null || true
        fi
      done < <(find "${DOLBY_VEN_DIR}" -type d)
      while IFS= read -r f; do
        rel="${f#${DOLBY_VEN_DIR}}"
        dst="${ven_mnt}${rel}"
        sudo cp -f "${f}" "${dst}"
        if [[ "${rel}" == "/bin/hw/vendor.dolby.hardware.dms@2.0-service" ]]; then
          sudo chmod 0755 "${dst}"
          sudo setfattr -h -n security.selinux -v "u:object_r:hal_audio_default_exec:s0" "${dst}" 2>/dev/null || true
        elif [[ "${rel}" == /etc* ]]; then
          sudo chmod 0644 "${dst}"
          sudo setfattr -h -n security.selinux -v "u:object_r:vendor_configs_file:s0" "${dst}" 2>/dev/null || true
        else
          sudo chmod 0644 "${dst}"
          sudo setfattr -h -n security.selinux -v "u:object_r:vendor_file:s0" "${dst}" 2>/dev/null || true
        fi
      done < <(find "${DOLBY_VEN_DIR}" -type f)
      echo "  [DOLBY] Integrated vendor/ files + VINTF manifest + SELinux xattrs (no unlabeled)" | tee -a "${SIZE_REPORT}"

      ven_ae="${ven_mnt}/etc/audio_effects.xml"
      if [[ -f "${ven_ae}" ]]; then
        sudo python3 - "${ven_ae}" <<'PY'
import re, sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    text = f.read()

# Strip any leftover audiox library/effect entries
text = re.sub(r'[ \t]*<library[^>]*name="audiox"[^>]*/>\s*\n?', '', text)
text = re.sub(r'[ \t]*<effect[^>]*name="audiox"[^>]*/>\s*\n?', '', text)

# Register swdap / dap without duplicating
if 'name="swdap"' not in text and '</libraries>' in text:
    lib_line = '        <library name="swdap" path="libswdap.so"/>\n'
    text = text.replace('    </libraries>', lib_line + '    </libraries>', 1)
    if 'name="swdap"' not in text:
        text = text.replace('</libraries>', lib_line + '</libraries>', 1)

if 'name="dap"' not in text and '</effects>' in text:
    eff_line = '        <effect name="dap" library="swdap" uuid="9d4921da-8225-4f29-aefa-39537a04bcaa"/>\n'
    text = text.replace('    </effects>', eff_line + '    </effects>', 1)
    if 'name="dap"' not in text:
        text = text.replace('</effects>', eff_line + '</effects>', 1)

with open(path, "r+", encoding="utf-8") as f:
    f.seek(0)
    f.write(text)
    f.truncate()
PY
        sudo chmod 0644 "${ven_ae}"
        sudo setfattr -h -n security.selinux -v "u:object_r:vendor_configs_file:s0" "${ven_ae}" 2>/dev/null || true
        echo "  [DOLBY] Patched vendor/etc/audio_effects.xml (swdap/dap, no audiox)" | tee -a "${SIZE_REPORT}"
      fi
    fi

    # Strip conflicting nlmsg rules from vendor/etc/selinux/vendor_sepolicy.cil (in-place to preserve xattr)
    ven_cil="${ven_mnt}/etc/selinux/vendor_sepolicy.cil"
    if [[ -f "${ven_cil}" ]]; then
      echo "--- Stripping nlmsg lines from vendor/etc/selinux/vendor_sepolicy.cil ---"
      sudo python3 - "${ven_cil}" <<'PY' | tee -a "${SIZE_REPORT}"
import sys
path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    lines = f.readlines()
kept = [l for l in lines if "nlmsg" not in l]
removed = len(lines) - len(kept)
print(f"vendor_sepolicy.cil: {len(lines)} -> {len(kept)} lines (removed {removed} nlmsg line(s))")
if removed > 0:
    with open(path, "r+", encoding="utf-8") as f:
        f.seek(0)
        f.writelines(kept)
        f.truncate()
PY
    fi

    # Compile precompiled_sepolicy (-c 30 for kernel 4.9.337) if secilc is available
    plat_ver="$(sudo cat "${ven_mnt}/etc/selinux/plat_sepolicy_vers.txt" 2>/dev/null | tr -d '[:space:]' || echo '202504')"
    genfs_ver="$(sudo cat "${ven_mnt}/etc/selinux/genfs_labels_version.txt" 2>/dev/null | tr -d '[:space:]' || echo "${plat_ver}")"
    if command -v secilc >/dev/null 2>&1 && [[ -f "${ven_cil}" ]]; then
      echo "--- Compiling precompiled_sepolicy with secilc (-c 30, mapping=${plat_ver}, genfs=${genfs_ver}) ---"
      # Create temp copy of system_ext_sepolicy.cil dropping (typeattribute hal_imsrtp) which
      # conflicts with concrete (type hal_imsrtp) in LineageOS 23.2 onclite vendor_sepolicy.cil.
      # Keeping on-disk system_ext_sepolicy.cil untouched preserves system_ext .sha256 integrity.
      TMP_SYSEXT_CIL="$(mktemp)"
      python3 - "${SYS_ROOT}/system/system_ext/etc/selinux/system_ext_sepolicy.cil" "${ven_cil}" "${TMP_SYSEXT_CIL}" <<'PY'
import re, sys
se_path, ven_path, out_path = sys.argv[1], sys.argv[2], sys.argv[3]
with open(ven_path, "r", encoding="utf-8", errors="ignore") as f:
    ven_types = set(re.findall(r"^\s*\(type\s+([a-zA-Z0-9_.-]+)\)\s*$", f.read(), re.M))
removed = []
kept = []
with open(se_path, "r", encoding="utf-8", errors="ignore") as f:
    for line in f:
        m = re.match(r"^\s*\(typeattribute\s+([a-zA-Z0-9_.-]+)\)\s*$", line)
        if m and m.group(1) in ven_types:
            removed.append(m.group(1))
            continue
        kept.append(line)
with open(out_path, "w", encoding="utf-8") as f:
    f.writelines(kept)
print(f"Filtered colliding typeattribute(s) for secilc: {removed or 'none'}")
PY

      CIL_FILES=(
        "${SYS_ROOT}/system/etc/selinux/plat_sepolicy.cil"
        "${SYS_ROOT}/system/etc/selinux/mapping/${plat_ver}.cil"
      )
      for opt_cil in \
        "${SYS_ROOT}/system/etc/selinux/mapping/${plat_ver}.compat.cil" \
        "${SYS_ROOT}/system/etc/selinux/plat_sepolicy_genfs_${genfs_ver}.cil" \
        "${TMP_SYSEXT_CIL}" \
        "${SYS_ROOT}/system/system_ext/etc/selinux/mapping/${plat_ver}.cil" \
        "${SYS_ROOT}/system/system_ext/etc/selinux/mapping/${plat_ver}.compat.cil" \
        "${SYS_ROOT}/system/product/etc/selinux/product_sepolicy.cil" \
        "${SYS_ROOT}/system/product/etc/selinux/mapping/${plat_ver}.cil" \
        "${SYS_ROOT}/system/product/etc/selinux/mapping/${plat_ver}.compat.cil" \
        "${ven_mnt}/etc/selinux/plat_pub_versioned.cil" \
        "${ven_cil}"; do
        [[ -s "${opt_cil}" ]] && CIL_FILES+=("${opt_cil}")
      done

      TMP_POL="$(mktemp)"
      sudo secilc -m -M true -G -N -c 30 -o "${TMP_POL}" -f /dev/null "${CIL_FILES[@]}"
      rm -f "${TMP_SYSEXT_CIL}"
      echo "Compiled precompiled_sepolicy: $(stat -c%s "${TMP_POL}") bytes" | tee -a "${SIZE_REPORT}"
      # Overwrite in place to preserve inode + u:object_r:vendor_configs_file:s0 xattr
      sudo python3 - "${TMP_POL}" "${ven_mnt}/etc/selinux/precompiled_sepolicy" <<'PY'
import sys
src, dst = sys.argv[1], sys.argv[2]
with open(src, "rb") as f:
    data = f.read()
with open(dst, "r+b") as f:
    f.seek(0)
    f.write(data)
    f.truncate()
PY
      rm -f "${TMP_POL}"
    else
      echo "WARNING: secilc not available — skipping precompiled_sepolicy recompile (ensure secilc is installed in CI)." | tee -a "${SIZE_REPORT}"
    fi

    # Sync ALL 3 .sha256 pairs byte-for-byte (in-place to preserve security.selinux xattr)
    echo "--- Syncing all 3 SELinux .sha256 files in vendor/etc/selinux/ ---"
    for pair in \
      "system/etc/selinux/plat_sepolicy_and_mapping.sha256:precompiled_sepolicy.plat_sepolicy_and_mapping.sha256" \
      "system/system_ext/etc/selinux/system_ext_sepolicy_and_mapping.sha256:precompiled_sepolicy.system_ext_sepolicy_and_mapping.sha256" \
      "system/product/etc/selinux/product_sepolicy_and_mapping.sha256:precompiled_sepolicy.product_sepolicy_and_mapping.sha256"; do
      src_rel="${pair%%:*}"
      dst_name="${pair#*:}"
      src_file="${SYS_ROOT}/${src_rel}"
      dst_file="${ven_mnt}/etc/selinux/${dst_name}"
      if [[ -f "${src_file}" && -f "${dst_file}" ]]; then
        sudo python3 - "${src_file}" "${dst_file}" <<'PY'
import sys
src, dst = sys.argv[1], sys.argv[2]
with open(src, "rb") as f:
    data = f.read()
with open(dst, "r+b") as f:
    f.seek(0)
    f.write(data)
    f.truncate()
PY
        sudo cmp -s "${src_file}" "${dst_file}" || { sudo umount "${ven_mnt}"; rmdir "${ven_mnt}"; echo "ERROR: SHA256 sync verify failed for ${dst_name}!" >&2; exit 1; }
        echo "  [SYNC-OK] ${dst_name} = $(tr -d '\r\n' < "${src_file}")" | tee -a "${SIZE_REPORT}"
      else
        echo "  [SYNC-WARN] Missing pair: ${src_file} -> ${dst_file}" | tee -a "${SIZE_REPORT}"
      fi
    done

    sync
    sudo umount "${ven_mnt}"
    rmdir "${ven_mnt}"
    e2fsck -fy "${BASE_IMG_DIR}/vendor.img" >/dev/null || true
  else
    rmdir "${ven_mnt}" 2>/dev/null || true
    echo "ERROR: Could not loop-mount vendor.img rw to patch fstab/SELinux!" >&2
    exit 1
  fi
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
  ER_HELP="$(mkfs.erofs --help 2>&1 || true)"
  if grep -q -- '--all-root' <<<"${ER_HELP}"; then
    ER_ARGS+=(--all-root)
  fi
  if [[ -s "${MERGED_FC}" ]] && grep -q -- '--file-contexts' <<<"${ER_HELP}"; then
    echo "Applying SELinux file_contexts: ${MERGED_FC}"
    ER_ARGS+=(--file-contexts="${MERGED_FC}")
  else
    echo "WARNING: --file-contexts not applied (missing file or flag)."
  fi

  echo "[repack:erofs] Building merged system.img (${ER_ARGS[*]})..."
  mkfs.erofs "${ER_ARGS[@]}" "${SYS_IMG}" "${SYS_ROOT}" >/dev/null
elif [[ "${FS_TYPE}" == "ext4" ]]; then
  # Ensure root ownership AND full SELinux security.selinux xattrs inside merged ext4 system.img
  # (prevents SetupSelinux restorecon("/system/bin/init") EROFS -> FATAL reboot to bootloader!).
  echo "[repack:ext4] Setting root:root ownership on merged system/ tree..."
  sudo chown -Rh 0:0 "${SYS_ROOT}"

  if [[ -s "${MERGED_FC}" ]]; then
    echo "[repack:ext4] Applying SELinux security.selinux xattrs from ${MERGED_FC}..."
    sudo python3 - "${SYS_ROOT}" "${MERGED_FC}" <<'PY'
import os, re, stat, sys

sys_root = os.path.abspath(sys.argv[1])
fc_path = sys.argv[2]

# Load file_contexts preserving LAST-match-wins order (official plat/system_ext/product after fallbacks)
rules = []
ftype_map = {
    "--": stat.S_IFREG,
    "-d": stat.S_IFDIR,
    "-l": stat.S_IFLNK,
    "-c": stat.S_IFCHR,
    "-b": stat.S_IFBLK,
    "-p": stat.S_IFIFO,
    "-s": stat.S_IFSOCK,
}
with open(fc_path, "r", encoding="utf-8", errors="ignore") as f:
    for line in f:
        s = line.strip()
        if not s or s.startswith("#"):
            continue
        parts = s.split()
        if len(parts) == 2:
            pat, ftype_spec, ctx = parts[0], None, parts[1]
        elif len(parts) == 3 and parts[1] in ftype_map:
            pat, ftype_spec, ctx = parts[0], ftype_map[parts[1]], parts[2]
        else:
            continue
        if ctx == "<<none>>":
            continue
        try:
            rx = re.compile(f"^{pat}$")
        except re.error:
            continue
        rules.append((rx, ftype_spec, ctx))

rules.reverse()  # Check from last to first so first hit == last-match-wins

def lookup_ctx(rel_path, mode):
    fmt = stat.S_IFMT(mode)
    for rx, ftype_spec, ctx in rules:
        if ftype_spec is not None and ftype_spec != fmt:
            continue
        if rx.match(rel_path):
            return ctx
    return "u:object_r:system_file:s0"

labeled = 0
skipped_symlink = 0
errors = 0
import errno
def apply_one(full_path):
    global labeled, skipped_symlink, errors
    rel = full_path[len(sys_root):] or "/"
    try:
        st = os.lstat(full_path)
        ctx = lookup_ctx(rel, st.st_mode)
        os.setxattr(full_path, b"security.selinux", ctx.encode("ascii") + b"\x00", follow_symlinks=False)
        labeled += 1
    except OSError as e:
        if e.errno == errno.EOPNOTSUPP and stat.S_ISLNK(st.st_mode):
            skipped_symlink += 1
        else:
            errors += 1
            if errors <= 5:
                print(f"  [XATTR-ERR] {rel}: {e}")

apply_one(sys_root)
for dp, dns, fns in os.walk(sys_root, followlinks=False):
    for d in dns:
        apply_one(os.path.join(dp, d))
    for fn in fns:
        apply_one(os.path.join(dp, fn))

print(f"Applied security.selinux xattrs to {labeled} inodes (skipped_symlink={skipped_symlink}, errors={errors})")
if labeled == 0 or errors > 10:
    sys.exit(f"ERROR: SELinux labeling failed (labeled={labeled}, errors={errors})")
PY
  else
    echo "WARNING: merged_file_contexts missing; system.img will lack SELinux xattrs!" >&2
  fi

  # Tight safe headroom: ~5.5% over actual used MiB + 0% reserved blocks (-m 0)
  used_mb="$(sudo du -sm "${SYS_ROOT}" | awk '{print $1}')"
  size_mb=$(( (used_mb * 1055 + 999) / 1000 ))
  # Guard minimum headroom for ext4 journal + inode table
  min_mb=$(( used_mb + 224 ))
  (( size_mb < min_mb )) && size_mb="${min_mb}"

  echo "[repack:ext4] Building merged system.img: used=${used_mb} MiB, target=${size_mb} MiB (-m 0, ~5.5% headroom)"
  rm -f "${SYS_IMG}"
  truncate -s "${size_mb}M" "${SYS_IMG}"
  if ! sudo mkfs.ext4 -q -F -m 0 -L "system" -d "${SYS_ROOT}" "${SYS_IMG}"; then
    echo "[repack:ext4] Retrying with +96 MiB headroom..."
    size_mb=$(( size_mb + 96 ))
    rm -f "${SYS_IMG}"
    truncate -s "${size_mb}M" "${SYS_IMG}"
    sudo mkfs.ext4 -q -F -m 0 -L "system" -d "${SYS_ROOT}" "${SYS_IMG}"
  fi
  sudo chown "$(id -u):$(id -g)" "${SYS_IMG}"
  echo "[repack:ext4] Running e2fsck -fy..."
  e2fsck -fy "${SYS_IMG}" || true

  # Verify security.selinux xattrs actually landed inside system.img
  echo "[repack:ext4] Verifying security.selinux xattrs inside system.img..."
  for check_p in /system/bin/init /system/bin/bootstrap/linker64 /system/etc/selinux/plat_file_contexts; do
    ea_out="$(debugfs -R "ea_get ${check_p} security.selinux" "${SYS_IMG}" 2>&1 || true)"
    echo "  [EA] ${check_p}: $(echo "${ea_out}" | tr '\n' ' ')" | tee -a "${SIZE_REPORT}"
  done
  init_ea="$(debugfs -R "ea_get /system/bin/init security.selinux" "${SYS_IMG}" 2>&1 || true)"
  if ! printf '%s' "${init_ea}" | grep -q 'u:object_r:init_exec:s0'; then
    echo "ERROR: /system/bin/init missing u:object_r:init_exec:s0 xattr in system.img!" >&2
    exit 1
  fi
else
  echo "ERROR: Unsupported repack filesystem '${FS_TYPE}' (use ext4 or erofs)." >&2
  exit 1
fi

# Delete merged donor tree right after creating system.img to minimize runner disk usage
sudo rm -rf "${SYS_ROOT}"
df -h /

SYS_BYTES="$(stat -c%s "${SYS_IMG}")"
SYS_MIB=$(( (SYS_BYTES + 1048575) / 1048576 ))

# Build size breakdown summary against BOTH 5 GB decimal and 5 GiB binary limits
SUM_BEFORE="$(awk -F'\t' '{s+=$2} END {print s+0}' "${BEFORE_TSV}" 2>/dev/null || echo 0)"
SUM_AFTER="$(awk -F'\t' '{s+=$2} END {print s+0}' "${AFTER_TSV}" 2>/dev/null || echo 0)"
FREED_MB=$(( SUM_BEFORE - SUM_AFTER ))
DEC_DELTA_BYTES=$(( SYS_BYTES - DECIMAL_5GB_BYTES ))
BIN_DELTA_BYTES=$(( SYS_BYTES - BINARY_5GIB_BYTES ))

log_size ""
log_size "=== MERGED SINGLE A-ONLY SYSTEM.IMG SIZE REPORT ==="
log_size "Filesystem: ${FS_TYPE}${ACTIVE_ER_ALGO:+ (-z ${ACTIVE_ER_ALGO})}"
log_size "Donor uncompressed BEFORE debloat: ${SUM_BEFORE} MiB ($(awk -v m="${SUM_BEFORE}" 'BEGIN {printf "%.2f", m/1024}') GiB)"
log_size "Donor uncompressed AFTER debloat:  ${SUM_AFTER} MiB ($(awk -v m="${SUM_AFTER}" 'BEGIN {printf "%.2f", m/1024}') GiB)"
log_size "Total freed by debloating:           ${FREED_MB} MiB ($(awk -v m="${FREED_MB}" 'BEGIN {printf "%.2f", m/1024}') GiB)"
log_size "Merged system.img exact size:        ${SYS_BYTES} bytes (${SYS_MIB} MiB / $(awk -v b="${SYS_BYTES}" 'BEGIN {printf "%.2f", b/1073741824}') GiB / $(awk -v b="${SYS_BYTES}" 'BEGIN {printf "%.2f", b/1000000000}') GB)"

if (( SYS_BYTES <= DECIMAL_5GB_BYTES )); then
  log_size "vs Decimal 5 GB (4,768 MiB / 5,000,000,000 B): FITS with $(( (-DEC_DELTA_BYTES) / 1048576 )) MiB headroom."
else
  log_size "WARNING: EXCEEDS Decimal 5 GB (4,768 MiB / 5,000,000,000 B) by $(( (DEC_DELTA_BYTES + 1048575) / 1048576 )) MiB!"
fi

if (( SYS_BYTES <= BINARY_5GIB_BYTES && SYS_MIB <= SYSTEM_LIMIT_MB )); then
  log_size "vs Binary limit (${SYSTEM_LIMIT_MB} MiB / ${BINARY_5GIB_BYTES} B): FITS with $(( (-BIN_DELTA_BYTES) / 1048576 )) MiB headroom."
else
  log_size "ERROR: OVER Binary limit (${SYSTEM_LIMIT_MB} MiB / ${BINARY_5GIB_BYTES} B)! Aborting build."
  exit 1
fi

# vendor.img already patched (fstab.qcom, nlmsg strip, precompiled_sepolicy -c 30, 3x .sha256 sync) above before deleting SYS_ROOT.

# Pre-pack Safety Check 2: Inspect/patch base vbmeta.img AVB0 flags -> 3 (verity + verification disabled)
if [[ -f "${BASE_IMG_DIR}/vbmeta.img" ]]; then
  echo ""
  echo "=== Checking vbmeta.img AVB0 header & flags ==="
  python3 - "${BASE_IMG_DIR}/vbmeta.img" <<'PY' | tee -a "${SIZE_REPORT}"
import struct, sys

path = sys.argv[1]
with open(path, "rb") as f:
    data = bytearray(f.read())

if len(data) < 256 or data[:4] != b"AVB0":
    print(f"WARNING: vbmeta.img does not have standard AVB0 magic (len={len(data)}, magic={data[:4]!r})")
    sys.exit(0)

major, minor = struct.unpack_from(">II", data, 4)
auth_sz, aux_sz = struct.unpack_from(">QQ", data, 12)
algo_type = struct.unpack_from(">I", data, 28)[0]
flags_before = struct.unpack_from(">I", data, 120)[0]
print(f"vbmeta AVB0 v{major}.{minor}, auth_sz={auth_sz}, aux_sz={aux_sz}, algo_type={algo_type}")
print(f"vbmeta flags BEFORE: {flags_before} (0x{flags_before:x})")

if flags_before != 3:
    struct.pack_into(">I", data, 120, 3)
    with open(path, "wb") as f:
        f.write(data)
    with open(path, "rb") as f:
        verify_data = f.read(128)
    flags_after = struct.unpack_from(">I", verify_data, 120)[0]
    print(f"vbmeta flags AFTER:  {flags_after} (0x{flags_after:x}) [PATCHED: hashtree + verification disabled]")
    if flags_after != 3:
        sys.exit("ERROR: Failed to verify patched vbmeta flags=3!")
else:
    print("vbmeta flags AFTER:  3 (0x3) [ALREADY DISABLED]")
PY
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
ROM: OxygenOS 16 (${DONOR_TAG}) -> Redmi Y3 (onclite) [A-only merged ${FS_TYPE} system.img]
Base: LineageOS 23.2 (Android 16) onclite (vendor [no avb], boot [stock kernel, permissive, no avb], dtbo, vbmeta [flags=3])
Build Date (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)
Package Format: ${PACKAGE_FORMAT}
System Filesystem: ${FS_TYPE}${ACTIVE_ER_ALGO:+ (-z ${ACTIVE_ER_ALGO})}
Merged system.img: ${SYS_BYTES} bytes (${SYS_MIB} MiB) vs 4,768 MiB (5 GB decimal) / ${SYSTEM_LIMIT_MB} MiB (binary limit)
Included partitions: system, vendor, boot, dtbo, vbmeta (NO firmware/modem/bootloader)
EOF

if [[ "${PACKAGE_FORMAT}" == "datbr" ]]; then
  echo "=== Converting system.img and vendor.img to .new.dat.br ==="
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
  EDIFY_UB="${REPO_ROOT}/patches/datbr/update-binary"
  IMG2SDAT_PY="${IMG2SDAT_PY:-/tmp/img2sdat/img2sdat.py}"

  if [[ ! -f "${EDIFY_UB}" ]]; then
    echo "ERROR: Edify update-binary not found at ${EDIFY_UB}!" >&2
    exit 1
  fi
  if [[ ! -f "${IMG2SDAT_PY}" ]]; then
    echo "Cloning xpirt/img2sdat for .new.dat.br conversion..."
    git clone --depth=1 https://github.com/xpirt/img2sdat.git /tmp/img2sdat
    IMG2SDAT_PY="/tmp/img2sdat/img2sdat.py"
  fi
  # Python 3.12+ removed the stdlib `imp` module; guard top-level import in img2sdat's common.py
  IMG2SDAT_COMMON="$(dirname "${IMG2SDAT_PY}")/common.py"
  if [[ -f "${IMG2SDAT_COMMON}" ]] && grep -qE '^import imp$' "${IMG2SDAT_COMMON}"; then
    python3 - "${IMG2SDAT_COMMON}" <<'PY'
import sys
p = sys.argv[1]
with open(p, "r", encoding="utf-8") as f:
    s = f.read()
s = s.replace("import imp\n", "try:\n  import imp\nexcept ModuleNotFoundError:\n  imp = None\n", 1)
with open(p, "w", encoding="utf-8") as f:
    f.write(s)
PY
    echo "[datbr] Patched ${IMG2SDAT_COMMON} for Python 3.12+ (guarded removed 'imp' import)"
  fi

  cp -f "${EDIFY_UB}" "${STAGE_DIR}/META-INF/com/google/android/update-binary"
  chmod 0755 "${STAGE_DIR}/META-INF/com/google/android/update-binary"
  echo "[datbr] Bundled Edify update-binary ($(stat -c%s "${EDIFY_UB}") bytes)"

  UPDATER_SCRIPT="${STAGE_DIR}/META-INF/com/google/android/updater-script"
  cat > "${UPDATER_SCRIPT}" <<'EDIFY_HEAD'
ui_print("******************************************");
ui_print("  OxygenOS 16 Port for Redmi Y3 (onclite) ");
ui_print("******************************************");
EDIFY_HEAD

  for part in system vendor; do
    img="${STAGE_DIR}/images/${part}.img"
    if [[ -f "${img}" ]]; then
      echo "[datbr] Converting ${part}.img -> ${part}.new.dat.br ..."
      if file "${img}" | grep -qi "sparse"; then
        sparse_img="${img}"
      else
        sparse_img="${WORK_DIR}/${part}_sparse.img"
        img2simg "${img}" "${sparse_img}"
        rm -f "${img}"
      fi
      python3 "${IMG2SDAT_PY}" "${sparse_img}" -v 4 -p "${part}" -o "${STAGE_DIR}"
      rm -f "${sparse_img}"
      brotli -q 6 -j "${STAGE_DIR}/${part}.new.dat"
      ls -lh "${STAGE_DIR}/${part}.new.dat.br" "${STAGE_DIR}/${part}.transfer.list"
      if [[ "${part}" == "system" ]]; then
        printf '%s\n' \
          'ui_print("Flashing system...");' \
          'block_image_update("/dev/block/bootdevice/by-name/system", package_extract_file("system.transfer.list"), "system.new.dat.br", "system.patch.dat") || abort("E1001: Failed to update system image.");' >> "${UPDATER_SCRIPT}"
      else
        printf '%s\n' \
          'ui_print("Flashing vendor...");' \
          'block_image_update("/dev/block/bootdevice/by-name/vendor", package_extract_file("vendor.transfer.list"), "vendor.new.dat.br", "vendor.patch.dat") || abort("E2001: Failed to update vendor image.");' >> "${UPDATER_SCRIPT}"
      fi
    else
      echo "WARNING: ${part}.img not found for dat.br conversion!" >&2
    fi
  done

  for part in vbmeta dtbo boot; do
    img="${STAGE_DIR}/images/${part}.img"
    if [[ -f "${img}" ]]; then
      mv -f "${img}" "${STAGE_DIR}/${part}.img"
      printf 'ui_print("Flashing %s...");\n' "${part}" >> "${UPDATER_SCRIPT}"
      printf 'package_extract_file("%s.img", "/dev/block/bootdevice/by-name/%s");\n' "${part}" "${part}" >> "${UPDATER_SCRIPT}"
    fi
  done
  printf 'ui_print("Done!");\n' >> "${UPDATER_SCRIPT}"
  rmdir "${STAGE_DIR}/images" 2>/dev/null || true
else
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
ui_print " A-only merged system.img bring-up"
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

# 5. Stream each image directly to block device (safe for 3-4 GB RAM; no /tmp copy!)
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

# Also bundle a safe fastboot flasher script for raw img zips
cat > "${STAGE_DIR}/flash_fastboot.sh" <<'EOF'
#!/usr/bin/env sh
# Fastboot flasher for OxygenOS 16 (CPH2621) A-only port on Redmi 7 / Y3 (onclite / onc)
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
IMG_DIR="${SCRIPT_DIR}/images"

command -v fastboot >/dev/null 2>&1 || {
  echo "ERROR: 'fastboot' not found in PATH." >&2
  exit 1
}

[ -d "${IMG_DIR}" ] || {
  echo "ERROR: Missing images/ directory at ${IMG_DIR}." >&2
  exit 1
}

echo "Waiting for fastboot device..."
PROD="$(fastboot getvar product 2>&1 | awk -F': ' '/^product:/ {print $2; exit}' | tr -d '\r' || true)"
echo "Detected product: ${PROD:-unknown}"
case "${PROD}" in
  onclite|onc)
    ;;
  *)
    echo "ERROR: Unsupported device '${PROD:-unknown}'. Expected 'onclite' or 'onc'." >&2
    exit 1
    ;;
esac

# Flash boot LAST so an interrupted write leaves the previous boot image intact.
flash_img() {
  part="$1"
  img="${IMG_DIR}/${part}.img"
  [ -f "${img}" ] || return 0
  echo "Flashing ${part} (${img})..."
  fastboot flash "${part}" "${img}"
}

flash_img vbmeta
flash_img dtbo
flash_img vendor
flash_img system
flash_img boot

echo "========================================"
echo " Fastboot flash complete!"
echo " Tip: run 'fastboot -w' ONLY if doing a"
echo " clean flash from another ROM."
echo " Reboot with: fastboot reboot"
echo "========================================"
EOF
chmod 0755 "${STAGE_DIR}/flash_fastboot.sh"
fi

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

echo "=== Zip archive integrity listing (top-level & images/) ==="
7z l "${OUT_ZIP}" | grep -E "images/|IMAGE_SIZES|PORT_INFO|update-binary" || true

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
