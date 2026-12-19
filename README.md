# OxygenOS 16 (`CPH2619`) Port Pipeline for Redmi Y3 (`onclite`)

Cloud-based donor + base ROM porting pipeline running entirely on free **GitHub Actions (`ubuntu-latest`)** runners — no local PC or heavy storage required.

## Configuration Summary
- **Target Device:** Redmi Y3 (`onclite`) — Snapdragon 632 (`msm8953`), Adreno 506, `arm64-v8a`, `720 x 1520` (`320 DPI`), IPS LCD, rear capacitive FP, 3.5 mm jack, 3–4 GB LPDDR3 RAM, 32–64 GB eMMC 5.1.
- **Base ROM (Android 16):** **LineageOS 23.2 (`2026-09-29` | STABLE 3)** for `onclite` from [LineageOS-onc/android Releases](https://github.com/LineageOS-onc/android/releases/tag/2026-09-29) — `lineage-23.2-20260929-HADADRELEASE-onclite.zip` (`1,356,429,958` bytes / ~1.26 GB, SHA-256 `75d45e2dd373800424c34ab0b3f1d56c0dfad4ca71af0d2c0387a8f7e984b6f2`), supplying working `vendor`, `odm`, `boot`, `dtbo`, and kernel 4.19. Do **not** use LineageOS 24.0 (Android 17).
- **Donor ROM (Android 16 / OxygenOS 16):** OnePlus Nord CE4 Lite 5G (`CPH2619`, India) — `CPH2619_16.0.5.1301(EX01)`, ~7.0 GB (`7,521,134,223` bytes), MD5 `931229efec9803f519cd30981566e5cb`.
- **Cloud Storage:** Blomp S3 via `rclone` (`blomp:$BLOMP_BUCKET/roms/CPH2619_OOS16.zip`).

> No proprietary firmware blobs, tokens, or temporary Oplus `downloadCheck` URLs are committed to this repository.

## Required GitHub Secrets
Configure under **Settings → Secrets and variables → Actions**:
| Secret | Required For | Purpose |
| --- | --- | --- |
| `BLOMP_ACCESS_KEY` | Both workflows | Blomp S3 access key |
| `BLOMP_SECRET_KEY` | Both workflows | Blomp S3 secret key |
| `BLOMP_BUCKET` | Both workflows | Blomp S3 bucket name |
| `GOFILE_TOKEN` | Optional (`gofile`) | Authenticated Gofile account uploads |
| `PIXELDRAIN_API_KEY` | Required for `pixeldrain` | Pixeldrain API upload auth |

## Workflows
### 1. Mirror Donor OTA to Blomp (`.github/workflows/mirror-to-blomp.yml`)
Trigger manually via **Actions → Mirror Donor OTA to Blomp S3 → Run workflow**:
- `donor_url`: Fresh Oplus `downloadCheck` URL (downloaded via `nirupha/oplus-ota`).
- `expected_md5`: Defaults to `931229efec9803f519cd30981566e5cb`.
- `remote_filename`: Defaults to `CPH2619_OOS16.zip` (uploaded to `blomp:$BLOMP_BUCKET/roms/<filename>`).

### 2. Port OxygenOS 16 (`.github/workflows/port-oxygenos16.yml`)
Trigger manually via **Actions → Port OxygenOS 16 (CPH2619) to Redmi Y3 (onclite) → Run workflow**:
- `donor_path`: Defaults to `roms/CPH2619_OOS16.zip`.
- `base_url`: Direct URL to **LineageOS 23.2 (Android 16)** `onclite` zip (defaults to `lineage-23.2-20260929-HADADRELEASE-onclite.zip`).
- `upload_target`: `gofile` (default), `pixeldrain`, or `split_release` (`<1.8 GB` chunks on GitHub Releases).
- `repack_fs`: `ext4` (default, safest for kernel 4.19) or `erofs`.

To reassemble a `split_release` download:
```bash
cat OOS16_CPH2619_onclite_*.zip.part* > OOS16_CPH2619_onclite.zip
sha256sum -c SHA256SUMS.txt
```

## Key `CPH2619` → `onclite` Port Rules
- **Shared Qualcomm/Adreno stack:** No MediaTek prop stripping rules are applied.
- **Display scaling:** Enforces `ro.sf.lcd_density=320` across `system`, `system_ext`, and `my_product` and strips AOD packages/overlays.
- **Fingerprint:** Disables/removes optical UDFPS flags, overlays, and init hooks so LineageOS 23.2 `vendor` handles the rear capacitive sensor.
- **RAM tuning:** Keeps `ro.config.low_ram=false` (avoids OxygenOS UI breakage) while stripping heavy AI/telemetry/preload packages via `configs/debloat_lists/safe_strip.txt`.
- **SELinux:** Configures initial permissive bring-up markers (`ro.boot.selinux=permissive` + `99_onclite_debug.rc`). Also verify `androidboot.selinux=permissive` is set in your base `boot.img` kernel cmdline during early debugging.

## Iterating on Bootloop Logs
1. Grab logs from recovery or early ADB:
   ```bash
   adb logcat -b all -d > logcat.txt
   adb shell dmesg > dmesg.txt
   adb pull /sys/fs/pstore/ pstore/
   ```
2. Inspect `debloat_report.txt` and `patch_report.txt` inside the output zip.
3. Update `configs/debloat_lists/safe_strip.txt` with verified exact package names (replacing `# VERIFY:` placeholders).
4. Drop targeted `.jar`/smali fixes, `.so` shims, and `init_fragments/*.rc` into `patches/`, and RRO APKs into `overlays/`, then re-run `port-oxygenos16.yml`.
