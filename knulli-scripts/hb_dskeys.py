#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# hb_dskeys.py - DraStic button helper. How to turn it on: README.md, "DraStic button helper".
"""(2026-10-10): DS(DraStic) 버튼 도우미 (기기: /userdata/system/claude/hb_dskeys.py)

1) DS 메뉴 = M+B (레트로아크와 같게). 원래 DraStic 은 M 을 누르는 순간 메뉴를 열어서
   M+볼륨(밝기)·M 꾹(배터리)·M+START(끄기)를 쓸 때마다 메뉴가 떴다.
   drastic.cfg 에서 패드 M(controls_b[CONTROL_INDEX_MENU])을 65535(안 씀)로 바꾸고, 이 도우미가 M 을 누른 채 B 를 누르면
   가상 키보드 Home(drastic.cfg controls_a[CONTROL_INDEX_MENU] = 330 = Home)을 보낸다.
   (10/10 21:4x) 메뉴를 열기 전에 게임 안 팝업 글(/tmp/hb_osd.txt, M 꾹 배터리 등)을 비우고 2프레임 기다린다.
   DraStic 메뉴는 화면을 넘기지(pan) 않아서, 열 때 떠 있던 팝업 글이 메뉴 위에 그대로 남았다.
2) 끄기 (10/10 21:4x 바꿈): 다른 프로그램(우리 기기의 ds_quit.py · 이 저장소에는 없음)이 /tmp/hb_dskeys.quit 를 만들면 가상 키보드 '3'
   (drastic.cfg controls_a[CONTROL_INDEX_QUIT] = 51 = '3', DraStic 원래 '끄기' 키)을 보낸다 → 메뉴를 거치지 않고 바로 꺼짐.
   예전에는 메뉴를 열고 맨 밑 Exit 까지 내려갔다(3.5초, 메뉴가 보임).
3) 같은 방법으로 /tmp/hb_dskeys.menu 를 만들면 메뉴 열기(Home) — 키 '3' 이 안 먹을 때 쓰는 예비 길.
4) (12/30) M+Y = 상태 저장 · M+X = 불러오기 · M+→ = 빨리 감기(레트로아크와 같게). 단축키 버튼(HOT)이 SELECT 인 drastic.cfg(KNULLI 의 RG35XX Pro 기본값)는
   SELECT+R1 · L1 로만 되던 것 → 가상 키보드 '0' · '1' · '2'(controls_a 의 SAVE_STATE 48 · LOAD_STATE 49 · FAST_FORWARD 50)를 보냄.
   SELECT 쪽도 그대로 됨. HOT 이 이미 M 인 설정(KNULLI 의 다른 H700 기종 기본값)은 DraStic 이 직접 하므로 보내지 않음(두 번 되지 않게).
- (10/10 21:4x 뺌) 오른쪽 스틱(펜)을 쓰면 터치 화면을 자동으로 크게 바꾸던 것(L2 팝업 확대가 기본).
- advanced_drastic/launch.sh 가 DraStic 보다 먼저 띄운다(가상 키보드가 DraStic 시작 전에 있어야 SDL 이 잡음).
- 패드는 막지(grab) 않는다. DraStic 이 30초 안에 안 뜨거나 뜬 뒤 꺼지면 스스로 끝난다.
끄기: /userdata/system/claude/hb_dskeys.off (그때는 drastic.cfg 의 controls_b[CONTROL_INDEX_MENU] 를 1035 로 되돌려야 M 으로 메뉴가 열림)
기록: /tmp/hb_dskeys.log (램)"""
import os
import select
import subprocess
import time
import xml.etree.ElementTree as ET
from evdev import InputDevice, UInput, ecodes as e, list_devices

OFF = '/userdata/system/claude/hb_dskeys.off'
ES_INPUT = '/userdata/system/configs/emulationstation/es_input.cfg'
REQ = '/tmp/hb_dskeys.menu'
REQ_QUIT = '/tmp/hb_dskeys.quit'
OSD_TEXT = '/tmp/hb_osd.txt'
CFG = '/userdata/system/configs/advanced_drastic/config/drastic.cfg'
LOG = '/tmp/hb_dskeys.log'
PAN = '/sys/class/graphics/fb0/pan'


def log(msg):
    try:
        with open(LOG, 'a') as f:
            f.write(time.strftime('%H:%M:%S ') + msg + '\n')
    except OSError:
        pass


