<p align="center"><a href="README.md"><img src="docs/images/lang-en-off.svg" height="44" alt="English"></a><a href="README.ko.md"><img src="docs/images/lang-ko-on.svg" height="44" alt="한국어 (선택됨)"></a></p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/banner-dark-ko.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/images/banner-light-ko.svg">
    <img alt="Handheld Link Cores: 휴대용 게임기 두 대로 즐기는 통신 케이블 · 무선 게임, 와이파이 하나로" src="docs/images/banner-light-ko.svg" width="100%">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/Squirbie/handheld-link-cores/releases/latest"><img alt="최신 릴리즈" src="https://img.shields.io/github/v/release/Squirbie/handheld-link-cores?sort=date&display_name=tag&style=flat-square&label=release&color=2f81f7"></a>
  <img alt="리눅스 aarch64" src="https://img.shields.io/badge/platform-Linux%20aarch64%20%C2%B7%20Android%20arm64-475569?style=flat-square">
  <img alt="RG35XX Pro · KNULLI 에서 시험" src="https://img.shields.io/badge/tested%20on-RG35XX%20Pro%20%C2%B7%20KNULLI-475569?style=flat-square">
  <img alt="코어 20개 + DSperate" src="https://img.shields.io/badge/cores-20%20%2B%20DSperate-3fb950?style=flat-square">
  <a href="#라이선스"><img alt="라이선스: 코어마다" src="https://img.shields.io/badge/license-per%20core-f0883e?style=flat-square"></a>
</p>

<p align="center">
  <b>통신 케이블 게임을 휴대용 게임기 두 대로, 와이파이로.</b><br>
  레트로아크 넷플레이를 게임보이 · GBA · 원더스완 · 네오지오 포켓 · 게임기어의 통신 케이블로 바꾸는 코어,
  집 와이파이에서도 잘 버티는 DS 무선 통신, 오락실 · MSX 넷플레이가 어긋나지 않게 하는 고침, IPX 넷플레이 때 꺼지지 않는 DOS 를 모았어요.
</p>

<p align="center">
  <a href="#한눈에">한눈에</a> ·
  <a href="#무엇이-들었나">무엇이 들었나</a> ·
  <a href="#받기">받기</a> ·
  <a href="#빠르게-시작-knulli">빠르게 시작</a> ·
  <a href="#어떻게-이어지나">어떻게 이어지나</a> ·
  <a href="#자주-묻는-것">자주 묻는 것</a> ·
  <a href="#라이선스">라이선스</a>
</p>

---

## 한눈에

<table>
<tr>
<td width="33%" valign="top">

**🔗 와이파이로 잇는 통신 케이블**

한 코어 안에서 게임기 두 대를 같은 박자로 돌리고, 레트로아크 넷플레이가 두 기기를 똑같이 맞춰요. GBA · 원더스완 · 네오지오 포켓 · 게임기어 통신 게임이 진짜 케이블을 꽂은 것처럼 돌아가요.

</td>
<td width="33%" valign="top">

**📡 DS 무선 통신**

DSperate(melonDS 바탕)로 두 기기를 집 네트워크에서 이어요. 끊김이 훨씬 줄었고, 다운로드 플레이 · 세 명 방 · 같은 게임끼리 자동으로 붙기도 돼요.

</td>
<td width="33%" valign="top">

**🎮 게임보이 통신 · 적외선**

감바테가 바이트 하나하나의 박자를 게임마다 정한 시간 안에 맞추고, 게임보이 컬러 적외선도 넷플레이로 이어요.

</td>
</tr>
<tr>
<td width="33%" valign="top">

**💾 각자 자기 세이브**

손님의 세이브가 방장 기기의 2P 칸에 들어가 함께 놀고, 끝나면 손님 기기로 돌아가요. 서로 이어지는 다른 판끼리(짝 게임)도 붙어요.

</td>
<td width="33%" valign="top">

**🕹️ 어긋나지 않는 오락실 넷플레이**

MAME 2003-Plus 상태 저장에 스케줄러 · 타이머 · IRQ 대기줄 · 기판 메모리를 담아 손님 화면이 더는 어긋나지 않아요. FBNeo 의 타이토 F3 상태는 4.8MB 에서 0.63MB 로 줄었어요.

</td>
<td width="33%" valign="top">

**🧰 작지만 중요한 고침**

메가드라이브 넷플레이가 어긋나지 않고, MSX 게임 안 저장이 파일로 남고, 패미컴 매퍼 14 · 176 의 작업용 램이 제대로 돌고, DOS IPX 넷플레이가 꺼지지 않고, 오락실 마작 키를 패드로 쳐요.

</td>
</tr>
</table>

<p align="center">
  <img src="docs/images/join-window-ko.png" width="440" alt="같이하기 창: '같은 게임 방이 열려 있어요', 방장 1번 기기, [A] 같이하기, [B] 혼자 하기">
</p>
<p align="center"><sub>둘째 기기에서 같은 게임을 켜면 이미 열린 방에 같이할지 물어요 — 메뉴도, 주소 입력도 없어요. 10초 안에 안 고르면 혼자 하기로 켜져요.</sub></p>

## 예시 화면

와이파이로 이은 RG35XX Pro 두 대의 실제 화면이에요. 왼쪽이 1번 기기(방장), 오른쪽이 2번 기기(손님)예요.

<table>
<tr>
<td width="50%"><img src="docs/images/gallery/compare-ko.png" alt="원래 넷플레이와 다른 점: 게임기 한 대를 나눠 쓰기 대신 코어 하나 안에서 게임기 두 대가 같은 박자로"></td>
<td width="50%"><img src="docs/images/gallery/ds-card-ko.png" alt="저사양 화면 하나짜리 기기의 DS: 통신 중 초당 58~59장 · 덜 끊김 · 다른 화면 창"></td>
</tr>
<tr>
<td><img src="docs/images/gallery/gba-link-ko.png" alt="GBA 통신 케이블을 와이파이로: 기기마다 자기 쪽 화면"></td>
<td><img src="docs/images/gallery/ds-wireless-ko.png" alt="DS 무선 통신: 두 기기가 같은 세계를 각자 화면으로"></td>
</tr>
<tr>
<td><img src="docs/images/gallery/gb-link-ko.png" alt="게임보이 통신 대전: 1번 기기는 '자신의 차례', 2번 기기는 '상대의 차례'"></td>
<td><img src="docs/images/gallery/ngp-link-ko.png" alt="네오지오 포켓 통신 케이블: 기기마다 자기 캐릭터를 고름"></td>
</tr>
</table>

