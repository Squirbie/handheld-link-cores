<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# FBNeo — netplay that stays together, and faster on small handhelds

> The newer FBNeo core uses the `series-a559778` patch list. Two scripts change nine bytes of the stock core.

[![Download the new build](https://img.shields.io/badge/new%20build-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-fbneo2026-linux-aarch64.zip) &nbsp; [![Download the old build](https://img.shields.io/badge/old%20build-linux%20aarch64-6e7781?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-fbneo-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | New build | Old build |
|---|---|---|
| Core file | `fbneo2026_libretro.so`, 84,357,544 bytes | `fbneo_libretro.so`, 77,036,704 bytes |
| Release zip | `arcade-fbneo2026-linux-aarch64.zip` (with `fbneo2026_libretro.info`) | `arcade-fbneo-linux-aarch64.zip` |
| What it is | Built from source with the 62 patches listed in [`patches/series-a559778`](patches/series-a559778) | The stock core of the device with 9 bytes changed by two scripts ([`patches/series`](patches/series)) |
| Version shown | `v1.0.0.03 261225 GITa559778-hlc1` | `v1.0.0.03 74a979724`, the same as the stock core |
| md5 | `501db324df05f6f95fedcd8c8eb470f3` | `c942499fc72a61400d4e6a486841fb37` |
| sha256 | `37eaa8720fbf2e2b20f4a194aacfbe09495d0ecced93f20151597fbd82fd0b56` | `49dba24f3742618a8849deffd1ced19f6f4706154dc7df3fce837b54eb1f4d0b` |
| Upstream | [libretro/FBNeo](https://github.com/libretro/FBNeo) at `a559778` (2026-12-25), full hash `a559778bdc4566fe6fa6c27947a320200faf7778` | libretro/FBNeo at `74a9797` (2025-03-01), full hash `74a979724da9a3c4c8986076123c3293861614c5`. The same commit exists in [finalburnneo/FBNeo](https://github.com/finalburnneo/FBNeo), where the drivers live |
| Complete source | [`source-arcade-fbneo.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-arcade-fbneo.tar.xz) in the same release, with the 62 patches applied | The commit above and the two scripts in [`patches/`](patches/) |
| Needs | aarch64 Linux, glibc 2.17 or newer | aarch64 Linux, glibc 2.17 or newer |
| Tested on | Final file tested in a Linux VM and over netplay on two RG35XX Pro devices with KNULLI on 2026-12-31 (Gunbird 2) | Anbernic RG35XX Pro (H700, aarch64, 1 GB RAM) · KNULLI · RetroArch 1.22 |

Both are under the FBNeo non-commercial license. Free to use, but you may not sell them. See [License](#license).

> **Unofficial modified build.** Please do not ask the FBNeo developers about problems with this build. No ROMs, BIOS files or saves are included in this repository; use only ROMs you own.

## Which file do I use?

**Take the new build, `fbneo2026_libretro.so`, unless one of the points below applies to you.** It has all the netplay, save state and speed patches described on this page. The old one has only the four small fixes under [The old build: what we changed](#the-old-build-what-we-changed).

Stay with the old `fbneo_libretro.so` if

- **you have save states you still need.** The new build is based on a source that is 22 months newer, and many games store their state differently now. We tried 249 games with the build on our own handhelds in an earlier test. The states of the old core did not open in the new one in **174**, opened and went on the same in 66, and opened with a different picture in 9 (`ddayjlc`, `battlex`, `sraider` and `tsamurai` among them). A state that does not fit is refused, so nothing breaks, but you cannot continue from it. Finish those games on the old core first. Neo Geo games are the exception since `0024`: the states of the old core loaded in 138 of the 140 games we tried, all but `xenocrisisk` and `lhcdb`, and went on normally.
- **a game does not start any more.** FBNeo changes its ROM lists from time to time, so the new build can ask for a newer version of a zip that the old one accepts.

The two files have different names, so you can keep both and choose per game. Two things to know when you do:

- **Everybody in a netplay session needs the same file.** The two builds do not work together.
- Both cores call themselves "FinalBurn Neo", so RetroArch keeps their save states and per-game settings in the same place. When you save with one core, it replaces the state that the other one had in that slot.

The rest of this page first describes the old build, then the source patches that make up the new one.

## The old build: what it does

FBNeo is the all-in-one arcade core in RetroArch. For the old build we did not compile anything: we changed 9 bytes in the stock binary that came with the device, to fix two problems.

- **Taito F3 netplay drifted apart, and it was heavy.** In netplay the host sends its state to the guest. The small save chip that holds a game's settings and high scores (the EEPROM) was not part of that state, so the two sides disagreed and the picture and progress soon diverged. The state itself was also needlessly big (4.8 MB, because it included 4 MB of DSP delay memory that FBNeo's F3 emulation never uses), and since rewind copies a state every frame, the host needed about 710 MB of RAM (measured in a virtual machine), which is a lot for a handheld with 1 GB. On top of that, a coin could vanish or shift after a rewind, or when a guest loaded the host's state.
- **Player 2's up and down did nothing in one arcade game** (`grainbow`). Up (jump) and down (crouch) for player 2 never worked, because the game's input table pointed other buttons at the same bits.

The changes are so small that the "patches" are two Python scripts instead of source patches.

## The old build: what we changed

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
- The old build is a prebuilt file that was patched, not a source rebuild. If you build from source, use [`patches/fixes/0003-taito-f3-netplay-state.patch`](patches/fixes/0003-taito-f3-netplay-state.patch) for `dram` and `coin`: that patch is compiled and tested. The other source changes under [Build from source](#build-from-source) mean the same as our byte patches, but we have not compiled them ourselves.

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

To build with these patches, see [Build the new core](#build-the-new-core).

- With Clang, add `-mllvm -enable-tail-merge=0 -mllvm -tail-dup-indirect-size=400 -mllvm -tail-dup-pred-size=40000 -mllvm -tail-dup-succ-size=40000 -mllvm -simplifycfg-sink-common=0` for `cpu/e132xs/e132xs.o`. Otherwise it folds all the jumps into one and part of the gain is lost.
- It is in the new build. We have not sent it upstream: the maintainers prefer to keep speed work for small boards in separate builds.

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

Made against libretro/FBNeo `a559778`, and it applies with or without the Hyperstone patch. On an older tree the M37710 part may need `m37710.cpp` and `m37710.h` from that commit first. Like that one, it is in the new build and has not been sent upstream.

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

`0017` makes **large Neo Geo sets start faster**. Up to 64 MB of sprite data has to be turned into tiles when a game starts. That was done bit by bit on one core. It goes through a table now, and up to four cores share the work, the decryption of the later games included. On an RG35XX Pro, `kof2002` now shows its first frame 3.3 seconds after the core is opened, not 5.1, when the ROM is still in memory, and after 8.0 seconds, not 9.7, when it has to be read from the card. We ran the 144 Neo Geo games of ours that this core knows with and without the patch: the loaded data, the picture, the sound and the state are the same. `0017` touches files that the fixes below change too, so it comes after them.

`0018` makes **games with a lot of graphics start faster**. The function that unpacks graphics for most boards went one bit at a time; it takes a whole group of pixels now and shares large sets between the cores. The decryption of the Seibu SPI boards and the loop of the SSV boards got the same treatment. On an RG35XX Pro, from choosing the game in the menu to its first picture, before and after in seconds: `rdft` 9.4 and 6.8, `viprp1k` 9.1 and 6.6, `senkyu` 8.8 and 6.4, `kaiserkn` 9.6 and 6.9, `bloodwar` 9.2 and 6.0, `outfxiesj` 9.0 and 6.4. We measured that with our own build, which has the same patch.

`0019` is for **Konami games that scroll line by line**. When a layer has its own scroll value for every line, the chip emulation went through all tiles of the page once per line. It works out the visible part first now. A fight in `mtlchamp` ran at 29 fps on an RG35XX Pro on some stages and runs at 59 now. 14 games with this chip were compared over 5,000 frames each, and the picture and sound are the same.

`0020` is another step for the **Hyperstone games**. Function calls and returns, 64 bit shifts and a few more instructions stay in the fast path now, and idle loops no longer leave it. `sb2003` takes 29% less time per frame, `dynabomb` 26%, `klondkp` 21%, `aoh`, `crazywar`, `gstream`, `legendoh` and `pasha2` about 15%. The other 31 of the 39 games did not get slower. Picture, sound and save states are the same as before.

`0021` adds three loops of **Pasha Pasha 2** to the ones that run as a whole: waiting by counting, replacing a colour and copying bytes. While a new scene was prepared the game fell to 33 fps on an RG35XX Pro, now the lowest value is 43 and it is mostly 57 to 59. All 39 Hyperstone games were compared over 7,000 frames each, and nothing else changed.

## Source patches: fixes

Thirty-eight patches in [`patches/fixes/`](patches/fixes/). They touch some of the same files as the speed patches, so use the order in [`patches/series-a559778`](patches/series-a559778).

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
| `0021-states-coin-counter-sizes-cps3-transfer-list.patch` | **Three smaller things about netplay states.** The counter for a held coin button (`0002`) was cleared at the first frame, even when the state of the host had already arrived, so a guest who joined while the coin button was held could count one coin more. The sizes that `0017` remembers are forgotten when a game is closed. And on CPS-3 the list of character transfers in the state (`0018`) could keep entries that later ones had replaced. That one is only a precaution: in 12 minutes each of `sfiii` and `redearth` at most 1,559 of the 16,384 entries were needed, with or without the change. If the list ever fills up, there is a line in the log now. |
| `0022-makefile-links-with-lld.patch` | Not a fix for a game: the makefile spelled a linker option in a way that LLD, the linker of Clang and Zig, does not accept. |
| `0023-wrally2-one-screen-per-player.patch` | **World Rally 2** (`wrally2`), a twin cabinet with two monitors, got the same option "Shown Screens" as the games of `0014`. Set "Monitors" to "Two" first. Then "Left" or "Right" shows that screen alone, full size and with the sound of its side. Set the host to "Left" and the guest to "Right" in netplay. When the others have left, "Right" shows the left screen. |
| `0024-neogeo-load-states-of-2023-2025.patch` | **Neo Geo save states of an older FBNeo load again.** The YM2610 sound chip stores more values since then, so the new build refused every Neo Geo state of the old one. The missing values are now worked out from the registers of the chip. New states are still written the new way, so the old build cannot load those. It also takes off the 12 or 16 bytes that the coin-button wrapper on our own handhelds adds to a state, before it looks at the size. In ten quiz games and `cbombers`, a netplay state with those bytes has the length of a runahead state. Read as one, it crashed five of the six games we tried. You only meet this with a state from a device that has that wrapper. |
| `0025-aim-of-players-2-and-3.patch` | **The guns and dials of players 2 and 3 move with their own stick and d-pad.** In Lord of Gun, Beast Busters, Mechanized Attack, Revolution X and Arkanoid the core took the axis of that player for a second one, so it ended up on the right stick and the d-pad did nothing. |
| `0026-e-jan-high-school-older-states.patch` | **E-Jan High School loads states of older versions again.** `speed/0014` had added a value to them. |
| `0027-draw-only-what-a-state-changed.patch` | **Loading a state redraws only what changed.** Games on Metro, Rabbit, Namco System 2, Taito F3, TC0100SCN, Sega System 16, 18 and 32 boards drew their whole background again after every load. In netplay that happens each time a button of the other player comes late, so those frames were slow. Between two RK3568 handhelds, Blazing Tornado went from about 40 to 60 fps and Metal Hawk from about 51 to 60. The states stay the same size. |
| `0028-pad-2-where-players-take-turns.patch` | **Pad 2 works in games with one set of controls.** Many cabinets have one joystick and two players take turns on it, so pad 2 did nothing when it was the second player's turn. In 57 games pad 2 now counts as pad 1. In The Return of Ishtar, where two people play at one set of controls, it plays the right side. Start of pad 2 begins a game for two in Asteroids, and button 1 of the second player works in Dream Shopper. Both devices of a netplay game need the same version. |
| `0029-seibu-spi-states-without-the-second-copy.patch` | **States of the Seibu SPI games are almost half as big.** Raiden Fighters 1 and 2, Raiden Fighters Jet, Viper Phase 1, Senkyu and E Jan High School wrote 2 MB of sound data twice into every state, and netplay makes a state for every frame. It is 2.7 MB now instead of 4.8. The guest also had one byte of that data different from the host until frames were run again. States from older versions still load. Both devices of a netplay game need the same version. |
| `0030-three-more-games-go-on-the-same.patch` | 1945k III, Flagrall, The Pit and VS. Ice Climber go on exactly the same after a state was loaded. A sound chip bank and the place inside a sound sample were missing. |
| `0031-forgotten-worlds-buttons-apart.patch` | In Forgotten Worlds, "Rotate (digital)" and "No Attack" shared their buttons with turning left and right. They are on Y and X now. Eco Fighters gets "Rotate (digital)" on Y, too. Both devices of a netplay game need the same version. |
| `0032-filter-coefficients-same-bits.patch` | The sound filters gave slightly different numbers in two builds of the same source, because each compiler rounds in its own way. Those numbers are part of the state, so two devices with different builds sent whole states back and forth. It showed in `moomesa`, `metamrph`, `gijoe`, `xexex` and `xmen`. Now every build gets the same bits. |
| `0033-cycles-left-over-from-the-arrays.patch` | `horekid`, `amazon`, `redbaron` and a few more counted the cycles left over from a frame with the addresses of two arrays instead of the numbers in them. The result depended on the compiler, so two builds drifted apart. |
| `0034-invaders-no-pointers-in-states.patch` | States of `invaders`, `polaris` and other games on that driver held memory addresses. They are different every time a game starts, so two devices never had the same state, even with the same file. |
| `0035-maniach-sound-roms-from-0x4000.patch` | `maniach` had no sound at all. Its sound program is three ROMs, and the third one was loaded outside the memory of the sound CPU. |
| `0036-tetrisp2-black-screen-at-some-start-times.patch` | `tetrisp2` stayed on a black screen at about one start in sixteen. The protection bits are random and seeded with the clock, so at some start times the RAM test at power-on failed. All 72 start times we tried work now. |
| `0037-cbombers-sound-cpu-waits-for-the-ram-test.patch` | `cbombers` could lose all sound. At power-on the main CPU tests the RAM it shares with the sound CPU, and the sound CPU took the test values for commands and lost its place in the queue. It now starts with the first real command. |
| `0038-arcade-rewind-sound-and-boot-state.patch` | Restore missing audio history and boot state for `maniach`, `matmania`, `tetrisp2`, `cbombers` and `undrfire`. Normal saves also keep the data used for rollback. |

**Save compatibility after `0038`.** Update both devices together and keep copies of older saves. We loaded ten states from the preceding 61-patch build, covering normal and netplay states for the five games above. Missing audio samples cannot be recovered. Older builds may refuse the longer states. In a Linux VM we checked 110 save and restore cases and 15 simulated joins with rollback.

**Known limitation.** In separate `konamigt` tests on both the preceding and final Linux builds, two audio frames could differ immediately after a restore. The picture and final state matched.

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

Except for the sound chips of those three games, and the CPS-3 and Taito F3 drivers, the values are only added to the state that netplay and run-ahead use. **Save states made with the same FBNeo source (`a559778`) before `0016` still load**, those of CPS-3 and Taito F3 too: the core knows the old layout. States of the old build are another matter, see [Which file do I use?](#which-file-do-i-use). Use `0016` together with `0017`, which keeps the two kinds of state apart. Both sides of a netplay session need this patch.

All 62 patches are in the new build, `fbneo2026_libretro.so`. We sent some of them to FBNeo on 2026-12-27 and closed those pull requests again: they were too many at once and not checked well enough for a project that has to maintain them. Please report problems with these patches here, not to the FBNeo team. One known gap: `0006` stops the crash of the Neo Geo mahjong games, but their DIP switch list still does not match the hardware.

### How the new build was checked

The tests below describe earlier builds. On 2026-12-29 we compared the public build in an aarch64 VM with the version used on our handhelds. The latter shared the patches through `0020` and added a few ROM sets and a start button helper. We also ran Gunbird 2 over netplay on two RG35XX Pro devices with the public build of that date. Both screens matched. For the final build see `0038` above.

- **Same picture, same sound.** 43 games from CPS-1, CPS-2, CPS-3, Neo Geo, Taito, Sega, Konami, Psikyo, Kaneko, PGM and other boards ran in both builds with the same buttons. We compared 2,100 frames of each, and the state at the end. 42 were identical. The other one, `f1gp2`, is a game that our start button helper changes. Without pressing START it was identical too.
- **Joining a running game.** A second copy of the core took the state of the first one after 1,200 frames and went back up to six frames every eight, the way netplay does. The picture was the same for 600 frames in all 43 games. The sound was the same too, except for one frame in `altbeast` and `goldnaxe` and the last 97 frames of `hotgmck`. Our own build shows the same difference in `hotgmck` and `goldnaxe`.
- **Joining while the host holds the coin button (`0021`).** Five games, with the state arriving before the first frame of the guest. Without the patch the picture differed in all five, with it in none.
- **Neo Geo on a handheld (`0017`, `0024`).** On an RG35XX Pro, our 144 Neo Geo games ran for 300 frames in the build at the time and in the one without these two patches. Picture and sound were the same in all of them. Getting the games ready took 95 seconds in total, not 205.
- **After `0018`, `0025` and `0026` (2026-12-31).** 266 games on the boards these patches touch ran for 600 frames in that build and in the one before it. Picture and sound were the same in all of them, and each file loaded the states of the other.
- **Not done:** comparing its speed with our own build.

## Core options

- **Old build:** none added or changed. The per-game RetroArch settings we used with it are in step 4 of the install notes below.
- **New build:** one is added, "Shown Screens", in the four System Multi 32 games (`orunners`, `scross`, `titlef`, `harddunk`) and in `wrally2`. It is one of the DIP switches in the core options of the game. See `0014` and `0023` above.

## Install on KNULLI

### The new build

Download `arcade-fbneo2026-linux-aarch64.zip` from the [latest release](https://github.com/Squirbie/handheld-link-cores/releases/latest) and unzip it. It goes next to the FBNeo that is already there and replaces nothing.

1. Put `fbneo2026_libretro.so` in `/userdata/system/hanbang_cores/` on the SD card and check the md5. Make a symlink with the same name in `/usr/lib/libretro/`.
2. Put `fbneo2026_libretro.info` in `/usr/share/libretro/info/`.
3. The symlink and the `.info` file are in KNULLI's overlay, so save them with `knulli-save-overlay`.
4. Choose it per game in `/userdata/system/knulli.conf`. Keep a copy of that file before you edit it:
   ```
   arcade["<ROM name>.zip"].core=fbneo2026
   arcade["<ROM name>.zip"].emulator=libretro
   ```
5. Do the same on every device you play with. To go back, delete the two lines of the game.

### The old build

Download `arcade-fbneo-linux-aarch64.zip` from the [latest release](https://github.com/Squirbie/handheld-link-cores/releases/latest) and unzip it. This is how we installed it:

1. **Where the file goes:** `/userdata/system/hanbang_cores/fbneo_libretro.so` (default path used by the prebuilt files), on the SD card. The file RetroArch looks for, `/usr/lib/libretro/fbneo_libretro.so`, is a **symlink** to it. The reasons the core lives on the SD card, and why that folder must not be deleted, are the same as in the [MAME folder](../arcade-mame2003-plus/README.md#install-on-knulli).
2. **Swapping the file:** only while no game is running (EmulationStation's local web API reports `runningGame` as "NO GAME"). Copy the new file over as `fbneo_libretro.so.hbnew`, check the md5, then `chmod 755`, `mv -f` and `sync`. We kept the stock file on the device as `fbneo_libretro.so.old_<first 8 digits of its md5>`.
3. **Both devices must run the same file.** The F3 state size changes, so if only one side is patched, the guest cannot join or drifts.
4. **Per-game settings** (`knulli.conf`): for the three Taito games we tested (two F3 games and one 8-bit board) we added two lines: `arcade["<ROM name>.zip"].retroarch.netplay_input_latency_frames_min=2` and `arcade["<ROM name>.zip"].retroarch.netplay_input_latency_frames_range=2`.
5. **Protect the guest's saves:** because of the `eeprom` fix, the guest's EEPROM and NVRAM get the host's values, so install the hook script as well (see [Companion scripts](#companion-scripts)).
6. **Check:** the md5. To roll back, put the saved file back.

### Other devices and systems

- The new build needs nothing from KNULLI. Any aarch64 Linux with RetroArch and glibc 2.17 or newer should do, but we have only used RetroArch 1.22 on KNULLI.
- **`patch_fbneo.py` fits only the stock core `fa5feb62b5d8c4f9a71786bc649409cd`.** Other FBNeo builds (a different version, compiler or RetroArch build server) have different offsets and the script stops. Please do not force the values. `patch_grainbow.py` finds the input table by itself, so it may work on other aarch64 FBNeo builds with the same structure, but we only confirmed it on this build.
- Both files are for aarch64 Linux only (glibc 2.17 or newer is enough). For other CPUs or operating systems, build the source for that device.
- We only tested with the same file on both devices. Because of `dram`, the F3 state layout differs from upstream's.
- Because of `eeprom`, **the guest's save files get overwritten with the host's values.** If every player has to keep their own saves on their own handheld, you need the hook (or something that does the same job).
- `eeprom` affects every FBNeo game that uses an EEPROM (1 KB more goes into the state), while `dram` and `coin` only affect Taito F3. Neo Geo does not call `EEPROMScan` and is not F3, so by our analysis the changed code does not run for it (we did not test Neo Geo games separately).

### Companion scripts

Both are in [`knulli-scripts/`](../../knulli-scripts/).

- [`nds_save_sync.sh`](../../knulli-scripts/nds_save_sync.sh) is the game start / stop hook. Its section 23 (protecting the `.nv` and `.fs` files of an FBNeo netplay guest) is the partner of the `eeprom` fix. Install the hook as `/userdata/system/scripts/nds_save_sync.sh` (default path used by the prebuilt files) and the other scripts in `/userdata/system/claude/` (default path used by the prebuilt files).
- [`netplay_sram_flush.py`](../../knulli-scripts/netplay_sram_flush.py) writes in-game saves to a file right away during netplay (the hook passes the guest marker on to this file).

RetroArch 1.22.2 already keeps the save files of a netplay guest in a folder of its own (`.netplay`), so there the guest's files are safe with either build. The hook is for versions that do not do that, and it looks after `fbneo`, `fbneo2026` and the mahjong wrapper.

The hook also helps with three two-monitor games in the new build (`orunners`, `scross`, `titlef`): when you join as a guest it switches the game to the right-hand screen, and back to both screens when you play alone or host. It does this only if the game already has its own option file (`config/FinalBurn Neo/<game>.opt`; RetroArch makes one with *Manage Core Options › Save Game Options*).

## Build from source

### Build the new core

The order matters: `hyperstone`, then `speed` up to `0016`, then `fixes` up to `0024`, then `speed/0017` and `speed/0018`, `fixes/0025` and `fixes/0026`, `speed/0019` to `speed/0021`, and `fixes/0027` to `fixes/0038` last. [`patches/series-a559778`](patches/series-a559778) lists all 62 files in that order. Save this as a script and run it in an empty folder. It stops at the first error.

```sh
#!/bin/sh
set -eu
git clone https://github.com/Squirbie/handheld-link-cores.git
git clone https://github.com/libretro/FBNeo.git
P="$PWD/handheld-link-cores/cores/arcade-fbneo/patches"
cd FBNeo
git checkout a559778bdc4566fe6fa6c27947a320200faf7778
while IFS= read -r p; do
  git apply --check "$P/$p"
  git apply "$P/$p"
done < "$P/series-a559778"
cd src/burner/libretro
make platform=unix CC=aarch64-linux-gnu-gcc CXX=aarch64-linux-gnu-g++ -j4
```

The result is called `fbneo_libretro.so`. Rename it to `fbneo2026_libretro.so` if you want to keep the old build too.

Our file was made with Zig 0.15.2 (Clang 20.1.2) on a Mac. The last line was this one, followed by GNU `strip --strip-unneeded` on aarch64 Linux and setting the ELF flag `DF_1_NODELETE`.

```sh
xz -dk "$P/profile/fbneo.profdata.xz"
PROF="-fprofile-instr-use=$P/profile/fbneo.profdata -Wno-profile-instr-unprofiled -Wno-profile-instr-out-of-date"
make platform=unix CC="zig cc -target aarch64-linux-gnu.2.17 -mcpu=cortex_a53 $PROF" \
     CXX="zig c++ -target aarch64-linux-gnu.2.17 -mcpu=cortex_a53 $PROF" \
     LD="zig c++ -target aarch64-linux-gnu.2.17" \
     GIT_DATE=261225 GIT_VERSION=" a559778-hlc1" -j2
```

- `fbneo.profdata` tells the compiler which functions and which branches games really go through. We recorded it by running 1,800 games with random button presses. It holds function names and counters and nothing from the games. On an RG35XX Pro it takes 8% off the time for one frame (median of 41 heavy games). An earlier comparison covered 322 games. With the final patches we compared 67 games with and without the profile and found matching video, audio and states. You need Clang 19 or newer for it. With GCC, leave the first two lines and `$PROF` out.
- With Zig, the finished file also needs the `NODELETE` flag (`DF_1_NODELETE` in the dynamic section). Without it RetroArch can crash when a game is closed. We set it afterwards in the finished file; linking with `-Wl,-z,nodelete` is the usual way to get the same flag.
- The special flags for `cpu/e132xs/e132xs.o` that are mentioned under the Hyperstone patch are optional. This file was built without them.

### Make the old core

There is nothing to compile. The file is the stock binary with 9 bytes changed, so the "patches" are two Python scripts. You only need Python 3 (run with `python3 -I`).

```sh
# stock_fbneo.so is the core that came with the device, md5 fa5feb62b5d8c4f9a71786bc649409cd
python3 -I patches/patch_fbneo.py    stock_fbneo.so step1.so           # md5 9e31af9441611566af6d61cee10a1e7b
python3 -I patches/patch_grainbow.py step1.so       fbneo_libretro.so  # md5 c942499fc72a61400d4e6a486841fb37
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

There is one list for each build, because they start from different things:

| For | List | What is in it |
|---|---|---|
| New build, on the source at `a559778` | [`patches/series-a559778`](patches/series-a559778) | 62 source patches for `git apply`: `hyperstone/` (3), `speed/` (21), `fixes/` (38) |
| Old build, on the stock core of the device | [`patches/series`](patches/series) | Two Python scripts |

The source patches are described in the sections above. These are the two scripts. The header comments inside them are in Korean.

| Order | File | What it does |
|---|---|---|
| 1 | `patches/patch_fbneo.py` | Byte-patches three spots in the stock core (`eeprom`, `dram`, `coin`; 7 bytes). Refuses to write unless the input file's md5 is `fa5feb62b5d8c4f9a71786bc649409cd` and every spot holds the expected old value. Result md5: `9e31af9441611566af6d61cee10a1e7b`. |
| 2 | `patches/patch_grainbow.py` | Finds the `GrainbowInputList` table by itself and changes two relocation addends (`DrvJoy1+8` and `DrvJoy1+9` to `DrvJoy3+8` and `DrvJoy3+9`; 2 bytes). Refuses to write unless exactly one table is found. Result md5: `c942499fc72a61400d4e6a486841fb37`. |

### What is verified, and what is not

- **New build check** · All 62 patches reapplied in order on the cached `a559778` source.
- **Verified (old build):** running the two scripts in order on the stock core gives a file that is byte-identical to the one on the devices. On 2026-10-29 all four issues were still present on upstream `master`; for the state today see [Upstream status](#upstream-status). The commit hash is the same in both repositories, libretro/FBNeo and finalburnneo/FBNeo (checked through their APIs on 2026-10-29). The evidence for the input-table fix is the service-menu test screen and the 40-frame input test.
- **Not verified:** the new file on a real device; that a second build of the new core gives the same md5; where the stock core came from (build server, command line); whether one press of the `coin` fix gives exactly one credit; and F3 netplay with only `dram` or only `coin` installed (we did try `eeprom` alone, `eeprom` plus `dram`, and all three).

## Upstream status

Checked against upstream (libretro/FBNeo at `a559778`) on 2026-12-25: **two of the four issues are fixed there.**

| Fix | On upstream |
|---|---|
| Input table (`grainbow`) | **Fixed.** We sent it as [#2845](https://github.com/finalburnneo/FBNeo/pull/2845), merged on 2026-10-29. |
| `eeprom` | **Fixed** by the maintainers in November 2026: `EEPROMScan` now scans `eeprom_data` for `ACB_NET_OPT` as well. |
| `dram` | The "All Ram" range in F3 `DrvScan` still runs from `TaitoRamStart` to `TaitoRamEnd`, ES5510 DRAM included. |
| `coin` | `previous_coin` is still a `static UINT8` outside the state and is not saved with `SCAN_VAR`. |

- **The two that are left concern F3 netplay only.** Since 2026-12-27 there is a source version of both: [`patches/fixes/0003-taito-f3-netplay-state.patch`](patches/fixes/0003-taito-f3-netplay-state.patch). We sent the `coin` part as [FBNeo PR 3000](https://github.com/finalburnneo/FBNeo/pull/3000) and closed it again with the others, so it is not in FBNeo. `dram` has not been sent.

## License

FBNeo is under the **FBNeo non-commercial license** (upstream `src/license.txt`). The text differs a little between the two sources, so this folder keeps an exact copy of each:

| Build | License text | sha256 |
|---|---|---|
| New, `a559778` | [`licenses/a559778_license.txt`](licenses/a559778_license.txt) | `96fca694dfe45cd8cc5cb68ab2c6e10efa1ec3d6d1660205a8be30d5dbce81ab` |
| Old, `74a9797` | [`licenses/74a9797_license.txt`](licenses/74a9797_license.txt) | `967f1775d23e773975c8a27a9a70c86778e7f031666f5a45304bd163f6d894dd` |

The patches, the scripts and both cores follow the same terms. In short:

- You may not sell, lease or rent it, or use it to make money, in source or binary form. **Selling a device or memory card with this core on it is not allowed either.**
- Changes to the source must be made public. All of ours are in this folder: the 62 patches for the new build, the two scripts for the old one. The complete source of the new build is [`source-arcade-fbneo.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-arcade-fbneo.tar.xz) in the same release. If you pass the core on, pass the source on with it.
- When you distribute it, you must include the full license text verbatim. Use the one that belongs to the build, as `license.txt` in its release zip.
- You may not distribute it with ROM images unless you have the right to distribute them. You may not ask for donations to support work on a project that uses the FBNeo source.
- The original Final Burn terms (non-commercial, keep the copyright notices, publish the source or link to it) and MAME's license (for the parts that use MAME code) apply as well.
- The two scripts contain no FBNeo source, but the patched binary is a derivative of FBNeo and follows the terms above.
