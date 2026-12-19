# Patches

Place targeted, boot-log-driven fixes here so `scripts/04_patch.sh` merges them into the donor trees automatically during CI builds.

## Supported Layouts
- `patches/init_fragments/*.rc` — Copied into `system/etc/init/` (or `system/system/etc/init/`).
- `patches/<partition>/<path>` — Merged into `donor_fs/<partition>/<path>` (e.g., `patches/system_ext/framework/services.jar`, `patches/system/lib64/libshim_*.so`, `patches/my_product/etc/permissions/*.xml`).

## Rules
- Never commit proprietary/copyrighted stock firmware dumps unless it is a minimal, documented patch/shim required for bring-up.
- Document which `logcat`, `dmesg`, or `/sys/fs/pstore` crash triggered each file added here.
