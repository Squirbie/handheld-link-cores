<p align="center"><a href="README.md"><img src="../../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# MAME 2003-Plus on newer source, for Android and your own builds

> The netplay work of the [main folder](../README.md) on upstream's source of November 2026, plus fixes and speed-ups for the arcade boards that are built around a PlayStation (Namco System 10, 11 and 12, Sony ZN).

[![Download](https://img.shields.io/badge/download-Android%20arm64-2f81f7?style=for-the-badge&logo=android)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/handheld-link-cores-android-arm64.zip) &nbsp; [← MAME 2003-Plus](../README.md) &nbsp; [← All cores](../../../README.md)

| | |
|---|---|
| What is here | 33 source patches |
| Android file | `mame2003_plus_libretro_android.so` (arm64), in `handheld-link-cores-android-arm64.zip` together with our other cores for [Android](../../../android/README.md). The checksum is in the zip |
| Linux file | none for this base. Build it from the patches |
| Version | the core reports `dff0ba63-hb22.1`, on Android `dff0ba63-hb22.1 Android` |
| Upstream | [libretro/mame2003-plus-libretro](https://github.com/libretro/mame2003-plus-libretro) at [`dff0ba6`](https://github.com/libretro/mame2003-plus-libretro/commit/dff0ba63654f4e93a24182e8aa018b174357a3e8); full hash `dff0ba63654f4e93a24182e8aa018b174357a3e8` |
| Complete source | [`source-arcade-mame2003-plus-newer-base.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-arcade-mame2003-plus-newer-base.tar.xz) in the same release |
| License | MAME non-commercial license (MAME 0.78). Free to use, but you may not sell it |
| Tested on | Linux: two Anbernic RG DS Plus (RK3568, Cortex-A55) with BananaOS 0.8.1. Android: only Google's arm64 emulator with Android 16, no real device yet |

> **Unofficial modified build.** Please do not ask the MAME 2003-Plus developers about problems with this build. No ROMs, BIOS files or saves are included.

## Which base do I need?

- **RG35XX family with KNULLI:** the [main folder](../README.md), upstream commit `61305d6` with 29 patches. We tested bf21.1 in a Linux VM.
- **Android:** this folder.
- **Your own build for another Linux device:** this folder if you want current upstream source or play the PlayStation-based boards. Take the main folder if the other player uses its ready-made file.

Both players need the same file. The two bases save different states, so a device with one of them can't play with a device that has the other, and neither loads the other's save states.

## What is different from the main folder

- **Netplay saves copy only what was written (0011).** Rollback saves a state every frame. Gamshara's state is 8 MB, and the copy alone took 4 ms of a 16.7 ms frame, though the game writes less than 0.6 MB in that time. The core now keeps track of the memory pages that were written and copies only those. Two devices went from 50 to 60 frames a second, together with 0010.
- **The translated code survives a state load (0007).** Every load used to throw all of it away, and netplay loads many times a second.
- **PlayStation-based boards draw faster (0004, 0010)**, and Namco System 10 uses the recompiler that System 11 and 12 had already (0005).
- **Gamshara no longer stops (0003).** An interrupt was lost, so its music ended after a while and then the game did too.
- **Cycle Warriors and Big Fight show the right background (0002).** The ranking text stayed on the screen for the whole game.
- **A guest that joins late goes on like the host (0015, 0016).** Of 252 games, 27 went apart within 300 frames of joining. Now none does, at any of the four moments we tried.
- **Midway games: the same state after a rollback (0020).** Every load raised a number that is part of the state. Two devices that had gone back a different number of times had states for the same frame that differed in one byte, in Mortal Kombat 2 and Battletoads. RetroArch takes that for a game that has drifted apart and sends the state again.
- **A crash handler that the frontend installs later stays (0021).** 0011 watches the memory with a SIGSEGV handler. At the end of netplay it put the old one back, even if another part of the program had installed its own in the meantime.
- **Memory that started with leftovers is cleared (0022).** Taken from upstream's [`1f12287`](https://github.com/libretro/mame2003-plus-libretro/commit/1f122870bf48a1eb97128584f4c2ea96a723296a) (PR #2264): the EEPROM of Chain Reaction, Charlie Ninja, Magical Drop and Osman, the voices of the BSMT2000 sound chip, the CPU contexts and the memory regions. The same commit also changes the discrete sound code (Monte Carlo) and the machine of Pit and Run and Jump Kun. Those parts are not in these patches.
- **Midway games go on correctly after a load (0023).** Only half of the I/O registers of their TMS34010 processor were in the state. Mortal Kombat, NBA Jam T.E., Smash T.V. and NARC lost their picture when a state was loaded in a newly started core, which is also what happens when a guest joins. The games of the main folder's 0022 are in this patch too. The main folder's build cannot save these Midway games at all.
- **Games start sooner (0024).** As in the main series’ 0023, tables speed up common graphics layouts. Disposable regions skip a random fill before release. A reference CRC allows the extra SHA1 calculation to be skipped.
- **Netplay stutters less when a button comes late (0026).** The core drew every tile of every map again after each load. It now draws only the tiles that changed. On an RK3568 the first frame after a load went from 31.2 to 6.0 ms in Run and Gun and from 20.5 to 9.5 ms in Pop'n Pop. The states of the Mega System 32 games are a third of their size (0025).
- **Pad 2 works in games with one set of controls (0032).** In 40 games where two players take turns, pad 2 counts as pad 1, so in netplay the second player no longer just watches. Run and Gun starts with 1P against 2P (0027), and in Brute Force the coins of players 2 and 3 go to the right place (0030).
- **States and resets (0028, 0029, 0031).** Gauntlet, Paperboy, Klax and other Atari games, twelve in all, froze when a state from before a reset was loaded, and Knuckle Heads crashed on a reset. The state also holds where sticks and paddles were in the last frame.

The other patches bring over work of the main folder. The [patch list](#patches) says which.

## Android

Two things make Android different. Both are taken care of in the patches here, but you need to know them if you build MAME 2003-Plus from other source.

- **Use `-ffp-contract=off`, not `-ffast-math` (0019).** Upstream's `jni/Android.mk` builds with `-ffast-math -funroll-loops`, at this commit and at `61305d6`. MAME keeps the time of its CPUs in floating-point numbers, and with `-ffast-math` a CPU gets a cycle more or less now and then. A sound then comes a moment later than on Linux, or a sprite moves a frame earlier. Patch 0019 puts the flag of the Linux Makefile there. In the six games we compared, the pictures and the sound of the two builds are the same since then.
- **Memory addresses carry a tag (0018).** Android 11 and later puts a tag into the top byte of heap pointers on arm64. Patch 0011 write-protects memory and notes in a signal handler which page was written, and the address that the handler gets comes without the tag. The handler did not recognize its own pages, so games with states of 2 MB or more (Gamshara, Virtua Fighter and a few others) crashed at the first write after a netplay save. Patch 0018 compares the addresses without the tag. On Linux nothing changes.

**An Android device with a Linux handheld:** we have not tried it and don't recommend it. The two builds calculate the same, but a state carries a fingerprint of the build that made it. When it comes from another build, the core does not load the one-shot timers, and the guest can go its own way after joining. Two Android devices with the same file don't have this problem, but we have not tried two real ones either.

**Installing it** is described on the [Android page](../../../android/README.md#install). Read the part about info files too: without that step RetroArch does not start netplay with this core.

## Build from source

```sh
git clone https://github.com/libretro/mame2003-plus-libretro.git
cd mame2003-plus-libretro
git checkout dff0ba63654f4e93a24182e8aa018b174357a3e8
P=/path/to/newer-base/patches
( while read -r p; do git apply "$P/$p" || exit 1; done < "$P/series" ) && echo "all 33 applied"
```

Go on only when it says that all 33 were applied. For Linux the result is `mame2003_plus_libretro.so`, and the Makefile sets `-ffp-contract=off` itself:

```sh
make -j4
```

For Android, run this in the same folder. The result is `libs/arm64-v8a/libretro.so`:

```sh
ndk-build -j4 -C jni APP_ABI=arm64-v8a APP_PLATFORM=android-21
```

- We use NDK 28.2.13676358. With [`android/build.sh`](../../../android/build.sh) and the source archive from the release you get exactly our file, on macOS with that NDK. The command above gives another md5, because the paths of the build folder end up in the file.
- The version label starts with the short hash that git prints, so yours may read `dff0ba6-hb22.1`.
- If you build for arm64 Linux with **zig cc**, link a `__clear_cache` of your own. The one in zig 0.17.1 leaves out the barrier after the instruction cache is cleared, and the recompiler can then run old code. Gamshara stopped with an illegal instruction because of it.

## Patches

Apply them in the order of [`patches/series`](patches/series). Each file starts with a longer description.

| Patch | What it does | Main folder |
|---|---|---|
| [`0001`](patches/0001-states-for-netplay.patch) | States hold what was missing: CPU registers, the interrupt queue, bank latches and video memory of many boards | 0001, 0005, 0007, 0008, 0012 |
| [`0002`](patches/0002-tatsumi-background-wrap.patch) | Cycle Warriors, Big Fight: background and road | |
| [`0003`](patches/0003-psx-dma-interrupt-flags.patch) | PlayStation-based boards: DMA interrupt flags are cleared one by one | |
| [`0004`](patches/0004-psx-flat-textured-spans.patch) | The same boards: flat textured polygons and sprites, 16 pixels at a time (arm64) | |
| [`0005`](patches/0005-namco-system-10-recompiler.patch) | Namco System 10 uses the recompiler | |
| [`0006`](patches/0006-psx-smaller-states.patch) | PlayStation-based boards: memory that is in the state already is left out | |
| [`0007`](patches/0007-psx-recompiler-keeps-code-over-a-load.patch) | The same boards: the recompiler keeps its code when a state is loaded | |
| [`0008`](patches/0008-short-coin-pulse.patch) | A coin button counts as pressed for 6 frames at most | 0014 |
| [`0009`](patches/0009-states-restore-correctly.patch) | A state loaded right after the start goes on correctly | 0015, extended |
| [`0010`](patches/0010-psx-rgb565-output.patch) | PlayStation-based boards hand over the picture as RGB565 | |
| [`0011`](patches/0011-netplay-saves-only-written-pages.patch) | Netplay saves copy only the memory pages that were written | |
| [`0012`](patches/0012-sound-clicks-i8080-interrupts-shackled-pens.patch) | Clicks in the speech chips, the i8080's interrupt enable, colors in Shackled | parts of 0016 to 0018 |
| [`0013`](patches/0013-tilemap-rows-namco-road-lines.patch) | Faster tilemaps and Namco System 2 road | 0020 |
| [`0014`](patches/0014-puzznic-mcu-reply-length.patch) | Puzznic: length of the MCU's reply (upstream PR #2261) | |
| [`0015`](patches/0015-states-after-joining.patch) | A guest that joins a running game goes on like the host | |
| [`0016`](patches/0016-grand-striker-splash-states.patch) | The same for Grand Striker and Splash! | part of 0021 |
| [`0017`](patches/0017-deco-cassette-colours-gladiator-black-screen.patch) | Tile colors of the DECO cassette games, black screen in Gladiator | part of 0021 |
| [`0018`](patches/0018-tagged-pointers-on-android.patch) | Android: 0011 works with tagged addresses | |
| [`0019`](patches/0019-android-same-arithmetic-as-linux.patch) | Android: `-ffp-contract=off` instead of `-ffast-math` | |
| [`0020`](patches/0020-midway-states-do-not-count-the-loads.patch) | Midway games (TMS34010): the state no longer depends on how often one was loaded | |
| [`0021`](patches/0021-leave-a-later-sigsegv-handler-alone.patch) | A SIGSEGV handler that was installed after ours is left alone | |
| [`0022`](patches/0022-memory-that-started-with-leftovers.patch) | Memory that started with leftovers starts cleared (parts of upstream PR #2264) | |
| [`0023`](patches/0023-more-values-in-the-state.patch) | More values that drivers kept out of the state. The Midway games go on correctly after a load, and the Namco System 1 games no longer crash | 0022, extended |
| [`0024`](patches/0024-games-start-sooner.patch) | Games with a lot of graphics start much sooner | 0023 |
| [`0025`](patches/0025-smaller-ms32-states.patch) | Mega System 32 games: 1 MB per state instead of 3 MB | |
| [`0026`](patches/0026-a-state-draws-only-the-tiles-that-changed.patch) | After a load only the tiles that changed are drawn again | 0026 |
| [`0027`](patches/0027-rungun-two-players-against-each-other.patch) | Run and Gun: 1P plays against 2P from the start | 0027 |
| [`0028`](patches/0028-a-state-from-before-a-reset.patch) | States from before a reset load in twelve Atari games | 0025 |
| [`0029`](patches/0029-namco-na1-reset.patch) | Knuckle Heads no longer crashes on a reset | 0025 |
| [`0030`](patches/0030-brutforc-coins-of-players-2-and-3.patch) | Brute Force: the coins of players 2 and 3 were swapped | 0027 |
| [`0031`](patches/0031-the-sticks-in-the-state.patch) | The state holds where sticks and paddles were in the last frame | 0028 |
| [`0032`](patches/0032-the-second-pad-when-players-take-turns.patch) | Pad 2 works in games with one set of controls | 0027 |
| [`0033`](patches/0033-check-namco-system-1-banks-before-loading.patch) | Reject missing or out-of-range bank selectors on Namco System 1 | 0029 |

## How it was tested

**0033** · In an Android emulator, `pacmania`, `dspirit`, `robocop`, `fromanc2` matched video and audio for 70 frames and the final state after loading a new save.

**0025 to 0032** (2026-12-31), the Android build in an emulator, 13 games: `toki`, `superchs`, `simpsons`, `rungun`, `robocop`, `radm`, `polaris`, `outrun`, `mx5000`, `jailbrek`, `groundfx`, `gauntlet` and `brutforc`. We ran the file of the last release and the new one side by side: 1,200 frames, a save, 300 more frames, then the state loaded again. Picture and sound were the same in all 13, so what already worked still does. The fixes themselves were checked in the build for the RG35XX family, which has the same changes; see [the other README](../README.md).

**0024** (2026-12-31), the Android build in an emulator, 49 games. We ran the build without 0024 and the build with it side by side: 1,500 frames, a save, 300 more frames, then the state loaded in a newly started core. Picture and sound were the same in all 49 games. The loading times are in [the other README](../README.md), measured on the RG35XX Pro with the same patch.

**0023** (2026-12-30), a Linux build of these patches in a virtual machine. We ran 1,474 sets for 1,500 frames with random buttons, saved, loaded the state in a newly started core and compared 300 frames:

- **After loading:** 1,188 sets went on the same with hb16 and 1,415 do with hb17. The 18 sets that crashed on loading with hb16 no longer do, and no set got worse. 45 still go on differently, and 14 cannot save a state, before and after.
- **Without loading a state:** 532 sets, 4,100 frames with the same buttons: 531 give the same picture and sound as hb16. The other one is `exerion`, which no longer overwrites its own data. States of hb16 still load, except in `exerion` and the Namco System 1 games, where they crashed hb16 too. This describes hb17. Since 0033, Namco System 1 states missing the bank selectors are rejected.
- **The Android file** is built from the same source. We ran 49 games of it in the Android 16 emulator: 1,500 frames with random buttons, a save, and 300 frames after loading it in a restarted core. Picture and sound were the same as with the Linux build in all 49. It has not been on a real Android device yet.

The results for 0020 to 0022 are from 2026-12-29:

- **hb15 against hb16:** 70 games on two RG DS Plus, 35 on each, 1,500 frames per game. The pictures are the same. The sound is the same too, except that `canyon` differed once; 12 more runs of it, with both versions, were all the same. Going back three times per game gives the same result with both versions. In `psychic5` a loaded state still goes on differently, as it did with hb15.
- **0020 in the Android emulator**, going back nine times: in Mortal Kombat 2 one byte was different every time, now none. Battletoads differed 8 times before and 3 times now. What is left is a few bytes of the sound CPU's memory, and the sound differs for some frames after it, as with hb15; the picture is the same. NARC is not better: 3 of 9, as before.

Everything below was measured with the first 19 patches (hb15).

- **Patches** · All 33 applied in series order on a fresh `dff0ba6` checkout.
- **On the RG DS Plus:** a Linux build of these patches, with four more ROM sets of ours in it, starts all 261 games on our list. When 0011 was new, we played Gamshara, Virtua Fighter and Gauntlet II over netplay between two devices.
- **Joining late (0015):** 252 games, joined after 900, 1600, 2300 and 3100 frames and rolled back every 8 frames. The guest showed the host's picture in all of them.
- **Written pages (0011):** 536 rollbacks at random moments over a ring of 40 buffers. Every saved and every loaded state was byte for byte the same as a full copy, in the five games on our list with states of 2 MB or more (`gamshara`, `vf`, `shanghai`, `shangha2`, `dcclub`).
- **Android against Linux:** `airwolf`, `bodyslam`, `splash`, `blkdrgon`, `vf` and `gamshara` gave the same picture and sound in both builds, in the emulator. Those two builds also had the four extra ROM sets in them.
- **An Android build of exactly these patches, in the emulator:** 11 games with random button presses, 1,800 frames each (`airwolf`, `bodyslam`, `galaxian`, `gladiatr`, `gstriker`, `outrun`, `radm`, `splash`, `terraf`, `toki`, `vf`): the same picture and sound as the Linux build. Then we went back 40 frames 14 times in each of eight games, the way netplay does (`airwolf`, `gamshara`, `gladiatr`, `gstriker`, `outrun`, `shangha2`, `splash`, `vf`). The replayed frames were the same every time.
- **Not done:** a real Android device, RetroArch's netplay on Android, and Android together with Linux.

## Known limits

- **Gamshara does not always run the same way.** We ran it 81 times in the emulator with the same buttons for 1,800 frames, and four of the runs took a different course from some point on. It seems to need a very busy computer. The Linux build did it too, in 2 of 32 runs. We don't know the reason yet, or whether it happens on a real device. In a netplay game the two screens would drift apart. With the core option *MIPS Dynarec* off, 20 of 20 runs were the same, which is too few to blame the recompiler. The option makes the game slower.
- **Save states of the stock core** load only in games where the set of saved values is still the same. For the other boards this core refuses them ("Incompatible save file"), and the stock core refuses all states of this one. We know this from the code and have not gone through the games.
- Crime Fighters and Vendetta also change their memory handlers when they switch a bank, and that choice is not in the state yet. Loading a state can go wrong there. We could not test them, because our ROM sets do not start in this core.
- If the host loads a state of 2 MB or more during netplay and it was saved without 0011, the other side is disconnected, because the size differs. Load it alone once and save it again first.
- Only arm64 Linux and Android keep track of the written pages. Other systems copy the whole state, as before.

## License

MAME non-commercial license, the same as the main folder: see [`LICENSES/mame2003-plus-libretro_LICENSE.md`](../../../LICENSES/mame2003-plus-libretro_LICENSE.md). The complete source of the Android file, the upstream commit above with these 33 patches applied, is [`source-arcade-mame2003-plus-newer-base.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-arcade-mame2003-plus-newer-base.tar.xz) in the same release. If you pass the core on, pass the source on with it.
