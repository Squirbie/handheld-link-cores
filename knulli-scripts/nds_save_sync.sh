#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# nds_save_sync.sh - EmulationStation game-start / game-end hook for KNULLI that calls the helpers below. Keep it as the only file in /userdata/system/scripts/.
#   2026-11-23: helpers left from the previous game are stopped by the PID saved when they were started (a full
#   pkill -f scan only once per helper after boot), and the card flush on game end is now the very last step.
#   2026-11-24: PSP ad-hoc games (standalone PPSSPP with EnableWlan=True: the per-game psp["<ROM file name>"] line if the game
#   has one, otherwise the system-wide psp.ppsspp line; knulli.conf, or batocera.conf on older builds; only if neither line
#   exists, EnableWlan in the [Network] section of PPSSPP's own ppsspp.ini) are reported to the hb_pspadhoc service with one
#   line in /tmp/hb_pspadhoc.game (block 24).
#   2026-11-24 b: the ppsspp.ini fallback is skipped on builds whose launcher cannot read that file (Python 3.12 or newer with a
#   configgen ppssppConfig.py that still calls readfp, so the file is rewritten from scratch on every launch and only holds the
#   previous game's value). Before, a single-player PSP game started right after an ad-hoc game was reported as ad-hoc.
#   2026-12-29: saves are put back through hb_cp (written next to the target, compared, then swapped in), so a full card or a
#   power cut no longer leaves half a file. FBNeo: when RetroArch keeps the guest's files in <system>/.netplay/, your own
#   .nv/.fs are left alone. Before, they went back to how they were when the game started, records set in between included.
# ES 게임 시작/종료 훅 (scripts/ 폴더에는 실행 파일이 하나만 있어야 함: exFAT이라 모든 파일이 실행돼서)
# (11/23) 지난 판 도우미 끄기: 예전엔 끌 때마다 pkill -f 로 프로세스 전체(250개 안팎)를 훑음(한 번 0.06~0.07초 · 켤 때 3번 · 끌 때 2번).
#   이제 띄울 때 적어 둔 번호(/tmp/hb_hook_pids — 램 · 부팅마다 새로)로 바로 끔. 그 번호의 명령 줄에 같은 글이 있을 때만(번호 재사용 막기).
#   지키는 것: 지난 판 도우미가 다음 게임에 붙지 않게 — 도우미마다 부팅 뒤 처음 한 번(<이름>.on 표시 없음)은 예전처럼 pkill -f 로 다 훑어서
#   이 판 전 훅 · 다른 곳이 띄운 것도 끔. 번호를 적는 곳: 이 훅 · dsperate/hb_dsperate_run.sh(watch-dsperate).
mkdir -p /userdata/system/logs 2>/dev/null
HB_CONF=/userdata/system/knulli.conf
[ -e "$HB_CONF" ] || HB_CONF=/userdata/system/batocera.conf
HB_PIDS=/tmp/hb_hook_pids
[ -d $HB_PIDS ] || mkdir -p $HB_PIDS 2>/dev/null
hb_kill() {   # $1 = 번호 파일 이름 · $2 = 명령 줄에 든 글(예전 pkill -f 의 글)
  if [ -f "$HB_PIDS/$1" ]; then
    read -r hb_p < "$HB_PIDS/$1"; rm -f "$HB_PIDS/$1"
    case "$hb_p" in ''|*[!0-9]*) ;; *) case "$(tr '\0' ' ' 2>/dev/null < /proc/$hb_p/cmdline)" in *"$2"*) kill "$hb_p" 2>/dev/null ;; esac ;; esac
  fi
  if [ ! -e "$HB_PIDS/$1.on" ]; then
    pkill -f "$2" 2>/dev/null; : > "$HB_PIDS/$1.on" 2>/dev/null
  fi
}
# (12/29) 세이브 안전 복사 $1 → $2(4 · 16 · 23번): 옆에 새 파일로 다 쓰고 · 카드에 확정하고 · 원본과 견준 뒤에만 바꿔치기.
#   쓰다 끊기거나 카드가 꽉 차면 $2 는 그대로 두고 실패로 끝남(예전 cp 는 반쯤 쓴 파일이 남아 다음에 켤 때도 그대로 쓰였음).
hb_cp() {
  [ ! -d "$2" ] && [ ! -L "$2.hbtmp" ] && [ ! -d "$2.hbtmp" ] || return 1
  # Some BusyBox builds only support sync without an argument.
  { cp -p "$1" "$2.hbtmp" 2>/dev/null || cp "$1" "$2.hbtmp" 2>/dev/null; } &&
  { sync "$2.hbtmp" 2>/dev/null || python3 -c 'import os,sys
with open(sys.argv[1], "rb") as f: os.fsync(f.fileno())' "$2.hbtmp"; } &&
  cmp -s "$1" "$2.hbtmp" && mv -f "$2.hbtmp" "$2" 2>/dev/null && return 0
  rm -f "$2.hbtmp" 2>/dev/null; return 1
}
# 20) 각자 세이브(10/21 4판): 시작 때 지난 거래(강제 종료 · 배터리로 끝난 판의 중간 저장 포함)를 먼저 마무리하고 램만 정리,
#     끝날 때 이번 판 2P 결과를 확인해 자기 1P 세이브에 씀(표 · 롬 CRC · 2P 확인 · CRC32 · SHA-256 · 원본 그대로일 때만).
#     실패해도 카드 거래 폴더(saves/<기종>/.hb_ownsave)는 남겨 다음에 다시. 기록 /tmp/hb_ownsave_finish.log(램, 256KiB 상한).
#     다른 코어로 같은 롬을 켜도 그 롬의 거래 폴더가 있으면 시작 때 먼저 마무리(폴더가 없으면 아무것도 안 함).
#     (10/22 6판) 네오지오 포켓 두 대(21번) · 게임기어 두 대(22번)도 — 네오지오 세이브는 <롬>.flash, 게임기어는 <롬>.srm.
case "$4" in
  mgba_dual|mednafen_wswan_dual|mednafen_ngp_dual|genesisplusgx_gg_dual)
    if [ "$1" = gameStart ]; then
      python3 /userdata/system/claude/hb_ownsave.py start "$2" "$5" >/dev/null 2>&1
    elif [ "$1" = gameStop ]; then
      python3 /userdata/system/claude/hb_ownsave.py finish "$2" "$5" >/dev/null 2>&1
    fi
    ;;
  *)
    if [ "$1" = gameStart ]; then
      case "$2" in gba|wswan|wswanc|gamegear)
        n="${5##*/}"; n="${n%.*}"
        [ -d "/userdata/saves/$2/.hb_ownsave/$n.srm" ] && python3 /userdata/system/claude/hb_ownsave.py start "$2" "$5" >/dev/null 2>&1
        ;;
      ngp|ngpc)
        n="${5##*/}"; n="${n%.*}"
        [ -d "/userdata/saves/$2/.hb_ownsave/$n.flash" ] && python3 /userdata/system/claude/hb_ownsave.py start "$2" "$5" >/dev/null 2>&1
        ;;
      esac
    fi
    ;;
