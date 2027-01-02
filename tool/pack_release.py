"""Puts the finished files together as they are offered for download.

    python3 tool/pack_release.py <apk> <folder of the Windows app> <folder for the result> [tag]

With a tag, such as v1.0.0, it must be the version of the app.
"""
import hashlib
import re
import shutil
import sys
import zipfile
from pathlib import Path

apk, windows, out = map(Path, sys.argv[1:4])
version = re.search(r'^version: ([\d.]+)\+\d+$', (Path(__file__).resolve().parent.parent / 'pubspec.yaml').read_text(), re.M).group(1)
if sys.argv[4:] and sys.argv[4] != f'v{version}':
    sys.exit(f'The tag is {sys.argv[4]}, but the app says {version}.')
for name in ('dear_day.exe', 'flutter_windows.dll', 'onnxruntime.dll', 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll', 'data/app.so', 'data/flutter_assets/assets/food/foods.gz'):
    if not (windows / name).is_file():
        sys.exit(f'{name} is missing in the Windows app.')
out.mkdir(parents=True)
shutil.copyfile(apk, out / f'Dear-Day-{version}.apk')
with zipfile.ZipFile(out / f'Dear-Day-{version}-Windows.zip', 'w', zipfile.ZIP_DEFLATED) as z:
    for f in sorted(windows.rglob('*')):
        if f.is_file():
            z.write(f, Path('Dear Day') / f.relative_to(windows))
files = sorted(out.iterdir())
(out / 'SHA256SUMS.txt').write_text(''.join(f'{hashlib.sha256(f.read_bytes()).hexdigest()}  {f.name}\n' for f in files))
for f in sorted(out.iterdir()):
    print(f'{f.name}  {f.stat().st_size / 1e6:.1f} MB')
