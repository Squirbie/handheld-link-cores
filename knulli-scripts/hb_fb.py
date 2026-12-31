#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# hb_fb.py - Puts a 640x480 picture on other H700 screens (centred, or rotated on portrait panels).
# hb_joinask.py imports it, so keep the two files together.
"""화면 꼴 공통 (기기: /userdata/system/claude/hb_fb.py) (11/13)
같이하기 창(hb_joinask.py)은 640×480(한 줄 2560바이트 · BGRA) 그림을 /dev/fb0 에 바로 쓴다.
RG35XX Pro 가 아닌 H700 기기 화면에서도 같은 그림이 맞게 보이도록, 실제 화면에 놓는 일만 여기서 한다.
  640×480                    → 그대로(예전과 바이트까지 같음)                                   kind() = 'same'
  그보다 큰 화면              → 가운데에 두고 둘레는 검게(720×480 · 720×720 · HDMI 1280×720)     kind() = 'center'
  480×640(RG28XX 세로 패널)   → 왼쪽으로 90° 돌려서(KNULLI 부팅 그림과 같은 방향)                 kind() = 'rot'
  그 밖                       → 그리지 않음                                                      kind() = 'none'
(11/13 둘째 판) H700 이 아닌 기기(다른 칩의 KNULLI)에서도 깨진 그림이 안 나오게:
  보이는 높이는 현재 화면 설정에서 읽고, 못 읽을 때만 fb0/modes 또는 가상 높이의 반으로 짐작한다.
  화면 버퍼 쪽 수 pages() 만큼만 씀. 그릴 수 없는 꼴(kind() = 'none')이면 부르는 쪽이 그리지 않고 넘어감.
Splash 는 게임 로딩 그림용이고, 이 저장소의 스크립트는 쓰지 않음.
시험: HB_FBGEOM=너비,높이,줄바이트 · HB_FBPAGES=쪽 수 · HB_FBDEV=가짜 화면 파일 · HB_PADDEV=가짜 패드 장치
"""
import os
import re

W, H, STRIDE = 640, 480, 2560
PAGE = STRIDE * H
FB = os.environ.get('HB_FBDEV', '/dev/fb0')


def _mode(f):
    """지원 모드 목록 대신 지금 보이는 가로·세로, 가상 크기, 위치, 픽셀당 비트 수."""
    import fcntl
    import struct
    v = bytearray(160)
    fcntl.ioctl(f, 0x4600, v)  # FBIOGET_VSCREENINFO
    return struct.unpack_from('<7I', v)


def geom():
    """(너비, 보이는 높이, 한 줄 바이트). 못 읽으면 그리지 않음."""
    g = os.environ.get('HB_FBGEOM')
    if g:
        return tuple(int(x) for x in g.split(','))
    try:
        with open('/sys/class/graphics/fb0/virtual_size') as f:
            w, vh = (int(x) for x in f.read().split(','))
        with open('/sys/class/graphics/fb0/stride') as f:
            st = int(f.read())
    except (OSError, ValueError):
        return 0, 0, 0
    try:
        with open(FB, 'rb') as f:
            width, h, vw, height, x, y, bits = _mode(f)
        if (w == width == vw and height == vh and not x and bits == 32
                and 0 < h <= vh and 0 <= y <= vh - h and not y % h and not vh % h):
            return w, h, st
        return 0, 0, 0
    except OSError:
        pass
    h = vh // 2
    try:
        with open('/sys/class/graphics/fb0/modes') as f:
            m = re.match(r'[^:]*:(\d+)x(\d+)', f.readline())
        if m and int(m.group(1)) == w and 0 < int(m.group(2)) <= vh:
            h = int(m.group(2))
    except (OSError, ValueError):
        pass
    return w, h, st


def pages(g=None):
    """화면 버퍼에 든 쪽 수(1 이상). 못 읽으면 0."""
    p = os.environ.get('HB_FBPAGES')
    if p:
        return max(1, int(p))
    if os.environ.get('HB_FBGEOM'):
        return 2
    try:
        with open('/sys/class/graphics/fb0/virtual_size') as f:
            vh = int(f.read().split(',')[1])
        h = (g or geom())[1]
        return vh // h if h > 0 and not vh % h else 0
    except (OSError, ValueError, IndexError, ZeroDivisionError):
        return 0


def kind(g=None):
    fw, fh, st = g or geom()
    if (fw, fh, st) == (W, H, STRIDE):
        return 'same'
    if (fw, fh) == (480, 640) and st >= 480 * 4:
        return 'rot'
    if fw >= W and fh >= H and st >= fw * 4:
        return 'center'
    return 'none'


def page_bytes(g=None):
    fw, fh, st = g or geom()
    return st * fh


