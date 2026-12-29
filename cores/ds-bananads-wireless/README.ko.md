<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-off.svg" height="44" alt="English"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-on.svg" height="44" alt="한국어 (선택됨)"></a></p>

# BananaDS: 따로 설정하지 않아도 되는 DS 무선 통신

> 바나나OS 의 DS 에뮬레이터 BananaDS(melonDS 바탕)에 거는 소스 패치예요. 같은 집 와이파이의 두 기기가 DS 무선 통신에서 저절로 서로를 찾고, 닌텐도 WFC 의 "친구와" 로도 만나고, 같이하는 동안에는 공유기를 거치지 않고 바로 이어져요.

[← 전체 코어](../../README.ko.md)

| | |
|---|---|
| 들어 있는 것 | 소스 패치만 있어요. 만들어진 파일은 없어요 |
| 원본 | [Bananalinux/SuperDrastic](https://github.com/Bananalinux/SuperDrastic) 커밋 [`b735f96`](https://github.com/Bananalinux/SuperDrastic/commit/b735f96b3acf8bfaba12004c7a7d53a3e95d5355)(2026-12-03, `bananads/` 폴더)과 [melonDS](https://github.com/melonDS-emu/melonDS) `906e9eb` |
| 라이선스 | GPL-3.0-or-later (BananaDS 와 melonDS) |
| 시험한 기기 | 바나나OS 0.8.1 을 쓰는 Anbernic RG DS Plus(RK3568) 두 대 |

이 패치들은 [`ds-melonds-lan`](../ds-melonds-lan/README.ko.md) 의 melonDS LAN 고침을 켜고 쓰는 쪽이에요. melonDS 로 다른 프로그램을 만든다면 그 폴더가 필요하고, 이 폴더는 설정을 어떻게 잇는지 보는 예가 돼요.

## 무엇을 하나

- **주소를 적지 않아도 돼요.** 원래 BananaDS 에도 melonDS 의 LAN 코드가 있지만, 상대 기기의 주소를 직접 적어야 하고 공유기가 그 주소를 바꾸기도 해요. `wifi.local=auto` 로 두면 게임이 3초쯤 다른 기기를 찾아보고 있으면 들어가고, 없으면 스스로 방을 열어요. 상대가 끄면 다시 찾아요.
- **같은 집에서 닌텐도 WFC "친구와" 가 돼요.** 닌텐도의 통신 라이브러리는 같은 공유기 뒤의 두 기기를 서로의 주소로 바로 이어요. 그런데 melonDS 에서는 모든 DS 의 주소가 같아서 저마다 자기 자신을 찾았고, "친구와" 는 끝없이 찾기만 했어요. 이제 DS 마다 주소가 다르고, 패킷이 두 기기 사이를 오가요.
- **같이하는 동안 두 기기를 바로 이어요.** 시스템의 와이파이 프로그램(`wpa_supplicant`)에 TDLS 연결을 부탁해서 패킷이 공유기를 거치지 않아요. RG DS Plus 두 대에서 오가는 시간이 14~20ms 에서 4ms 쯤으로 줄었어요. 게임이 끝나거나 연결이 나빠지면 스스로 풀어요.
- **무선이 덜 끊겨요.** 더 오래 기다리고, 잃은 프레임을 다시 보내고, 두 게임이 이어진 동안 CPU 를 최고 속도로 둬요. 자세한 것은 [`ds-melonds-lan`](../ds-melonds-lan/README.ko.md) 에 있어요.

무선도 WFC 도 쓰지 않는 게임은 전과 똑같이 돌아요. 하나하나 끌 수 있고, 설정 설명은 패치를 건 뒤의 `bananads/docs/SETTINGS.md`(영어)에 있어요.

## 시험한 것

| 시험 | 결과 |
|---|---|
| RG DS Plus 두 대, 마리오 카트 DS. 방을 연 뒤에 두 번째 게임을 켬(2026-12-25) | 방을 찾았고, 0.25초 만에 바로 이어졌고, 경주하는 동안 두 기기 모두 초당 60장쯤이고 놓친 답이 0 |
| 맥에서 두 개를 띄우고 가짜 `wpa_supplicant` 로 여섯 판 | 바라던 때에 잇고 풀었어요. 설정을 끄면 부탁을 한 번도 하지 않아요 |
| WFC "친구와" | 컴퓨터에서 두 개를 띄워 시험했어요. 이 판으로 실제 기기 두 대에서는 아직 안 해 봤어요 |
| 원본 커밋에 이 패치들만 걸기(2026-12-29) | 모두 걸리고, 맥에서 지어지고, BananaDS 의 시험 프로그램도 통과해요 |

기기에는 같이하기와 상관없는 저희 패치도 함께 들어 있었어요.

## 거는 법

명령을 파일로 저장해 `sh` 로 돌리세요. 패치가 하나라도 안 걸리면 거기서 멈춰요.

```sh
set -e        # 한 줄이라도 실패하면 거기서 멈춰요

git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
R="$PWD/handheld-link-cores/cores"
git clone https://github.com/Bananalinux/SuperDrastic.git
git -C SuperDrastic checkout b735f96b3acf8bfaba12004c7a7d53a3e95d5355
git clone https://github.com/melonDS-emu/melonDS.git
git -C melonDS checkout 906e9ebb27da8c6a715cd7abab4abfe8a8d29427

add() {       # add <source folder> <patch folder>
  while read -r p; do
    case "$p" in ''|'#'*) continue ;; esac
    git -C "$1" apply --whitespace=nowarn "$2/$p" || exit 1
  done < "$2/series" || exit 1
}
add SuperDrastic "$R/ds-bananads-wireless/patches/bananads"
for p in SuperDrastic/bananads/patches/melonds/*.patch; do      # BananaDS 가 가진 melonDS 패치
  git -C melonDS apply --whitespace=nowarn "$PWD/$p" || exit 1
done
add melonDS "$R/ds-melonds-lan/patches"
add melonDS "$R/ds-bananads-wireless/patches/melonds"
```

그다음 BananaDS 의 [README](https://github.com/Bananalinux/SuperDrastic/blob/b735f96b3acf8bfaba12004c7a7d53a3e95d5355/bananads/README.md) 대로 지으면 돼요. `-DBANANADS_LAN=ON` 과 `-DBANANADS_MELONDS_DIR=<melonDS 폴더>` 를 주고, 패치는 이미 걸었으니 `-DBANANADS_MELONDS_PATCHES=OFF` 도 주세요. LAN 에는 ENet 이 필요해요(저희는 1.3.18 을 써요).

## 패치

SuperDrastic 에 거는 것이에요. 차례는 [`patches/bananads/series`](patches/bananads/series) 와 같아요.

| 순서 | 패치 | 하는 일 |
|---|---|---|
| 1 | [`0001`](patches/bananads/0001-keep-the-wfc-settings-between-sessions-pr19.patch) | 닌텐도 WFC 설정(친구 코드)을 게임을 꺼도 지켜요. pixeladodev 님의 [풀 리퀘스트 #19](https://github.com/Bananalinux/SuperDrastic/pull/19) 를 그대로 옮긴 것이고, 뒤의 패치가 이 위에 얹혀서 함께 넣었어요 |
| 2 | [`0002`](patches/bananads/0002-find-each-other-on-one-network.patch) | `wifi.local=auto`: 같은 와이파이의 두 기기가 주소를 적지 않아도 서로 찾아요 |
| 3 | [`0003`](patches/bananads/0003-settings-for-the-wireless-waits.patch) | DS 무선이 얼마나 기다릴지 정하는 설정과, 연결 상태를 적는 기록 한 줄 |
| 4 | [`0004`](patches/bananads/0004-settings-for-the-horizon.patch) | [`ds-melonds-lan`](../ds-melonds-lan/README.ko.md) 의 "여기까지는 보낼 것이 없음" 알림 설정 |
| 5 | [`0005`](patches/bananads/0005-top-cpu-clock-while-linked.patch) | 두 기기가 이어져 있는 동안만 CPU 를 최고 속도로 둬요 |
| 6 | [`0006`](patches/bananads/0006-queue-fix-and-longer-waits.patch) | 쌓인 패킷 고침을 켜고, 400ms 까지 기다리고 500ms 보다 오래된 것은 버려요 |
| 7 | [`0007`](patches/bananads/0007-send-a-lost-frame-again.patch) | 잃은 무선 프레임을 다시 보내요 |
| 8 | [`0008`](patches/bananads/0008-horizon-and-resending-on-by-default.patch) | 위의 둘을 기본으로 켜요 |
| 9 | [`0009`](patches/bananads/0009-cpugov-rebases-only-after-a-link.patch) | 0005 의 작은 고침 |
| 10 | [`0010`](patches/bananads/0010-mark-wireless-packets-as-voice.patch) | 패킷에 음성 표시를 붙여 와이파이가 먼저 보내게 해요 |
| 11 | [`0011`](patches/bananads/0011-two-handhelds-behind-one-router-over-wfc.patch) | `wifi.home_wfc`: 같은 공유기 뒤의 두 기기가 닌텐도 WFC 의 "친구와" 로 만나요 |
| 12 | [`0012`](patches/bananads/0012-mark-wfc-bridge-packets-as-voice.patch) | 그 패킷에도 음성 표시를 붙여요 |
| 13 | [`0013`](patches/bananads/0013-auto-and-home-wfc-on-by-default.patch) | `auto` 와 `home_wfc` 를 기본으로 켜요 |
| 14 | [`0014`](patches/bananads/0014-direct-wifi-link-while-playing.patch) | `wifi.local_tdls`: 같이하는 동안 두 기기를 공유기 없이 바로 이어요(TDLS) |
| 15 | [`0015`](patches/bananads/0015-log-the-regular-frames-kept.patch) | 기록 줄에 숫자 하나를 더해요 |

melonDS 에 거는 것은 [`0001-net-slirp-choose-the-ds-address.patch`](patches/melonds/0001-net-slirp-choose-the-ds-address.patch) 하나예요. DS 의 주소를 프로그램이 고를 수 있게 하고, `wifi.home_wfc` 에 필요해요.

## 원본에 보냈나

보내지 않았어요. 1번 패치인 풀 리퀘스트 #19 는 2026-12-29 에 아직 열려 있었어요.

## 라이선스

BananaDS 와 melonDS 는 GNU GPL 3판 또는 (원하면) 그 뒤의 판이고, 이 패치들도 같아요. 3판의 글은 [`LICENSES/melonds-ds_LICENSE`](../../LICENSES/melonds-ds_LICENSE) 에 있어요. SuperDrastic 의 나머지는 MIT 라이선스인데, 이 패치들은 그쪽을 건드리지 않아요.
