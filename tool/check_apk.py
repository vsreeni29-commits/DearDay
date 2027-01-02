"""Fails when the finished APK may do more than Dear Day needs, such as use the internet, or is not the app it should be.

    python3 tool/check_apk.py <apk>                 the test app
    python3 tool/check_apk.py <apk> <fingerprint>   the app under its real name, signed with the key that has this fingerprint
"""
import os
import re
import subprocess
import sys
from pathlib import Path

ALLOWED = {
    'android.permission.POST_NOTIFICATIONS',  # reminders
    'android.permission.VIBRATE',
    'android.permission.RECEIVE_BOOT_COMPLETED',  # reminders survive a restart
    'android.permission.SCHEDULE_EXACT_ALARM',  # reminders at the exact minute
    'android.permission.USE_EXACT_ALARM',
    'android.permission.RECORD_AUDIO',  # saying what was spent, understood on the device
    'android.permission.CAMERA',  # a photo of a meal or a barcode, read on the device
}
tools = sorted((Path(os.environ['ANDROID_HOME']) / 'build-tools').iterdir())[-1]
apk, key = sys.argv[1], Path(sys.argv[2]).read_text().strip() if sys.argv[2:] else None
here = Path(__file__).resolve().parent.parent


def aapt(*args):
    return subprocess.run([tools / 'aapt2', 'dump', *args, apk], capture_output=True, text=True, check=True).stdout


badging = aapt('badging')
asked = set(re.findall(r"uses-permission(?:-sdk-\d+)?: name='([^']+)'", badging))
# Android's own marker for private receivers. It gives the app no rights.
extra = {p for p in asked - ALLOWED if not p.endswith('.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION')}
manifest = aapt('xmltree', '--file', 'AndroidManifest.xml')
print('\n'.join(line for line in badging.splitlines() if re.match(r'package|application-label:|uses-permission|native-code|minSdk|sdkVersion|target', line)))
problems = []
if extra:
    problems.append(f'It asks for more than it should: {sorted(extra)}')
if not re.search(r'allowBackup\(0x[0-9a-f]+\)=false', manifest):
    problems.append('Android may copy its data to the cloud')
if 'ic_reminder' not in aapt('resources'):
    problems.append('The reminder picture was removed by the build')
parts = set(subprocess.run(['unzip', '-Z1', apk], capture_output=True, text=True, check=True).stdout.split())
for part in ('lib/arm64-v8a/libonnxruntime.so', 'assets/flutter_assets/assets/food/eyes.onnx', 'assets/flutter_assets/assets/food/foods.gz'):
    if part not in parts:
        problems.append(f'{part} is missing, so Food would not work')
name, package = ('Dear Day', 'com.dearday.dear_day') if key else ('Dear Day Test', 'com.dearday.dear_day.test')
version, build = re.search(r'^version: ([\d.]+)\+(\d+)$', (here / 'pubspec.yaml').read_text(), re.M).groups()
for what in (f"application-label:'{name}'", f"package: name='{package}' versionCode='{build}' versionName='{version}'"):
    if what not in badging:
        problems.append(f'This is not {what}')
if 'application-debuggable' in badging:
    problems.append('It can be looked into with a cable')
signed = subprocess.run([tools / 'apksigner', 'verify', '--print-certs', apk], capture_output=True, text=True, check=True).stdout
prints = set(re.findall(r'certificate SHA-256 digest: ([0-9a-f]{64})', signed))
print('Signed by', *prints)
if key and prints != {key}:
    problems.append('It is not signed with the right key. Such an app could never update the one that is installed')
print('\n'.join(problems) or 'The app can only do what it needs.')
sys.exit(bool(problems))