def place(frame, g=None, matte=bytes(4)):
    """640×480 BGRA 한 쪽(1,228,800바이트) → 실제 화면 한 쪽 바이트. 못 그리는 화면이면 None."""
    g = g or geom()
    fw, fh, st = g
    k = kind(g)
    if k == 'same':
        return frame[:PAGE]
    if k == 'center':
        xo = (fw - W) // 2 * 4
        yo = (fh - H) // 2
        pad = bytes(st - fw * 4)
        left = matte * (xo // 4)
        right = matte * (fw - W - xo // 4) + pad
        blank = matte * fw + pad
        mid = b''.join(left + frame[r * STRIDE:(r + 1) * STRIDE] + right for r in range(H))
        return blank * yo + mid + blank * (fh - H - yo)
    if k == 'rot':
        # 반시계 90°: 화면 (x', y') = 그림 (639 - y', x') → 화면 한 줄 = 그림의 한 열(위에서 아래)
        px = memoryview(frame[:PAGE]).cast('I')
        pad = bytes(st - 480 * 4)
        return b''.join(px[W - 1 - y2::W].tobytes() + pad for y2 in range(W))
    return None


def grab(page, g=None):
    """실제 화면 한 쪽 → 640×480 BGRA(창 뒤에 깔 배경). place() 의 거꾸로. 못 하는 화면이면 검은 그림."""
    g = g or geom()
    fw, fh, st = g
    k = kind(g)
    if k == 'same':
        return page[:PAGE]
    if k == 'center':
        xo = (fw - W) // 2 * 4
        yo = (fh - H) // 2
        return b''.join(page[(yo + r) * st + xo:(yo + r) * st + xo + STRIDE] for r in range(H))
    if k == 'rot':
        # 그림 (x, y) = 화면 (y, 639 - x) → 그림 한 줄 = 화면의 한 열을 아래에서 위로
        if st != 480 * 4:
            page = b''.join(page[r * st:r * st + 480 * 4] for r in range(W))
        px = memoryview(page[:480 * 4 * W]).cast('I')
        return b''.join(px[y::480][::-1].tobytes() for y in range(H))
    return bytes(PAGE)


def shown_page(saved, g=None):
    """두 쪽을 통째로 읽어 둔 것(saved)에서 지금 보이는 쪽 바이트."""
    g = g or geom()
    pb = page_bytes(g)
    y = 0
    try:
        with open('/sys/class/graphics/fb0/pan') as f:
            y = int(f.read().strip().split(',')[1])
    except (OSError, ValueError, IndexError):
        pass
    off = y * g[2]
    if off < 0 or off + pb > len(saved):
        off = 0
    return saved[off:off + pb]


def pad_device(default='/dev/input/event1'):
    """기기 패드(이름에 Controller · 십자키와 A 단추가 있는 것)의 /dev/input/eventN. 못 찾으면 default(None 을 주면 None)."""
    p = os.environ.get('HB_PADDEV')
    if p:
        return p
    try:
        with open('/proc/bus/input/devices') as f:
            blocks = f.read().split('\n\n')
    except OSError:
        return default
    best = None
    for b in blocks:
        name = ev = ''
        virtual = False
        for line in b.splitlines():
            if line.startswith('N: Name='):
                name = line[8:].strip().strip('"')
            elif line.startswith('S: Sysfs=') and '/virtual/' in line:
                virtual = True                       # 우리가 만든 가상 패드 · 가상 키보드는 빼고
            elif line.startswith('H: Handlers='):
                for tok in line[12:].split():
                    if tok.startswith('event'):
                        ev = tok
        if not ev or virtual:
            continue
        if name.startswith('Anbernic') and name.endswith('Controller'):
            return '/dev/input/' + ev
        if 'Controller' in name and best is None:
            best = '/dev/input/' + ev
    return best or default


class Superseded(Exception):
    """다음 게임이 이미 화면을 넘겨받음."""


class Splash:
    """로딩 전용. 원본 좌표는 640×480, 비교·지우기·부분 쓰기는 실제 화면 좌표.
    with fb: 안에서만 씀. 지난 판의 잔상 정리와 새 판 첫 쓰기가 겹치지 않게 한다.
    """
    def __init__(self):
        import fcntl
        import mmap
        self.f = open(FB, 'r+b', buffering=0)
        self.mm = self.owner = None
        self.fake = bool(os.environ.get('HB_FBGEOM'))
        try:
            if self.fake:
                self.g = geom()
                self.n = pages(self.g)
            else:
                w, h, vw, vh, x, y, bits = _mode(self.f)
                if bits != 32 or x or w != vw or not h or vh % h or y % h or y >= vh:
                    raise ValueError('unsupported framebuffer')
                with open('/sys/class/graphics/fb0/stride') as f:
                    self.g = w, h, int(f.read())
                self.n = vh // h
            self.w, self.h, self.stride = self.g
            self.size = page_bytes(self.g)
            self.kind = kind(self.g)
            if (self.g[:2] not in ((640, 480), (720, 480), (720, 720), (480, 640))
                    or self.kind == 'none' or self.stride > 8192 or self.stride % 4
                    or not 1 <= self.n <= 3):
                raise ValueError('unsupported screen %r x %d' % (self.g, self.n))
            self.bases = range(0, self.size * self.n, self.size)
            self.x = (self.w - W) // 2
            self.y = (self.h - H) // 2
            try:
                self.mm = mmap.mmap(self.f.fileno(), self.size * self.n)
            except (OSError, ValueError):
                pass
            # pid 파일 한 개만 재사용. lock 은 화면을 쓰는 동안만 잡고 대기·그림 준비 중에는 놓는다.
            path = '/tmp/hb_gamesplash.owner' if FB == '/dev/fb0' else FB + '.owner'
            self.owner = os.open(path, os.O_CREAT | os.O_RDWR, 0o600)
            self.token = os.urandom(16)
            fcntl.flock(self.owner, fcntl.LOCK_EX)
            os.pwrite(self.owner, self.token, 0)
            fcntl.flock(self.owner, fcntl.LOCK_UN)
        except Exception:
            self.close()
            raise

    def check(self):
        if os.pread(self.owner, 16, 0) != self.token:
            raise Superseded()

    def __enter__(self):
        import fcntl
        fcntl.flock(self.owner, fcntl.LOCK_EX)
        try:
            self.check()
        except Exception:
            self.__exit__()
            raise
        return self

    def __exit__(self, *args):
        import fcntl
        fcntl.flock(self.owner, fcntl.LOCK_UN)

    def close(self):
        if self.mm is not None:
            self.mm.close()
        if self.owner is not None:
            os.close(self.owner)
        self.f.close()

    def visible(self, y):
        if y < 0 or y % self.h or y >= self.n * self.h:
            raise ValueError('pan changed to %d' % y)
        return y * self.stride

    def pan(self):
        if self.fake:
            return 0
        w, h, vw, vh, x, y, bits = _mode(self.f)
        # DSperate 는 세 번째 장을 보탠다. 크기가 바뀌거나 우리가 쓴 장이 줄면 더 쓰지 않는다.
        if (w, h, vw, x, bits) != (self.w, self.h, self.w, 0, 32) or vh < self.n * h:
            raise Superseded()
        return y

    def read(self, start, size):
        if self.mm is not None:
            return self.mm[start:start + size]
        self.f.seek(start)
        return self.f.read(size)

    def write(self, start, data):
        if self.mm is not None:
            self.mm[start:start + len(data)] = data
        else:
            self.f.seek(start)
            if self.f.write(data) != len(data):
                raise OSError('short framebuffer write')

    def page(self, raw, matte=b'\x11\x0d\x0e\xff'):
        if len(raw) < PAGE:
            raise ValueError('short loading picture')
        return place(raw[:PAGE], self.g, matte)

    def cleared(self, ref):
        """검게 지워진 장 목록, 또는 어느 한쪽에라도 작은 게임 로고 등이 있으면 None."""
        targets = []
        dark = bytes(range(9))
        for base in self.bases:
            data = self.read(base, self.size)
            if data == ref:
                continue
            if len(data) != self.size:
                raise OSError('short framebuffer read')
            if self.stride != self.w * 4:
                data = b''.join(data[y:y + self.w * 4] for y in range(0, self.size, self.stride))
            if any(data[c::4].strip(dark) for c in range(3)):  # 알파 제외
                return None
            targets.append(base)
        return targets

    def show(self, page):
        if len(page) != self.size:
            raise ValueError('wrong page size')
        for base in self.bases:
            self.write(base, page)

    def offset(self, x, y):
        if self.kind == 'rot':
            return (W - 1 - x) * self.stride + y * 4
        return (y + self.y) * self.stride + (x + self.x) * 4

    def rows(self, x, y, rows):
        """진행 막대만 옮김. 세로 패널에서 가로 한 줄은 아래에서 위로 가는 한 열."""
        off = self.offset(x, y)
        if self.kind == 'rot':
            width = len(rows[0]) // 4
            pixels = memoryview(b''.join(rows)).cast('I')
            for i in range(width):
                yield off - i * self.stride, pixels[i::width].tobytes()
        else:
            for i, row in enumerate(rows):
                yield off + i * self.stride, row
