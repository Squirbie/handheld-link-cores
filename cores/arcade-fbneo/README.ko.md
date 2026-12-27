<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-off.svg" height="44" alt="English"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-on.svg" height="44" alt="한국어 (선택됨)"></a></p>

# FBNeo — 가벼워진 넷플레이 상태와 고친 입력표

> 기계어 9바이트만 고친 FBNeo 레트로아크 코어예요. Taito F3 넷플레이 상태를 작고 안정적으로 만들고, 한 오락실 게임의 2P 입력표 오류를 바로잡았어요.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-fbneo-linux-aarch64.zip) &nbsp; [← 전체 코어](../../README.ko.md)

| | |
|---|---|
| 코어 파일 | `fbneo_libretro.so`, 77,036,704 바이트, aarch64 리눅스 (릴리스 zip `arcade-fbneo-linux-aarch64.zip` 안에 있어요) |
| 버전 | 버전 표시 `v1.0.0.03 74a979724` 그대로예요(바뀐 바이트는 9개뿐이에요). 원래 코어 `fa5feb62b5d8c4f9a71786bc649409cd` 를 두 단계로 고쳤고, 중간 판 `9e31af9441611566af6d61cee10a1e7b` 를 거쳐 이 파일이 나와요(기록 속 이름: "FBNeo c942499f") |
| md5 | `c942499fc72a61400d4e6a486841fb37`<br>sha256 `49dba24f3742618a8849deffd1ced19f6f4706154dc7df3fce837b54eb1f4d0b` |
| 원본 | [libretro/FBNeo](https://github.com/libretro/FBNeo) 커밋 `74a9797` ("(libretro) update files", 2025-03-01). 같은 커밋이 드라이버가 있는 [finalburnneo/FBNeo](https://github.com/finalburnneo/FBNeo) 에도 있어요. 전체 해시: `74a979724da9a3c4c8986076123c3293861614c5` |
| 라이선스 | FBNeo **비상업** 라이선스. 쓰는 것은 자유지만 **팔 수 없어요**. [라이선스](#라이선스) 참고 |
| 시험한 기기 | Anbernic RG35XX Pro (H700, aarch64, RAM 1GB) · KNULLI · RetroArch 1.22 |

> 이 코어는 FBNeo 의 **비공식 수정판**이에요. 이 판의 문제를 원본 개발자에게 물어보지 마세요. ROM · BIOS · 세이브는 이 저장소에 없어요. ROM 은 직접 가진 것만 쓰세요.

## 무엇을 하나

FBNeo 는 레트로아크의 올인원 오락실 코어예요. 우리는 이 코어를 다시 빌드하지 않고, 기기에 들어 있던 파일에서 9바이트만 직접 고쳐 두 가지 문제를 풀었어요.

- **Taito F3 넷플레이가 갈라지고 무거웠어요.** 넷플레이에서는 방장이 자기 상태를 손님에게 보내요. 그런데 게임 설정과 최고 점수가 든 작은 저장 칩(EEPROM)이 그 상태에 들어 있지 않아서 두 쪽의 값이 달랐고, 곧 화면과 진행이 어긋났어요. 상태도 쓸데없이 컸어요(4.8MB. FBNeo 의 F3 에뮬이 쓰지도 않는 4MB 짜리 DSP 지연 메모리까지 담았거든요). 되감기가 장마다 상태를 복사하기 때문에 방장은 메모리를 약 710MB(가상 머신에서 잰 값) 썼고, 램이 1GB 인 기기에는 버거웠어요. 게다가 되감기 뒤나 손님이 방장 상태를 불러올 때 동전이 사라지거나 어긋나기도 했어요.
- **한 오락실 게임(`grainbow`)에서 2P 위 · 아래가 안 먹었어요.** 2P 의 위(뛰기)와 아래(숙이기)가 아예 동작하지 않았어요. 게임의 입력표에서 다른 단추가 같은 비트를 가리키고 있었기 때문이에요.

고친 곳이 아주 작아서 패치는 소스 패치가 아니라 **파이썬 스크립트 2개**예요.

## 무엇을 고쳤나

원래 코어는 기기 이미지에 들어 있던 파일이에요. md5 `fa5feb62b5d8c4f9a71786bc649409cd`, 버전 표시 `v1.0.0.03 74a979724`, GCC `Ubuntu/Linaro 7.5.0` 로 빌드된 것이에요. 우리가 빌드한 게 아니고, 어느 빌드 서버에서 어떤 명령으로 나왔는지도 확인하지 못했어요. **그래서 바이트 패치는 이 정확한 파일에만 맞아요.**

순서는 원래 코어 `fa5feb62` → 1단계 `patch_fbneo.py` → `9e31af94` → 2단계 `patch_grainbow.py` → **`c942499f`** 예요. 아래 자리(파일 오프셋)는 0부터 센 값이에요.

1. **`eeprom`: EEPROM 이 넷플레이 상태에 실려요** (`patch_fbneo.py`, 파일 오프셋 `0x158ce60` 명령 1개, 실제로 바뀌는 바이트는 `0x158ce62` 하나). `EEPROMScan` 은 `eeprom_data`(EEPROM 1,024바이트)를 미리 실행 맥락(`ACB_RUNAHEAD`, 비트 7)에서만 상태에 담았어요. `tbnz w24,#7` 을 `tbnz w24,#9` 로 바꿔서 넷플레이용 상태 맥락(`ACB_NET_OPT`, 비트 9)으로 옮겼어요. 미리 실행을 안 쓰는 기기에서는 일반 상태 모양이 그대로예요. **이 고침은 F3 만이 아니라 EEPROM 을 쓰는 FBNeo 게임 모두에 적용돼요.**
2. **`dram`: 쓰지 않는 4MB 를 뺐어요** (`patch_fbneo.py`, 파일 오프셋 `0x2743940`, 바이트 2개). Taito F3 `DrvScan` 은 "All Ram" 을 시작부터 `TaitoRamEnd` 까지 담았는데, 여기에 4MB 짜리 `TaitoES5510DRAM` 지연 메모리가 들어 있어요. FBNeo 의 ES5510 은 DSP 를 돌리지 않아서 이 메모리를 쓰지 않아요. `ldr x6,[x4,#2632]` 를 `ldr x6,[x4,#4560]` 로 바꿔, 길이가 `TaitoES5510DRAM` 시작에서 끝나게 했어요. 상태가 4,825,160 에서 631,880 바이트로 줄어요. **F3 게임의 일반 상태 저장 모양도 바뀌어요.** 옛 F3 상태 파일은 못 읽어요.
3. **`coin`: 동전을 '누르는 동안' 신호로** (`patch_fbneo.py`, 파일 오프셋 `0x2742f0c`, 바이트 4개). F3 `DrvFrame` 은 `previous_coin`(앞 장의 동전 값. 상태에 안 담기는 정적 변수)을 써서 '앞 장에 안 눌렀을 때만' 동전을 인정했어요. 그래서 되감기 뒤나 손님이 방장 상태를 불러올 때 동전이 사라지거나 어긋났어요. `ldrb w17,[x9,#48]` 를 `mov w17,#0` 으로 바꿔 앞 장 값이 늘 0 으로 읽히게 했고, 누르는 동안 신호가 그대로 나가요(MAME 의 F3 와 같은 방식이에요).
4. **`grainbow`: 입력표** (`patch_grainbow.py`, 파일 오프셋 `0x29c768` · `0x29c9a8`, 바이트 1개씩). `d_legionna.cpp` 의 `GrainbowInputList` 에서 `P3 Start` · `P4 Start` 가 `P2 Up` · `P2 Down` 과 같은 비트(`DrvJoy1+8` · `DrvJoy1+9`)를 가리켰어요. 표의 재배치 덧셈값 두 개를 `DrvJoy1+8` · `DrvJoy1+9` 에서 `DrvJoy3+8` · `DrvJoy3+9` 로 바꿨어요(`f8` → `d8`, `f9` → `d9`). 진짜 START3 · START4 비트로, 시스템 포트 `0x10074c` 의 `0x0100` · `0x0200` 이고 `DrvJoy3` 비트 8 · 9 예요.

두 스크립트에는 **안전 장치**가 있어요. `patch_fbneo.py` 는 입력 파일 md5 가 `fa5feb62b5d8c4f9a71786bc649409cd` 이고 바꿀 자리의 옛 값이 맞을 때만 바꿔요. `patch_grainbow.py` 는 입력표를 찾아 정확히 하나로 정해질 때만 바꿔요. 아니면 아무것도 쓰지 않고 끝나요.

### 확인한 것 (측정)

| 무엇 | 결과 |
|---|---|
| 스크립트를 순서대로 돌리면 | 원래 코어 `fa5feb62` 가 `9e31af9441611566af6d61cee10a1e7b` 를 거쳐 **`c942499fc72a61400d4e6a486841fb37`** 이 정확히 나오고, 기기에 들어간 파일과 바이트까지 같아요(2026-10-29 다시 확인). |
| F3 넷플레이 (가상 머신에서 레트로아크 1.22.2 두 개를 이어 장마다 상태 CRC 비교) | 원래 코어: EEPROM 이 상태에 없어 손님이 갈라져요. `eeprom` 만: 동전으로 갈라져요. **셋 모두: 3,500장 넘게 게임 상태 갈라짐 없음**(소리 칩 쪽만 달랐어요). 상태 4,825,160 → 631,880 바이트, 방장 메모리 약 710MB → 약 200MB, 상태 저장 한 번 1.08ms → 0.13ms(가상 머신). |
| 함께 쓴 설정 | 게임별 `netplay_input_latency_frames_min=2` · `netplay_input_latency_frames_range=2` (입력 지연 2 / 2). 되감기 횟수가 44~61% 줄었어요. |
| F3 가 아닌 Taito 게임 1종 | 원래 코어에서도 게임 상태가 갈라지지 않았어요(소리 칩 속 값만 달랐어요). 이 패치 대상이 아니에요. |
| 두 기기 실기 | F3 대표 한 판: 동전 · 화면이 같고, 초당 54장(혼자 할 때와 같아요), 방장 램 약 330MB (2026-10-25). 입력표 고침판을 두 기기에 넣고 한 기기에서 켜 확인했어요(2026-10-26). |
| 입력표 고침 | 서비스 메뉴 입력 시험 화면에서 원래 코어는 P3 START 가 `P-2 UP` 칸을, P4 START 가 `P-2 DOWN` 칸을 켰고, 고친 코어는 ST3 · ST4 칸이 켜져요. 40장 입력 시험에서 2P 위 · 아래를 눌렀을 때의 화면 변화 점수가 원래 코어 0 에서 고친 코어 1221 · 1671 이 됐어요. 다른 9게임은 화면 · 상태 해시가 같았어요. |

### 한계

- `eeprom` 고침은 손님 기기의 EEPROM(설정 · 최고 점수)을 **방장 것으로 바꿔 놓아요.** 게임이 끝날 때 손님 기기에 방장 값이 저장될 수 있어서, 손님의 `.nv` · `.fs` 저장 파일을 끝난 뒤 되돌리는 훅을 같이 썼어요([같이 쓰는 스크립트](#같이-쓰는-스크립트) 참고).
- `coin` 고침은 동전 신호 방식이 바뀌어요. 두 기기 크레디트 수가 같아지는 것은 확인했지만, '한 번 누르면 정확히 1 크레디트'인지는 따로 확인한 기록이 없어요.
- `dram` 고침 뒤에는 **F3 게임의 옛 상태 파일을 못 읽어요**(넣기 전에 F3 상태 저장 파일이 두 기기에 0개인 것을 확인했어요).
- 입력표 고침으로 이 게임이 3인용이 되는 건 아니에요. 원작은 2인용이고, P3 · P4 START 는 서비스 메뉴 입력 시험 칸에만 보여요.
- 소스로 새로 빌드해 시험한 것이 아니라 **이미 빌드된 파일을 고친 것**이에요. 소스에서 빌드한다면 `dram` 과 `coin` 은 컴파일해서 시험까지 한 [`patches/fixes/0003-taito-f3-netplay-state.patch`](patches/fixes/0003-taito-f3-netplay-state.patch) 를 쓰세요. [소스에서 빌드](#소스에서-빌드)의 나머지 수정은 바이트 패치와 같은 뜻이지만 직접 컴파일해 보지는 않았어요.

## 소스 패치: 하이퍼스톤 게임 속도

위의 바이트 패치 코어와는 따로이고, 넷플레이와도 상관없는 고침이에요. 1990년대 후반의 한국 퍼즐 · 틀린 그림 찾기 기판은 하이퍼스톤 E1-32 CPU 에 소리는 8051 과 QS1000 을 쓰는데, Cortex-A53 휴대기에서는 절반 속도로 돌았어요. [`0001-faster-hyperstone-mcs51-qs1000.patch`](patches/hyperstone/0001-faster-hyperstone-mcs51-qs1000.patch) 는 libretro/FBNeo 커밋 `a559778` 에 걸리고, 세 가지를 바꿔요.

1. **CPU**: GCC 와 Clang 에서 쓰는 두 번째 명령 처리 고리를 더했어요. 레지스터를 지역 변수로 두고 메모리를 바로 읽어요. 드문 명령은 원래 인터프리터로 넘기고, 시간 조각이 끝나기 전과 타이머가 울리기 전에 멈추기 때문에 인터럽트가 전과 같은 박자에 들어와요.
2. **8051**: 타이머를 명령마다 올리지 않고 모아 뒀다가 필요할 때 맞춰요.
3. **QS1000**: 같은 값이 이어지는 구간은 한 번에 섞어요.

H700(1.5GHz)에서 한 장을 만드는 데 걸린 시간이에요(밀리초, 16.7 이면 제 속도). 게임을 켜 두기만 한 화면이고, 'Speed Hacks' 스위치가 있는 게임은 양쪽 모두 켰어요.

| 세트 | 기기에 원래 있던 코어 | 이 패치를 건 코어 |
|---|---|---|
| `candy` | 40.3 | 17.6 |
| `klondkp` | 41.9 | 13.0 |
| `ironfort` | 33.2 | 14.3 |
| `puzzlekg` | 30.9 | 17.1 |
| `hidctch2` | 29.1 | 13.1 |
| `nhidctch` | 29.0 | 12.7 |
| `hidnctch` | 28.5 | 13.8 |
| `landbrk` | 28.5 | 13.9 |
| `penfan` | 24.2 | 11.5 |
| `hidctch3` | 24.2 | 13.3 |

**어떻게 확인했나**: 같은 소스를 패치 없이 한 번, 걸고 한 번 빌드해서 하이퍼스톤 게임 39개를 정해 둔 입력으로 1,200장씩, 'Speed Hacks' 를 켜고 끄며 돌렸어요. 78번 모두 화면 · 소리 · 마지막 상태 저장이 똑같았어요. 8051 계열을 쓰는 다른 게임 132개도 900장씩 돌려서 똑같은 것을 확인했어요. 같은 컴퓨터에서 걸린 시간은 56% 로 줄었어요.

```sh
git clone https://github.com/libretro/FBNeo && cd FBNeo && git checkout a559778bdc4566fe6fa6c27947a320200faf7778
git apply <이 폴더>/patches/hyperstone/0001-faster-hyperstone-mcs51-qs1000.patch
cd src/burner/libretro && make generate-files && make platform=unix CC=aarch64-linux-gnu-gcc CXX=aarch64-linux-gnu-g++ -j8
```

- Clang 으로 빌드할 때는 `cpu/e132xs/e132xs.o` 에 `-mllvm -enable-tail-merge=0 -mllvm -tail-dup-indirect-size=400 -mllvm -tail-dup-pred-size=40000 -mllvm -tail-dup-succ-size=40000 -mllvm -simplifycfg-sink-common=0` 을 더해 주세요. 그러지 않으면 갈림길이 하나로 합쳐져서 빨라지는 폭이 줄어요.
- 릴리즈에는 이 패치를 건 파일이 따로 없어요. 원본에는 보내지 않았어요. 원본을 돌보는 분들이 작은 기기용 속도 고침은 따로 두는 쪽을 바라기 때문이에요.

**두 번째 패치** [`0002-hyperstone-copy-loops-powerdown-masked-writes.patch`](patches/hyperstone/0002-hyperstone-copy-loops-powerdown-masked-writes.patch) 도 있어요. `0001` 다음에 걸면 돼요.

- 이 게임들은 복사하고, 채우고, 스프라이트 한 줄을 그리는 일이 모두 명령 서너 개짜리 반복문으로 되어 있어요. 이제 그 반복문을 알아보고, 시간 조각 안에 들어가는 만큼을 한꺼번에 해요. 레지스터와 플래그, 메모리, 쓴 시간은 그대로예요.
- 리멘코 게임은 할 일이 없으면 CPU 를 재워요. 전에는 이것을 무시해서 빈 반복문을 계속 돌리고 있었어요.
- 이오리스 게임은 '이 점은 건너뛰기' 표시가 든 점을 하나씩 드라이버 함수로 넘기고 있었어요. 이제 점을 쓰는 자리에서 바로 처리해요.

**세 번째 패치** [`0003-hyperstone-sprite-loop-crazywar-video-writes.patch`](patches/hyperstone/0003-hyperstone-sprite-loop-crazywar-video-writes.patch) 는 `klondkp` 의 스프라이트 반복문과 `crazywar` 가 화면에 쓰는 방식에 같은 일을 해요. 아래 표는 셋을 모두 건 값이에요.

| 세트 | `0001` 만 | 셋 모두 |
|---|---|---|
| `ironfort` | 22.2 | 14.2 |
| `sb2003` | 22.5 | 12.4 |
| `legendoh` | 17.9 | 13.7 |
| `candy` | 18.4 | 9.0 |
| `puzzlekg` | 16.1 | 7.1 |
| `landbrk` | 16.3 | 9.1 |
| `nhidctch` | 13.2 | 8.1 |
| `penfan` | 11.3 | 7.8 |
| `klondkp` | 13.6 | 4.6 |
| `crazywar` | 10.8 | 5.8 |

(한 장에 걸린 밀리초예요. 정해 둔 입력으로 돌린 값이라 위의 표와는 숫자가 달라요.)

## 소스 패치: 자레코 MS32 · 남코 NA/NB · 타이토 TC0480SCP 게임 속도

같은 소스에 거는 두 번째 속도 패치예요. 위의 하이퍼스톤 패치와는 따로예요: [`0001-faster-ymf271-m37710-tc0480scp-namco.patch`](patches/speed/0001-faster-ymf271-m37710-tc0480scp-namco.patch). 게임이 알아챌 수 있는 일은 건너뛰지 않고, 같은 일을 두 번 하던 것만 없앴어요.

1. **YMF271 (MS32, SPI)**: 소리를 섞는 자리를 화면 한 장마다 1초 치나 지우고 있었어요. 이제 바로 쓸 만큼만 지워요.
2. **M37710 (남코 NA-1, NB-1/2, 시스템 11과 22의 소리 CPU)**: 명령 하나마다 타이머 아홉 개를 줄이고 있었어요. 이제 모아 뒀다가 다음 타이머가 울릴 때나 누가 값을 읽을 때 한꺼번에 줄여요. 울릴 수 있는 인터럽트가 없으면 전부 훑지도 않아요.
3. **남코 NB-1/2 와 NA-1 배경**: 지금 그리는 차례의 스프라이트가 없는 줄과 다 비치는 타일은 건너뛰고, 빈 데가 없는 타일은 한 번에 옮겨요.
4. **TC0480SCP (타이토)**: 배경마다 그려 둔 것을 남겨 두고, 바뀐 타일만 다시 그려요.

H700(1.5GHz)에서 한 장을 만드는 데 걸린 시간이에요(밀리초, 16.7 이면 제 속도). 켜 두기만 한 화면과 해 보는 화면 중 무거운 쪽이에요.

| 세트 | 기판 | 기기에 원래 있던 코어 | 이 패치를 건 코어 |
|---|---|---|---|
| `gratia` | Jaleco MS32 | 33.7 | 11.0 |
| `akiss` | Jaleco MS32 | 33.1 | 11.0 |
| `hayaosi3` | Jaleco MS32 | 35.6 | 12.5 |
| `machbrkr` | Namco NB-2 | 32.6 | 19.9 |
| `ptblank` | Namco NB-1 | 28.6 | 18.4 |
| `gslugrsj` | Namco NB-1 | 27.1 | 16.6 |
| `exvania` | Namco NA-1 | 16.5 | 10.6 |
| `opwolf3` | Taito Slapshot | 16.1 | 9.5 |
| `slapshotj` | Taito Slapshot | 16.8 | 9.7 |

**어떻게 확인했나**: 패치 없이 한 번, 걸고 한 번 빌드해서 우리가 가진 MS32 · SPI · NA-1 · NB-1/2 · TC0480SCP 게임을 모두 정해 둔 입력으로 2,400장씩 돌렸어요. 코어가 시작할 때 시각으로 난수를 정해서 같은 빌드끼리도 달라지기 때문에, 견줄 때만 난수 시작값을 고정했어요. 화면과 소리는 모든 게임에서 똑같았어요. 상태 저장도 똑같았는데, 시계 칩이 있는 게임만 달랐고 그 게임은 패치를 안 건 코어를 두 번 돌려도 같은 곳이 달라요.

```sh
git apply <이 폴더>/patches/speed/0001-faster-ymf271-m37710-tc0480scp-namco.patch
```

libretro/FBNeo `a559778` 에 맞춰 만들었고, 하이퍼스톤 패치를 걸었든 안 걸었든 걸려요. 더 옛날 소스라면 그 커밋의 `m37710.cpp` 와 `m37710.h` 를 먼저 가져와야 할 수 있어요. 이 패치도 릴리즈에 파일로 들어 있지 않고, 원본에는 보내지 않았어요.

## 소스 패치: 타이토 F3 · 카네코 · 세가 시스템 24/32 · 남코 C45/C169, 그리고 기다리기만 하는 게임

같은 소스에 거는 속도 패치 열 개를 더했어요. [`patches/speed/`](patches/speed/) 의 `0002` ~ `0011` 이고, `0001` 다음에 순서대로 걸면 돼요. 여기서도 게임이 알아챌 수 있는 일은 건너뛰지 않아요.

| 패치 | 하는 일 |
|---|---|
| `0002` | 남코 C169 회전 화면: 그려 둔 지도를 16x16 묶음으로 나눠 담아서, 비스듬히 읽어도 메모리에서 가까운 곳만 읽어요. 빈 타일은 건너뛰어요. |
| `0003` | 타이토 F3 화면: 그려 둔 배경을 남겨 두고 바뀐 타일만 다시 그려요. 쓴 줄만 지우고, 한 줄의 여러 층을 16점씩 한꺼번에 섞어요(NEON). |
| `0004` | 카네코 16비트 기판과 슈퍼 노바: 스프라이트 그리기와 층 섞기를 빠르게 했어요. |
| `0005` | 세가 시스템 24와 32: 배경 타일을 옮기는 길을 줄이고, 보이는 것이 없는 줄은 건너뛰어요. |
| `0006` | 남코 C45 도로, 화면 밖으로 나간 확대 스프라이트, 화면 통째 복사, 팩맨 기판 한 곳의 안 보이는 줄이에요. |
| `0007` | 원래 있던 속도 핵이 모르던 곳에서 다음 화면을 기다리는 게임 두 개예요. |
| `0008`, `0011` | 68000: 인터럽트만 기다리는 고리를 알아보고 그때까지 건너뛰어요. 칩을 건드리거나 메모리가 바뀌면 바로 그만둬요. 명령을 읽어 온 메모리 자리도 기억해 둬요. |
| `0009` | 같은 방법을 남코의 소리 CPU(M37710)에 썼어요. |
| `0010` | SH-2: 기다리면서 숫자를 세는 고리예요. 숫자는 원래 세었을 값으로 맞춰 줘요. |

H700(1.5GHz)에서 한 장을 만드는 데 걸린 시간이에요(밀리초, 16.7 이면 제 속도). 정해 둔 입력으로 2,200장을 돌렸어요. 앞 칸은 비슷한 때의 공식 코어이고, 뒤 칸은 이 폴더의 패치를 모두 건 코어예요.

| 세트 | 기판 | 공식 코어 | 모두 건 코어 |
|---|---|---|---|
| `gunlock` | Taito F3 | 21.8 | 11.6 |
| `bublbob2` | Taito F3 | 20.4 | 13.3 |
| `commandw` | Taito F3 | 20.1 | 13.5 |
| `spcinv95` | Taito F3 | 21.0 | 11.0 |
| `elvactrj` | Taito F3 | 18.7 | 9.3 |
| `ridingf` | Taito F3 | 21.1 | 15.0 |
| `vblokbrka` | Kaneko Super Nova | 28.7 | 8.3 |
| `wcvol95` | Data East DECO 156 | 22.5 | 6.5 |
| `sws97` | Namco NB-1 | 15.1 | 10.2 |
| `outfxiesj` | Namco NB-2 | 20.1 | 14.5 |
| `luckywld` | Namco System 2 | 24.2 | 12.2 |
| `hotrod` | Sega System 24 | 13.3 | 8.9 |
| `harddunk` | Sega System 32 | 21.2 | 15.4 |
| `sonic` | Sega System 32 | 15.9 | 11.1 |

**어떻게 확인했나**: 바뀐 코드를 쓰는 게임 265개를 같은 입력으로 전과 후에 돌려서 화면과 소리를 한 장씩 견줬어요. 세 게임(`livequiz` · `sbubsm` · `slipstrm`)만 빼고 모두 똑같았고, 그 셋은 패치를 안 건 코어를 두 번 돌려도 한두 장이 달라요.

## 소스 패치: 세가 시스템 16/18 · X 보드 · Y 보드, 그리고 메트로 · 터보 · M-92 · 라이덴 2 · 데코 MLC · 코나미 · 세이부 SPI · 타이토

[`patches/speed/`](patches/speed/) 에 네 개를 더했어요. `0012` 부터 `0015` 까지이고, `0011` 다음에 걸면 돼요.

| 패치 | 하는 일 |
|---|---|
| `0012` | 세가: 배경 한 줄을 점마다가 아니라 이어진 토막으로 그려요. 확대 스프라이트는 롬의 점이 아니라 화면에 찍힐 점만 따라가요. 색은 바뀐 것만 다시 계산해요. Y 보드에서는 소리 CPU 를 필요할 때만 돌리고, 68000 을 바꿔 가며 돌릴 때 옮기는 양도 줄였어요. |
| `0013` | 메트로(`i4x00`), 터보, 아이렘 M-92, 코나미 `K056832` 배경, 라이덴 2, 데이터 이스트 MLC: 타일을 토막으로 그리고 빈 줄은 건너뛰어요. MLC 는 그 줄에 나올 수 있는 스프라이트만 살펴봐요. |
| `0014` | 세이부 SPI: 한국판 `viprp1k` 와 `ejanhs` 는 할 일을 기다리는 반복문이 다른 자리에 있어서, 기다리는 시간을 건너뛰는 기능이 듣지 않고 있었어요. |
| `0015` | 타이토 `TC0100SCN` 과 `TC0480SCP` 배경(F2, Z, 닌자 워리어즈, 갤럭틱 스톰, 건버스터): 한 줄을 토막으로 그리고, 빈 줄과 빈 글자는 건너뛰어요. 남코 NB-2(`outfxies`)의 돌아가는 배경도 넣었어요. |

| 세트 | 기판 | 기기에 원래 있던 코어 | 모두 건 코어 |
|---|---|---|---|
| `cotton` | Sega System 16B | 14.8 | 8.6 |
| `mwalk` | Sega System 18 | 13.5 | 9.1 |
| `ddcrew1` | Sega System 18 | 14.9 | 9.0 |
| `pdrift` | Sega Y-Board | 14.2 | 12.0 |
| `gprider` | Sega X-Board | 11.7 | 9.7 |
| `turbo` | Sega Turbo | 14.5 | 9.5 |
| `pangpoms` | Metro | 11.3 | 6.8 |
| `hyprduel` | Metro | 14.3 | 8.1 |
| `kaiteids` | Irem M-92 | 13.2 | 10.2 |
| `xexex` | Konami | 10.4 | 7.3 |
| `raiden2` | Raiden II | 10.7 | 7.8 |
| `galastrm` | Taito, TC0480SCP + TC0100SCN | 28.4 | 8.9 |
| `gunbustr` | Taito, TC0480SCP | 17.5 | 8.5 |
| `ninjaw` | Taito, TC0100SCN x3 | 16.5 | 6.3 |
| `orunners` | Sega Multi 32 | 33.0 | 13.3 |
| `harddunk` | Sega Multi 32 | 33.5 | 14.1 |
| `viprp1k` | Seibu SPI | 26.0 | 11.5 |
| `ejanhs` | Seibu SPI | 22.6 | 10.3 |
| `stadhr96` | Data East MLC | 17.6 | 14.3 |
| `outfxies` | Namco NB-2 | 14.2 | 12.3 |

**어떻게 확인했나**: 이 기판의 게임 가운데 저희가 가진 것을 모두 같은 입력으로 앞뒤 두 번 돌려서 화면과 소리를 한 장씩 견줬어요. 다른 것은 `slipstrm` 하나였고, 이 게임은 같은 코어를 두 번 돌려도 달라요.

## 소스 패치: 고침 열일곱 가지

[`patches/fixes/`](patches/fixes/) 에 있어요. `0007` 이 속도 패치와 같은 파일을 고치기도 해서, 속도 패치 다음에 순서대로 걸어야 해요.

| 패치 | 고치는 것 |
|---|---|
| `0001-finalgdr-backup-ram.patch` | `finalgdr`: 배터리로 지키던 메모리를 이제 저장해요. 전에는 켤 때마다 "BACKUP DATA EMPTY" 가 뜨고 버튼을 눌러야 넘어갔어요. |
| `0002-short-coin-pulse.patch` | **동전 버튼을 조금 길게 누르면 안 들어가던 문제**예요(원본에는 보내지 않았어요). 진짜 기계에서는 동전이 스위치를 잠깐만 누르고 지나가요. 저희가 가진 게임 가운데 290개쯤은 신호가 길면 동전이 걸린 줄 알고, 0.3~0.7초쯤 누르면 동전을 안 받거나 "COIN ERROR" 로 멈췄어요. 이제 아무리 오래 눌러도 6장까지만 누른 것으로 치고, 떼었다가 다시 눌러야 다음 동전이 들어가요. `ironfort` 는 게임이 느려서 이만큼 짧은 신호를 놓칠 때가 있어 그대로 뒀어요. 센 값은 되감기와 넷플레이 상태에도 들어가요. |
| `0003-taito-f3-netplay-state.patch` | 타이토 F3: 위에 있는 `dram` 과 `coin` 고침을 소스로 옮긴 거예요. 4MB 지연 메모리는 상태에서 빼고, 앞 장의 동전 값은 상태에 넣어요. |
| `0004-bikkuric-dip-b-default.patch` | `bikkuric`: 스위치 한 벌의 기본값이 빠져 있어서 늘 동전 배출 점검 화면으로 켜졌어요. |
| `0005-dealer-coin-buttons-nvram.patch` | `dealer`: 동전이 엉뚱한 입력에 이어져 있었고, 저장 메모리를 읽지 않았고, PLAY · DRAW · STAND · CANCEL 버튼이 아예 없었어요. 그래서 시작도 진행도 할 수 없던 게임이에요. |
| `0006-crashes-eaglshot-neogeo-mahjong-hcrash-irq.patch` | 2의 거듭제곱으로 올림하는 계산이 틀려서 `eaglshot` 은 aarch64 에서 죽고 `gdfs` 는 글자가 깨졌어요. 네오지오 마작 게임 넷은 스위치 표와 입력 표가 서로 안 맞아 켜자마자 죽었어요. `hcrash` 는 주행 시연이 나오는 동안 동전을 안 받았어요. |
| `0007-savestates-restore-correctly.patch` | **불러오면 이상해지던 상태 저장**이에요. 아래에 적었어요. |
| `0008-limenko-sprite-clip.patch` | 리멘코 게임: 화면 아래쪽에 걸친 스프라이트를 화면 메모리 끝 너머까지 쓰고 있었어요. |
| `0009-savestates-missing-chip-scans.patch` | **상태 저장 하나 더**: 소리 칩과 색, EEPROM 이 상태에 빠져 있던 게임들이에요. 아래에 적었어요. |
| `0010-psikyo4-sound-upstream-f3b0a88d.patch` | 2026년 12월 25일 소스에서 **핫 기믹 시리즈의 소리가 전혀 안 나던 것**(`hotgmck` · `hotgmcki` · `hotgmck3` · `hotgm4ev` · `hgkairak`)이에요. FBNeo 가 직접 고친 [f3b0a88](https://github.com/finalburnneo/FBNeo/commit/f3b0a88d6ec1c8e33af5ba9761fccf7676da33f1) 을 그대로 가져왔어요. 드라이버가 속도용으로 잡아 둔 자리가 CPU 의 타이머 레지스터까지 가리고 있었어요. 12월 27일 이후의 소스에는 필요 없어요. |
| `0011-cbombers-freeze-not-on-a-button.patch` | `cbombers`: 점검용 "멈춤" 입력이 A 버튼에 걸려 있었어요. |
| `0012-crashes-quizmoon-totcarn-rand-in-netplay.patch` | `quizmoon` 과 `totcarn` 은 1분쯤 하다 보면 죽었어요. 하나는 색을 아무 번호나 골라 팔레트 밖을 읽었고, 하나는 그림 데이터의 끝을 넘겨 읽었어요. `blackt96` · `alibaba` · `kingball` 은 `rand()` 값을 게임에 넣고 있어서 넷플레이에서 두 기기가 어긋날 수 있었어요. 이제 두 기기가 같이 맞추는 난수를 써요. |
| `0013-savestates-nine-more-drivers.patch` | **불러오면 이상해지던 드라이버 아홉 개 더**예요. `excelsr` 은 색이, `drgnmst` 와 `tomagic` 은 소리가 달라졌어요. `cybertnk` 의 둘째 Y8950 칩도 넣었어요. |
| `0014-system-multi32-one-screen-per-player.patch` | **세가 시스템 멀티 32 넷플레이**(`orunners` · `scross` · `titlef` · `harddunk`)예요. 화면이 두 개 달린 오락기예요. 새 설정 "Shown Screens" 로 왼쪽이나 오른쪽 화면 하나만, 그쪽 소리와 함께 볼 수 있어요. 넷플레이에서는 게임이 저절로 두 사람용으로 돌기 때문에, 손님 쪽만 "Right" 로 두면 둘 다 자기 화면을 크게 봐요. 안 보이는 화면의 스프라이트는 그리지 않아요. `titlef` 에는 둘이 맞붙는 시작 버튼도 넣었어요. |
| `0015-savestates-rotary-trackball-dial-pokey-aoh.patch` | **돌리는 조이스틱과 트랙볼, 다이얼**이 상태를 불러온 뒤 엉뚱한 쪽을 보던 것이에요(`midres` · `poundfor` · `darkplnt`, 이카리 워리어즈 · 헤비 배럴 · 자칼 등). `aoh` 는 다른 목소리가 나오고 있었어요. POKEY 칩에 시계를 따로 주지 않는 게임(`atetris` · `missile` · `foodf` · `cloak` · 건틀릿)은 불러온 뒤 난수가 달라져서, 넷플레이에서 두 쪽이 어긋날 수 있었어요. |
| `0016-netplay-frames-replayed-exactly.patch` | **넷플레이에서 조금씩 어긋나던 것**이에요. 넷플레이는 상대가 누를 버튼을 어림해서 먼저 돌리고, 틀렸으면 몇 장 되감아 다시 돌려요. 처음 시험한 여럿이 하는 게임 300개 가운데 98개는 다시 돌린 결과가 처음과 달랐어요. 아래에 적었어요. |
| `0017-load-states-written-in-netplay.patch` | **넷플레이 중에 저장한 상태를 나중에 혼자 하는 게임에서 불러오는 것**(그 반대도)이에요. `0016` 을 넣으면 두 상태의 크기가 달라지는데, FBNeo 는 늘 지금 하는 방식대로만 읽었어요. 그래서 `altbeast` · `metlclsh` · `pbobble` 은 에뮬레이터가 꺼졌고 `skykid` · `elim2` 는 화면이 깨졌어요. 이제 크기를 보고 어떤 상태인지 알아내요. 어느 쪽에도 맞지 않으면 불러오지 않고 로그에 한 줄을 남겨요. |

6장은 시험해서 정한 값이에요. 게임 2,200개쯤에 이 길이로 동전 한 닢씩을 여덟 가지 때에 맞춰 넣어 봤어요. 12장이면 `btoads` · `lordgun` · `sbubsm` · `popper` 가 여전히 동전을 안 받고, 딱 8장이면 `hoccer` 와 `mirax` 가 안 받아요. MAME 2003-Plus 의 `mario` 와 `vssoccer` 는 10장만 돼도 안 받아요.

**상태 저장(`0007`).** 게임을 막 켠 뒤나 다른 장면에서 상태를 불러오면 화면이 깨지거나, 소리가 달라지거나 안 나오거나, 멈추는 게임이 저희가 가진 것 가운데 90개쯤 있었어요(`xevious` · `galaga` · `jdreddp` · `f1gp2` · `gstrik2` · `slapshot` 등). 대부분은 드라이버가 변수나 소리 뱅크, 음량을 상태에 안 담은 것이었고, 소리 칩이 켜질 때 받는 값을 잃는 경우도 있었어요. 게임마다 프로그램 둘을 따로 띄워 같은 상태를 불러오고, 화면과 소리를 한 장씩 견줘서 찾았어요. 두 프로그램의 메모리도 변수마다 견줬어요. 이 게임들은 상태 크기가 달라져서 패치 전에 저장한 상태는 열리지 않아요.

**상태 저장 하나 더(`0009`).** 이번에는 게임을 막 켠 자리에서 상태를 불러왔어요. 메뉴에서 저장한 곳부터 바로 시작할 때와 같은 순서예요. 이 코어로 하는 게임 1,739개를 모두 돌려 봤어요. 불러오면 소리가 안 나던 것(`btoads` · `macrossp` · `quizmoon` · `freekick` · `futspy` · `congo` · `timber` 등), 화면이 까맣던 것(`bygone`), 스프라이트가 사라지던 것(`megablst`), 그 뒤가 다르게 흘러가던 것(`asurabld` · `asurabus`)을 고쳤어요. 드라이버 아홉은 EEPROM 이 넷플레이 상태에 빠져 있었어요. 이 게임들도 패치 전에 저장한 상태는 열리지 않아요.

**넷플레이(`0016`).** 같은 상태에서 게임을 두 번 돌렸어요. 한 번은 그대로, 한 번은 넷플레이처럼 여덟 장마다 여섯 장을 되감아 다른 버튼으로 돌렸다가 다시 돌렸어요. 그런 다음 두 상태를 바이트까지 견줬어요. 다른 이유는 몇 가지였어요.

- **제 속도로 소리를 만드는 칩**(`K054539` · `ES5505`/`ES5506` · `C140` · `C352` · `QS1000` · `RF5C68` · 야마하 FM 칩 등)은 다음 장에 쓸 소리를 조금 남겨 둬요. 그것을 불러올 때마다 지우거나 아예 저장하지 않아서, 소리를 만든 양이 달라지고 소리 안의 위치가 밀렸어요. 대부분이 이 경우예요. 타이토 F3, 미스틱 워리어즈부터의 코나미, 남코 NB-1/NB-2, 세가 시스템 32 가 여기에 들어가요.
- **다음 장으로 넘기는 CPU 시간**(IGS PGM · `snowbro3` · `darius`)
- **지난 장의 버튼을 기억하는 값**: 동전 스위치, 4방향 조이스틱 처리, 돌리는 조이스틱의 시간, 총 조준점이 깜박이는 순서
- **시계**: 골프 게임과 `opwolf3`
- **감시 타이머**: 게임이 멈추면 기계를 다시 켜는 숫자예요. 드라이버 37개가 상태에 넣지 않아서, 다시 돌린 장이 두 번 세어졌어요. 그러면 켜지는 도중에 게임이 저절로 다시 시작할 수 있어요. `landmakr` 에서 알게 됐어요.
- **저장하는 일이 게임을 바꾸던 것**: `fball` 은 상태를 만들 때마다 소리 뱅크가 0으로 돌아갔어요. 넷플레이는 장마다 상태를 만들어요. `honeydol` · `kyros` · `sstingry` 는 소리 칩을 아예 저장하지 않았어요.
- **`fm.c` 의 오타**: 엔벨로프 코드의 `if ((OPN->type = TYPE_YM2612) || ...)` 는 비교여야 하는데 대입으로 적혀 있었어요. SSG-EG 음을 한 번 떼고 나면 YM2203 과 YM2610 이 게임을 끌 때까지 YM2612 로 다뤄졌어요. 이것은 넷플레이가 아니어도 생기는 일이에요.

이렇게 여럿이 하는 게임 1,135개를 두 번씩 돌렸어요. 한 번은 10초쯤 지난 자리에서, 한 번은 켜진 지 0.5초 되는 자리에서요. 사람이 보게 되는 화면은 모두 같았어요. CPS-3 게임 여섯만 몇 장 동안 색이 한 단계 다른 점이 있어요. 상태도 같았고, 켜지는 중이던 게임 다섯(`p47acesa` · `sranger` · `darius` · `syvalion` · `pipibibs`)에서만 몇 바이트가 달랐어요.

그 세 게임의 소리 칩을 빼면, 이 값들은 넷플레이와 미리 돌리기(run-ahead)가 쓰는 상태에만 넣었어요. **전에 저장해 둔 상태는 그대로 열려요.** 두 가지 상태를 가려서 읽는 `0017` 과 꼭 같이 쓰세요. 같이 하는 두 쪽 모두 이 패치가 있어야 해요.

```sh
git clone https://github.com/libretro/FBNeo && cd FBNeo && git checkout a559778bdc4566fe6fa6c27947a320200faf7778
for p in <이 폴더>/patches/hyperstone/*.patch <이 폴더>/patches/speed/*.patch <이 폴더>/patches/fixes/*.patch; do git apply "$p"; done
```

이 패치들을 건 파일은 릴리즈에 따로 없어요. 패치는 여기에만 있어요. 2026-12-27 에 일부를 FBNeo 에 보냈다가 거두었어요. 한꺼번에 너무 많았고, 계속 관리해야 하는 쪽에 드릴 만큼 충분히 확인하지 못했어요. 이 패치에 문제가 있으면 FBNeo 가 아니라 여기에 알려 주세요. 아직 남은 것도 있어요. `0006` 은 네오지오 마작 게임이 꺼지는 것만 막고, DIP 스위치 목록은 아직 실제 기판과 맞지 않아요.

## 코어 옵션

추가하거나 바꾼 옵션은 없어요. 함께 쓴 게임별 레트로아크 설정은 아래 넣는 법 4번에 있어요.

## KNULLI 에 넣기

[최신 릴리스](https://github.com/Squirbie/handheld-link-cores/releases/latest)에서 `arcade-fbneo-linux-aarch64.zip` 을 받아 풀어 주세요. 우리가 넣은 방식은 이래요.

1. **파일 자리**: `/userdata/system/hanbang_cores/fbneo_libretro.so` (미리 빌드한 파일이 쓰는 기본 자리), SD 카드 쪽이에요. 레트로아크가 찾는 `/usr/lib/libretro/fbneo_libretro.so` 는 이 파일로 가는 **바로가기(심볼릭 링크)** 예요. 코어를 SD 쪽에 두는 이유와 폴더를 지우면 안 되는 이유는 [MAME 폴더](../arcade-mame2003-plus/README.ko.md#knulli-에-넣기)와 같아요.
2. **바꾸는 순서**: 게임이 안 돌고 있을 때(EmulationStation 의 로컬 웹 API `runningGame` 이 "NO GAME")만 바꿔요. 새 파일을 `fbneo_libretro.so.hbnew` 로 보내고 md5 를 확인한 뒤 `chmod 755`, `mv -f`, `sync` 해요. 원래 파일은 기기 안에 `fbneo_libretro.so.old_<md5 앞 8자리>` 로 보관해 두었어요.
3. **두 기기는 같은 파일**이어야 해요. F3 는 상태 크기가 달라지니 한쪽만 바뀌면 붙지 않거나 어긋나요.
4. **게임별 설정** (`knulli.conf`): 시험한 Taito 게임 세 개(F3 두 개 + 8비트 보드 한 개)에 두 줄을 넣었어요. `arcade["<ROM 이름>.zip"].retroarch.netplay_input_latency_frames_min=2` 와 `arcade["<ROM 이름>.zip"].retroarch.netplay_input_latency_frames_range=2`
5. **손님 저장 지키기**: `eeprom` 고침 때문에 손님의 EEPROM · NVRAM 이 방장 값으로 써지니 훅 스크립트도 같이 두세요([같이 쓰는 스크립트](#같이-쓰는-스크립트) 참고).
6. **확인**: md5. 되돌리려면 보관한 파일을 다시 놓으세요.

### 다른 기기 · OS 에서 쓸 때 주의

- **`patch_fbneo.py` 는 원래 코어 `fa5feb62b5d8c4f9a71786bc649409cd` 에만 맞아요.** 다른 FBNeo 빌드(버전 · 컴파일러 · 레트로아크 빌드 서버가 다른 것)는 오프셋이 달라 스크립트가 멈춰요. 억지로 값을 바꾸지 마세요. `patch_grainbow.py` 는 입력표를 찾는 방식이라 같은 구조의 다른 aarch64 FBNeo 빌드에서도 될 수 있지만, 이 빌드에서만 확인했어요.
- 파일은 aarch64 리눅스 전용이에요(glibc 2.17 이상이면 돼요). 다른 CPU · OS 는 소스를 그 기기용으로 빌드하세요.
- 두 기기는 **같은 파일**일 때만 시험했어요. `dram` 때문에 F3 상태 모양이 원본과 달라요.
- `eeprom` 고침 때문에 **손님 기기의 저장 파일이 방장 값으로 덮여요.** 각자 자기 휴대 게임기에 자기 저장을 지켜야 한다면 반드시 훅(또는 같은 일을 하는 것)이 필요해요.
- `eeprom` 은 EEPROM 을 쓰는 FBNeo 게임 모두에 영향을 주고(상태에 EEPROM 1KB 가 더 들어가요), `dram` · `coin` 은 Taito F3 에만 영향을 줘요. 네오지오는 `EEPROMScan` 을 부르지 않고 F3 도 아니라서 바뀐 코드가 돌지 않는다고 분석했어요(그쪽 게임을 따로 시험하지는 않았어요).
- 기기에는 이 코어와 별개로 더 새로운 FBNeo 코어가 다른 이름으로 하나 더 들어 있어요. 위에 적은 소스 패치를 모두 걸어 빌드한 것이에요.

### 같이 쓰는 스크립트

둘 다 저장소의 [`knulli-scripts/`](../../knulli-scripts/) 에 있어요.

- [`nds_save_sync.sh`](../../knulli-scripts/nds_save_sync.sh) — 게임 시작 · 끝 훅이에요. 그 안의 23번(FBNeo 넷플레이 손님의 `.nv` · `.fs` 지키기)이 `eeprom` 고침의 짝이에요. 훅은 `/userdata/system/scripts/nds_save_sync.sh` (미리 빌드한 파일이 쓰는 기본 자리)에, 나머지 스크립트는 `/userdata/system/claude/` (미리 빌드한 파일이 쓰는 기본 자리)에 두세요.
- [`netplay_sram_flush.py`](../../knulli-scripts/netplay_sram_flush.py) — 넷플레이 중 게임 속 저장을 바로 파일로 써요(위 훅이 손님 표시를 이 파일로 넘겨요).

## 소스에서 빌드

컴파일할 것이 없어요. 올라가 있는 파일은 원래 바이너리에서 9바이트만 바꾼 것이라 패치가 파이썬 스크립트 2개예요. 파이썬 3 만 있으면 돼요(`python3 -I` 로 돌리면 돼요).

```sh
python3 -I patches/patch_fbneo.py    <원래 fbneo_libretro.so, md5 fa5feb62b5d8c4f9a71786bc649409cd>  step1.so            # md5 9e31af9441611566af6d61cee10a1e7b
python3 -I patches/patch_grainbow.py step1.so                                                         fbneo_libretro.so   # md5 c942499fc72a61400d4e6a486841fb37
```

- `patch_fbneo.py` 는 세 가지(`eeprom` · `dram` · `coin`)를 한꺼번에 넣어요. 셋째 인자(`eeprom,dram,coin` 중 골라서 쉼표로 이은 것)로 일부만 넣을 수도 있어요.
- 두 스크립트 모두 파일을 새로 써요(원래 파일은 그대로예요).
- 원래 코어 `fa5feb62` 는 기기 이미지에 들어 있던 미리 빌드된 파일이에요. 어느 빌드 서버에서 어떤 명령으로 나왔는지 모르기 때문에, 바이트 패치는 이 정확한 파일에만 맞아요.

### 소스로 고치려면 (참고)

바이트 패치를 쓸 수 없는 빌드라면 같은 뜻의 소스 수정이에요. 경로는 2026-10-29 원본 `master` 에서 확인했어요. `dram` 과 `coin` 은 시험을 마친 [`patches/fixes/0003-taito-f3-netplay-state.patch`](patches/fixes/0003-taito-f3-netplay-state.patch) 를 쓰세요. 나머지 수정은 직접 컴파일해 보지 않았어요.

- `src/burn/drv/pst90s/d_legionna.cpp` — `GrainbowInputList` 의 `P3 Start` · `P4 Start` 를 `DrvJoy3 + 8` · `DrvJoy3 + 9` 로.
- `src/burn/devices/eeprom.cpp` — `EEPROMScan` 이 `eeprom_data` 를 `ACB_RUNAHEAD` 뿐 아니라 `ACB_NET_OPT` 일 때도 담게(우리 바이너리 패치는 앞의 것을 뒤의 것으로 바꿨어요).
- `src/burn/drv/taito/d_taitof3.cpp` — `DrvScan` 의 "All Ram" 길이에서 `TaitoES5510DRAM` 블록을 빼고, `previous_coin` 을 상태에 넣거나(`SCAN_VAR`) 우리처럼 쓰지 않게.

## 패치

[`patches/series`](patches/series) 의 순서대로 돌려요. 스크립트 머리의 주석은 한국어예요.

| 순서 | 파일 | 하는 일 |
|---|---|---|
| 1 | `patches/patch_fbneo.py` | 원래 코어의 세 자리(`eeprom` · `dram` · `coin`, 바이트 7개)를 바이트로 고쳐요. 입력 파일 md5 가 `fa5feb62b5d8c4f9a71786bc649409cd` 이고 바꿀 자리마다 옛 값이 맞을 때만 써요. 결과 md5: `9e31af9441611566af6d61cee10a1e7b`. |
| 2 | `patches/patch_grainbow.py` | `GrainbowInputList` 표를 스스로 찾아 재배치 덧셈값 두 개를 `DrvJoy1+8` · `DrvJoy1+9` 에서 `DrvJoy3+8` · `DrvJoy3+9` 로 바꿔요(바이트 2개). 표가 정확히 하나로 정해질 때만 써요. 결과 md5: `c942499fc72a61400d4e6a486841fb37`. |

### 확인한 것과 못 한 것

- **확인함**: 스크립트 두 개를 순서대로 돌려 원래 코어에서 기기 파일과 바이트까지 같은 결과가 나와요. 2026-10-29 에는 원본 `master` 에 네 곳이 그대로였고, 지금 상태는 [원본에 보내기](#원본에-보내기)에 있어요. 두 저장소(libretro/FBNeo · finalburnneo/FBNeo)의 커밋 해시가 같아요(API 로 확인, 2026-10-29). 입력표 고침의 근거는 서비스 메뉴 시험 화면과 40장 입력 시험이에요.
- **못 함**: 원래 코어의 출처(빌드 서버 · 명령줄) 확인, 이 파일을 소스에서 똑같이 다시 만드는 것(소스 패치를 건 새 코어는 빌드해서 시험했어요), `coin` 고침의 '한 번 = 1 크레디트' 확인, F3 넷플레이를 `dram` 만 또는 `coin` 만 따로 넣어 보는 시험(`eeprom` 단독 · `eeprom + dram` · 셋 모두는 해 봤어요).

## 원본에 보내기

2026-12-25 에 원본(libretro/FBNeo `a559778`)과 견줘 확인했어요. **네 가지 가운데 둘은 원본에서 고쳐졌어요.**

| 고침 | 원본에서 |
|---|---|
| 입력표 (`grainbow`) | **고쳐졌어요.** 저희가 보낸 [#2845](https://github.com/finalburnneo/FBNeo/pull/2845) 가 2026-10-29 에 받아들여졌어요. |
| `eeprom` | 2026년 11월에 원본 쪽에서 **고쳤어요.** 이제 `EEPROMScan` 이 `ACB_NET_OPT` 일 때도 `eeprom_data` 를 담아요. |
| `dram` | F3 `DrvScan` 의 "All Ram" 이 `TaitoRamStart` ~ `TaitoRamEnd`(ES5510 DRAM 포함) 그대로예요. |
| `coin` | `previous_coin` 이 상태 밖의 `static UINT8` 이고 `SCAN_VAR` 로 안 담겨요. |

- **남은 둘은 F3 넷플레이에만 관계가 있어요.** 2026-12-27 에 둘을 소스 패치로도 만들었어요: [`patches/fixes/0003-taito-f3-netplay-state.patch`](patches/fixes/0003-taito-f3-netplay-state.patch). `coin` 부분은 [FBNeo PR 3000](https://github.com/finalburnneo/FBNeo/pull/3000) 으로 보냈고, `dram` 은 아직이에요.

## 라이선스

FBNeo 는 **FBNeo 비상업 라이선스**예요(원본 `src/license.txt`. 이 저장소에도 [`LICENSES/FBNeo_src_license.txt`](../../LICENSES/FBNeo_src_license.txt) 로 사본을 두었어요). 이 스크립트 · 고친 코어도 같은 조건이에요. 요점은 이래요.

- 소스든 바이너리든 **팔거나 빌려주거나 돈을 벌려고 쓸 수 없어요.** 이 코어를 넣은 기기나 카드를 돈 받고 파는 것도 안 돼요.
- 소스에 한 **고침은 공개**해야 해요. 이 폴더의 스크립트와 위 설명이 우리 고침이에요.
- 나눌 때 **라이선스 전문을 그대로 함께** 넣어야 해요. 이 저장소의 `LICENSES/` 에 사본이 있으니, 바이너리를 넘길 때 같이 넣으세요.
- ROM 을 같이 나누면 안 돼요(나눌 권리가 있을 때만 괜찮아요). FBNeo 소스를 쓰는 프로젝트를 위해 후원을 요청하면 안 돼요.
- 원래 Final Burn 의 조건(비상업 · 저작권 표시 유지 · 소스 공개 또는 링크)과 MAME 의 라이선스(MAME 코드를 쓴 부분)도 같이 적용돼요.
- 이 폴더의 스크립트는 FBNeo 의 소스를 담지 않지만, 고친 바이너리는 FBNeo 의 파생물이라 위 조건을 따라요.
