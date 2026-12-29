<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# FBNeo — leaner netplay states and a fixed input table

> A byte-patched FBNeo libretro core: smaller, steadier Taito F3 netplay states, and a corrected player-2 input table for one arcade game.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-fbneo-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | |
|---|---|
| Core file | `fbneo_libretro.so`, 77,036,704 bytes, aarch64 Linux (in the release zip `arcade-fbneo-linux-aarch64.zip`) |
| Version | Version string `v1.0.0.03 74a979724`, unchanged from the stock core (only 9 bytes differ). The stock core `fa5feb62b5d8c4f9a71786bc649409cd` was patched in two steps, via `9e31af9441611566af6d61cee10a1e7b`, into this file (internal build name: "FBNeo c942499f") |
| md5 | `c942499fc72a61400d4e6a486841fb37`<br>sha256 `49dba24f3742618a8849deffd1ced19f6f4706154dc7df3fce837b54eb1f4d0b` |
| Upstream | [libretro/FBNeo](https://github.com/libretro/FBNeo) at commit `74a9797` ("(libretro) update files", 2025-03-01); the same commit also exists in [finalburnneo/FBNeo](https://github.com/finalburnneo/FBNeo), where the drivers live. Full hash: `74a979724da9a3c4c8986076123c3293861614c5` |
| License | FBNeo non-commercial license. Free to use, but you may not sell it. See [License](#license) |
| Tested on | Anbernic RG35XX Pro (H700, aarch64, 1 GB RAM) · KNULLI · RetroArch 1.22 |

> **Unofficial modified build.** Please do not ask the FBNeo developers about problems with this build. No ROMs, BIOS files or saves are included in this repository; use only ROMs you own.

## What it does

FBNeo is the all-in-one arcade core in RetroArch. We did not rebuild it: we changed 9 bytes in the stock binary that came with the device, to fix two problems.

- **Taito F3 netplay drifted apart, and it was heavy.** In netplay the host sends its state to the guest. The small save chip that holds a game's settings and high scores (the EEPROM) was not part of that state, so the two sides disagreed and the picture and progress soon diverged. The state itself was also needlessly big (4.8 MB, because it included 4 MB of DSP delay memory that FBNeo's F3 emulation never uses), and since rewind copies a state every frame, the host needed about 710 MB of RAM (measured in a virtual machine), which is a lot for a handheld with 1 GB. On top of that, a coin could vanish or shift after a rewind, or when a guest loaded the host's state.
- **Player 2's up and down did nothing in one arcade game** (`grainbow`). Up (jump) and down (crouch) for player 2 never worked, because the game's input table pointed other buttons at the same bits.

The changes are so small that the "patches" are two Python scripts instead of source patches.

## What we changed

The stock core came with the device image: md5 `fa5feb62b5d8c4f9a71786bc649409cd`, version string `v1.0.0.03 74a979724`, built with GCC `Ubuntu/Linaro 7.5.0`. We did not build it, and we could not find out which build server or command produced it. **So the byte patches fit only this exact file.**

The order is: stock core `fa5feb62` → step 1, `patch_fbneo.py` → `9e31af94` → step 2, `patch_grainbow.py` → **`c942499f`**. File offsets below are counted from 0.

1. **`eeprom`: the EEPROM travels with the netplay state** (`patch_fbneo.py`; one instruction at file offset `0x158ce60`, and the byte that actually changes is `0x158ce62`). `EEPROMScan` added `eeprom_data` (the 1,024 bytes of EEPROM) to the state only in the run-ahead context (`ACB_RUNAHEAD`, bit 7). The patch changes `tbnz w24,#7` to `tbnz w24,#9`, which moves it to the netplay-state context (`ACB_NET_OPT`, bit 9). On a device that does not use run-ahead, the regular state layout stays the same. **This affects every FBNeo game that uses an EEPROM**, not only F3.
2. **`dram`: leave out 4 MB nobody uses** (`patch_fbneo.py`; file offset `0x2743940`, 2 bytes). The Taito F3 `DrvScan` saved "All Ram" from the start up to `TaitoRamEnd`, which includes the 4 MB `TaitoES5510DRAM` delay memory. FBNeo's ES5510 does not run the DSP, so that memory is never used. `ldr x6,[x4,#2632]` becomes `ldr x6,[x4,#4560]`, so the length now ends where `TaitoES5510DRAM` starts. The state shrinks from 4,825,160 to 631,880 bytes. **This also changes the layout of regular F3 save states**: old F3 states cannot be loaded.
3. **`coin`: level instead of edge** (`patch_fbneo.py`; file offset `0x2742f0c`, 4 bytes). F3 `DrvFrame` counts a coin only if it was not pressed in the previous frame, using `previous_coin`, a static variable that is not part of the state. After a rewind, or when a guest loaded the host's state, coins could vanish or shift. `ldrb w17,[x9,#48]` becomes `mov w17,#0`, so the previous value always reads 0 and the signal stays on as long as the button is held, the way MAME's F3 driver works.
4. **`grainbow`: the input table** (`patch_grainbow.py`; file offsets `0x29c768` and `0x29c9a8`, 1 byte each). In `GrainbowInputList` (`d_legionna.cpp`), `P3 Start` and `P4 Start` pointed at the same bits as `P2 Up` and `P2 Down` (`DrvJoy1+8` and `DrvJoy1+9`). The table's two relocation addends change from `DrvJoy1+8` and `DrvJoy1+9` to `DrvJoy3+8` and `DrvJoy3+9` (`f8` to `d8`, `f9` to `d9`). Those are the real START3 and START4 bits: `0x0100` and `0x0200` of the system port at `0x10074c`, which are `DrvJoy3` bits 8 and 9.

Both scripts have safety checks. `patch_fbneo.py` writes only if the input file's md5 is `fa5feb62b5d8c4f9a71786bc649409cd` and each spot to change holds the expected old value. `patch_grainbow.py` writes only if it finds the input table and it resolves to exactly one match. Otherwise nothing is written.

### Results

| What | Result |
|---|---|
| Running the scripts in order | The stock core `fa5feb62` becomes `9e31af9441611566af6d61cee10a1e7b` and then **`c942499fc72a61400d4e6a486841fb37`**, exactly, and that is byte-for-byte the file installed on the devices (rechecked 2026-10-29). |
| F3 netplay (two RetroArch 1.22.2 instances connected in a virtual machine, comparing the state CRC every frame) | Stock core: the EEPROM is not in the state, so the guest diverges. `eeprom` alone: diverges because of the coins. **All three fixes: no game-state divergence over 3,500+ frames** (only the sound chip differed). State 4,825,160 to 631,880 bytes, host memory about 710 MB to about 200 MB, one state save 1.08 ms to 0.13 ms (in the virtual machine). |
| Settings used with it | Per-game `netplay_input_latency_frames_min=2` and `netplay_input_latency_frames_range=2` (input latency 2 / 2); the number of rewinds dropped by 44~61%. |
| A Taito game that is not F3 | The game state did not diverge on the stock core either (only values inside the sound chip differed), so it is outside the scope of these patches. |
| Two real devices | One representative F3 game: coins and screens matched, 54 fps (the same as playing alone), host RAM about 330 MB (2026-10-25). The build with the input-table fix was installed on both devices and checked on one of them (2026-10-26). |
| Input-table fix | In the service-menu input test screen, the stock core lit the `P-2 UP` cell for P3 START and the `P-2 DOWN` cell for P4 START; the fixed core lights the ST3 and ST4 cells. In a 40-frame input test, the screen-change score for player 2 up / down went from 0 (stock core) to 1221 / 1671 (fixed core). Nine other games showed identical screen and state hashes. |

### Known limits

- The `eeprom` fix **overwrites the guest's EEPROM (settings and high scores) with the host's.** When the game ends, the host's values can get saved on the guest's device. We used a hook that restores the guest's `.nv` and `.fs` save files after play (see [Companion scripts](#companion-scripts)).
- The `coin` fix changes how the coin signal works. We confirmed that the credit count matches on both devices, but there is no record of checking that one press gives exactly one credit.
- After the `dram` fix, **old F3 state files cannot be loaded** (before installing, we confirmed there were 0 F3 save-state files on both devices).
- The input-table fix does not make that game a three-player game. The original is a two-player game, and P3 and P4 START only show up in the service-menu input test.
- This is a prebuilt file that was patched, not a source rebuild. If you build from source, use [`patches/fixes/0003-taito-f3-netplay-state.patch`](patches/fixes/0003-taito-f3-netplay-state.patch) for `dram` and `coin`: that patch is compiled and tested. The other source changes under [Build from source](#build-from-source) mean the same as our byte patches, but we have not compiled them ourselves.

## Source patch: faster Hyperstone games

This one is separate from the byte-patched core above and has nothing to do with netplay. Korean puzzle and spot-the-difference boards from the late 1990s use a Hyperstone E1-32 CPU with an 8051 and a QS1000 for sound, and on a Cortex-A53 handheld they ran at half speed. [`0001-faster-hyperstone-mcs51-qs1000.patch`](patches/hyperstone/0001-faster-hyperstone-mcs51-qs1000.patch) applies to libretro/FBNeo at commit `a559778` and changes three things:

1. **CPU:** a second instruction loop for GCC and Clang, with the registers kept in locals and direct memory access. Anything unusual goes to the normal interpreter, and the loop stops before the end of a timeslice and before timer events, so interrupts arrive at the same cycle as before.
2. **8051:** timers are added up over several instructions and brought up to date when something needs them.
3. **QS1000:** runs of the same sample are mixed in one go.

Milliseconds per frame on an H700 at 1.5 GHz (16.7 is full speed), attract mode, both with the game's own "Speed Hacks" switch on where it has one:

| Set | Stock core of the device | With this patch |
|---|---|---|
| `candy` | 40.3 | 17.6 |
| `klondkp` | 41.9 | 13.0 |
| `ironfort` | 33.2 | 14.3 |
| `puzzlekg` | 30.9 | 17.1 |
| `hidctch2` | 29.1 | 13.1 |
| `nhidctch` | 29.0 | 12.7 |
| `hidnctch` | 28.5 | 13.8 |
| `landbrk` | 28.5 | 13.9 |
| `penfan` | 24.2 | 11.5 |
| `hidctch3` | 24.2 | 13.3 |

**How it was checked:** the same source was built with and without the patch, and 39 Hyperstone games were run for 1,200 frames with scripted input, with "Speed Hacks" on and off. Picture, sound and the save state at the end were identical in all 78 runs. So were 900 frames each of 132 other games that use the 8051 or its relatives. On the same computer the patched build needed 56% of the time.

```sh
git clone https://github.com/libretro/FBNeo && cd FBNeo && git checkout a559778bdc4566fe6fa6c27947a320200faf7778
git apply <this folder>/patches/hyperstone/0001-faster-hyperstone-mcs51-qs1000.patch
cd src/burner/libretro && make generate-files && make platform=unix CC=aarch64-linux-gnu-gcc CXX=aarch64-linux-gnu-g++ -j8
```

- With Clang, add `-mllvm -enable-tail-merge=0 -mllvm -tail-dup-indirect-size=400 -mllvm -tail-dup-pred-size=40000 -mllvm -tail-dup-succ-size=40000 -mllvm -simplifycfg-sink-common=0` for `cpu/e132xs/e132xs.o`. Otherwise it folds all the jumps into one and part of the gain is lost.
- There is no ready-made file for this patch in the releases. We have not sent it upstream: the maintainers prefer to keep speed work for small boards in separate builds.

**A second patch**, [`0002-hyperstone-copy-loops-powerdown-masked-writes.patch`](patches/hyperstone/0002-hyperstone-copy-loops-powerdown-masked-writes.patch), goes on top of it. Apply it after `0001`.

- The compiler of these games turned every copy, fill and sprite row into a loop of three or four instructions. The interpreter now recognizes those loops and does as many whole rounds as fit into the time slice at once. Registers, flags, memory and cycles end up the same.
- Limenko games put the CPU to sleep when they have nothing to do. That was ignored, so the emulator kept running their empty loop.
- Eolith games write sprites through a "skip this pixel" bit, and every pixel went through a driver function. It is now done where the pixel is written.

**A third patch**, [`0003-hyperstone-sprite-loop-crazywar-video-writes.patch`](patches/hyperstone/0003-hyperstone-sprite-loop-crazywar-video-writes.patch), does the same for the sprite loop of `klondkp` and for the way `crazywar` writes to its screen. The table shows all three together.

| Set | With `0001` | With all three |
|---|---|---|
| `ironfort` | 22.2 | 14.2 |
| `sb2003` | 22.5 | 12.4 |
| `legendoh` | 17.9 | 13.7 |
| `candy` | 18.4 | 9.0 |
| `puzzlekg` | 16.1 | 7.1 |
| `landbrk` | 16.3 | 9.1 |
| `nhidctch` | 13.2 | 8.1 |
| `penfan` | 11.3 | 7.8 |
| `klondkp` | 13.6 | 4.6 |
| `crazywar` | 10.8 | 5.8 |

(ms per frame, scripted input, so the numbers differ from the table above.)

## Source patch: faster Jaleco MS32, Namco NA/NB and Taito TC0480SCP games

A second, independent speed patch for the same source, [`0001-faster-ymf271-m37710-tc0480scp-namco.patch`](patches/speed/0001-faster-ymf271-m37710-tc0480scp-namco.patch). Nothing here skips work the game can notice; it only stops doing the same thing twice:

1. **YMF271 (MS32, SPI):** the mix buffer for a whole second was cleared every frame. Now only the part that is about to be used is cleared.
2. **M37710 (Namco NA-1, NB-1/2, System 11 and 22 sound CPU):** nine timers were counted down after every instruction. Clocks are now added up and taken off when the next timer is due or when something reads them. The interrupt check no longer walks all lines when nothing can fire.
3. **Namco NB-1/2 and NA-1 layers:** lines without a sprite of the priority being drawn and fully transparent tiles are skipped, fully opaque tiles are copied in one go.
4. **TC0480SCP (Taito):** each background layer keeps its drawn tilemap, and only tiles that changed are drawn again.

Milliseconds per frame on an H700 at 1.5 GHz (16.7 is full speed), the heavier of attract mode and play:

| Set | Hardware | Stock core of the device | With this patch |
|---|---|---|---|
| `gratia` | Jaleco MS32 | 33.7 | 11.0 |
| `akiss` | Jaleco MS32 | 33.1 | 11.0 |
| `hayaosi3` | Jaleco MS32 | 35.6 | 12.5 |
| `machbrkr` | Namco NB-2 | 32.6 | 19.9 |
| `ptblank` | Namco NB-1 | 28.6 | 18.4 |
| `gslugrsj` | Namco NB-1 | 27.1 | 16.6 |
| `exvania` | Namco NA-1 | 16.5 | 10.6 |
| `opwolf3` | Taito Slapshot | 16.1 | 9.5 |
| `slapshotj` | Taito Slapshot | 16.8 | 9.7 |

**How it was checked:** built with and without the patch (with the random seed fixed, because the core seeds itself from the clock and two runs of the same build already differ), every MS32, SPI, NA-1, NB-1/2 and TC0480SCP game in our set was run for 2,400 frames with scripted input. Picture and sound were identical in every game. Save states were identical too, except in games with a clock chip, where two runs of the unpatched core differ in the same place.

```sh
git apply <this folder>/patches/speed/0001-faster-ymf271-m37710-tc0480scp-namco.patch
```

Made against libretro/FBNeo `a559778`, and it applies with or without the Hyperstone patch. On an older tree the M37710 part may need `m37710.cpp` and `m37710.h` from that commit first. Like that one, it is not in the releases as a ready-made file and has not been sent upstream.

## Source patch: Taito F3, Kaneko, Sega System 24/32, Namco C45/C169, and games that only wait

Ten more speed patches for the same source, in [`patches/speed/`](patches/speed/) (`0002` to `0011`). Apply them in order after `0001`. As above, nothing the game can notice is skipped.

| Patch | What it does |
|---|---|
| `0002` | Namco C169 rotating layer: the drawn map is kept in 16x16 blocks, so rotated reads stay close together in memory. Empty tiles are skipped. |
| `0003` | Taito F3 video: keeps the drawn tilemaps and redraws only tiles that changed, clears only the rows that were used, and mixes the layers of a scanline 16 pixels at a time (NEON). |
| `0004` | Kaneko 16-bit boards and Super Nova: faster sprite drawing and layer mixing. |
| `0005` | Sega System 24 and 32: a faster way from tilemap to layer, and tilemap rows without anything visible are skipped. |
| `0006` | Namco C45 road, zoomed sprites that are partly off the screen, whole-bitmap copies, hidden rows in one Pac-Man board. |
| `0007` | Two games that wait for the next frame in a loop the speed hack did not know. |
| `0008`, `0011` | 68000: recognizes loops that only wait for an interrupt and skips to it. Any access to a chip, or any write that changes memory, ends the skip. Instruction fetches remember the memory page they came from. |
| `0009` | The same idea for the M37710 sound CPU (Namco). |
| `0010` | SH-2: a wait loop that counts up while it waits. The counter ends up at the value it would have had. |

Milliseconds per frame on an H700 at 1.5 GHz (16.7 is full speed), 2,200 frames with scripted input. The first column is the official prebuilt core of about the same date, the second our build with every patch in this folder:

| Set | Hardware | Official core | With all patches |
|---|---|---|---|
| `gunlock` | Taito F3 | 21.8 | 11.6 |
| `bublbob2` | Taito F3 | 20.4 | 13.3 |
| `commandw` | Taito F3 | 20.1 | 13.5 |
| `spcinv95` | Taito F3 | 21.0 | 11.0 |
| `elvactrj` | Taito F3 | 18.7 | 9.3 |
| `ridingf` | Taito F3 | 21.1 | 15.0 |
| `vblokbrka` | Kaneko Super Nova | 28.7 | 8.3 |
| `wcvol95` | Data East DECO 156 | 22.5 | 6.5 |
| `sws97` | Namco NB-1 | 15.1 | 10.2 |
| `outfxiesj` | Namco NB-2 | 20.1 | 14.5 |
| `luckywld` | Namco System 2 | 24.2 | 12.2 |
| `hotrod` | Sega System 24 | 13.3 | 8.9 |
| `harddunk` | Sega System 32 | 21.2 | 15.4 |
| `sonic` | Sega System 32 | 15.9 | 11.1 |

**How it was checked:** 265 games that use the changed code were run before and after with the same input, and picture and sound were compared frame by frame. All were the same except for three (`livequiz`, `sbubsm`, `slipstrm`), and those three also differ by a frame or two between two runs of the unpatched core.

## Source patch: Sega System 16/18, X-Board, Y-Board, and Metro, Turbo, M-92, Raiden II, DECO MLC, Konami, Seibu SPI, Taito

Four more patches in [`patches/speed/`](patches/speed/), `0012` to `0015`. Apply them after `0011`.

| Patch | What it does |
|---|---|
| `0012` | Sega: tilemap lines are drawn in runs instead of pixel by pixel, zoomed sprites walk the pixels on the screen instead of those in ROM, and the palette is worked out again only for colors that changed. On the Y-Board, the sound CPU runs only when something can hear it, and a context switch of the 68000 copies less. |
| `0013` | Metro (`i4x00`), Turbo, Irem M-92, the Konami `K056832` tilemaps, Raiden II and Data East MLC: tiles are drawn in runs, empty lines are skipped, and the MLC looks only at the sprites that can be on the line. |
| `0014` | Seibu SPI: the two Korean sets `viprp1k` and `ejanhs` wait in a loop at an address of their own, so the "nothing to do" shortcut never worked for them. |
| `0015` | Taito `TC0100SCN` and `TC0480SCP` tilemaps (F2, Z, Ninja Warriors, Galactic Storm, Gunbuster): lines are drawn in runs, and empty rows and characters are skipped. Also the rotating layer of Namco NB-2 (`outfxies`). |

| Set | Hardware | Core that came with the device | With all patches |
|---|---|---|---|
| `cotton` | Sega System 16B | 14.8 | 8.6 |
| `mwalk` | Sega System 18 | 13.5 | 9.1 |
| `ddcrew1` | Sega System 18 | 14.9 | 9.0 |
| `pdrift` | Sega Y-Board | 14.2 | 12.0 |
| `gprider` | Sega X-Board | 11.7 | 9.7 |
| `turbo` | Sega Turbo | 14.5 | 9.5 |
| `pangpoms` | Metro | 11.3 | 6.8 |
| `hyprduel` | Metro | 14.3 | 8.1 |
| `kaiteids` | Irem M-92 | 13.2 | 10.2 |
| `xexex` | Konami | 10.4 | 7.3 |
| `raiden2` | Raiden II | 10.7 | 7.8 |
| `galastrm` | Taito, TC0480SCP + TC0100SCN | 28.4 | 8.9 |
| `gunbustr` | Taito, TC0480SCP | 17.5 | 8.5 |
| `ninjaw` | Taito, TC0100SCN x3 | 16.5 | 6.3 |
| `orunners` | Sega Multi 32 | 33.0 | 13.3 |
| `harddunk` | Sega Multi 32 | 33.5 | 14.1 |
| `viprp1k` | Seibu SPI | 26.0 | 11.5 |
| `ejanhs` | Seibu SPI | 22.6 | 10.3 |
| `stadhr96` | Data East MLC | 17.6 | 14.3 |
| `outfxies` | Namco NB-2 | 14.2 | 12.3 |

**How it was checked:** every game we have on these boards was run before and after with the same input, and picture and sound were compared frame by frame. `slipstrm` was the only one that differed, and it also differs between two runs of the same core.

One more, `0016`, goes on top of `0015`. It keeps the tilemap layers of Kaneko's Super Nova boards and redraws only what changed, copies the zoomed sprites of Seta 2 in runs, and keeps the registers of the ARM7 in locals. Average milliseconds per frame, before and after this patch alone: `crysking` 26.5 and 14.8 over the first 700 frames, `sengekis` 16.9 and 14.0, `mj4simai` 11.4 and 10.5.

## Source patch: nineteen fixes

In [`patches/fixes/`](patches/fixes/). Apply them after the speed patches, in order: `0007` touches some of the same files.

| Patch | What it fixes |
|---|---|
| `0001-finalgdr-backup-ram.patch` | `finalgdr`: the battery-backed memory is now saved. Without it every start showed "BACKUP DATA EMPTY" and waited for a button. |
| `0002-short-coin-pulse.patch` | **Holding the coin button a little too long** (not sent upstream). On a real machine the coin closes its switch only for a moment. About 290 games in our set take a longer signal for a jammed coin: they ignore it, or stop with "COIN ERROR", when you hold the button for 0.3 to 0.7 seconds. The button now counts as pressed for 6 frames at most, until you let go. `ironfort` is left alone: it runs so slowly that it can miss a signal that short. The frame counter is part of rewind and netplay states. |
| `0003-taito-f3-netplay-state.patch` | Taito F3: the source version of the `dram` and `coin` fixes above. The 4 MB delay memory stays out of the state, and the previous coin value goes into it. |
| `0004-bikkuric-dip-b-default.patch` | `bikkuric`: a DIP switch bank had no default, so the game always started in its hopper test. |
| `0005-dealer-coin-buttons-nvram.patch` | `dealer`: the coin was read from the wrong port, the NVRAM was never loaded, and the Play, Draw, Stand and Cancel buttons were missing. The game could not be started or played at all. |
| `0006-crashes-eaglshot-neogeo-mahjong-hcrash-irq.patch` | `eaglshot` crashed on aarch64 and the text of `gdfs` was garbled, both because a power of two was rounded wrong. Four Neo Geo mahjong games crashed at start because their DIP list did not match their input list. `hcrash` ignored coins during the driving demo. |
| `0007-savestates-restore-correctly.patch` | **Save states that came back wrong.** See below. |
| `0008-limenko-sprite-clip.patch` | Limenko games: sprites at the lower edge were written past the end of the bitmap. |
| `0009-savestates-missing-chip-scans.patch` | **More save states**: sound chips, a palette and EEPROMs that were not in the state. See below. |
| `0010-psikyo4-sound-upstream-f3b0a88d.patch` | **No sound at all in the Hot Gimmick games** (`hotgmck`, `hotgmcki`, `hotgmck3`, `hotgm4ev`, `hgkairak`) on sources from 2026-12-25. This is the fix FBNeo made itself, [f3b0a88](https://github.com/finalburnneo/FBNeo/commit/f3b0a88d6ec1c8e33af5ba9761fccf7676da33f1): the area that the driver sets aside for a speed hack covered the timer registers of the CPU. Skip it on sources from 2026-12-27 or later. |
| `0011-cbombers-freeze-not-on-a-button.patch` | `cbombers`: the test input "Freeze" sat on the A button. |
| `0012-crashes-quizmoon-totcarn-rand-in-netplay.patch` | `quizmoon` and `totcarn` crashed after a minute or so of play: one picked a random color outside of the palette, the other read past the end of its graphics. `blackt96`, `alibaba` and `kingball` fed `rand()` to the game, so two devices in netplay could drift apart. They use the synchronized random numbers now. |
| `0013-savestates-nine-more-drivers.patch` | **Nine more drivers whose save states came back wrong**, among them `excelsr` (wrong colors), `drgnmst` and `tomagic` (wrong sound), and the second Y8950 chip of `cybertnk`. |
| `0014-system-multi32-one-screen-per-player.patch` | **Sega System Multi 32 over netplay** (`orunners`, `scross`, `titlef`, `harddunk`). These cabinets have two monitors. The new option "Shown Screens" shows only the left or only the right one, with the sound of that side. In netplay the game runs as the two-player cabinet by itself, so set the guest to "Right" and both players have their own full screen. Sprites of the hidden screen are not drawn. `titlef` also got the button that starts a match between two players. |
| `0015-savestates-rotary-trackball-dial-pokey-aoh.patch` | **Rotary joysticks, trackballs and dials** turned to a wrong direction after loading a state (`midres`, `poundfor`, `darkplnt`, Ikari Warriors, Heavy Barrel, Jackal and others). `aoh` played wrong voices. Games with a POKEY chip whose driver gives it no clock (`atetris`, `missile`, `foodf`, `cloak`, Gauntlet) got other random numbers after loading, so in netplay the two sides could drift apart. |
| `0016-netplay-frames-replayed-exactly.patch` | **Netplay that drifts apart.** When a guess about the other player's buttons was wrong, netplay goes back a few frames and runs them again. In 98 of the first 300 multi-player games we tested, the second run did not end up where the first one would have. See below. |
| `0017-load-states-written-in-netplay.patch` | **A state saved during netplay, loaded later in a normal game** (or the other way round). With `0016` those two kinds of state have different sizes, and FBNeo always read them in the layout of the moment: `altbeast`, `metlclsh` and `pbobble` closed the emulator, `skykid` and `elim2` showed a broken picture. The core now finds the layout by the size. A state that fits neither is refused with a line in the log. |
| `0018-cps3-join-in-progress-raiden2-palette.patch` | **Joining a CPS-3 game that is already running** (`sfiii3`, `jojo` and the other four). The guest saw broken characters until the next scene, up to 50 seconds later. The characters that the game unpacks into graphics memory were not unpacked again after loading a state. This also works when the host had loaded a saved state before the guest came in, if that state was made with this patch. `r2dx` kept old colors after loading. |
| `0019-netplay-frames-replayed-exactly-2.patch` | **More netplay that drifts apart or flickers**, on top of `0016`. See below. |
| `0020-ganbare-medal-hopper.patch` | `ganbare`: asking for your medals back stopped the game with "HOPPER JAM ERROR", because no medal ever passed the sensor. The hopper is emulated now and the game pays out. |

Six frames is a tested number. We ran about 2,200 games with it, each with a single coin at eight different moments. With 12 frames `btoads`, `lordgun`, `sbubsm` and `popper` still refuse the coin, with exactly 8 `hoccer` and `mirax` do, and in MAME 2003-Plus `mario` and `vssoccer` already do at 10.

**Save states (`0007`).** Loading a state right after starting a game, or from a different scene, gave a broken picture, wrong or missing sound, or a hang in about 90 of our games (`xevious`, `galaga`, `jdreddp`, `f1gp2`, `gstrik2` and `slapshot` among them). Most drivers were missing a variable, a sample bank or a volume in their state, and some sound chips lost the values they get at power-on. To find these we ran every game twice in separate processes, loaded the same state into both, and compared picture and sound frame by frame. We also compared the memory of the two processes variable by variable. States of these games made before the patch have a different size and will not load.

**More save states (`0009`).** The same comparison again, this time loading the state right after the game was started, the way a frontend does when it starts a game from a saved state. We ran the 1,739 games that we play with this core. Fixed: no sound after loading (`btoads`, `macrossp`, `quizmoon`, `freekick`, `futspy`, `congo`, `timber` and others), a black picture (`bygone`), missing sprites (`megablst`), and games that went on differently (`asurabld`, `asurabus`). Nine drivers also left their EEPROM out of the netplay state. States of these games made before the patch will not load.

**Netplay (`0016`).** We ran each game twice from the same state: once straight through, and once the way netplay does it, going back six frames every eight and running them again with other buttons in between. Then we compared the two states byte by byte. They differed for a few reasons:

- **Sound chips that render at their own rate** (`K054539`, `ES5505`/`ES5506`, `C140`, `C352`, `QS1000`, `RF5C68`, the Yamaha FM chips and others) keep a few samples for the next frame. Those were cleared on every load, or not saved, so the chip played another number of samples and its position in the sound moved. This is most of the list: Taito F3, Konami from *Mystic Warriors* on, Namco NB-1/NB-2, Sega System 32.
- **CPU cycles that carry over to the next frame** (IGS PGM, `snowbro3`, `darius`).
- **Values that remember the last frame's buttons**: coin switches, the 4-way joystick filter, the counter for a rotary joystick, the blinking of the gun crosshair.
- **The clock** of the golf games and of `opwolf3`.
- **The watchdog counter** in 37 drivers. It restarts the machine when a game hangs. Frames that ran again counted twice, so a game could restart itself while it was booting. We noticed it in `landmakr`.
- **Saving that changed the game.** `fball` went back to sound bank 0 whenever a state was made, and netplay makes one every frame. `honeydol`, `kyros` and `sstingry` did not save their sound chips at all.
- **A typo in `fm.c`.** `if ((OPN->type = TYPE_YM2612) || ...)` in the envelope code was meant to be a comparison. After the first SSG-EG note had been released, every YM2203 and YM2610 was treated as a YM2612 until the game was closed. This one is not only about netplay.

We ran 1,135 multi-player games this way, once from the tenth second on and once from the first half second on, while the games were still booting. The pictures a player sees were the same in all of them, except in the six CPS-3 games, where some pixels are one color step off for a few frames. The states were the same too, apart from a few bytes in five games that were still booting (`p47acesa`, `sranger`, `darius`, `syvalion`, `pipibibs`).

**More netplay (`0019`).** RetroArch turns the video and the sound off while it runs frames again, and our first test did not. With both off, a few dozen games showed one wrong picture after a wrong guess, although the game itself went on correctly: whatever a driver prepares while it draws was missing for the next frame. Fixed: the palette of the Toaplan games (`batsugun`, `dogyuun`, `bbakraid` and others), the sprite lists of Cave and Psikyo, sprite trails on Taito F3 (`ridingf`), sprites left over from another frame in `toobin`, the stars of `galaga` and of the Galaxian boards (`uniwars`), `vindictr`, `deroon` and `bowlrama`. The random numbers that drivers feed to a game are part of the netplay state now, as are trackballs, dials and the gear lever. On Sega System 16B a background that was not needed for a while could come back with old tiles, also without netplay. Later we compared the sound as well. The SNK 6502 boards (`vanguard`, `fantasyu`), the ADPCM of the Seibu sound board, `suna8`, `pleiads` and the uPD7759 went on with other sound after joining, and in `trvmstr` the game itself could go another way because the coin switch of the last frame was not in the state. `galastrm`, `tsamurai`, `safarir`, `nitedrvr`, `llander` and `kaitei` are fixed too.

Longer runs of up to 2,700 pictures turned up a few more. `sfposeid` finds its collisions while it draws, and it compared the last row and column of a sprite with what an earlier frame had left there. `hydra` keeps its sprites in a buffer that is not redrawn every frame and was not in the state. In the games with a rotary joystick that use the 68000 boards of Alpha Denshi and SNK (`timesold`, `searchar`), every load stopped a player who was still turning. The speech of `berzerk` and `frenzy` is complete in the state now as well.

Joining while a game is still starting, or while its screen is switched off, showed another group:

- Sega System 16B, System 18, X Board and Y Board games kept the last picture on the screen while the game had the display switched off, and after a rewind the two sides could keep different ones (`passsht`, `cltchitr`, `goldnaxe`, `bullet`, `mvp`). The screen is black then, as on the hardware. `f1gp2` had the same problem.
- `gforce2` showed pieces of an earlier frame in the top rows.
- System 24 games write to the first two tracks of their floppy while they start. Those tracks are in the state now, so a player can join `hotrod`, `crkdown` and `roughrac` at that point too.
- `grndtour` left the bottom rows of the picture undrawn.
- In the System Multi 32 games every player can look at their own half of the screen (`0014`). When the others left the session, the last player kept looking at the right half while the buttons moved the car on the left. The core shows the left half then.
- How long the buttons for the service menu had been held was not in the netplay state, so a rewind at that moment could open the menu on one side only.
- In `knckhead` a coin inserted 8 to 14 seconds after power-on left the game on a black screen for good, also when playing alone. It starts a sound before the sound data has arrived and then waits for it to end. Coins are ignored until the game is ready.

Games with a colored overlay on the monitor (`bzone`, `invaders` and others) also draw faster now. The overlay used to be mixed in pixel by pixel in every frame.

In the last run we joined 653 multi-player games 1,100 frames after power-on and compared the next 900 pictures. **They were the same in all 653.** About a hundred games still have a small difference in the sound of the frame that follows a wrong guess, usually below 2% of full volume.

On Taito F3 the size of the netplay state no longer changes when a game turns sprite trails on, because RetroArch cannot send a state that has grown. In the System Multi 32 games the state is the same again for two players who look at different screens.

Except for the sound chips of those three games, and the CPS-3 and Taito F3 drivers, the values are only added to the state that netplay and run-ahead use. **Save states you made before still load**, those of CPS-3 and Taito F3 too: the core knows the old layout. Use `0016` together with `0017`, which keeps the two kinds of state apart. Both sides of a netplay session need this patch.

```sh
git clone https://github.com/libretro/FBNeo && cd FBNeo && git checkout a559778bdc4566fe6fa6c27947a320200faf7778
for p in <this folder>/patches/hyperstone/*.patch <this folder>/patches/speed/*.patch <this folder>/patches/fixes/*.patch; do git apply "$p"; done
```

There is no ready-made file with these patches in the releases. They are only here. We sent some of them to FBNeo on 2026-12-27 and closed those pull requests again: they were too many at once and not checked well enough for a project that has to maintain them. Please report problems with these patches here, not to the FBNeo team. One known gap: `0006` stops the crash of the Neo Geo mahjong games, but their DIP switch list still does not match the hardware.

## Core options

None added or changed. The per-game RetroArch settings we used with it are in step 4 of the install notes below.

## Install on KNULLI

Download `arcade-fbneo-linux-aarch64.zip` from the [latest release](https://github.com/Squirbie/handheld-link-cores/releases/latest) and unzip it. This is how we installed it:

1. **Where the file goes:** `/userdata/system/hanbang_cores/fbneo_libretro.so` (default path used by the prebuilt files), on the SD card. The file RetroArch looks for, `/usr/lib/libretro/fbneo_libretro.so`, is a **symlink** to it. The reasons the core lives on the SD card, and why that folder must not be deleted, are the same as in the [MAME folder](../arcade-mame2003-plus/README.md#install-on-knulli).
2. **Swapping the file:** only while no game is running (EmulationStation's local web API reports `runningGame` as "NO GAME"). Copy the new file over as `fbneo_libretro.so.hbnew`, check the md5, then `chmod 755`, `mv -f` and `sync`. We kept the stock file on the device as `fbneo_libretro.so.old_<first 8 digits of its md5>`.
3. **Both devices must run the same file.** The F3 state size changes, so if only one side is patched, the guest cannot join or drifts.
4. **Per-game settings** (`knulli.conf`): for the three Taito games we tested (two F3 games and one 8-bit board) we added two lines: `arcade["<ROM name>.zip"].retroarch.netplay_input_latency_frames_min=2` and `arcade["<ROM name>.zip"].retroarch.netplay_input_latency_frames_range=2`.
5. **Protect the guest's saves:** because of the `eeprom` fix, the guest's EEPROM and NVRAM get the host's values, so install the hook script as well (see [Companion scripts](#companion-scripts)).
6. **Check:** the md5. To roll back, put the saved file back.

### Other devices and systems

- **`patch_fbneo.py` fits only the stock core `fa5feb62b5d8c4f9a71786bc649409cd`.** Other FBNeo builds (a different version, compiler or RetroArch build server) have different offsets and the script stops. Please do not force the values. `patch_grainbow.py` finds the input table by itself, so it may work on other aarch64 FBNeo builds with the same structure, but we only confirmed it on this build.
- The file is for aarch64 Linux only (glibc 2.17 or newer is enough). For other CPUs or operating systems, build the source for that device.
- We only tested with the same file on both devices. Because of `dram`, the F3 state layout differs from upstream's.
- Because of `eeprom`, **the guest's save files get overwritten with the host's values.** If every player has to keep their own saves on their own handheld, you need the hook (or something that does the same job).
- `eeprom` affects every FBNeo game that uses an EEPROM (1 KB more goes into the state), while `dram` and `coin` only affect Taito F3. Neo Geo does not call `EEPROMScan` and is not F3, so by our analysis the changed code does not run for it (we did not test Neo Geo games separately).
- The devices also carry a second, newer FBNeo core under another name, built from source with the patches described above.

### Companion scripts

Both are in [`knulli-scripts/`](../../knulli-scripts/).

- [`nds_save_sync.sh`](../../knulli-scripts/nds_save_sync.sh) is the game start / stop hook. Its section 23 (protecting the `.nv` and `.fs` files of an FBNeo netplay guest) is the partner of the `eeprom` fix. Install the hook as `/userdata/system/scripts/nds_save_sync.sh` (default path used by the prebuilt files) and the other scripts in `/userdata/system/claude/` (default path used by the prebuilt files).
- [`netplay_sram_flush.py`](../../knulli-scripts/netplay_sram_flush.py) writes in-game saves to a file right away during netplay (the hook passes the guest marker on to this file).

## Build from source

There is nothing to compile. The shipped file is the stock binary with 9 bytes changed, so the "patches" are two Python scripts. You only need Python 3 (run with `python3 -I`).

```sh
python3 -I patches/patch_fbneo.py    <stock fbneo_libretro.so, md5 fa5feb62b5d8c4f9a71786bc649409cd>  step1.so            # md5 9e31af9441611566af6d61cee10a1e7b
python3 -I patches/patch_grainbow.py step1.so                                                          fbneo_libretro.so   # md5 c942499fc72a61400d4e6a486841fb37
```

- `patch_fbneo.py` installs all three fixes (`eeprom`, `dram`, `coin`) at once. A third argument, a comma-separated choice from `eeprom,dram,coin`, installs only some of them.
- Both scripts write a new file; the input file is left untouched.
- The stock core `fa5feb62` is the prebuilt file from the device image. We do not know which build server or command produced it, which is why the byte patches fit only this exact file.

### Source-level equivalents (for reference)

If a byte patch is not possible for your build, these source changes mean the same thing. The paths were checked against upstream `master` on 2026-10-29. For `dram` and `coin`, use the tested patch [`patches/fixes/0003-taito-f3-netplay-state.patch`](patches/fixes/0003-taito-f3-netplay-state.patch) instead; we have not compiled the other changes ourselves.

- `src/burn/drv/pst90s/d_legionna.cpp`: in `GrainbowInputList`, point `P3 Start` and `P4 Start` at `DrvJoy3 + 8` and `DrvJoy3 + 9`.
- `src/burn/devices/eeprom.cpp`: in `EEPROMScan`, scan `eeprom_data` not only for `ACB_RUNAHEAD` but also for `ACB_NET_OPT` (our binary patch swaps the first for the second).
- `src/burn/drv/taito/d_taitof3.cpp`: in `DrvScan`, leave the `TaitoES5510DRAM` block out of the "All Ram" length, and either put `previous_coin` into the state (`SCAN_VAR`) or stop using it, as we did.

## Patches

Run them in the order of [`patches/series`](patches/series). The header comments inside the scripts are in Korean.

| Order | File | What it does |
|---|---|---|
| 1 | `patches/patch_fbneo.py` | Byte-patches three spots in the stock core (`eeprom`, `dram`, `coin`; 7 bytes). Refuses to write unless the input file's md5 is `fa5feb62b5d8c4f9a71786bc649409cd` and every spot holds the expected old value. Result md5: `9e31af9441611566af6d61cee10a1e7b`. |
| 2 | `patches/patch_grainbow.py` | Finds the `GrainbowInputList` table by itself and changes two relocation addends (`DrvJoy1+8` and `DrvJoy1+9` to `DrvJoy3+8` and `DrvJoy3+9`; 2 bytes). Refuses to write unless exactly one table is found. Result md5: `c942499fc72a61400d4e6a486841fb37`. |

### What is verified, and what is not

- **Verified:** running the two scripts in order on the stock core gives a file that is byte-identical to the one on the devices. On 2026-10-29 all four issues were still present on upstream `master`; for the state today see [Upstream status](#upstream-status). The commit hash is the same in both repositories, libretro/FBNeo and finalburnneo/FBNeo (checked through their APIs on 2026-10-29). The evidence for the input-table fix is the service-menu test screen and the 40-frame input test.
- **Not verified:** where the stock core came from (build server, command line); rebuilding this exact file from source (the newer core with the source patches is built and tested); whether one press of the `coin` fix gives exactly one credit; and F3 netplay with only `dram` or only `coin` installed (we did try `eeprom` alone, `eeprom` plus `dram`, and all three).

## Upstream status

Checked against upstream (libretro/FBNeo at `a559778`) on 2026-12-25: **two of the four issues are fixed there.**

| Fix | On upstream |
|---|---|
| Input table (`grainbow`) | **Fixed.** We sent it as [#2845](https://github.com/finalburnneo/FBNeo/pull/2845), merged on 2026-10-29. |
| `eeprom` | **Fixed** by the maintainers in November 2026: `EEPROMScan` now scans `eeprom_data` for `ACB_NET_OPT` as well. |
| `dram` | The "All Ram" range in F3 `DrvScan` still runs from `TaitoRamStart` to `TaitoRamEnd`, ES5510 DRAM included. |
| `coin` | `previous_coin` is still a `static UINT8` outside the state and is not saved with `SCAN_VAR`. |

- **The two that are left concern F3 netplay only.** Since 2026-12-27 there is a source version of both: [`patches/fixes/0003-taito-f3-netplay-state.patch`](patches/fixes/0003-taito-f3-netplay-state.patch). The `coin` part is in [FBNeo PR 3000](https://github.com/finalburnneo/FBNeo/pull/3000); `dram` has not been sent.

## License

FBNeo is under the **FBNeo non-commercial license** (upstream `src/license.txt`; this repository keeps a copy at [`LICENSES/FBNeo_src_license.txt`](../../LICENSES/FBNeo_src_license.txt)). The scripts and the patched core follow the same terms. In short:

- You may not sell, lease or rent it, or use it to make money, in source or binary form. **Selling a device or memory card with this core on it is not allowed either.**
- Changes to the source must be made public. The scripts here and the description above are our changes.
- When you distribute it, you must include the full license text verbatim. This repository keeps a copy in `LICENSES/`, so ship that along with any binary you pass on.
- You may not distribute it with ROM images unless you have the right to distribute them. You may not ask for donations to support work on a project that uses the FBNeo source.
- The original Final Burn terms (non-commercial, keep the copyright notices, publish the source or link to it) and MAME's license (for the parts that use MAME code) apply as well.
- The scripts in this folder contain no FBNeo source, but the patched binary is a derivative of FBNeo and follows the terms above.
