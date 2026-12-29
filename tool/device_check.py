"""Installs the finished APK on a running Android and uses it like a person would.

    python3 tool/device_check.py <apk> <folder for pictures>

It checks saving, reminders while the app is closed, reminders after a restart, that a
finished activity does not remind, and a backup that is saved and brought back.
It changes the clock and restarts the device, so only run it on an emulator.
"""
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from pathlib import Path

APK, PICTURES = sys.argv[1], Path(sys.argv[2])
APP = 'com.dearday.dear_day.test'
PICTURES.mkdir(parents=True, exist_ok=True)
step_number = 0


def adb(*args, check=True, timeout=120, binary=False):
    r = subprocess.run(['adb', *args], capture_output=True, timeout=timeout)
    out = r.stdout if binary else (r.stdout + r.stderr).decode(errors='replace').strip()
    if check and r.returncode:
        raise SystemExit(f'adb {" ".join(args)} failed: {out}')
    return out


def shell(command, **how):
    return adb('shell', command, **how)


def step(text):
    global step_number
    step_number += 1
    print(f'{step_number:2}. {text}', flush=True)


def picture(name):
    (PICTURES / f'{name}.png').write_bytes(adb('exec-out', 'screencap', '-p', binary=True))


def screen():
    """Everything a screen reader would find: (words, class, left, top, right, bottom)."""
    for _ in range(5):
        shell('uiautomator dump /sdcard/ui.xml', check=False)
        text = shell('cat /sdcard/ui.xml', check=False)
        if text.startswith('<?xml'):
            break
        time.sleep(1)
    else:
        return []
    found = []
    for n in ET.fromstring(text).iter('node'):
        words = '\n'.join(w for w in (n.get('text'), n.get('content-desc'), n.get('hint')) if w)
        found.append((words, n.get('class'), *map(int, re.findall(r'\d+', n.get('bounds')))))
    return found


def find(pattern, wait=25, kind=None):
    """The smallest thing on the screen whose words match."""
    end = time.time() + wait
    while True:
        hits = [n for n in screen() if re.search(pattern, n[0]) and (kind is None or kind in n[1]) and n[4] > n[2] and n[5] > n[3]]
        if hits:
            return min(hits, key=lambda n: (n[4] - n[2]) * (n[5] - n[3]))
        if time.time() > end:
            return None
        time.sleep(1)


def expect(pattern, wait=25, **how):
    hit = find(pattern, wait, **how)
    if not hit:
        fail(f'Could not find "{pattern}". On the screen: {[n[0] for n in screen() if n[0]]}')
    return hit


def fail(why):
    picture('failed')
    (PICTURES / 'log.txt').write_text(adb('logcat', '-d', check=False))
    raise SystemExit(f'FAILED: {why}')


def tap(pattern, **how):
    _, _, l, t, r, b = expect(pattern, **how)
    shell(f'input tap {(l + r) // 2} {(t + b) // 2}')
    time.sleep(1.2)


def scroll_to(pattern):
    for _ in range(8):
        if find(pattern, wait=0):
            return
        w, h = size()
        shell(f'input swipe {w // 2} {h * 7 // 10} {w // 2} {h * 4 // 10} 400')
        time.sleep(1)
    fail(f'Could not scroll to "{pattern}"')


def size():
    return tuple(map(int, re.findall(r'(\d+)x(\d+)', shell('wm size'))[-1]))


def set_clock(hour, minute, second=0):
    """15 June 2027, always later than the real date, which comes back at a restart."""
    shell(f'date 0615{hour:02}{minute:02}2027.{second:02}')
    shell('am broadcast -a android.intent.action.TIME_SET', check=False)


def root():
    adb('root', check=False)
    adb('wait-for-device')
    time.sleep(2)
    shell('settings put global auto_time 0; settings put global auto_time_zone 0')
    # A zone with a half hour, because that is where time mistakes show.
    shell('setprop persist.sys.timezone Asia/Kolkata; service call alarm 3 s16 Asia/Kolkata; cmd alarm set-timezone Asia/Kolkata', check=False)


def open_app():
    shell(f'am start -W -n {APP}/com.dearday.dear_day.MainActivity')
    expect('Settings', wait=60)


def close_app():
    """Closes it the way Android does when memory is needed."""
    shell('input keyevent KEYCODE_HOME')
    time.sleep(2)
    for _ in range(10):
        shell(f'am kill {APP}')
        if not shell(f'pidof {APP}', check=False):
            return
        time.sleep(2)
    fail('The app could not be closed')


def alarms():
    return len(re.findall(rf'^\s*(?:RTC_WAKEUP|RTC) #\d+: Alarm\{{.*{re.escape(APP)}', shell('dumpsys alarm'), re.M))


def shown(title, wait):
    end = time.time() + wait
    while time.time() < end:
        if title in shell('dumpsys notification --noredact'):
            return True
        time.sleep(2)
    return False


