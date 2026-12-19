# Overlays (RRO)

Place Runtime Resource Overlay (`.apk`) files here so `scripts/04_patch.sh` installs them into the donor image automatically.

## Supported Layouts
- `overlays/*.apk` — Installed into `product/overlay/` (or `system_ext/overlay/` if `product/overlay/` does not exist).
- `overlays/<partition>/*.apk` — Merged into `donor_fs/<partition>/overlay/`.

## Planned Overlay Targets for `onclite`
- Display geometry: `720 x 1520` IPS LCD, `320 DPI`, waterdrop notch cutout dimensions, rounded corners.
- Fingerprint: rear capacitive sensor layout (no UDFPS icon/animation).
- Audio: 3.5 mm headphone jack and speaker routing parity with LineageOS 23.2 `vendor`.
- Brightness curve & auto-brightness calibration for the IPS panel.
