<p align="center"><a href="README.md"><img src="../../../docs/images/lang-en-off.svg" height="44" alt="English"></a><a href="README.ko.md"><img src="../../../docs/images/lang-ko-on.svg" height="44" alt="한국어 (선택됨)"></a></p>

# 더 새로운 소스의 MAME 2003-Plus (안드로이드용, 직접 빌드용)

> [원래 폴더](../README.ko.md)의 같이하기 고침을 2026년 11월의 원본 소스에 옮기고, 플레이스테이션을 바탕으로 만든 오락실 기판(남코 시스템 10, 11, 12와 소니 ZN)을 고치고 빠르게 한 것이에요.

[![Download](https://img.shields.io/badge/download-Android%20arm64-2f81f7?style=for-the-badge&logo=android)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/handheld-link-cores-android-arm64.zip) &nbsp; [← MAME 2003-Plus](../README.ko.md) &nbsp; [← 전체 코어](../../../README.ko.md)

| | |
|---|---|
| 들어 있는 것 | 소스 패치 22장 |
| 안드로이드 파일 | `mame2003_plus_libretro_android.so` (arm64). [안드로이드용](../../../android/README.ko.md) 다른 코어들과 함께 `handheld-link-cores-android-arm64.zip` 에 들어 있어요. 체크섬도 그 안에 있어요 |
| 리눅스 파일 | 이 바탕으로 지은 것은 없어요. 패치로 직접 지으세요 |
| 버전 | 코어가 `dff0ba63-hb16` 으로 표시하고, 안드로이드에서는 `dff0ba63-hb16 Android` 로 표시해요 |
| 원본 | [libretro/mame2003-plus-libretro](https://github.com/libretro/mame2003-plus-libretro) 커밋 [`dff0ba6`](https://github.com/libretro/mame2003-plus-libretro/commit/dff0ba63654f4e93a24182e8aa018b174357a3e8), 전체 해시 `dff0ba63654f4e93a24182e8aa018b174357a3e8` |
| 소스 전체 | 같은 릴리즈의 [`source-arcade-mame2003-plus-newer-base.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-arcade-mame2003-plus-newer-base.tar.xz) |
| 라이선스 | MAME **비상업** 라이선스(MAME 0.78). 쓰는 것은 자유지만 **팔 수 없어요** |
| 시험한 기기 | 리눅스: Anbernic RG DS Plus 두 대(RK3568, Cortex-A55), 바나나OS 0.8.1. 안드로이드: 구글의 arm64 에뮬레이터(안드로이드 16)에서만 돌려 봤고 실제 기기에서는 아직 안 해 봤어요 |

> 이 코어는 MAME 2003-Plus 의 **비공식 수정판**이에요. 이 판의 문제를 원본 개발자에게 물어보지 마세요. ROM · BIOS · 세이브는 들어 있지 않아요.

## 어느 바탕을 쓰면 되나요?

- **RG35XX 계열 + KNULLI**: [원래 폴더](../README.ko.md)를 쓰세요. 원본 커밋 `61305d6` 에 패치 21장을 얹은 것이고, 완성 파일을 그 기기에 맞춰 짓고 시험했어요.
- **안드로이드**: 이 폴더를 쓰세요.
- **다른 리눅스 기기용으로 직접 지을 때**: 최신 원본이 필요하거나 플레이스테이션 계열 기판의 게임을 한다면 이 폴더를 쓰세요. 같이할 사람이 원래 폴더의 완성 파일을 쓴다면 원래 폴더를 쓰세요.

같이하는 두 기기에는 같은 파일을 넣어야 해요. 두 바탕은 상태 저장에 담는 값이 달라서 서로 같이할 수 없고, 상대 쪽에서 저장한 상태도 읽지 못해요.

## 원래 폴더와 다른 점

- **같이하기 저장이 바뀐 곳만 옮겨요 (0011).** 같이하기는 한 장마다 상태를 저장해요. 감샤라는 상태가 8MB 라서 옮기는 데만 16.7ms 가운데 4ms 가 들었는데, 그동안 게임이 실제로 쓰는 양은 0.6MB 가 안 돼요. 이제 코어가 메모리의 어느 쪽(페이지)이 바뀌었는지 기억해 두고 그 쪽만 옮겨요. 0010 과 함께 넣으니 기기 두 대에서 초당 50장이던 것이 60장이 됐어요.
- **상태를 불러와도 번역해 둔 코드를 버리지 않아요 (0007).** 전에는 불러올 때마다 모두 버렸고, 같이하기는 1초에도 여러 번 불러와요.
- **플레이스테이션 계열 기판을 더 빨리 그려요 (0004, 0010).** 남코 시스템 10 도 시스템 11, 12 처럼 재컴파일러를 써요 (0005).
- **감샤라가 멈추지 않아요 (0003).** 인터럽트 하나를 놓쳐서 음악이 끊기고, 이어서 게임도 멈췄어요.
- **사이클 워리어즈와 빅 파이트의 배경이 제대로 나와요 (0002).** 순위 글자가 게임 내내 화면에 남아 있었어요.
- **도중에 들어온 손님이 방장과 똑같이 이어 가요 (0015, 0016).** 252게임 가운데 27게임이 들어온 뒤 300장 안에 갈라졌는데, 이제는 시험한 네 시점 모두에서 하나도 갈라지지 않아요.
- **미드웨이 게임은 되감은 뒤에도 두 기기의 상태가 같아요 (0020).** 상태를 불러올 때마다 늘어나는 숫자가 상태에 들어 있었어요. 그래서 되감은 횟수가 다른 두 기기는 같은 장인데도 상태가 1바이트 달랐어요(모탈 컴뱃 2, 배틀토드). 레트로아크는 이것을 게임이 갈라진 것으로 보고 상태를 다시 보내요.
- **나중에 단 오류 처리기를 지우지 않아요 (0021).** 0011 은 SIGSEGV 처리기로 메모리를 지켜봐요. 같이하기가 끝나면 옛 처리기를 되돌려 놓는데, 그 사이에 프로그램의 다른 곳에서 단 것이 있어도 덮어썼어요.
- **남아 있던 값으로 시작하던 메모리를 비워요 (0022).** 원본의 [`1f12287`](https://github.com/libretro/mame2003-plus-libretro/commit/1f122870bf48a1eb97128584f4c2ea96a723296a)(PR #2264)에서 일부를 가져왔어요. 체인 리액션, 찰리 닌자, 매지컬 드롭, 오스만의 EEPROM 과 소리 칩 BSMT2000 의 채널, CPU 의 값, 메모리 영역이에요. 같은 커밋에는 discrete 소리 코드(몬테카를로)와 핏 앤 런, 점프 군의 기계 설정을 바꾼 것도 있는데, 그 부분은 이 패치들에 들어 있지 않아요.

나머지 패치는 원래 폴더의 고침을 옮긴 것이에요. 어느 것에 해당하는지는 [패치 표](#패치)에 적었어요.

## 안드로이드

안드로이드에서 다른 점이 두 가지 있어요. 이 폴더의 패치에는 모두 반영되어 있지만, 다른 소스로 MAME 2003-Plus 를 직접 지을 때는 알아 두셔야 해요.

- **`-ffast-math` 말고 `-ffp-contract=off` 로 지으세요 (0019).** 원본의 `jni/Android.mk` 는 이 커밋에서도 `61305d6` 에서도 `-ffast-math -funroll-loops` 로 지어요. MAME 은 CPU 의 시간을 소수로 재는데, `-ffast-math` 를 쓰면 CPU 가 이따금 한 사이클을 더 돌거나 덜 돌아요. 그래서 소리가 리눅스판보다 조금 늦게 나거나 그림이 한 장 먼저 움직여요. 0019 는 리눅스용 Makefile 과 같은 옵션으로 바꿔요. 그 뒤로는 견주어 본 여섯 게임에서 두 판의 그림과 소리가 같아요.
- **메모리 주소에 꼬리표가 붙어요 (0018).** 안드로이드 11 부터 arm64 에서는 힙 주소의 맨 위 바이트에 꼬리표가 붙어요. 0011 은 메모리를 쓰기 금지로 해 두고 어느 쪽에 썼는지를 시그널 처리 함수가 적는데, 이 함수가 받는 주소에는 꼬리표가 없어요. 그래서 자기가 막아 둔 쪽을 알아보지 못했고, 상태가 2MB 이상인 게임(감샤라, 버추어 파이터 등)이 같이하기 저장 뒤에 처음 메모리를 쓸 때 꺼졌어요. 0018 은 꼬리표를 떼고 견줘요. 리눅스에서는 달라지는 것이 없어요.

**안드로이드 기기와 리눅스 기기의 같이하기**는 해 보지 않았고 권하지 않아요. 두 판의 계산은 같지만, 상태 안에는 그 상태를 만든 빌드의 지문이 들어 있어요. 다른 빌드의 상태를 받으면 코어가 한 번만 울리는 타이머를 불러오지 않아서, 들어온 손님 쪽이 다르게 흘러갈 수 있어요. 같은 파일을 넣은 안드로이드 기기 두 대에는 이 문제가 없지만, 실제 기기 두 대로는 이것도 아직 해 보지 않았어요.

**넣는 법**은 [안드로이드 안내](../../../android/README.ko.md#넣는-법)에 있어요. 정보 파일(`.info`) 이야기도 꼭 읽으세요. 그 단계를 빼면 레트로아크가 이 코어로 넷플레이를 시작하지 않아요.

## 소스에서 빌드

```sh
git clone https://github.com/libretro/mame2003-plus-libretro.git
cd mame2003-plus-libretro
git checkout dff0ba63654f4e93a24182e8aa018b174357a3e8
P=/경로/newer-base/patches
( while read -r p; do git apply "$P/$p" || exit 1; done < "$P/series" ) && echo "all 22 applied"
```

`all 22 applied` 가 나왔을 때만 이어서 하세요. 리눅스용 결과는 `mame2003_plus_libretro.so` 이고, `-ffp-contract=off` 는 Makefile 이 알아서 넣어요.

```sh
make -j4
```

안드로이드용은 같은 폴더에서 지어요. 결과는 `libs/arm64-v8a/libretro.so` 예요.

```sh
ndk-build -j4 -C jni APP_ABI=arm64-v8a APP_PLATFORM=android-21
```

- 우리는 NDK 28.2.13676358 을 써요. 맥에서 이 NDK 를 쓰고, 릴리즈의 소스 묶음과 [`android/build.sh`](../../../android/build.sh) 로 지으면 올려 둔 파일과 똑같은 파일이 나와요. 위의 명령으로 지으면 빌드한 폴더의 경로가 파일에 들어가서 md5 가 달라요.
- 버전 표시는 git 이 보여 주는 짧은 해시로 시작해서, 직접 지으면 `dff0ba6-hb16` 으로 나올 수 있어요.
- arm64 리눅스용을 **zig cc** 로 지을 때는 `__clear_cache` 를 따로 만들어 함께 링크하세요. zig 0.17.1 에 든 것은 명령 캐시를 비운 뒤에 기다리는 명령이 빠져 있어서, 재컴파일러가 옛 코드를 실행할 수 있어요. 감샤라가 이것 때문에 잘못된 명령 오류로 꺼졌어요.

## 패치

[`patches/series`](patches/series) 의 차례대로 거세요. 파일마다 맨 위에 더 긴 설명(영어)이 있어요.

| 패치 | 하는 일 | 원래 폴더 |
|---|---|---|
| [`0001`](patches/0001-states-for-netplay.patch) | 상태에 빠져 있던 값을 담아요. 여러 기판의 CPU 레지스터, 인터럽트 대기줄, 뱅크 값, 비디오 메모리 | 0001, 0005, 0007, 0008, 0012 |
| [`0002`](patches/0002-tatsumi-background-wrap.patch) | 사이클 워리어즈와 빅 파이트의 배경과 도로 | |
| [`0003`](patches/0003-psx-dma-interrupt-flags.patch) | 플레이스테이션 계열 기판의 DMA 인터럽트 표시를 하나씩 지워요 | |
| [`0004`](patches/0004-psx-flat-textured-spans.patch) | 같은 기판에서 음영 없는 텍스처 도형과 스프라이트를 16점씩 그려요 (arm64) | |
| [`0005`](patches/0005-namco-system-10-recompiler.patch) | 남코 시스템 10 에서 재컴파일러를 써요 | |
| [`0006`](patches/0006-psx-smaller-states.patch) | 플레이스테이션 계열 기판의 상태에 두 번 담기던 메모리를 빼요 | |
| [`0007`](patches/0007-psx-recompiler-keeps-code-over-a-load.patch) | 같은 기판에서 상태를 불러와도 재컴파일러의 코드를 남겨요 | |
| [`0008`](patches/0008-short-coin-pulse.patch) | 동전 버튼을 오래 눌러도 6프레임까지만 눌린 것으로 쳐요 | 0014 |
| [`0009`](patches/0009-states-restore-correctly.patch) | 게임을 켠 직후에 불러온 상태도 똑같이 이어져요 | 0015 를 넓힘 |
| [`0010`](patches/0010-psx-rgb565-output.patch) | 플레이스테이션 계열 기판의 화면을 RGB565 로 넘겨요 | |
| [`0011`](patches/0011-netplay-saves-only-written-pages.patch) | 같이하기 저장이 바뀐 메모리 쪽만 옮겨요 | |
| [`0012`](patches/0012-sound-clicks-i8080-interrupts-shackled-pens.patch) | 말소리 칩의 딱딱거리는 잡음, i8080 의 인터럽트 허용 값, 섀클드의 색 | 0016~0018 의 일부 |
| [`0013`](patches/0013-tilemap-rows-namco-road-lines.patch) | 타일맵과 남코 시스템 2 도로를 더 빨리 그려요 | 0020 |
| [`0014`](patches/0014-puzznic-mcu-reply-length.patch) | 퍼즈닉 MCU 의 대답 길이 (원본 PR #2261) | |
| [`0015`](patches/0015-states-after-joining.patch) | 도중에 들어온 손님이 방장과 똑같이 이어 가요 | |
| [`0016`](patches/0016-grand-striker-splash-states.patch) | 그랜드 스트라이커와 스플래시!에도 같은 고침 | 0021 의 일부 |
| [`0017`](patches/0017-deco-cassette-colours-gladiator-black-screen.patch) | 데코 카세트 게임의 타일 색, 글래디에이터의 검은 화면 | 0021 의 일부 |
| [`0018`](patches/0018-tagged-pointers-on-android.patch) | 안드로이드: 꼬리표가 붙은 주소에서도 0011 이 작동해요 | |
| [`0019`](patches/0019-android-same-arithmetic-as-linux.patch) | 안드로이드: `-ffast-math` 대신 `-ffp-contract=off` | |
| [`0020`](patches/0020-midway-states-do-not-count-the-loads.patch) | 미드웨이 게임(TMS34010)의 상태가 몇 번 불러왔는지에 따라 달라지지 않아요 | |
| [`0021`](patches/0021-leave-a-later-sigsegv-handler-alone.patch) | 우리보다 나중에 단 SIGSEGV 처리기를 그대로 둬요 | |
| [`0022`](patches/0022-memory-that-started-with-leftovers.patch) | 남아 있던 값으로 시작하던 메모리를 비우고 시작해요(원본 PR #2264 의 일부) | |

## 어떻게 시험했나

0020 ~ 0022 의 결과는 2026-12-29 에 얻은 것이에요.

- **hb15 와 hb16 견주기**: RG DS Plus 두 대에서 35게임씩, 모두 70게임을 1,500장씩 돌렸어요. 그림은 모두 같았어요. 소리도 같았는데 `canyon` 만 한 번 달랐고, 두 판으로 12번 더 돌렸을 때는 모두 같았어요. 게임마다 세 번 되감은 결과도 두 판이 같아요. `psychic5` 는 hb15 때와 마찬가지로 불러온 상태가 다르게 흘러가는 때가 있어요.
- **0020 을 안드로이드 에뮬레이터에서** 아홉 번씩 되감아 봤어요. 모탈 컴뱃 2 는 매번 1바이트가 달랐는데 이제 한 번도 다르지 않아요. 배틀토드는 8번 다르던 것이 3번으로 줄었어요. 남은 것은 소리 CPU 메모리의 몇 바이트이고, 그 뒤 몇 장은 소리도 달라요(hb15 와 같아요). 그림은 같아요. NARC 는 나아지지 않았어요(9번 가운데 3번).

아래는 모두 앞의 19장(hb15)으로 잰 것이에요.

- **패치**: 새로 받은 `dff0ba6` 에 22장이 차례대로 걸려요 (2026-12-29).
- **RG DS Plus 에서**: 이 패치로 지은 리눅스판(우리 롬 세트 넷을 더한 것)으로 목록의 261게임이 모두 켜져요. 0011 을 만들었을 때 감샤라, 버추어 파이터, 건틀렛 2 를 기기 두 대로 같이해 봤어요.
- **도중에 들어오기 (0015)**: 252게임에서 900, 1600, 2300, 3100장째에 들어가 8장마다 되감았어요. 모든 게임에서 손님의 그림이 방장과 같았어요.
- **바뀐 쪽만 옮기기 (0011)**: 버퍼 40개를 돌려 쓰면서 아무 때나 536번 되감았어요. 저장한 상태와 불러온 상태가 통째로 옮긴 것과 한 바이트도 다르지 않았어요. 우리 목록에서 상태가 2MB 이상인 다섯 게임(`gamshara`, `vf`, `shanghai`, `shangha2`, `dcclub`)으로 봤어요.
- **안드로이드판과 리눅스판**: 에뮬레이터에서 `airwolf`, `bodyslam`, `splash`, `blkdrgon`, `vf`, `gamshara` 의 그림과 소리가 두 판에서 같았어요. 이때 쓴 두 판에도 롬 세트 넷이 더 들어 있었어요.
- **바로 이 패치로 지은 안드로이드판을 에뮬레이터에서**: 11게임을 버튼을 아무렇게나 누르면서 1,800장씩 돌렸더니 그림과 소리가 리눅스판과 같았어요(`airwolf`, `bodyslam`, `galaxian`, `gladiatr`, `gstriker`, `outrun`, `radm`, `splash`, `terraf`, `toki`, `vf`). 여덟 게임(`airwolf`, `gamshara`, `gladiatr`, `gstriker`, `outrun`, `shangha2`, `splash`, `vf`)은 같이하기 때처럼 40장씩 14번 되감았는데, 다시 돈 장면이 모두 처음과 같았어요.
- **아직 안 한 것**: 실제 안드로이드 기기, 안드로이드 레트로아크의 넷플레이, 안드로이드와 리눅스를 섞은 같이하기.

## 한계

- **감샤라는 늘 똑같이 흘러가지는 않아요.** 에뮬레이터에서 같은 버튼으로 1,800장씩 81번 돌렸더니, 네 번은 도중부터 다르게 흘러갔어요. 컴퓨터가 아주 바쁠 때 생기는 것 같아요. 리눅스판도 32번 가운데 두 번 그랬어요. 이유는 아직 모르고, 실제 기기에서도 생기는지 몰라요. 같이하는 중이라면 두 화면이 어긋나게 돼요. 코어 옵션 *MIPS Dynarec* 을 끄고 돌린 20번은 모두 같았지만, 횟수가 적어서 재컴파일러 때문이라고 할 수는 없어요. 이 옵션을 끄면 게임이 느려져요.
- **원래 코어로 저장한 상태**는 저장하는 값의 목록이 그대로인 게임에서만 열려요. 값이 늘어난 기판에서는 이 코어가 거절해요("Incompatible save file"). 이 코어로 저장한 상태는 원래 코어가 모두 거절해요. 코드를 보고 아는 것이고, 게임마다 확인하지는 않았어요.
- 남코 시스템 1 게임(갤러가 '88, 스플래터 하우스), 크라임 파이터즈, 벤데타는 뱅크를 바꿀 때 메모리를 읽고 쓰는 함수도 함께 바꾸는데, 그 선택이 아직 상태에 없어요. 이런 게임은 상태를 불러오면 잘못될 수 있어요.
- 같이하는 도중에 방장이 0011 없이 저장한 2MB 이상의 상태를 불러오면, 크기가 달라서 상대의 접속이 끊겨요. 먼저 혼자 켜서 한 번 불러온 뒤 다시 저장하세요.
- 바뀐 쪽을 따라가는 것은 arm64 리눅스와 안드로이드뿐이에요. 다른 시스템에서는 전처럼 상태를 통째로 옮겨요.

## 라이선스

원래 폴더와 같은 MAME 비상업 라이선스예요. [`LICENSES/mame2003-plus-libretro_LICENSE.md`](../../../LICENSES/mame2003-plus-libretro_LICENSE.md) 를 보세요. 안드로이드 파일의 소스 전체(위 원본 커밋에 이 패치 22장을 건 것)는 같은 릴리즈의 [`source-arcade-mame2003-plus-newer-base.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-arcade-mame2003-plus-newer-base.tar.xz) 에 있어요. 코어를 다른 사람에게 줄 때는 소스도 함께 주세요.
