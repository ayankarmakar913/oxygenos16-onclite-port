#!/usr/bin/env bash
# 04e_patch_apks_smali.sh — Deterministic native smali patcher for OxygenOS 16 on onclite.
#
# Runs in two phases (enabled by default; set ONCLITE_SMALI_PATCH_ENABLE=0 to skip):
#   Phase 1 — APK signature-verification bypass (CorePatch-style) in services.jar / framework.jar:
#     - SigningDetails.checkCapability / checkCapabilityRecover / hasCommonAncestor -> true
#       (required so re-signed SystemUI.apk receives INTERACT_ACROSS_USERS_FULL & signature perms)
#     - ReconcilePackageUtils.ALLOW_NON_PRELOADS_SYSTEM_SHAREDUIDS -> true
#       (prevents INSTALL_PARSE_FAILED_BAD_SHARED_USER_ID for non-preload sharedUserId apps like Termux)
#     - ApkSignatureVerifier.getMinimumSignatureSchemeVersionForTargetSdk -> 1
#     - PackageManagerServiceUtils.compareSignatures -> 0 (SIGNATURE_MATCH)
#     - PackageManagerServiceUtils.matchSignaturesCompat / matchSignaturesRecover -> true
#   Phase 2 — All 4 HookEntry.java hooks ported natively into donor APKs:
#     1. Battery.apk       (com.oplus.battery)    -> Lo7/j;->M0()V = return-void (80% popup)
#     2. SystemUI.apk      (com.android.systemui) -> OplusAddBatteryStatus (charging bolt)
#     3. UXDesign.apk      (com.oplus.uxdesign)   -> Landroidx/appcompat/app/i;->a(Ljava/lang/Object;)V = return-void
#     4. OplusLauncher.apk (com.android.launcher) -> OplusMBAStartActivityHelper.checkAppAvailable + KillAppWrapper.clearAllTasksExcept
#
# If ONCLITE_SIGN_KEYSTORE is unset, a temporary build-time keystore is auto-generated via keytool.
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <donor_fs_dir>" >&2
  exit 1
fi

DONOR_FS_DIR="$1"

if [[ "${ONCLITE_SMALI_PATCH_ENABLE:-1}" == "0" ]]; then
  echo "  [SMALI] Skipping native smali patches (ONCLITE_SMALI_PATCH_ENABLE=0)."
  exit 0
fi

for tool in baksmali smali zipalign apksigner keytool unzip zip python3; do
  if ! command -v "${tool}" >/dev/null 2>&1; then
    echo "  [SMALI] WARNING: Missing required tool '${tool}' — skipping native smali patches." >&2
    exit 0
  fi
done

AUTO_KS_DIR=""
cleanup_ks() {
  if [[ -n "${AUTO_KS_DIR}" && -d "${AUTO_KS_DIR}" ]]; then
    rm -rf "${AUTO_KS_DIR}"
  fi
}
trap cleanup_ks EXIT

SIGN_ALIAS="${ONCLITE_SIGN_ALIAS:-onclite}"
SIGN_PASS="${ONCLITE_SIGN_PASS:-onclite123}"
SIGN_KEY_PASS="${ONCLITE_SIGN_KEY_PASS:-${SIGN_PASS}}"
KEYSTORE="${ONCLITE_SIGN_KEYSTORE:-}"

if [[ -z "${KEYSTORE}" || ! -f "${KEYSTORE}" ]]; then
  AUTO_KS_DIR="$(mktemp -d)"
  KEYSTORE="${AUTO_KS_DIR}/onclite_build.jks"
  keytool -genkeypair -noprompt \
    -keystore "${KEYSTORE}" \
    -alias "${SIGN_ALIAS}" \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass "${SIGN_PASS}" -keypass "${SIGN_KEY_PASS}" \
    -dname "CN=onclite-oos16,OU=Port,O=onclite,C=US" >/dev/null 2>&1
  echo "  [SMALI] Generated build-time signing keystore (alias=${SIGN_ALIAS})"
fi

find_file() {
  local name="$1"
  find "${DONOR_FS_DIR}" -type f -name "${name}" 2>/dev/null | head -n 1
}

