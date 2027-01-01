"""Fails when the finished APK may do more than Dear Day needs, such as use the internet."""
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
apk = sys.argv[1]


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
print('\n'.join(problems) or 'The app can only do what it needs.')
sys.exit(bool(problems))
