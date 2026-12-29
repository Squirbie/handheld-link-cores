<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# blueMSX — saves that stick, disk swaps that work, netplay that stays in sync

> Three fixes for the libretro blueMSX core: in-game saves are written to disk, the next/previous-disk hotkey works under RetroArch 1.22, and save states are complete and byte-stable, so two devices stay in sync over netplay. Pad buttons can also press MSX keys.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/msx-bluemsx-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | |
|---|---|
| **Core file** | `bluemsx_libretro.so` — aarch64 Linux, 1,786,904 bytes (in the release zip, not stored in git) |
| **Version** | `git 572c918-hbnp4` |
| **md5** | `47c877919f206a46722e843a366414c4` |
| **Upstream** | [libretro/blueMSX-libretro](https://github.com/libretro/blueMSX-libretro) @ [`572c918`](https://github.com/libretro/blueMSX-libretro/commit/572c91856a5288b7433c619af651e31f00f3ce7e) ("Merge pull request #182 from jfroco/master", 2024-12-04). This is the same commit as the stock core KNULLI ships, which reports `git-572c918`. |
| **License** | Per file: BSD-style for blueMSX's own files, plus some GPL, ZLIB and freeware files (see upstream `license.txt` and the License section below) |
| **Tested on** | Anbernic RG35XX Pro · KNULLI · RetroArch 1.22.2 (the only environment checked) |

## What it does

The libretro port of blueMSX (MSX and MSX2) had three problems on a handheld. This build fixes all three.

1. **In-game saves are kept.** When you quit, the cartridge's battery SRAM and flash were never written to a file, so saves inside Koei titles and similar games were gone after a restart.
2. **The disk-swap hotkey works.** In multi-disk games, RetroArch 1.22's "next/previous disk" did nothing.
3. **Two devices stay in step during netplay.** Saving and loading states mishandled timers, the board, the floppy head and sound-chip state, so the scenes on the two devices drifted apart.

**New in hbnp2 (2026-12-27).** Loading a state could freeze a game for good (Quarth and Aleste on MSX2, for example). That was a bug in our own patch 03, so please replace an older copy of this core. The same update repairs six cartridge types that came back wrong after a load.

**New in hbnp3 (2026-12-27).** Many MSX games ask for a key before they start ("HIT SPACE KEY", "1 or 2 players"), and a handheld has no keyboard. You can now put an MSX key on any pad button with a core option. One of the keys is an on-screen keyboard, for games that ask for a name or a letter (hbnp4). Nothing changes until you set one; see [Core options](#core-options).

### Good to know

- Both devices need the **same core, BIOS, ROM database and settings**. For example, if a 60 Hz setting exists on only one device, the other runs at 50 Hz.
- Remaining risks:
  - On MSX2, the first 1 or 2 video frames after a load look different (cosmetic only).
  - The *contents* of cartridge save memory (SRAM), flash and disks are not part of the state.
  - CMOS is taken from the host, so the guest's `MSX2.cmos` is also written with the host's values.
  - Keyboard input from key files (`.keys`) may not reach the core during netplay (judged from the source; unconfirmed). Keys set with the core options are part of the pad input, so netplay carries them.
  - A few rare sound states are still not fixed: VLM5030, Majutsushi, turboR PCM and the printer DAC.
- The netplay host uses about 217 MB of memory, the same as before.

## What we changed

1. **Write SRAM and flash on unload, and fix the disk tray (patch 01, `libretro.c`).**
   - `retro_unload_game` never tore the board down, so the mappers' `destroy` callbacks (which call `sramSave()`) never ran. It now calls `boardInfo.destroy()`, so battery SRAM and flash (Koei titles, ASCII8/16 SRAM, MegaFlashROM and others) are written to the save folder. Upstream's latest master has no such call either (checked 2026-10-29).
   - `get_eject_state()` always reports "open". RetroArch 1.22 doesn't change the disk index while the tray is closed, so a single press of the hotkey did nothing. This is a workaround for the handheld setup.
2. **Load saved flash (patch 02, `AmdFlash.c` and `MegaromCartridge.c`).**
   - At startup the saved `.sram` is now read *after* the ROM is copied. That code had been disabled with `#if 0`, so the flash saved last time was overwritten by the empty area inside the ROM.
   - `MegaFlashRomSccPlus` allocates 2 MB of flash when the ROM is larger than 1 MB (for Korean-converted games on Yamanooto-style flash cartridges).
3. **hbnp1: state fixes for netplay and rewind (patch 03).** It touches 158 files, with about 750 lines added and 180 removed. Of those, 153 spots are `malloc` changed to `calloc` (uninitialized memory used to end up in the state); the rest add state items, clean up timers and so on.
   - Game progress drifted apart because:
     1. `retro_unserialize` loaded the device state but did not clear the timers, so timers from the pre-load timeline fired at the wrong time. (blueMSX's own rewind calls `boardTimerCleanup` first.)
     2. The board's pending-interrupt slot and its 64-bit time were not restored.
     3. Timers whose time had passed but had not fired yet were dropped on load. (The sound mixer's timer could stop forever.)
     4. The floppy controller WD2793 saved `diskTracks[0]` but read `diskTracks0`, so the head position always came back as 0. This is why the RAM of M.U.L.E. drifted. **It is still in upstream's latest master (checked 2026-10-29).**
     5. The RTC mode and CMOS contents were missing from the state.
   - State bytes and sound were not stable because:
     6. Garbage got into the state: file-name fields, 4-byte alignment padding, the machine name, uninitialized memory (about 150 `malloc` spots and the C++ sound-chip objects), and a "saved at" timestamp stored in every state (it differed per device and per second). For the C++ objects, a **new file, `Src/Libretro/HbZeroNew.cpp`** (included in the patch), makes the global `operator new` return zero-filled memory. This is a blunt workaround that only works inside this core; for upstream, clearing the members in the constructors is the right fix.
     7. Sound-side fields were missing from the state: the mixer (time, pending samples, timer), DAC and key click, SCC, the MSX-AUDIO resampling position, the OPL noise generator (rand), the floppy sound motor, and the MSX-MUSIC feedback and output filter.
   - Safety:
     8. The 2 MB state buffer size was not checked when saving (an MSX2 state is 1.76 MB, so there is little headroom).
     9. The in-memory zip file-count limit was 64; beyond that, device state was silently dropped.
   - States made with the previous core still load in the new core.
4. **hbnp2: loading a state no longer freezes or loses the save area (patch 04).**
   - **Freeze (our own bug in patch 03).** While a state is loaded, devices also hand in timers that ended long ago. One of those could sort behind the end of the timer list, and the loop looking for its place never stopped. Loading a state from the menu, joining a netplay room and every rollback could hit it.
   - **PAC save cartridge.** After a load with the save area closed, the cartridge was taken out of its slot, so the game could no longer open it and later saves were lost.
   - **MegaFlashROM SCC larger than 512 KB** (Rune Master 3). Only the lower part of the bank number was saved, so the wrong part of the ROM was in place after a load. The flash chip's "identify" mode is saved now, too.
   - **ASCII8 SRAM and Koei cartridges.** A state made while the save area was open came back read-only. Upstream fixed this in [#210](https://github.com/libretro/blueMSX-libretro/pull/210); the change is the same.
   - **SCC+ sound cartridge.** The sound mode and the bank came back wrong. (Game Master 2 is fixed by patch 06; what patch 04 does for it was not enough.)
   - **Two baseball games with recorded voices** (Moero!! Nettou Yakyuu '88 and Play Ball). Where the voice was in its recording is saved now. Play Ball asks the cartridge whether the voice has finished, so the game itself could drift apart.
   - **Disc menu.** A disc number outside the list is refused instead of being read past the end of the list. This is a part of upstream's [`4f74bf2`](https://github.com/libretro/blueMSX-libretro/commit/4f74bf2).

5. **hbnp3: MSX keys on pad buttons (patch 05, `libretro.c` and `libretro_core_options.h`).**
   - Sixteen options, one per button, choose the key that the button presses. The key replaces the joystick button, so A and B still work as triggers unless you change them. Only the first player's pad has them.
   - `bluemsx_boot_key` holds CTRL or SHIFT for the first ten seconds after power-on or reset. Some disk games need this: holding CTRL turns off the second drive and frees memory.
   - With the default values the core behaves the same as hbnp2: 56 games gave the same picture and sound on all 3,000 frames, and states load in both directions.

6. **hbnp4: on-screen keyboard and two cartridge fixes (patch 06).**
   - A button set to `KEYBOARD` opens an MSX keyboard at the bottom of the picture. The D-pad moves, A presses the key, B closes it. SHIFT, CTRL, GRAPH and CODE stay down until the next key. The game keeps running behind it. The keyboard is part of the state, so it works over netplay.
   - **Game Master 2.** After a load the save area sat in the wrong 8 KB page. Each page is saved now. We have no game that uses this cartridge, so this was only checked by calling the mapper directly.
   - **MegaFlashROM SCC larger than 512 KB.** Switching between two banks exactly 512 KB apart kept the old one, because only the lower part of the number was compared.

**RetroArch 1.22.2's state check (verified from its source).** The host sends a CRC of the whole state buffer (2 MB). If the guest's first comparison fails, the guest turns the check off for the rest of the session; if the CRC arrives late, the guest asks for the whole state every time it mismatches. With the old core the state bytes always differed, so drift either could not be corrected or was re-synced over and over.

Names and comments containing `hb_` or `hanbang` only mark the places we changed; nothing was renamed.

### Test results of hbnp2

We ran 333 MSX and MSX2 games and disks headless. In each one we saved, played six frames, loaded and compared two frames with a run that never loaded anything, at 231 points spread over 3,000 frames.

| | hbnp1 | hbnp2 |
|---|---|---|
| Froze for good after a load | 17 | **0** |
| Same at all 231 points | 289 | **326** |

The same run with hbnp4 on 2026-12-28 gave the same numbers: no freeze, 326 of 333 the same.

In five of the other seven, the picture of a single frame differed while the machine state was the same. The last two are strategy games that format their save memory when they start for the first time, and cartridge save memory is not part of a state (see "Good to know").

We also repeated the rollback test of RetroArch netplay with 40 games, starting at frames 60, 1500 and 3000: after going back eight frames every 60 frames, the machine state was the same in all 40. States made with hbnp1 load in hbnp2 in all 333 games. On two RG35XX Pro, Quarth, Moero!! Nettou Yakyuu '88 and Rune Master 3 stayed in step over netplay, and Quarth, 1942, the baseball game and Valis II kept running after twelve saves and loads each.

### Test results of hbnp1 (development test bench)

A harness ran the core directly, without RetroArch, and recorded screen, sound, RAM and state fingerprints on every frame. It ran 8 games (Champion Pro Wrestling, Butamaru Pants, Rise Out, Brother Adventure, Arkanoid 2, Hole in One Special, M.U.L.E. (a disk game) and Rune Master 3) for 3,600 frames each. The runs included late joins (the guest receives the host's state), rewinds (guest-style and host-style), save then load, and a one-hour difference between the devices' clocks.

- **Before the fix:** the state bytes of the same scene differed, sound differed after joins and rewinds, and M.U.L.E.'s RAM kept drifting from frame 1,724 on.
- **After the fix:** the four MSX1 games match in screen, RAM, sound and state bytes. The four MSX2 games match in RAM and sound, and only the **first 1 or 2 video frames after a load** differ (putting the video buffer in the state would push it past 2 MB, so it is left out). The RTC time is taken from the host at join.
- **On two devices:** in one Champion Pro Wrestling netplay session the title and match screens matched, and there was no drift for 12 seconds, even past the state-check interval (600 frames). Other games were not tested on the devices one by one; only a representative session was checked.

## Core options

On top of the stock blueMSX options this build adds these. All of them are `none` by default.

| Option | Values |
|---|---|
| `bluemsx_key_up` `_down` `_left` `_right` `_a` `_b` `_x` `_y` `_start` `_select` `_l` `_r` `_l2` `_r2` `_l3` `_r3` | `none`, `KEYBOARD`, `F1`–`F5`, `ESC`, `TAB`, `STOP`, `CLS`, `SELECT`, `INS`, `DEL`, `BS`, `RETURN`, `SPACE`, `CTRL`, `SHIFT`, `GRAPH`, `CODE`, `CAPS`, `Up`, `Down`, `Left`, `Right`, `0`–`9`, `A`–`Z`, `Num 0`–`Num 9` |
| `bluemsx_boot_key` | `none`, `CTRL`, `SHIFT` |

This is what we use for every MSX game on KNULLI, in `knulli.conf` (the same lines with `msx2`):

```
msx1.retroarchcore.bluemsx_key_x=SPACE
msx1.retroarchcore.bluemsx_key_y=ESC
msx1.retroarchcore.bluemsx_key_start=RETURN
msx1.retroarchcore.bluemsx_key_select=KEYBOARD
msx1.retroarchcore.bluemsx_key_l=1
msx1.retroarchcore.bluemsx_key_r=2
msx1.retroarchcore.bluemsx_key_l2=F1
msx1.retroarchcore.bluemsx_key_r2=STOP
msx1.retroarchcore.bluemsx_key_l3=F2
msx1.retroarchcore.bluemsx_key_r3=F5
```

If you play over netplay, set the same values on both devices.

If you set one of these for a single game, also add a line for the whole system with `none` (for example `msx2.retroarchcore.bluemsx_key_a=none`). KNULLI does not put a per-game value back afterwards, so the next game would still have it. Over netplay that means two devices with different buttons, and the game drifts apart.

## Install on KNULLI

**Replace the stock core under its stock name.** Then every MSX game starts with this core, and you don't have to touch `.info` files, ES features or `knulli.conf`. Put the **same file** on both devices (if the versions differ, netplay drifts apart). Download `msx-bluemsx-linux-aarch64.zip` from the [latest release](https://github.com/Squirbie/handheld-link-cores/releases/latest), unzip it, and install with no game running.

**Before you start**

- The prebuilt `.so` is for **aarch64 Linux**: it requires glibc 2.33 or later (`libc` and `libm`) and a libstdc++ that provides `GLIBCXX_3.4.21`. For another CPU or OS, rebuild it from the patches.
- Only **KNULLI + RetroArch 1.22.2** has been checked.
- Before installing, compare the cores, RetroArch, BIOS, ROM database and `blueMSX.cfg` of the two devices, read-only. We compared 108 items and found 2 differences (a ROM missing on one device, and the CMOS file), then went ahead.
- Check the unzipped file: md5 as above, sha256 `adc4cb04157e646009d7a8eb895364a0c39398ac2d1b2526f3ffbe8aac6b6525`.

**Steps.** Copy the file into `/userdata/system/hanbang_cores/` (default path used by the prebuilt files) and point the stock name at it:

```sh
HB=/userdata/system/hanbang_cores/bluemsx_libretro.so
LINK=/usr/lib/libretro/bluemsx_libretro.so
mkdir -p /userdata/system/hanbang_cores
cat > $HB.hbnew < bluemsx_libretro.so          # check the md5 of the copied file before running the next line
chmod 755 $HB.hbnew
[ -L $LINK ] || cp -p $LINK $HB.old            # if it is a real file inside the overlay, keep the old core on the SD card
mv -f $HB.hbnew $HB
mount -o remount,rw /
ln -sfn $HB $LINK
knulli-save-overlay                             # keeps the symlink after a reboot
```

- **Undo:** put the old core you kept back in the same place and re-point the link (`ln -sfn …`).
- In-game saves end up as `<ROM name>.sram` in `/userdata/saves/msx1` and `/userdata/saves/msx2`.

## Build from source

Save the commands as a file, for example `build.sh`, and run it with `sh build.sh`. It stops at the first command that fails, so nothing is built when a patch doesn't apply.

```sh
set -e        # stop at the first command that fails

# the patches (this repository)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/msx-bluemsx"

# upstream at the base commit
git clone https://github.com/libretro/blueMSX-libretro.git
cd blueMSX-libretro
git checkout 572c91856a5288b7433c619af651e31f00f3ce7e

# apply the patches in order
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1

make -f Makefile.libretro platform=unix GIT_VERSION=" 572c918" -j2     # Debian 12 aarch64, gcc 12.2.0
# -> bluemsx_libretro.so
```

- The core reports `git`, this text and `-hbnp4` as its version (the patches add the last part). It must be the same on both devices.
- During development the same source was built in a VM (Debian 12 aarch64, gcc 12.2.0). Upstream's `Makefile.libretro` sets `CFLAGS` and `CXXFLAGS` with `:=` (`-std=gnu89`, `-std=gnu++98` and so on), so environment variables can't override them; if you need CPU flags, add them in that file. The VM build script is not in this repository, so the command above was put together from upstream's Makefile and may differ slightly from what was run.

## Patches

Apply the files in `patches/` **in number order**, one at a time, from the top of the source tree with `patch -p1`.

| Order | File | What it does |
|---|---|---|
| 1 | `01-sramflush-disk.patch` | Writes SRAM and flash when the content is unloaded; the disk tray always reports "open". |
| 2 | `02-flashsave.patch` | Loads saved flash after the ROM copy; 2 MB flash for large `MegaFlashRomSccPlus` ROMs. |
| 3 | `03-hbnp1-netplay-sync.patch` | Netplay and rewind state fixes (hbnp1). |
| 4 | `04-hbnp2-state-loading.patch` | No more freeze when loading a state; six cartridge types come back right (hbnp2). |
| 5 | `05-hbnp3-keys-on-buttons.patch` | MSX keys on pad buttons; a key held at power-on (hbnp3). |
| 6 | `06-hbnp4-on-screen-keyboard.patch` | An on-screen keyboard; Game Master 2 and 1 MB MegaFlashROM banks (hbnp4). |

- Patch 03 goes **on top of** 01 and 02. According to the development notes, applying 01, 02 and 03 to a clean `572c918` and building again gives the hbnp1 core.
- An earlier core was built from 01 and 02 with zig/clang; the same source built with gcc matched it in screen and RAM fingerprints over 8 games × 3,600 frames (only one frame of MSX2 first-frame sound differed). That is how the two builds were confirmed to be the same version.
- The three `#` lines at the top of `02-flashsave.patch` are a description header that `patch` ignores.
- On 2026-12-28 all six patches were applied in order to a clean `572c918` checkout, and the result was the same as the source this core was built from.

## Upstream status

- **Patch 04:** the PAC, MegaFlashROM SCC and SCC+ parts are sent as [#215](https://github.com/libretro/blueMSX-libretro/pull/215). ASCII8 SRAM and Koei are already fixed upstream ([#210](https://github.com/libretro/blueMSX-libretro/pull/210)). The freeze was only in our patch 03. The voice state of the two baseball games builds on the sample player code of patch 03, so it stays here.
- **Patches 01 and 03:** we sent parts A and B below as [#212](https://github.com/libretro/blueMSX-libretro/pull/212). Part B is in upstream as [`64b460c`](https://github.com/libretro/blueMSX-libretro/commit/64b460c). Part A had already been fixed there in [#209](https://github.com/libretro/blueMSX-libretro/pull/209), so the request was closed. Part C is still ours alone. The notes below are from 2026-10-29.

Worth sending, but not as one piece: patch 03 touches 158 files, which is hard to accept in one go, so it should go upstream in three parts.

- **A. Write battery-backed SRAM and flash when the content is unloaded** (patch 01). Neither upstream `572c918` nor master calls `boardInfo.destroy()` (checked 2026-10-29).
- **B. WD2793 saves `diskTracks[0]` but reads `diskTracks0`** (patch 03). Both versions are the same here (checked).
- **C. Make save states complete and byte-stable** (patch 03): timer, board and sound-chip state is missing or polluted, which breaks netplay and rewind.

Two things must change before sending: the "tray always open" change in patch 01 is a RetroArch 1.22 workaround and should be dropped, and `HbZeroNew.cpp` in patch 03 (a zero-filling global `operator new`) is our own workaround and should become clearing the members in the constructors. Draft title: "Save battery-backed SRAM/flash on unload, fix the WD2793 state tag typo, and make savestates complete and byte-stable". The English draft text is in [`../MANIFEST.misc.jsonl`](../MANIFEST.misc.jsonl) under `upstream_pr_candidate`.

## License

- The upstream blueMSX source tree has **different licenses per file** (upstream `license.txt`; a copy is in [`LICENSES/blueMSX-libretro_license.txt`](../../LICENSES/blueMSX-libretro_license.txt)): files by the blueMSX team carry BSD-style terms, `Fmopl`, `Ymdeltat` and the `OpenMsx*` / `R800Dasm` files that came from openMSX are GPL, `TinyXML` and `Unzip` are ZLIB, `V9938` is freeware, and the `Scale2x` family is BSD.
- The patches follow the **original terms of each file they change**. The combined binary contains GPL files, so we distribute it as a whole under the **GPL**. The headers that name a version say "version 2 … or (at your option) any later version"; the full text is in [`COPYING.GPL-2.0.txt`](COPYING.GPL-2.0.txt). The source is the upstream commit above plus these patches.
