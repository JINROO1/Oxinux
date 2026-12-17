import struct
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from check_elf_16k import audit_apk, load_alignments


def elf(align=16384, offset=0, vaddr=0):
    data = bytearray(120)
    data[:6] = b'\x7fELF\x02\x01'
    struct.pack_into('<Q', data, 32, 64)
    struct.pack_into('<HH', data, 54, 56, 1)
    struct.pack_into('<I', data, 64, 1)
    struct.pack_into('<QQ', data, 72, offset, vaddr)
    struct.pack_into('<Q', data, 112, align)
    return data


class ElfAuditTest(unittest.TestCase):
    def test_reads_load(self):
        self.assertEqual(load_alignments(elf()), [(0, 0, 16384)])

    def test_rejects_short_and_empty(self):
        with self.assertRaises(ValueError):
            load_alignments(b'bad')
        data = elf()
        struct.pack_into('<I', data, 64, 2)
        with self.assertRaises(ValueError):
            load_alignments(data)

    def test_audits_all_64_bit_libraries(self):
        with tempfile.TemporaryDirectory() as directory:
            apk = Path(directory) / 'app.apk'
            with zipfile.ZipFile(apk, 'w') as archive:
                archive.writestr('lib/arm64-v8a/good.so', elf())
                archive.writestr('lib/x86_64/bad.so', elf(4096))
                archive.writestr('lib/armeabi-v7a/ignored.so', b'not ELF64')
            count, errors = audit_apk(apk)
            self.assertEqual(count, 2)
            self.assertEqual(len(errors), 1)
            self.assertIn('bad.so', errors[0])

    def test_rejects_mismatched_offset(self):
        with tempfile.TemporaryDirectory() as directory:
            apk = Path(directory) / 'app.apk'
            with zipfile.ZipFile(apk, 'w') as archive:
                archive.writestr('lib/arm64-v8a/bad.so', elf(offset=4096))
            self.assertEqual(len(audit_apk(apk)[1]), 1)


if __name__ == '__main__':
    unittest.main()
