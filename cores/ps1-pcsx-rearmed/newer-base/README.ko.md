<p align="center"><a href="README.md"><img src="../../../docs/images/lang-en-off.svg" height="44" alt="English"></a><a href="README.ko.md"><img src="../../../docs/images/lang-ko-on.svg" height="44" alt="한국어 (선택됨)"></a></p>

# 요즘 소스에 맞춘 PCSX ReARMed 고침

> [본 폴더](../README.ko.md)의 넷플레이 고침을 2026년 10월의 원본 소스로 옮긴 것이에요. 레트로아크 넷플레이로 같이하는 두 기기가, 손님이 들어온 뒤에도 장면을 되감아 다시 돌린 뒤에도 함께 이어 가요. 시험에서 달랐던 상태는 600개 가운데 많아야 2개였어요.

[← PCSX ReARMed](../README.ko.md) &nbsp; [← 전체 코어](../../../README.ko.md)

| | |
|---|---|
| 들어 있는 것 | 소스 패치 세 장. 이 패치들로 지은 안드로이드 파일은 [안드로이드 묶음](../../../android/README.ko.md)에 있어요. 이 바탕의 리눅스 파일은 만들어 두지 않았어요 |
| 원본 | [libretro/pcsx_rearmed](https://github.com/libretro/pcsx_rearmed) 커밋 [`c881679`](https://github.com/libretro/pcsx_rearmed/commit/c8816799b50388e61cfe237fe2cdbb7d8175f20a)(2026-10-02), 전체 지문 `c8816799b50388e61cfe237fe2cdbb7d8175f20a` |
| 라이선스 | GPL-2.0-or-later (원본과 같아요) |
| 시험한 기기 | BananaOS 0.8.1 을 쓰는 Anbernic RG DS Plus(RK3568) 두 대. 안드로이드는 구글의 arm64 에뮬레이터(안드로이드 16)에서만 켜 봤고 실제 기기에서는 안 해 봤어요 |

KNULLI 를 쓰는 RG35XX 라면 [본 폴더](../README.ko.md)의 만들어 둔 파일을 쓰세요. 두 사람이 같은 파일을 써야 하고, 두 바탕을 섞으면 안 돼요.

## 무엇을 하나

첫 번째 패치는 본 폴더의 패치 1 ~ 3 이 하는 일을 그대로 해요.

- 넷플레이 중에는 옮긴 블록에 맨 앞으로만 들어가고, 장면을 건너뛰지 않고, 그림을 늘 넘겨줘요.
- 순정 코어의 상태에 빠져 있던 값을 담아요. 재생을 기다리는 CD · XA 소리(자리가 되는 만큼), 소리 채널의 표시 몇 가지, 메모리 카드의 "카드가 바뀌었음" 표시, 저장한 그대로의 그래픽 칩 레지스터, CD 버퍼의 크기예요. 멀쩡한 타이머는 건드리지 않아요.

이 새 소스에서만 필요한 것이 세 가지 있어요.

- **넷플레이 중에는 번역 스레드를 꺼요.** 새 재컴파일러는 다른 스레드에서 코드를 옮기고, 다 옮길 때까지는 그 코드를 해석해서 돌려요. 그래서 세는 시간이 스레드가 얼마나 빨랐는지에 따라 달라졌어요.
- **옮긴 블록의 목록을 넷플레이 상태에 담지 않아요.** 기기마다 다르거든요.
- **불러온 XA 정보를 다음 저장 때까지 지켜요.**

120장 동안 넷플레이 상태가 오지 않으면 코어는 평소 방식으로 돌아가요. 같은 판의 순정 코어로 저장한 상태도 그대로 열려요.

## 패치

| 순서 | 파일 | 하는 일 |
|---|---|---|
| 1 | [`0001-netplay-same-on-both-devices.patch`](patches/0001-netplay-same-on-both-devices.patch) | 위에 적은 것 모두 |
| 2 | [`0002-states-size-check-and-pending-reset.patch`](patches/0002-states-size-check-and-pending-reset.patch) | 상태를 담을 자리가 모자라도 끝까지 쓰던 것을 이제 거절해요. 상태를 불러오기 전에 부탁한 초기화가 불러온 뒤에 실행되지 않아요(원본 [`67be4b2`](https://github.com/libretro/pcsx_rearmed/commit/67be4b2311a89a186d454fb5630f8f7b383b44b4)) |
| 3 | [`0003-seek-wide-sprites-and-unpolled-pads.patch`](patches/0003-seek-wide-sprites-and-unpolled-pads.patch) | 원본의 고침 셋이에요. CD 위치 찾기가 멈추던 것([`48c793c`](https://github.com/libretro/pcsx_rearmed/commit/48c793c7be1a21932eccc1964307431508ce0c10)), 아주 넓은 스프라이트가 버퍼 밖에 쓰던 것([`6abb64e`](https://github.com/libretro/pcsx_rearmed/commit/6abb64ed1a76c22f941e34b09e1ddcc40fb6b739)), 상태를 불러오면 패드를 다시 꽂은 것처럼 보이던 것([`ce0c44d`](https://github.com/libretro/pcsx_rearmed/commit/ce0c44d6c89b00792ead8960046795dcb8d7a2b0)) |

이 원본 커밋들이 이미 든 소스에서는 0003 과 0002 의 마지막 부분을 빼세요.

## 시험한 것

RG DS Plus 의 결과는 0001 만 넣은 코어로 얻은 것이에요.

| 시험 | 결과 |
|---|---|
| RG DS Plus 두 대를 이어 철권 3 · 뿌요뿌요 박스의 상태를 견줌 | 다른 곳 없음 |
| 둘 이상이 하는 다른 게임 열 개를 한 기기에서, 다른 코어가 상태를 받아 이어 하게 함 | 게임마다 상태 600개 가운데 0 ~ 2개가 다름 |
| 에뮬레이터에서 안드로이드 arm64 판 | 돌아가요. 이 코어는 돌릴 때마다 조금씩 달라서 안드로이드 판과 리눅스 판을 장마다 견주지는 못했어요. 달라지는 정도는 두 판이 비슷했어요 |

안드로이드 기기와 리눅스 기기를 이어 보지는 않았어요.

## 소스에서 짓기

아래 명령을 파일(예: `build.sh`)로 저장해 `sh build.sh` 로 돌리세요. 한 줄이라도 실패하면 거기서 멈춰서, 패치가 안 얹혔는데 빌드로 넘어가는 일이 없어요.

```sh
set -e        # 한 줄이라도 실패하면 거기서 멈춰요

# 패치(이 저장소)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/ps1-pcsx-rearmed/newer-base"

# 기준 커밋의 원본
git clone https://github.com/libretro/pcsx_rearmed.git
cd pcsx_rearmed
git checkout c8816799b50388e61cfe237fe2cdbb7d8175f20a
git submodule update --init

# 패치를 차례대로 얹기
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1

make -f Makefile.libretro platform=unix GIT_VERSION="-c881679-hb"
```

- `plugins/dfsound/freeze.c` 는 줄바꿈이 윈도우 꼴이고 패치도 그 꼴 그대로예요. `git apply` 대신 `patch` 를 쓴다면 `patch -p1 --binary` 로 얹으세요.
- `GIT_VERSION` 은 코어가 알리는 판 글자예요. 다른 글자를 써도 돼요.

## 라이선스

PCSX ReARMed 는 GNU GPL 2판 또는 (원하면) 그 뒤의 판이고([`LICENSES/pcsx_rearmed_COPYING`](../../../LICENSES/pcsx_rearmed_COPYING)), 이 패치도 같아요.