esac
# 1) Westonpack(아이작, 아이코노클라스트)이 만들고 안 지우는 가짜 /dev/dri/card0 정리.
#    남아 있으면 다른 gl4es 포트(스타듀밸리 등)가 GBM 방식으로 잘못 켜져서 바로 튕긴다. 진짜 DRM 장치(/sys/class/drm/card0)가 있으면 건드리지 않음.
if [ -c /dev/dri/card0 ] && [ ! -e /sys/class/drm/card0 ]; then rm -f /dev/dri/card0; rmdir /dev/dri 2>/dev/null; fi
# 3) 스타듀: 포트마스터에서 포트를 업데이트하면 실행 스크립트가 순정으로 덮어써진다. 순정 스크립트는 매번 패처를 돌리는데
#    패처(Cecil)가 R2R dll 에서 멈춰 게임이 안 켜지므로, 그때만 IL 원본을 돌려놓는다(속도는 순정, 게임은 켜짐).
#    낱개 R2R(hanbang/r2r)과 묶음 R2R(hanbang/r2r_bundle, 10/11) 둘 다 확인한다.
case "$5" in
  */StardewValleyMainline.sh)
    G="${5%/*}/stardewvalleymainline"
    if [ "$1" = "gameStart" ] && ! grep -q 'prep.stamp' "$5" 2>/dev/null; then
      for f in "Stardew Valley.dll" "MonoGame.Framework.dll" "xTile.dll" "StardewValley.GameData.dll" "BmFont.dll" \
        "System.Data.HashFunction.Core.dll" "System.Data.HashFunction.Interfaces.dll" "System.Data.HashFunction.xxHash.dll" \
        "Lidgren.Network.dll"; do
        [ -f "$G/hanbang/il/$f" ] && [ -f "$G/gamedata/$f" ] || continue
        cur="$(md5sum < "$G/gamedata/$f")"
        for d in r2r r2r_bundle; do
          [ -f "$G/hanbang/$d/$f" ] && [ "$cur" = "$(md5sum < "$G/hanbang/$d/$f")" ] &&
            cp -f "$G/hanbang/il/$f" "$G/gamedata/$f.hbtmp" && mv -f "$G/gamedata/$f.hbtmp" "$G/gamedata/$f" && break
        done
      done
    fi
    ;;
esac
# 4) 넷플레이 세이브: RetroArch는 넷플레이 중 10초 자동 저장을 꺼서 리셋하면 그 판 저장이 다 날아간다(10/4 2번 기기 리프그린).
#    RetroArch 게임마다 /userdata/system/claude/netplay_sram_flush.py를 띄워 두고, 넷플레이가 보이면 10초마다 SAVE_FILES로 카드에 씀.
#    포켓몬 통신(gpSP)·멜론DS는 호스트·손님 둘 다, 다른 게임은 호스트만(손님은 내 세이브를 .netplay_backup에 한 번 복사만).
#    - 게임을 켤 때마다 지난 게임 것이 남아 있으면 먼저 끔(다른 게임에 잘못 붙지 않게).
#    - RetroArch 명령 포트(UDP 55355)는 기기 안(lo)에서만 받게 막음(같은 와이파이의 다른 기기가 못 보내게).
#    - 넷플레이 저장 도중 리셋으로 .srm이 0바이트가 됐으면 마지막 정상본(.netplay_backup/…/.srm.bak)으로 되돌림.
if [ "$1" = "gameStart" ]; then
  hb_kill npflush netplay_sram_flush.py   # (11/23) 지킴: 지난 게임 넷플 세이브 감시가 이번 게임에 안 붙게(pkill -f → 번호)
  if [ "$3" = "libretro" ]; then
    # (11/23) 지킴: 명령 포트 55355 막기 — 부팅 뒤 첫 레트로아크 게임에서 한 번 확인 · 넣고 표시(램), 그 뒤는 표시만 봄(규칙을 지우는 곳은 없음 · hb_direct 는 자기 HBD 사슬만)
    [ -e $HB_PIDS/fw55355.ok ] || { { iptables -C INPUT -p udp --dport 55355 ! -i lo -j DROP 2>/dev/null || iptables -I INPUT -p udp --dport 55355 ! -i lo -j DROP 2>/dev/null; } && : > $HB_PIDS/fw55355.ok; }
    n="${5##*/}"; n="${n%.*}"; s="/userdata/saves/$2/$n.srm"; b="/userdata/saves/.netplay_backup/$2/$n.srm.bak"
    if [ -f "$b" ] && [ -f "$s" ] && [ ! -s "$s" ]; then
      hb_cp "$b" "$s" && echo "$(date '+%F %T') restored $s from $b" >> /userdata/system/logs/netplay_sram_flush.log
    fi
  fi
fi
# 6) 게임을 켤 때마다 같은 와이파이의 다른 기기 이름을 /etc/hosts에 적음 → 스타듀밸리 등에서 IP 대신 이름으로 접속(lan_names.sh 가 있을 때만).
if [ "$1" = "gameStart" ] && [ -f /userdata/system/claude/lan_names.sh ]; then
  nohup sh /userdata/system/claude/lan_names.sh >/dev/null 2>&1 < /dev/null &
fi
# 5) 게임이 끝날 때 카드 기록 확정(fsync) — (11/23) 훅 맨 끝으로 옮김(아래 23번 FBNeo 손님 되돌리기 · 2번 DS 세이브 맞추기까지 담기게).
# 7) 게임 안 팝업(볼륨·밝기·배터리 경고·배터리 확인 버튼): hb_osd.py 가 /tmp/hb_osd.txt 에 글자를 쓰면 MangoHud(hud_custom)가 왼쪽 위에 보여 주고,
#    MangoHud 가 안 붙은 레트로아크 게임이면 UDP SHOW_MSG 로 보여 줌. 게임마다 하나만 띄우고 게임이 끝나면 끔. 카드에는 아무것도 안 씀(/tmp는 램).
#    못 켜져도 게임에는 영향 없음. 끄고 싶으면 /userdata/system/claude/hb_osd.off 파일을 하나 만들면 됨(훅은 그대로).
if [ "$1" = "gameStart" ]; then
  hb_kill osd hb_osd.py   # (11/23) 지킴: 팝업 도우미는 게임마다 하나만(pkill -f → 번호)
  : > /tmp/hb_osd.txt 2>/dev/null
  if [ -f /userdata/system/claude/hb_osd.py ] && [ ! -e /userdata/system/claude/hb_osd.off ]; then
    nohup python3 /userdata/system/claude/hb_osd.py --system "$2" --emulator "$3" --core "$4" --rom "$5" >> /tmp/hb_osd.log 2>&1 < /dev/null &
    echo $! > $HB_PIDS/osd
  fi
elif [ "$1" = "gameStop" ]; then
  hb_kill osd hb_osd.py   # (11/23) 지킴: 게임이 끝나면 팝업 도우미도 끝(pkill -f → 번호)
  : > /tmp/hb_osd.txt 2>/dev/null
fi
# 8) DS 안전장치: 기기를 오래 켜 두면 DraStic 이 화면용 연속 메모리를 못 받아 GPU 메모리를 계속 새로 잡다가 25~30초 만에
#    기기가 굳고 꺼진다(10/5 확인, 재부팅하면 정상). drastic_guard.py 가 그 상태를 몇 초 만에 알아채 DraStic 만 끄고
#    '재부팅해 주세요' 창을 띄운다. 정상일 때는 보기만 함. 끄기: /userdata/system/claude/drastic_guard.off
if [ "$1" = "gameStart" ] && [ "$2" = "nds" ] && [ "$3" = "advanced_drastic" ] && [ -f /userdata/system/claude/drastic_guard.py ]; then
  hb_kill guard drastic_guard.py   # (11/23) 지킴: DS 안전장치는 하나만(pkill -f → 번호)
  nohup python3 /userdata/system/claude/drastic_guard.py >/dev/null 2>&1 < /dev/null &
  echo $! > $HB_PIDS/guard
