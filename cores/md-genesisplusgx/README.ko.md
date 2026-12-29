<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-off.svg" height="44" alt="English"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-on.svg" height="44" alt="한국어 (선택됨)"></a></p>

# Genesis Plus GX 고침 — 어긋나지 않는 메가드라이브 넷플레이

> 상태 저장에서 빠진 값을 채운 Genesis Plus GX 예요. 레트로아크 넷플레이는 상대가 누를 버튼을 어림해서 먼저 돌리고, 틀리면 몇 장을 되감아 다시 돌려요. 순정 코어로는 다시 돌린 장면이 매번 조금씩 달랐고, 메가드라이브 게임 여섯에 하나꼴로 두 기기의 화면이 서로 달라졌어요.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/md-genesisplusgx-linux-aarch64.zip) &nbsp; [← 전체 코어](../../README.ko.md)

| | |
|---|---|
| 코어 파일 | `genesisplusgx_libretro.so` (리눅스 aarch64, 6,026,104 바이트, strip 한 파일) |
| 판 | 코어가 알리는 판 `v1.7.4-302fe82-hb3` (코어 이름 `Genesis Plus GX`) |
| md5 | `ffd7f6bde946ffb23fea11a1a2b13163` |
| sha256 | `d28b2aa44b8165526699f75d3b5b0f10c319c4dc22a52142aad1551055842b8d` |
| 원본 | [libretro/Genesis-Plus-GX](https://github.com/libretro/Genesis-Plus-GX) @ [`302fe82`](https://github.com/libretro/Genesis-Plus-GX/commit/302fe82fccbe2e036c3e13891db6513982a497ac) (2024-02-27). KNULLI 에 든 순정 코어와 같은 커밋이에요 |
| 라이선스 | Genesis Plus GX 라이선스: **비상업이라 팔 수 없고**, 고친 판은 소스 전체를 함께 내야 해요(아래 라이선스 참고) |
| 소스 전체 | 같은 릴리즈의 [`source-md-genesisplusgx.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-md-genesisplusgx.tar.xz) |
| 시험한 기기 | Anbernic RG35XX Pro · KNULLI |

## 무엇을 하나

- **뭐가 문제였나.** Genesis Plus GX 의 상태 저장은 게임을 이어서 할 만큼은 충분해요. 다만 작은 값 몇 개를 빼놓아요. 넷플레이는 그보다 더 정확해야 해요. 되감은 뒤 다시 돌린 장면이 상대 기기의 장면과 똑같아야 하거든요. 그런데 빠진 값 때문에 똑같지 않았어요. 게임 안의 시계가 조금 다른 순간에 가고, 무작위로 뽑는 수가 달라지고, 두 사람이 더는 같은 경기를 보지 않게 됐어요.
- **얼마나 자주.** 저희 목록에 있는 메가드라이브 2인 이상 게임 82개를 돌리면서 60장마다 8장씩 되감고, 사람이 보게 되는 화면을 모두 되감지 않은 것과 견줬어요. **82개 가운데 14개에서 다른 화면이 나왔고**, 심한 것은 그 뒤로 모든 장이 달랐어요. 상태 저장은 81개에서 달랐어요. 저희가 지어 본 가장 새 원본(`5d0164b`, 2026-12-25)은 12개와 81개였어요.
- **고친 뒤에는 0개와 0개예요.** 게임마다 네 지점(60 · 600 · 1500 · 3000번째 장)에서 같은 시험을 했더니 82개 모두 화면도 상태도 같았어요. 저희 목록의 마스터시스템 게임 15개도 같아요.
- **SG-1000 (hb3, 2026-12-29).** 전에는 이 글에 SG-1000 게임은 문제가 없다고 적었는데, 틀린 말이었어요. 그때 시험은 코어 하나 안에서 되감는 것이라 이 문제가 보이지 않았어요. 넷플레이 손님처럼 다른 코어가 하고 있는 게임의 상태를 받아 이어 하게 해 보니, SG-1000 게임 32개 가운데 14개가 서로 달라졌어요. 일시정지 버튼을 누르고 있었는지가 상태에 없어서, 양쪽이 버튼을 누른 순간을 다르게 알았던 거예요. 셋째 패치를 걸면 32개 모두 같아요.
- **소리가 덜 튀어요.** 상태를 불러올 때마다 소리 변환 버퍼를 비워서, 넷플레이나 미리 돌리기(run-ahead)를 쓰면 작은 잡음이 났어요. 이 두 경우에는 버퍼를 그대로 이어 써요.
- **혼자 할 때는 그대로예요.** 넷플레이나 미리 돌리기를 쓰지 않으면 화면과 소리가 한 장도 다르지 않아요.

## 무엇을 바꿨나

`302fe82` 위에 패치 세 장을 걸어요.

| 순서 | 파일 | 하는 일 |
|---|---|---|
| 1 | [`0001-vdp-fifo-timing-during-dma.patch`](patches/0001-vdp-fifo-timing-during-dma.patch) | 원본에서 가져온 거예요. 저희가 바탕으로 쓰는 커밋 뒤에, 원본이 DMA 중 VDP 쓰기 대기열의 시각 계산을 새로 썼어요. |
| 2 | [`0002-netplay-complete-states-and-sound.patch`](patches/0002-netplay-complete-states-and-sound.patch) | 저희가 만든 거예요. 상태에서 빠진 값을 채우고, 넷플레이와 미리 돌리기 때 소리 변환 버퍼를 지켜요. |
| 3 | [`0003-pause-button-in-the-state.patch`](patches/0003-pause-button-in-the-state.patch) | 저희가 만든 거예요. SG-1000 과 마스터시스템의 일시정지 버튼을 누르고 있는지를 상태에 담아요. |

두 번째 패치가 상태에 더 담는 값은 이래요.

- 68000 이 메모리를 다시 채울 다음 시각. 가장 큰 원인이었고 모든 게임에 영향을 줬어요.
- YM2612 가 바쁨 상태에서 풀리는 시각
- 6버튼 패드와 멀티탭이 버튼을 세는 값
- VDP 쓰기 대기열이 바이트 단위인지, 그리고 붙잡아 둔 H/V 카운터
- Z80 이 마지막으로 명령을 읽은 시각
- 직렬 EEPROM 칩의 속 상태(일부 스포츠 게임이 여기에 저장해요)

이 값들은 맨 뒤에 표시와 함께 붙어요. **전에 저장한 상태도 그대로 열리고**, 새로 저장한 상태를 순정 코어에서도 열 수 있어요.

넷플레이와 미리 돌리기 때만은 카트리지의 저장 메모리도 상태에 담아요. 되감아 다시 돌리는 장에서 한 저장이 두 번 적히지 않게 하려는 거예요. 보통 상태 저장은 지금처럼 게임 세이브를 건드리지 않아요.

## 코어 옵션

더하거나 바꾼 것이 없어요.

## KNULLI 에 넣기

[릴리즈](https://github.com/Squirbie/handheld-link-cores/releases)에서 `md-genesisplusgx-linux-aarch64.zip` 을 받아 풀어요. 순정 코어를 같은 이름으로 바꾸는 거라 `knulli.conf` 와 메뉴는 그대로예요. 게임을 끄고 넣어요.

```sh
HB=/userdata/system/hanbang_cores/genesisplusgx_libretro.so
mkdir -p /userdata/system/hanbang_cores
cat > $HB.new < genesisplusgx_libretro.so       # 먼저 md5 가 ffd7f6bd… 인지 확인
chmod 755 $HB.new && mv -f $HB.new $HB && sync
mount -o remount,rw /
ln -sfn $HB /usr/lib/libretro/genesisplusgx_libretro.so
knulli-save-overlay
```

- **되돌리기.** 오버레이 쪽 경로로 지워요: `rm /overlay/overlay/usr/lib/libretro/genesisplusgx_libretro.so && knulli-save-overlay` 뒤에 다시 켜요. 보이는 경로(`/usr/lib/libretro/…`)를 지우면 오버레이가 "지워진 파일"로 적어서 코어가 아예 사라지니 조심하세요.
- 넷플레이를 하려면 두 기기에 **같은 파일**을 넣어요. 한쪽만 넣어도 연결은 되지만 전처럼 서로 어긋나요.

### 다른 기기 · 운영체제

이 `.so` 는 **aarch64 리눅스**용이고 Cortex-A53 에 맞춰 지었어요. 다른 CPU 나 운영체제에서는 패치로 다시 지어야 해요.

## 소스에서 짓기

아래 명령을 파일(예: `build.sh`)로 저장해 `sh build.sh` 로 돌리세요. 한 줄이라도 실패하면 거기서 멈춰서, 패치가 안 얹혔는데 빌드로 넘어가는 일이 없어요.

```sh
set -e        # 한 줄이라도 실패하면 거기서 멈춰요

# 패치(이 저장소)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/md-genesisplusgx"

# 기준 커밋의 원본
git clone https://github.com/libretro/Genesis-Plus-GX.git
cd Genesis-Plus-GX
git checkout 302fe82fccbe2e036c3e13891db6513982a497ac

# 패치를 차례대로 얹기
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1

make -f Makefile.libretro platform=unix CC="cc -mcpu=cortex-a53" GIT_VERSION="-302fe82-hb3"      # Debian 12 aarch64, gcc 12
strip genesis_plus_gx_libretro.so
# KNULLI 에서는 파일 이름이 genesisplusgx_libretro.so 예요
```

- 줄바꿈이 윈도우 꼴인 파일이 많고 패치도 그 꼴 그대로예요. `git apply` 대신 `patch` 를 쓴다면 `patch -p1 --binary` 로 얹으세요.

## 알려진 한계

- 이 저장소의 게임기어 케이블 코어([`gg-genesisplusgx-dual`](../gg-genesisplusgx-dual/README.ko.md))는 다른 파일이에요. 두 게임기를 나름의 방법으로 맞춰 돌리기 때문에 이 고침이 필요 없어요.
- 32X 게임은 다른 코어(PicoDrive)로 돌아요. 저희가 고친 것은 [`md32x-picodrive`](../md32x-picodrive/README.ko.md) 에 있어요.
- 메가 CD 는 램 카트리지와 디스크 위치를 따로 가지고 있어서, 저희 목록에 있는 것만 확인했어요.

## 원본에 보냈나

보내지 않았어요. 원작자는 2026년 10월에 이 값 두 개를 넣자는 PR([ekeeke/Genesis-Plus-GX#672](https://github.com/ekeeke/Genesis-Plus-GX/pull/672))을 닫았어요. 상태 저장은 한 박자까지 똑같게 하려는 것이 아니고, 미리 돌리기 같은 쓰임은 libretro 쪽에서 다룰 일이라고 했어요. 인공지능으로 만든 PR 은 그만 보내 달라고도 해서 그 뜻을 따라요. 아래 라이선스대로라면 누구든 이 패치를 가져가 쓸 수 있어요.

## 라이선스

Genesis Plus GX 는 자체 **비상업 라이선스**예요([`LICENSES/Genesis-Plus-GX_LICENSE.txt`](../../LICENSES/Genesis-Plus-GX_LICENSE.txt)). 팔거나 상업적으로 쓸 수 없고, 고친 판은 소스 전체를 함께 내야 해요. 이 파일의 소스 전체(패치 세 장을 얹은 것)는 같은 릴리즈의 [`source-md-genesisplusgx.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-md-genesisplusgx.tar.xz) 에 있어요. 패치도 같은 조건이에요. 코어를 다른 사람에게 줄 때는 소스도 함께 주세요.
