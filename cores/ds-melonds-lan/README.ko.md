<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-off.svg" height="44" alt="English"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-on.svg" height="44" alt="한국어 (선택됨)"></a></p>

# melonDS LAN — 진짜 와이파이에서도 안 끊기는 DS 무선

> melonDS 에 원래 들어 있는 LAN 같이하기(`src/net/LAN.cpp`)를 고친 소스 패치예요. 집 와이파이에 있는 두 기기를 생각하고 만들었어요. 신호가 늦거나 사라져도 DS 무선이 끊기지 않고, 방을 연 뒤에 게임을 켠 사람도 들어갈 수 있어요.

[← 전체 코어](../../README.ko.md)

| | |
|---|---|
| 들어 있는 것 | 소스 패치만 있어요. 지어 둔 파일은 없어요 |
| 원본 | [melonDS-emu/melonDS](https://github.com/melonDS-emu/melonDS) 커밋 `906e9ebb27da8c6a715cd7abab4abfe8a8d29427` |
| 라이선스 | GPL-3.0-or-later (원본과 같아요) |
| 시험한 기기 | Anbernic RG DS Plus (RK3568) 두 대 · BananaOS 0.8.1 의 BananaDS(이 커밋으로 만든 프로그램) |

melonDS 의 LAN 코드를 쓰는 프로그램, 곧 melonDS 와 그것으로 만든 프로그램에 쓰는 패치예요. [melonDS DS 레트로아크 코어](../ds-melonds-ds/README.ko.md)는 저장소가 따로 있는 다른 프로젝트예요. 레트로아크 넷플레이로 두 기기를 잇고 이 코드를 쓰지 않아요.

## 무엇을 하나

- **신호가 늦거나 사라져도 연결이 안 끊겨요 (0002 · 0005 · 0006).** 원본은 상대를 25ms 만 기다리고, 16ms 보다 오래된 신호는 버려요. 이제 두 값을 정할 수 있어요. 쌓인 신호를 한 번에 하나가 아니라 모두 꺼내고, 잃어버린 신호는 ENet 이 다시 보내게 할 수 있어요.
- **방을 연 뒤에 켜도 들어갈 수 있어요 (0011 · 0012).** 첫 사람이 방을 연 다음에 둘째 사람이 게임을 켜면 방이 안 보이거나 들어가지지 않았어요. 이제 방장이 늦게 온 사람에게 자기 무선이 켜져 있다고 알려 줘요.
- **서로 기다리는 시간이 줄어요 (0003).** 방장이 "이때까지는 보낼 것이 없다"고 미리 알려 주어서 상대가 그만큼 먼저 나아가요. 왕복 5ms 인 망에서 프로그램 둘로 마리오 카트 DS 경주를 시험하니 초당 48.0장에서 51.3장으로 올랐어요. 양쪽 모두 이 패치와 설정이 있어야 해요.
- **보통 신호를 버리지 않아요 (0010).** 방장이 답을 기다리는 동안 온 다른 신호를 버려서, 들어오던 DS 가 처음부터 다시 해야 했어요.
- **망에서 온 길이와 번호를 확인해요 (0009).** 원본은 온 그대로 썼기 때문에, 잘못된 신호가 오면 메모리 밖을 읽거나 쓸 수 있었어요.
- **작은 것들.** 두 기기가 같은 때에 방을 열어도 서로 보이고, 나가면 바로 알려져요(0001). 신호에 '음성' 표시를 붙여 와이파이가 먼저 보내게 할 수 있어요(0008). `Linked()` 로 두 기기가 정말 이어졌는지 알 수 있어요(0004 · 0007).

## 켜는 법

0001 · 0009 · 0011 · 0012 는 넣기만 하면 돼요. 나머지는 프로그램이 방을 열거나 들어가기 전에 아래 함수를 불러야 켜지고, 안 부르면 원본과 똑같이 움직여요. BananaDS 가 쓰는 값이에요.

```cpp
lan.SetMPTiming(400, 0, 500);  // 400ms 까지 기다림 · 500ms 넘은 신호는 버림
lan.SetKeepAll(true);          // ENet 이 무선 신호를 스스로 버리지 않게
lan.SetQueueFix(true);         // 0005 · 0010
lan.SetResend(true);           // 0006
lan.SetHorizon(true, 512);     // 0003
lan.SetLocalTOS(0xB8);         // 0008 · 0 이면 표시 안 함
```

`TakeMPStats()` 는 마지막으로 부른 뒤에 놓친 답 · 시간 넘김 · 늦은 신호가 몇 번이었는지 알려 줘요. 값을 견줄 때 쓰면 돼요.

## 얹는 법

아래 명령을 파일(예: `apply.sh`)로 저장해 `sh apply.sh` 로 돌리세요. 안 얹히는 패치가 있으면 거기서 멈춰요.

```sh
set -e        # 한 줄이라도 실패하면 거기서 멈춰요

# 패치(이 저장소)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/ds-melonds-lan"

# 기준 커밋의 원본
git clone https://github.com/melonDS-emu/melonDS.git
cd melonDS
git checkout 906e9ebb27da8c6a715cd7abab4abfe8a8d29427

# 패치를 차례대로 얹기
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1
```

그다음 melonDS 의 [BUILD.md](https://github.com/melonDS-emu/melonDS/blob/906e9ebb27da8c6a715cd7abab4abfe8a8d29427/BUILD.md) 대로 지으면 돼요.

## 시험한 것

| 시험 | 결과 |
|---|---|
| RG DS Plus 두 대 · 집 와이파이 · 마리오 카트 DS 경주 (2026-12-25) | 두 기기 모두 약 60장 · 놓친 답 0 · 시간 넘김 0 |
| 같은 두 기기에서 방을 연 뒤에 둘째 게임을 켜기 | 방이 보이고 들어가져요 |
| 가상 머신 두 대 · 손실 1% · 왕복 약 2ms · 경주 한 번 | 놓친 답 0 · 시간 넘김 0 · 늦은 신호 0 |
| 잘못된 신호를 보내는 시험 14가지 (메모리 검사 켬) | 모두 통과했어요. 원본은 9가지에서 실패해요 |

기기 시험은 BananaDS 의 다른 패치까지 든 판으로 했어요. 순정 커밋에서는 열두 장이 차례로 얹히고 고친 파일이 지어지는 것까지 확인했고, 그것으로 만든 PC 판 melonDS 로 게임을 해 보지는 않았어요.

## 도움받은 것

0003 과 0005 는 우리가 [DSperate](../ds-dsperate/README.ko.md) 용으로 먼저 만든 고침을 옮긴 것이에요. 0009 와 0010 은 DSperate v4.6.0 의 고침(`b7b9c6b` · `692d0d8`)을 따랐어요. DSperate 도 GPL-3.0 이에요.

## 라이선스

melonDS 는 GNU GPL 3판 또는 (원하면) 그 뒤의 판이고, 이 패치도 같아요. 3판의 원문은 [`LICENSES/melonds-ds_LICENSE`](../../LICENSES/melonds-ds_LICENSE) 에 있어요.