fi
# 9) 마인크래프트: 켜기 직전에 같은 와이파이의 열린 방(다른 친구 기기 포함)을 2.5초 훑어서 서버 목록에 'LAN-이름 실제IP' 줄로 적음.
#    이 마인크래프트(mcpelauncher 1.16)는 방송으로 방을 못 찾고 서버 목록에 적힌 주소에만 물어봐서, 적힌 방만 친구 탭 'LAN 게임'에 뜸
#    (10/5 확인. 127.0.0.1·자기 IP로 대신 응답하는 중계 방식은 게임이 목록에 안 올려서 버림). 짝 기기 줄은
#    이름으로 빼고, 지난번 LAN- 줄은 이번 결과로 바꿈. 방장이 먼저 월드를 열어 둬야 손님 쪽에 뜸.
case "$5" in
  */"Minecraft Bedrock.sh")
    if [ "$1" = "gameStart" ] && [ -f /userdata/system/claude/mc_lan_relay.py ]; then
      for S in /userdata/ports/.minecraftbedrock-data/profiles/*/mcpelauncher/games/com.mojang/minecraftpe/external_servers.txt; do
        [ -f "$S" ] && timeout 8 python3 /userdata/system/claude/mc_lan_relay.py scan --wait 2.5 --servers-file "$S" --write-servers "$S" > /tmp/mc_lan_scan.log 2>&1
      done
    fi
    ;;
esac
# 10) 포켓몬 리본: 켤 때만 CPU 최고 속도를 1.512 → 1.704GHz(이 칩의 가장 높은 단계, KNULLI 기본은 위 2단계를 막아 둠) +
#     performance 로. 맵 29 측정 29~30 → 33fps(10/5). 끝나면 켜기 전 값으로 되돌림.
#     마인크래프트 포트도 게임 중 같은 방식(perf_mode)을 씀. 재부팅하면 어차피 원래대로. 끄기: /userdata/system/claude/reborn_fast.off
case "$5" in
  */"Pokemon Reborn.sh")
    C=/sys/devices/system/cpu/cpufreq/policy0
    if [ "$1" = "gameStart" ] && [ ! -e /userdata/system/claude/reborn_fast.off ] && grep -qw 1704000 $C/scaling_available_frequencies 2>/dev/null; then
      [ -f /tmp/hb_cpu_saved ] || echo "$(cat $C/scaling_max_freq) $(cat $C/scaling_governor)" > /tmp/hb_cpu_saved
      echo performance > $C/scaling_governor 2>/dev/null
      echo 1704000 > $C/scaling_max_freq 2>/dev/null
    elif [ "$1" = "gameStop" ] && [ -f /tmp/hb_cpu_saved ]; then
      read -r F G < /tmp/hb_cpu_saved
      echo "$F" > $C/scaling_max_freq 2>/dev/null
      echo "$G" > $C/scaling_governor 2>/dev/null
      rm -f /tmp/hb_cpu_saved
    fi
    ;;
esac
# 11) 닌자거북이(TMNT 슈레더의 복수): 켤 때만 GPU 를 가장 높은 클럭(696MHz)에 고정(scenectrl 1). 그냥 두면 240MHz 에 머물러
#     싸울 때 48~54fps → 고정하면 55~57fps(10/9 측정). CPU 는 그대로(1.704GHz 로 올리면 1~2장 더 나오지만 70도 가까이 올라
#     감속될 수 있어서 안 함). 어떤 게임이든 끝날 때 1 이면 0(자동)으로 되돌림. 끄기: /userdata/system/claude/tmnt_gpu.off
G=/sys/class/devfreq/gpu/device/scenectrl/command
case "$5" in
  */TMNTShreddersRevenge.sh)
    [ "$1" = "gameStart" ] && [ ! -e /userdata/system/claude/tmnt_gpu.off ] && [ -w $G ] && echo 1 > $G 2>/dev/null
    ;;
