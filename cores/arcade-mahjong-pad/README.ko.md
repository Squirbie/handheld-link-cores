<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-off.svg" height="44" alt="English"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-on.svg" height="44" alt="한국어 (선택됨)"></a></p>

# 마작 패드 — 키보드로만 되던 오락실 마작을 게임패드로

> **상태 복원** · MAME 감싸개는 선택한 패나 동전 정보가 중간에 잘린 상태를 거절해요. FBNeo의 `mjkjidai`는 리눅스에서 앞쪽 4 KiB의 읽기·쓰기 권한과 초기 CRC가 모두 맞을 때만 그 메모리를 상태에 더해요.

> FBNeo · MAME 2003-Plus 의 오락실 마작 게임을 키보드 없이 휴대 게임기의 패드로 칠 수 있게 하는, 얇은 레트로아크 감싸개 코어 둘이에요.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-mahjong-pad-linux-aarch64.zip) &nbsp; [← 전체 코어](../../README.ko.md)

| | |
|---|---|
| 코어 파일 | `fbneo_mj_libretro.so` (18,520 바이트) · `fbneo2026_mj_libretro.so` (18,520 바이트) · `mame2003_plus_mj_libretro.so` (17,272 바이트), aarch64 리눅스 (셋 다 릴리스 zip `arcade-mahjong-pad-linux-aarch64.zip` 안에 있어요) |
| 버전 | 소스 한 파일 [`patches/hb_mjpad.c`](patches/hb_mjpad.c) (md5 `da20756e4663bf3d6fb5745d77a14b9a`)을 서로 다른 옵션으로 세 번 빌드해요. 2026.12.31 판에는 8~13번과 MAME 상태 길이 검사가 들어 있어요 |
| md5 | `fbneo_mj_libretro.so`: `41348cdacf57738b40c17e80e7b512b9`<br>`fbneo2026_mj_libretro.so`: `22e4e05460fc9358414d399be3973673`<br>`mame2003_plus_mj_libretro.so`: `1e4f8127df6ab69fde7aef5e17c2f098`<br>`fbneo_mj_libretro.so` 의 sha256: `349c1c7d3649900f0546626de5bfa63899a74edb33f27a29813090a601173503`<br>`fbneo2026_mj_libretro.so` 의 sha256: `c50e4bac98d7fe764c7b67ca9e2eec5dc850972c5044a377b9a2baa8fa13b0bf`<br>`mame2003_plus_mj_libretro.so` 의 sha256: `f12c65186448a92db8f39a98b4dfd721d69327684d7db1f4bdc982341186cf1b` |
| 감싸는 코어 | [arcade-fbneo](../arcade-fbneo/README.ko.md) 의 `fbneo_libretro.so`(옛 판, md5 `c942499fc72a61400d4e6a486841fb37`), [arcade-fbneo2026](../arcade-fbneo/README.ko.md) 의 `fbneo2026_libretro.so`(md5 `501db324df05f6f95fedcd8c8eb470f3`), [arcade-mame2003-plus](../arcade-mame2003-plus/README.ko.md) 의 `mame2003_plus_libretro.so`(md5 `19bc252ac08fe493b1389fc39bfa39fb`)예요. 파일 이름으로 열기 때문에, 같은 이름의 더 새로운 파일로 바꿔도 감싸개는 다시 빌드하지 않아도 돼요 |
| 원본 | 없어요. 직접 쓴 소스예요. FBNeo · MAME 소스는 한 줄도 안 들어 있고, 실행할 때 진짜 코어 파일을 `dlopen` 으로 열어요 |
| 라이선스 | 감싸는 코어와 같은 조건이에요. `fbneo_mj` 와 `fbneo2026_mj` 는 FinalBurn Neo 라이선스, `mame2003_plus_mj` 는 MAME 라이선스예요. 둘 다 비상업이라 팔 수 없어요. [라이선스](#라이선스) 참고 |
| 시험한 곳 | Anbernic RG35XX Pro 두 대 · KNULLI · RetroArch 1.22 에서 세 파일로 두 사람 마작을 하나씩 넷플레이로 해 봤어요. 나머지는 리눅스 가상 머신에서 확인했어요 |

> ROM · BIOS · 세이브는 이 저장소에 없어요. ROM 은 직접 가진 것만 쓰세요.

## 무엇을 하나

오락실 마작 게임은 마작 키(패를 고르는 A ~ N, 깡 · 퐁 · 치 · 리치 · 론)를 **키보드로만** 읽어요. 휴대 게임기에는 키보드가 없어서 동전 · 시작 버튼은 됐지만 패를 버릴 수가 없었어요. 이 감싸개 코어는 진짜 코어(FBNeo 또는 MAME 2003-Plus) 앞에 끼워져서, 코어가 키보드를 물으면 **1P 패드 버튼으로 대신 답하고**, 화면 아래에 A ~ N 선택 줄을 그려 줘요.

- 십자키 ←/→ 로 화면 아래 줄의 칸(A ~ N)을 고르고, A 버튼으로 그 패를 버려요.
- 29개 게임에서는 고른 패 바로 밑에 글자가 적힌 금색 표시가 나와요. 다른 게임에서는 화면 아래에 14칸짜리 줄이 나와요. 고른 칸은 금색, 나머지는 어둡게 비쳐서 게임의 패 그림이 가려지지 않아요.
- 론 · 리치 · 퐁 · 치 · 깡도 버튼 하나씩이에요. 동전(SELECT) · 시작(START)은 원래 코어 그대로예요.
- 마작 키를 키보드로 읽는 오락실 게임 30개(FBNeo 23 · MAME 2003-Plus 7)에 쓰고 있어요.
- MAME 2003-Plus 판은 마작이 아닌 다섯 게임(`vstennis` · `vsbball` · `balonfgt` · `wrecking` · `brutforc`)을 두 사람이 할 수 있게도 해 줘요. [11번](#무엇을-고쳤나)에 적었어요.

### 조작

| 버튼 | 동작 |
|---|---|
| ← / → | 칸 한 칸씩 옮기기 (누르고 있으면 18장 뒤부터 6장마다 되풀이) |
| ↓ / ↑ | 맨 왼쪽(A) / 맨 오른쪽(N, 쯔모한 패) 칸으로 |
| A | 고른 칸의 키 누르기 (패 버리기 · 메뉴 고르기). 누르기 시작한 칸을 끝까지 붙잡아요 |
| R2 | N(쯔모한 패)을 바로 누르기 |
| B | 론 (`Z`) |
| X | 리치 (`왼쪽 Shift`) |
| Y | 퐁 (`왼쪽 Alt`) |
| L | 치 (`Space`) |
| R | 깡 (`왼쪽 Ctrl`) |
| L2 | 화면 아래 줄 보이기 / 숨기기 |
| SELECT · START | 동전 · 시작 — 진짜 코어 그대로 |

## 무엇을 고쳤나

코어를 고친 것이 아니에요. 코어 앞에 얇게 끼우는 감싸개 코어를 소스 한 파일로 직접 썼어요.

1. **구조**: 두 `.so` 모두 libretro 코어로서 `retro_*` 함수를 내보내요. 처음 불릴 때 진짜 코어를 `dlopen` 하고, `dlsym` 으로 얻은 함수에 모든 호출을 **그대로 넘겨요**(메모리 · 치트 포함). 가로채는 것은 이것뿐이에요. `retro_set_environment`(화면 형식 `SET_PIXEL_FORMAT` 을 엿봄), `retro_set_video_refresh`(화면 아래 줄 그리기), `retro_set_input_poll` · `retro_set_input_state`(패드를 마작 키로 바꾸기), 그리고 상태 저장과 불러오기(7번)예요.
2. **입력**: 진짜 코어가 `RETRO_DEVICE_KEYBOARD` 로 묻는 키에 1P 패드(포트 0) 상태로 답해요. `A` ~ `N` 은 고른 칸(또는 R2 의 N)이고, `Z` · `LSHIFT` · `LALT` · `SPACE` · `LCTRL` 은 B · X · Y · L · R 이에요. 키보드가 아닌 질문(조이스틱 등)은 프런트엔드에 그대로 넘겨요. **이 모드에서는 진짜 키보드를 꽂아도 코어에는 안 들어가요**(패드만).
3. **화면**: 소프트웨어로 그려진 장(`XRGB8888` · `RGB565` · `0RGB1555`)을 복사해 맨 아래 7줄에 14칸을 그려요(3×5 점 글씨, 고른 칸은 `0xFEB713` 금색 바탕). 폭 70 미만이거나 높이 40 미만이거나 하드웨어 프레임버퍼면 그리지 않아요.
4. **켜는 조건 (두 판의 유일한 차이)**
   - **FBNeo 판**: 진짜 코어가 **처음 키보드를 물을 때** 켜져요. FBNeo 는 마작 키가 있는 게임에서만 키보드를 물어요. 컨트롤러 정보(`SET_CONTROLLER_INFO`)로는 가를 수 없었어요(FBNeo 가 키보드 칸을 스스로 지워요).
   - **MAME 2003-Plus 판** (`-DHB_MJ_ALWAYS`): 처음부터 켜져요. MAME 2003-Plus 는 입력 방식이 `simultaneous` 일 때 늘 키보드를 묻고(기본 `retropad` 는 키보드를 안 읽어요), 이 코어는 11번의 다섯 게임을 빼면 마작 게임에만 쓰니까요.
5. **진짜 코어 자리**: 컴파일 때 `HB_MJ_REAL`(문자열 경로)로 정하고, 실행할 때는 환경 변수 `HB_MJ_REAL` 이 있으면 그것을 써요(시험용). 기본값은 FBNeo 판 `/userdata/system/hanbang_cores/fbneo_libretro.so` (미리 빌드한 파일이 쓰는 기본 자리), MAME 판 `/userdata/system/hanbang_cores/mame2003_plus_libretro.so` 예요. 파일 · 기호 이름의 `hb_` · `HB_` 는 우리가 쓴 코드라는 표시일 뿐이고 이름은 바꾸지 않았어요.
6. **원본 코드 확인** (2026-10-29, `libretro/FBNeo` 의 `src/burner/libretro/retro_input.cpp`): FBNeo 는 입력 이름이 `mah a` ~ `mah n` 인 항목을 `RETROK_a` ~ `RETROK_n` 으로, `kan` = `LCTRL`, `pon` = `LALT`, `chi` = `SPACE`, `reach` = `LSHIFT`, `ron` = `z` 로 묶어요. 이 감싸개의 묶음과 같아요. 플레이어마다 키보드 하나씩(포트 `nMaxPlayers` + 플레이어 번호)으로 만들려던 코드지만 `if (nPlayer > 0) return 0;` 이 있어서 **1P 에게만** 키를 줘요. 바로 위 주석이 https://github.com/finalburnneo/FBNeo/issues/2117 을 가리켜요. 그래서 2인 마작 대전은 이 구성으로 안 돼요(이 게임들은 1인용으로 올려 뒀어요). 감싸개는 키보드 질문이 어느 포트로 오든 1P 패드로 답해요.
7. **상태 저장**: 고른 칸과 누르고 있는 버튼을 상태의 맨 뒤 16바이트에 같이 담아요. 전에는 상태를 불러오면 게임만 그때로 돌아가고 고른 칸은 지금 자리에 남아서, A 를 누르면 골라 두었던 것과 다른 패가 버려질 수 있었어요. 예전 감싸개나 진짜 코어로 저장한 상태도 열려요. 그때는 고른 칸이 N 이고 아무 버튼도 안 누른 것으로 시작해요. 이번 감싸개로 저장한 상태는 16바이트가 길어서, 2026.12.29.4 전의 감싸개나 진짜 코어만으로는 열리지 않아요. 2026-12-30 부터는 마작 키를 이미 켰는지도 여기에 담아요. 이것이 없으면 게임을 막 켠 손님이 맨 첫 장에서 버튼을 놓칠 수 있었어요.
8. **잘린 상태** (FBNeo 판, 2026-12-30): 옛 FBNeo 는 상태의 길이를 살피지 않아요. 잘린 상태를 주면 못 읽었다고 답하지만, 그때는 앞부분이 이미 게임에 들어가 있어서 곧 죽거나 멈출 수 있었어요. 이제 감싸개가 길이부터 보고, 맞지 않으면 진짜 코어에 아무것도 넘기지 않아요. 하던 게임은 그대로 이어져요. 넷플레이 중에 저장한 상태는 혼자 할 때 저장한 것과 길이가 다를 수 있는데, 어느 쪽에서든 둘 다 열려요. 새 FBNeo 와 MAME 2003-Plus 는 스스로 살피기 때문에 그대로 넘겨요.
9. **`mjkjidai`** (FBNeo 판, 2026-12-30): FBNeo 는 이 게임의 세이브 램 4KB 를 상태에 담지 않아요. 그래서 하고 있는 게임에 들어온 손님은 게임이 다르게 흘러갔어요. 이제 감싸개가 그 램을 상태에 같이 담아요. 예전 상태도 열려요.
10. **닫을 때** (2026-12-30): 레트로아크가 감싸개를 닫으면 진짜 코어도 같이 닫아요. 전에는 진짜 코어가 메모리에 남아서, 시험 프로그램으로 감싸개를 두 번째 열었을 때 `mjnquest` 와 `mgakuen2` 가 죽었어요.
11. **마작이 아닌 다섯 게임의 2인용** (MAME 2003-Plus 판, 2026-12-30): 롬 이름으로 알아봐요. 이 게임들에서는 화면 아래 줄을 그리지 않고 마작 키도 답하지 않아요.
    - **`vstennis` · `vsbball` · `balonfgt` · `wrecking`** (화면이 두 개인 닌텐도 VS. 기판): 둘이 대전을 시작하면 오른쪽 화면이 "2" 버튼을 기다려요. MAME 2003-Plus 는 그 버튼을 키보드의 `=` 키로만 읽고, 오른쪽 화면의 선수는 3P 패드로만 움직여요. 그래서 패드 두 개로는 대전이 시작되지 않았어요. 이제 감싸개가 2P 패드를 3P 자리에도 이어 주고, 2P 의 START 를 그 키로 바꿔 줘요. 코어가 `input_interface` 를 물으면 `simultaneous` 라고 답하기 때문에, 이 네 게임에는 옵션을 따로 적지 않아도 돼요.
    - **대전 시작하는 법**: 둘 다 동전(SELECT)을 넣고, 2P 가 START 를 누른 다음 오른쪽 화면이 물으면 START 를 한 번 더 눌러요. `vstennis` 는 어느 쪽이든 L 을 누르면 둘이 한편이 되어 컴퓨터와 겨뤄요.
    - **`brutforc`**: 코어에 2P 와 3P 의 동전 자리가 서로 바뀌어 있어요. 2P 가 넣은 동전이 3P 에게 가서 2P 는 참가할 수 없었어요. 우리 코어는 `bf21`(2026-12-31)부터 자리가 맞아서 감싸개는 이제 바꾸지 않아요. **코어와 감싸개를 꼭 같이 바꾸세요.** 하나만 새것이면 두 동전이 다시 뒤바뀌어요.
    - `wrecking` 과 `brutforc` 는 SELECT 를 얼마나 오래 누르든 동전을 정해진 짧은 길이로 넘겨요.
    - 이 게임들의 상태는 진짜 코어의 것보다 8바이트 길어요. 진짜 코어만으로 저장한 상태도 열려요.
12. **패 바로 밑의 표시** (2026-12-31): 화면 아래 줄은 화면 너비를 똑같이 열넷으로 나눈 것이라, 칸이 패와 어긋나고 게임이 스스로 적어 둔 글자를 가렸어요. 29개 게임에서 패가 놓이는 자리를 재서(`places` 표), 이 게임들에서는 줄을 없애고 고른 글자만 그 패 바로 밑에 보여 줘요. 패 밑에 자리가 좁은 게임에서는 표시를 낮게 그려요. 표에 적힌 화면 너비와 다르면 예전처럼 줄이 나와요.
13. **게임 셋 더** (FBNeo 판, 2026-12-31): `janjans1` · `janjans2` · `srmp4` 예요. FBNeo 의 입력 목록에는 조이스틱도 있지만 게임은 십자키에 반응하지 않아서, 이 셋도 이 감싸개로 켜야 해요.

### 확인한 것과 못 한 것

- **2026.12.31 추가 확인** · 리눅스 가상 머신에서 `fromanc2`는 MAME 감싸개로 사용하세요. 16바이트 중 1~15바이트를 잘라 낸 상태와 한 바이트를 덧붙인 상태는 거절했고, 16바이트를 전부 뺀 본체 상태는 열렸어요. 옛 FBNeo로 이 게임을 골랐을 때는 상태 크기가 0이었고 초기화 중 종료됐어요.
- **되감기 한계** · 옛 FBNeo에서 `srmp4`, `mjnquest`, `janjans1`은 70장을 다시 돌렸을 때 그림은 같고 소리는 달랐어요. 감싸개 없이도 같았어요. 새 `fbneo2026_libretro.so` 앞에 끼우면(두 기기 모두 `fbneo2026_mj`) 이 세 게임의 넷플레이용 상태 시험에서 그림·소리·마지막 상태가 같았어요. 다른 게임과 옛 상태의 호환성은 따로 확인하세요.
- **확인함(이번 것, 2026-12-30)**: 가상 머신에서 옛 FBNeo 의 마작 게임 22개와 MAME 2003-Plus 의 7개로 시험했어요.
  - FBNeo 게임마다 너무 짧거나 긴 상태를 150개쯤 줘 봤어요. 모두 거절했고, 하던 게임은 한 바이트도 바뀌지 않았어요. 지난 것은 시험한 네 게임 모두 1,000바이트쯤 넘게 잘린 상태를 받은 뒤 죽거나 멈췄어요.
  - 보통 때, 미리 돌리기, 넷플레이에서 저장한 상태를 서로 바꿔 열어도, 저장한 쪽에서 그대로 연 것과 그 뒤 300장의 그림과 소리가 같아요.
  - 두 번째 코어가 하고 있는 게임에 들어와 여덟 장마다 많게는 여섯 장씩 되감게 하고 600장을 견줬어요. `mirage` 만 4장이 다르고(지난 것도 똑같아요) 나머지는 그림이 한 장도 다르지 않았어요. `mjkjidai` 는 지난 것에서 254장이 달랐어요.
  - 상태를 불러오지 않으면 그림과 소리가 지난 것과 같아요.
- **확인함(12 · 13번, 2026-12-31)**: 가상 머신에서 옛 FBNeo 로 돌려 봤어요. 감싸개 없이는 패를 고르는 화면에서 십자키와 버튼 넷을 눌러도 화면이 바뀌지 않았고, 감싸개로는 세 게임 모두 패를 골라 버릴 수 있었어요. 표시는 27개 게임에서 A · G · N 패 밑에 놓고 눈으로 봤어요. 표에 없는 게임은 2,676장 동안 그림 · 소리 · 상태가 지난 것과 같아요.
- **확인함(11번의 다섯 게임, 2026-12-30)**: 가상 머신에서 우리 릴리스의 MAME 2003-Plus 코어로 시험했어요.
  - VS. 게임 넷은 두 사람 대전이 시작되고 경기가 이어져요. `vstennis` 는 둘이 한편인 경기도 돼요. `brutforc` 는 1P · 2P · 3P 의 동전이 저마다 제자리에 들어가요.
  - 게임마다 세 시점에서, 켠 지 1초나 5초 된 두 번째 코어를 들어오게 했어요. 여덟 장마다 많게는 여섯 장씩 되감으면서 600장을 견줬어요. 그림이 한 장도 다르지 않았어요.
  - `vstennis` · `vsbball` · `balonfgt` 를 진짜 코어만으로 저장한 상태가 감싸개에서 열리고, 그 뒤 900장의 그림이 같아요.
- **확인함(2026.12.29.4, 상태 끝의 16바이트가 들어간 것)**: 맥에서 작은 가짜 코어를 붙여 봤어요. 상태를 불러온 뒤에도 고른 칸과 누르고 있던 A, 되풀이 박자가 똑같이 이어지고, 16바이트가 없는 상태도 열리고, 진짜 코어가 거절한 상태는 고른 칸을 건드리지 않아요. 가상 머신에서는 `mjnquest` 와 `mgakuen2` 를 두 진짜 코어로 돌렸어요. 하고 있는 게임의 상태를 두 번째 코어가 받고 여덟 장마다 많게는 여섯 장씩 되감게 했더니, 그 전 것은 900장 가운데 155장과 900장 모두가 달랐고 2026.12.29.4 는 한 장도 다르지 않았어요.
- **확인함(2026.12.29.3 까지의 것, 키 처리는 같아요)**: 키를 눌러 보는 가상 머신 시험대에서 마작 키 게임 32개(당시 목록)를 켜 마작 판이 나오는 것을 봤어요.
- **확인함(2026.12.29.3 까지의 것)**: 기기에서 FBNeo 마작 한 게임을 동전 넣기 · 1인 고르기부터 대국 진행 · 패 버리기까지(R2 · ←/→ · L2 포함), MAME 마작 두 게임을 크레디트부터 배패 · 대국 진행까지 해 봤어요.
- **확인함**: 이 소스가 두 옵션 모두 경고 없이 컴파일되는 것(맥, `-Wall -Wextra`, 2026-12-30). 원본 FBNeo 의 마작 키 묶음과 이 감싸개의 키 묶음이 같아요.
- **못 함**: 넷플레이로 끝까지 해 보기, 2P 마작, FBNeo 의 나머지 마작 키(`ff` 등), 감싸개를 빼고 켰을 때와의 속도 비교. 이번 것은 RG35XX Pro 한 대에서 `akiss` 와 `mgakuen` 을 켜 봤고, `akiss` 는 상태 저장과 불러오기도 됐어요(2026-12-30). `akiss` 는 원래 있는 옛 FBNeo 로는 초당 28프레임쯤이라 느려요. 새 판 `fbneo2026` 앞에 끼우면 59프레임이 나와요(`fbneo2026_mj`). 11번의 다섯 게임은, 같은 고침을 넣어 우리 기기용으로 만든 감싸개로는 RG35XX Pro 두 대에서 해 봤어요. 2026.12.29.4 는 기기에서 `fbneo_mj` 만 해 봤어요. `akiss` 를 RG35XX Pro 두 대의 넷플레이로 켰고, 두 화면의 그림과 고른 키가 같았어요(2026-12-29). 이번 판으로는 같은 두 기기에서 `bnstars`(`fbneo_mj`)와 `fromanc2`(`mame2003_plus_mj`)를 넷플레이로 켰어요. 동전을 넣고 START 와 A 를 몇 번 누른 뒤의 두 화면이 같았어요(2026-12-31).

### 한계

- **2P 마작은 안 돼요.** FBNeo 가 2P 마작 키를 아예 안 읽어요.
- FBNeo 가 읽는 나머지 마작 키(`ff` · `lc` · `bet` · `score` · `big` · `small` · `wup`)는 이 감싸개가 답하지 않아요. 이 키가 꼭 필요한 게임은 못 쳐요.
- 조이스틱으로 치는 마작(키보드를 안 쓰는 것)과 조이스틱 모드가 있는 일부 기판 마작은 **감싸개 없이 원래 FBNeo** 가 나아요. 우리도 그렇게 되돌렸어요. KNULLI 설정 생성기가 FBNeo 게임마다 `fbneo-dipswitch-<롬>-Controls=Joystick` 줄을 써 주는데, 감싸개 코어로 켜면 이 줄이 안 써져요.
- 넷플레이로는 게임을 켜고 처음 1분쯤만 해 봤어요. 한 판을 끝까지 쳐 보지는 않았어요.

## 코어 옵션

| 어디서 | 이름 | 값 | 하는 일 |
|---|---|---|---|
| 레트로아크 코어 옵션 (MAME 판, 게임별로 설정) | `mame2003-plus_input_interface` | `simultaneous` | MAME 2003-Plus 는 이 입력 방식에서만 마작 키를 키보드로 읽어요. 기본값 `retropad` 는 키보드를 안 읽어요. 11번의 다섯 게임에는 이 줄이 없어도 돼요. |
| 환경 변수 (실행할 때) | `HB_MJ_REAL` | 진짜 코어 `.so` 파일의 경로 | 컴파일 때 박힌 경로를 덮어써요(시험용). |
| 컴파일 정의 | `HB_MJ_REAL` | 문자열 경로, 예: `"/userdata/system/hanbang_cores/fbneo_libretro.so"` | 진짜 코어의 기본 경로를 정해요. |
| 컴파일 정의 | `HB_MJ_ALWAYS` | 정의하거나 안 하거나 | 감싸개가 처음부터 켜져요. MAME 판에 써요. |

## KNULLI 에 넣기

[최신 릴리스](https://github.com/Squirbie/handheld-link-cores/releases/latest)에서 `arcade-mahjong-pad-linux-aarch64.zip` 을 받아 풀어 주세요. 안에 `fbneo_mj_libretro.so`, `fbneo2026_mj_libretro.so`, `mame2003_plus_mj_libretro.so` 세 파일이 있어요. 감싸개는 진짜 코어도 함께 넣어야 해요([arcade-fbneo](../arcade-fbneo/README.ko.md), [arcade-mame2003-plus](../arcade-mame2003-plus/README.ko.md) 참고). 우리가 넣은 방식은 이래요.

1. **파일 자리**: `.so` 파일들을 `/userdata/system/hanbang_cores/` (SD 카드 쪽)에 넣고 md5 를 맞춰 본 뒤, `/usr/lib/libretro/` 에 같은 이름의 **바로가기(심볼릭 링크)** 를 만들어요. 감싸는 진짜 코어 파일(`fbneo_libretro.so` · `fbneo2026_mj` 를 쓸 때는 `fbneo2026_libretro.so` · `mame2003_plus_libretro.so`)이 같은 폴더에 **그 이름으로** 있어야 해요(경로가 코어 안에 들어 있어요).
2. **정보 파일**: 새 코어 이름이라 `.info` 가 필요해요. 진짜 코어의 `.info` 를 복사하면서 `display_name` 만 바꿨어요. `Arcade (FinalBurn Neo Mahjong Pad)` · `Arcade (FinalBurn Neo 2026 Mahjong Pad)` · `Arcade (MAME 2003-Plus Mahjong Pad)` (`/usr/share/libretro/info/fbneo_mj_libretro.info`, `fbneo2026_mj_libretro.info`, `mame2003_plus_mj_libretro.info`)예요.
3. **저장**: 시스템 쪽(`/usr`) 바로가기와 `.info` 는 KNULLI 의 덧칠(overlay)에 있으니 `knulli-save-overlay` 로 저장해요.
4. **게임별 줄** (`/userdata/system/knulli.conf`): 아래 '게임 고르기'로 가린 게임마다 넣어요.
   ```
   # FBNeo 마작 키 게임
   arcade["<ROM 이름>.zip"].core=fbneo_mj
   arcade["<ROM 이름>.zip"].emulator=libretro

   # 같은 게임을 새 FBNeo 로 (arcade-fbneo2026 도 넣어야 해요)
   arcade["<ROM 이름>.zip"].core=fbneo2026_mj
   arcade["<ROM 이름>.zip"].emulator=libretro

   # MAME 2003-Plus 마작 키 게임
   arcade["<ROM 이름>.zip"].core=mame2003_plus_mj
   arcade["<ROM 이름>.zip"].emulator=libretro
   arcade["<ROM 이름>.zip"].retroarchcore.mame2003-plus_input_interface=simultaneous

   # 11번의 다섯 게임 (vstennis · vsbball · balonfgt · wrecking · brutforc)
   arcade["vstennis.zip"].core=mame2003_plus_mj
   arcade["vstennis.zip"].emulator=libretro
   ```
   넷플레이를 하려면 두 기기에 같은 감싸개 파일과 같은 줄이 있어야 해요.
   이미 다른 코어 줄이 있는 게임은 건드리지 말고 먼저 확인하세요. 고치기 전에는 `knulli.conf` 사본을 기기 안에 남겨 두세요.
5. **되돌리기**: 그 게임의 위 줄들을 지우면 원래 코어로 돌아가요.
6. 메뉴 설명에 조작(←/→ · A · R2 · B · X · Y · L · R · L2)을 적어 두면 좋아요.

### `fbneo_mj` 와 `fbneo2026_mj` 가운데 무엇을 쓸까

같은 감싸개이고, 뒤에서 여는 FBNeo 만 달라요. [arcade-fbneo2026](../arcade-fbneo/README.ko.md) 을 넣어 두었다면 `fbneo2026_mj` 를 쓰세요. RG35XX Pro 에서 `bnstars` 는 `fbneo_mj` 로 초당 25장, `fbneo2026_mj` 로 59장이 나왔고, `akiss` 는 28장이 59장이 됐어요. 아래 '되감기 한계' 에 적은 세 게임도 어긋나지 않아요.

저장해 둔 상태만 조심하세요. `fbneo_mj` 에서 저장한 상태 가운데 `akiss` · `bnstars` · `kirarast` · `suchie2` · `srmp7` · `ejsakura` · `ejanhs` 는 `fbneo2026_mj` 에서 열렸지만, 시험한 다른 마작 게임은 열리지 않았어요. 하던 판을 끝내고 바꾸거나 `fbneo_mj` 를 그대로 쓰세요. 넷플레이를 할 때는 두 기기가 같은 것을 써야 해요.

### 게임 고르기

코어가 그 게임에서 **마작 키를 키보드로 묻는** 경우와 [11번](#무엇을-고쳤나)의 다섯 게임에만 감싸개를 쓰세요.

- FBNeo: 입력 목록의 이름이 `mah` 로 시작하는 게임이에요(코어 안에서 `nMahjongKeyboards > 0`).
- MAME 2003-Plus: 마작 키보드 입력 포트가 있는 게임이에요(입력 방식 `simultaneous` 가 필요해요).
- 우리는 가상 머신 시험대에서 코어가 묻는 입력 코드를 기록해 마작 키(`A` ~ `N`)가 있는지로 가렸고, 새 게임을 넣을 때도 같은 방식으로 확인해요.

### 다른 기기 · OS 에서 쓸 때 주의

- **파일은 aarch64 리눅스(glibc 2.17 이상) 전용**이에요. 그 밖의 환경은 소스를 그 기기용으로 빌드하세요. 안드로이드 · 윈도우 · 맥에서는 `dlopen` 경로 · 확장자(`.so`)를 그 OS 에 맞춰야 해요.
- **진짜 코어 경로가 컴파일 때 박혀 있어요.** KNULLI 가 아니면 `-DHB_MJ_REAL` 로 다시 빌드하거나 환경 변수 `HB_MJ_REAL` 로 가리키세요.
- 진짜 코어는 **우리가 고친 판이 아니어도** 돼요(표준 libretro 코어면 되고, 마작 키를 키보드로 읽는 FBNeo / MAME 2003-Plus 에서만 뜻이 있어요). 다만 우리는 우리 판에서만 시험했어요. FBNeo 새 판 `fbneo2026_libretro.so` 에는 `fbneo2026_mj` 를 쓰세요.
- 프런트엔드는 RetroArch(libretro)여야 하고, MAME 판으로 마작을 하려면 코어 옵션 `mame2003-plus_input_interface = simultaneous` 가 필요해요.
- 키보드가 있는 기기에서는 필요 없어요(오히려 이 모드는 진짜 키보드를 막아요).

## 소스에서 빌드

`libretro.h`(libretro API 헤더, [libretro-common](https://github.com/libretro/libretro-common) · RetroArch 소스에 있어요)가 필요해요. 이 폴더에는 없어요. 그 파일이 있는 폴더를 `LIBRETRO_INCLUDE` 에 적어 주세요.

```sh
set -eu
LIBRETRO_INCLUDE="$HOME/libretro-common/include"

# FBNeo 판 (진짜 코어가 처음 키보드를 물을 때부터 켬)
gcc -O2 -shared -fPIC -I"$LIBRETRO_INCLUDE" \
    -DHB_MJ_REAL='"/userdata/system/hanbang_cores/fbneo_libretro.so"' \
    -o fbneo_mj_libretro.so patches/hb_mjpad.c -ldl

# 새 FBNeo 용
gcc -O2 -shared -fPIC -I"$LIBRETRO_INCLUDE" \
    -DHB_MJ_REAL='"/userdata/system/hanbang_cores/fbneo2026_libretro.so"' \
    -o fbneo2026_mj_libretro.so patches/hb_mjpad.c -ldl

# MAME 2003-Plus 판 (처음부터 켬)
gcc -O2 -shared -fPIC -I"$LIBRETRO_INCLUDE" -DHB_MJ_ALWAYS \
    -DHB_MJ_REAL='"/userdata/system/hanbang_cores/mame2003_plus_libretro.so"' \
    -o mame2003_plus_mj_libretro.so patches/hb_mjpad.c -ldl
```

- 우리 파일은 Zig 0.15.2(Clang 20.1.2)로 만들었어요. `gcc` 자리에 `zig cc -target aarch64-linux-gnu.2.17` 을 쓰고 `-s` 를 더했고, 나머지는 위와 같아요. 필요한 라이브러리는 `libc.so.6` 과 `libdl.so.2`(`GLIBC_2.17`)예요. GCC 로 빌드하면 하는 일은 같지만 md5 는 달라요.
- 확인: 이 소스는 두 옵션 모두 경고 없이 컴파일돼요(`-Wall -Wextra`, 2026-12-30).

## 패치

| 순서 | 파일 | 하는 일 |
|---|---|---|
| 1 | `patches/hb_mjpad.c` | 감싸개 소스 전체예요(패치가 아니라 완성된 소스). md5 `da20756e4663bf3d6fb5745d77a14b9a`. 두 코어는 이 한 파일에서 컴파일 옵션(`-DHB_MJ_ALWAYS` 와 컴파일 때 박는 진짜 코어 경로)만 달리해 만들어요. 소스 속 주석은 한국어예요. |

## 원본에 보내기

이 감싸개와 같은 일을 하는 원본 기능은 없어요. 그리고 **보낼 것도 없어요**([`../MANIFEST.arcade.jsonl`](../MANIFEST.arcade.jsonl) 의 `worth` 는 `false` 예요). 문제는 프런트엔드 쪽에 있어요. 패드가 키보드를 대신해야 하는데, 우리 휴대 게임기 버튼에 맞춘 외부 감싸개로 풀었기 때문에 코어 안에는 고칠 곳이 없어요. FBNeo 의 레트로아크 입력 코드는 마작 키를 키보드 키로만 묶고 1P 에게만 줘요(위 '원본 코드 확인'). MAME 2003-Plus 는 입력 방식 `simultaneous` 에서 마작 키를 키보드로 읽어요. 원본이 이런 기능을 원한다면 libretro 포트에 패드용 마작 입력 모드를 두는 것이 자연스러운 자리예요.

## 라이선스

`hb_mjpad.c` 는 우리가 쓴 코드이고, **감싸는 코어와 같은 조건**으로 내놓아요. `fbneo_mj` 로 빌드하면 FinalBurn Neo 라이선스, `mame2003_plus_mj` 로 빌드하면 MAME 라이선스를 따라요. 둘 다 비상업 라이선스라서 **팔 수 없어요.**

- 감싸개는 FBNeo · MAME 코드를 하나도 담지 않고 실행할 때 진짜 코어를 `dlopen` 으로 열어요. 그래도 감싸개와 진짜 코어를 함께 넣은 기기나 카드를 **돈 받고 파는 것**은 안 돼요. 진짜 코어의 비상업 라이선스에 걸려요.
- 감싸는 코어는 각자의 라이선스를 따라요. FBNeo 쪽은 `74a9797` 의 전문인 [`74a9797_license.txt`](../arcade-fbneo/licenses/74a9797_license.txt) 예요. [arcade-fbneo](../arcade-fbneo/README.ko.md#라이선스) 와 [arcade-mame2003-plus](../arcade-mame2003-plus/README.ko.md#라이선스) 를 보세요.
- `libretro.h`(libretro API 헤더)는 MIT 라이선스예요. 이 폴더에는 없어요.