clean_oat_for() {
  local target_path="$1"
  local dir base
  dir="$(dirname "${target_path}")"
  base="$(basename "${target_path}")"
  base="${base%.*}"
  rm -rf "${dir}/oat"
  if [[ -d "${dir}/../oat" ]]; then
    find "${dir}/../oat" -type f \( -name "${base}.odex" -o -name "${base}.vdex" -o -name "${base}.art" \) -delete 2>/dev/null || true
  fi
}

inspect_dex() {
  local jar_path="$1"
  local label="$2"
  python3 - "$jar_path" "$label" <<'INSPECT_PY'
import sys, zipfile
p, label = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(p) as z, open(p, "rb") as f:
    for i in z.infolist():
        if i.filename.endswith(".dex"):
            f.seek(i.header_offset)
            h = f.read(30)
            off = i.header_offset + 30 + int.from_bytes(h[26:28], "little") + int.from_bytes(h[28:30], "little")
            f.seek(off)
            print(f"  [DEX:{label}] {i.filename:14} off={off} align4={off % 4 == 0} comp={i.compress_type} magic={f.read(8)}")
INSPECT_PY
}

repack_jar() {
  local jar_path="$1"
  local work_dir="$2"
  local updated="${work_dir}/updated.jar"
  local aligned="${work_dir}/aligned.jar"
  local dir base
  dir="$(dirname "${jar_path}")"
  base="$(basename "${jar_path}")"

  cp -f "${jar_path}" "${updated}"
  # smali 3.0.9 (-a 35) can stamp dex 041 on a 0x70-byte header; downgrade to 039 and fix checksums
  python3 - "${work_dir}" <<'FIX_DEX_PY'
import glob, hashlib, os, struct, zlib
work_dir = os.sys.argv[1]
for p in sorted(glob.glob(os.path.join(work_dir, "classes*.dex"))):
    with open(p, "rb") as f:
        d = bytearray(f.read())
    if len(d) >= 0x70 and d[:8] == b"dex\n041\x00" and struct.unpack_from("<I", d, 36)[0] == 0x70:
        d[:8] = b"dex\n039\x00"
        d[12:32] = hashlib.sha1(d[32:]).digest()
        struct.pack_into("<I", d, 8, zlib.adler32(d[12:]) & 0xFFFFFFFF)
        with open(p, "wb") as f:
            f.write(d)
FIX_DEX_PY
  (cd "${work_dir}" && zip -q -0 -X -u "${updated}" classes*.dex)
  python3 "$(dirname "$0")/fix_and_verify_dex_zip.py" "${updated}"
  zipalign -f 4 "${updated}" "${aligned}"
  zipalign -c 4 "${aligned}"
  cp -f "${aligned}" "${jar_path}"
  chmod 0644 "${jar_path}"
  rm -f "${jar_path}.fsv_meta"
  clean_oat_for "${jar_path}"

  if [[ "${base}" == "framework.jar" ]]; then
    rm -f "${dir}"/arm64/boot*.{art,oat,vdex,fsv_meta}           "${dir}"/arm/boot*.{art,oat,vdex,fsv_meta}           "${dir}"/boot*.{art,oat,vdex,fsv_meta}
  fi
}