esac
# 13) PSP(PPSSPP)도 켤 때 GPU 를 696MHz 에 고정(11번과 같은 방법). 그냥 두면 3D 장면에서도 240MHz 에 머물러 느려짐
#     (10/12 피스 워커 첫 임무 걷기: 240MHz 17/20·82% → 고정 20/20·100%, 40초 녹음 소리 끊김 0번). 끝나면 아래 줄이 되돌림.
#     끄기: /userdata/system/claude/psp_gpu.off
[ "$1" = "gameStart" ] && [ "$2" = "psp" ] && [ ! -e /userdata/system/claude/psp_gpu.off ] && [ -w $G ] && echo 1 > $G 2>/dev/null
[ "$1" = "gameStop" ] && [ -w $G ] && [ "$(cat $G 2>/dev/null)" = 1 ] && echo 0 > $G 2>/dev/null
# 24) (11/24) PSP 같이하기(애드혹) v2: 애드혹 게임을 켜고 끌 때 hb_pspadhoc 서비스에 귀띔 — /tmp/hb_pspadhoc.game 한 줄만 쓰고
#     기다리지 않음(파이썬 안 띄움). 데몬이 1초 안에 읽어 서버 고르기를 시작하고(듣기 2초 → PPSSPP 가 통신을 열기 전에 끝남),
#     PPSSPP 프로세스가 30초 안에 안 뜨거나 6초 넘게 없으면 혼자 끝냄(끌 때 이 훅이 안 불리는 죽음 · 전원 · 잠도).
#     애드혹 게임 = EnableWlan 값이 True(PPSSPP 처럼 대소문자 안 가림 · 1 도): 그 롬의 게임별 줄 psp["<롬>"].ppsspp.Network.EnableWlan=…
#     이 있으면 그 값(False 면 그 게임만 아님), 없으면(값이 빈 줄도) 기종 줄 psp.ppsspp.Network.EnableWlan=… 값. 같은 키가 여러 줄이면 마지막 줄.
#     설정 파일은 knulli.conf, 없으면 batocera.conf(옛 빌드 · 키 꼴 같음). 이 두 키의 줄만 grep 으로 꺼냄(와이파이 줄 같은 다른 줄은 안 읽음).
#     두 줄이 다 없을 때만(값이 빈 줄도 없는 것) 맨 마지막으로 PPSSPP 자기 설정 configs/ppsspp/PSP/SYSTEM/ppsspp.ini 의 [Network] 절 EnableWlan
#     (PPSSPP 메뉴로 켠 값. 실행기가 이 파일을 읽어 이어 쓰는 빌드에서만 다음 실행까지 남음 · 이 훅은 실행기가 이 파일을 다시 쓰기 전에 불림).
#     (11/24 b) 실행기가 이 파일을 못 읽는 빌드(파이썬 3.12 이상인데 configgen ppssppConfig.py 가 3.12 에서 없어진 readfp 를 씀 → 매번 새로 씀)
#     에서는 이 파일에 바로 앞 게임의 값이 남아 있을 뿐이라 보지 않음(애드혹 게임 바로 다음에 켠 혼자 하는 PSP 게임을 애드혹으로 알리던 것).
#     grep 은 절 머리 줄과 EnableWlan 줄만 꺼내고, 그중 [Network] 절 안의 EnableWlan 만 씀(다른 절 · 다른 키는 안 읽음 · 같은 키가 여러 줄이면
#     마지막 줄). 절 이름 · 키는 대소문자 안 가림 · 머리 줄 [ ] 안팎 · = 둘레 · 값 앞뒤 빈칸과 탭 · CRLF · 첫 줄 BOM 은 견딤.
#     혼자 하는 PSP 게임은 아무것도 안 씀. 설명: /userdata/system/claude/hb_pspadhoc.py 맨 위.
if [ "$2" = psp ] && [ "$3" = ppsspp ]; then
  case "$1" in
    gameStart)
      hb_r=${5##*/}; hb_c=/userdata/system/knulli.conf; [ -e $hb_c ] || hb_c=/userdata/system/batocera.conf
      grep -F -e "psp[\"$hb_r\"].ppsspp.Network.EnableWlan=" -e psp.ppsspp.Network.EnableWlan= $hb_c 2>/dev/null | tr -d '\r' | {
        hb_g=; hb_s=
        while IFS= read -r hb_l; do
          case "$hb_l" in
            "psp[\"$hb_r\"].ppsspp.Network.EnableWlan="?*) hb_g=${hb_l##*=} ;;
            psp.ppsspp.Network.EnableWlan=?*) hb_s=${hb_l##*=} ;;
          esac
        done
        hb_v=${hb_g:-$hb_s}
        hb_k=
        for hb_p in /usr/lib/python3.1[2-9]/site-packages/configgen/generators/ppsspp/ppssppConfig.py; do
          [ -f "$hb_p" ] && grep -q 'readfp(' "$hb_p" 2>/dev/null && hb_k=1
        done
        [ -n "$hb_v" ] || [ -n "$hb_k" ] || { hb_b=$(printf '\357\273\277')
          hb_v=$(grep -i -e '^[[:space:]]*\[' -e "^$hb_b\[" -e '^[[:space:]]*EnableWlan[[:space:]]*=' \
                   /userdata/system/configs/ppsspp/PSP/SYSTEM/ppsspp.ini 2>/dev/null | tr '\t\r' '  ' | {
            hb_n=; hb_w=
            while IFS= read -r hb_l; do
              hb_l=${hb_l#"$hb_b"}; hb_l=${hb_l#"${hb_l%%[! ]*}"}
              case "$hb_l" in
                (\[*\]*) hb_l=${hb_l#?}; hb_l=${hb_l%%\]*}; hb_l=${hb_l#"${hb_l%%[! ]*}"}; hb_n=
                         case "${hb_l%"${hb_l##*[! ]}"}" in ([Nn][Ee][Tt][Ww][Oo][Rr][Kk]) hb_n=1 ;; esac ;;
                (\[*) ;;
                (*) [ -z "$hb_n" ] || { hb_w=${hb_l#*=}; hb_w=${hb_w#"${hb_w%%[! ]*}"}; hb_w=${hb_w%"${hb_w##*[! ]}"}; } ;;
              esac
            done
            printf '%s\n' "$hb_w"
          }); }
        case "$hb_v" in [Tt][Rr][Uu][Ee]|1) echo "start $(date +%s) $hb_r" > /tmp/hb_pspadhoc.game 2>/dev/null ;; esac
      } ;;
    gameStop) [ -e /tmp/hb_pspadhoc.game ] && echo "stop $(date +%s)" > /tmp/hb_pspadhoc.game 2>/dev/null ;;
  esac
fi
# 12) 같이하기 직접 연결(10/12): 같이하는 동안만 두 기기를 공유기 없이 바로 이어 게임 데이터가 직접 오가게 함(집 공유기가 몇 초마다
#     모든 와이파이 기기를 0.05~0.1초 멈춰서). 레트로아크 게임이면 넷플레이 감시를 띄움(방을 열면 이 기기가 숨은 작은 공유기,
#     남의 방에 들어가면 거기에 붙음). DSperate 는 hb_dsperate_run.sh 가 띄움. 게임이 끝나면 다 끄고 원래대로(남은 것도 치움).
#     끄기: /userdata/system/claude/hb_direct.off
if [ -f /userdata/system/claude/hb_direct.py ] && { [ "$1" = "gameStart" ] || [ "$1" = "gameStop" ]; }; then
  hb_kill direct_ra "hb_direct.py watch-"; hb_kill direct_dsp "hb_direct.py watch-"   # (11/23) 지킴: 지난 판 직접 연결 감시(레트로아크 · DSperate) 끄기(pkill -f → 번호)
  rm -f /tmp/hb_dual_screen      # 10/20 20:5x: 감시가 쓰는 두 대 코어 화면(1P/2P) — 게임마다 새로(남은 2P 가 다음 혼자 게임에 안 먹게)
  if [ -e /tmp/hb_direct/daemon.pid ] || [ -e /tmp/hb_direct/fw_on ] || [ $(( $(cat /sys/class/net/wlan1/flags 2>/dev/null || echo 0) & 1 )) = 1 ]; then
    python3 /userdata/system/claude/hb_direct.py stop >/dev/null 2>&1
  fi

fi
# 14) DS 스틱 누르기 창 켜기/끄기(10/14 19:38): 기기 메뉴 → 게임 설정 → 'DS 게임' → 'DS 스틱 누르기 창'(knulli.conf global.hb_ds_autopop, 끔 = 0 · 켬 = 줄 없음).
#     DS 게임을 켤 때 hb_popup.cfg 의 auto=·fade= 두 줄을 맞춤 — 켬 = 1·40, 끔 = 0·(alpha 와 같은 값 = 흐리게도 안 함 → 예전과 똑같음).
#     DraStic(hb_dsosd.so)·멜론·DSperate(hb_dsperate_run.sh)가 켤 때 그 파일을 읽음. 이미 같으면 파일을 안 건드림.
#     knulli.conf 는 그 한 줄만 grep -q(와이파이 줄이 있어 아무것도 안 찍음).
if [ "$1" = "gameStart" ] && [ "$2" = "nds" ] && [ -f /userdata/system/configs/advanced_drastic/hb_popup.cfg ]; then
  P=/userdata/system/configs/advanced_drastic/hb_popup.cfg
  if grep -q '^global.hb_ds_autopop=0' "$HB_CONF" 2>/dev/null; then
    a=0; f=$(sed -n 's/^alpha=\([0-9][0-9]*\).*/\1/p' "$P" | head -n1); f=${f:-85}
  else
    a=1; f=40
  fi
  if ! grep -qx "auto=$a" "$P" || ! grep -qx "fade=$f" "$P"; then
    { grep -v -e '^auto=' -e '^fade=' "$P"; echo "auto=$a"; echo "fade=$f"; } > "$P.hbtmp" && mv -f "$P.hbtmp" "$P"
  fi
fi
# 17) 같이 / 혼자 고르는 창(10/19): 레트로아크 게임을 넷플레이가 아닌 보통으로 켤 때
#     같은 와이파이에 같은 게임 방(방장 = 게임 목록에서 A 길게 → 넷플레이 호스트)이 열려 있으면 화면에 'A 같이하기 · B 혼자 하기' 창.
#     A → /tmp/hb_joinask.json → emulatorlauncher(오버레이에 넣은 몇 줄)가 손님(--connect)으로 켬. B · 10초 지남 → 혼자.
#     방이 없으면 0.8초 안에 그냥 지나감(11/13 · 예전 0.4초 · 와이파이가 없으면 바로). 15번(TGB Dual)보다 먼저 돌아야 손님 화면(2번 게임보이)을 고름.
#     끄기: 기기 메뉴 → 게임 설정 → '같이하기 방 물어보기'(knulli.conf global.hb_joinask=0). DS 같이하기 게임은 hb_dsperate_run.sh 가 따로 물음.
#     기록 /tmp/hb_joinask.log (램)
if [ "$1" = "gameStart" ]; then
  rm -f /tmp/hb_joinask.json
  if [ "$3" = "libretro" ] && [ -f /userdata/system/claude/hb_joinask.py ]; then
    c="$(tr '\0' ' ' < /proc/$PPID/cmdline 2>/dev/null)"
    case "$c" in *emulatorlauncher*) ;; *) c="$(for p in /proc/[0-9]*; do tr '\0' ' ' < "$p/cmdline" 2>/dev/null; echo; done | grep emulatorlauncher)" ;; esac
    case "$c" in *"-netplaymode "*|*"-netplaymode="*) ;; *) python3 /userdata/system/claude/hb_joinask.py "$2" "$5" --core "$4" < /dev/null > /dev/null 2>&1 ;; esac
  fi
fi
# 짝 게임 코어가 확정된 뒤 같은 값으로 두 감시를 시작
if [ "$1" = gameStart ] && [ "$3" = libretro ]; then
  hb_watch_core="$4"
  if [ -s /tmp/hb_joinask.json ]; then
    hb_pair_core=$(python3 - "$5" 2>/dev/null <<'HBPAIR'
import json, os, sys
with open('/tmp/hb_joinask.json', encoding='utf-8') as f:
    r = json.load(f)
if (r.get('pair') and r.get('ip') and str(r.get('launched')) == sys.argv[1]
        and os.path.isfile(str(r.get('rom'))) and r.get('core') in
        ('mgba_dual','mednafen_wswan_dual','mednafen_ngp_dual','genesisplusgx_gg_dual')):
    print(r['core'])
HBPAIR
)
    [ -n "$hb_pair_core" ] && hb_watch_core="$hb_pair_core"
  fi
  nohup python3 /userdata/system/claude/netplay_sram_flush.py "$hb_watch_core" "$2" "$5" >> /userdata/system/logs/netplay_sram_flush.log 2>&1 < /dev/null &
  echo $! > $HB_PIDS/npflush
  if [ -f /userdata/system/claude/hb_direct.py ]; then
    nohup python3 /userdata/system/claude/hb_direct.py watch-retroarch "$2" "$5" "$hb_watch_core" >/dev/null 2>&1 < /dev/null &
    echo $! > $HB_PIDS/direct_ra
  fi
fi
# 15) TGB Dual(게임보이 두 대를 한 에뮬에서 돌림, 10/15): 우리 게임보이 통신으로 안 붙는 게임만 게임별로 이 코어를 씀.
#     KNULLI 는 이 코어를 늘 '두 화면 나란히'로 켜서(화면이 납작해짐), 켤 때마다 이 게임 전용 설정(.opt)을 씀 —
#     혼자 · 방장 = 1번 게임보이 화면 · 소리, 손님(같이하기로 남의 방에 들어감) = 2번 게임보이 화면 · 소리. 통신 케이블은 늘 켬.
#     레트로아크는 게임 전용 .opt 를 전체 설정보다 먼저 읽음. 손님인지는 emulatorlauncher 의 '-netplaymode client' 로 앎.
if [ "$1" = "gameStart" ] && [ "$4" = "tgbdual" ]; then
  m=1; c="$(tr '\0' ' ' < /proc/$PPID/cmdline 2>/dev/null)"
  case "$c" in *emulatorlauncher*) ;; *) c="$(for p in /proc/[0-9]*; do tr '\0' ' ' < "$p/cmdline" 2>/dev/null; echo; done | grep emulatorlauncher)" ;; esac
  case "$c" in *"-netplaymode client"*) m=2 ;; esac
  [ -f /tmp/hb_joinask.json ] && m=2     # 17번 창에서 '같이'(손님)를 골랐음
  n="${5##*/}"; n="${n%.*}"; d="/userdata/system/configs/retroarch/config/TGB Dual"
  mkdir -p "$d" && printf 'tgbdual_audio_output = "Game Boy #%s"\ntgbdual_gblink_enable = "enabled"\ntgbdual_screen_placement = "left-right"\ntgbdual_single_screen_mp = "player %s only"\ntgbdual_switch_screens = "normal"\n' "$m" "$m" > "$d/$n.opt"
