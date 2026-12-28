<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-off.svg" height="44" alt="English"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-on.svg" height="44" alt="한국어 (선택됨)"></a></p>

# PCSX ReARMed 고침 — 어긋나지 않는 플레이스테이션 넷플레이

> 두 기기가 시간을 똑같이 세고, 이어서 하는 데 필요한 값을 상태에 모두 담는 PCSX ReARMed 예요. 순정 코어로는 철권 3 같은 게임을 넷플레이로 하다 보면 두 화면이 조금씩 달라질 수 있었어요.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/ps1-pcsx-rearmed-linux-aarch64.zip) &nbsp; [← 전체 코어](../../README.ko.md)

| | |
|---|---|
| 코어 파일 | `pcsx_rearmed_libretro.so` (리눅스 aarch64, 1,636,768 바이트) |
| 판 | 코어가 알리는 판 `r24l-9aefd42-hb1` (코어 이름 `PCSX-ReARMed`) |
| md5 | `2a27dec526a066f09ae30b2a89fac48e` |
| sha256 | `965f2dfb2128b293c774f8c3a5da2a1634fe11a00693781787b5dd92df4a816f` |
| 원본 | [libretro/pcsx_rearmed](https://github.com/libretro/pcsx_rearmed) @ [`9aefd42`](https://github.com/libretro/pcsx_rearmed/commit/9aefd427e47e1cdf94578e1913054bc14a44bab6) (2024-02-14). KNULLI 에 든 순정 코어와 같은 커밋이에요 |
| 라이선스 | GPL-2.0 |
| 시험한 기기 | Anbernic RG35XX Pro · KNULLI |

## 무엇을 하나

- **뭐가 문제였나.** 레트로아크 넷플레이는 상대가 누를 버튼을 어림해서 먼저 돌리고, 틀리면 몇 장을 되감아 다시 돌려요. 다시 돌린 장면은 상대 기기의 장면과 똑같아야 해요. 그런데 걸리는 것이 두 가지 있었어요. 동적 재컴파일러는 어느 부분을 먼저 옮겼는지에 따라 같은 코드의 시간을 조금 다르게 세는데, 되감고 나면 그 순서가 바뀌어요. 그리고 상태 저장에서 소리와 타이머에 관한 값이 몇 개 빠져 있었어요.
- **얼마나 자주.** 둘 이상이 하는 게임 열두 개를 골라, 넷플레이 손님처럼 다른 코어가 하고 있는 게임의 상태를 받아 이어 하게 하고 6장마다 8장씩 되감았어요. 순정 코어로는 600장 안에 **12개 가운데 3개가 서로 달라졌어요**. 철권 3, 파이널 판타지 9, 테일즈 오브 데스티니예요. 철권 3은 600장 가운데 140장이 달랐어요.
- **고친 뒤에는 12개 모두 0장이에요.** 화면도 소리도 같아요. 그 가운데 여섯 개는 멀티탭을 꽂은 채로 두 지점에서 900장씩 더 돌렸고 결과는 같았어요.
- **상태를 불러와도 음악이 건너뛰지 않아요.** 재생을 기다리던 CD 음악과 XA 음악을 이제 상태에 모두 담아요. 전에는 일부만 들어갈 자리가 있었어요.
- **혼자 할 때.** 재컴파일러는 전과 똑같이 움직여요. 바뀐 방식은 넷플레이 때만 켜져요. 저희 목록에 있는 플레이스테이션 게임 50개를 기기에서 순정 코어와 이 코어로 3,600장씩 돌려 보니, 모든 장의 화면이 같고 속도도 같았어요.

## 무엇을 바꿨나

`9aefd42` 위에 패치 두 장을 걸어요.

| 순서 | 파일 | 하는 일 |
|---|---|---|
| 1 | [`0001-one-entry-per-block-in-netplay.patch`](patches/0001-one-entry-per-block-in-netplay.patch) | 넷플레이 중에는 옮긴 블록에 맨 앞으로만 들어가게 해요. 그래서 세는 시간이 앞서 무엇을 옮겼는지에 따라 달라지지 않아요. |
| 2 | [`0002-complete-states.patch`](patches/0002-complete-states.patch) | 상태 저장에서 빠진 값을 채워요. |

두 번째 패치가 하는 일은 이래요.

- 재생을 기다리는 CD · XA 음악, 소리 보간 버퍼에 든 값의 종류, 메모리 카드의 "카드가 바뀌었음" 표시, CPU 가 쓰고 남은 한 박자 아래의 시간을 상태에 담아요.
- 상태를 불러올 때 멀쩡한 타이머를 건드리지 않아요. 옛 상태의 타이머를 고쳐 주는 코드가 멀쩡한 것까지 손댔거든요.
- 저장할 때도 불러올 때와 똑같이 명령 캐시를 비워서, 두 쪽이 같은 방식으로 이어 가요.
- CD 소리를 왼쪽에서 오른쪽으로 섞는 크기를 엉뚱한 곳에서 읽던 것을 고쳤어요. 원본에서 가져온 고침이에요.

새 값은 비어 있던 자리와 맨 뒤에 표시와 함께 들어가요. **전에 저장한 상태도 그대로 열려요**(게임 여섯 개를 1,129장씩 돌려 확인했어요).

## 코어 옵션

더하거나 바꾼 것이 없어요.

## KNULLI 에 넣기

[릴리즈](https://github.com/Squirbie/handheld-link-cores/releases)에서 `ps1-pcsx-rearmed-linux-aarch64.zip` 을 받아 풀어요. 순정 코어를 같은 이름으로 바꾸는 거라 `knulli.conf` 와 메뉴는 그대로예요. 게임을 끄고 넣어요.

```sh
HB=/userdata/system/hanbang_cores/pcsx_rearmed_libretro.so
mkdir -p /userdata/system/hanbang_cores
cat > $HB.new < pcsx_rearmed_libretro.so       # 먼저 md5 가 2a27dec5… 인지 확인
chmod 755 $HB.new && mv -f $HB.new $HB && sync
mount -o remount,rw /
ln -sfn $HB /usr/lib/libretro/pcsx_rearmed_libretro.so
knulli-save-overlay
```

- **되돌리기.** 오버레이 쪽 경로로 지워요: `rm /overlay/overlay/usr/lib/libretro/pcsx_rearmed_libretro.so && knulli-save-overlay` 뒤에 다시 켜요. 보이는 경로(`/usr/lib/libretro/…`)를 지우면 오버레이가 "지워진 파일"로 적어서 코어가 아예 사라지니 조심하세요.
- 넷플레이를 하려면 두 기기에 **같은 파일**을 넣고, 바이오스와 디스크 이미지도 같은 것을 써요.

### 다른 기기 · 운영체제

이 `.so` 는 **aarch64 리눅스**용이고 Cortex-A53 에 맞춰 지었어요. 다른 CPU 나 운영체제에서는 패치로 다시 지어야 해요.

## 소스에서 짓기

```sh
git clone https://github.com/libretro/pcsx_rearmed
cd pcsx_rearmed
git checkout 9aefd427e47e1cdf94578e1913054bc14a44bab6
git submodule update --init
patch -p1 --binary < /path/to/patches/0001-one-entry-per-block-in-netplay.patch
patch -p1 --binary < /path/to/patches/0002-complete-states.patch
make -f Makefile.libretro platform=unix CC="cc -mcpu=cortex-a53" GIT_VERSION="-9aefd42-hb1"      # Debian 12 aarch64, gcc 12
```

## 알려진 한계

- 넷플레이 중에는 재컴파일러가 일을 조금 더 해요. RG35XX Pro 에서 게임 50개를 재 보니 한 장에 평균 2.6ms 걸리던 것이 3.0ms 가 됐어요. 한 장에 쓸 수 있는 시간은 16.7ms 예요.
- 이 코어와 순정 코어의 상태는 크기가 같고, 서로의 상태를 열 수 있어요. 순정 코어는 새로 담은 값을 그냥 지나쳐요(같은 게임 여섯 개로 확인했어요).
- 저희 목록에 있는 게임만 확인했어요. 다른 게임에서 화면이 달라지면 게임 이름과 함께 이슈를 남겨 주세요.

## 원본에 보냈나

아직 보내지 않았어요. 원본의 지금 코드(`e18c574`, 2026-12-13)도 상태를 불러올 때 멀쩡한 타이머를 건드려요. CD 소리 크기 고침은 원본에 이미 들어 있어요. 원본의 지금 코드에 타이머 고침만 넣어 지어 봤는데, 세 게임에서 그림이 어긋나는 것은 그대로였어요. 상태에 빠진 값이 더 있기 때문이에요. 보내려면 두 번째 패치의 나머지도 지금 코드에 맞춰 옮겨야 해요.

## 라이선스

PCSX ReARMed 는 GNU GPL 2판이고([`LICENSES/pcsx_rearmed_COPYING`](../../LICENSES/pcsx_rearmed_COPYING)), 이 패치도 같아요. 위 원본 커밋에 패치 두 장을 더한 것이 이 파일의 소스 전체예요.
