#!/usr/bin/env python3
import hashlib, os, struct, sys, zipfile, zlib

def fix_and_verify(path):
    is_apk = path.endswith(".apk")
    tmp = path + ".tmp_fix"
    fixed_dex = []

    with zipfile.ZipFile(path, "r") as zin, zipfile.ZipFile(tmp, "w") as zout:
        for item in zin.infolist():
            data = bytearray(zin.read(item.filename))
            if item.filename.endswith(".dex") and len(data) >= 0x70:
                if data[:8] == b"dex\n041\x00" and struct.unpack_from("<I", data, 36)[0] == 0x70:
                    data[:8] = b"dex\n039\x00"
                    data[12:32] = hashlib.sha1(data[32:]).digest()
                    struct.pack_into("<I", data, 8, zlib.adler32(data[12:]) & 0xFFFFFFFF)
                    fixed_dex.append(item.filename)

            zi = zipfile.ZipInfo(item.filename, date_time=item.date_time)
            is_so = is_apk and item.filename.endswith(".so")
            is_jar_dex = (not is_apk) and item.filename.endswith(".dex")
            zi.compress_type = zipfile.ZIP_STORED if (is_so or is_jar_dex) else item.compress_type
            zi.external_attr = item.external_attr

            if zi.compress_type == zipfile.ZIP_STORED:
                align = 16384 if is_so else 4
                pos = zout.fp.tell()
                nlen = len(item.filename.encode("utf-8"))
                pad = (align - ((pos + 30 + nlen) % align)) % align
                zi.extra = b"\x00" * pad

            zout.writestr(zi, bytes(data))

    os.replace(tmp, path)

    # Final verification gate
    errors = []
    with zipfile.ZipFile(path, "r") as z, open(path, "rb") as f:
        bad = z.testzip()
        if bad is not None:
            errors.append(f"corrupt zip entry: {bad}")
        for i in z.infolist():
            f.seek(i.header_offset)
            h = f.read(30)
            off = i.header_offset + 30 + int.from_bytes(h[26:28], "little") + int.from_bytes(h[28:30], "little")

            if i.filename.endswith(".dex"):
                d = z.read(i.filename)
                if d[:8] == b"dex\n041\x00" and struct.unpack_from("<I", d, 36)[0] == 0x70:
                    errors.append(f"{i.filename}: still dex 041 with 0x70 header")
                if struct.unpack_from("<I", d, 8)[0] != (zlib.adler32(d[12:]) & 0xFFFFFFFF):
                    errors.append(f"{i.filename}: bad adler32")
                if d[12:32] != hashlib.sha1(d[32:]).digest():
                    errors.append(f"{i.filename}: bad sha1")
                if (not is_apk) and (i.compress_type != 0 or off % 4 != 0):
                    errors.append(f"{i.filename}: jar dex not stored/4-byte aligned (comp={i.compress_type}, off={off})")

            if is_apk and i.filename.endswith(".so"):
                if i.compress_type != 0 or off % 4096 != 0:
                    errors.append(f"{i.filename}: .so not stored/page-aligned (comp={i.compress_type}, off={off})")

    if errors:
        print(f"FAIL [{os.path.basename(path)}]: " + "; ".join(errors), file=sys.stderr)
        sys.exit(1)
    print(f"PASS [{os.path.basename(path)}]: fixed_dex={fixed_dex}")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit("Usage: fix_and_verify_dex_zip.py <archive.jar|archive.apk> [...]")
    for p in sys.argv[1:]:
        fix_and_verify(p)