## 무엇이 들었나

| 기종 | 꾸러미 | 무엇을 고쳤나 | 바탕 |
|---|---|---|---|
| 닌텐도 DS | [`ds-melonds-ds`](cores/ds-melonds-ds/README.ko.md) | 큰 롬 파일을 램에 다 올리지 않고 매핑해서 256~512MB 게임이 메모리 부족으로 꺼지지 않아요. 두 기기 넷플레이 기다림을 고치고(진짜 시계 · 빈 답도 답으로 셈) DraStic 같은 조작 · 화면 배치 · 왼쪽 위 작은 화면을 더했어요. | [melonDS DS](https://github.com/JesseTG/melonds-ds) v1.4.0 |
| 닌텐도 DS | [`ds-dsperate`](cores/ds-dsperate/README.ko.md) | 와이파이로 두 기기 무선 통신을 끊김 없이 해요. 손님 없는 방장은 혼자 하기, fsync 세이브, 같은 게임끼리 자동으로 붙는 그룹, 세 명 같이하기, 다운로드 플레이 고침, 펌웨어 덤프가 없을 때 흰 화면이던 IPC FIFO 박자 고침이 들었어요. | [DSperate](https://github.com/beebono/DSperate) v3.0.3 |
| 닌텐도 DS | [`ds-melonds-lan`](cores/ds-melonds-lan/README.ko.md) | melonDS 본체의 LAN 같이하기를 고친 소스 패치예요. 집 와이파이에서 패킷이 늦거나 빠져도 연결이 안 끊기고, 나중에 켠 쪽도 들어올 수 있고, 잘못된 패킷은 버려요. 미리 지은 파일은 없어요. | [melonDS](https://github.com/melonDS-emu/melonDS) `906e9eb` |
| 닌텐도 DS | [`ds-bananads-wireless`](cores/ds-bananads-wireless/README.ko.md) | 바나나OS 의 DS 에뮬레이터 BananaDS 에 거는 소스 패치예요. 두 기기가 주소를 적지 않아도 서로 찾고, 같은 집에서 닌텐도 WFC 의 "친구와" 가 되고, 같이하는 동안 공유기를 거치지 않고 바로 이어져요. 미리 지은 파일은 없어요. | [SuperDrastic](https://github.com/Bananalinux/SuperDrastic) `b735f96` |
| 게임보이 · 컬러 | [`gb-gambatte-link`](cores/gb-gambatte-link/README.ko.md) | 레트로아크 넷플레이 방을 통신 케이블과 GBC 적외선으로 써요. 바이트 사이 시간을 맞춰 게임마다 정한 시간 제한을 넘기고, 감바테의 직렬 바이트 밀림과 부트롬 중 리셋 버그를 고쳤어요. 2026-12-30 판부터는 테트리스 DX 처럼 매 장 바이트를 주고받는 게임도 제 속도로 돌아요. | [gambatte-libretro](https://github.com/libretro/gambatte-libretro) `4041d5a` |
| 게임보이 어드밴스 | [`gba-mgba-dual`](cores/gba-mgba-dual/README.ko.md) | 한 코어 안에서 GBA 두 대를 같은 박자의 케이블로 이어, 통신 케이블 게임을 넷플레이로 해요. 누가 먼저 들어가도 붙고, 각자 자기 세이브, 짝 게임, 팩 하나로 여럿이 하는 싱글팩(2P 를 팩 없이 바이오스로)까지 돼요. | [mgba](https://github.com/libretro/mgba) `7a12d6d` + [tangobattle/mgba](https://github.com/tangobattle/mgba) |
| 게임보이 어드밴스 | [`gba-gpsp-rfu`](cores/gba-gpsp-rfu/README.ko.md) | GBA 무선 어댑터(RFU)가 와이파이 지연 · 몰아 오기에도 버텨요: 패킷 줄 128칸, 1.2초 끊김 판단, 늦은 답 보존, 기다림 줄이기. 포켓몬 파이어레드 · 리프그린 · 에메랄드 교환 · 대전용이에요. 루비 · 사파이어는 통신 케이블로 교환돼요. | [gpsp](https://github.com/libretro/gpsp) `6d362f6` |
| 원더스완 | [`wswan-mednafen-dual`](cores/wswan-mednafen-dual/README.ko.md) | 한 코어에 원더스완 두 대와 다시 쓴 직렬 포트를 넣고, 두 기기에서 똑같은 상태 저장을 만들어요. 각자 세이브 · 세로 화면 · 게임별 박자 · 상해 포켓 모드 · 짝 게임을 더했어요. | [beetle-wswan-libretro](https://github.com/libretro/beetle-wswan-libretro) `4b01295` |
| 네오지오 포켓 | [`ngp-mednafen-dual`](cores/ngp-mednafen-dual/README.ko.md) | 직렬 채널 0 과 바이오스 통신 함수로 두 대를 잇고, 시계 · 플래시 · Z80 상태를 결정적으로 만들었어요. 각자 세이브와 짝 게임(카드 파이터즈 SNK ↔ 캡콤, 다이브 얼러트 베키 ↔ 매트)을 더했어요. | [beetle-ngp-libretro](https://github.com/libretro/beetle-ngp-libretro) `139fe34` |
| 게임기어 | [`gg-genesisplusgx-dual`](cores/gg-genesisplusgx-dual/README.ko.md) | 기어 투 기어 케이블(병렬 · 직렬 UART · NMI)을 흉내 내 두 대를 줄 단위로 번갈아 돌려요. 각자 자기 세이브도 돼요. | [Genesis Plus GX](https://github.com/libretro/Genesis-Plus-GX) `302fe82` |
| 메가드라이브 | [`md-genesisplusgx`](cores/md-genesisplusgx/README.ko.md) | 상태 저장에서 빠진 값을 채워서 넷플레이가 어긋나지 않아요. 순정 코어로는 둘 이상이 하는 게임 82개 가운데 14개에서 두 기기의 화면이 달라졌는데, 이제 하나도 없어요. 넷플레이와 런어헤드 중에 소리가 튀는 것도 줄었어요. | [Genesis Plus GX](https://github.com/libretro/Genesis-Plus-GX) `302fe82` |
| 세가 32X | [`md32x-picodrive`](cores/md32x-picodrive/README.ko.md) | 32X 상태를 정확하게 저장해요. 코스믹 카니지와 스타워즈 아케이드가 넷플레이에서 어긋나지 않고, 코스믹 카니지의 틀린 캐릭터 그림도 고쳤어요. | [PicoDrive](https://github.com/libretro/picodrive) `ea492cc` |
| 플레이스테이션 | [`ps1-pcsx-rearmed`](cores/ps1-pcsx-rearmed/README.ko.md) | 넷플레이가 어긋나지 않아요. 순정 코어에서는 확인한 여럿이 하는 게임 12개 가운데 철권 3 을 비롯한 3개가 서로 다른 화면이 됐는데, 이제 하나도 없어요. 상태를 불러올 때 음악이 끊기던 것도 고쳤어요. 더 새로운 원본에 맞춘 패치([newer-base](cores/ps1-pcsx-rearmed/newer-base/README.ko.md))도 있어요. 안드로이드 파일은 이 바탕으로 지었어요. | [PCSX ReARMed](https://github.com/libretro/pcsx_rearmed) `9aefd42` |
| MSX | [`msx-bluemsx`](cores/msx-bluemsx/README.ko.md) | 게임 안 저장(카트리지 SRAM · 플래시)이 파일로 남고, 디스크 바꾸기가 먹고, 상태 저장이 빠짐없고 늘 같아서 두 기기 넷플레이가 갈라지지 않아요. 패드 버튼으로 MSX 키도 누를 수 있고 화면 키보드도 있어요. | [blueMSX-libretro](https://github.com/libretro/blueMSX-libretro) `572c918` |
| 패미컴 | [`nes-fceumm-mapper14`](cores/nes-fceumm-mapper14/README.ko.md) | 매퍼 14(SL1632)에 작업용 램 8KB 를 붙이고 $6000~$7FFF 쓰기를 그 램으로 보내, Downtown Special 한글화 롬의 검은 화면을 고쳤어요. 매퍼 176 서브매퍼 2(FS005)의 $5000~$5FFF 작업용 램도 읽어서, Chaos World 한글화 롬을 메센 없이 켜요. 매퍼 21 · 25(VRC4)에서 512KB 프로그램도 받아서, Ganbare Goemon Gaiden 두 편의 한글화 롬이 켜져요. | [libretro-fceumm](https://github.com/libretro/libretro-fceumm) `63643ba` |
| DOS | [`dos-dosbox-pure-ipx`](cores/dos-dosbox-pure-ipx/README.ko.md) | 넷플레이가 시작되면 DOS 를 한 번 다시 켜서 IPX · 모뎀이 처음부터 켜지게 했어요. 헤러틱 · 헥센 IPX 방을 열 때 레트로아크가 꺼지지 않아요. 게임을 끌 때 멈추던 것도 고쳤어요. | [DOSBox Pure](https://codeberg.org/schelling/dosbox-pure) 0.9.9 |
| 오락실 | [`arcade-mame2003-plus`](cores/arcade-mame2003-plus/README.ko.md) | 상태 저장에 스케줄러 · 타이머 · IRQ 대기줄 · CPU · 기판별 비디오 메모리를 담아 넷플레이 손님 화면이 비거나 어긋나지 않아요. '소리 불완전 · 색 틀림' 표시 게임도 다시 상태 저장이 되고, 읽기 전용 큰 롬 뱅크는 상태에서 빠져요. 2026-12-26 판부터는 작은 CPU 에서 더 빨라요. 2026-12-27 판부터는 동전 버튼을 조금 길게 눌러도 동전이 들어가고, 다른 장면에서 상태를 불러와도 화면과 소리가 제대로 돌아와요. 2026-12-30 판부터는 `robocop` 의 배경이 돌아오고, 288세트가 더 상태를 불러온 뒤에도 똑같이 이어져요. 더 새로운 원본에 맞춘 패치([newer-base](cores/arcade-mame2003-plus/newer-base/README.ko.md))도 있어요. 플레이스테이션 계열 기판이 더 빠르고, 안드로이드 파일은 이 바탕으로 지었어요. | [mame2003-plus-libretro](https://github.com/libretro/mame2003-plus-libretro) `61305d6` |
| 오락실 | [`arcade-mame2010`](cores/arcade-mame2010/README.ko.md) | 상태 저장에 빠진 값을 채운 MAME 2010 이에요. 순정 정보 파일이 막아 둔 상태 저장 · 되감기 · 넷플레이가 돼요. 작은 CPU 에서 더 빨라요. | [MAME 2010](https://github.com/libretro/mame2010-libretro) `16a9093` |
| 오락실 | [`arcade-fbneo`](cores/arcade-fbneo/README.ko.md) | 두 가지 판이 있어요. 새 판은 2026년 12월 소스에 패치 62개를 걸어 빌드했어요. 넷플레이와 되감기에 빠졌던 값을 더 담고, 동전과 상태 저장을 고치고, 타이토 F3 · 카네코 · 세가 · 남코 · 하이퍼스톤 게임을 빠르게 했어요. 옛 판은 순정 코어에서 9바이트만 고친 것이고, 그 판으로 만든 상태 저장이 아직 필요하면 그대로 쓰세요. | [FBNeo](https://github.com/libretro/FBNeo) v1.0.0.03 |
| 오락실 | [`arcade-mahjong-pad`](cores/arcade-mahjong-pad/README.ko.md) | 키보드로만 받는 오락실 마작 키(A~N · 깡 · 퐁 · 치 · 리치 · 론)를 패드로 답하는 감싸개 코어예요. 화면 아래에 A~N 줄을 그려요. 고른 칸도 상태 저장에 담겨서 넷플레이나 되감기 뒤에도 그대로예요. 화면이 두 개인 닌텐도 VS. 게임 넷의 두 사람 대전도 되게 해 줘요. | FBNeo · MAME 2003-Plus 를 감쌈 |
| 플레이스테이션 | [`ps1-pcsx-rearmed-link`](cores/ps1-pcsx-rearmed-link/README.ko.md) | PS1 링크 케이블 플레이 자리표시자. 아직 패치나 미리 빌드된 코어 없음 — 베이스 커밋과 링크 경로(두 PS1을 한 코어 안에 락스텝으로, 혹은 netpacket)를 기다리고 있음. | [libretro/pcsx_rearmed](https://github.com/libretro/pcsx_rearmed) |
| 드림캐스트 | [`dreamcast-flycast-link`](cores/dreamcast-flycast-link/README.ko.md) | 드림캐스트 모뎀/브로드밴드 링크 자리표시자. 아직 패치나 미리 빌드된 코어 없음 — 모뎀/브로드밴드 호출을 넷플레이 패킷으로 잇는 베이스 커밋과 다리를 기다리고 있음. | [libretro/flycast](https://github.com/libretro/flycast) |
| 닌텐도 64 | [`n64-mupen64plus-link`](cores/n64-mupen64plus-link/README.ko.md) | N64 컨트롤러 팩 / 트랜스퍼 팩 링크 자리표시자. 아직 패치나 미리 빌드된 코어 없음 — 컨트롤러 팩 / 트랜스퍼 팩 트래픽을 넷플레이 패킷으로 잇는 베이스 커밋과 다리를 기다리고 있음. | [libretro/mupen64plus-libretro](https://github.com/libretro/mupen64plus-libretro) |
| 레트로아크 | [`retroarch-netplay`](frontend/retroarch-netplay/README.ko.md) | 넷플레이 자체를 고치는 소스 패치 네 장이에요. 상태가 큰 게임에서 메모리를 덜 쓰고(상태가 4.25MiB 일 때 방장 537 → 196MiB), 손님이 한 장 뒤처진 채로 남지 않고, 방장이 저장해 둔 상태를 불러와도 손님이 끊기지 않고, 메뉴로 방에 들어갈 때 지금 돌고 있는 코어를 그대로 써요. 미리 지은 파일은 없어요. | [RetroArch](https://github.com/libretro/RetroArch) v1.22.2 |
| 안드로이드 | [`android`](android/README.ko.md) | 이 가운데 16개 코어를 안드로이드용 레트로아크(arm64)에 맞춰 지은 것이에요. 넣는 법, 시험 결과, 빌드 스크립트가 있어요. | 위의 폴더들 |

폴더마다 README(영어 · 한국어)에 기준 커밋, 거는 순서대로 패치, 코어 옵션, 넣는 법, 원본 라이선스가 있어요.
KNULLI 에 붙이는 것(같이하기 창 · 각자 세이브 · DS 직접 연결 · PSP 애드혹 중계)은 [`knulli-scripts/`](knulli-scripts/README.ko.md) 에 있어요.

## 받기

릴리즈는 날짜로 이름 붙여요(`YYYY.MM.DD`). 꾸러미마다 미리 빌드한 파일, 이름을 바꾼 코어의 `.info` 파일, 원본 라이선스, 짧은 안내가 들어 있어요. 지문은 [`SHA256SUMS.txt`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/SHA256SUMS.txt) 에 있어요.

| 꾸러미 | 들어 있는 것 | 크기 |
|---|---|---|
| [**전부**](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/handheld-link-cores-all-linux-aarch64.zip) | 아래 꾸러미 모두를 한 zip 으로 | 87.5 MB |
| [ds-melonds-ds](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/ds-melonds-ds-linux-aarch64.zip) | `melondsds_libretro.so` | 2.0 MB |
| [ds-dsperate](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/ds-dsperate-linux-aarch64.zip) | `dsperate` + 켜기 파일 | 3.2 MB |
| [gb-gambatte-link](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/gb-gambatte-link-linux-aarch64.zip) | `gambatte_libretro.so` | 478 KB |
| [gba-mgba-dual](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/gba-mgba-dual-linux-aarch64.zip) | `mgba_dual_libretro.so` + `.info` | 392 KB |
| [gba-gpsp-rfu](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/gba-gpsp-rfu-linux-aarch64.zip) | `gpsp_libretro.so` | 266 KB |
| [wswan-mednafen-dual](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/wswan-mednafen-dual-linux-aarch64.zip) | `mednafen_wswan_dual_libretro.so` + `.info` | 218 KB |
| [ngp-mednafen-dual](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/ngp-mednafen-dual-linux-aarch64.zip) | `mednafen_ngp_dual_libretro.so` + `.info` | 219 KB |
| [gg-genesisplusgx-dual](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/gg-genesisplusgx-dual-linux-aarch64.zip) | `genesisplusgx_gg_dual_libretro.so` + `.info` | 1.7 MB |
| [md-genesisplusgx](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/md-genesisplusgx-linux-aarch64.zip) | `genesisplusgx_libretro.so` | 860 KB |
| [md32x-picodrive](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/md32x-picodrive-linux-aarch64.zip) | `picodrive_libretro.so` | 930 KB |
| [ps1-pcsx-rearmed](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/ps1-pcsx-rearmed-linux-aarch64.zip) | `pcsx_rearmed_libretro.so` | 552 KB |
| [msx-bluemsx](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/msx-bluemsx-linux-aarch64.zip) | `bluemsx_libretro.so` | 761 KB |
| [nes-fceumm-mapper14](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/nes-fceumm-mapper14-linux-aarch64.zip) | `fceumm_libretro.so` | 525 KB |
| [dos-dosbox-pure-ipx](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/dos-dosbox-pure-ipx-linux-aarch64.zip) | `dosbox_pure_hb_ipx_libretro.so` | 1.2 MB |
| [arcade-mame2003-plus](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-mame2003-plus-linux-aarch64.zip) | `mame2003_plus_libretro.so` | 11.1 MB |
| [arcade-mame2010](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-mame2010-linux-aarch64.zip) | `mame2010_libretro.so` + `.info` | 19.7 MB |
| [arcade-fbneo2026](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-fbneo2026-linux-aarch64.zip) | `fbneo2026_libretro.so` + `.info` | 20.1 MB |
| [arcade-fbneo](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-fbneo-linux-aarch64.zip) | `fbneo_libretro.so` | 21.0 MB |
| [arcade-mahjong-pad](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-mahjong-pad-linux-aarch64.zip) | `fbneo_mj_libretro.so` + `fbneo2026_mj_libretro.so` + `mame2003_plus_mj_libretro.so` + `.info` | 41 KB |
| [knulli-scripts](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/knulli-scripts.zip) | 붙이는 스크립트 · 실행기 패치 · 갈무리 픽셀 글꼴 | 2.2 MB |
| [**안드로이드(arm64)**](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/handheld-link-cores-android-arm64.zip) | 안드로이드용 레트로아크 코어 16개. [`android/`](android/README.ko.md)를 보세요 | 56.6 MB |

안드로이드 파일은 에뮬레이터에서만 돌려 봤고 실제 기기에서는 켜 보지 않았어요. 넣는 법과 시험 결과는 [`android/`](android/README.ko.md)에 있어요.

릴리즈 페이지의 `source-*.tar.xz` 는 저희 패치를 넣은 코어의 전체 소스예요. 코어를 직접 빌드할 때만 필요해요.

롬 · 바이오스 · 펌웨어 · 세이브는 들어 있지 않아요. 쓸 수 있는 파일만 쓰세요.

## 빠르게 시작 (KNULLI)

기기에 SSH 로(root) 들어가서 한 줄이면 돼요. 아래 표에서 꾸러미 이름을 고르세요.

```sh
curl -fsSL https://raw.githubusercontent.com/Squirbie/handheld-link-cores/main/install.sh | sh -s -- gba-mgba-dual knulli-scripts
```

`curl` 이 없으면: `wget -qO- https://raw.githubusercontent.com/Squirbie/handheld-link-cores/main/install.sh | sh -s -- gba-mgba-dual`

스크립트를 먼저 읽어 보거나 번호 목록에서 고르고 싶다면 저장한 뒤 실행하세요.

```sh
curl -fsSL -o install.sh https://raw.githubusercontent.com/Squirbie/handheld-link-cores/main/install.sh
sh install.sh            # 번호 목록
sh install.sh --list     # 꾸러미 이름과 이미 넣은 것
```

| 이걸 하려면 | 이 꾸러미 |
|---|---|
| 게임보이 어드밴스 통신 케이블 같이하기 | `gba-mgba-dual` |
| 무선 어댑터 교환 · 대전 (포켓몬 파이어레드 · 리프그린 · 에메랄드) | `gba-gpsp-rfu` |
| 게임보이 · 게임보이 컬러 통신 케이블과 적외선 | `gb-gambatte-link` |
| 원더스완 통신 케이블 | `wswan-mednafen-dual` |
| 네오지오 포켓 통신 케이블 | `ngp-mednafen-dual` |
| 게임기어 기어 투 기어 케이블 (비상업 라이선스) | `gg-genesisplusgx-dual` |
| 안 어긋나는 메가드라이브 넷플레이 (비상업 라이선스) | `md-genesisplusgx` |
| 닌텐도 DS 두 기기 로컬 무선 | `ds-dsperate` |
| 큰 DS 롬 · 더 안정적인 DS 넷플레이 (RetroArch) | `ds-melonds-ds` |
| 안 어긋나는 오락실 넷플레이 (비상업 라이선스) | `arcade-mame2003-plus` · `arcade-fbneo2026` · `arcade-fbneo` 가운데 하나 |
| MAME 0.139 오락실 게임의 상태 저장과 넷플레이 (비상업 라이선스) | `arcade-mame2010` |
| 오락실 마작 게임을 게임패드로 (비상업 라이선스) | `arcade-mahjong-pad` (기존 FBNeo와 MAME 2003-Plus도 같이 넣어요. `fbneo2026_mj`를 쓰려면 `arcade-fbneo2026`도 고르세요) |
| 안 어긋나는 32X 넷플레이 (비상업 라이선스) | `md32x-picodrive` |
| 안 어긋나는 플레이스테이션 넷플레이 | `ps1-pcsx-rearmed` |
| 저장이 되는 MSX · 안 어긋나는 MSX 넷플레이 | `msx-bluemsx` |
| NES 매퍼 14 · 176 · 21 · 25 (검은 화면에서 멈추던 한글화 롬 넷) | `nes-fceumm-mapper14` |
| 튕김 없는 DOS IPX 넷플레이 | `dos-dosbox-pure-ipx` |
| 한 버튼 **같이하기 / 혼자 하기** 창 · 사람마다 자기 세이브 · DS 직접 연결 | `knulli-scripts` (위 코어들과 같이 넣기를 권해요) |
| 전부 | `--all` |

**두 기기에 같은 꾸러미와 같은 게임 파일이 있어야 해요.** 그다음 EmulationStation 에서 게임별 코어를 고르고(게임 → 고급 설정 → 코어) 두 기기에서 같은 게임을 켜면 돼요. `knulli-scripts` 를 넣었다면 2번 기기에 **같이하기 / 혼자 하기** 창이 떠요.

스크립트가 하는 일:

- 최신 릴리즈에서 꾸러미를 받아 `SHA256SUMS.txt` 와 맞춰 봐요. 안 맞으면 멈춰요.
- 꾸러미 README 의 넣는 법 그대로 해요. 코어는 `/userdata/system/hanbang_cores/` 에 두고 `/usr/lib/libretro/` 에 링크를 걸고, 새 이름 코어는 `.info` 도 넣고, 끝에 오버레이를 한 번 저장해요. 다시 켤 필요 없어요.
- 스크립트가 넣지 않은 파일을 덮게 되면(같은 이름의 순정 코어 등) 먼저 `/userdata/system/hanbang_cores/backup/` 으로 옮겨 두고, `--uninstall` 하면 되돌려요.
- 넣은 것은 `/userdata/system/hanbang_cores/installed.txt` 에 적어서 몇 번 다시 실행해도 안전해요. `knulli.conf` 는 건드리지 않아요.
- `--dry-run` 은 무엇을 할지만 보여 주고 아무것도 안 바꿔요. KNULLI 업데이트로 순정 코어가 돌아왔다면 같은 명령을 한 번 더 실행하세요.
- 옛 KNULLI 빌드(2024년 12월 빌드와 2025년 빌드)에도 맞춰 두었어요. 빌드의 파이썬이 3.11 이든 3.12 든 실행기를 찾아내고, `patch` 명령이 없으면 그것 없이 패치하고, `knulli-save-overlay` 가 없으면 `batocera-save-overlay` 로 저장해요. 2024년 12월보다 앞선 빌드는 실행기가 달라서 실행기 패치는 알리고 건너뛰어요.
- 업데이트하면서 `/userdata/system/claude/` 의 도우미 스크립트가 다른 판으로 바뀔 때는 쓰던 파일을 `hanbang_cores/backup/<이름>.previous` 로 남겨 둬요. 그 안의 표를 고쳐 쓰셨다면 거기서 다시 옮기면 돼요.

> [!NOTE]
> `install.sh` 는 새로 만든 것(2026-10-29)이에요. 문제가 생기면 아래 손으로 넣는 법은 늘 돼요. 나온 글을 이슈로 남겨 주시면 큰 도움이 돼요.

### 손으로 넣기

**mGBA Dual** 을 예로, 기기에 SSH 로 들어가서 해요. 꾸러미마다 README 에 그 코어에 맞는 줄이 그대로 있어요.

```sh
# 1) 코어를 제자리에 (미리 빌드한 파일이 쓰는 기본 자리)
mkdir -p /userdata/system/hanbang_cores
cp mgba_dual_libretro.so /userdata/system/hanbang_cores/

# 2) 레트로아크가 찾게 — KNULLI 는 /usr 를 덧칠(overlay)에 저장해요
mount -o remount,rw /
ln -sfn /userdata/system/hanbang_cores/mgba_dual_libretro.so /usr/lib/libretro/mgba_dual_libretro.so
cp mgba_dual_libretro.info /usr/share/libretro/info/   # 이름을 바꾼 코어만
knulli-save-overlay                                    # 옛 KNULLI 빌드는 batocera-save-overlay
```

3. 게임에 코어를 정해요: `/userdata/system/knulli.conf`(옛 빌드는 `batocera.conf`)에 `gba["내 게임.gba"].core=mgba_dual` 같은 줄을 넣거나, ES 의 게임별 고급 설정에서 골라요.
4. 둘째 기기에도 똑같이 해요. **두 기기에 같은 코어와 같은 게임 파일을 쓰는 게 가장 안전해요.** 짝 게임은 해당 코어의 안내를 따르세요.
5. 한 기기에서 넷플레이 방을 열고 다른 기기에서 들어가요 — [`knulli-scripts/`](knulli-scripts/README.ko.md) 를 넣으면 버튼 하나로 고르는 **같이하기 창**이 떠요.

> [!NOTE]
> `hanbang_cores/` 와 `/userdata/system/claude/` 는 미리 빌드한 파일에 박힌 기본 자리예요(마작 감싸개 · DSperate 가 이 자리를 불러요). 소스 속 `hb_` · `hanbang` 은 우리가 고친 곳 표시라서 `grep -rn hanbang` 으로 모두 찾을 수 있어요.

## 어떻게 이어지나

와이파이로 통신 케이블을 잇는 길은 셋이고, 코어마다 그 게임기에 맞는 길을 써요.

```mermaid
flowchart LR
  subgraph A["1번 기기 · 방장"]
    A1["레트로아크 넷플레이"] --> A2["두 대 코어<br/>게임기 1 + 게임기 2<br/>같은 박자로 이음"]
    A2 --> A3["1P 화면"]
  end
  subgraph B["2번 기기 · 손님"]
    B1["레트로아크 넷플레이"] --> B2["두 대 코어<br/>게임기 1 + 게임기 2<br/>같은 박자로 이음"]
    B2 --> B3["2P 화면"]
  end
  A1 <-- "버튼 누른 것만 오감" --> B1
```

| 길 | 쓰는 코어 | 와이파이로 오가는 것 |
|---|---|---|
| **두 대 코어** — 두 기기 모두 게임기 둘을 돌리고, 기기마다 자기 쪽 화면만 보여 줌 | GBA(mGBA Dual) · 원더스완 · 네오지오 포켓 · 게임기어 | 버튼 누른 것만. 넷플레이 되감기가 두 기기를 똑같이 맞춰서, 패치 대부분이 상태 저장을 정확하게 만드는 일이에요 |
| **넷패킷** — 기기마다 자기 게임기를 돌리고 통신 내용만 보냄 | 게임보이 · 컬러(감바테) · GBA 무선 어댑터(gpSP) · DS(melonDS DS) | 통신 바이트 · 무선 프레임 — 게임이 정한 시간 안에 닿게 박자를 맞춤 |
| **LAN 같이하기** — 에뮬 자체의 무선 통신을 UDP 로 | DS(DSperate) | DS 무선 프레임 — 와이파이에 맞춘 박자로 |

오락실 · MSX 는 보통 넷플레이를 쓰고, 상태 저장을 빠짐없게 고쳐서 되감기가 어긋나지 않게 했어요. DOS 도 보통 넷플레이를 쓰고, 넷플레이가 시작되면 IPX 를 켠 채로 DOS 를 한 번 다시 켜요.

## 어디서 쓰나

| 기기 · OS | 어떻게 |
|---|---|
| Allwinner H700 기기의 KNULLI (RG35XX Pro · Plus · H · SP · 2024, RG40XX, RG CubeXX …) | 미리 빌드한 파일이 이 기기용이에요. RG35XX Pro 두 대로 시험했어요. |
| 다른 aarch64 리눅스 (muOS · ROCKNIX · Batocera …) | 코어는 그대로 도는 경우가 많아요. 시스템 glibc 가 더 오래됐거나 다르면 패치로 다시 빌드해요. KNULLI 스크립트는 손봐야 해요. |
| 레트로아크를 쓰는 안드로이드(arm64) | 바로 넣을 수 있는 코어 16개가 있어요. [`android/`](android/README.ko.md) 를 보세요. 에뮬레이터에서만 돌려 봤어요. KNULLI 스크립트는 안 되니 레트로아크의 넷플레이 메뉴를 쓰세요. |
| 윈도우 · 맥 · x86 리눅스 | 그 기기용으로 패치를 걸어 빌드해요. |

## 소스에서 빌드

꾸러미 폴더마다 원본 저장소, 기준 커밋, `patches/series` 파일이 있어요. 기준 커밋으로 받아 패치를 차례대로 걸고, 평소처럼 libretro 로 빌드해요.

```sh
set -e        # 한 줄이라도 실패하면 거기서 멈춰요(파일로 저장해 sh 로 돌리세요)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/gba-gpsp-rfu"
git clone https://github.com/libretro/gpsp.git && cd gpsp
git checkout 6d362f608b1ea758062c8a0720f921946229ecf6
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1
make platform=unix
```

몇 폴더에는 기준 커밋에 한 번에 거는 `all-in-one/` 패치도 있어요. H700 용 빌드 메모는 폴더마다 README 에 있어요.

## 원본에 보내기

이 고침들은 원본에 들어가야 더 많은 사람이 써요. 그래서 2026-10-29 에 원본에 보냈고, 지금까지 여덟 개가 받아들여졌고, 세 개는 원본이 같은 내용을 자기 커밋으로 넣었어요(2026-12-29 확인). PR 글과 남은 후보는 [`UPSTREAM.md`](UPSTREAM.md)(영어) · [`UPSTREAM.ko.md`](UPSTREAM.ko.md)(한국어 요약)에 있어요.

| 원본 | 우리 바탕 | 그 뒤 원본 커밋 | 상태 |
|---|---|---|---|
| melonDS DS | v1.4.0 | 0 | 가지 준비됨([Squirbie/melonds-ds `netpacket-wallclock-timeout`](https://github.com/Squirbie/melonds-ds/tree/netpacket-wallclock-timeout)) — 이곳은 PR 글을 사람이 직접 쓰라는 규칙이 있어요 |
| Beetle WonderSwan | `4b01295` | 0 | 받아들여짐(2026-12-24): [libretro/beetle-wswan-libretro#105](https://github.com/libretro/beetle-wswan-libretro/pull/105) |
| Beetle NeoPop | `139fe34` | 4(우리 파일은 안 바뀜) | 열려 있음: [libretro/beetle-ngp-libretro#121](https://github.com/libretro/beetle-ngp-libretro/pull/121) |
| FBNeo | v1.0.0.03 | 4,157 | 소스 두 줄로 받아들여짐: [finalburnneo/FBNeo#2845](https://github.com/finalburnneo/FBNeo/pull/2845). 나머지 패치는 이 저장소에만 있고, FBNeo 에는 더 보내지 않아요 |
| DSperate | v3.0.3 | 411 | IPC FIFO 박자 받아들여짐: [beebono/DSperate#34](https://github.com/beebono/DSperate/pull/34) |
| gambatte | `4041d5a` | 114 | 열려 있음: [libretro/gambatte-libretro#289](https://github.com/libretro/gambatte-libretro/pull/289)(부트롬 중 리셋). 직렬 바이트 밀기 고침은 [#292](https://github.com/libretro/gambatte-libretro/pull/292)로 원본에 이미 들어갔어요 |
| gpSP | `6d362f6` | 74(셋은 우리 0006 · 0008 에 들어 있음) | 풀 리퀘스트 둘은 닫혔고, 원본이 2026-12-25 에 같은 내용을 따로 커밋했어요: 보낸 기기 확인([#294](https://github.com/libretro/gpsp/pull/294), [`d3f32e4`](https://github.com/libretro/gpsp/commit/d3f32e4)), 케이블 통신 박자([#314](https://github.com/libretro/gpsp/pull/314), [`2fa6a6b`](https://github.com/libretro/gpsp/commit/2fa6a6bd)) |
| blueMSX | `572c918` | 110 | 열림: 불러온 뒤 저장 칸이 닫히던 것([#215](https://github.com/libretro/blueMSX-libretro/pull/215)). 닫음: 버그 둘은 원본이 스스로 고침([#212](https://github.com/libretro/blueMSX-libretro/pull/212)). 나머지 상태 저장 고침은 아직 안 보냄 |
| MAME 2003-Plus | `61305d6` | 615 | 표시 비트 고침은 원본에 2026-10-24 들어감([#2131](https://github.com/libretro/mame2003-plus-libretro/pull/2131)). 받아들여짐: [#2177](https://github.com/libretro/mame2003-plus-libretro/pull/2177)(H6280 · 배틀 레인저스 — 최신판에서 다시 재 봄: 0/300 → 300/300) · [#2178](https://github.com/libretro/mame2003-plus-libretro/pull/2178)(읽기 전용 뱅크) · [#2261](https://github.com/libretro/mame2003-plus-libretro/pull/2261)(`puzznic` 이 배열 밖을 읽던 것) · [#2262](https://github.com/libretro/mame2003-plus-libretro/pull/2262)(메모리를 0 에서 시작). 아타리 · Vs. 시스템은 최신판에 맞춰 더 손봐야 해요. |
| FCEUmm | `63643ba` | 새로 씀 | 받아들여짐(12-27): [libretro/libretro-fceumm#670](https://github.com/libretro/libretro-fceumm/pull/670)(매퍼 176 작업용 램, 새 코드에 맞춘 것). 다른 두 매퍼는 원본이 새로 썼어요 |
| PCSX ReARMed | `9aefd42` | 1,266 | 보내지 않음. 2026년 10월 소스에 맞춘 패치는 [`newer-base`](cores/ps1-pcsx-rearmed/newer-base/README.ko.md) 에 있어요 |
| MAME 2010 | `16a9093` | 0 | 열려 있음: 타일맵 코드의 오타([libretro/mame2010-libretro#178](https://github.com/libretro/mame2010-libretro/pull/178)). 나머지 패치는 보내지 않았어요 |
| 레트로아크 | v1.22.2 | — | 열려 있음: 손님이 기다리는 중에 리셋을 받는 경우([libretro/RetroArch#20430](https://github.com/libretro/RetroArch/pull/20430)). 나머지 패치는 보내지 않았어요 |
| mGBA Dual · GG Dual · DOSBox Pure · PicoDrive · 마작 패드 | — | — | 보내지 않음: 우리 구성 전용이거나 원본이 그 코드를 새로 씀 |

## 자주 묻는 것

<details>
<summary><b>게임 · 바이오스 · 펌웨어가 들어 있나요?</b></summary>

아니요. 이 저장소와 릴리즈에는 패치 · 설명 · 스크립트 · 미리 빌드한 에뮬레이터 파일만 있어요.
</details>

<details>
<summary><b>두 기기 파일이 똑같아야 하나요?</b></summary>

같은 빌드와 같은 롬을 권해요. 판이 달라도 접속되는 조합이 있지만, 저장 형식이 다르면 접속 뒤 어긋날 수 있어요. mGBA Dual은 짝 게임 설정에서 서로 다른 롬도 지원해요. [호환 조건](cores/gba-mgba-dual/README.ko.md)을 확인하세요.
</details>

<details>
<summary><b>KNULLI 스크립트 없이 코어만 써도 되나요?</b></summary>

네. 코어는 레트로아크의 보통 넷플레이 메뉴로 돼요. 스크립트는 버튼 하나로 고르는 같이하기 창, 손님 세이브 돌려보내기, DS 직접 연결 같은 편의를 더해요.
</details>

<details>
<summary><b>손님이 붙었다가 5초쯤 뒤에 끊겨요. 왜 그런가요?</b></summary>

상태 저장이 큰 게임(주로 나중에 나온 오락실 기판)에서 생겨요. 레트로아크 1.22 방장은 소켓 보내기 버퍼에 들어가는 만큼(우리 기기에서 약 230KB)만 보내고, 나머지는 안 보낸 채 손님을 기다리다가 5초 뒤에 끊어요. 레트로아크 개발판은 기다리는 동안에도 계속 보내게 고쳐졌어요. 1.22 에서는 게임을 켜기 전에 두 기기에서 버퍼를 키우면 돼요(root 로, 다시 켜기 전까지 유지돼요).

```sh
echo "4096 4194304 8388608" > /proc/sys/net/ipv4/tcp_wmem
```

[`knulli-scripts/`](knulli-scripts/) 의 훅이 게임을 켤 때마다 이걸 해 줘요.
</details>

<details>
<summary><b>집에서 두 기기로 할 때 좋은 레트로아크 설정이 있나요?</b></summary>

- `netplay_nat_traversal = "false"`: 공유기의 포트를 열려고 기다리는 시간이 없어져요.
- `netplay_max_connections = "1"`: 둘이 하는 게임에 세 번째 기기가 들어오지 못해요.
- `netplay_check_frames = "0"`: 두 기기의 상태를 주기적으로 견주는 일을 꺼요. 상태가 큰 게임은 이것 때문에 몇 초마다 끊길 수 있어요. 끄면 두 기기가 어긋나도 레트로아크가 알아채거나 맞춰 주지 못하니, 그렇게 끊길 때만 끄세요.
</details>

<details>
<summary><b>이걸 넣은 기기를 팔아도 되나요?</b></summary>

MAME 2003-Plus · MAME 2010 · FBNeo · Genesis Plus GX · PicoDrive 가 든 채로는 안 돼요. 비상업 라이선스예요. GPL · MPL 코어는 소스(이 패치들)를 함께 내놓는 등 조건을 지키면 돼요.
</details>

## 함께하기

이슈 · 풀 리퀘스트 모두 반가워요. 특히 다른 기기 · 다른 시스템에서 시험한 결과요. 원본에 들어가야 할 고침이라면 그쪽에 넣는 걸 도와주시면 더 좋아요.

## 라이선스

- 코어마다 **원본 라이선스**를 따르고, 그 패치도 같은 조건이에요. 원문은 [`LICENSES/`](LICENSES/README.ko.md) 에 있어요.
- **MAME 2003-Plus, MAME 2010, FinalBurn Neo, Genesis Plus GX, PicoDrive 는 비상업**이에요. 팔거나, 파는 기기에 넣으면 안 돼요.
- 우리가 쓴 스크립트 · 실행기 패치 · 문서는 **GPL-3.0-or-later** 예요([`LICENSE`](LICENSE)).
- 마작 감싸개(`hb_mjpad.c`)는 감싸는 코어와 같은 조건이에요(FinalBurn Neo 라이선스 / MAME 라이선스).
- `knulli-scripts` 꾸러미의 갈무리 픽셀 글꼴은 SIL Open Font License 1.1 이에요.

게임 · 게임기 이름은 각 소유자의 상표예요. 이 프로젝트는 그 어느 곳과도 관계없어요.

## 고마운 분들

[KNULLI](https://knulli.org) · [RetroArch](https://github.com/libretro/RetroArch) · [melonDS](https://github.com/melonDS-emu/melonDS) · [melonDS DS](https://github.com/JesseTG/melonds-ds) · [DSperate](https://github.com/beebono/DSperate) · [SuperDrastic / BananaDS](https://github.com/Bananalinux/SuperDrastic) · [mGBA](https://github.com/mgba-emu/mgba) · [tangobattle/mgba](https://github.com/tangobattle/mgba) · [gpSP](https://github.com/libretro/gpsp) · [Gambatte](https://github.com/libretro/gambatte-libretro) · [Mednafen / Beetle](https://github.com/libretro/beetle-wswan-libretro) · [Genesis Plus GX](https://github.com/libretro/Genesis-Plus-GX) · [PicoDrive](https://github.com/libretro/picodrive) · [PCSX ReARMed](https://github.com/libretro/pcsx_rearmed) · [blueMSX](https://github.com/libretro/blueMSX-libretro) · [FCEUmm](https://github.com/libretro/libretro-fceumm) · [DOSBox Pure](https://codeberg.org/schelling/dosbox-pure) · [MAME 2003-Plus](https://github.com/libretro/mame2003-plus-libretro) · [MAME 2010](https://github.com/libretro/mame2010-libretro) · [FinalBurn Neo](https://github.com/finalburnneo/FBNeo) · [갈무리](https://github.com/quiple/galmuri)

이 프로젝트들을 만들고 지켜 온 모든 분께 고마워요.
