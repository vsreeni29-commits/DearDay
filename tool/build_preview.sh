#!/bin/bash
# Builds the browser preview with made-up sample entries. It keeps nothing and sends nothing.
#   tool/build_preview.sh <output folder>
# Needs a colour emoji font on this computer: fonts-noto-color-emoji on Ubuntu.
set -euo pipefail
cd "$(dirname "$0")/.."
out=${1:?Give the output folder}
flutter build web --release --no-web-resources-cdn --no-source-maps --dart-define=DEMO=true
drift=$(python3 -c "
import json, urllib.parse as u
packages = json.load(open('.dart_tool/package_config.json'))['packages']
print(u.unquote(u.urlparse(next(p['rootUri'] for p in packages if p['name'] == 'drift')).path))")
mkdir -p "$out" build/web/assets/preview
cp "$drift/extension/devtools/build/sqlite3.wasm" build/web/assets/preview/
cp "${EMOJI_FONT:-/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf}" build/web/assets/preview/emoji.ttf
cp -R build/web/. "$out"
cd "$out"
# The page is shown inside another one: no service worker, no own address, and only the engine that is used.
# The photo model only runs in the installed app. The preview shows made-up guesses for a drawn meal.
rm -f assets/assets/food/eyes.onnx assets/assets/food/dishes.gz
# The viewer hands out text, but no archives.
for file in foods products; do
  gzip -dc "assets/assets/food/$file.gz" | base64 -w 0 > "assets/assets/food/$file.txt"
  rm "assets/assets/food/$file.gz"
done
rm -rf flutter_service_worker.js flutter.js flutter.js.map .last_build_id manifest.json version.json assets/packages/flutter_local_notifications_web
find canvaskit -mindepth 1 -maxdepth 1 ! -name 'canvaskit.*' ! -name chromium -exec rm -r {} +
find canvaskit -name '*.symbols' -delete
python3 - <<'PY'
import re
s = open('flutter_bootstrap.js').read()
s = re.sub(r'_flutter\.loader\.load\([\s\S]*$', '_flutter.loader.load({config: {canvasKitBaseUrl: "canvaskit/"}});\n', s)
open('flutter_bootstrap.js', 'w').write(s)
h = open('index.html').read()
h = re.sub(r'<!--[\s\S]*?-->', '', h)
h = re.sub(r'\s*<(base|link rel="manifest")[^>]*>', '', h)
h = h.replace('</title>', '</title>\n  <meta name="claude:search" content="A working preview of Dear Day, a colourful day planner with day, week and month views, routines, reminders, a planner that gives each task its own time, parchment pages to write and draw on, a money page that understands a written sentence, goals and loans that each show the month they are reached, and a food page that adds up calories, protein, vitamins, minerals and choline of each day. It is filled with made-up entries and forgets every change when it is closed.">')
h = h.replace('</head>', '  <style>body{margin:0;background:#FFB41F;color:#4A1030;font:600 20px system-ui}#wait{position:absolute;inset:0;display:grid;place-items:center}</style>\n</head>')
h = h.replace('<body>', '<body>\n  <p id="wait">Opening Dear Day…</p>\n  <script>addEventListener("flutter-first-frame", () => document.getElementById("wait")?.remove())</script>')
open('index.html', 'w').write(re.sub(r'\n\s*\n+', '\n', h))
PY
du -sh .
