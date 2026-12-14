#!/usr/bin/env python3
"""Put a patched classes5.dex back into an APK, keeping every other entry byte for byte.

Copies each zip entry with its original compression method and metadata, so only
classes5.dex changes (resources, manifest and the other dex files stay untouched).

Usage:
    python repack.py --base base.apk --dex classes5.dex --out base-patched.apk
"""

import argparse
import os
import sys
import zipfile

DEX = "classes5.dex"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--base", required=True, help="the original APK")
    parser.add_argument("--dex", required=True, help="the patched classes5.dex")
    parser.add_argument("--out", required=True, help="the APK to write")
    args = parser.parse_args()

    with open(args.dex, "rb") as f:
        new_dex = f.read()
    print("new %s: %d bytes" % (DEX, len(new_dex)))

    tmp = args.out + ".tmp"
    with zipfile.ZipFile(args.base, "r") as zin, zipfile.ZipFile(tmp, "w") as zout:
        names = [item.filename for item in zin.infolist()]
        if DEX not in names:
            print("error: %s has no %s" % (args.base, DEX), file=sys.stderr)
            return 1
        for item in zin.infolist():
            data = new_dex if item.filename == DEX else zin.read(item.filename)
            info = zipfile.ZipInfo(item.filename, date_time=item.date_time)
            info.compress_type = item.compress_type
            info.external_attr = item.external_attr
            info.internal_attr = item.internal_attr
            info.create_system = item.create_system
            info.comment = item.comment
            zout.writestr(info, data)
    os.replace(tmp, args.out)
    print("written: %s (%d bytes)" % (args.out, os.path.getsize(args.out)))
    with zipfile.ZipFile(args.out) as z:
        print("testzip:", z.testzip())
    return 0


if __name__ == "__main__":
    sys.exit(main())
