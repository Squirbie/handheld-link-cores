<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# gpSP RFU — a GBA Wireless Adapter that survives Wi-Fi

> gpSP with a hardened Wireless Adapter (RFU) emulation, so Pokémon FireRed, LeafGreen and Emerald trades and battles between two handhelds hold up over Wi-Fi netplay.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/gba-gpsp-rfu-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | |
|---|---|
| Core file | `gpsp_libretro.so` (aarch64 Linux, dynarec included, 790,752 bytes, stripped) |
| Version | `v1.1.0-6d362f6-hb7` |
| md5 | `ada70d26af12f6f32edf6d2b30e9d7cf` |
| sha256 | `c0fbbf0c180f4210a04df08a7a62d73c68180b9c9f22b4649198a61bdc5f1e9c` |
| Upstream | [libretro/gpsp](https://github.com/libretro/gpsp) at commit `6d362f6` (2026-12-14) |
| License | GPL-2.0-or-later |
| Tested on | Anbernic RG35XX Pro · KNULLI, Anbernic RG DS Plus |

This is the final build that is actually installed on the RG35XX Pro (KNULLI, aarch64 Linux).
The prebuilt `.so` is not stored in this folder. It comes in the release zip `gba-gpsp-rfu-linux-aarch64.zip` (see the Download button).
This folder holds the documentation and the patches only. No ROMs, BIOS files or saves are included.

## What changed in this build (2026-12)

- The upstream base moved from `5819380` (2026-09) to the latest `master`, `6d362f6` (2026-12-14). Upstream's own fixes come along:
  - CPU accuracy: user registers in `LDM/STM ^`, r8–r12 banking for FIQ, and compare instructions with Rd = PC;
  - the real-time clock keeps running across a reset and follows the frontend's clock.
- Upstream also worked on the wireless side in December (packet length checks, 32-entry queues, cleanup when a peer vanishes). Our v3 fixes the same places differently (128-entry queues, a queue-length hint, a 1.2 s time-out). **We kept our queues and waits and took upstream's safety fixes.**
  - Taken over in `0003`: never copy more than the send buffer holds, check the length of a room announcement, zero the bytes after a short packet, and end the link when a peer vanishes without a disconnect notice (after the game has read what is still queued).
- For that reason the old `0002` (v2) and `0003` (v3) are now one patch, `0002`. What they do is unchanged.
- The netpacket layout and the version string (`gpSP v1.0`) are unchanged, so older builds (v3, v2, stock) still connect over the wireless link.

### hb6 (2026-12-25)

- **Ruby ↔ Sapphire over the link cable (`mul_poke`):** a player who sat in the trade room waiting for the other one was cut off with a link error after about ten seconds. Fixed in `0004`. FireRed, LeafGreen and Emerald use the wireless mode and were not affected.
- **Pokémon Éclat Pourpre stopped at a white screen** with the built-in open BIOS. The cause was an upstream change from December (`21aa8dd`), which `0005` takes back.

### hb7 (2026-12-29)

- **Connecting to the wrong player, or waiting forever (`0007`).** This one was our own mistake: `0002` had removed the line that remembers which device was asked for a connection. When the leader in the game was not the netplay host and left at that moment, the other game kept waiting. A late answer from a third device could also be taken for the right one.
- **Fixes that upstream made in late December (`0006`, `0008`):** a sound timer that overflows in every cycle no longer hangs the core, a state goes on exactly where it was saved, all four DMA channels of a state are checked, and the built-in division routines are flushed from the instruction cache before their first use.

## What it does

Pokémon FireRed, LeafGreen and Emerald on the GBA trade and battle through the **Wireless Adapter**. gpSP emulates that adapter, and RetroArch netplay connects two devices.
Each device runs **its own game and its own save**, and only the wireless signal travels between them.

Stock gpSP produced **communication errors during trades** once Wi-Fi delay came into play (tens to hundreds of milliseconds, with the occasional half-second stall).
It assumes the adapter answers within a few milliseconds, which netplay can't match, and its queue for received packets holds only four entries, so a burst of packets was thrown away.

This build fixes that in four steps:

1. **v1:** raised the time limit to 1.2 seconds. That got rid of the communication errors, but the **trade room became much slower**, because the in-game leader waited 1.2 seconds for each answer (when the connection was jittery, the leader ran at 0.2 times the guest's speed).
2. **v2:** went back to the game's own value for the answer wait, and enlarged the packet queue to 128 entries so that late answers aren't thrown away. A disconnect is applied only after the remaining packets have been read.
3. **v3:** fewer receive calls while waiting, and a backed-up guest queue is allowed to catch up. That cuts **frame drops and sluggishness**.
4. **hb5 to hb7 (this build):** v3 as it was, plus the safety fixes upstream made in December and a proper cleanup when a peer vanishes without a word. hb6 and hb7 add the fixes listed above.

The gain is biggest when both devices run v3. Older builds (stock, v1, v2) still connect, even in a mixed pair.

## What we changed

The patches in this folder touch `rfu.c`, `cpu_threaded.c`, `serial_proto.c`, the open BIOS (`bios/`) and, since hb7, the sound, memory and save state code. The "v2" and "v3" groups below are both in `0002`.

- **0001, arm64 Linux cache sync.** `platform_cache_sync` now performs the whole sequence itself: `dc cvau → dsb ish → ic ivau → dsb ish; isb`.
  When built with zig, `__clear_cache` lacks the `DSB ISH`, so a Cortex-A53 read freshly generated dynarec code through the old cache (zeros, which decode as UDF) and died with SIGILL. This build is made with zig, so it needs this patch. It does no harm when built with gcc.
- **0002, surviving Wi-Fi netplay (the v2 group).**
  - A link is treated as lost after 1.2 seconds without any news (`RFU_NET_TIMEOUT_CYCLES`). The leader's wait for an answer stays at the game's own value (about 11 ms).
  - The received-packet queue goes from a four-entry shifting array to a 128-entry ring queue (`RFU_QUEUE_LEN`). Empty packets are not queued.
  - The guest game gets only one leader packet per frame (`RFU_CLIENT_PER_FRAME`). The leader waits up to 1.2 seconds while more than 12 of its packets are unacknowledged (`RFU_PIPE_MAX`), or while a guest that reported a queue longer than 10 (`RFU_PEER_Q_MAX`) has no packet queued.
  - The guest puts its own queue length into the fourth slot of its ACK, which used to be always 0, with the marker `0x51000000` ('Q'). Stock and v1 send 0 there and don't read it, so mixed pairs still connect.
  - DISCONNECT takes effect after the game has read the packets that arrived before it, so the last greeting gets through.
  - `HOST_SEND`, `CLIENT_SEND` and ACK are accepted only from the current peer (`client_id`), and the length of a guest packet is checked (`blen <= 16 && len >= blen + 12`; the original copies into a 16-byte slot with no length check).
- **0002, less waiting (the v3 group).**
  - While waiting, `netpacket_poll_receive()` is no longer called on every CPU event (about 600 times per frame on the guest). It is called once per 1/8 frame and once when the wait starts (`RFU_POLL_CYCLES`).
  - The leader's "no response" wait is capped at 1/360 s (about 2.8 ms, `RFU_RESP_CAP_CYCLES`; the game's own value if that is shorter).
  - When two or more packets are queued on the guest side, up to two per frame are handed over so it can catch up (`RFU_CLIENT_CATCHUP_Q`). No packet is dropped.
  - The test counters (`HB_STATS`) are off by default. The netpacket layout and the version string (`gpSP v1.0`) are unchanged.
- **0003, safety fixes and a clean disconnect (hb5).** Taken from upstream `1694cae` and `b5f667c` and adapted to our queues.
  - If the game asks to send more data than the send buffer holds, only what fits is copied.
  - The bytes after a short leader packet read as zero, not as what the queue slot held before.
  - `rfu_net_disconnect()`: when a peer leaves the netplay session without a disconnect notice, its room is dropped and the link ends, but only after the game has read the packets still in the queue.
  - A room announcement (BROADCAST) shorter than its payload is ignored.
- **0004, the link-cable mode for Pokémon Gen 3 (hb6).** gpSP feeds the slave slightly faster than one packet per frame, so that it can catch up after a stall. In the trade room the game reads exactly one packet per frame and never catches up, so its own 50-entry queue filled up. Now at most eight non-empty packets run ahead of the frames (`MAX_UNREAD_PACKETS`).
- **0005, open BIOS (hb6).** `r3` is restored after every BIOS call again. Upstream's `21aa8dd` had stopped that so `Div` could return a value in it, but the other calls then handed the game a broken `r3`. The dynarec computes the `Div` result by itself, so nothing is lost in this build.
- **0006, sound (hb7).** Upstream [`e887ade`](https://github.com/libretro/gpsp/commit/e887ade). A timer that overflows in every cycle gave a step of 0, so the sound code never reached the end of a sample and the frontend hung.
- **0007, the host while connecting (hb7).** The number of the device that was asked is set together with the request, and only that device's answer counts. If it leaves, connecting fails at once. A slot number above 3 is refused. This repairs a line that our `0002` had removed.
- **0008, states and code cache (hb7).** Three upstream fixes: [`6a3fc07`](https://github.com/libretro/gpsp/commit/6a3fc07), [`9b1da97`](https://github.com/libretro/gpsp/commit/9b1da97) and [`ca24b56`](https://github.com/libretro/gpsp/commit/ca24b56). States from older builds still load.

Names starting with `hb_` or `HB_`, and the words `hanbang` and `한방`, in the patched code (and the `hb` in the version string `6d362f6-hb7`) are only our marker for "changed here". The comments inside the patched code are in Korean and carry the same marker. We left all of it as it is so that patches, binaries and scripts stay consistent.

### How it was checked

- **hb7 (base `6d362f6`)**, 2026-12-29
  - Two RG35XX Pro over Wi-Fi: a FireRed trade over the wireless link, this time with the netplay guest as the leader in the game. Both entered the Trade Center, the trade went through and both games returned to the list afterwards. This trade was made with a build that lacked one part of `0008`, the cache flush for the division routines. The file in the release has it.
  - Six complete FireRed trades between two copies of the core on a Mac: hb7 with hb7, hb7 with hb6 either way round, 20 to 60 ms of delay, and 20 to 300 ms with half-second stalls. Every trade was saved, with no communication error and no dropped packet.
  - The Pokémon games on our list with random buttons, 2,904 frames each on an RG35XX Pro: the picture is the same as with hb6 in every frame.
- **hb6 (base `6d362f6`)**, 2026-12-25
  - Two RG DS Plus over Wi-Fi: Pokémon Ruby ↔ Sapphire over the link cable (`mul_poke`). Sapphire sat in the trade room for about five minutes while Ruby kept walking around: no link error, and the trade that followed went through to the end.
  - Two RG35XX Pro over Wi-Fi: Pokémon FireRed (leader) ↔ LeafGreen over the wireless link. More than 100 seconds in the trade room at 0.983× real time, then one full trade on both devices.
  - A build with the same two fixes started 307 GBA games on an RG DS Plus, Éclat Pourpre among them.
- **hb5 (base `6d362f6`)**, whose wireless code is the same as in hb6
  - Two RG35XX Pro over Wi-Fi (2026-12-25): Pokémon FireRed (leader) ↔ LeafGreen. The group showed up, both players entered the Trade Center, and one full trade completed. While linked for 60 seconds, game time ran at 0.985× real time (59.1 fps) on both devices.
  - Closing the game on one device while linked: the other device did not hang. It showed the game's own communication error screen and went back to the game.
- **The previous build (hb4, base `5819380`)**, whose queue and wait code is the same as in this build
  - Two RG35XX Pro (KNULLI, home Wi-Fi netplay): FireRed ↔ LeafGreen, Direct Corner → Trade Center.
    - Standing in the trade room for 60 s, the game clock advanced 59.1 s on both devices (old-base v3: 59.15 s).
    - One trade then went through to the end. During the 45 s of the trade the game ran at 0.916 of real time (old-base v3: 0.917; the save sync at the end of a trade is part of the game).
  - Two RG DS Plus: a Ruby ↔ Sapphire link-cable trade (`mul_poke`) and a FireRed ↔ LeafGreen wireless trade both went through to the end, and reading the saves afterwards showed the Pokémon had swapped. 0 communication errors.
- **Measured on the old base (`4caf7a1`)**, with the same RFU code:
  - Two RetroArch 1.22.2 instances in a virtual machine, joined over 127.0.0.1 netplay (`tc netem`: 20–80 ms in one direction plus 1% loss):
    - Jittery battle, 155 s: leader held back for 3.4 / 5.1 s → 2.2 / 1.2 s, stalled frames 335 / 414 → 182 / 127, guest queue average 5.7 / 6.0 → 0.8 (before → after v3).
    - Clean-connection trade room: the two queues together 4.5 → 1.2 frames (about 55 ms less delay), guest receive calls per frame 606 → 8.
    - Jittery trades and battles lasting over 7 minutes: 0 communication errors. Solo play matches stock and v2 frame by frame in screen fingerprint, save and play time (3300 frames).
  - One representative run on two devices: sitting in the trade room for 60 s ran at 59.1 frames per second with 0 gaps over 33 ms, and then went through to the end of the trade, which showed up in both saves.
- Limits: the jitter tests ran in a virtual machine, and the Pokémon ROMs were Korean versions (FireRed, LeafGreen, Ruby, Sapphire).

## Core options

These patches add no options. The gpSP options that matter here are:

| Option | Value | Meaning |
|---|---|---|
| `gpsp_serial` | `rfu` | Emulate the GBA Wireless Adapter (set per game, see below). Our fixes live in this mode. |
| `gpsp_serial` | `mul_poke`, `mul_aw1`, `mul_aw2` | Upstream's link-cable modes (Pokémon Gen 3, Advance Wars 1 and 2). We changed one thing in `mul_poke` (`0004`). |
| `gpsp_serial` | `auto` (default) | Upstream picks a mode from the game. We still set `rfu` per game for the wireless games. |
| `gpsp_bios` | `official` | Use the official GBA BIOS. This is what the tests were run with. |

## Install on KNULLI

This is how we set it up on the RG35XX Pro. Adjust paths and names if your setup differs.

1. **Core file.** Put `gpsp_libretro.so` in `/userdata/system/hanbang_cores/` (default path used by the prebuilt files) on the SD card.
   The read-only root's `/usr/lib/libretro/gpsp_libretro.so` is made a symlink to this file (`mount -o remount,rw /`, then `ln -sfn`, then save with `knulli-save-overlay`).
   To replace the core, upload the new file next to the old one while no game is running, check its md5, then `mv` it into place.
2. **Per-game config lines** in `/userdata/system/knulli.conf`. Only games that use wireless trading run on gpSP. All other GBA games keep their usual core.
   ```
   gba["<ROM file name>.zip"].core=gpsp
   gba["<ROM file name>.zip"].retroarchcore.gpsp_serial=rfu
   ```
   KNULLI takes per-game core options as `retroarchcore.<option name>` keys (the device's launch log shows `retroarchcore.gpsp_serial = rfu`).
   The core option is `gpsp_serial = "rfu"` (emulate the Wireless Adapter), and the tests were run with the official BIOS (`gpsp_bios = "official"`).
3. **Update both devices to this build together.** Mixed pairs still connect over the wireless link, but the gain is much bigger when both run v3. The cable modes (`mul_*`) are missing from the old builds, so both devices need this build for them.
4. **Helper scripts** from this repository's [`knulli-scripts/`](../../knulli-scripts/) folder. Copy them to `/userdata/system/claude/` (default path used by the prebuilt files), except for the hook:
   - [`nds_save_sync.sh`](../../knulli-scripts/nds_save_sync.sh) is the ES game start / stop hook, and it goes to `/userdata/system/scripts/nds_save_sync.sh` (default path used by the prebuilt files). It launches the script below for each game.
   - [`netplay_sram_flush.py`](../../knulli-scripts/netplay_sram_flush.py) writes the save to the card every 10 seconds, because RetroArch turns off SRAM autosave when netplay starts. gpSP is an "each player keeps their own save" core for both the host and the guest.
   - [`hb_joinask.py`](../../knulli-scripts/hb_joinask.py) is the prompt that asks "play together / play alone" when a room for the same game is open (or for a paired set such as FireRed / LeafGreen / Emerald).
5. Trades follow the games' normal flow: the Direct Corner, the Trade Center, the Union Room and so on. The game decides who leads and who is in the group.

### Other devices and operating systems

- This `.so` is for **aarch64 Linux only** (it uses glibc symbol versions up to GLIBC_2.17). On anything else, rebuild from the patches. A macOS arm64 interpreter build was made for test tooling.
- The cache sync in 0001 is switched on only for `ARM64_ARCH` on Linux and has no effect on other platforms.
- You need a frontend that supports RetroArch's **netpacket interface**. Testing was done with RetroArch 1.22.2.
- The save format is unchanged. Saving or loading a state during netplay can break the link.
- Our fixes are for the **Wireless Adapter link**. The cable modes are upstream's and cover only Pokémon Gen 3 and Advance Wars. For other GBA link-cable games, use the [`gba-mgba-dual`](../gba-mgba-dual/) core.
- Remaining limits (not fixed):
  - The 4–6 second slowdown at the end of a trade, while the two games wait for each other at every save block, comes from the game's own design.
  - After a jittery stretch, the leader-side queue (about 11 frames on average, 0.18 seconds) stays. Shrinking it would mean dropping or merging game packets, which is the same kind of thing that caused the original communication error, so it was left alone.
  - A stall that lasts longer than 1.2 seconds can still cause a communication error.

## Build from source

This is exactly how the installed file was built: on a Mac (arm64) with zig 0.15.2, targeting aarch64 Linux with glibc 2.17. The make values are the same as libretro's usual build: `platform=unix CPU_ARCH=arm64 HAVE_DYNAREC=1 MMAP_JIT_CACHE=1`.

Save the commands as a file, for example `build.sh`, and run it with `sh build.sh`. It stops at the first command that fails, so nothing is built when a patch doesn't apply.

```sh
set -e        # stop at the first command that fails

# the patches (this repository)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/gba-gpsp-rfu"

# upstream at the base commit
git clone https://github.com/libretro/gpsp.git
cd gpsp
git checkout 6d362f608b1ea758062c8a0720f921946229ecf6

# (a) apply the patches one by one, in order
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1
# (b) or apply the single combined patch instead (never both)
# git apply "$CORE/patches/all-in-one/gpsp-rfu-hb7-vs-6d362f6.patch"

# wrap zig as the C compiler (the path must not contain spaces)
printf '#!/bin/sh\nexec zig cc -target aarch64-linux-gnu.2.17 "$@"\n' > /tmp/zcc
printf '#!/bin/sh\nexec zig c++ -target aarch64-linux-gnu.2.17 "$@"\n' > /tmp/zcxx
chmod +x /tmp/zcc /tmp/zcxx

make -j8 platform=unix CPU_ARCH=arm64 HAVE_DYNAREC=1 MMAP_JIT_CACHE=1 CC=/tmp/zcc CXX=/tmp/zcxx \
  SHARED="-shared -s -Wl,--version-script=link.T" GIT_VERSION='"6d362f6-hb7"'
# result: ./gpsp_libretro.so  (dynarec included, stripped)
```

- Building with gcc on aarch64 Linux works too (leave out `CC` and `CXX`), but the bytes will differ, and a gcc build on this base has not been tried.
- Use `git apply`. `0005` and the combined patch hold a binary diff (`bios/open_gba_bios.bin`), which plain `patch` skips.
- The Android (arm64) interpreter build was only made on the old base (`4caf7a1`). That binary is not in this folder.

### Reproducibility

- The upstream tree hash of `6d362f6` is `13b67727c4b099e0edd4559ef215894088081894`.
- `git apply` in order and `git apply` with the combined patch produce the same tree, `5b81181d52de2a4ea7fdf2900119856400b4d7d1`, where `rfu.c` has the md5 `92d03ba316c4cdc5c8bd6effabd66a62`.
- Building with the commands above in two separate working folders gave two **byte-identical** `.so` files (sha256 `c0fbbf0c…`), and that is the file installed on the devices.
- Start from a clean folder. `make clean` without the options above leaves some of the object files behind, and they then end up in the next build.
- A different zig version (0.17, for example) produces different bytes.
- The patches and notes for the previous base (`5819380`) are in the repository at the release tag `2026.11.24.2`, and those for the older base (`4caf7a1`) at `2026.11.18`.

## Patches

Apply them in this order. `patches/series` lists the same order. To apply everything at once, use only `patches/all-in-one/gpsp-rfu-hb7-vs-6d362f6.patch` (using it together with the individual patches would apply the changes twice).

Base: libretro/gpsp commit `6d362f608b1ea758062c8a0720f921946229ecf6` (2026-12-14), tree hash `13b67727c4b099e0edd4559ef215894088081894`. Upstream already has the RFU emulation (`rfu.c`) and a netpacket mode. These patches harden it.

| Order | File | What it does |
|---|---|---|
| 1 | [`0001-arm64-linux-cache-sync.patch`](patches/0001-arm64-linux-cache-sync.patch) | arm64 Linux cache sync |
| 2 | [`0002-rfu-wifi-netplay-robustness-v3.patch`](patches/0002-rfu-wifi-netplay-robustness-v3.patch) | Survive Wi-Fi latency and bursts, wait and poll less (the old v2 + v3) |
| 3 | [`0003-rfu-bounds-and-disconnect-hb5.patch`](patches/0003-rfu-bounds-and-disconnect-hb5.patch) | Upstream's safety fixes and disconnect cleanup, adapted to our queues |
| 4 | [`0004-serial-poke-slave-queue-hb6.patch`](patches/0004-serial-poke-slave-queue-hb6.patch) | Link-cable mode for Pokémon Gen 3: no link error while waiting in the trade room |
| 5 | [`0005-bios-restore-r3-after-swi-hb6.patch`](patches/0005-bios-restore-r3-after-swi-hb6.patch) | Open BIOS: restore `r3` after every call (takes back upstream `21aa8dd`) |
| 6 | [`0006-sound-do-not-hang-if-a-timer-overflows-in-each-cycle.patch`](patches/0006-sound-do-not-hang-if-a-timer-overflows-in-each-cycle.patch) | Sound: no hang when a timer overflows in every cycle (upstream `e887ade`) |
| 7 | [`0007-rfu-remember-the-host-while-connecting.patch`](patches/0007-rfu-remember-the-host-while-connecting.patch) | Wireless: know which device was asked while connecting (repairs `0002`) |
| 8 | [`0008-states-and-code-cache-from-upstream.patch`](patches/0008-states-and-code-cache-from-upstream.patch) | States go on exactly, all DMA channels are checked, cache flush for the division routines (upstream) |

- The file in the release has all eight patches (md5 `ada70d26af12f6f32edf6d2b30e9d7cf`).
- Each patch header says what was changed and why.

## Upstream status

Checked on 2026-12-25, on libretro/gpsp `master` (which is this build's base, `6d362f6`):

- Upstream has fixed three of the bugs we had listed (`1694cae`, `e6ea218`):
  - a guest packet was copied without a length check;
  - the four-entry queue dropped packets that arrived in a burst (it is a 32-entry ring now);
  - the link stayed up when a peer vanished without a word.
- Still there:
  - Packets from a device that isn't the current peer are accepted. The sender check was split out and sent as [libretro/gpsp#294](https://github.com/libretro/gpsp/pull/294); the pull request itself was closed, and upstream put the check in with its own commit on 2026-12-25, [`d3f32e4`](https://github.com/libretro/gpsp/commit/d3f32e4). Our `0002` carries the same check until we move to a newer base.
  - `NET_RFU_DISCONNECT` still erases packets the game hasn't read yet.
  - The time limits are still the game's own values, so Wi-Fi delay is easily mistaken for lost radio signal.
- The link-cable pacing (`0004`) was sent as [libretro/gpsp#314](https://github.com/libretro/gpsp/pull/314); that one was closed too, and upstream added the change on 2026-12-25 with its own commit, [`2fa6a6b`](https://github.com/libretro/gpsp/commit/2fa6a6bd), together with a regression test. The open BIOS fix (`0005`) has not been sent.
- Our 1.2 s time-out and the queue-length hint in the fourth ACK slot are tuned to the Wi-Fi we tested on and touch the protocol, so they were not sent.

## License

- **GPL-2.0-or-later**, the same as upstream gpSP (libretro's version). The upstream file headers say version 2 of the License or, at your option, any later version, and the repository's `COPYING` is the text of GPL version 2 (copy: [`LICENSES/gpsp_COPYING`](../../LICENSES/gpsp_COPYING)). These patches are published under the same terms.
- If you distribute the core (`.so`), the upstream commit plus these patches are the corresponding source. Keep the copyright notices in the upstream file headers as they are.
