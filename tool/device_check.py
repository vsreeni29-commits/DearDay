"""Installs the finished APK on a running Android and uses it like a person would.

    python3 tool/device_check.py <apk> <folder for pictures> <test keyboard> [tablet | money | goals | food | links]

It checks saving, reminders while the app is closed, reminders after a restart, that a
finished activity does not remind, a backup that is saved and brought back, a plan for the
day's tasks, typing and writing with a pen, and a reflection with words and a drawing. The test keyboard comes from tool/pen_keyboard/build.sh.
With "tablet" it only checks typing, writing, sliding and drawing, on an emulator that is a tablet.
With "money" it only checks the Money page there, also by speech, with a pretend recogniser.
With "goals" it only checks the Goals page there, over two months, together with Money.
With "food" it only checks the Food page there: search, a label, photos, barcodes, the camera and the Indian recipe file, which is
downloaded to the computer that runs this and never kept.
With "links" it goes through one day across the parts there, and then moves everything into the app under its real name, real.apk.
It changes the clock and restarts the device, so only run it on an emulator.
"""
import re
import struct
import subprocess
import sys
import time
import urllib.request
import xml.etree.ElementTree as ET
import zlib
from pathlib import Path

APK, PICTURES, KEYBOARD = sys.argv[1], Path(sys.argv[2]), sys.argv[3]
APP = 'com.dearday.dear_day.test'
PICTURES.mkdir(parents=True, exist_ok=True)
step_number = 0


def adb(*args, check=True, timeout=120, binary=False):
    r = subprocess.run(['adb', *args], capture_output=True, timeout=timeout)
    out = r.stdout if binary else (r.stdout + r.stderr).decode(errors='replace').strip()
    if check and r.returncode:
        raise Problem(f'adb {" ".join(args)} failed: {out}')
    return out


def shell(command, **how):
    return adb('shell', command, **how)


class Problem(Exception):
    pass


problems = []


def step(text, work):
    """One part of the check. After a problem the next parts still run, so one run tells more."""
    global step_number
    step_number += 1
    print(f'{step_number:2}. {text}', flush=True)
    try:
        if clock and clock_is_off():
            keep_clock()
        work()
        if clock and clock_is_off():
            fail('The phone changed its own clock, so this check says nothing')
    except Exception as e:  # noqa: BLE001 (every kind of problem is reported)
        problems.append(f'{step_number}. {text}: {e}')
        print(f'    PROBLEM: {e}\n    On the screen: {[n[0] for n in screen() if n[0]]}', flush=True)
        picture(f'problem-{step_number}')
        shell('; '.join(f'am force-stop {app}' for app in (
            'com.google.android.documentsui', 'com.android.documentsui', 'com.google.android.permissioncontroller', APP)), check=False)
        shell(f'am start -W -n {APP}/com.dearday.dear_day.MainActivity', check=False)
        time.sleep(5)


def picture(name):
    (PICTURES / f'{name}.png').write_bytes(adb('exec-out', 'screencap', '-p', binary=True))


chosen_field = None  # the one that takes the keyboard, when the screen was last read


def screen():
    """Everything a screen reader would find: (words, class, left, top, right, bottom)."""
    global chosen_field
    chosen_field = None
    for _ in range(5):
        # Not in the shared storage: Android's list of recent files would show it and be built anew at every look.
        shell('uiautomator dump /data/local/tmp/ui.xml', check=False)
        text = shell('cat /data/local/tmp/ui.xml', check=False)
        if text.startswith('<?xml'):
            break
        time.sleep(1)
    else:
        return []
    found = []
    for n in ET.fromstring(text).iter('node'):
        words = '\n'.join(w for w in (n.get('text'), n.get('content-desc'), n.get('hint')) if w)
        found.append((words, n.get('class'), *map(int, re.findall(r'\d+', n.get('bounds')))))
        if n.get('focused') == 'true' and 'EditText' in n.get('class'):
            chosen_field = found[-1]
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
        fail(f'Could not find "{pattern}"')
    return hit


def fail(why):
    raise Problem(why)


def tap(pattern, **how):
    _, _, l, t, r, b = expect(pattern, **how)
    shell(f'input tap {(l + r) // 2} {(t + b) // 2}')
    time.sleep(1.2)


def hide_keyboard():
    """Back would close the page when no keyboard is shown."""
    for _ in range(3):
        if 'mInputShown=true' not in shell('dumpsys input_method'):
            return
        shell('input keyevent KEYCODE_BACK')
        time.sleep(1.5)


def scroll_to(pattern, at=.5, start=.7):
    """[at] says how far from the left the finger goes, for a page with two halves. [start] says how far down it begins. The card that
    reminds of a backup lies at .7 on a tablet held sideways, and nothing scrolls from there."""
    for left in reversed(range(15)):
        if find(pattern, wait=0):
            return
        if not left:
            break
        w, h = size()
        shell(f'input swipe {int(w * at)} {int(h * start)} {int(w * at)} {int(h * (start - .3))} 400')
        time.sleep(1)
    fail(f'Could not scroll to "{pattern}"')


def size():
    """Of the screen as it is held now."""
    return tuple(map(int, re.search(r'cur=(\d+)x(\d+)', shell('dumpsys window displays')).groups()))


clock = None  # when the clock was set, and to how many seconds after midnight
date = '2027-06-15'  # always later than the real date, which comes back at a restart


def set_clock(hour, minute, second=0, day=None):
    global clock, date
    date = day or date
    year, month, dom = date.split('-')
    shell(f'date {month}{dom}{hour:02}{minute:02}{year}.{second:02}')
    clock = (time.monotonic(), hour * 3600 + minute * 60 + second)
    shell('am broadcast -a android.intent.action.TIME_SET', check=False)


def clock_is_off():
    """Whether something other than this script has changed the clock."""
    now = shell('date "+%Y-%m-%d %H %M %S %z"')
    m = re.fullmatch(re.escape(date) + r' (\d+) (\d+) (\d+) \+0530', now)
    expected = clock[1] + time.monotonic() - clock[0]
    if m and abs(int(m[1]) * 3600 + int(m[2]) * 60 + int(m[3]) - expected) < 15:
        return False
    print(f'    the phone changed its clock to {now}, automatic time is', shell('settings get global auto_time', check=False))
    log = shell("logcat -d -b all | grep -iE 'nitz|NetworkTime|NtpTrusted|TimeDetector|set.?time' | tail -8", check=False)
    print('\n'.join('      ' + line[:220] for line in log.splitlines()), flush=True)
    return True


