"""Audit 64-bit native PT_LOAD alignment in an Android APK, including dependencies."""
import argparse
import struct
import zipfile

PAGE_SIZE = 16384
ABIS = ('arm64-v8a', 'x86_64')


def load_alignments(data):
    if len(data) < 64 or data[:4] != b'\x7fELF' or data[4] != 2 or data[5] != 1:
        raise ValueError('expected a little-endian ELF64 file')
    phoff = struct.unpack_from('<Q', data, 32)[0]
    entry_size, count = struct.unpack_from('<HH', data, 54)
    if entry_size < 56 or count == 0 or phoff + entry_size * count > len(data):
        raise ValueError('invalid program-header table')
    loads = []
    for i in range(count):
        pos = phoff + entry_size * i
        kind = struct.unpack_from('<I', data, pos)[0]
        if kind == 1:  # PT_LOAD
            offset, vaddr = struct.unpack_from('<QQ', data, pos + 8)
            align = struct.unpack_from('<Q', data, pos + 48)[0]
            loads.append((offset, vaddr, align))
    if not loads:
        raise ValueError('ELF contains no PT_LOAD segments')
    return loads


def audit_apk(path):
    errors = []
    count = 0
    with zipfile.ZipFile(path) as apk:
        for entry in apk.infolist():
            parts = entry.filename.split('/')
            if len(parts) != 3 or parts[0] != 'lib' or parts[1] not in ABIS or not parts[2].endswith('.so'):
                continue
            count += 1
            try:
                loads = load_alignments(apk.read(entry))
                for offset, vaddr, align in loads:
                    if align < PAGE_SIZE or align & (align - 1) or offset % PAGE_SIZE != vaddr % PAGE_SIZE:
                        errors.append(f'{entry.filename}: offset={offset:#x} vaddr={vaddr:#x} align={align:#x}')
            except (ValueError, struct.error) as error:
                errors.append(f'{entry.filename}: {error}')
    if count == 0:
        errors.append('No 64-bit shared libraries found')
    return count, errors


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('apks', nargs='+')
    args = parser.parse_args()
    failed = False
    for apk in args.apks:
        count, errors = audit_apk(apk)
        print(f'{apk}: {count} bibliotecas ELF64 comprobadas', flush=True)
        for error in errors:
            print(f'::error::{error}', flush=True)
        failed |= bool(errors)
    if failed:
        raise SystemExit(1)


if __name__ == '__main__':
    main()
