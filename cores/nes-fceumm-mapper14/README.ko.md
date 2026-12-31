<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-off.svg" height="44" alt="English"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-on.svg" height="44" alt="한국어 (선택됨)"></a></p>

# FCEUmm 고침 — 매퍼 14(SL1632) · 매퍼 176(FS005) · 512KB VRC4

> 패미컴 매퍼 14(SL1632)에 작업용 램 8KB 를 붙인 FCEUmm 이에요. 프로그램 512KB · 그림 512KB 인 'Downtown Special - Kunio-kun no Jidaigeki Da yo Zenin Shuugou!' 한글화 롬이 검은 화면에서 멈추지 않고 켜져요. 2026-12-25 판부터는 매퍼 176 서브매퍼 2(FS005)의 `$5000`~`$5FFF` 작업용 램도 읽어서, 'Chaos World' 한글화 롬이 제 속도로 돌아요. 2026-12-26 판부터는 매퍼 21 · 25(VRC4)에서 512KB 프로그램의 뒤쪽 절반도 읽어서, 'Ganbare Goemon Gaiden' 두 편의 한글화 롬이 켜져요.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/nes-fceumm-mapper14-linux-aarch64.zip) &nbsp; [← 전체 코어](../../README.ko.md)

| | |
|---|---|
| 코어 파일 | `fceumm_libretro.so` (리눅스 aarch64, 4,262,424 바이트, strip 안 한 파일) |
| 판 | 코어가 알리는 판 `(SVN)-63643ba-hb11` (코어 이름 `FCEUmm`) |
| md5 | `d7575136a248d017686db2e7136348ba` |
| sha256 | `a6bf8d695a30bedcfdb65f41cee123e39552675aa288e79091bc8acc6dc8aa7a` |
| 원본 | [libretro/libretro-fceumm](https://github.com/libretro/libretro-fceumm) `63643ba` ("Remove FCEUD_SoundToggle", 2024-01-25). 시험한 기기에 든 순정 FCEUmm 도 같은 커밋이에요 |
| 라이선스 | GPL-2.0-or-later (GPL 2.0 이상) |
| 시험한 기기 | Anbernic RG35XX Pro · KNULLI 에서 `hb5` 로 시험했고, `hb6`, `hb8`, `hb11` 로는 넷플레이 게임을 하나씩 해 봤어요. `hb7` 과 `hb8` 은 `hb6` 에서 넣은 상태 검사를 한 군데씩 고친 판이고, `hb10` 은 상태에 값을 더 담아요. 무엇을 어디서 시험했는지는 아래에 적었어요 |

## 무엇을 하나

작업용 램은 게임 카트리지 보드에 달린 여분의 메모리예요. 게임이 임시 작업장으로 쓰고, 배터리가 있는 보드에서는 세이브를 담기도 해요. 순정 FCEUmm 은 패미컴 매퍼 14(SL1632 보드)에 이 램을 붙여 주지 않아서, 롬 하나가 아예 켜지지 않았어요.

- **뭐가 문제였나.** 'Downtown Special - Kunio-kun no Jidaigeki Da yo Zenin Shuugou!' 한글화 롬(매퍼 14, 프로그램 512KB · 그림 512KB)은 작업용 램 자리(`$6000`~`$7FFF`)를 1만 1,735번 읽고 써요. 그런데 순정 FCEUmm 의 매퍼 14 는 **작업용 램이 0바이트**이고, 게다가 `$4100`~`$FFFF` 쓰기를 전부 매퍼 레지스터로 받아서, 램을 붙여도 `$6000`~`$7FFF` 쓰기가 사라졌어요. 그래서 검은 화면에서 멈췄어요.
- **고친 것.** 작업용 램 8KB 를 붙이고(배터리 표시가 있는 롬이면 저장도 돼요), 매퍼 레지스터 쓰기를 `$4100`~`$5FFF` 와 `$8000`~`$FFFF` 로 나눠서 `$6000`~`$7FFF` 는 램으로 보냈어요.
- **결과.** 한글 타이틀부터 게임 모드(1P와 COM · 1P와 2P · 협력 · 대전)와 싸움 화면까지 초당 60~61프레임으로 돌아요.
- **코어 하나로 다 돌아요.** 이 롬만 따로 메센(Mesen) 코어로 켜던 것을 없앴어요. 메센은 이 기기에서 무거워서 혼자 해도 초당 45~49프레임이었고, 두 기기 코어가 달라 같이하기도 안 붙었어요. 이제 다른 패미컴 게임처럼 FCEUmm 으로 돌아요.

### 매퍼 176 서브매퍼 2 (hb2, 2026-12-25)

- **뭐가 문제였나.** 'Chaos World' 한글화 롬은 FS005 보드(매퍼 176 서브매퍼 2)를 쓰고, 이 보드의 늘린 작업용 램을 켜요(`$A001 = $AC`). 이때는 `$5000`~`$5FFF` 도 램이에요. FCEUmm 은 여기에 쓰는 것은 받아 두면서 읽는 처리는 만들지 않아서, 읽을 때마다 엉뚱한 값이 나오고 검은 화면에서 멈췄어요.
- **고친 것.** `$5000`~`$5FFF` 를 읽으면 작업용 램 값을 돌려줘요. 서브매퍼 2 이면서 램을 늘려 켰고 `$5xxx` 레지스터는 꺼져 있을 때만이에요. 원래 코드가 쓰기를 받아 두던 조건과 똑같아요.
- **결과.** 초당 59프레임(이 화면의 최대)으로 돌고, 캐릭터를 만드는 곳까지 확인했어요. 전에는 메센 코어로만 켜졌는데 초당 48.6프레임이었어요.
- **롬 머리말이 서브매퍼 2 라고 적혀 있어야 해요.** 우리가 가진 한글화 롬은 서브매퍼 0, 배터리 램 16KB 로 적혀 있어요. 8번째 바이트를 `$00` → `$20`(서브매퍼 2), 10~11번째를 `$80 $07` → `$90 $0C`(배터리 램 32KB · 그림 램 256KB)로 고쳤어요. 기기에서 네 가지 조합을 다 켜 봤는데, 새 코어에 고친 머리말일 때만 켜지고 나머지 셋은 검은 화면이에요.

### 512KB 프로그램을 쓰는 매퍼 21 · 25 (hb3, 2026-12-26)

- **뭐가 문제였나.** 'Ganbare Goemon Gaiden - Kieta Ougon Kiseru' 와 'Ganbare Goemon Gaiden 2 - Tenka no Zaihou' 의 한글화 롬은 프로그램을 256KB 에서 512KB 로 늘려요. 진짜 VRC4 는 256KB 까지만 다룰 수 있고 FCEUmm 도 그대로 따라서, 매퍼 21 에서는 모든 칸을 앞쪽 256KB 에서, 매퍼 25 에서는 뒤쪽 256KB 에서만 가져왔어요. 이 롬들은 양쪽이 다 필요해요. 바꿔 끼우는 칸은 앞쪽 절반에서, 고정된 두 칸(시작 코드가 있는 곳)은 롬의 맨 끝에서 와야 해요. 그래서 두 게임 모두 검은 화면에 머물렀어요.
- **고친 것.** 프로그램이 딱 512KB 이고 그림 롬이 있는 카트리지이면, 고정된 두 칸을 롬 전체의 맨 끝 두 칸에서 가져와요. 칸을 고르는 레지스터는 전처럼 앞쪽 32칸 가운데서 골라요. 크기가 다른 롬은 예전 길 그대로예요.
- **결과.** 두 게임 모두 기기에서 켜져요. 이름을 적는 화면과 첫 장면까지 확인했어요. 우리 목록의 패미컴 · 디스크 시스템 파일 306개를 앞 판과 이 판으로 2,400프레임씩 버튼을 누르며 돌려 보니, 304개는 모든 프레임이 똑같았고 달라진 둘이 바로 이 게임들이에요.

### 넷플레이용 상태 (hb4, 2026-12-29)

- **뭐가 문제였나.** 넷플레이는 한 기기의 상태를 다른 기기에 그대로 옮겨요. 그런데 작은 값 두 가지가 상태에 없었어요. 매퍼 64 는 IRQ 박자를 넷으로 나누는데 그 나눗셈이 어디까지 갔는지를 담지 않아서 'Skull & Crossbones' 가 서로 달라졌어요. 디스크 시스템에서는 디스크 넣기 · 바꾸기 버튼을 누르고 있는지를 담지 않아서 한쪽에서만 디스크가 두 번 바뀔 수 있었어요. 이 버튼을 쓴 뒤에는 'Super Lode Runner' 두 편과 'Moero TwinBee' 가 서로 다르게 흘러갔어요.
- **고친 것.** 두 값을 모두 상태에 담아요. 전에 저장한 상태도 그대로 열려요.
- **결과.** 저희 목록에서 둘이 하는 패미컴 · 디스크 시스템 게임 105개에, 하고 있는 중간에 다른 코어가 들어와 넷플레이처럼 되감으며 이어 하게 했어요. 세 시점에서 모두 해 보니 서로 어긋나는 게임이 없었어요.

### 저장을 불러온 뒤 글자가 깨지던 것 (hb5, 2026-12-29)

- **뭐가 문제였나.** 매퍼 19(남코 163)에서는 칩의 램을 꺼 둔 채로 `$E0` 이상의 칸 번호를 쓸 수 있어요. 그러면 FCEUmm 은 전에 보여 주던 칸을 그대로 두는데, 상태에는 새로 쓴 번호만 들어 있었어요. 그래서 게임을 새로 켜고 저장을 불러오면 엉뚱한 칸이 그려졌어요. '여신전생 2' 한글화 롬에서는 혼자 할 때도 글자가 절반쯤 초록 무늬로 바뀌었어요.
- **고친 것.** 화면 여덟 칸이 실제로 무엇을 보여 주고 있는지도 상태에 담아요.
- **결과.** 이 게임의 저장을 세 시점에서 불러와 뒤이은 300프레임을 견줬어요. 고치기 전에는 첫 시점에서 300프레임이 모두 달랐고, 지금은 하나도 다르지 않아요. 저희가 가진 다른 매퍼 19 게임 셋과 2인용 105개는 전과 같아요. 옛 판으로 저장한 것도 열리지만 빠진 값은 들어 있지 않아서, 게임이 글자를 다시 그릴 때까지는 깨진 채로 보여요.

### 깨진 상태를 거절해요 (hb6, 2026-12-29)

- **뭐가 문제였나.** 코어는 무엇을 주든 "불러왔다"고 답했어요. 13,726바이트짜리 상태에서 끝의 한 바이트가 빠져도 성공이라고 했고, 0 으로 채운 16바이트도 상태로 쳤어요. 다 오지 않은 상태를 받으면 게임의 반은 이때, 반은 저때가 될 수 있는데 레트로아크가 알아챌 길이 없었어요.
- **고친 것.** 이제 아무것도 바꾸기 전에 상태를 끝까지 살펴봐요. 머리, 부분마다의 길이, 코어가 저장하는 값이 모두 들어 있는지를 봐요. 빠진 것이 있거나 길이가 안 맞으면 "실패"라고 답하고, 하던 게임은 그대로 이어져요. 길이는 맞는데 값만 틀린 것은 알아채지 못해요.
- **결과.** 가진 게임에서 매퍼마다 하나 이상과 디스크 시스템 게임 전부, 모두 84개를 `hb5` 와 나란히 900프레임씩 돌리면서 5프레임마다 저장하고 불러왔어요. 화면과 소리가 모든 프레임에서 같았어요. 게임마다 세 시점에서 상태를 14가지 길이로 잘라 줘 봤는데 모두 거절했고, 게임은 아무 일 없이 이어졌어요. `hb3` 로 저장한 상태도 그대로 열려요.
- 이 시험은 가상 머신(aarch64 리눅스)에서 했어요. 게임기에서는 RG35XX Pro 두 대에 `hb6` 을 넣어 두 사람 게임 하나를 넷플레이로 해 봤어요(2026-12-29). 부품 파일(.o) 322개 가운데 `hb5` 와 다른 것은 검사가 들어간 둘(`src/state.o` · `libretro/libretro.o`)뿐이에요. 상태의 꼴은 그대로라서 `hb5` 와 `hb6` 은 서로의 상태를 열 수 있어요.

### 매퍼 14 게임의 옛 상태가 다시 열려요 (hb7, 2026-12-30)

- **뭐가 문제였나.** `hb6` 의 검사는 값이 하나라도 빠진 상태를 거절해요. 그런데 매퍼 14 의 작업용 램 8KB 는 `hb1` 에서야 생겼기 때문에, 순정 코어로 저장한 상태에는 그 값이 없어요. `hb5` 는 그런 상태를 열어 그대로 이어 갔는데 `hb6` 은 거절했어요. 저희가 가진 게임에서는 'Downtown Nekketsu Monogatari' 와 'Downtown Special' 의 한글화 롬 둘이 그랬어요.
- **고친 것.** 옛 판이 저장하지 않던 값이 무엇인지 매퍼가 검사에 알려 줄 수 있게 했어요. 매퍼 14 는 작업용 램을 그렇게 알려 줘요. 다른 게임에서는 검사가 `hb6` 과 똑같고, 잘린 상태는 여전히 거절해요.
- **결과.** 패미컴 · 디스크 시스템 게임 300개를 `hb5` 와 나란히 돌려 보니 화면과 소리가 모든 프레임에서 같았어요. 순정 코어와 `hb1` · `hb3` · `hb5` 로 저장한 상태가 모두 열렸어요. 게임마다 잘라 낸 상태 아홉 가지와 빈 상태를 줘 봤는데 모두 거절했어요.
- 이 시험은 가상 머신(aarch64 리눅스)에서 했어요. 게임기에서는 RG35XX Pro 한 대로 이 롬의 상태를 저장하고 불러오는 것만 해 봤어요(2026-12-30). 상태의 꼴은 그대로라서 `hb5` · `hb6` · `hb7` 은 서로의 상태를 열 수 있어요.

### 새 FCEUmm 의 상태도 열려요 (hb8, 2026-12-31)

- **뭐가 문제였나.** 요즘 FCEUmm 은 값 두 개(`FAC3` · `TBTG`)를 더 저장해서 상태가 32바이트 커요. 이 코어는 자기 것보다 큰 상태를 모두 거절했어요. 넷플레이에서는 나중에 들어온 쪽이 하던 게임을 상태로 건네받기 때문에, 방장이 요즘 순정 코어를 쓰면 이 코어로는 들어갈 수 없었어요.
- **고친 것.** 크기 제한을 없앴어요. 값은 이름으로 찾으니 모르는 둘은 건너뛰고, 잘렸거나 깨진 상태는 `hb6` 에서 넣은 검사가 여전히 거절해요.
- **결과.** 매퍼가 서로 다른 게임 13개를 2026년 12월에 나온 순정 FCEUmm 과 견줬어요. 두 코어가 서로의 상태를 모두 열었어요. 순정 코어의 상태를 양쪽에서 열고 1분 가까이 버튼을 누른 뒤 다시 저장해 보니, 소리 거르개 값 둘(`FAC1` · `FAC2`)만 빼고 같은 이름의 값이 모두 같았어요. `hb7` 과는 화면과 소리가 모든 프레임에서 같았어요.
- 이 시험은 가상 머신(aarch64 리눅스)에서 했어요.

### 다시 돌린 프레임도 똑같이 끝나요 (hb10, 2026-12-31)

- **뭐가 문제였나.** 넷플레이는 상대의 버튼이 늦게 오면 몇 프레임 앞으로 돌아가 다시 돌려요. 그러려면 다음에 무슨 일이 일어날지 정하는 값이 상태에 모두 들어 있어야 해요. 그런데 소리 칩의 값 몇 개가 빠져 있었어요. DMC 채널이 읽어 두고 아직 내지 않은 바이트, 디스크 시스템 소리 칩의 시계, VRC6 톱니파의 높이, 그리고 다시 시작하라는 명령만 받고 아직 시작하지 않은 봉투와 스윕이에요. MMC1 은 마지막 초기화 쓰기가 언제였는지 잊었고, 매퍼 165 는 상태를 연 뒤 그림 뱅크를 일부만 되돌렸어요. 게임 306개를 아무 버튼이나 누르며 돌리다가 앞으로 돌아가 같은 프레임을 다시 돌려 보니 66개가 다른 상태로 끝났어요. 레트로아크는 두 쪽의 상태를 때때로 견주고, 다르면 상태를 통째로 다시 보내요.
- **고친 것.** 이 값들도 상태에 담아요.
- **결과.** 306개 모두 같은 상태로 끝나요. 게임 40개로 `hb8` 과 `hb10` 이 서로의 상태를 열어 보니 모두 열렸고 화면도 똑같이 이어졌어요.
- **가장 새로운 FCEUmm 의 상태.** 2026-12-29 의 FCEUmm 은 값 셋을 더 빼고 몇몇은 이름을 바꿨어요. 게임 44개 가운데 36개는 그 상태를 이 코어에서 열 수 있어요. 나머지 여덟은 `hb8` 처럼 거절해요. 디스크 시스템 게임 여섯과, 매퍼가 값을 새 이름으로 저장하는 게임 둘이에요. 반대로 저희 상태는 그쪽에서 모두 열려요.
- 이 시험은 가상 머신(aarch64 리눅스)에서 했어요.

### 상태 크기와 매퍼 342 (hb11, 2026-12-31)

추가 항목을 63개까지만 저장해 뒤쪽 값이 빠졌어요. 이제 256개까지 담고 한도를 넘으면 저장에 실패했다고 알려요. 매퍼 342 의 작업용 램은 실제로 잡은 길이만큼만 읽고 상태 크기도 직접 계산해요. 옛 상태에 없던 값은 복원할 수 없어요. 리눅스 가상 머신과 안드로이드 에뮬레이터에서 게임 3개와 시험용 롬 5개로 확인했어요. 1,062,397바이트 상태도 열렸고, 70장을 다시 돌린 화면과 소리, 마지막 상태가 같았어요.

## 무엇을 고쳤나

패치는 아홉 장이에요. 첫째는 [`patches/mapper14_wram.patch`](patches/mapper14_wram.patch), `src/mappers/mapper014.c` 두 곳이에요. 우리가 넣은 주석은 `hanbang:` 으로 시작하는데, '우리가 고친 곳' 표시일 뿐이에요.

1. `UNLSL1632_Init` 에서 `GenMMC3_Init(info, 256, 512, 0, 0)` 를 `GenMMC3_Init(info, 512, 512, 8, info->battery)` 로 바꿔요. 프로그램 크기는 256 → 512KB, 작업용 램은 0 → 8KB 이고, 배터리는 롬 머리 값을 따라요.
2. `UNLSL1632Power` 에서 쓰기 처리 `SetWriteHandler(0x4100, 0xFFFF, UNLSL1632CMDWrite)` 를 `0x4100`~`0x5FFF` 와 `0x8000`~`0xFFFF` 둘로 나눠요. 그러면 `$6000`~`$7FFF` 는 `GenMMC3Power` 가 정해 둔 작업용 램 처리에 맡겨져요.
3. 메센의 `MMC3_14` 는 MMC3 기본 램을 붙여서 이 롬이 원래 돌았어요. 같은 동작이에요.

```diff
--- a/src/mappers/mapper014.c
+++ b/src/mappers/mapper014.c
@@ -98,11 +98,14 @@
 
 static void UNLSL1632Power(void) {
 	GenMMC3Power();
-	SetWriteHandler(0x4100, 0xFFFF, UNLSL1632CMDWrite);
+	/* hanbang: leave $6000-$7FFF to the work RAM handlers set by GenMMC3Power */
+	SetWriteHandler(0x4100, 0x5FFF, UNLSL1632CMDWrite);
+	SetWriteHandler(0x8000, 0xFFFF, UNLSL1632CMDWrite);
 }
 
 void UNLSL1632_Init(CartInfo *info) {
-	GenMMC3_Init(info, 256, 512, 0, 0);
+	/* hanbang: 8KB work RAM at $6000 (Downtown Special Korean 512K/512K hack uses it; Mesen gives it too) */
+	GenMMC3_Init(info, 512, 512, 8, info->battery);
 	cwrap = UNLSL1632CW;
 	info->Power = UNLSL1632Power;
 	GameStateRestore = StateRestore;
```

둘째는 [`patches/mapper176_fs005_wram.patch`](patches/mapper176_fs005_wram.patch), `src/mappers/mapper176.c` 예요. 작은 읽기 함수 하나와, 서브매퍼 2 일 때 그 함수를 거는 줄이에요.

```diff
--- a/src/mappers/mapper176.c
+++ b/src/mappers/mapper176.c
@@ -293,6 +293,15 @@
       CartBW(A, V);
 }
 
+/* hanbang: with the RAM configuration register on and the $5xxx registers off (FS005),
+ * $5000-$5FFF is work RAM. Write5000 already stores there; without this handler reads were open bus. */
+static uint8 Read5000(uint32 A)
+{
+   if (WRAM_EXTENDED && !FK23_ENABLED)
+      return CartBR(A);
+   return cpu.openbus;
+}
+
 static void Write8000(uint32 A, uint8 V)
 {
    latch = V;
@@ -441,6 +450,8 @@
    if (WRAMSIZE)
    {
       SetReadHandler(0x6000, 0x7FFF, CartBR);
+      if (subType == 2)
+         SetReadHandler(0x5000, 0x5FFF, Read5000); /* hanbang */
       SetWriteHandler(0x6000, 0x7FFF, CartBW);
       FCEU_CheatAddRAM(WRAMSIZE >> 10, 0x6000, WRAM);
    }
```

셋째는 [`patches/vrc4_512k_prg.patch`](patches/vrc4_512k_prg.patch), `src/mappers/hw/vrc2and4.c` 예요. 프로그램이 512KB 이고 그림 롬이 있을 때만 표시를 하나 켜고, 그 표시가 켜졌을 때만 고정된 칸을 가져오는 자리가 바뀌어요.

```diff
--- a/src/mappers/hw/vrc2and4.c
+++ b/src/mappers/hw/vrc2and4.c
@@ -37,6 +37,14 @@
 
 static uint8 prgMask = 0x1F;
 
+/* hanbang: 512K PRG on mapper 21/25 (Korean translations of the two Ganbare Goemon Gaiden games).
+ * The registers still select one of the first 32 banks, the fixed banks are the last two of the ROM. */
+static uint8 prg512;
+
+static uint8 FixedBank(uint8 V) {
+	return prg512 ? V : ((V & prgMask) | big_bank);
+}
+
 static SFORMAT StateRegs[] =
 {
 	{ prgreg, 4, "PREG" },
@@ -63,13 +71,13 @@
 static void Sync(void) {
 	if (regcmd & 2) {
 		setprg8(0xC000, prgreg[0] | big_bank);
-		setprg8(0x8000, (prgreg[2] & prgMask) | big_bank);
+		setprg8(0x8000, FixedBank(prgreg[2]));
 	} else {
 		setprg8(0x8000, prgreg[0] | big_bank);
-		setprg8(0xC000, (prgreg[2] & prgMask) | big_bank);
+		setprg8(0xC000, FixedBank(prgreg[2]));
 	}
 	setprg8(0xA000, prgreg[1] | big_bank);
-	setprg8(0xE000, (prgreg[3] & prgMask) | big_bank);
+	setprg8(0xE000, FixedBank(prgreg[3]));
 	if (UNIFchrrama)
 		setchr8(0);
 	else {
@@ -183,7 +191,7 @@
 }
 
 static void M25Power(void) {
-	big_bank = 0x20;
+	big_bank = prg512 ? 0x00 : 0x20;
 	VRC24PowerCommon(M22Write);
 }
 
@@ -220,6 +228,7 @@
 	GameStateRestore = StateRestore;
 
 	prgMask = 0x1F;
+	prg512 = 0;
 	prgreg[2] = ~1;
 	prgreg[3] = ~0;
 
@@ -252,6 +261,7 @@
 	is22 = 0;
 	info->Power = M21Power;
 	VRC24_Init(info, 1);
+	prg512 = (info->PRGRomSize == 512 * 1024) && info->CHRRomSize;
 }
 
 void Mapper22_Init(CartInfo *info) {
@@ -273,6 +283,7 @@
 	is22 = 0;
 	info->Power = M25Power;
 	VRC24_Init(info, 1);
+	prg512 = (info->PRGRomSize == 512 * 1024) && info->CHRRomSize;
 }
 
 void UNLT230_Init(CartInfo *info) {
```

나머지 세 장 [`patches/netplay_states.patch`](patches/netplay_states.patch) · [`patches/state_checks.patch`](patches/state_checks.patch) · [`patches/state_checks_mapper14.patch`](patches/state_checks_mapper14.patch) 는 위 설명과 [아래 표](#패치)를 봐 주세요.

## KNULLI 에 넣기

우리가 쓰는 방식이에요. [Releases](https://github.com/Squirbie/handheld-link-cores/releases) 에서 `nes-fceumm-mapper14-linux-aarch64.zip` 을 받아 풀어 주세요.

**순정 이름 그대로 바꿔 넣어요.** 그러면 `.info` · ES 기능 · `knulli.conf` 를 손대지 않아도 패미컴 모든 게임이 이 코어로 켜져요. 파일은 `/userdata/system/hanbang_cores/`(미리 빌드한 파일이 쓰는 기본 자리)에 두고, 레트로아크가 찾는 코어 자리에는 바로가기(심볼릭 링크)를 걸어요. 게임을 끈 상태에서 아래처럼 해요.

```sh
HB=/userdata/system/hanbang_cores/fceumm_libretro.so
mkdir -p /userdata/system/hanbang_cores
cat > $HB.new < fceumm_libretro.so       # md5 가 d7575136… 인지 먼저 확인하세요
chmod 755 $HB.new && mv -f $HB.new $HB && sync
mount -o remount,rw /
ln -sfn $HB /usr/lib/libretro/fceumm_libretro.so
knulli-save-overlay
```

- **되돌리기.** 덧칠(overlay) 쪽 파일을 **덧칠 경로로** 지워요. `rm /overlay/overlay/usr/lib/libretro/fceumm_libretro.so && knulli-save-overlay` 를 하고 재부팅하세요. 겉 경로(`/usr/lib/libretro/…`)를 지우면 덧칠이 '지움 표시'를 남겨서 파일이 아예 사라지니 조심하세요. 원래 코어는 따로 받아 두세요(시험한 기기의 순정 코어는 md5 `4661bc574366aa7a1bd10f388f555544` 였어요).
- 이 롬들을 메센 코어로 켜게 해 둔 `knulli.conf` 줄이 있으면 지워요. 이 코어로 충분해요.
- 같이하기를 하려면 두 기기에 **같은 파일**을 넣어야 가장 안전해요. 판 글자가 달라도 붙기는 하지만, 에뮬레이션 상태가 어긋날 수 있어요.

### 다른 기기 · OS 에서 쓸 때

- `.so` 는 **aarch64 리눅스**용이에요. glibc 2.33 이상(`libc` · `libm`)이 필요해요. 다른 CPU · OS 는 패치로 다시 빌드해야 해요.
- **최신 원본에는 이 패치가 그대로 걸리지 않아요.** 원본은 그 뒤에 `src/mappers/` 를 `src/boards/` 로 옮기고, 매퍼 14 를 `asic_mmc3.h` 기반 새 구현(`src/boards/14.c`)으로 다시 썼어요(2026-10-11 의 `ac0d00a` 에서 확인). 새 구현에서도 이 롬이 도는지는 확인하지 않았어요.
- 알려진 한계(이 패치와 무관): 여신전생 2(Megami Tensei II) 한글판은 시험한 세 코어 모두 제목 그림이 깨져요. 그림 램을 256KB 로 늘린 특이한 패치라서 그래요. 한글 글은 FCEUmm 에서만 바르게 나와서 FCEUmm 그대로 쓰고 있어요. 오리사냥(Duck Hunt)처럼 빛총(Zapper)은 마우스로만 받아서 이 기기에서는 못 써요.

## 소스에서 빌드

아래 명령을 파일(예: `build.sh`)로 저장해 `sh build.sh` 로 돌리세요. 한 줄이라도 실패하면 거기서 멈춰서, 패치가 안 얹혔는데 빌드로 넘어가는 일이 없어요.

```sh
set -e        # 한 줄이라도 실패하면 거기서 멈춰요

# 패치(이 저장소)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/nes-fceumm-mapper14"

# 기준 커밋의 원본
git clone https://github.com/libretro/libretro-fceumm.git
cd libretro-fceumm
git checkout 63643ba02c8eaea15dbe167ef907f3da7a3e6fd7

# 패치를 차례대로 얹기
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1

make -f Makefile.libretro platform=unix GIT_VERSION="-63643ba-hb11"      # Debian 12 aarch64, gcc 12, -O2
# → fceumm_libretro.so
```

- 코어가 알리는 판 글자 `(SVN)-63643ba-hb11` 는 `GIT_VERSION` 으로 넣은 거예요. 레트로아크 넷플레이는 코어 **이름**(`FCEUmm`)만 같으면 붙고 판 글자가 다르면 경고만 하므로(레트로아크 소스 확인), 아직 순정인 기기와도 붙어요.
- 개발 때 가상 머신(Debian 12, gcc 12.2.0, `-O2`)에서 빌드했어요. CPU 플래그는 따로 주지 않았어요. 2026-12-25 에 위 명령을 첫 패치만 걸고 `hb1` 이름으로 돌려 보니, 앞 릴리즈 파일이 바이트까지 똑같이 나왔어요. 2026-12-29 에도 앞의 세 장으로 `hb3`, 앞의 네 장으로 `hb5` 가 바이트까지 똑같이 나왔고, 2026-12-30 에는 앞의 여섯 장으로 `hb7` 이 똑같이 나왔어요. 2026-12-31 에는 첫 여덟 장으로 앞 빌드(`hb10`)이 똑같이 나왔어요.
- `netplay_states.patch` 는 줄바꿈이 윈도우 꼴인 파일도 고쳐요. `git apply` 대신 `patch` 를 쓴다면 `patch -p1 --binary` 로 얹으세요.

## 패치

| 순서 | 파일 | 하는 일 |
|---|---|---|
| 1 | [`mapper14_wram.patch`](patches/mapper14_wram.patch) | 매퍼 14 에 작업용 램 8KB 를 붙이고 매퍼 레지스터 쓰기 구간을 나눠 `$6000`~`$7FFF` 가 램에 닿게 해요(`src/mappers/mapper014.c` 두 곳). 이 패치만 건 빌드가 `hb1`, md5 `d944c5c6451efea1aaab950317886426` 이에요 |
| 2 | [`mapper176_fs005_wram.patch`](patches/mapper176_fs005_wram.patch) | 매퍼 176 서브매퍼 2 가 `$5000`~`$5FFF` 의 늘린 작업용 램을 읽게 해요(`src/mappers/mapper176.c`). 앞의 둘을 건 빌드가 `hb2`, md5 `086d17747d3922b1939ea85b5279fe53` 이에요 |
| 3 | [`vrc4_512k_prg.patch`](patches/vrc4_512k_prg.patch) | 매퍼 21 · 25 에서 프로그램이 512KB 이면 고정된 두 칸을 롬의 맨 끝에서 가져와요(`src/mappers/hw/vrc2and4.c`). 앞의 셋을 건 빌드가 `hb3`, md5 `e53ae89d5cf36050d76ca9aaee46e8eb` 이에요 |
| 4 | [`netplay_states.patch`](patches/netplay_states.patch) | 매퍼 64 의 IRQ 나눗셈, 누르고 있는 디스크 버튼, 매퍼 19 가 실제로 보여 주는 그림 칸을 상태에 담고(`src/mappers/mapper064.c` · `src/mappers/mapper210.c` · `src/fds.c` · `src/fds.h` · `libretro/libretro.c`), 조금 작은 옛 상태도 받아요. 앞의 넷을 건 빌드가 `hb5`, md5 `f753d98ce2e3d75142c4fe0d5eda1d79` 이에요 |
| 5 | [`state_checks.patch`](patches/state_checks.patch) | 상태를 불러오기 전에 끝까지 살펴보고, 잘렸거나 깨진 것은 거절해요(`src/state.c` · `src/state.h` · `libretro/libretro.c`). 앞의 다섯을 건 빌드가 `hb6`, md5 `43fb3729cbae0d9b6f533c890b9ccb5c` 예요 |
| 6 | [`state_checks_mapper14.patch`](patches/state_checks_mapper14.patch) | 옛 판이 저장하지 않던 값이 무엇인지 매퍼가 알려 줄 수 있게 하고, 매퍼 14 의 작업용 램을 그렇게 알려서 그 값이 없는 옛 상태도 다시 열려요(`src/state.c` · `src/state.h` · `src/mappers/mapper014.c`). 앞의 여섯을 건 빌드가 `hb7`, md5 `c2443edbb0a850c201390c39700f6442` 이에요 |
| 7 | [`states_of_newer_versions.patch`](patches/states_of_newer_versions.patch) | 조금 더 큰 새 FCEUmm 의 상태도 받아요(`libretro/libretro.c`). 앞의 일곱을 건 빌드가 `hb8`, md5 `88261c22e7480e97949f340d3201c4a3` 예요 |
| 8 | [`states_of_the_sound.patch`](patches/states_of_the_sound.patch) | 빠져 있던 소리 칩과 MMC1 의 값을 상태에 담고, 2026년 12월의 FCEUmm 이 뺀 값이 없는 상태도 열어요. 여덟 장을 다 건 빌드가 `hb10`, md5 `dbc0c3fe89d2e15ce5d39349cda1dec5` 예요 |
| 9 | [`state_sizes_and_extra_fields.patch`](patches/state_sizes_and_extra_fields.patch) | 매퍼 342 의 작업용 램과 추가 항목, 상태 크기 계산을 고쳐요. `hb11`, md5 `d7575136a248d017686db2e7136348ba` |

- **확인함**(웹, 2026-10-29): 원본 `63643ba` 의 `src/mappers/mapper014.c`(110줄)에 패치가 지우는 두 줄 — `SetWriteHandler(0x4100, 0xFFFF, UNLSL1632CMDWrite);` 와 `GenMMC3_Init(info, 256, 512, 0, 0);` — 이 그대로 있어요.
- **확인함**(2026-12-25): `hb1` 과 `hb2` 를 나란히 빌드해 부품 파일(.o) 322개를 모두 견줬더니 **`mapper176.o` 와 `libretro.o`(판 글자) 둘만 달랐어요.** 다른 매퍼는 전과 같은 코드예요. 같은 매퍼 176 을 쓰는 'Hiryuu no Ken II' · 'Hiryuu no Ken Special' 한글화 롬(서브매퍼 0)도 전처럼 켜지고, 'Hiryuu no Ken Special' 은 두 기기 넷플레이에서 초당 59프레임으로 똑같이 맞물렸어요.
- **첫 패치로 다른 게임이 안 망가졌나?**(개발 때) 시험 기기의 패미컴 234개 중 44개를 골랐어요. 매퍼별로 롬 1개씩, 매퍼 14 롬, 디스크 시스템이에요. 순정 코어와 이 코어로 각각 600프레임을 돌려 마지막 화면을 비교했더니 **43개는 한 픽셀도 안 달랐어요.** 다른 하나는 이 롬이에요(순정은 검은 화면, 여기서는 타이틀 화면 — 고친 것). 43개 가운데 여신전생 2 한글판은 처음에 앞서 돈 순정이 만든 세이브를 읽은 차이로 달랐고, 세이브를 지우고 둘 다 다시 돌리니 같았어요. 같은 장면에서 CPU 사용량도 순정과 같았어요(레트로아크 메인 스레드 44~47% 대 40~48%).

## 원본에 보내기

지금은 보내지 않아요. `63643ba` 의 옛 구현(`src/mappers/mapper014.c`)에서는 분명한 결함이었어요(작업용 램이 없고, `$6000`~`$7FFF` 쓰기를 레지스터가 가로챔). 하지만 원본이 그 뒤에 파일을 `src/boards/14.c` 로 옮기고 매퍼 14 를 `asic_mmc3.h` 기반 새 구현으로 다시 써서(2026-10-11 `ac0d00a` 확인) 이 패치는 더 걸리지 않아요. 새 구현에서도 같은 한글 롬이 검은 화면이면 그때 새 코드에 맞춰 작은 PR 이나 이슈로 보내면 돼요. 매퍼 176 쪽 빈틈은 원본에도 있었어요. 2026-12-25 에 본 `src/boards/fk23c.c` 에도 `$5000`~`$5FFF` 읽기 처리가 없어서, 새 파일에 맞춘 작은 PR 로 보냈고([#670](https://github.com/libretro/libretro-fceumm/pull/670)), 2026-12-27 에 원본에 합쳐졌어요. 512KB VRC4 고침은 보낼 것이 없어요. 원본이 새로 쓴 VRC4(`src/boards/21_22_23_25.c`, 2026-12-26 에 `8fdf9a1` 에서 읽음)는 이 크기의 프로그램을 이미 받아 줘요. 자세한 것은 [`cores/MANIFEST.misc.jsonl`](../MANIFEST.misc.jsonl) 의 `upstream_pr_candidate` 에 있어요.

## 라이선스

원본 FCEUmm 은 **GPL-2.0 이상(GPL-2.0-or-later)** 이에요(`Copying` 은 GPLv2 이고 [`LICENSES/libretro-fceumm_Copying`](../../LICENSES/libretro-fceumm_Copying) 에 같이 뒀어요. 파일 머리말은 "version 2 … or (at your option) any later version"). 이 패치도 같은 조건이고, 코어 바이너리를 배포할 때는 고친 소스(이 패치)를 함께 공개해요.
