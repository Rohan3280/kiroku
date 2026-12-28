"""Drives the app over adb for testing: tap by text, wait for text, take pictures.
usage: phone.py step [step...]   steps: tap:TEXT hold:TEXT xy:X,Y wait:TEXT[@seconds] shot:NAME sleep:S key:CODE type:TEXT list swipe:x,y,x,y"""
import os, re, subprocess, sys, time, html
ADB = os.path.expandvars(r'%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe')
SHOTS = os.path.join(os.path.dirname(__file__), '..', 'build', 'shots')
def sh(*a): return subprocess.run([ADB, 'shell', *a], capture_output=True).stdout.decode('utf8', 'replace')
def nodes():
    x = sh('uiautomator dump /sdcard/u.xml >/dev/null; cat /sdcard/u.xml')
    out = []
    for n in re.findall(r'<node [^>]*>', x):
        t = html.unescape((re.search(r' text="([^"]*)"', n) or [0, ''])[1] or (re.search(r'content-desc="([^"]*)"', n) or [0, ''])[1])
        b = [int(v) for v in re.findall(r'\d+', re.search(r'bounds="([^"]*)"', n)[1])]
        if t: out.append((t, b))
    return out
def find(text):
    ns = nodes()
    hit = [n for n in ns if n[0] == text] or [n for n in ns if text in n[0]]
    return hit[0][1] if hit else None
for step in sys.argv[1:]:
    k, _, v = step.partition(':')
    if k in ('tap', 'hold'):
        b = find(v)
        if not b: print('NOT FOUND', v, [n[0] for n in nodes()][:40]); sys.exit(1)
        x, y = str((b[0] + b[2]) // 2), str((b[1] + b[3]) // 2)
        sh('input', 'tap', x, y) if k == 'tap' else sh('input', 'swipe', x, y, x, y, '900')
    elif k == 'xy': x, y = v.split(','); sh('input', 'swipe', x, y, x, y, '80')
    elif k == 'swipe': sh('input', 'swipe', *v.split(','), '300')
    elif k == 'key': sh('input', 'keyevent', v)
    elif k == 'type': sh('input', 'text', v)
    elif k == 'sleep': time.sleep(float(v))
    elif k == 'wait':
        t, _, s = v.partition('@'); end = time.time() + float(s or 20)
        while not find(t):
            if time.time() > end: print('TIMEOUT', t, [n[0] for n in nodes()][:40]); sys.exit(1)
            time.sleep(.5)
    elif k == 'shot':
        os.makedirs(SHOTS, exist_ok=True)
        open(os.path.join(SHOTS, v + '.png'), 'wb').write(subprocess.run([ADB, 'exec-out', 'screencap', '-p'], capture_output=True).stdout)
    elif k == 'list':
        for t, b in nodes(): print(b, t)
