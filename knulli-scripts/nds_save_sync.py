# SPDX-License-Identifier: GPL-3.0-or-later
# nds_save_sync.py - Keeps DS saves in step between DraStic, melonDS DS and DSperate.
#   2026-12-29: an empty or cut-off save is never copied over a good one, and a save that has not changed since the last
#   start does not replace the current one just because a wrong clock gave it a newer date.
"""KNULLI game hook helper: keeps DraStic (.dsv) and melonDS DS (.srm) saves of the same NDS game in sync.
Called by /userdata/system/scripts/nds_save_sync.sh with: gameStart|gameStop system emulator core rom.
On gameStart the save for the emulator about to run is refreshed from the other emulator's save
when that one is newer and different. The replaced file is kept once as <name>.sync-bak.
(12/29) 옮기지 않는 때: 건너편 세이브가 비었거나 쓰다 끊긴 크기일 때 · 지난번에 켤 때 본 것과 내용이 같을 때(그 뒤로 안 바뀐 옛 세이브 —
시계가 틀려 날짜만 새것이어도 이번 세이브를 덮지 않음). 본 내용의 지문은 <name>.sync-seen 에 적어 둠."""
import os
import shutil
import struct
import sys
import time

event, system, emulator, core, rom = (sys.argv[1:] + [''] * 5)[:5]
base = os.path.splitext(os.path.basename(rom))[0]
DSV = f'/userdata/saves/nds/advanced_drastic/saves/{base}.dsv'
SRM = f'/userdata/saves/nds/{base}.srm'
TEXT = b'|<--Snip above here to create a raw sav by excluding this DeSmuME savedata footer:'
TAG = b'|-DESMUME SAVE-|'


def raw_of(data):
    return data[:-122] if len(data) >= 122 and data.endswith(TAG) else data


def dsv_of(raw):
    n = len(raw)
    addr = 1 if n <= 512 else 2 if n <= 65536 else 3
    return raw + TEXT + struct.pack('<6I', n, n, 0, addr, n, 0) + TAG


def read(p):
    with open(p, 'rb') as f:
        return f.read()


def raw_in(p):
    return raw_of(read(p)) if os.path.isfile(p) else b''


def good(raw):
    """DS 세이브 칩 크기(512바이트부터 2의 거듭제곱)인가 — 빈 파일 · 쓰다 끊긴 파일을 거름."""
    return len(raw) >= 512 and len(raw) & (len(raw) - 1) == 0


def write(p, data, keep):
    os.makedirs(os.path.dirname(p), exist_ok=True)
    if keep:   # 빈 파일로 지난 .sync-bak 을 덮지 않음
        write(p + '.sync-bak', read(p), False)
    with open(p + '.sync-tmp', 'wb') as f:
        f.write(data)
        f.flush()
        os.fsync(f.fileno())
    os.replace(p + '.sync-tmp', p)


def log(msg):
    print(time.strftime('%Y-%m-%d %H:%M:%S'), emulator, base, msg)


if event == 'gameStart' and system == 'nds' and base:
    src, dst, name = (SRM, DSV, 'melonDS save -> DraStic') if 'drastic' in emulator else (DSV, SRM, 'DraStic save -> melonDS')
    raw = raw_in(src)
    if good(raw):
        import hashlib   # 건너편 세이브가 있을 때만(대개는 없음 — 켜는 시간 아끼기)
        old = raw_in(dst)   # 비면(파일이 없거나 0바이트) 날짜와 상관없이 옮김
        now = hashlib.md5(raw).hexdigest()
        try:
            seen = read(dst + '.sync-seen').decode()
        except (OSError, ValueError):
            seen = ''
        if old and len(raw) != len(old):
            log('서로 다른 길이의 저장 보존')
            sys.exit(0)
        if raw != old and (not old or (now != seen and os.path.getmtime(src) > os.path.getmtime(dst))):
            write(dst, dsv_of(raw) if dst == DSV else raw, old)
            log(name)
        if now != seen:
            write(dst + '.sync-seen', now.encode(), False)
    elif os.path.isfile(src):
        log(f'{name} skipped: bad save size {len(raw)} ({os.path.basename(src)})')