def pad_codes():
    """es_input.cfg 에서 이 기기 패드의 버튼 코드. 없으면 RG35XX Pro 값."""
    want = {'hotkey': 312, 'b': 305, 'x': 307, 'y': 306}
    found = {}
    try:
        for ic in ET.parse(ES_INPUT).getroot().iter('inputConfig'):
            if ic.get('type') != 'joystick':
                continue
            m = {}
            for i in ic.iter('input'):
                if i.get('name') in want and i.get('code'):
                    m[i.get('name')] = int(i.get('code'))
            found[ic.get('deviceName')] = m
    except (OSError, ET.ParseError, ValueError, TypeError):
        pass
    return want, found


def find_pad():
    want, found = pad_codes()
    devs = []
    for path in sorted(list_devices()):
        try:
            d = InputDevice(path)
        except OSError:
            continue
        devs.append(d)
    # (12/30) 게임기 본체 패드를 먼저: 카드의 es_input.cfg 에 본체 이름이 없는 기기에서 외부 패드만 듣던 것
    devs.sort(key=lambda d: not (d.name.startswith('Anbernic') and d.name.endswith('Controller')))
    pick = next((d for d in devs if d.name in found or d.name.startswith('Anbernic') and d.name.endswith('Controller')), None)
    for d in devs:
        if d is not pick:
            d.close()
    if pick:
        c = dict(want); c.update(found.get(pick.name, {}))
        return pick, c
    try:
        return InputDevice('/dev/input/event1'), want
    except OSError:
        return None, None


def state_keys(name):
    """4) 를 켤지: drastic.cfg 의 단축키 버튼(HOT)이 이 패드의 M 이 아니고, 키보드 0 · 1 · 2 가 저장 · 불러오기 · 빨리 감기일 때만."""
    hot = 11
    try:
        for ic in ET.parse(ES_INPUT).getroot().iter('inputConfig'):
            if ic.get('type') == 'joystick' and ic.get('deviceName') == name:
                hot = next((int(i.get('id')) for i in ic.iter('input') if i.get('name') == 'hotkey'), hot)
    except (OSError, ET.ParseError, TypeError, ValueError):
        pass
    try:
        with open(os.environ.get('HB_DS_CFG') or CFG, encoding='utf-8', errors='replace') as f:   # (12/30) 게임별 설정이 있으면 그것(launch.sh 가 알려 줌)
            v = dict(l.strip().split(' = ', 1) for l in f if l.startswith('controls_') and ' = ' in l)
    except OSError:
        return False
    a = lambda n: v.get('controls_a[CONTROL_INDEX_%s]' % n)
    return (v.get('controls_b[CONTROL_INDEX_HOT]') != str(1024 + hot)
            and (a('SAVE_STATE'), a('LOAD_STATE'), a('FAST_FORWARD')) == ('48', '49', '50'))


def running():
    return subprocess.call(['pidof', 'drastic'], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL) == 0


def clear_osd():
    """게임 안 팝업 글을 비움 → hb_dsosd.so 가 다음 화면 넘길 때 그 자리를 원래대로 되돌림."""
    try:
        if os.path.getsize(OSD_TEXT) > 0:
            open(OSD_TEXT, 'w').close()
            return True
    except OSError:
        pass
    return False


def flipping(sec):
    """화면이 넘어가고 있는지. 게임 중에는 프레임마다 넘어가고 DraStic 메뉴에서는 멈춤(0.15초에 9번 / 0번으로 잼)."""
    def pan():
        try:
            with open(PAN) as f:
                return f.read()
        except OSError:
            return ''
    a = pan(); end = time.monotonic() + sec
    while time.monotonic() < end:
        time.sleep(0.005)
        if pan() != a:
            return True
    return False


def take(path):
    if not os.path.exists(path):
        return False
    try:
        os.remove(path)
    except OSError:
        pass
    return True