fi
# 18) mGBA Dual(GBA 두 대를 한 에뮬에서 돌림, 10/19): 통신 케이블로 같이하는 GBA 게임(록맨 EXE 4 · 매지컬 베케이션)만 게임별로 이 코어를 씀
#     (knulli.conf gba["<롬 파일 이름>"].core=mgba_dual). 켤 때마다 이 게임 전용 설정(.opt)을 씀 —
#     혼자 · 방장 = 1P 화면 · 소리, 손님(같이하기로 남의 방에 들어감 · 17번 창에서 '같이') = 2P 화면 · 소리(에뮬은 두 기기 모두 GBA 두 대를 같이 돌림).
#     바이오스 두 설정은 두 기기가 같아야 해서 늘 같은 값(10/20: 첫 화면 건너뛰기 ON — 평소 mgba 와 같게). 2P 세이브는 방장 기기의 /userdata/saves/gba/<롬 이름>.p2.srm(손님 기기는 안 씀).
if [ "$1" = "gameStart" ] && [ "$4" = "mgba_dual" ]; then
  m=1P; c="$(tr '\0' ' ' < /proc/$PPID/cmdline 2>/dev/null)"
  case "$c" in *emulatorlauncher*) ;; *) c="$(for p in /proc/[0-9]*; do tr '\0' ' ' < "$p/cmdline" 2>/dev/null; echo; done | grep emulatorlauncher)" ;; esac
  case "$c" in *"-netplaymode client"*) m=2P ;; esac
  [ -f /tmp/hb_joinask.json ] && m=2P     # 17번 창에서 '같이'(손님)를 골랐음
  n="${5##*/}"; n="${n%.*}"; d="/userdata/system/configs/retroarch/config/mGBA Dual"
  s=0; grep -q '^mgba_dual_p2_nocart = "enabled"' "$d/$n.opt" 2>/dev/null && s=1   # 10/21 GBA 1.6 싱글팩(팩 하나로 여럿이 — 손님 GBA 를 팩 없이 바이오스로 켬): 이 줄은 지우지 않고 이어 씀
  case "$n" in "Bomber Man Story"|"Magical Quest Starring Mickey & Minnie"|"Shantae Advance - Risky Revolution (k)") s=1 ;; esac
  mkdir -p "$d" && printf 'mgba_dual_screen = "%s"\nmgba_dual_use_bios = "ON"\nmgba_dual_skip_bios = "ON"\n' "$m" > "$d/$n.opt"
  if [ $s = 1 ]; then printf 'mgba_dual_p2_nocart = "enabled"\n' >> "$d/$n.opt"; fi
