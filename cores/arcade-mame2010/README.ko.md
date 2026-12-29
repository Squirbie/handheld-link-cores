<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-off.svg" height="44" alt="English"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-on.svg" height="44" alt="한국어 (선택됨)"></a></p>

# MAME 2010: 상태 저장과 넷플레이

> 게임에 필요한 값을 모두 담아 상태를 저장하는 MAME 2010(MAME 0.139)이에요. 순정 코어는 정보 파일에 상태 저장이 안 된다고 적혀 있어서, 레트로아크가 저장도 넷플레이도 막아요. 그 줄만 고쳐서는 부족해요. 많은 게임이 저장한 곳과 다르게 이어지거든요. 이 판은 빠진 값을 채웠고, 작은 CPU 에서 더 빨라요.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-mame2010-linux-aarch64.zip) &nbsp; [← 전체 코어](../../README.ko.md)

| | |
|---|---|
| 코어 파일 | `mame2010_libretro.so` (리눅스 aarch64, 68,192,376 바이트, strip 한 파일) |
| 판 | 코어가 알리는 판 `0.139 16a9093` (코어 이름 `MAME 2010`) |
| md5 | `d463c87b667dbf97e89256626760df96` |
| sha256 | `d20d241301e3555dbb57c39cd367eb56eaf42eb424f5c9329849d507662ba1ab` |
| 원본 | [libretro/mame2010-libretro](https://github.com/libretro/mame2010-libretro) @ [`16a9093`](https://github.com/libretro/mame2010-libretro/commit/16a9093cf0fded4895c035e7fb01e88f38eaf08d) (2026-11-22) |
| 라이선스 | MAME 라이선스: **비상업이라 팔 수 없고**, 고친 판은 소스 전체를 함께 내야 해요(아래 라이선스 참고) |
| 소스 전체 | 같은 릴리즈의 [`source-arcade-mame2010.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-arcade-mame2010.tar.xz) |
| 시험한 기기 | Anbernic RG35XX Pro · KNULLI, 그리고 Cortex-A55 휴대용 기기 두 대([어떻게 시험했나](#어떻게-시험했나) 참고) |

> **비공식으로 고친 판이에요.** 이 판의 문제를 MAME 나 libretro 개발자에게 묻지 말아 주세요. 롬과 바이오스는 들어 있지 않아요. 게임은 MAME 0.139 롬셋이어야 해요.

## 무엇을 하나

- **뭐가 문제였나.** 레트로아크는 코어 정보 파일의 `savestate = "false"` 를 보고 상태 저장, 되감기, 넷플레이를 막아요. 코어에 저장 기능은 있지만 빠진 값이 많았어요. CPU 와 소리 칩, 화면 칩의 일부 값, 한 번짜리 타이머, 여러 기판의 레지스터가 없었어요. 여덟 게임으로 그 줄만 고치고, 저장한 상태를 새로 켠 프로그램에서 불러와 봤어요. 다섯 게임(`glfgreat` · `finalap3` · `onna34ro` · `roughrac` · `radarscp`)이 다르게 이어졌어요.
- **고친 뒤에는** 저희가 돌려 본 게임 모두 저장한 상태에서 화면과 소리가 원래와 똑같이 이어져요. 넷플레이는 상태를 상대 기기에 보내고 몇 장씩 되감아 다시 돌리는 방식이라, 이게 되어야 할 수 있어요.
- **더 빨라요.** 돌아가는 타일맵을 쓰는 게임, 코나미 GX 게임, 크리스탈 시스템 게임이 한 장에 시간을 덜 써요([속도](#속도) 참고).
- **화면을 가리는 안내 글이 없어요.** 에뮬레이터가 띄우던 "Coinlock disabled" 글과 MAME 개발자에게 문제를 알려 달라는 글을 뺐어요. 앞의 글은 넷플레이 때 두 기기의 화면이 달라지는 원인이기도 했어요.

## 무엇을 바꿨나

`16a9093` 위에 패치 아홉 장을 [`patches/series`](patches/series) 차례대로 걸어요. 위의 리눅스 파일은 9번 패치를 만들기 전에 지은 것이라 앞의 여덟 장만 들어 있어요. 안드로이드 파일에는 아홉 장이 모두 들어 있어요.

| 순서 | 파일 | 하는 일 |
|---|---|---|
| 1 | [`0001-build-path-default-slash.patch`](patches/0001-build-path-default-slash.patch) | `16a9093` 이 지어지게 해요. libretro-common 에서 `path_default_slash()` 가 없어지고 매크로 `PATH_DEFAULT_SLASH()` 만 남았어요. 같은 고침이 원본에 [#176](https://github.com/libretro/mame2010-libretro/pull/176)(Rafael Ieda 님)으로 열려 있어요. |
| 2 | [`0002-save-states-engine.patch`](patches/0002-save-states-engine.patch) | MAME 의 공통 부분이에요. 타이머와 타이머가 울리는 순서, CPU 들이 번갈아 도는 간격, 섞어 놓고 아직 내보내지 않은 소리, 누르고 있는 버튼과 동전, 메모리 뱅크, 시계, 장 건너뛰기를 담아요. 상태 크기를 한 번만 계산해서 저장도 빨라졌어요. |
| 3 | [`0003-save-states-cpu-and-sound-chips.patch`](patches/0003-save-states-cpu-and-sound-chips.patch) | CPU(68000 · M6805 · M6809 · H8 · SE3208 · TMS57002), 보조 칩(8255 · EEPROM · DS1302 · MSM6242 · TMP68301 · i8243), 소리 칩(YM2151 · FM 계열 · C140 · C352 · K053260 · K054539 · MSM5232 · MultiPCM · OKI6295 · ST-0016 · VRender0 · 이산 회로)의 빠진 값이에요. |
| 4 | [`0004-save-states-boards.patch`](patches/0004-save-states-boards.patch) | 기판마다 빠진 값이에요. 남코 시스템 2, 세가 시스템 16 · 24 · 32, 코나미 GX, 닌자 거북이 기판, 타이토, 토아플랜 2, 세타 ST-0016, 아타리 GT, 크리스탈 시스템, `ddenlovr` · `galastrm` · `realbrk` · `retofinv` · `dkong` · `vicdual`, YGV608 이에요. |
| 5 | [`0005-save-states-ram-over-rom-subsino.patch`](patches/0005-save-states-ram-over-rom-subsino.patch) | 롬 위에 겹쳐 놓은 램이 롬의 일부로 여겨져 저장에서 빠지던 것을 고쳐요. 아무것도 저장하지 않던 Subsino 드라이버(`tisub` · `stisub`)의 값도 등록해요. |
| 6 | [`0006-save-states-goldstar.patch`](patches/0006-save-states-goldstar.patch) | 골드 스타 계열(`goldstar` · `cmaster` 등)의 레지스터예요. |
| 7 | [`0007-speed-tilemaps-wait-loops-konami-gx.patch`](patches/0007-speed-tilemaps-wait-loops-konami-gx.patch) | 속도예요. 돌아가는 타일맵이 CPU 캐시를 더 잘 쓰고, 바뀐 것이 없으면 타일을 다시 살피지 않아요. 68000 은 흔한 기다림 고리를 건너뛰어요. 코나미 GX 의 소리 DSP 는 게임이 물어볼 때만 돌려요(이 드라이버에서는 그 계산 결과가 소리로 나오지 않아요). |
| 8 | [`0008-speed-se3208-vrender0.patch`](patches/0008-speed-se3208-vrender0.patch) | 속도예요. SE3208 CPU 와 VRender0 그리기가 빨라져요(`crysking` · `evosocc` 등 크리스탈 시스템 게임). |
| 9 | [`0009-h8-flag-string-one-byte-too-short.patch`](patches/0009-h8-flag-string-one-byte-too-short.patch) | H8 CPU 코드가 게임을 켤 때 여덟 바이트짜리 글자 자리에 아홉 바이트를 적어요. 리눅스에서는 탈이 난 것을 보지 못했지만, 안드로이드는 거기서 프로그램을 멈춰요. 그래서 `ncv1` 이 켜자마자 꺼졌어요. |

7번 패치에 든 오타 고침 하나(`maxcol` 을 줄 수와 견주던 것)는 원본에 [#178](https://github.com/libretro/mame2010-libretro/pull/178)로 열려 있어요.

정보 파일도 바꾼 것을 써야 해요([`mame2010_libretro.info`](mame2010_libretro.info)). 순정 파일에서 두 줄만 `savestate = "true"` 와 `savestate_features = "deterministic"` 로 고친 거예요.

## 속도

코어만 돌린 한 장의 평균 시간이에요. 한 장은 16.7ms 안에 들어와야 해요.

| 게임 | 기기 | 전 | 뒤 |
|---|---|---|---|
| `fourtrax` | Cortex-A55 휴대용 기기 | 14.7 ms | 6.7 ms |
| `finalap3` | Cortex-A55 휴대용 기기 | 9.8 ms | 6.0 ms |
| `crysking` | RG35XX Pro | 21.2 ms | 8.4 ms |

- `crysking` 은 아직 17~22ms 가 걸리는 장이 있어요. 처음 1초 동안, 그 뒤로는 1초에 두세 장이에요.
- 빨라진 것의 일부는 패치가 아니라 컴파일러 설정(프로필을 쓰는 최적화, 아래 참고) 덕분이에요.

## 어떻게 시험했나

- **RG35XX Pro.** 저희가 이 코어로 돌리는 게임 13개(`ncv1` · `finalap3` · `fourtrax` · `headon` · `aceattaca` · `ddenlovr` · `renju` · `cmaster` · `realbrk` 와 그 변형판 · `tisub` · `stisub` · `crysking`)가 저장한 곳에서 이어졌어요. 이 파일 바로 앞의 판들, 곧 8번 패치가 없는 판으로 한 시험이에요. `cmaster` 는 36장에서 점 몇 개가 달랐어요. 6번 패치를 그 뒤에 만들었고, 그걸 넣은 판으로 레트로아크에서 저장하고 껐다가 저장한 곳에서 이어지는 것을 봤어요.
- **Cortex-A55 휴대용 기기에서 32개 게임(화면 없이).** 상태 저장 패치 1~4번과 7번이 든 판이었어요. 새로 켠 프로그램에서 2장 뒤와 60장 뒤에 상태를 불러왔더니, 그다음 300장의 화면과 소리가 32개 모두 같았어요.
- **넷플레이처럼 되감기.** 그 32개에서 `crysking` · `evosocc` · `primrage` 를 뺀([알려진 한계](#알려진-한계) 참고) 29개를 500장 동안 49번 되감았는데 다른 것이 없었어요. `ghoxj` · `tekipaki` · `retofinv` · `galastrm` 은 900장 동안 168번 되감았고 역시 다른 것이 없었어요.
- **이 파일과 안드로이드 파일을 안드로이드 에뮬레이터(arm64)에서.** 버튼을 누르는 작은 시험 프로그램으로 11개 게임(`headon` · `cmaster` · `tisub` · `stisub` · `ncv1` · `renju` · `aceattaca` · `fourtrax` · `finalap3` · `realbrk` · `crysking`)을 1,800장씩(`crysking` 은 900장) 돌렸어요. 열 장마다 여덟 장씩 되감아도, 새로 켠 프로그램에서 상태를 불러와 300장을 더 돌려도 화면과 소리가 그대로였어요. 하나만 예외였어요. 리눅스 파일로 돌린 `fourtrax` 의 소리가 켤 때마다 조금 다른 두 가지 가운데 하나로 나왔고, 되감지 않아도 그랬어요. 화면은 늘 같았어요.
- **실제 넷플레이.** Cortex-A55 기기 두 대로 넷플레이를 하면서 장마다 견줘 봤어요. 역시 그 판으로 한 거예요. **이 파일 그대로는 넷플레이를 해 보지 않았고**, 모든 게임을 넷플레이로 해 본 것도 아니에요.

## 코어 옵션

더하거나 바꾼 것이 없어요. 상태를 저장한 뒤에는 소리 표본 수(sample rate) 옵션을 바꾸지 마세요. 상태 크기가 그 값에 따라 달라져서 전에 저장한 것을 못 불러와요. 넷플레이를 할 때는 두 기기의 값이 같아야 해요.

## KNULLI 에 넣기

KNULLI 는 이 코어를 `mame0139` 라고 부르는데, 그 이름의 정보 파일이 이미지에 없어요. 그래서 코어와 정보 파일을 둘 다 그 이름으로 넣어요. [릴리즈](https://github.com/Squirbie/handheld-link-cores/releases)에서 `arcade-mame2010-linux-aarch64.zip` 을 받아 풀고, 게임을 끈 채로 넣어요.

```sh
HB=/userdata/system/hanbang_cores/mame0139_libretro.so
mkdir -p /userdata/system/hanbang_cores
cat > $HB.new < mame2010_libretro.so       # 먼저 md5 가 d463c87b… 인지 확인
chmod 755 $HB.new && mv -f $HB.new $HB && sync
mount -o remount,rw /
ln -sfn $HB /usr/lib/libretro/mame0139_libretro.so
cp mame2010_libretro.info /usr/share/libretro/info/mame0139_libretro.info
rm -f /usr/share/libretro/info/core_info.cache       # 레트로아크가 옛 정보를 여기 담아 둬요. 지우면 새로 만들어요
knulli-save-overlay
```

- **게임마다 코어 고르기.** `/userdata/system/knulli.conf` 에 `arcade["<롬 이름>.zip"].core=mame0139` 를 적어요.
- **라이트건 배치 끄기.** `knulli.conf` 에 `arcade.lightgun_map=0` 을 더해요. KNULLI 가 패드에 라이트건 버튼을 겹쳐 놓는데 이 코어는 둘 다 읽어서, 한 번 누른 것이 버튼 두 개로 들어가요.
- **되돌리기.** `rm /overlay/overlay/usr/lib/libretro/mame0139_libretro.so /overlay/overlay/usr/share/libretro/info/mame0139_libretro.info && knulli-save-overlay` 뒤에 다시 켜요. 꼭 이 오버레이 쪽 경로로 지워요. 보이는 경로(`/usr/lib/libretro/…`)를 지우면 오버레이가 "지워진 파일"로 적어서 순정 코어까지 사라져요.
- 넷플레이를 하려면 두 기기에 **같은 파일**을 넣어요.

### 다른 기기 · 운영체제

- 이 `.so` 는 glibc 2.34 이상인 **aarch64 리눅스**용이고 Cortex-A53 에 맞춰 지었어요. KNULLI 가 아닌 곳에서는 코어 이름이 `mame2010_libretro.so` 이고, 정보 파일은 `mame2010_libretro.info` 이름 그대로 다른 정보 파일 옆에 넣어요.
- 쓸 CPU 에 맞춰 지어야 해요. Cortex-A55 에 맞춰 지은 코어는 RG35XX Pro 의 Cortex-A53 에서 켜자마자 꺼졌어요.
- 안드로이드용은 지어 둔 파일이 [안드로이드 묶음](../../android/README.ko.md)에 있어요. 에뮬레이터에서만 돌려 봤고 실제 기기에서는 해 보지 않았어요.
- **안드로이드 파일과 리눅스 파일을 섞어서 넷플레이하지 마세요.** 에뮬레이터에서 11개 게임 가운데 9개의 소리가 두 파일에서 똑같지 않았고, `fourtrax` 와 `finalap3` 는 화면도 달랐어요.

## 소스에서 짓기

아래 명령을 파일(예: `build.sh`)로 저장해 `sh build.sh` 로 돌리세요. 한 줄이라도 실패하면 거기서 멈춰서, 패치가 안 얹혔는데 빌드로 넘어가는 일이 없어요.

```sh
set -e        # 한 줄이라도 실패하면 거기서 멈춰요

# 패치(이 저장소)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/arcade-mame2010"

# 기준 커밋의 원본
git clone https://github.com/libretro/mame2010-libretro.git
cd mame2010-libretro
git checkout 16a9093cf0fded4895c035e7fb01e88f38eaf08d

# 패치를 차례대로 얹기
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply --whitespace=nowarn "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1

make platform=unix PTR64=1 CC="gcc -mcpu=cortex-a53" LD=g++ \
  PLATCFLAGS="-D__LIBRETRO__ -fstrict-aliasing -fno-merge-constants -DALIGN_INTS -DALIGN_SHORTS -mcpu=cortex-a53"      # Debian 12 aarch64, gcc 12
strip mame2010_libretro.so
```

- 줄바꿈이 윈도우 꼴인 파일이 많고 패치도 그 꼴 그대로예요. `git apply` 대신 `patch` 를 쓴다면 `patch -p1 --binary` 로 얹으세요.
- 공개한 파일은 이 옵션으로 두 번 지은 거예요. 한 번은 게임 13개를 돌려 프로필을 얻으려고, 또 한 번은 그 프로필을 써서(`-fprofile-use -fprofile-partial-training`) 지었어요. 프로필은 공개하지 않아요. 직접 지은 파일은 md5 가 다르고 조금 느려요.
- 제대로 걸렸는지 보려면 `make` 전에 `git add -A && git write-tree` 를 돌려 보세요. 아홉 장을 모두 걸면 `38e91d42711c960fb9a2115ce2176edfe16d87b2` 가 나와요. 리눅스 파일의 소스인 앞의 여덟 장까지면 `968a04019d31bb6126bdbed7a923d8a8d4f8db05` 예요.

안드로이드(arm64)는 패치를 건 소스 폴더에서 NDK 28 로 지어요.

```sh
ndk-build -C jni APP_ABI=arm64-v8a APP_PLATFORM=android-21 APP_LDFLAGS=-Wl,-z,max-page-size=16384 GIT_VERSION='" 16a9093"'
# libs/arm64-v8a/libretro.so -> mame2010_libretro_android.so
```

## 알려진 한계

- **넷플레이에는 너무 무거운 게임이 있어요.** `crysking` 과 `evosocc` 는 상태 하나가 26MB 이고, `primrage` 는 한 장에 시간이 너무 많이 들어요. 이 셋은 상태 저장만 쓰세요.
- **두 기기에 같은 파일이 있어야 해요.** 상태는 한 번짜리 타이머를 코어 파일 안의 자리로 기억해요. 다르게 지은 코어는 상태를 불러오기는 하지만 이 타이머를 빼놓아요. 담을 수 있는 타이머는 32개까지예요.
- **넷플레이 중에는 MAME 메뉴를 열지 마세요**(기본 버튼은 R3). 메뉴가 열려 있는지는 상태에 들어 있지 않아서 두 화면이 서로 달라져요.
- **MAME 메뉴에서 바꾼 버튼 배치**는 `cfg` 파일에 저장돼요. 두 기기의 이 파일이 같아야 해요. 레트로아크는 넷플레이 손님에게 다른 저장 폴더(원래 폴더 안의 `.netplay`)를 주기 때문에 거기에도 넣어야 해요. `finalap3` 에서 알게 됐어요. 이 게임은 기본 배치에서 기어와 가속 페달이 같은 버튼이에요.
- [어떻게 시험했나](#어떻게-시험했나)에 적은 게임만 확인했어요. MAME 0.139 에는 게임이 수천 개 더 있고, 다른 기판에는 아직 빠진 값이 있을 수 있어요. 어긋나는 게임이 있으면 이름과 함께 이슈로 알려 주세요.
- 순정 코어에서 저장한 상태는 열리지 않아요.

## 원본에 보냈나

- 1번 패치의 내용은 [#176](https://github.com/libretro/mame2010-libretro/pull/176)(다른 분이 올린 것), 7번 패치의 오타 고침은 [#178](https://github.com/libretro/mame2010-libretro/pull/178)(저희가 올린 것)로 열려 있어요. 2026-12-29 에 둘 다 열려 있었어요.
- 나머지는 보내지 않았어요.

## 라이선스

MAME 2010 은 **MAME 라이선스**이고 **비상업**이에요(원문은 원본의 `docs/license.txt` 를 그대로 옮긴 [`LICENSE.txt`](LICENSE.txt)). 팔거나 상업 제품 · 상업 활동에 쓸 수 없고, 이 코어를 넣은 기기나 이미지를 파는 것도 마찬가지예요. 고친 판은 소스 전체를 함께 내야 해요. 위 원본 커밋에 앞의 여덟 장을 더한 것이 리눅스 파일의 소스 전체이고, 9번까지 더한 것이 안드로이드 파일의 소스 전체예요. 릴리즈에 있는 소스 묶음에는 아홉 장이 모두 걸려 있어요. 패치도 같은 조건이에요.
