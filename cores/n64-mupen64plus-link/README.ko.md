<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# Mupen64Plus N64 Link — 닌텐도 64 컨트롤러 팩 / 트랜스퍼 팩 플레이

> 두 대의 닌텐도 64 콘솔을 한 코어 안에 에뮬레이트된 컨트롤러 팩 / 트랜스퍼 팩 링크로 잇는 libretro 코어 계획입니다. RetroArch 넷플레이로 두 핸드헬드에서 N64 링크 게임을 즐길 수 있게 합니다. 아직 빌드되지 않음 — 아래 상태 참조.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/n64-mupen64plus-link-linux-aarch64.zip) &nbsp; [← 모든 코어](../../README.md)

| | |
|---|---|
| **코어 파일** | `mupen64plus_link_libretro.so` — 아직 빌드되지 않음; 이 패키지에 대한 미리 빌드된 파일이 없음 |
| **버전** | 아직 없음 — 베이스 커밋과 패치를 기다림 |
| **md5** | 아직 없음 |
| **상류** | [libretro/mupen64plus-libretro](https://github.com/libretro/mupen64plus-libretro) — 베이스 커밋을 선택해야 함 |
| **라이선스** | GPL-2.0-or-later (상류); 패치는 같은 조건을 따름 |
| **테스트된 기기** | 아직 없음 |

## 상태: 계획 중, 구현되지 않음

이 패키지는 [문제 #1](https://github.com/Squirbie/handheld-link-cores/issues/1)(라이브러리 표준화)에서 요청한 닌텐도 64 코어의 자리표시자입니다. 패치 세트도, 미리 빌드된 코어도, 베이스 커밋도 아직 없습니다.

배송하려면 다음이 필요합니다:

1. libretro/mupen64plus-libretro 의 베이스 커밋을 선택해 `patches/series` 에 기록하세요.
2. 롤백 넷플레이가 어긋나지 않게 전체 N64 상태(RSP, RDP, VI, AI, PI, SI, RTC, 컨트롤러 팩)를 직렬화하는 패치를 추가하세요.
3. 링크 경로를 추가하세요: 컨트롤러 팩 / 트랜스퍼 팩 트래픽을 두 기기 간에 연결합니다.
4. 게스트가 자기 자신만의 컨트롤러 팩을 쓰게 하는 플레이어별 컨트롤러 팩 저장을 추가하세요.
5. aarch64 Linux 로 빌드해 md5 를 기록하세요.

그 때까지는 이 행은 매니페스트와 README 표에만 존재합니다.

## 할 일

컨트롤러 팩이나 트랜스퍼 팩(게임보이 ↔ 닌텐도 64)을 쓴 N64 게임은 두 기기가 같은 콘솔 상태를 봐야 합니다. 이 코어는 두 N64를 한 코어 안에 넣고 에뮬레이트된 링크로 연결해서, 호스트 화면에는 콘솔 1P 가, 손님 화면에는 콘솔 2P 가 표시되게 합니다.

- **어긋나지 않음.** 결정적 상태 저장과 롤백 넷플레이로 두 기기가 똑같이 유지됩니다.
- **모두 자기 세이브를 가짐.** 플레이어별 컨트롤러 팩 모드로 게스트가 자기 팩으로 플레이할 수 있습니다.
- **링크 게임.** 팩이 있을 때만 세션을 여는 게임도 Wi-Fi 로 작동합니다.

## 코어 옵션

아직 정의된 옵션이 없습니다.

## KNULLI 에 설치

아직 사용할 수 없음 — 미리 빌드된 파일이 없습니다.

## 소스에서 빌드

```sh
# 자리표시자 — 실제 베이스 커밋과 패치 시리즈가 있으면 교체하세요
git clone https://github.com/libretro/mupen64plus-libretro && cd mupen64plus-libretro
# git checkout <BASE_COMMIT>
# PATCHES=/path/to/handheld-link-cores/cores/n64-mupen64plus-link/patches
# for p in "$PATCHES"/*.patch; do patch -p1 < "$p" || break; done
# make -f Makefile.libretro platform=unix
```

## 패치

아직 없음. `patches/` 는 베이스 커밋과 패치 세트가 선택될 때까지 비어 있습니다.

## 상류 상태

아직 계획되지 않음. Mupen64Plus 의 넷플레이/컨트롤러 팩 상태는 링크 기능이 현실적인 PR 후보가 되려면 상류 작업이 필요합니다. 설정 전용 부분(두 대의 콘솔이 한 코어 안에, 플레이어별 컨트롤러 팩)은 이 저장소에 속하며, 상류에는 속하지 않습니다.

## 라이선스

- 상류 Mupen64Plus 는 GPL-2.0-or-later 를 사용하며, 수정된 버전은 전체 소스를 배포해야 합니다.
- 여기에 작성된 모든 패치는 같은 조건을 따릅니다.