def main():
    if os.path.exists(OFF):
        return
    pad, c = find_pad()
    if pad is None:
        log('no pad')
        return
    states = state_keys(pad.name)
    ui = UInput({e.EV_KEY: [e.KEY_HOME, e.KEY_7, e.KEY_3, e.KEY_0, e.KEY_1, e.KEY_2]}, name='hb-dskeys-kbd')
    take(REQ); take(REQ_QUIT)
    log('start pad=%s "%s" codes=%s states=%s' % (pad.path, pad.name, c, states))

    def tap(key):
        ui.write(e.EV_KEY, key, 1); ui.syn(); time.sleep(0.05)
        ui.write(e.EV_KEY, key, 0); ui.syn()

    def open_menu(why):
        nonlocal ff, wait_menu, again
        if ff:                 # (12/30) DraStic 메뉴는 '2' 를 버림 → 빨리 감기를 먼저 끄고 메뉴를 엶(안 그러면 켜진 채 남음)
            ff = False; tap(e.KEY_2); time.sleep(0.05)
        wait_menu = True       # M 을 뗐다가 다시 누를 때까지 → 를 빨리 감기로 받지 않음
        if clear_osd():
            time.sleep(0.07)   # 2~3프레임: 떠 있던 팝업 글을 지운 화면이 넘어간 뒤 메뉴
        tap(e.KEY_HOME); log(why + ' -> menu')
        again = [time.monotonic() + 0.25, 1, 0]

    # (12/30) 빨리 감기를 막 끈 뒤에는 DraStic 이 메뉴 키를 가끔 놓침 → 화면이 계속 넘어가면(= 아직 게임) 다시 누름.
    # again = [볼 때, 누른 횟수, 메뉴로 본 횟수]. 그사이 버튼을 누르면(메뉴를 고르거나 닫음) 그만둠
    again = None
    menu_held = ff = wait_menu = False
    last_state = (0, 0.0)  # (12/30) 마지막 저장 · 불러오기 버튼과 시각: Y 와 X 가 겹쳐 눌리면 저장 뒤 바로 불러오기가 나가던 것
    t0 = time.monotonic()
    while not running():
        if time.monotonic() - t0 > 30:
            log('drastic never started'); ui.close(); return
        time.sleep(0.3)
    last_check = time.monotonic()
    log('drastic up')
    try:
        while True:
            r, _, _ = select.select([pad.fd], [], [], 0.1)
            now = time.monotonic()
            if r:
                for ev in pad.read():
                    if again and (ev.type == e.EV_KEY and ev.value == 1 or ev.value and ev.type == e.EV_ABS
                                  and ev.code in (e.ABS_HAT0X, e.ABS_HAT0Y)):
                        again = None
                    if ev.type == e.EV_KEY:
                        if ev.code == c['hotkey']:
                            menu_held = ev.value != 0
                            if ev.value == 1:
                                wait_menu, last_state = False, (0, 0.0)   # MENU 를 다시 누른 것은 따로 누른 것
                        elif ev.code == c['b'] and ev.value == 1 and menu_held:
                            open_menu('M+B')
                        elif states and menu_held and ev.value == 1 and ev.code in (c['y'], c['x']):
                            if ev.code != last_state[0] and now - last_state[1] < 0.5:
                                log('Y/X too close: ignored')
                                continue
                            last_state = (ev.code, now)
                            tap(e.KEY_0 if ev.code == c['y'] else e.KEY_1)
                            log('M+Y -> save' if ev.code == c['y'] else 'M+X -> load')
                    elif states and ev.type == e.EV_ABS and ev.code == e.ABS_HAT0X:
                        if menu_held and ev.value == 1 and not ff and not wait_menu:
                            ff = True; tap(e.KEY_2); log('M+right -> fast forward')
                        elif ff and ev.value != 1:
                            ff = False; tap(e.KEY_2); log('right up -> normal speed')
            if again and now >= again[0]:
                if flipping(0.1):
                    if select.select([pad.fd], [], [], 0)[0]:
                        continue   # 재는 사이에 버튼이 들어옴(메뉴를 바로 닫았을 수 있음) → 그것부터 읽음
                    again = [time.monotonic() + 0.25, again[1] + 1, 0] if again[1] < 6 else None
                    if again:
                        tap(e.KEY_HOME); log('menu key again (%d)' % again[1])
                else:
                    again = [time.monotonic() + 0.2, again[1], again[2] + 1] if again[2] < 2 else None
            if take(REQ_QUIT):
                again = None
                clear_osd()
                tap(e.KEY_3); log('request -> quit key 3')
                take(REQ)
            elif take(REQ):
                open_menu('request')
            if now - last_check > 1.0:
                last_check = now
                if not running():
                    break
    except OSError as ex:
        log('pad error %s' % ex)
    ui.close()
    log('end')


if __name__ == '__main__':
    main()