def keep_clock():
    """Sets the clock back to what it would have been."""
    now = int(clock[1] + time.monotonic() - clock[0])
    set_clock(now // 3600, now // 60 % 60, now % 60)


def root():
    adb('root', check=False)
    adb('wait-for-device')
    time.sleep(2)
    shell('settings put global auto_time 0; settings put global auto_time_zone 0')
    # Without a network nothing can tell the phone the real time. The app needs none.
    shell('settings put global airplane_mode_on 1; am broadcast -a android.intent.action.AIRPLANE_MODE --ez state true', check=False)
    shell('svc wifi disable; svc data disable', check=False)
    # A zone with a half hour, because that is where time mistakes show.
    shell('setprop persist.sys.timezone Asia/Kolkata; service call alarm 3 s16 Asia/Kolkata; cmd alarm set-timezone Asia/Kolkata', check=False)


def set_clock_after_start(hour, minute):
    """A phone that has just started may still get the real time up to two minutes later, so this waits for that."""
    root()
    set_clock(hour, minute)
    while float(shell('cat /proc/uptime').split()[0]) < 150:
        time.sleep(5)
        if clock_is_off():
            root()
            keep_clock()
    if clock_is_off():
        fail('The clock could not be set')
    set_clock(hour, minute)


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
    expect('', kind='EditText')  # Android 10 does not tell a field's hint
    shell(f"input text '{name}'")
    time.sleep(1)
    hide_keyboard()
    if reminder:
        scroll_to(r'^At the start$')
        tap(r'^At the start$')
    tap(r'^Add activity$')
    if reminder and find(r'^Allow$', wait=4):
        picture('permission')
        tap(r'^Allow$')
    expect(name)


def install():
    set_clock_after_start(10, 5)
    adb('install', '-r', APK, timeout=300)
    print('   ', shell('date'), '| Android', shell('getprop ro.build.version.release'))


def starts_empty():
    open_app()
    expect('Nothing planned yet')
    expect('Morning')
    picture('1-empty')


def waiting(count):
    end = time.time() + 15
    while alarms() != count:
        if time.time() > end:
            fail(f'Expected {count} waiting reminders, found {alarms()}')
        time.sleep(1)


def first_activity():
    add('Badminton', reminder=True)
    expect('10:15 to 10:45 am')
    picture('2-added')
    waiting(1)


def reminder_while_closed():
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


def still_there():
    open_app()
    tap('Mark Badminton done')
    expect('1 of 1 done today')
    picture('4-done')


def none_when_done():
    add('Guitar', reminder=True)
    waiting(1)
    tap('Mark Guitar done')
    waiting(0)
    tap('^Guitar, done$')
    waiting(1)


def forced_stop():
    for _ in range(3):
        shell(f'am force-stop {APP}')
        if alarms() != 0:
            fail('Android kept the reminder, so this check says nothing')
        open_app()
        waiting(1)


def backup_and_back():
    tap('^Settings$')
    scroll_to('Save a backup')
    tap('Save a backup')
    tap(r'(?i)^save$', wait=40)
    expect('Last backup', wait=40)
    files = shell('ls /sdcard/Download /sdcard/Documents', check=False)
    print('    file:', [f for f in files.splitlines() if 'Dear' in f])
    picture('5-backup')
    tap('^Close$')
    tap(r'^Guitar')
    tap('^Remove$')
    tap('^Remove it$')
    if find('Guitar', wait=2):
        fail('Guitar was not removed')
    waiting(0)
    tap('^Settings$')
    scroll_to('Bring back a backup')
    tap('Bring back a backup')
    tap(r'Dear Day .*\.dearday', wait=40)
    tap('^Replace everything$', wait=40)
    # Stays on the screen. The message that the backup is back goes after 4 seconds, which can be too short to be read here.
    expect('Undo the last import')
    tap('^Close$')
    expect('Guitar')
    expect('1 of 2 done today')
    waiting(1)


def restart(command, name):
    """Restarts the device a minute before the activity [name] and waits for its reminder."""
    begin = re.search(r'(\d+):(\d+) to', expect(name + r'\s+\d+:\d+ to')[0])
    before = int(begin[1]) * 60 + int(begin[2]) - 1
    adb(*command, check=False)
    adb('wait-for-disconnect', timeout=120)
    adb('wait-for-device', timeout=300)
    end = time.time() + 300
    while shell('getprop sys.boot_completed', check=False) != '1' and time.time() < end:
        time.sleep(3)
    # Well before the reminder, because this takes a while.
    set_clock_after_start((before - 10) // 60, (before - 10) % 60)
    end = time.time() + 120
    while alarms() == 0:
        if time.time() > end:
            fail('The reminder was not set again after the restart')
        time.sleep(3)
    print('    set again after the restart, app bucket', shell(f'am get-standby-bucket {APP}'))
    set_clock(before // 60, before % 60, 40)
    if not shown(name, wait=90):
        fail(f'The reminder did not come after the restart. Clock {shell("date")}, waiting {alarms()}')
    print('    shown at', shell('date +%H:%M:%S'))


def restarted_by_a_person():
    restart(('shell', 'svc power reboot'), 'Guitar')


def power_cut():
    open_app()
    add('Reading', reminder=True)
    waiting(1)
    try:
        restart(('reboot',), 'Reading')
    except Problem as e:
        print(f'    for information only: {e}')


def touch(field):
    _, _, l, t, r, b = field
    shell(f'input tap {(l + r) // 2} {(t + b) // 2}')
    time.sleep(1.2)


def add_task(name, guesses):
    """Fills in the form and presses the button. A question can follow."""
    tap(r'^Add( task)?$')
    expect('New task')
    expect('', kind='EditText')
    shell(f"input text '{name}'")
    time.sleep(1)
    hide_keyboard()
    for i, minutes in enumerate(guesses, 1):
        touch(fields()[i])
        shell(f'input text {minutes}')
        time.sleep(1)
        hide_keyboard()
    if name == 'Report':
        expect('Estimate 35 min')
        picture('6-task')
    tap(r'^Add task$')


def plan_two_tasks():
    """The first starts now. The second is told that this time is taken, and goes into the next free slot."""
    set_clock(14, 5)
    time.sleep(8)  # a reminder that was due in between shows for a few seconds
    open_app()
    tap('^Time$')
    expect('three guesses')
    add_task('Report', (20, 30, 70))
    expect('Report')
    add_task('Photos', (10, 10, 10))
    expect('is taken')
    expect(r'Report, .*is on now')
    picture('6-taken')
    tap('^Next free slot')
    expect('Photos')
    times = plan_times()
    (start, end), photos = times['Report'], times['Photos']
    if not 125 <= start <= 128 or end - start != 35 or photos != (end, end + 10):
        fail(f'The plan is wrong: {times}')
    return times


def slide_photos_up(before, how):
    """A long press on Photos, then up to the upper edge of Report. They swap, and the first keeps the start."""
    tap('^Plan$')
    scroll_to(card('Photos'))
    _, _, l, t, r, b = expect(card('Photos'))
    _, _, _, top, _, bottom = expect(card('Report'))
    x = (l + r) // 2
    # Android presses for as long as it calls a long press, then jumps to where a steady movement would be by then.
    # In 8 seconds that is less than a wobble. In 3 seconds it is a scroll.
    print('    long press here:', shell('settings get secure long_press_timeout'), 'ms')
    shell(f'input {how} draganddrop {x} {(t + b) // 2} {x} {top + (bottom - top) // 6} 8000')
    time.sleep(2)
    start, now = before['Report'][0], plan_times()
    if now != {'Report': (start + 10, start + 45), 'Photos': (start, start + 10)}:
        fail(f'The plan was {before} and is {now} after sliding Photos up')


def plan_tasks():
    before = plan_two_tasks()
    close_app()
    open_app()
    tap('^Time$')
    if plan_times() != before:
        fail(f'The plan was {before} and is {plan_times()} after the app was closed')
    picture('6-tasks')
    slide_photos_up(before, 'touchscreen')
    picture('6-slid')
    tap('^Tasks$')
    tap('^Mark Report done$')
    expect(r'Done, estimate 35\s+min')
    tap('^Plan$')
    expect('Photos')
    expect('45 min of work')
    picture('6-plan')
    tap('^Activity$')


def slide_with_the_pen():
    shell(f'am force-stop {APP}')  # the strokes before left a form open
    shell('settings put system user_rotation 0')
    time.sleep(4)
    slide_photos_up(plan_two_tasks(), 'stylus')
    picture('6-slid-with-the-pen')


def card(name):
    """A task on the plan, where the time comes before the name. In the list it comes after it."""
    return rf'(?s)\d+:\d+.*to.*\n{name}'


def plan_times():
    """From and to of both tasks on the plan, in minutes."""
    tap('^Plan$')

    def minutes(name):
        scroll_to(card(name))
        m = re.search(r'(\d+):(\d+)(?:\s[ap]m)?\sto\s(\d+):(\d+)\s[ap]m', expect(card(name))[0])
        a, b, c, d = map(int, m.groups())
        start, end = a % 12 * 60 + b, c % 12 * 60 + d
        return start, end if end > start else end + 720

    return {name: minutes(name) for name in ('Report', 'Photos')}


def tablet_size():
    shell('wm size 2560x1600; wm density 320')
    time.sleep(4)
    shell(f'am force-stop {APP}')
    shell(f'am start -W -n {APP}/com.dearday.dear_day.MainActivity')
    expect('Routines', wait=60)
    for part in ('Morning', 'Afternoon', 'Evening', 'Night'):
        expect(part)
    picture('6-tablet')
    shell('wm size reset; wm density reset')


def keyboard_says():
    return shell('logcat -d -v raw -s PenKeyboard:I', check=False).splitlines()


def fields():
    """What can be typed in, from top to bottom."""
    return sorted((n for n in screen() if 'EditText' in n[1]), key=lambda n: n[3])


def above_keyboard(which=None, height=None):
    """The field [which], counted as in a list, or the chosen one, once it is wholly above the raised keyboard."""
    end, why = time.time() + 12, ''
    while time.time() < end:
        time.sleep(1)
        tops = [int(line.split()[-1]) for line in keyboard_says() if line.startswith('keyboard top')]
        if not tops or 'mInputShown=true' not in shell('dumpsys input_method'):
            why = 'The keyboard did not come up'
            continue
        found = fields()
        if not found:
            why = 'No field can be seen above the keyboard'
            continue
        field = chosen_field if which is None else found[which]
        if field is None:
            why = 'No field is chosen'
            continue
        if field[5] <= tops[-1] and (height is None or field[5] - field[3] >= height - 2):
            return field
        why = f'The keyboard starts at {tops[-1]}, and the field reaches from {field[3]} to {field[5]}, normal height {height}'
    fail(why)


def what_android_says():
    android = shell('logcat -d -v brief -s InputMethodManagerService HandwritingModeController InputMethodManager InputMethodService flutter', check=False)
    print('\n'.join('      ' + line[:220] for line in android.splitlines()[-14:]), flush=True)


def write(which, ms=120):
    """One quick pen stroke down inside a field, without choosing it first."""
    field = fields()[which]
    _, _, l, t, r, b = field
    x, y = (l + r) // 2, (t + b) // 2
    said = len(keyboard_says())
    shell(f'input stylus swipe {x} {t + (b - t) // 5} {x + 8} {b - (b - t) // 5} {ms}')
    end = time.time() + 8
    while time.time() < end:
        now = fields()
        if now and 'Hello' in now[which][0]:
            break
        time.sleep(1)
    else:
        what_android_says()
        fail(f'The pen stroke at {x}, {y} did not become text. The keyboard says {keyboard_says()[said:]}')
    time.sleep(1.5)
    after = fields()[which]
    waited = [line for line in keyboard_says()[said:] if 'was down for' in line]
    print(f'    pen, {ms} ms: field at {t} before and {after[3]} after, reads {after[0]!r},', *waited, flush=True)


def type_and_write(name):
    pen = int(shell('getprop ro.build.version.sdk')) >= 34  # older Androids cannot do it
    shell(f'am force-stop {APP}')
    open_app()
    tap(r'^Add( activity)?$')
    expect('New activity')
    above_keyboard(0)
    if pen:
        write(0)
    hide_keyboard()
    time.sleep(1)
    scroll_to('^Note$')
    w, h = size()
    for _ in range(2):
        shell(f'input swipe {w // 2} {h * 6 // 10} {w // 2} {h * 3 // 10} 400')
        time.sleep(1)
    if pen:
        write(-1)
        picture(f'pen-{name}')
        hide_keyboard()
    _, _, l, t, r, b = fields()[-1]
    # A pen tap, unlike a pen stroke, raises the keyboard.
    shell(f"input {'stylus' if pen else 'touchscreen'} tap {(l + r) // 2} {(t + b) // 2}")
    above_keyboard(-1, height=b - t)
    picture(f'keyboard-{name}')
    for word in ('two', 'three', 'four'):
        shell(f'input keyevent KEYCODE_ENTER; input text {word}')
    field = above_keyboard(-1, height=(b - t) * 1.3)
    if 'four' not in field[0]:
        fail(f'The note reads {field[0]!r}')
    picture(f'keyboard-lines-{name}')
    hide_keyboard()
    tap('^Close$')
    expect('Settings')
    type_and_write_minutes(name, pen)


def type_and_write_minutes(name, pen):
    """A box for minutes shows a finger number keys, and lets the pen write."""
    tap('^Time$')
    tap(r'^Add( task)?$')
    expect('New task')
    above_keyboard(0)
    hide_keyboard()
    time.sleep(1)
    if pen:
        write(1)
        hide_keyboard()
        time.sleep(1)
    said = len(keyboard_says())
    touch(fields()[2])
    above_keyboard()
    kinds = [int(line.split()[2]) & 15 for line in keyboard_says()[said:] if line.startswith('field type')]
    if not kinds or kinds[-1] != 2:
        fail(f'A finger did not get number keys: {kinds}')
    shell('input text 45')
    if '45' not in above_keyboard()[0]:
        fail(f'The box reads {chosen_field}')
    picture(f'minutes-{name}')
    hide_keyboard()
    tap('^Close$')
    tap('^Activity$')


def reflect(name):
    """Writes on a lower line, draws, picks a mood, stops the app without leaving the page, and finds it all again.
    The keyboard was never up since the app was opened, so this is also the first that Android hears of a field."""
    pen = int(shell('getprop ro.build.version.sdk')) >= 34
    shell(f'am force-stop {APP}')
    open_app()
    tap('^Reflect$')
    tap('^Write$')
    tap('^1 hour')
    expect('Add how you felt')
    _, _, l, t, r, b = fields()[0]
    w, h = size()
    x, y = l + (r - l) // 4, t + (min(b, h) - t) * 2 // 5
    if pen:
        shell('settings put global pen_keyboard_waits 8000')
        shell(f'input stylus swipe {x} {y} {x + 60} {y + 40} 120')
        hand_beside_the_pen(x, y, h * 12 // 100)
        shell('settings delete global pen_keyboard_waits')
    else:
        shell(f'input tap {x} {y}')
        time.sleep(2)
        shell('input text Hello')
    end = time.time() + 10
    while 'Hello' not in fields()[0][0]:
        if time.time() > end:
            what_android_says()
            fail(f'The page reads {fields()[0][0]!r}. The keyboard says {keyboard_says()[-6:]}')
        time.sleep(1)
    lines = fields()[0][0].split('Hello')[0].count('\n')
    print(f'    written on line {lines + 1}')
    if lines < 2:
        fail('It was not written on the line that was touched')
    hide_keyboard()
    time.sleep(1)
    tap('Open the tools')
    tap('^Ink pen$')
    # Where no stylus was ever used, a finger draws.
    shell(f"input {'stylus' if pen else 'touchscreen'} swipe {x} {h * 6 // 10} {x + 300} {h * 6 // 10 - 60} 400")
    time.sleep(1)
    if find('^Eraser$', wait=0):
        fail('The tools stayed open, so the page did not notice the stroke')
    tap('Add how you felt')
    tap('^Happy$')
    expect('You felt Happy')
    picture(f'reflection-{name}')
    time.sleep(2)
    shell(f'am force-stop {APP}')
    open_app()
    tap('^Reflect$')
    written = r'(?s)Happy.*Hello.*Drawing'
    expect(written)
    picture(f'reflections-{name}')
    tap(written)
    tap('Open the tools')
    tap('^Delete this reflection$')
    tap('^Delete it$')
    expect('^Write$')
    if find('Hello', wait=2):
        fail('The reflection was not deleted')
    tap('^Activity$')


def hand_beside_the_pen(x, y, lower):
    """Android gives the pen to the keyboard until the writing ends, and the hand still arrives in the app.
    Touching the paper then must not move the cursor, so the next word goes behind the first one."""
    said = len(keyboard_says())
    time.sleep(1.5)
    shell(f'input touchscreen tap {x + 150} {y + lower}')
    shell(f'input touchscreen swipe {x + 60} {y + lower} {x + 60} {y + lower} 900')
    if any(line == 'pen ends' for line in keyboard_says()[said:]):
        fail('The writing had ended before the hand came, so nothing was checked')
    shell(f'input stylus swipe {x + 300} {y} {x + 360} {y + 40} 120')
    time.sleep(1.5)
    # Two quick taps are meant. Here they can be too slow for that, so it may take a few tries.
    for turn in range(1, 7):
        shell(f'input touchscreen tap {x} {y + lower}; input touchscreen tap {x} {y + lower}')
        time.sleep(1)
        if 'keyboard shown' in keyboard_says()[said:]:
            break
    else:
        fail('Two quick taps of a finger did not raise the keyboard')
    shell('input text two')
    end = time.time() + 10
    while 'two' not in fields()[0][0] and time.time() < end:
        time.sleep(1)
    words = fields()[0][0].strip()
    print(f'    a hand beside the pen, then two taps ({turn} tries): {words!r}')
    # Android adds the empty lines below and the name of the field.
    if not re.fullmatch(r'Hello Hello *\n+two(\n+Your reflection)?', words):
        what_android_says()
        fail('The hand moved the cursor, or the two taps did not')
    end = time.time() + 12
    while 'pen ends' not in keyboard_says()[said:]:
        if time.time() > end:
            fail(f'The writing does not end. The keyboard says {keyboard_says()[said:]}')
        time.sleep(1)


def fill(texts):
    """Types into the fields from top to bottom."""
    for i, words in enumerate(texts):
        touch(fields()[i])
        shell(f"input text '{words.replace(' ', '%s')}'")
        time.sleep(1)
        hide_keyboard()


def open_money():
    shell(f'am force-stop {APP}')
    open_app()
    tap('^Money$')


def set_up_money(salary=False):
    open_money()
    tap('^Set up$')
    expect('', kind='EditText')
    # The card has no limit here. One number for it must be enough to count from.
    fill(('50000', '90000'))
    if salary:
        scroll_to('from the next one on')
        for which, words in ((-2, '85000'), (-1, '1')):
            touch(fields()[which])
            shell(f'input text {words}')
            time.sleep(1)
            hide_keyboard()
    picture('money-set-up')
    tap('^Save$')
    expect('₹50,000')
    expect('₹90,000')


def write_money(words, then):
    """A written sentence is shown for checking, saved, and still there after the app was stopped."""
    open_money()
    speaks = find('^Speak$', wait=2)
    tap('^Speak$' if speaks else '^Write$')
    # The first press asks for the microphone. Writing works all the same when that is refused.
    if speaks and find('record audio', wait=4):
        tap("^Don.t allow$")
        expect('may not use the microphone')
    fill((words,))
    tap('^Check it$')
    expect('Is this right')
    picture('money-check')
    tap('^Save$')
    expect(then)
    open_money()
    expect(then)
    picture('money')


def speak_money():
    """The real way from the microphone button to the entry. Only what is heard is pretended."""
    use_test_keyboard()
    shell('pm grant com.dearday.penkeyboard android.permission.RECORD_AUDIO')
    # Refused twice before, so Android would not ask any more.
    shell(f'pm clear-permission-flags {APP} android.permission.RECORD_AUDIO user-set user-fixed')
    print('    this Android understands speech by itself:', can_hear())
    open_money()
    if not find('^Speak$', wait=5):
        # Tells Android that its own recogniser is the pretended one.
        print('    ', shell('cmd overlay fabricate --target android --name Ear android:string/config_defaultOnDeviceSpeechRecognitionService '
                            '0x03 com.dearday.penkeyboard/.PretendEar; cmd overlay enable --user 0 com.android.shell:Ear', check=False))
        time.sleep(5)
        print('    and now:', can_hear())
        open_money()
        expect('^Speak$')
    shell('settings delete global pretend_ear')
    can_hear()
    tap('^Speak$')
    if find('record audio', wait=4):
        tap('^While using the app$')
    expect('Nothing was heard')
    picture('money-nothing-heard')
    can_hear()
    shell("settings put global pretend_ear '400 rupees for petrol by credit card'")
    tap('^Speak$')
    expect('Is this right')
    picture('money-heard')
    expect('Petrol')
    tap('^Save$')
    expect('₹89,600')
    heard = shell('logcat -d -v raw -s PretendEar:I', check=False)
    print('    the pretend recogniser says:', heard.splitlines())
    if 'listens in en-IN, offline true' not in heard:
        fail('It was not asked for Indian English on the device')


def can_hear():
    """Makes the pretended recogniser Android's own for one minute."""
    said = shell('am instrument --no-hidden-api-checks -w com.dearday.penkeyboard/.UsePretendEar', check=False)
    return ' '.join(re.findall(r'INSTRUMENTATION_RESULT: (.*)', said)) or said


def money_on_real_tablet():
    shell('settings put system accelerometer_rotation 0; settings put system user_rotation 0')
    time.sleep(4)
    print('    screen', size())
    set_up_money(salary=True)
    write_money('250 for lunch by debit card', '₹49,750')
    expect('Closing balance ₹49,750, was ₹50,000')


def money_turned():
    shell('settings put system user_rotation 1')
    time.sleep(4)
    print('    screen', size())
    write_money('1,250 for shoes by debit card', '₹48,500')
    # What was spent before the balance was told is in it already. It counts for the month only.
    write_money('300 for medicine yesterday by debit card', '^₹1,800$')
    expect('₹48,500')
    write_money('cash in 2000 from freelance work', '₹50,500')
    expect('money in ₹2,000, money out ₹1,800, debit ₹1,800, credit card ₹0')  # one month of the chart


def money_in_by_hand():
    """An income under its own button, what every entry did to the balance, and the switch above the list."""
    shell('settings put system user_rotation 0')
    time.sleep(4)
    open_money()
    expect('Closing balance ₹89,600, was ₹90,000')
    expect('Closing balance ₹50,500, was ₹48,500')
    tap('^Money in$')
    expect('Where is it from')
    fill(('4500', 'Rent from tenant'))
    picture('money-in-by-hand')
    tap('^Save$')
    expect('Closing balance ₹55,000, was ₹50,500')
    tap('^Show money in$')
    expect('^Money in ₹6,500$')
    picture('money-only-in')
    if find(r'^Petrol\n', wait=0):
        fail('What was spent is among the money that came in')
    tap('^Show money out$')
    expect(r'^Petrol\n')
    if find(r'^Rent from tenant\n', wait=0):
        fail('What came in is among the money that went out')


def salary_comes_once():
    """The salary was told at the beginning. After each of the next two paydays it is there exactly once, however often the app is opened."""
    shell('settings put system user_rotation 0')
    root()
    open_money()
    before = balance()
    year, month = map(int, shell('date "+%Y %m"').split())
    for turn in (1, 2):
        month += 1
        close_app()
        set_clock(8, 0, day=f'{year + (month - 1) // 12}-{(month - 1) % 12 + 1:02}-01')
        for _ in range(2):
            open_money()
            expect(r'^Salary\n')
            if balance() != before + turn * 85000:
                fail(f'After payday {turn} the balance is {balance()}, before it was {before}')
        print('    on', shell('date "+%d %B %Y"'), 'there is', balance())
        picture(f'money-payday-{turn}')


def balance():
    """What the bank has, by the largest amount on the page."""
    words = [n for n in screen() if re.fullmatch(r'₹[\d,]+', n[0])]
    return int(re.sub(r'\D', '', max(words, key=lambda n: n[5] - n[3])[0]))


def open_goals():
    shell(f'am force-stop {APP}')
    open_app()
    tap(r'(^|\n)Goals$')  # with "Has a question for you" before it while one is open
    expect('^Saving goal$')


def write_in(label, words):
    """Types into the field with this name."""
    if not find(label, wait=2, kind='EditText'):
        scroll_to(label)
    tap(label, kind='EditText')
    shell(f"input text '{words.replace(' ', '%s')}'")
    time.sleep(1)
    hide_keyboard()


def turn_to(rotation):
    shell(f'settings put system accelerometer_rotation 0; settings put system user_rotation {rotation}')
    time.sleep(4)
    print('    screen', size())


def repeat_in_money(amount, title, day):
    """Something that is paid every month, first on a day of the next one."""
    open_money()
    scroll_to('^Enters itself$', at=.4)
    tap('^Add$')
    expect('^What repeats$')
    fill((amount, title))
    scroll_to('^Debit$')
    tap('^Debit$')
    scroll_to('First on')
    tap('First on')
    tap('^Next month$')
    tap(f'^{day}, ')
    tap('^OK$')
    tap('^Save$')
    scroll_to(rf'^{title}\n{day} July', at=.4)


def choose_month(button, month, year=2027):
    """The calendar of months opens a year ahead."""
    scroll_to(button)
    tap(button)
    for _ in range(3):
        if find(f'^{month} {year}$', wait=2):
            break
        tap('^The year before$')
    tap(f'^{month} {year}$')


def loan_and_goal():
    """15 June 2027. The EMI is in Money already. The loan shall be closed two months sooner with an RD, and the car gets what is free then.
    test/screens/goals_path_test.dart does the same without a device."""
    turn_to(0)
    set_up_money(salary=True)
    repeat_in_money('15000', 'Laptop EMI', 5)
    repeat_in_money('25000', 'Rent', 3)
    open_goals()
    expect('What do you save for')
    tap('^Loan$')
    write_in('Which loan is it', 'Laptop loan')
    tap('^Laptop EMI, ₹15,000$')
    write_in('Owed now', '60000')
    scroll_to('With the EMIs alone: October 2027')
    picture('goals-new-loan')
    scroll_to('^By a month I choose$')
    tap('^By a month I choose$')
    choose_month('I want it closed in', 'August')
    write_in('Besides recurring payments', '15000')
    scroll_to('Into an RD, until it covers the rest of the loan\n₹15,000 a month')
    tap('Into an RD, until it covers the rest of the loan')
    scroll_to('₹15,000 a month on top of the EMI\nClosed in August 2027, 2 months sooner')
    picture('goals-new-loan-sooner')
    tap('^Save$')
    expect('₹60,000 owed')
    tap('^Saving goal$')
    write_in('What do you save for', 'Car')
    write_in('Altogether', '100000')
    choose_month('I want to have it in', 'August')
    scroll_to('August 2027 is not possible with what is left')
    tap('^Take October 2027$')
    scroll_to('₹10,000 a month\nTogether with freed money. Without that it would be ₹35,000')
    picture('goals-new')
    tap('^Save$')
    expect('Everything is reached by October 2027')
    expect('^₹30,000$')  # left for goals
    picture('goals')


def goals_turned():
    turn_to(1)
    open_goals()
    expect('Everything is reached by October 2027')
    picture('goals-upright')
    tap('^Car, October 2027$')  # its stop on the road
    tap(r'^\+ ₹5,000$')
    scroll_to('October 2027\nThat is still the same month')  # no more than that is left
    picture('goals-what-if')
    tap('^Close$')
    expect('₹0 of ₹1,00,000')


def spend_more():
    """What the owner asked for most: more is spent, and the date of the car moves by itself."""
    turn_to(0)
    write_money('30000 for shoes by credit card', '₹60,000')
    open_goals()
    expect('Everything is reached by December 2027')
    expect('So far in June. Your own guess was ₹15,000')
    expect('Your goals need ₹10,000 a month more than is left')
    picture('goals-spent-more')


def saved_in_july():
    """The questions on the 1st, and the money that is set aside. The app was closed all the while."""
    turn_to(0)
    root()
    close_app()
    set_clock(9, 30, day='2027-07-01')
    open_goals()
    expect('Did you put ₹15,000 into the RD for Laptop loan')
    expect('Did you save ₹10,000 for Car')
    picture('goals-question')
    tap('^Yes to all of them$')
    expect('Saved for Laptop loan and Car')
    open_goals()
    expect('₹60,000 owed, ₹15,000 in the RD')
    expect('₹10,000 of ₹1,00,000')
    expect('Everything is reached by October 2027')
    if find('Did you', wait=0):
        fail('It asks again')
    open_money()
    expect('^₹1,20,000$')
    expect('₹10,000 of it is set aside for goals. Without that it is ₹1,10,000')


def emi_in_july():
    """Rent and EMI enter themselves in Money once, and the loan knows of it."""
    close_app()
    set_clock(9, 30, day='2027-07-05')
    for _ in range(2):
        open_money()
        expect(r'^Laptop EMI\n')
        expect('^₹80,000$')
        open_goals()
        expect('₹45,000 owed, ₹15,000 in the RD')
    picture('goals-after-emi')


def goals_order():
    """The car above the loan, by sliding it, and back again."""
    for above, below in (('Car', 'Laptop loan'), ('Laptop loan', 'Car')):
        there, moved = (expect(rf'{name}\n[A-Z][a-z]+ 202[78]\n') for name in (below, above))
        if moved[3] < there[3]:
            fail(f'{above} was above before')
        x = moved[2] + 26 * density() // 160  # the dots
        shell(f'input swipe {x} {(moved[3] + moved[5]) // 2} {x} {there[3] - 10} 1500')
        time.sleep(2)
        there, moved = (expect(rf'{name}\n[A-Z][a-z]+ 202[78]\n') for name in (below, above))
        if moved[3] > there[3]:
            fail(f'{above} is still below')
        picture(f'goals-order-{above.split()[0].lower()}')


def density():
    return int(re.findall(r'\d+', shell('wm density'))[-1])


def goals_reminder():
    """It comes at 9 on the day for goals, while the app is closed."""
    open_goals()
    scroll_to('Asks on the 1st of each month', at=.75, start=.55)  # below the list of goals, in the right half
    tap('Asks on the 1st of each month')
    tap('Remind me on that day')
    tap('^Save$')
    if find(r'^Allow$', wait=4):
        tap(r'^Allow$')
    expect('Asks on the 1st of each month, with a reminder')
    close_app()
    set_clock(8, 59, 40, day='2027-08-01')
    if 'Your day for goals' in shell('dumpsys notification --noredact'):
        fail('The reminder came too early')
    if not shown('Your day for goals', wait=60):
        fail('The reminder did not come')
    print('    shown at', shell('date +%H:%M:%S'))
    open_goals()
    expect('2 questions about August 2027')
    tap('^Yes to all of them$')
    expect('Saved for Laptop loan and Car')
    if find('Did you', wait=0):
        fail('It asks again')
    picture('goals-august')


def rd_is_over():
    """After the EMI of August the RD covers the rest. It is paid in once, the loan is closed and its EMI stops."""
    close_app()
    set_clock(9, 30, day='2027-08-05')
    open_goals()
    expect('The RD for Laptop loan is over, with ₹30,000 in it')
    picture('goals-rd-over')
    tap('^Yes$')
    expect('Laptop loan is paid back. ₹30,000 a month goes on to Car')
    open_goals()
    expect('Everything is reached by October 2027')
    scroll_to('Paid back in August 2027', at=.75, start=.55)
    if find('The RD for', wait=0):
        fail('It asks again')
    open_money()
    expect('^₹1,10,000$')
    scroll_to('Extra for Laptop loan', at=.75, start=.55)
    scroll_to('Back from the RD for Laptop loan', at=.75, start=.55)
    scroll_to(r'^Laptop EMI\nHas ended', at=.4, start=.55)
    picture('goals-loan-closed')


def open_food():
    shell(f'am force-stop {APP}')
    open_app()
    tap(r'(^|\n)Food$')
    expect("The day's thali")


def tell(field, words):
    """Types into a field that is there already."""
    touch(field)
    shell(f"input text '{words.replace(' ', '%s')}'")
    time.sleep(1)
    hide_keyboard()


def write_over(field, words):
    """Takes out what is in a field, as with a keyboard, and types something else."""
    touch(field)
    shell('input keyevent KEYCODE_MOVE_END ' + 'KEYCODE_DEL ' * 10)
    shell(f"input text '{words}'")
    time.sleep(1)
    hide_keyboard()
    shown = ', '.join(n[0] for n in fields())
    if not re.search(rf'(^|\n|, ){re.escape(words)}(\n|,|$)', shown):
        fail(f'Wrote "{words}", but the page says "{shown}"')


def eat(search, food, then, measure=None, count=None):
    """Looks for a food and adds it."""
    tap('^Add food$')
    expect('^Add food$')
    tell(fields()[0], search)
    tap(food)
    expect('^Eaten at')
    if measure:
        tap(measure)
    if count:
        write_over(fields()[0], count)
    expect(then)
    tap('^Add$')
    expect('^Done$')
    tap('^Done$')


def food_by_name():
    """Found by its name, counted, added up, and still there after the app was stopped."""
    turn_to(0)
    open_food()
    expect('It fills with what you eat')
    eat('banana raw', r'^Banana, raw\nUSDA', '122 kcal')
    expect(r'Banana, raw\n[\s\S]*122 kcal')
    eat('masoor dal', r'^Dal\nUSDA', 'kcal', count='1')
    picture('food-two')
    open_food()
    expect('^2 foods')
    expect(r'Banana, raw\n[\s\S]*122 kcal')
    scroll_to('^Choline', at=.8, start=.55)
    tap('^Choline')
    expect('Where it came from')
    picture('food-choline')
    tap('^Close$')


def food_label_turned():
    """An unknown barcode is typed in once, with the tablet upright."""
    turn_to(1)
    open_food()
    tap('^Add food$')
    tell(fields()[0], '8901234567890')
    expect('not known yet')
    tap('^Type in the label$')
    expect('A food of your own')
    tell(fields()[0], 'Made up biscuits')
    write_in('^Calories', '480')
    write_in('^Protein', '7.5')
    picture('food-label')
    tap('^Save$')
    expect('^480 kcal$')  # in 100 g
    tap('^Add$')
    tap('^Done$')
    expect(r'Made up biscuits\n[\s\S]*480 kcal')
    picture('food-upright')


def grey_png(path, rows):
    """Writes rows of grey bytes as a picture, without any library."""
    def part(kind, data):
        return struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data))
    size_ = struct.pack('>IIBBBBB', len(rows[0]), len(rows), 8, 0, 0, 0, 0)
    data = zlib.compress(b''.join(b'\0' + bytes(r) for r in rows))
    Path(path).write_bytes(b'\x89PNG\r\n\x1a\n' + part(b'IHDR', size_) + part(b'IDAT', data) + part(b'IEND', b''))


def barcode_png(path, code, thin=5):
    """The lines of an EAN-13 on a light packet."""
    left = ['0001101', '0011001', '0010011', '0111101', '0100011', '0110001', '0101111', '0111011', '0110111', '0001011']
    sides = ['LLLLLL', 'LLGLGG', 'LLGGLG', 'LLGGGL', 'LGLLGG', 'LGGLLG', 'LGGGLL', 'LGLGLG', 'LGLGGL', 'LGGLGL'][int(code[0])]
    other = str.maketrans('01', '10')
    bits = '101' + ''.join(left[int(d)] if s == 'L' else left[int(d)].translate(other)[::-1] for d, s in zip(code[1:7], sides))
    bits += '01010' + ''.join(left[int(d)].translate(other) for d in code[7:]) + '101'
    line = [205] * 120 + [30 if b == '1' else 205 for b in bits for _ in range(thin)] + [205] * 120
    plain = [205] * len(line)
    grey_png(path, [plain] * 180 + [line] * 260 + [plain] * 180)


def give(file, name):
    """Puts a picture or a file where the device looks for them, as the newest."""
    adb('push', str(file), f'/sdcard/Download/{name}')
    # A copied file keeps its old date, and Android's "Recent" leaves out what is older than a few weeks.
    shell(f'touch /sdcard/Download/{name}')
    shell(f'am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Download/{name}', check=False)
    shell('content call --uri content://media --method scan_volume --arg external_primary', check=False)
    time.sleep(3)


def choose_newest_picture(name):
    """Android shows the photos it has without their names in one place, and with them in another."""
    hits = []
    for _ in range(20):
        now = screen()
        hits = [n for n in now if re.search(rf'(?i)({re.escape(name)}|^photo taken|^image taken|^media grid item)', n[0]) and n[5] > n[3]]
        if hits:
            break
        time.sleep(2)
    else:
        fail('The system showed no pictures')
    _, _, l, t, r, b = min(hits, key=lambda n: (n[3], n[2]))
    shell(f'input tap {(l + r) // 2} {(t + b) // 2}')
    time.sleep(3)
    done = find(r'^(Add|Done|Select|Open)( \(1\))?$', wait=0)
    if done and not find('What is it|Looking at it|Eaten at|not known yet', wait=0):
        tap(r'^(Add|Done|Select|Open)( \(1\))?$')


def choose_file(name):
    """In Android's own list of files. It is pressed again only while that list is still open, and the log says so."""
    for press in range(1, 4):
        hit = find(rf'^{re.escape(name)}$', wait=40 if press == 1 else 0)
        if hit:
            _, _, l, t, r, b = hit
            shell(f'input tap {(l + r) // 2} {(t + b) // 2}')
        for _ in range(5):
            time.sleep(1.5)
            if not find('^Show roots$|^Preview the file', wait=0):
                print(f'    {name} was chosen with press {press}')
                return
    fail(f'Android still shows its list of files after {name} was pressed three times')


def allow_camera():
    """Answers Android's question. The app may ask only once. Whether a press was not taken is told too."""
    yes = r'^While using the app$'
    if not find(yes, wait=20):
        fail('Android did not ask whether the app may use the camera')
    picture('food-permission')
    for press in range(1, 5):
        tap(yes)
        time.sleep(2)
        if not find(yes, wait=0):
            break
    log = adb('logcat', '-d', check=False).splitlines()
    asked = [line for line in log if 'START' in line and 'REQUEST_PERMISSIONS' in line]
    print(f'    the camera was allowed with press {press}, asked {len(asked)} times')
    if press > 1 or len(asked) != 1:
        print('   ', '\n    '.join(line for line in log if re.search('REQUEST_PERMISSIONS|GrantPermission|Untrusted|obscur', line))[:3000])
    if find(yes, wait=0):
        shell(f'am force-stop com.google.android.permissioncontroller; pm grant {APP} android.permission.CAMERA')
        fail('The question about the camera stays')
    if len(asked) > 1:
        fail('The app asked more than once')


def food_photo():
    """A picture is chosen, named on the device, and its food added with a small copy of it."""
    turn_to(0)
    give('test/fixtures/banana.png', 'banana.png')
    open_food()
    tap('^Camera$')
    allow_camera()
    expect('Point the camera at your meal')
    expect('What the camera sees', wait=30)
    picture('food-camera')
    tap('^Choose a picture$')
    choose_newest_picture('banana')
    began = time.time()
    expect('These are guesses', wait=60)
    print(f'    named within {time.time() - began:.1f} seconds, this screen reader included')
    guesses = [n[0] for n in screen() if 'Button' in n[1]]
    print('    guesses:', guesses)
    expect('^Banana$')
    print('    memory with the model:', memory())
    picture('food-guesses')
    tap('^Banana$')
    tap(r'^Banana, raw\n')
    tap('^Add$')
    tap('^Done$')
    expect('^4 foods')
    print('    memory after it:', memory())
    picture('food-photo')


def memory():
    return re.search(r'TOTAL PSS:\s+(\d+)|TOTAL\s+(\d+)', shell(f'dumpsys meminfo {APP}')).group(0)


def camera_is_on():
    """Whether Android counts this app among those that use a camera now."""
    told = shell('dumpsys media.camera')
    now = re.search(r'Active Camera Clients:(.*?)(?:Allowed user|\Z)', told, re.S)
    if not now:
        fail('Android does not tell who uses the camera: ' + told[:300])
    return APP in now.group(1)


def camera_goes_off(where, limit=30):
    """Android reports a closed or covered app late on a slow emulator, and the camera's library then takes its time."""
    since = time.monotonic()
    while camera_is_on():
        if time.monotonic() - since > limit:
            told = shell('dumpsys activity activities')
            print('\n'.join('    ' + line.strip()[:200] for line in told.splitlines() if re.search(r'topResumed|ResumedActivity|state=', line))[:2000])
            print('   ', shell('dumpsys media.camera')[:1500].replace('\n', '\n    '))
            fail(f'The camera is still on {where} after {limit} seconds')
        time.sleep(.5)
    print(f'    the camera went off {where} within {time.monotonic() - since:.1f} seconds')


def food_live():
    """The camera itself: a photo is taken and looked at. It is off behind another app and after its page is closed."""
    open_food()
    tap('^Camera$')
    expect('What the camera sees', wait=30)
    time.sleep(2)
    if not camera_is_on():
        fail('The camera is shown, but Android says that it is off')
    shell('input keyevent KEYCODE_HOME')
    camera_goes_off('behind another app')
    shell(f'am start -W -n {APP}/com.dearday.dear_day.MainActivity')
    expect('What the camera sees', wait=30)
    time.sleep(2)
    if not camera_is_on():
        fail('The camera did not come back')
    tap('^Take the photo$')
    expect('These are guesses|could not name it', wait=60)
    picture('food-taken')
    tap('^Another picture$')
    expect('What the camera sees', wait=30)
    tap('^Close$')
    expect("The day's thali")
    camera_goes_off('after its page was closed')


def food_barcode():
    """A barcode in a picture leads to exactly its product, which came with the app."""
    code = '8901063142466'
    barcode_png('barcode.png', code)
    give('barcode.png', 'packet.png')
    open_food()
    tap('^Camera$')
    expect('What the camera sees', wait=30)
    tap('^Choose a picture$')
    choose_newest_picture('packet')
    if find('not known yet', wait=4):
        fail(f'{code} should have come with the app')
    expect('^Eaten at', wait=30)
    expect('Nutri Choice')
    picture('food-barcode')
    print('    found:', next((n[0] for n in screen() if 'kcal' in n[0]), ''))
    tap('^Close$')
    tap('^Close$')


def food_recipes():
    """The Indian recipe file, as the owner brings it in."""
    source = re.search(r"https://raw\S+?INDB\.xlsx", Path('lib/food/ui/recipes_panel.dart').read_text()).group(0)
    with urllib.request.urlopen(source, timeout=60) as answer:
        Path('INDB.xlsx').write_bytes(answer.read())
    give('INDB.xlsx', 'INDB.xlsx')
    Path('INDB.xlsx').unlink()
    open_food()
    tap('^Add food$')
    scroll_to('Bring in a thousand Indian recipes')
    tap('Bring in a thousand Indian recipes')
    tap('^Choose the file$')
    choose_file('INDB.xlsx')
    expect(r'^1,?\d\d\d recipes are on this device', wait=60)
    picture('food-recipes')
    tap('^Close$')
    tell(fields()[0], 'poha')
    expect(r'(?i)poha[\s\S]*\n[\s\S]*recipe')
    picture('food-poha')
    tap('^Close$')


def food_goal():
    """Somebody made up types in the details, and the targets follow. One number of their own wins over the worked-out one."""
    turn_to(0)
    open_food()
    tap('^Work out my targets$')
    tap('^Man$')
    write_in('^Year of birth', '1992')
    write_in('^Weight in kg', '70.5')
    write_in('^Height in cm', '172')
    for choice in ('^I sit, and I exercise or walk', '^Build muscle and lose belly fat$', '^Steady'):
        scroll_to(choice)
        tap(choice)
    picture('food-pace')
    scroll_to('^Fibre, at least')
    print('   ', expect('BMI 23.8')[0])
    picture('food-result')
    tap('^Save$')
    expect('of 2,260 kcal')
    scroll_to('^Selenium', at=.8, start=.55)
    print('   ', expect('^Selenium')[0].replace('\n', ', '))
    expect(r'^Selenium[\s\S]*55.mcg')
    picture('food-selenium')

    open_food()
    expect('of 2,260 kcal')
    tap('^Targets$')
    expect('^Build muscle and lose belly fat, steady$')
    write_in('^Protein', '120')
    tap('^Save$')
    open_food()
    tap(r'^Protein\n')
    expect('of 120.g')
    expect('^Your own number')
    picture('food-protein')
    tap('^Close$')


def food_weight_and_waist():
    """Both with their curve, and still there after the app was stopped."""
    open_food()
    scroll_to('^Add weight$', at=.8, start=.55)
    tap('^Add weight$')
    write_over(fields()[0], '70.1')  # the weight from the details is there already
    tap('^Save$')
    # Its line is below the edge when the finger stopped as soon as the button came into view.
    if not find('70.1 kg on', wait=8):
        scroll_to('70.1 kg on', at=.8, start=.55)
    if not find('^Waist$', wait=2):
        scroll_to('^Waist$', at=.8, start=.55)
    tap('^Waist$')
    tap('^Add waist$')
    tell(fields()[0], '88.5')
    tap('^Save$')
    expect('88.5 cm on')
    scroll_to('Half your height is 86.cm', at=.8, start=.55)
    scroll_to('^Calories a day in', at=.8, start=.55)
    print('   ', expect('^Calories a day in')[0])
    picture('food-waist')
    open_food()
    expect('of 2,260 kcal')
    expect('weight 70.1 kg')
    picture('food-target')


def meal_logs_food():
    """A meal is planned, its food is logged from it, and the meal is ticked by that."""
    turn_to(0)
    set_clock(12, 30)
    open_app()
    tap(r'^Add( activity)?$')
    expect('New activity')
    tell(fields()[0], 'Lunch')
    tap('^Add activity$')
    tap('^Lunch')
    tap('^Log food$')
    expect('^Add food$')
    tell(fields()[0], 'banana raw')
    tap(r'^Banana, raw\nUSDA')
    expect('^Eaten at')
    tap('^Add$')
    expect('^Done$')
    tap('^Done$')
    expect('^Lunch is ticked as done', wait=8)
    picture('links-ticked')
    expect('^Lunch, done$')


def task_in_both():
    """A task of Time stands among the activities. Ticked there, it is done in Time."""
    set_clock(14, 5)
    time.sleep(3)
    tap('^Time$')
    add_task('Report', (20, 30, 70))
    expect('^Mark Report done$')
    tap('^Activity$')
    tap('^Mark Report done$')
    expect('^Report, done$')
    picture('links-day')
    tap('^Time$')
    expect('^Report, done$')
    tap('^Activity$')


def write_about_it():
    """From the task to a page that has its time, and back to it."""
    tap(r'^Report(\n|$)')
    tap('^Write about it$')
    expect('Add how you felt')
    _, _, l, t, r, b = fields()[0]
    x, y = l + (r - l) // 4, t + (min(b, size()[1]) - t) * 2 // 5
    shell(f'input stylus swipe {x} {y} {x + 60} {y + 40} 120')
    end = time.time() + 10
    while 'Hello' not in fields()[0][0]:
        if time.time() > end:
            what_android_says()
            fail(f'The page reads {fields()[0][0]!r}')
        time.sleep(1)
    hide_keyboard()
    tap('^Done$')
    tap(r'^Report(\n|$)')
    expect('^Read what you wrote$')
    picture('links-sheet')
    shell('input keyevent KEYCODE_BACK')
    time.sleep(1)


def whole_day(name):
    """What the steps before left, after the app was stopped. The same is expected in the app it was moved to."""
    shell(f'am force-stop {APP}')
    open_app()
    tap('^Month$')
    expect('15 June, 2 of 2 done')
    tap('^Day$')
    expect('^Lunch, done$')
    tap('^Time$')
    expect('^Report, done$')
    tap('^Reflect$')
    expect(r'(?s)2:\d\d to 2:\d\d pm.*Hello')
    tap(r'(^|\n)Food$')
    expect(r'Banana, raw\n[\s\S]*122 kcal')
    picture(f'links-{name}')


def into_the_real_app():
    """The way the owner takes from the test app to the released one: a backup there, brought back here."""
    global APP
    tap('^Settings$')
    scroll_to('Save a backup', start=.6)
    tap('Save a backup')
    tap(r'(?i)^save$', wait=40)
    expect('Last backup', wait=40)
    adb('install', 'real.apk', timeout=300)
    APP = 'com.dearday.dear_day'
    shell('input keyevent KEYCODE_HOME')
    open_app()
    if not find('Nothing planned', wait=5) or find('Lunch', wait=0):
        fail('The app under its real name does not start empty')
    tap('^Settings$')
    scroll_to('Bring back a backup', start=.6)
    tap('Bring back a backup')
    choose_file(f'Dear Day {date}.dearday')  # the button beside it that shows a preview has this name too
    tap('^Replace everything$', wait=40)
    time.sleep(2)
    scroll_to('Undo the last import', start=.6)
    tap('^Close$')
    whole_day('real-app')
    both = [line for line in shell('pm list packages').splitlines() if 'dearday.dear_day' in line]
    print('   ', *both)
    if len(both) != 2:
        fail('The two apps do not stand side by side')


def use_test_keyboard():
    keyboard = 'com.dearday.penkeyboard/.PenKeyboard'
    if keyboard.split('/')[0] not in shell('pm list packages'):
        adb('install', '-r', KEYBOARD, timeout=300)
    shell('settings put secure show_ime_with_hard_keyboard 1; settings put secure stylus_handwriting_enabled 1')
    shell(f'ime disable {keyboard}', check=False)
    time.sleep(2)
    shell(f'ime enable {keyboard}; ime set {keyboard}')
    time.sleep(2)


def type_on_phone():
    use_test_keyboard()
    type_and_write('phone')


def type_on_tablet():
    shell('wm size 2560x1600; wm density 320')
    time.sleep(4)
    # Without this, a pen stroke did not even reach the keyboard after the size was changed.
    use_test_keyboard()
    try:
        type_and_write('tablet')
    finally:
        shell('wm size reset; wm density reset')


def no_crash():
    log = adb('logcat', '-d', check=False)
    (PICTURES / 'log.txt').write_text(log)
    bad = [line for line in log.splitlines() if re.search(r'E/flutter|E flutter', line) or ('AndroidRuntime' in line and APP in line)]
    bad = [line for line in bad if 'EGL Error: Success' not in line]  # says that nothing went wrong
    # An open bug in Flutter, github.com/flutter/flutter/issues/196978: a letter can be missing for one frame.
    known = [line for line in bad if 'Frame bounds are not present in the atlas' in line]
    if known:
        print(f'    for information only, {len(known)} times:', known[0])
    bad = [line for line in bad if line not in known]
    if bad:
        fail('\n'.join(bad[:20]))


def type_on_real_tablet(turn):
    shell(f'settings put system accelerometer_rotation 0; settings put system user_rotation {turn}')
    time.sleep(4)
    print('    screen', size())
    type_and_write(f'tablet-turned-{turn}')


def reflect_on_real_tablet(turn):
    shell(f'settings put system user_rotation {turn}')
    time.sleep(4)
    reflect(f'tablet-turned-{turn}')


def short_strokes():
    """Each in a note that was not chosen. A stroke that ends before Android is ready is lost."""
    shell('settings put system user_rotation 0')
    time.sleep(4)
    lost = []
    for ms in (400, 250, 180, 120, 120, 120, 80, 80):
        shell(f'am force-stop {APP}')
        open_app()
        tap(r'^Add( activity)?$')
        expect('New activity')
        above_keyboard(0)
        hide_keyboard()
        time.sleep(1)
        scroll_to('^Note$')
        w, h = size()
        for _ in range(2):
            shell(f'input swipe {w // 2} {h * 6 // 10} {w // 2} {h * 3 // 10} 400')
            time.sleep(1)
        try:
            write(-1, ms)
        except Problem as e:
            print(f'    pen, {ms} ms: LOST')
            lost.append(ms)
    if [ms for ms in lost if ms >= 120]:
        fail(f'These strokes were lost, in ms: {lost}')


step('Install on a clean device', install)
if problems:
    raise SystemExit(1)
if sys.argv[4:] == ['tablet']:
    use_test_keyboard()
    step('Type and write with a pen on a tablet', lambda: type_on_real_tablet(0))
    step('The same with the tablet turned', lambda: type_on_real_tablet(1))
    step('Write and draw a reflection, stop the app, find it again', lambda: reflect_on_real_tablet(0))
    step('The same with the tablet turned', lambda: reflect_on_real_tablet(1))
    step('Eight strokes from long to very short', short_strokes)
    step('Plan two tasks and slide one above the other with the pen', slide_with_the_pen)
    step('No crash was logged', no_crash)
    raise SystemExit('PROBLEMS:\n' + '\n'.join(problems) if problems else print('Everything worked.'))
if sys.argv[4:] == ['money']:
    use_test_keyboard()
    step('The first balances and a written sentence', money_on_real_tablet)
    step('Another one with the tablet turned', money_turned)
    step('A spoken sentence', speak_money)
    step('An income by hand, and the switch above the list', money_in_by_hand)
    step('The salary comes once on every payday', salary_comes_once)
    step('No crash was logged', no_crash)
    raise SystemExit('PROBLEMS:\n' + '\n'.join(problems) if problems else print('Everything worked.'))
if sys.argv[4:] == ['goals']:
    use_test_keyboard()
    step('An EMI from Money becomes a loan with a wished month, and a car gets what is possible', loan_and_goal)
    step('The same with the tablet turned, and a little more tried out', goals_turned)
    step('More is spent, and the car moves by itself', spend_more)
    step('The questions on the 1st, and what is set aside', saved_in_july)
    step('The EMI counts by itself, once', emi_in_july)
    step('Slide a goal above another', goals_order)
    step('The reminder on the day for goals', goals_reminder)
    step('The RD is over and closes the loan', rd_is_over)
    step('No crash was logged', no_crash)
    raise SystemExit('PROBLEMS:\n' + '\n'.join(problems) if problems else print('Everything worked.'))
if sys.argv[4:] == ['food']:
    use_test_keyboard()
    step('A food is found by its name, counted and added up', food_by_name)
    step('An unknown barcode is typed in from its label, with the tablet turned', food_label_turned)
    step('A picture is named on the device', food_photo)
    step('A photo is taken, and the camera let go', food_live)
    step('A barcode in a picture leads to its product', food_barcode)
    step('The Indian recipe file is brought in', food_recipes)
    step('Targets follow from the details and the goal, and a number of one\'s own wins', food_goal)
    step('The weight and the waist', food_weight_and_waist)
    step('No crash was logged', no_crash)
    raise SystemExit('PROBLEMS:\n' + '\n'.join(problems) if problems else print('Everything worked.'))
if sys.argv[4:] == ['links']:
    use_test_keyboard()
    step('Food logged from a meal ticks the meal', meal_logs_food)
    step('A task of Time stands in Activity and is ticked there', task_in_both)
    step('Something is written about it', write_about_it)
    step('Everything is still there after the app was stopped', lambda: whole_day('test-app'))
    step('Everything moves into the app under its real name', into_the_real_app)
    step('No crash was logged', no_crash)
    raise SystemExit('PROBLEMS:\n' + '\n'.join(problems) if problems else print('Everything worked.'))
step('A new app starts empty', starts_empty)
step('Add an activity with a reminder', first_activity)
step('The reminder comes at its minute while the app is closed', reminder_while_closed)
step('The activity is still there after closing, and can be ticked', still_there)
step('No reminder for something already done', none_when_done)
step('A reminder comes back after the app was force-stopped', forced_stop)
step('Save a backup, remove something, and bring it back', backup_and_back)
step('A reminder survives a restart of the device, without opening the app', restarted_by_a_person)
step('A sudden power cut minutes after installing', power_cut)
step('Plan two tasks, close the app, find the same plan and slide one above the other', plan_tasks)
step('Tablet size', tablet_size)
step('Type and write with a pen on a phone', type_on_phone)
step('Write and draw a reflection, stop the app, find it again', lambda: reflect('phone'))
step('The first balances of Money', set_up_money)
step('A written sentence becomes an entry', lambda: write_money('250 for lunch by debit card', '₹49,750'))
step('Type and write with a pen on a tablet held sideways', type_on_tablet)
step('No crash was logged', no_crash)
if problems:
    raise SystemExit('PROBLEMS:\n' + '\n'.join(problems))
print('Everything worked.')