fi
# 19) Beetle WonderSwan Dual(원더스완 두 대를 한 에뮬에서 돌림, 10/20): 통신 케이블로 같이하는 원더스완 게임(원피스 그랜드 배틀
#     스완 콜로세움)만 게임별로 이 코어를 씀(knulli.conf wswanc["<롬 파일 이름>"].core=mednafen_wswan_dual). 켤 때마다 이 게임 전용 설정(.opt)을 씀 —
#     방장(ES 에서 A 길게 → 넷플레이 게임 시작 = -netplaymode host) = 1P 화면 · 소리 + 2P 기계 켬(link on),
#     손님(-netplaymode client · 17번 창에서 '같이') = 2P 화면 · 소리 + link on, 혼자(넷플레이 아님) = 1P 화면 + link on.
#     (10/20: 예전엔 혼자 = link off(2P 기계를 안 돌림)였는데, link 는 켤 때만 읽어서 설명서의 '게임 하다가 MENU+B 로 방 열기'
#      길이 깨짐 → 늘 link on — 혼자 해도 2P 기계가 같이 돎. GBA Dual 도 늘 link on.)
#     2P 세이브는 방장 기기의 /userdata/saves/wswanc/<롬 이름(zip 이면 대개 안 파일 이름)>.p2.sav(없으면 새 카트, 손님 자기 세이브는 17번에서 따로 보냄).
if [ "$1" = "gameStart" ] && [ "$4" = "mednafen_wswan_dual" ]; then
  m=1P; l=on; c="$(tr '\0' ' ' < /proc/$PPID/cmdline 2>/dev/null)"   # 10/20: 혼자도 link on(MENU+B 방 열기 길)
  case "$c" in *emulatorlauncher*) ;; *) c="$(for p in /proc/[0-9]*; do tr '\0' ' ' < "$p/cmdline" 2>/dev/null; echo; done | grep emulatorlauncher)" ;; esac
  case "$c" in *"-netplaymode client"*) m=2P; l=on ;; *"-netplaymode "*) l=on ;; esac
  [ -f /tmp/hb_joinask.json ] && { m=2P; l=on; }     # 17번 창에서 '같이'(손님)를 골랐음
  n="${5##*/}"; n="${n%.*}"; d="/userdata/system/configs/retroarch/config/Beetle WonderSwan Dual"
  # (10/21 세로 게임) 이 파일에 이미 있는 화면 돌리기 줄(wswan_rotate_display · wswan_rotate_keymap)은 남기고 두 줄만 새로 씀 —
  #  세로 다섯(건페이 EX · 타레 판다 건페이 · 매지컬 드롭 · 퍼즐 보블 · 레인보우 아일랜드)은 넣기 스크립트가 원래 코어 .opt 와 같은 내용을 넣음.
  #  코어 1.3-os4 는 portrait 면 원래 코어처럼 세워 보이고 단추도 세로 기준(manual · landscape · 없음 = 예전처럼 가로).
  #  (10/21 박자) 게임별 박자 줄(wswan_dual_link_phase)도 남김 — 뿌요뿌요 통 · 파이어 프로레슬링은 넣기 스크립트가
  #  "half"(1.4 박자)를 넣음. 줄이 없으면 코어 1.5-os4 기본 same(0010 박자 — 원피스 등).
  #  (10/26 코난 짝) 짝 단추 누름 줄(wswan_dual_pair_hold — 코난 08 "2P" · 06 "1P", 코어 1.9-os4)도 남김.
  r="$(grep -E '^wswan_(rotate_(display|keymap)|dual_link_phase|dual_pair_hold) = ' "$d/$n.opt" 2>/dev/null)"
  mkdir -p "$d" && { printf 'wswan_dual_screen = "%s"\nwswan_dual_link = "%s"\n' "$m" "$l"; [ -z "$r" ] || printf '%s\n' "$r"; } > "$d/$n.opt"
  # (10/20 17:5x) 원피스: 세이브 머리(0x0F~0x3F 49바이트)가 비면 통신 대전이 캐릭터 선택 뒤 멈춤 → 없거나 0 일 때만 채움.
  #  10/21: 이름 대신 롬 내용 CRC 로 원피스인지 봄(claude/hb_ownsave.py ophdr — 1P 세이브와 있는 2P 칸, 고칠 것이 없으면 롬을 안 읽음).
  [ "$m" = 2P ] || python3 /userdata/system/claude/hb_ownsave.py ophdr "$2" "$5" >/dev/null 2>&1
fi
# 16) PS1 이어받기 메모리카드(10/19): 뒷편을 처음 켤 때(뒷편 세이브가 아직 없을 때) 앞 편 메모리카드(.srm)를 복사해 와서 시작 —
#     슈로대 F → F 완결편 · 아크 더 래드 1 → 2. 레트로아크 PS1(pcsx_rearmed)은 게임마다 메모리카드가 따로라 그대로는 뒷편이 앞 편 클리어 데이터를 못 읽음.
#     뒷편 세이브가 이미 있으면 아무것도 안 함(덮지 않음). 기록 /userdata/system/logs/hb_memcard_carry.log
if [ "$1" = "gameStart" ] && [ "$2" = "psx" ]; then
  n="${5##*/}"; n="${n%.*}"; pv=""
  case "$n" in
    "Super Robot Taisen F - Kanketsu-hen") pv="Super Robot Taisen F" ;;
    "Arc the Lad II") pv="Arc the Lad" ;;
  esac
  s=/userdata/saves/psx
  if [ -n "$pv" ] && [ ! -e "$s/$n.srm" ] && [ -s "$s/$pv.srm" ]; then
    hb_cp "$s/$pv.srm" "$s/$n.srm" && echo "$(date '+%m-%d %H:%M') $pv → $n 메모리카드 복사" >> /userdata/system/logs/hb_memcard_carry.log
  fi
fi
# 21) Beetle NeoPop Dual(네오지오 포켓 두 대를 한 에뮬에서 돌림, 10/21): 통신 케이블로 같이하는 NGP 게임만 게임별로 이 코어를 씀
#     (knulli.conf ngpc["<롬 파일 이름>"].core=mednafen_ngp_dual). 켤 때마다 이 게임 전용 설정(.opt)을 씀 —
#     방장(ES 에서 A 길게 → 넷플레이 게임 시작 = -netplaymode host) · 혼자 = 1P 화면 · 소리,
#     손님(-netplaymode client · 17번 창에서 '같이') = 2P 화면 · 소리. link 는 늘 on(19번과 같은 까닭 — 켤 때만 읽어서 MENU+B 방 열기 길).
#     세이브: 1P = /userdata/saves/ngpc/<롬 이름>.flash(순정 코어와 같은 파일), 2P = 방장 기기 <롬 이름>.p2.flash
#     (10/22 1.1-os4: 없으면 새 카트 — 1P 세이브를 복사하지 않음, 원칙 '각자 자기 세이브').
#     손님 기기(2P 화면 · 넷플레이 손님)는 끝낼 때 세이브를 쓰지 않음(그 기기 1P 기계엔 방장 세이브가 들어 있어서).
#     (10/22 각자 세이브 6판) 손님이 17번 창에서 '같이'를 고르면 자기 <롬>.flash 를 보내 2P 에 넣고, 끝나면 20번이 손님 기기
#     <롬>.flash 로 되씀. 카드 파이터즈 SNK판 ↔ 캡콤판 · 다이브 얼럿 베키 ↔ 매트는 '짝 게임'(hb_ownsave PAIRS) —
#     손님 창이 자기 판 세이브 + 2P 롬을 보내고 방장 코어가 그때 2P 롬을 바꿈. 그래서 예전처럼 켤 때 2P 를 상대 판으로
#     고정하지 않음(same — 손님이 같은 판이면 같은 판끼리, 짝 판이면 짝).
if [ "$1" = "gameStart" ] && [ "$4" = "mednafen_ngp_dual" ]; then
  m=1P; c="$(tr '\0' ' ' < /proc/$PPID/cmdline 2>/dev/null)"
  case "$c" in *emulatorlauncher*) ;; *) c="$(for p in /proc/[0-9]*; do tr '\0' ' ' < "$p/cmdline" 2>/dev/null; echo; done | grep emulatorlauncher)" ;; esac
  case "$c" in *"-netplaymode client"*) m=2P ;; esac
  [ -f /tmp/hb_joinask.json ] && m=2P     # 17번 창에서 '같이'(손님)를 골랐음
  n="${5##*/}"; n="${n%.*}"; d="/userdata/system/configs/retroarch/config/Beetle NeoPop Dual"
  r=same
  rm -f /tmp/hb_ngp_dual_p2.ngc
  mkdir -p "$d" && printf 'ngp_dual_screen = "%s"\nngp_dual_link = "on"\nngp_dual_p2_rom = "%s"\n' "$m" "$r" > "$d/$n.opt"