repack_and_sign_apk() {
  local apk_path="$1"
  local work_dir="$2"
  local unsigned="${work_dir}/unsigned.apk"
  local aligned="${work_dir}/aligned.apk"

  cp -f "${apk_path}" "${unsigned}"
  # smali 3.0.9 (-a 35) can stamp dex 041 on a 0x70-byte header; downgrade to 039 and fix checksums
  python3 - "${work_dir}" <<'FIX_DEX_PY'
import glob, hashlib, os, struct, zlib
work_dir = os.sys.argv[1]
for p in sorted(glob.glob(os.path.join(work_dir, "classes*.dex"))):
    with open(p, "rb") as f:
        d = bytearray(f.read())
    if len(d) >= 0x70 and d[:8] == b"dex\n041\x00" and struct.unpack_from("<I", d, 36)[0] == 0x70:
        d[:8] = b"dex\n039\x00"
        d[12:32] = hashlib.sha1(d[32:]).digest()
        struct.pack_into("<I", d, 8, zlib.adler32(d[12:]) & 0xFFFFFFFF)
        with open(p, "wb") as f:
            f.write(d)
FIX_DEX_PY
  (cd "${work_dir}" && zip -q -0 -u "${unsigned}" classes*.dex)
  python3 "$(dirname "$0")/fix_and_verify_dex_zip.py" "${unsigned}"
  zipalign -f -p 4 "${unsigned}" "${aligned}"
  apksigner sign \
    --ks "${KEYSTORE}" \
    --ks-key-alias "${SIGN_ALIAS}" \
    --ks-pass "pass:${SIGN_PASS}" \
    --key-pass "pass:${SIGN_KEY_PASS}" \
    --v1-signing-enabled true \
    --v2-signing-enabled true \
    --v3-signing-enabled true \
    "${aligned}"
  cp -f "${aligned}" "${apk_path}"
  chmod 0644 "${apk_path}"
  clean_oat_for "${apk_path}"
}

