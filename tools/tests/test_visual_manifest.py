import copy
import hashlib
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from visual_manifest import expected_files, validate_manifest


class VisualManifestTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.html = Path(self.temp.name) / 'html'
        self.flutter = Path(self.temp.name) / 'flutter'
        self.html.mkdir()
        self.flutter.mkdir()
        self.manifest = {'files': []}
        for name, (screen, theme, scale) in expected_files().items():
            data = name.encode()
            (self.html / name).write_bytes(data)
            (self.flutter / name).write_bytes(data)
            self.manifest['files'].append({
                'file': name, 'screen': screen, 'theme': theme, 'scale': scale,
                'width': 360, 'height': 760,
                'sha256': hashlib.sha256(data).hexdigest(),
            })

    def validate(self, manifest=None):
        validate_manifest(manifest or self.manifest, self.html, self.flutter)

    def test_complete_matrix(self):
        self.assertEqual(len(expected_files()), 64)
        self.validate()

    def test_duplicate_cannot_replace_missing_combination(self):
        manifest = copy.deepcopy(self.manifest)
        manifest['files'][-1] = manifest['files'][0]
        with self.assertRaisesRegex(ValueError, 'duplicado'):
            self.validate(manifest)

    def test_mislabeled_entry(self):
        self.manifest['files'][0]['scale'] = 1.25
        with self.assertRaisesRegex(ValueError, 'Metadatos'):
            self.validate()

    def test_missing_flutter_capture(self):
        (self.flutter / self.manifest['files'][0]['file']).unlink()
        with self.assertRaisesRegex(ValueError, 'Falta una imagen'):
            self.validate()

    def test_modified_reference(self):
        (self.html / self.manifest['files'][0]['file']).write_bytes(b'altered')
        with self.assertRaisesRegex(ValueError, 'Hash'):
            self.validate()

    def test_unexpected_path(self):
        self.manifest['files'][0]['file'] = '../outside.png'
        with self.assertRaisesRegex(ValueError, 'inesperado'):
            self.validate()


if __name__ == '__main__':
    unittest.main()
