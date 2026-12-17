"""Validate the complete and unambiguous set of visual-reference captures."""
import hashlib
from pathlib import Path

SCREENS = tuple(f's{i:02d}' for i in range(1, 9))
THEMES = ('fosforo', 'ambar', 'plasma', 'hielo')
SCALES = (1.0, 1.25)


def expected_files():
    return {
        f'{screen}-{theme}-{scale:.2f}.png': (screen, theme, scale)
        for screen in SCREENS for theme in THEMES for scale in SCALES
    }


def validate_manifest(manifest, reference_dir, flutter_dir):
    """Reject missing, duplicate, mislabeled or modified captures before comparing."""
    expected = expected_files()
    entries = manifest.get('files')
    if not isinstance(entries, list):
        raise ValueError('El manifiesto no contiene una lista de imágenes')
    seen = set()
    for entry in entries:
        if not isinstance(entry, dict):
            raise ValueError('Entrada de manifiesto inválida')
        name = entry.get('file')
        if not isinstance(name, str) or name not in expected or name in seen:
            raise ValueError(f'Nombre inesperado o duplicado: {name!r}')
        seen.add(name)
        screen, theme, scale = expected[name]
        if (entry.get('screen'), entry.get('theme'), entry.get('scale'),
                entry.get('width'), entry.get('height')) != (screen, theme, scale, 360, 760):
            raise ValueError(f'Metadatos incoherentes: {name}')
        html_path = Path(reference_dir) / name
        flutter_path = Path(flutter_dir) / name
        if not html_path.is_file() or not flutter_path.is_file():
            raise ValueError(f'Falta una imagen: {name}')
        if hashlib.sha256(html_path.read_bytes()).hexdigest() != entry.get('sha256'):
            raise ValueError(f'Hash de referencia incorrecto: {name}')
    missing = set(expected) - seen
    if missing:
        raise ValueError(f'Faltan combinaciones: {", ".join(sorted(missing))}')