def add(name, reminder):
    tap(r'^Add$')
    expect('New activity')
    if not find('What will you do', wait=5):
        fail('No name field')
    shell(f"input text '{name}'")
    time.sleep(1)
    shell('input keyevent 111')  # puts the keyboard away
    time.sleep(1)
    if reminder:
        scroll_to(r'^At the start$')
        tap(r'^At the start$')
    tap(r'^Add activity$')
    if reminder and find(r'^Allow$', wait=4):
        picture('permission')
        tap(r'^Allow$')
    expect(name)


def main():
    step('Install on a clean device')
    root()
    set_clock(10, 5)
    adb('install', '-r', APK, timeout=300)
    print('   ', shell('date'), '| Android', shell('getprop ro.build.version.release'))

    step('A new app starts empty')
    open_app()
    expect('Nothing planned yet')
    expect('Morning')
    picture('1-empty')

    step('Add an activity with a reminder')
    add('Badminton', reminder=True)
    expect('10:15 to 10:45 am')
    picture('2-added')
    time.sleep(2)
    if alarms() != 1:
        fail(f'Expected 1 waiting reminder, found {alarms()}')

    step('The reminder comes at its minute while the app is closed')
    close_app()
    set_clock(10, 14, 40)
    if 'Badminton' in shell('dumpsys notification --noredact'):
        fail('The reminder came too early')
    if not shown('Badminton', wait=60):
        fail('The reminder did not come')
    print('    shown at', shell('date +%H:%M:%S'))
    shell('cmd statusbar expand-notifications')
    time.sleep(2)
    picture('3-reminder')
    shell('cmd statusbar collapse')

    step('The activity is still there after closing, and can be ticked')
    open_app()
    tap('Mark Badminton done')
    expect('1 of 1 done today')
    picture('4-done')

    step('No reminder for something already done')
    add('Guitar', reminder=True)
    time.sleep(2)
    if alarms() != 1:
        fail(f'Expected 1 waiting reminder, found {alarms()}')
    tap('Mark Guitar done')
    time.sleep(3)
    if alarms() != 0:
        fail('The reminder of a finished activity is still waiting')
    tap('Guitar, done')
    time.sleep(3)
    if alarms() != 1:
        fail('The reminder did not come back')

    step('Save a backup, remove everything, and bring it back')
    tap('^Settings$')
    scroll_to('Save a backup')
    tap('Save a backup')
    tap(r'(?i)^save$', wait=40)
    expect('Backup saved|Last backup')
    files = shell('ls /sdcard/Download /sdcard/Documents', check=False)
    print('    file:', [f for f in files.splitlines() if 'Dear' in f])
    picture('5-backup')
    tap('^Close$')
    tap(r'^Guitar')
    tap('^Remove$')
    tap('^Remove it$')
    if find('Guitar', wait=2):
        fail('Guitar was not removed')
    tap('^Settings$')
    scroll_to('Bring back a backup')
    tap('Bring back a backup')
    tap(r'Dear Day .*\.dearday', wait=40)
    tap('Replace everything$', wait=40)
    expect('Your backup is back')
    tap('^Close$')
    expect('Guitar')
    expect('1 of 2 done today')

    step('A reminder survives a restart of the device, without opening the app')
    begin = re.search(r'(\d+):(\d+) to', expect(r'Guitar\s+\d+:\d+ to')[0])
    hour, minute = int(begin[1]), int(begin[2])
    before = hour * 60 + minute - 1
    adb('reboot')
    time.sleep(10)
    adb('wait-for-device', timeout=300)
    end = time.time() + 300
    while shell('getprop sys.boot_completed', check=False) != '1' and time.time() < end:
        time.sleep(3)
    root()
    end = time.time() + 120
    set_clock(before // 60, before % 60, 10)
    while alarms() == 0 and time.time() < end:
        time.sleep(3)
    set_clock(before // 60, before % 60, 40)
    if not shown('Guitar', wait=90):
        fail('The reminder did not come after the restart')
    print('    shown at', shell('date +%H:%M:%S'))

    step('Tablet size')
    shell('wm size 2560x1600; wm density 320')
    time.sleep(4)
    shell(f'am force-stop {APP}')
    shell(f'am start -W -n {APP}/com.dearday.dear_day.MainActivity')
    expect('Routines', wait=60)
    for part in ('Morning', 'Afternoon', 'Evening', 'Night'):
        expect(part)
    picture('6-tablet')
    shell('wm size reset; wm density reset')

    step('No crash was logged')
    log = adb('logcat', '-d', check=False)
    (PICTURES / 'log.txt').write_text(log)
    bad = [line for line in log.splitlines() if re.search(r'FATAL EXCEPTION|E/flutter|E flutter', line)]
    if bad:
        fail('\n'.join(bad[:20]))
    print('Everything worked.')


main()