patch_target() {
  local file_name="$1"
  local patch_id="$2"
  local kind="$3" # jar | apk
  local target_path
  target_path="$(find_file "${file_name}")"
  if [[ -z "${target_path}" ]]; then
    echo "  [SMALI] ${file_name} not found in ${DONOR_FS_DIR} — skipping."
    return 0
  fi

  local tmp
  tmp="$(mktemp -d)"
  [[ "${kind}" == "jar" ]] && inspect_dex "${target_path}" "${file_name}:before"
  unzip -q -o "${target_path}" "classes*.dex" -d "${tmp}"

  local modified=0
  for dex in "${tmp}"/classes*.dex; do
    [[ -f "${dex}" ]] || continue
    local dname
    dname="$(basename "${dex}" .dex)"
    local smali_dir="${tmp}/smali_${dname}"
    baksmali d -a 35 "${dex}" -o "${smali_dir}"
    if python3 - "${patch_id}" "${smali_dir}" "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)" <<'PY'
import os, re, shutil, sys

patch_id, root, repo_root = sys.argv[1], sys.argv[2], sys.argv[3]
changed = False

def read_text(p):
    with open(p, "r", encoding="utf-8") as f:
        return f.read()

def write_text(p, s):
    with open(p, "w", encoding="utf-8") as f:
        f.write(s)

def replace_method_body(src, sig_re, new_body):
    pat = re.compile(r"(^\.method [^\n]*" + sig_re + r"\n)(.*?)(^\.end method$)", re.M | re.S)
    m = pat.search(src)
    if not m:
        return src, False
    return src[:m.start(2)] + new_body + src[m.end(2):], True

def replace_all_methods(rel_path, specs):
    global changed
    p = os.path.join(root, *rel_path.split("/"))
    if not os.path.isfile(p):
        return
    s = read_text(p)
    orig = s
    for sig_re, body in specs:
        s2, ok = replace_method_body(s, sig_re, body)
        if ok and s2 != s:
            s = s2
    if s != orig:
        write_text(p, s)
        changed = True

RET_TRUE = "    .registers 6\n    const/4 v0, 0x1\n    return v0\n"
RET_ZERO = "    .registers 6\n    const/4 v0, 0x0\n    return v0\n"
RET_ONE_INT = "    .registers 4\n    const/4 v0, 0x1\n    return v0\n"

if patch_id == "sigbypass":
    # Restore SigningDetails stubs so re-signed system APKs (SystemUI.apk, etc.) keep
    # signature-level permissions like INTERACT_ACROSS_USERS_FULL.
    replace_all_methods("android/content/pm/SigningDetails.smali", [
        (r"checkCapability\(Landroid/content/pm/SigningDetails;I\)Z", RET_TRUE),
        (r"checkCapabilityRecover\(Landroid/content/pm/SigningDetails;I\)Z", RET_TRUE),
        (r"hasCommonAncestor\(Landroid/content/pm/SigningDetails;\)Z", RET_TRUE),
    ])
    # Pair with ALLOW_NON_PRELOADS_SYSTEM_SHAREDUIDS = true in ReconcilePackageUtils.<clinit>()
    # so non-preload apps with android:sharedUserId (e.g. Termux) are not rejected.
    rpu_path = os.path.join(root, "com", "android", "server", "pm", "ReconcilePackageUtils.smali")
    if os.path.isfile(rpu_path):
        rpu_src = read_text(rpu_path)
        rpu_pat = re.compile(
            r"(const/4\s+([vp]\d+),\s*)0x0(\s*\n\s*sput-boolean\s+\2,\s*Lcom/android/server/pm/ReconcilePackageUtils;->ALLOW_NON_PRELOADS_SYSTEM_SHAREDUIDS:Z)"
        )
        rpu_new, n_sub = rpu_pat.subn(r"\g<1>0x1\g<3>", rpu_src)
        if n_sub == 0:
            # Handle case where ALLOW_NON_PRELOADS_SYSTEM_SHAREDUIDS is initialized in <clinit> differently
            clinit_pat = re.compile(r"(^\.method [^\n]*constructor <clinit>\(\)V\n.*?)(^\s*return-void\s*\n^\.end method$)", re.M | re.S)
            if "ALLOW_NON_PRELOADS_SYSTEM_SHAREDUIDS:Z" in rpu_src and clinit_pat.search(rpu_src):
                rpu_new = clinit_pat.sub(
                    r"\g<1>    const/4 v0, 0x1\n    sput-boolean v0, Lcom/android/server/pm/ReconcilePackageUtils;->ALLOW_NON_PRELOADS_SYSTEM_SHAREDUIDS:Z\n\g<2>",
                    rpu_src,
                    count=1,
                )
                n_sub = 1
        if n_sub > 0 and rpu_new != rpu_src:
            write_text(rpu_path, rpu_new)
            changed = True
            print("    [RPU] Set ReconcilePackageUtils.ALLOW_NON_PRELOADS_SYSTEM_SHAREDUIDS = true")
    replace_all_methods("android/util/apk/ApkSignatureVerifier.smali", [
        (r"getMinimumSignatureSchemeVersionForTargetSdk\(I\)I", RET_ONE_INT),
    ])
    replace_all_methods("com/android/server/pm/PackageManagerServiceUtils.smali", [
        (r"compareSignatures\(Landroid/content/pm/SigningDetails;Landroid/content/pm/SigningDetails;\)I", RET_ZERO),
        (r"compareSignatures\(\[Landroid/content/pm/Signature;\[Landroid/content/pm/Signature;\)I", RET_ZERO),
        (r"matchSignaturesCompat\(Ljava/lang/String;Lcom/android/server/pm/PackageSignatures;Landroid/content/pm/SigningDetails;\)Z", RET_TRUE),
        (r"matchSignaturesRecover\(Ljava/lang/String;Landroid/content/pm/SigningDetails;Landroid/content/pm/SigningDetails;I\)Z", RET_TRUE),
    ])

elif patch_id == "battery":
    replace_all_methods("o7/j.smali", [
        (r"M0\(\)V", "    .registers 1\n    return-void\n"),
    ])

elif patch_id == "uxdesign":
    replace_all_methods("androidx/appcompat/app/i.smali", [
        (r"static [^\n]*\ba\(Ljava/lang/Object;\)V", "    .registers 1\n    return-void\n"),
    ])

elif patch_id == "systemui":
    p = os.path.join(root, "com", "android", "systemui", "common", "charge", "OplusAddBatteryStatus.smali")
    if os.path.isfile(p):
        s = read_text(p)
        hook_ret = (
            "    .registers 3\n"
            "    iget v0, p0, Lcom/android/systemui/common/charge/OplusAddBatteryStatus;->plugged:I\n"
            "    if-eqz v0, :orig\n"
            "    iget v0, p0, Lcom/android/systemui/common/charge/OplusAddBatteryStatus;->status:I\n"
            "    const/4 v1, 0x2\n"
            "    if-ne v0, v1, :orig\n"
            "    const/4 v0, 0x1\n"
            "    return v0\n"
            "    :orig\n"
            "    iget-boolean v0, p0, Lcom/android/systemui/common/charge/OplusAddBatteryStatus;->batteryCharging:Z\n"
            "    return v0\n"
        )
        s2, ok = replace_method_body(s, r"getBatteryCharging\(\)Z", hook_ret)
        if ok and s2 != s:
            write_text(p, s2)
            s = s2
            changed = True
        pat = re.compile(r"(^\.method [^\n]*updateIntent\(ILandroid/content/Intent;\)V\n)(.*?)(    return-void\n\.end method$)", re.M | re.S)
        m = pat.search(s)
        if m and "onclite_charging_fix" not in m.group(2):
            inject = (
                "    # onclite_charging_fix\n"
                "    iget v0, p0, Lcom/android/systemui/common/charge/OplusAddBatteryStatus;->plugged:I\n"
                "    if-eqz v0, :onclite_chg_done\n"
                "    iget v0, p0, Lcom/android/systemui/common/charge/OplusAddBatteryStatus;->status:I\n"
                "    const/4 v1, 0x2\n"
                "    if-ne v0, v1, :onclite_chg_done\n"
                "    const/4 v0, 0x1\n"
                "    iput-boolean v0, p0, Lcom/android/systemui/common/charge/OplusAddBatteryStatus;->batteryCharging:Z\n"
                "    :onclite_chg_done\n"
            )
            s3 = s[:m.start(3)] + inject + s[m.start(3):]
            write_text(p, s3)
            changed = True

elif patch_id == "launcher":
    p_mba = os.path.join(root, "com", "android", "launcher3", "util", "OplusMBAStartActivityHelper.smali")
    if os.path.isfile(p_mba):
        s = read_text(p_mba)
        pat = re.compile(r"(^\.method [^\n]*checkAppAvailable\(Landroid/content/Context;Ljava/lang/String;\)Z\n)(    \.registers \d+\n|    \.locals \d+\n)", re.M)
        m = pat.search(s)
        if m and "onclite_athena_bypass" not in s:
            inject = (
                "    # onclite_athena_bypass\n"
                "    const-string v0, \"com.oplus.athena\"\n"
                "    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z\n"
                "    move-result v0\n"
                "    if-eqz v0, :onclite_mba_orig\n"
                "    const/4 v0, 0x1\n"
                "    return v0\n"
                "    :onclite_mba_orig\n"
            )
            s2 = s[:m.end(2)] + inject + s[m.end(2):]
            write_text(p_mba, s2)
            changed = True
    replace_all_methods("com/oplus/quickstep/memory/KillAppWrapper.smali", [
        (r"clearAllTasksExcept\(Landroid/content/Context;Ljava/lang/String;\[Lcom/android/systemui/shared/recents/model/Task;\)V",
         "    .registers 6\n"
         "    invoke-static {}, Lcom/android/systemui/shared/system/ActivityManagerWrapper;->getInstance()Lcom/android/systemui/shared/system/ActivityManagerWrapper;\n"
         "    move-result-object v0\n"
         "    if-eqz v0, :done\n"
         "    invoke-virtual {v0}, Lcom/android/systemui/shared/system/ActivityManagerWrapper;->removeAllRecentTasks()V\n"
         "    :done\n"
         "    return-void\n"),
    ])

elif patch_id in ("softrpmb_settings", "softrpmb_safecenter"):
    soft_dir = os.path.join(repo_root, "patches", "soft_rpmb", "smali")
    dst_dir = os.path.join(root, "com", "oplus", "settings", "privacy", "sdk")
    if patch_id == "softrpmb_settings":
        rc_rel = "com/oplus/settings/privacy/sdk/RpmbChannel.smali"
    else:
        rc_rel = "com/oplus/safecenter/privacy/sdk/RpmbChannel.smali"
    rc_path = os.path.join(root, *rc_rel.split("/"))
    if os.path.isfile(rc_path) and os.path.isdir(soft_dir):
        os.makedirs(dst_dir, exist_ok=True)
        for fn in os.listdir(soft_dir):
            if fn.endswith(".smali"):
                shutil.copy2(os.path.join(soft_dir, fn), os.path.join(dst_dir, fn))
        replace_all_methods(rc_rel, [
            (r"processCmdV2\(\[B\)\[B",
             "    .registers 3\n"
             "    invoke-static {p1}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->processCmdV2([B)[B\n"
             "    move-result-object p0\n"
             "    return-object p0\n"),
        ])
    if patch_id == "softrpmb_safecenter":
        # SafeCenter also calls CryptoEngManager.cryptoEngCommand() directly inside
        # PrivacyPasswordUtils.checkPassword() and m1/d.smali (SystemChannel.e()).
        ppu_path = os.path.join(root, "com", "oplus", "safecenter", "privacy", "sdk", "PrivacyPasswordUtils.smali")
        if os.path.isfile(ppu_path):
            s = read_text(ppu_path)
            target_call = (
                "    invoke-static {}, Lcom/oplus/hardware/cryptoeng/CryptoEngManager;->getInstance()Lcom/oplus/hardware/cryptoeng/CryptoEngManager;\n\n"
                "    move-result-object p1\n\n"
                "    invoke-virtual {p1, p0}, Lcom/oplus/hardware/cryptoeng/CryptoEngManager;->cryptoEngCommand([B)[B\n\n"
                "    move-result-object p0"
            )
            repl_call = (
                "    invoke-static {p0}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->processCmdV2([B)[B\n\n"
                "    move-result-object p0"
            )
            if target_call in s:
                write_text(ppu_path, s.replace(target_call, repl_call, 1))
                changed = True
        replace_all_methods("m1/d.smali", [
            (r"e\(\[B\)\[B",
             "    .registers 3\n"
             "    invoke-static {p1}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->processCmdV2([B)[B\n"
             "    move-result-object p0\n"
             "    return-object p0\n"),
        ])

elif patch_id == "fileencryption_face":
    # onclite has no Face service; OplusFaceManager.hasEnrolledTemplates()/hasEnrolledPalms()
    # throws NullPointerException inside Private Safe (com.oplus.encryption).
    replace_all_methods("v9/a.smali", [
        (r"static final c\(Landroid/content/Context;\)Z", "    .registers 2\n    const/4 v0, 0x0\n    return v0\n"),
        (r"static final e\(Landroid/content/Context;\)Z", "    .registers 2\n    const/4 v0, 0x0\n    return v0\n"),
    ])

sys.exit(0 if changed else 1)
PY
    then
      smali a -a 35 "${smali_dir}" -o "${dex}"
      modified=1
      echo "  [SMALI] Patched ${file_name} (${dname}.dex, rule=${patch_id})"
    fi
  done

  if [[ "${modified}" -eq 1 ]]; then
    if [[ "${kind}" == "jar" ]]; then
      repack_jar "${target_path}" "${tmp}"
      inspect_dex "${target_path}" "${file_name}:after"
      echo "  [SMALI] Repacked ${target_path#"${DONOR_FS_DIR}/"} (0644, oat cleared)"
    else
      repack_and_sign_apk "${target_path}" "${tmp}"
      echo "  [SMALI] Repacked & signed ${target_path#"${DONOR_FS_DIR}/"} (0644, oat cleared)"
    fi
  else
    echo "  [SMALI] No matching methods found in ${file_name} (rule=${patch_id}) — left untouched."
  fi
  rm -rf "${tmp}"
}

# Phase 1: APK signature verification bypass (must run before re-signing platform APKs)
patch_target "services.jar" "sigbypass" "jar"
patch_target "framework.jar" "sigbypass" "jar"

# Phase 2: All 4 HookEntry.java hooks ported natively
patch_target "Battery.apk" "battery" "apk"
patch_target "SystemUI.apk" "systemui" "apk"
patch_target "UXDesign.apk" "uxdesign" "apk"
patch_target "OplusLauncher.apk" "launcher" "apk"

# Phase 3: Privacy Password (SoftRpmb) & Private Safe (OplusFaceManager NPE) fixes
# Note: SoftRpmb is software-emulated SHA-256 storage in /data/data/com.android.settings/files/soft_rpmb.properties
# (shared by com.android.settings and com.oplus.safecenter under android.uid.system/1000).
patch_target "Settings.apk" "softrpmb_settings" "apk"
patch_target "SafeCenter.apk" "softrpmb_safecenter" "apk"
patch_target "FileEncryption.apk" "fileencryption_face" "apk"
