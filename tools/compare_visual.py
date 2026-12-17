"""Create an informational HTML/Flutter pixel-diff report, never a golden gate."""
from html import escape
from pathlib import Path
import json
import shutil

from PIL import Image, ImageChops, ImageEnhance, ImageStat
from visual_manifest import validate_manifest

root = Path('visual-report')
reference = Path('mockup-references')
manifest = json.loads((reference / 'manifest.json').read_text())
try:
    validate_manifest(manifest, reference, root / 'flutter')
except ValueError as error:
    raise SystemExit(str(error)) from error
(root / 'html').mkdir(parents=True, exist_ok=True)
(root / 'diff').mkdir(parents=True, exist_ok=True)
rows = []
for item in manifest['files']:
    name = item['file']
    html_path = reference / name
    flutter_path = root / 'flutter' / name
    if not html_path.is_file() or not flutter_path.is_file():
        raise SystemExit(f'Falta una imagen: {name}')
    shutil.copyfile(html_path, root / 'html' / name)
    with Image.open(html_path).convert('RGB') as html_image, Image.open(flutter_path).convert('RGB') as flutter_image:
        if html_image.size != (360, 760) or flutter_image.size != (360, 760):
            raise SystemExit(f'Dimensiones incorrectas: {name}: {html_image.size}, {flutter_image.size}')
        diff = ImageChops.difference(html_image, flutter_image)
        # The displayed diff is amplified for inspection; metrics use original differences.
        mean = sum(ImageStat.Stat(diff).mean) / 3 / 255 * 100
        ImageEnhance.Contrast(diff).enhance(2).save(root / 'diff' / name)
        rows.append({'file': name, 'mean_channel_error_percent': round(mean, 3)})

(root / 'metrics.json').write_text(json.dumps({
    'status': 'diagnostico-no-gate',
    'note': 'HTML con estados simulados y Flutter incompleto; no se ha aprobado tolerancia.',
    'comparisons': rows,
}, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
html_rows = []
for row in rows:
    name = escape(row['file'], quote=True)
    html_rows.append(
        f'<tr><td>{name}<br>Error medio de canal: {row["mean_channel_error_percent"]:.3f}%</td>'
        f'<td><a href="html/{name}"><img src="html/{name}" alt="HTML"></a></td>'
        f'<td><a href="flutter/{name}"><img src="flutter/{name}" alt="Flutter"></a></td>'
        f'<td><a href="diff/{name}"><img src="diff/{name}" alt="Diferencia amplificada"></a></td></tr>'
    )
(root / 'index.html').write_text('''<!doctype html><html lang="es"><meta charset="utf-8">
<title>Informe visual Oxinux</title><style>body{font:14px sans-serif;background:#0a0f0d;color:#e9f5ee}
table{border-collapse:collapse}td,th{border:1px solid #31423a;padding:8px;vertical-align:top}
img{width:180px;height:380px;object-fit:contain}a{color:#3bff8b}</style>
<h1>Informe visual · diagnóstico</h1><p>No es un golden aprobado ni una prueba de fidelidad superada.
HTML contiene datos simulados y Flutter está incompleto; revisar insets, fuentes y estados antes de definir tolerancia.
Las diferencias se muestran amplificadas.</p><table><thead><tr><th>Pantalla / métrica</th><th>HTML</th>
<th>Flutter</th><th>Diff</th></tr></thead><tbody>''' + ''.join(html_rows) + '</tbody></table></html>', encoding='utf-8')
print(f'Comparaciones diagnósticas generadas: {len(rows)}')

# Report diagnostics in CI, without assigning a pass threshold.
grouped = {}
for row in rows:
    grouped.setdefault(row['file'][:3], []).append(row['mean_channel_error_percent'])
for screen, values in sorted(grouped.items()):
    average = sum(values) / len(values)
    print(f'::notice::{screen}: error medio de canal {average:.3f}% (diagnóstico, no gate)')
