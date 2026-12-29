<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-off.svg" height="44" alt="English"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-on.svg" height="44" alt="한국어 (선택됨)"></a></p>

# PicoDrive: 어긋나지 않는 32X 넷플레이와 되감기

> 32X 상태를 빠짐없이 저장하는 PicoDrive 예요. 레트로아크 넷플레이는 상대가 누를 버튼을 어림해서 먼저 돌리고, 틀리면 몇 장을 되감아 다시 돌려요. 그런데 *Cosmic Carnage* 와 *Star Wars Arcade* 에서는 다시 돌린 장면이 처음과 달라서 두 기기의 화면이 점점 어긋났어요. 원인 가운데 하나는 혼자 할 때도 *Cosmic Carnage* 의 캐릭터 그림을 틀리게 그렸어요.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/md32x-picodrive-linux-aarch64.zip) &nbsp; [← 전체 코어](../../README.ko.md)

| | |
|---|---|
| 코어 파일 | `picodrive_libretro.so` (리눅스 aarch64, 2,242,872 바이트, strip 한 파일) |
| 판 | 코어가 알리는 판 `2.05-ea492cc` (코어 이름 `PicoDrive`) |
| md5 | `3502da39d22b92416e1cf6caaa97256b` |
| sha256 | `5bc768db04420b6b3183f627f773e0895e950201d632253b5e323a5702de5095` |
| 원본 | [libretro/picodrive](https://github.com/libretro/picodrive) @ [`ea492cc`](https://github.com/libretro/picodrive/commit/ea492ccde64acd11eb0e492001b9274d4d410d90) (2026-12-23) |
| 라이선스 | PicoDrive 라이선스(MAME 방식): **비상업이라 팔 수 없고**, 고친 판은 소스 전체를 함께 내야 해요(아래 라이선스 참고) |
| 소스 전체 | 같은 릴리즈의 [`source-md32x-picodrive.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-md32x-picodrive.tar.xz) |
| 시험한 기기 | Anbernic RG35XX Pro · KNULLI, 그리고 리눅스 aarch64 가상 머신 |

## 무엇을 하나

32X 에는 SH2 라는 CPU 가 두 개 있어요. PicoDrive 는 게임을 돌리면서 SH2 코드를 ARM 코드로 바꾸고(재컴파일러), 바꾼 토막을 모아 두고 다시 써요. 여기에 문제가 세 가지 있었어요.

- **틀린 코드를 다시 썼어요.** *Cosmic Carnage* 는 캐릭터를 그리는 코드를 계속 고쳐 쓰는 게임이에요. PicoDrive 는 전에 바꿔 둔 토막인지를 내용의 16비트 합으로 알아봤는데, 이 코드는 내용이 달라도 합이 같은 경우가 많았어요. 그래서 가끔 다른 토막을 돌렸고, 넷플레이가 아니어도 캐릭터 그림이 틀리게 나왔어요. 이제는 순서까지 따지는 32비트 해시로 견줘요.
- **시간이 지난 일에 따라 달라졌어요.** SH2 코드를 얼마나 돌리고 다른 CPU 로 차례를 넘기는지가, 그 전에 어떤 토막을 바꿔 두었는지에 따라 달랐어요. 방금 상태를 불러온 기기와 몇 분째 돌던 기기는 바꿔 둔 토막이 달라서 *Star Wars Arcade* 가 서로 다르게 흘러갔어요. 이제 상태를 한 번이라도 저장하거나 불러오면, 그때부터 시간은 게임과 기계의 상태만으로 정해져요.
- **상태에 빠진 값이 있었어요.** 다음 일이 일어날 시각, 기다리는 인터럽트, SH2 타이머, PWM 소리의 위치, CPU 가 지켜보며 기다리는 주소 목록이 없었고, 불러온 뒤에 인터럽트 하나가 너무 일찍 왔어요. 이 값들을 상태에 담았어요.

**고친 뒤에는** 가상 머신에서 32X 게임 14개, 메가드라이브 게임 다섯, 마스터시스템 게임 하나를 돌리면서 계속 되감아 봤고, 다른 화면이 하나도 없었어요. 두 번째 시험에서는 돌고 있는 게임의 상태를 다른 코어가 받아 이어서 돌리고, 넷플레이처럼 양쪽이 장마다 상태를 저장하게 했어요. 20개 게임 모두 2,400장 동안 화면과 상태가 같았어요.

**RG35XX Pro 두 대로** *Cosmic Carnage* 와 *Star Wars Arcade* 를 넷플레이로 해 봤고, 두 기기에 같은 장면이 나왔어요.

**속도.** 혼자 할 때는 한 장에 드는 시간이 0.3~2.7% 줄었어요. 넷플레이 때 상태를 저장하는 장은 *Virtua Fighter* 에서 2.8% 더 걸려요.

KNULLI 의 순정 PicoDrive 는 더 옛 판이에요. 그 판에서는 *Virtua Fighter* 의 상태를 불러오면 화면 일부가 빠졌어요. 원본에서 그 뒤에 고쳐졌기 때문에 이 판에도 그 고침이 들어 있어요.

## 무엇을 바꿨나

`ea492cc` 위에 패치 두 장이에요.

| 순서 | 파일 | 하는 일 |
|---|---|---|
| 1 | [`0001-32x-states-for-netplay-and-rewind.patch`](patches/0001-32x-states-for-netplay-and-rewind.patch) | 위의 세 가지를 고쳐요. 바꾸는 파일은 아홉 개예요(`cpu/sh2/compiler.c` 와 `.h`, `pico/32x/`, `pico/state.c`, `pico/pico_int.h`, `platform/libretro/libretro.c`). 상태를 불러올 때도 메모리와 맞는 토막은 버리지 않고 다시 써서 되감기가 가벼워졌어요. |
| 2 | [`0002-states-clear-the-unused-end-of-the-buffer.patch`](patches/0002-states-clear-the-unused-end-of-the-buffer.patch) | 상태 버퍼에서 쓰지 않는 뒷부분을 비워요. 버퍼를 다시 쓰는 프런트엔드에서도 같은 장의 상태끼리 같아져요. 레트로아크는 늘 비운 버퍼를 주기 때문에 달라지는 것이 없어요. **안드로이드 파일에는 들어 있고, 먼저 지은 리눅스 파일에는 없어요.** |

32X 상태의 크기는 679,181 바이트에서 696,094 바이트로 늘었어요. **전에 저장한 상태도 그대로 열려요.**

## 코어 옵션

더하거나 바꾼 것이 없어요.

## KNULLI 에 넣기

[릴리즈](https://github.com/Squirbie/handheld-link-cores/releases)에서 `md32x-picodrive-linux-aarch64.zip` 을 받아 풀어요. 순정 코어를 같은 이름으로 바꾸는 거라 `knulli.conf` 와 메뉴는 그대로예요. 게임을 끄고 넣어요.

```sh
HB=/userdata/system/hanbang_cores/picodrive_libretro.so
mkdir -p /userdata/system/hanbang_cores
cat > $HB.new < picodrive_libretro.so       # 먼저 md5 가 3502da39… 인지 확인
chmod 755 $HB.new && mv -f $HB.new $HB && sync
mount -o remount,rw /
ln -sfn $HB /usr/lib/libretro/picodrive_libretro.so
knulli-save-overlay
```

- **되돌리기.** 오버레이 쪽 경로로 지워요: `rm /overlay/overlay/usr/lib/libretro/picodrive_libretro.so && knulli-save-overlay` 뒤에 다시 켜요. 보이는 경로(`/usr/lib/libretro/…`)를 지우면 오버레이가 "지워진 파일"로 적어서 코어가 아예 사라지니 조심하세요.
- 넷플레이를 하려면 두 기기에 **같은 파일**을 넣어요.

### 다른 기기 · 운영체제

이 `.so` 는 glibc 2.33 이상인 **aarch64 리눅스**용이고 Cortex-A53 에 맞춰 지었어요. 안드로이드용은 지어 둔 파일이 [안드로이드 묶음](../../android/README.ko.md)에 있어요. 다른 CPU 나 운영체제에서는 패치로 다시 지어야 해요.

## 소스에서 짓기

아래 명령을 파일(예: `build.sh`)로 저장해 `sh build.sh` 로 돌리세요. 한 줄이라도 실패하면 거기서 멈춰서, 패치가 안 얹혔는데 빌드로 넘어가는 일이 없어요.

```sh
set -e        # 한 줄이라도 실패하면 거기서 멈춰요

# 패치(이 저장소)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/md32x-picodrive"

# 기준 커밋의 원본
git clone https://github.com/libretro/picodrive.git
cd picodrive
git checkout ea492ccde64acd11eb0e492001b9274d4d410d90
git submodule update --init --recursive

# 패치를 차례대로 얹기
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply --whitespace=nowarn "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1

CFLAGS="-mcpu=cortex-a53 -O3" make -f Makefile.libretro platform=unix ARCH=aarch64 GIT_REVISION=-ea492cc      # Debian 12 aarch64, gcc 12
strip picodrive_libretro.so
```

- 파일 두 개(`pico_int.h` 와 `state.c`)의 줄바꿈이 윈도우 꼴이고, 패치에서 그 파일을 고치는 부분도 그 꼴 그대로예요. `git apply` 대신 `patch` 를 쓴다면 `patch -p1 --binary` 로 얹으세요.
- `cpu/fame/famec.c` 를 GCC 로 지으려면 메모리가 많이 들어요. 저희 2GB 가상 머신으로는 모자랐어요. 공개한 파일은 이 파일 하나만 clang 22 로, 나머지는 GCC 12 로 지었어요.
- 리눅스용 코어 전체를 clang 으로 지었더니 잘못된 명령(illegal instruction)으로 꺼졌어요. 이유는 찾아보지 않았어요. 아래 안드로이드판도 clang 으로 짓는데 이쪽은 잘 돌아가요.

### 안드로이드

원본의 안드로이드용 빌드 파일(`jni/Android.mk`)은 arm64 에서 SH2 재컴파일러를 **꺼 둬요.** 켜고 지으세요.

```sh
# NDK 28, 패치를 건 소스 폴더에서
ndk-build -C jni APP_ABI=arm64-v8a APP_PLATFORM=android-24 APP_LDFLAGS=-Wl,-z,max-page-size=16384 GIT_REVISION=-ea492cc use_sh2drc=1
# libs/arm64-v8a/libretro.so -> picodrive_libretro_android.so
```

이렇게 지은 파일과 위의 리눅스 파일을 안드로이드 에뮬레이터(arm64)에서 견줬어요. 32X 게임 네 개(*Cosmic Carnage* · *Doom* · *Star Wars Arcade* · *Virtua Fighter*)를 2,400장씩 돌렸어요. `use_sh2drc=1` 을 주면 화면과 소리가 리눅스와 같고, 주지 않았을 때보다 네 배쯤 빨라요. 주지 않으면 60장째부터 화면이 달라서, 그렇게 지은 파일은 리눅스판과 함께 할 수 없어요. 두 파일로 열 장마다 여덟 장씩 되감아 보기도 했는데 네 게임 모두 화면이 그대로였어요. 리눅스 파일로 저장한 상태를 안드로이드 파일에서 불러와도 300장 동안 화면이 같았어요. 실제 안드로이드 기기나, 안드로이드와 리눅스 사이의 넷플레이는 해 보지 않았어요.

## 알려진 한계

- 상태를 불러온 뒤, 그러니까 되감은 뒤에도 소리는 완전히 똑같지 않아요. 이 패치 전에도 그랬어요. 화면에는 영향이 없어요.
- 위에 적은 20개 게임만 확인했어요. 어긋나는 게임이 있으면 이름과 함께 이슈로 알려 주세요.
- KNULLI 에서 메가드라이브 게임은 기본으로 [`md-genesisplusgx`](../md-genesisplusgx/README.ko.md) 로 돌아요. 이 코어가 필요한 것은 32X 뿐이에요.

## 원본에 보냈나

아직 보내지 않았어요.

## 라이선스

PicoDrive 는 자체 **비상업 라이선스**예요. 옛 MAME 라이선스와 같은 조건이고, 원문은 원본 파일을 그대로 옮긴 [`COPYING`](COPYING) 에 있어요. 줄이면 이래요.

- **팔거나 상업 제품 · 상업 활동에 쓸 수 없어요.** 이 코어를 넣은 기기나 메모리 카드, 이미지를 파는 것도 마찬가지예요.
- 고친 판은 모든 구성 요소를 포함한 소스 전체를 함께 내야 해요. 위 원본 커밋과 그 서브모듈에 이 패치들을 더한 것이 소스 전체이고, 릴리즈의 소스 묶음에 두 장을 모두 건 채로 들어 있어요. 리눅스 파일은 2번 패치 전에 지었어요. 그 한 장만 빼면 리눅스 파일의 소스가 돼요.
- 라이선스 글과 책임을 지지 않는다는 글은 코어를 옮길 때 늘 함께 있어야 해요.

PicoDrive 의 저작권은 Dave(2004), notaz(2006-2010), irixxxx(2020-2024)에게 있어요. 다른 만든 이들은 원본의 [`AUTHORS`](https://github.com/libretro/picodrive/blob/ea492ccde64acd11eb0e492001b9274d4d410d90/AUTHORS) 파일에 적혀 있어요. 패치도 같은 조건이에요.
