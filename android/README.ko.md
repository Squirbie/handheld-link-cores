<p align="center"><a href="README.md"><img src="../docs/images/lang-en-off.svg" height="44" alt="English"></a><a href="README.ko.md"><img src="../docs/images/lang-ko-on.svg" height="44" alt="한국어 (선택됨)"></a></p>

# 안드로이드(arm64)용 코어

> 이 저장소의 고친 코어를 64비트 안드로이드용 레트로아크에서 쓸 수 있게 빌드했어요. 압축 파일 하나에 다 들어 있어요.

[![Download](https://img.shields.io/badge/download-Android%20arm64-2f81f7?style=for-the-badge&logo=android)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/handheld-link-cores-android-arm64.zip) &nbsp; [← 전체 코어](../README.ko.md)

| | |
|---|---|
| 꾸러미 | `handheld-link-cores-android-arm64.zip`: 코어, 정보 파일, 라이선스, 설명, `SHA256SUMS` |
| 필요한 것 | 안드로이드 7 이상(blueMSX 는 9 이상)의 arm64 기기와 arm64 용 레트로아크 |
| 빌드한 도구 | 안드로이드 NDK 28.2.13676358, 16KB 메모리 페이지 |
| 소스 | [릴리즈](https://github.com/Squirbie/handheld-link-cores/releases) 페이지에 코어마다 `source-*.tar.xz` 하나씩 있어요. 패치를 이미 넣은 소스예요 |
| 라이선스 | 코어마다 달라요. 여섯 개는 팔 수 없어요. [라이선스](#라이선스)를 보세요 |
| 시험한 곳 | 구글의 arm64 에뮬레이터(안드로이드 16)에서만 |

> **실제 안드로이드 기기에서는 아직 켜 보지 않았어요.** 레트로아크 앱 안에서도, 안드로이드 두 대의 넷플레이로도 해 보지 않았어요. [무엇을 시험했는지](#시험한-것)는 아래에 적었어요. 써 보셨다면 어땠는지 이슈로 알려 주세요.

롬, 바이오스, 펌웨어는 들어 있지 않아요. 이 파일에 생긴 문제를 원래 코어를 만든 분들께 묻지 말아 주세요.

## 파일

<!-- files -->
| 파일 | 기종 | 이름 | 크기 | md5 | 패치 |
|---|---|---|---:|---|---|
| `gambatte_libretro_android.so` | 게임보이 · 컬러 | 원래 코어를 덮음 | 4.5 MB | `7762cd8899cbba9ea9ae98adc7337a5d` | [`gb-gambatte-link`](../cores/gb-gambatte-link/README.ko.md) |
| `mgba_dual_libretro_android.so` | GBA(통신 케이블) | 새 이름 | 1.0 MB | `9b1419a1ddee2224cd98baf613aa7d44` | [`gba-mgba-dual`](../cores/gba-mgba-dual/README.ko.md) |
| `gpsp_libretro_android.so` | GBA(무선 어댑터) | 원래 코어를 덮음 | 777 KB | `990b02a536e46df8cb481f57410b9a8a` | [`gba-gpsp-rfu`](../cores/gba-gpsp-rfu/README.ko.md) |
| `mednafen_wswan_dual_libretro_android.so` | 원더스완 · 컬러 | 새 이름 | 2.3 MB | `b5d2b11d64170dc8f5f4be331289aa9a` | [`wswan-mednafen-dual`](../cores/wswan-mednafen-dual/README.ko.md) |
| `mednafen_ngp_dual_libretro_android.so` | 네오지오 포켓 · 컬러 | 새 이름 | 902 KB | `118bd606bb3fcd827907db766fb064fb` | [`ngp-mednafen-dual`](../cores/ngp-mednafen-dual/README.ko.md) |
| `genesisplusgx_gg_dual_libretro_android.so` | 게임기어 | 새 이름 | 12.6 MB | `7cde98a10082015407dbde8e705fdfc8` | [`gg-genesisplusgx-dual`](../cores/gg-genesisplusgx-dual/README.ko.md) |
| `genesis_plus_gx_libretro_android.so` | 메가드라이브 | 원래 코어를 덮음 | 6.3 MB | `3e946f0c22acbaa41da4343b2fcdf019` | [`md-genesisplusgx`](../cores/md-genesisplusgx/README.ko.md) |
| `picodrive_libretro_android.so` | 세가 32X | 원래 코어를 덮음 | 1.8 MB | `c28c60171f88d250cdc436cc02fc6f62` | [`md32x-picodrive`](../cores/md32x-picodrive/README.ko.md) |
| `pcsx_rearmed_libretro_android.so` | 플레이스테이션 | 원래 코어를 덮음 | 1.6 MB | `6aa2312c78dce8f3e6446b50b3cc6ab6` | [`ps1-pcsx-rearmed/newer-base`](../cores/ps1-pcsx-rearmed/newer-base/README.ko.md) |
| `melondsds_libretro_android.so` | 닌텐도 DS | 원래 코어를 덮음 | 6.3 MB | `1b31b56349a0ec0f9bc783f522faaa9a` | [`ds-melonds-ds`](../cores/ds-melonds-ds/README.ko.md) |
| `bluemsx_libretro_android.so` | MSX | 원래 코어를 덮음 | 1.9 MB | `8b22c1579684ae21b2bc6599e73b2045` | [`msx-bluemsx`](../cores/msx-bluemsx/README.ko.md) |
| `fceumm_libretro_android.so` | 패미컴 | 원래 코어를 덮음 | 4.0 MB | `d50f5d6b3e2fc98e7f89039255ef6c00` | [`nes-fceumm-mapper14`](../cores/nes-fceumm-mapper14/README.ko.md) |
| `dosbox_pure_libretro_android.so` | DOS | 원래 코어를 덮음 | 3.4 MB | `5d9347dcb79d0f5b35bf921d7e6f4b89` | [`dos-dosbox-pure-ipx`](../cores/dos-dosbox-pure-ipx/README.ko.md) |
| `mame2003_plus_libretro_android.so` | 오락실 | 원래 코어를 덮음 | 44.6 MB | `203191ca7cca6858976fd6e370f2a7d3` | [`arcade-mame2003-plus/newer-base`](../cores/arcade-mame2003-plus/newer-base/README.ko.md) |
| `mame2010_libretro_android.so` | 오락실 | 원래 코어를 덮음 | 68.3 MB | `5982d8711677bd8cd7a756b06f585e4c` | [`arcade-mame2010`](../cores/arcade-mame2010/README.ko.md) |
| `fbneo_libretro_android.so` | 오락실 | 원래 코어를 덮음 | 80.4 MB | `491c1ff4fda74461e59887b0017aaf21` | [`arcade-fbneo`](../cores/arcade-fbneo/README.ko.md) |
<!-- /files -->

- **원래 코어를 덮음:** 레트로아크의 원래 코어와 파일 이름이 같아서 그 자리에 들어가요. 레트로아크의 업데이터에서 이 코어를 업데이트하면 원래 파일로 돌아가요. 되돌리고 싶을 때도 그렇게 하면 돼요.
- **새 이름:** 원래 코어 옆에 따로 들어가요.

## 넣는 법

메뉴 이름은 레트로아크 1.22.2 의 것이에요.

1. 압축 파일을 기기에서 풀어요. 예를 들면 다운로드 폴더에 풀어요.
2. 레트로아크에서 **코어 불러오기 › 코어 설치 또는 복원**을 열고, 푼 폴더로 가서 `cores` 안의 파일을 골라요. 쓸 코어마다 한 번씩 해요.
3. 그 코어로 게임을 열어요.

### 정보 파일

레트로아크는 코어마다 작은 `.info` 파일을 읽어요. *코어 설치 또는 복원*은 이 파일을 넣어 주지 않고, 기본 폴더는 앱 안쪽이라 직접 넣을 수도 없어요.

- 새 이름 코어 네 개는 이 파일이 없어도 돼요. 대신 목록에 파일 이름으로 나와요.
- **`bluemsx`, `mame2003_plus`, `mame2010` 으로 넷플레이를 하려면 할 일이 있어요.** 레트로아크에 들어 있는 정보 파일에는 이 코어들의 상태 저장이 넷플레이에 모자란다고 적혀 있어서, 레트로아크가 넷플레이를 시작하지 않아요. 저희 패치를 넣은 코어는 괜찮아요. 두 기기에서 **설정 › 코어 › 코어 정보 상태저장 기능 여부 무시**를 켜는 것이 쉬워요. 고급 설정이라 *고급 설정 보임*을 먼저 켜야 보일 수 있어요.
- 압축 파일의 `info` 폴더에 든 파일을 쓰는 방법도 있어요. **설정 › 디렉토리 › 코어 정보**를 쓸 수 있는 폴더로 바꾸고, **온라인 업데이터 › 코어 정보 파일 업데이트**를 한 다음, 그 폴더의 파일을 저희 것으로 덮고 레트로아크를 다시 켜세요.

이 순서는 레트로아크의 소스를 읽고 적었어요. 기기에서 그대로 따라 해 보지는 않았어요.

## 넷플레이

- 두 기기에 **같은 코어 파일**과 같은 게임 파일이 있어야 해요.
- **안드로이드와 리눅스 게임기 사이:** 해 보지 않았어요. MAME 2003-Plus, MAME 2010, 플레이스테이션은 안 된다고 보시는 편이 좋아요. 상태에 같은 파일만 읽을 수 있는 값이 들어 있거나, 안드로이드 파일이 리눅스 꾸러미보다 더 새로운 소스에서 나왔어요. FBNeo 파일은 리눅스의 새 판 `fbneo2026` 과 짝이고, 옛 `fbneo` 와는 짝이 아니에요.
- **`mgba_dual`, `mednafen_wswan_dual`, `mednafen_ngp_dual`, `genesisplusgx_gg_dual`** 은 한 코어 안에서 기기 두 대를 통신 케이블로 이어 돌려요. 방을 연 쪽은 1P 화면을 봐요. 들어가는 쪽 기기에서는 화면을 고르는 코어 옵션(`mgba_dual_screen`, `wswan_dual_screen`, `ngp_dual_screen`, `gg_dual_screen`)을 `2P` 로 바꾸세요.
- [`knulli-scripts`](../knulli-scripts/README.ko.md) 는 안드로이드에서 돌지 않아요. 그래서 들어갈지 묻는 창이 없고, 위의 네 코어에서 2P 의 세이브는 손님에게 돌아가지 않고 방을 연 기기에 남아요.

## 시험한 것

작은 시험 프로그램으로 안드로이드 16 에뮬레이터(arm64)에서 코어를 켜고, 리눅스에서와 같은 버튼을 누르며 60프레임마다 그림과 소리를 견줬어요.

| 코어 | 결과 |
|---|---|
| `gambatte` | 4게임, 그림과 소리가 리눅스용 파일과 같아요. 새 파일은 바로 앞의 파일과도 11게임을 견줬고, 저장하고 불러온 뒤까지 같아요 |
| `mgba_dual` | 3게임, 같아요. 지금 파일은 앞의 파일과도 4게임을 견줬고 모두 같았어요 |
| `gpsp` | 7게임, 같아요 |
| `mednafen_wswan_dual` | 6게임, 같아요 |
| `mednafen_ngp_dual` | 3게임, 같아요 |
| `genesisplusgx_gg_dual` | 3게임, 같아요 |
| `genesis_plus_gx` | 3게임, 같아요 |
| `fceumm` | hb11은 게임 3개와 시험용 롬 5개에서 70장을 다시 돌린 화면·소리와 마지막 상태가 같았어요. 앞 빌드 시험에서는 4게임, 같아요. 매퍼가 서로 다른 50게임은 같은 소스로 빌드한 맥용 파일과도 견줬는데 같았어요. 당시 파일은 바로 앞의 파일과 18게임을 견줬고, 저장하고 불러온 뒤까지 같아요 |
| `bluemsx` | 6게임, 그림이 같아요. 한 게임은 견준 40곳 가운데 한 곳에서 소리가 달랐어요 |
| `picodrive` | 32X 4게임과 메가드라이브 1게임, 같아요 |
| `fbneo` | 안드로이드 16 arm64 에뮬레이터에서 12게임 17건을 확인했어요. 같은 소스에서 실행 기록을 뺀 빌드와 결과가 같았어요. 리눅스와 비교해 처음 930장의 그림과 소리는 17건 모두 같았고 `invaders`의 상태 바이트는 달랐어요. `konamigt`는 양쪽 모두 복원 직후 소리가 달라질 때가 있었어요. |
| `mame2003_plus` | hb22.1은 게임 4개에서 70장을 다시 돌린 화면·소리와 마지막 상태가 같았어요. 앞 빌드 시험에서는 49게임, 같아요. 코어를 새로 켜서 상태를 불러온 뒤의 300장도 같아요. 8게임은 바로 앞의 파일로 넷플레이처럼 40프레임씩 되돌리기를 되풀이했는데 차이가 없었어요. 감샤라는 안드로이드에서도 리눅스에서도 가끔 돌릴 때마다 다르게 흘러가요. 당시 파일은 지난 릴리즈의 파일과 13게임을 견줬고, 저장하고 불러온 뒤까지 같아요 |
| `mame2010` | 11게임. 리눅스용 파일과 그림이 같은 것은 9개, 소리까지 같은 것은 2개예요. 몇 프레임 되돌리거나 상태를 불러와도 달라지지 않았어요. 넷플레이에서 리눅스용 파일과 섞지 마세요 |
| `pcsx_rearmed` | 2게임이 돌아가요. 같은 파일도 돌릴 때마다 프레임이 똑같지는 않아서 리눅스와 견줄 수 없었어요. 40프레임 되돌리기를 17번 했더니 한 게임은 똑같이 되풀이했고, 철권 3 은 680프레임 가운데 6프레임의 그림이 달랐어요 |
| `melondsds` | 4게임을 앞의 파일과 나란히 3,000프레임 돌렸어요. 3게임은 화면과 소리가 같았어요. 나머지 하나인 드래곤 퀘스트 몬스터즈 조커 2 프로페셔널 한글판은 검은 화면에서 멈추던 것이 이제 넘어가요. 리눅스와 견주지는 않았어요 |
| `dosbox_pure` | 5게임을 켜서 저장과 불러오기를 섞어 1,500장을 돌리고 닫았어요. 같은 파일도 켤 때마다 조금씩 다르게 흘러가서(리눅스도 그래요) 리눅스 파일과 한 장씩 견줄 수는 없어요 |

통신 케이블과 넷플레이는 이 시험에 들어 있지 않아요. 그 시험은 리눅스에서만 했어요.

묶음을 만드는 스크립트가 파일마다 arm64 인지, 16KB 정렬인지, libretro 함수가 다 있는지, 지원하는 가장 오래된 안드로이드에 있는 라이브러리와 함수만 쓰는지도 확인해요.

## 리눅스 꾸러미와 다른 점

| 코어 | 다른 점 |
|---|---|
| `melondsds` | glibc 의 메모리 할당 방식에 기대는 패치 [`0001`](../cores/ds-melonds-ds/patches/0001-rom-file-mapping.patch) 을 뺐어요. 그래서 큰 게임은 리눅스에서보다 빈 메모리가 더 필요해요. 소프트웨어 렌더러만 있고 OpenGL 은 없어요 |
| `dosbox_pure` | 원래 코어와 파일 이름이 같아요. 리눅스 꾸러미에서는 같은 코어의 이름이 `dosbox_pure_hb_ipx` 예요 |
| `pcsx_rearmed` | 더 새로운 원본에 패치를 넣었어요. [`newer-base`](../cores/ps1-pcsx-rearmed/newer-base/README.ko.md) 를 보세요 |
| `mame2003_plus` | 더 새로운 원본에 패치를 넣었어요. [`newer-base`](../cores/arcade-mame2003-plus/newer-base/README.ko.md) 를 보세요 |
| `fbneo` | 리눅스의 새 판 `fbneo2026` 과 소스와 패치가 같아요. [`arcade-fbneo`](../cores/arcade-fbneo/README.ko.md) 를 보세요. 여기서는 원래 코어와 파일 이름이 같아요 |

## 직접 빌드하기

[`build.sh`](build.sh) 로 모든 파일을 빌드할 수 있어요. 올려 둔 파일도 맥에서 소스 묶음을 풀어 이 스크립트로 빌드한 것이에요. 다른 폴더에서 한 번 더 빌드해도 바이트까지 같았으니, 위 표의 md5 로 확인해 보실 수 있어요. 맥이 아닌 곳에서는 해 보지 않았어요. 스크립트에는 안드로이드 NDK 28.2.13676358 과 make, bash 가 필요하고, 코어에 따라 cmake, ninja, perl 도 필요해요. 릴리즈 페이지에서 그 코어의 소스 묶음을 받으세요. 패치가 이미 들어 있고 스크립트도 같이 들어 있어요.

```sh
tar xf source-gb-gambatte-link.tar.xz
cd source-gb-gambatte-link
NDK=/path/to/android-ndk ./build-android.sh gambatte gambatte-libretro
# -> out/gambatte_libretro_android.so
```

다른 묶음의 코어 이름과 폴더 이름은 그 안의 `SOURCE.txt` 에 있어요. MAME 2003-Plus 와 플레이스테이션은 이름에 `newer-base` 가 붙은 묶음이 안드로이드 파일의 소스예요.

## 라이선스

코어마다 원본 프로젝트의 라이선스를 그대로 따라요. 전문은 압축 파일의 `LICENSES` 폴더에 있어요.

- `genesisplusgx_gg_dual`, `genesis_plus_gx`, `picodrive`, `mame2003_plus`, `mame2010`, `fbneo` 는 **비상업**이에요. 팔거나, 파는 기기에 넣으면 안 돼요.
- 나머지는 GPL 이고, `mgba_dual` 은 MPL 2.0 이에요.
- 정보 파일은 [libretro-core-info](https://github.com/libretro/libretro-core-info)(MIT)의 파일을 고친 것이에요.