fi
# 22) Genesis Plus GX GG Dual(게임기어 두 대를 한 에뮬에서 돌림, 10/22): 기어 투 기어 케이블로 같이하는 게임기어 게임만 게임별로
#     이 코어를 씀(knulli.conf gamegear["<롬 파일 이름>"].core=genesisplusgx_gg_dual). 켤 때마다 이 게임 전용 설정(.opt)을 씀 —
#     방장(ES 에서 A 길게 → 넷플레이 게임 시작 = -netplaymode host) · 혼자 = 1P 화면 · 소리,
#     손님(-netplaymode client · 17번 창에서 '같이') = 2P 화면 · 소리. link 는 늘 on(19 · 21번과 같은 까닭 — 켤 때만 읽어서
#     혼자로 켠 뒤 게임 안 메뉴로 방을 열어도 두 기기가 같게).
#     세이브: 1P = /userdata/saves/gamegear/<롬 이름>.srm(순정 코어와 같은 파일), 2P = 방장 기기 <롬 이름>.p2.sav
#     (없으면 새 카트 — 1P 세이브를 복사하지 않음). 대표 네 게임(소닉 드리프트 2 · 슈퍼 컬럼스 · 팩 어택 · 슈퍼 모나코 GP)은 세이브 없음.
#     (10/22 각자 세이브 6판) 손님(--connect)은 레트로아크가 손님 .srm 을 읽지도 쓰지도 않음(코어가 세이브 램 크기 0) ·
#     17번 창에서 '같이'면 자기 .srm 을 보내 2P 에 넣고 끝나면 20번이 손님 기기 <롬>.srm 으로 되씀(라스트 바이블 스페셜 등).
if [ "$1" = "gameStart" ] && [ "$4" = "genesisplusgx_gg_dual" ]; then
  m=1P; c="$(tr '\0' ' ' < /proc/$PPID/cmdline 2>/dev/null)"
  case "$c" in *emulatorlauncher*) ;; *) c="$(for p in /proc/[0-9]*; do tr '\0' ' ' < "$p/cmdline" 2>/dev/null; echo; done | grep emulatorlauncher)" ;; esac
  case "$c" in *"-netplaymode client"*) m=2P ;; esac
  [ -f /tmp/hb_joinask.json ] && m=2P     # 17번 창에서 '같이'(손님)를 골랐음
  n="${5##*/}"; n="${n%.*}"; d="/userdata/system/configs/retroarch/config/Genesis Plus GX GG Dual"
  mkdir -p "$d" && printf 'gg_dual_screen = "%s"\ngg_dual_link = "on"\n' "$m" > "$d/$n.opt"
fi
# 26) (2026-12-27) 화면 두 개를 이어 붙인 오락실 기계(orunners · scross · titlef): cores/arcade-fbneo 의 소스 패치 fixes/0014 가 든
#     FBNeo(새 판 fbneo2026)에서만 뜻이 있음. 같이하기에서 방장은 왼쪽 자리에 앉으므로, 손님이면 켤 때 이 게임 전용 설정(.opt)의 Shown_Screens 를
#     Right 로 적고 손님이 아니면 Both 로 되돌림. 게임 전용 .opt 가 없으면 아무것도 안 함. harddunk 는 1P~3P 가 모두 왼쪽 화면이라 뺌.
if [ "$1" = "gameStart" ] && [ "$3" = "libretro" ] && { [ "$4" = "fbneo" ] || [ "$4" = "fbneo2026" ]; }; then
  n="${5##*/}"; n="${n%.*}"
  case "$n" in orunners|scross|titlef|wrally2)
    # 런처와 같은 조건으로 손님을 판별. 다른 게임의 프로세스나 오래된 응답은 쓰지 않음.
    python3 - "$PPID" "$5" "$n" <<'HBSCREEN' || echo "화면 설정 보류: $n" >&2
import json, os, re, sys, tempfile
from pathlib import Path
pid, rom, name = sys.argv[1:]
try:
    args = Path('/proc', pid, 'cmdline').read_bytes().split(b'\0')
except OSError:
    args = []
mode = next((args[i+1] for i, a in enumerate(args[:-1]) if a == b'-netplaymode'), None)
if mode is None:
    mode = next((a.split(b'=', 1)[1] for a in args if a.startswith(b'-netplaymode=')), None)
guest = mode == b'client'
if mode is None:
    try:
        answer = json.loads(Path('/tmp/hb_joinask.json').read_text())
        guest = isinstance(answer, dict) and answer.get('ip') and answer.get('rom') == rom
    except (OSError, ValueError):
        pass
screen = 'Right' if guest else 'Left' if name == 'wrally2' else 'Both'
folder = Path('/userdata/system/configs/retroarch/config/FinalBurn Neo')
folder.mkdir(parents=True, exist_ok=True)
opt = folder / (name + '.opt')
try:
    old = opt.read_bytes()
except FileNotFoundError:
    old = b''
key = ('fbneo-dipswitch-' + name + '-').encode()
values = {key + b'Shown_Screens': screen}
if name == 'wrally2':
    values[key + b'Monitors_(change_requires_Restart!)'] = 'Two'
    for i in (1, 2):
        k = key + ('Cabinet_%s_Controls' % i).encode()
        if not re.search(rb'(?m)^[ \t]*' + re.escape(k) + rb'[ \t]*=', old):
            values[k] = 'Joystick / Automatic Trans'
lines = []
written = set()
for line in old.splitlines(keepends=True):
    k, sep, _ = line.partition(b'=')
    k = k.strip()
    if not sep or k not in values:
        lines.append(line)
    elif k not in written:
        lines.append(k + b' = "' + values[k].encode() + b'"\n')
        written.add(k)
for k, v in values.items():
    if k not in written:
        if lines and not lines[-1].endswith(b'\n'):
            lines.append(b'\n')
        lines.append(k + b' = "' + v.encode() + b'"\n')
data = b''.join(lines)
if data != old:
    tmp = None
    try:
        with tempfile.NamedTemporaryFile(dir=folder, prefix='.hb_screen_', delete=False) as f:
            tmp = Path(f.name)
            f.write(data)
            f.flush()
            os.fsync(f.fileno())
        if tmp.read_bytes() != data:
            raise OSError('화면 설정 검증 실패')
        os.replace(tmp, opt)
    finally:
        if tmp:
            tmp.unlink(missing_ok=True)
HBSCREEN
    ;;
  esac
fi
# 25) (12/25) 상태가 큰 게임의 넷플레이가 붙자마자 끊기던 것: 방장은 손님에게 게임 상태를 한 번에 소켓 버퍼만큼(약 230KB)만 내보내고
#     나머지는 손님을 기다리는 동안 안 보내다가 5초 뒤 스스로 끊음(레트로아크 1.22 · 개발판에서는 고쳐짐). 버퍼 처음 크기를 4MB 로 키워 한 번에 다 나가게.
[ "$1" = "gameStart" ] && [ "$3" = "libretro" ] && echo "4096 4194304 8388608" > /proc/sys/net/ipv4/tcp_wmem 2>/dev/null

hb_keep() {
  dest="$k/$n.$e.${1:-keep}"
  while [ -e "$dest" ] || [ -L "$dest" ]; do dest="$dest.1"; done
  mv "$k/$n.$e.pre" "$dest"
}
# 23) (10/25) FBNeo 넷플레이 손님의 .nv(EEPROM — 설정 · 최고 점수) · .fs(NVRAM) 지키기(원칙 '각자 자기 세이브'):
#     고친 FBNeo(9e31af94)는 EEPROM 을 넷플레이 상태에 실어 두 기기를 맞추므로, 손님 기기의 이 파일은 끝날 때 방장 것으로 써짐.
#     → 켤 때 사본(.pre, 없던 파일은 .none) · netplay_sram_flush.py 가 손님(guest)을 보면 /tmp/hb_np_guest 에 롬 이름을 적음 ·
#     끝날 때 그 표시가 이 롬이면 사본으로 되돌림(없던 파일은 지움). 방장 · 혼자는 그대로(사본만 지움). 사본 자리 saves/.netplay_backup/fbneo_guest/<기종>/
#     (12/29) 레트로아크 1.22.2 는 손님(창 · 로비 · 게임 안 메뉴 모두)의 저장 자리를 saves/<기종>/.netplay 로 나눠서 FBNeo 도 .netplay/fbneo/ 에 씀
#     → 그 폴더가 있으면 내 파일은 방장 것으로 바뀌지 않으니 사본도 안 만들고 되돌리지도 않음(되돌리면 혼자 하다가 메뉴로 들어간 판에서 그 전에 세운 내 기록이 옛것으로 돌아감).
#     끝날 때까지 그 폴더가 안 생긴 때만 되돌리고, 되돌리기가 안 되면 사본을 <롬>.<nv|fs>.keep 으로 남김.
if [ "$3" = "libretro" ] && { [ "$4" = "fbneo" ] || [ "$4" = "fbneo2026" ] || [ "$4" = "fbneo_mj" ] || [ "$4" = "fbneo2026_mj" ]; }; then   # fbneo2026 = 새 판 · fbneo_mj · fbneo2026_mj = 마작 감싸개(속은 FBNeo 라 저장 자리가 같음)
  n="${5##*/}"; n="${n%.*}"; d="/userdata/saves/$2/fbneo"; k="/userdata/saves/.netplay_backup/fbneo_guest/$2"; j="/userdata/saves/$2/.netplay/fbneo"
  if [ "$1" = "gameStart" ]; then
    rm -f /tmp/hb_np_guest; mkdir -p "$k"
    for e in nv fs; do
      # 중단된 사본을 보관하지 못했다면 이번 게임의 사본으로 쓰거나 지우지 않음.
      rm -f "$HB_PIDS/fb_skip_$e"
      if [ -f "$k/$n.$e.pre" ] && ! cmp -s "$k/$n.$e.pre" "$d/$n.$e"; then
        hb_keep left || { : > "$HB_PIDS/fb_skip_$e"; continue; }
      fi
      rm -f "$k/$n.$e.none" || { : > "$HB_PIDS/fb_skip_$e"; continue; }
      [ -d "$j" ] && continue
      if [ -f "$d/$n.$e" ]; then
        hb_cp "$d/$n.$e" "$k/$n.$e.pre" && continue
      elif [ ! -e "$d/$n.$e" ] && [ ! -L "$d/$n.$e" ]; then
        printf '' > "$k/$n.$e.none" && continue
      fi
      : > "$HB_PIDS/fb_skip_$e"
      echo "fbneo guest: cannot back up $n.$e" >> /userdata/system/logs/netplay_sram_flush.log
    done
  elif [ "$1" = "gameStop" ]; then
    held=
    if [ "$(cat /tmp/hb_np_guest 2>/dev/null)" = "$n" ] && [ ! -d "$j" ]; then
      m=restored
      for e in nv fs; do
        [ ! -e "$HB_PIDS/fb_skip_$e" ] || { m="NOT fully restored (backup failed)"; continue; }
        if [ -f "$k/$n.$e.pre" ]; then
          cmp -s "$k/$n.$e.pre" "$d/$n.$e" || hb_cp "$k/$n.$e.pre" "$d/$n.$e" || { hb_keep || held="$held $e"; m="NOT restored (.keep)"; }
        elif [ -f "$k/$n.$e.none" ]; then rm -f "$d/$n.$e" || m="NOT fully restored (remove failed)"; fi
      done
      sync; echo "$(date '+%F %T') fbneo guest: own .nv/.fs of $n $m" >> /userdata/system/logs/netplay_sram_flush.log
    fi
    for e in nv fs; do
      [ ! -e "$HB_PIDS/fb_skip_$e" ] || continue
      case "$held" in *" $e"*) ;; *) rm -f "$k/$n.$e.pre" "$k/$n.$e.none";; esac
    done
    rm -f /tmp/hb_np_guest
  fi
fi
# 23-2) (12/31) MAME 손님의 버튼 파일: 레트로아크 1.22.2 는 손님의 저장 자리를 saves/<기종>/.netplay 로 나누는데 거기에는 게임별 버튼 파일(cfg)이 없어서
#     방장은 맞춰 둔 버튼으로, 손님은 기본 버튼으로 읽어 두 기기가 어긋남(에이스 어택커에서 확인). → 켤 때 내 것을 손님 자리에도 똑같이 둠.
#     내 것이 없는 게임은 손님 자리의 것도 지움(기본값). 혼자 켠 뒤 메뉴에서 방에 들어가도 되게 방장 · 혼자도 함. nvram 은 손님 자리에 없을 때만.
if [ "$1" = "gameStart" ] && [ "$3" = "libretro" ]; then
  n="${5##*/}"; n="${n%.*}"
  # 실행하는 코어의 폴더 하나만 만진다. mame0139는 KNULLI의 MAME 2010 이름이다.
  case "$4" in
    mame2003_plus|mame2003_plus_mj|mame2003-plus) m=mame2003-plus ;;
    mame0139|mame2010) m=mame2010 ;;
    *) m= ;;
  esac
  if [ -n "$m" ] && [ -n "$n" ]; then
    d="/userdata/saves/$2/$m"; j="/userdata/saves/$2/.netplay/$m"
    # cfg가 아직 없어도 nvram은 있을 수 있다. 공유 경로로 연결된 사본에는 쓰지 않는다.
    if [ ! -L "/userdata/saves/$2/.netplay" ] && [ ! -L "$j" ]; then
      if [ ! -L "$j/cfg" ]; then
        for f in "$n" default; do
          if [ -f "$d/cfg/$f.cfg" ]; then
            cmp -s "$d/cfg/$f.cfg" "$j/cfg/$f.cfg" || {
              mkdir -p "$j/cfg" && hb_cp "$d/cfg/$f.cfg" "$j/cfg/$f.cfg" ||
                echo "MAME guest: cannot copy $m/cfg/$f.cfg" >> /userdata/system/logs/netplay_sram_flush.log
            }
          elif [ ! -e "$d/cfg/$f.cfg" ] && [ -f "$j/cfg/$f.cfg" ]; then
            rm -f "$j/cfg/$f.cfg"
          fi
        done
      fi
      if [ -f "$d/nvram/$n.nv" ] && [ ! -L "$j/nvram" ] && [ ! -e "$j/nvram/$n.nv" ] && [ ! -L "$j/nvram/$n.nv" ]; then
        mkdir -p "$j/nvram" && hb_cp "$d/nvram/$n.nv" "$j/nvram/$n.nv" ||
          echo "MAME guest: cannot copy $m/nvram/$n.nv" >> /userdata/system/logs/netplay_sram_flush.log
      fi
    fi
  fi
fi
# 2) Keeps DraStic and melonDS DS saves of NDS games in sync (see /userdata/system/claude/nds_save_sync.py).
#    (11/23) 예전 'exit 0' 로 끝내던 것을 if 로 — DS 가 아닌 게임도 아래 5번 카드 확정까지 가게.
if [ "$2" = "nds" ]; then
  python3 /userdata/system/claude/nds_save_sync.py "$@" >> /userdata/system/logs/nds_save_sync.log 2>&1
fi
# 5) 게임이 끝날 때마다(모든 에뮬) 카드 기록을 확정: 이 카드는 exFAT(FUSE)라 fsync가 있어야 빈 칸 표(비트맵)까지 카드에 써짐.
#    안 하면 리셋 뒤 방금 저장한 파일 자리가 빈 칸으로 남아 나중에 다른 파일에 덮일 수 있음.
#    (11/23) 지킴: 같은 fsync — python3 -c(0.12~0.16초) 대신 coreutils 'sync 파일'(그 파일만 fsync · 0.03초). 맨 sync · sync -f 는 쓰지 않음
#    (커널 4.9 FUSE 는 파일 시스템 통째 sync 를 exfat 에 못 넘김). 자리도 훅 맨 끝 — 위 20번 · 23번 · 2번이 쓴 세이브까지 확정.
#    'sync 파일'이 실패하면(이상한 sync) 예전 파이썬 줄로.
if [ "$1" = "gameStop" ]; then
  sync "$HB_CONF" 2>/dev/null || python3 -c 'import os,sys
with open(sys.argv[1], "rb") as f: os.fsync(f.fileno())' "$HB_CONF" 2>/dev/null
fi
exit 0
