<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# MAME 2003-Plus — save states that keep netplay in sync

> A patched MAME 2003-Plus libretro core whose save states are complete enough for two-handheld netplay, rewind and run-ahead.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-mame2003-plus-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | |
|---|---|
| Core file | `mame2003_plus_libretro.so`, 45,232,632 bytes, aarch64 Linux (in the release zip `arcade-mame2003-plus-linux-aarch64.zip`) |
| Version | `61305d6-blankfix1-bf21.1` (29 patches) |
| md5 | `19bc252ac08fe493b1389fc39bfa39fb`<br>sha256 `4a8dadad2c887d2309dbb3a9007fc4f7e21b8553883398460b5b19976a7de1e5` |
| Upstream | [libretro/mame2003-plus-libretro](https://github.com/libretro/mame2003-plus-libretro) at commit `61305d6` ("4 entries added (#1915)", 2025-01-10); full hash `61305d60329d6a9abf7ddad1c3657b3253c5e64d` |
| Complete source | [`source-arcade-mame2003-plus.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-arcade-mame2003-plus.tar.xz) in the same release |
| License | MAME non-commercial license (MAME 0.78). Free to use, but you may not sell it. See [License](#license) |
| Tested on | Anbernic RG35XX Pro (H700, aarch64, 1 GB RAM) · KNULLI · RetroArch 1.22. For bf18 to bf21 that is a handful of games, one of them over netplay on two devices; the rest was tested in a virtual machine. With bf21.1 we played `fromanc2` over netplay on two devices, through the mahjong wrapper |

> **Unofficial modified build.** Please do not ask the MAME 2003-Plus developers about problems with this build. No ROMs, BIOS files or saves are included in this repository; use only ROMs you own.

## Which base do I need?

This folder has patches for two versions of the upstream source.

| | This page | [`newer-base/`](newer-base/README.md) |
|---|---|---|
| Upstream | `61305d6` (2025-01) with 29 patches | `dff0ba6` (2026-11) with 33 patches |
| Ready-made file | aarch64 Linux | Android arm64, in the [Android package](../../android/README.md) |
| Take it for | the RG35XX family with KNULLI, and to play with someone who uses this file | Android, your own build on current source, games on PlayStation-based boards such as Gamshara |

If you have an RG35XX with KNULLI, stay on this page. Both players need the same file: the save states of the two bases don't fit each other.

## What it does

MAME 2003-Plus is the libretro core that runs a huge catalog of classic arcade boards. RetroArch netplay works by having the host send its *current state* to the guest, who then carries on from there. That only works if a save state really contains everything the game needs, and on the stock core it often did not. This build fixes four problems:

- **The guest's screen was blank, or different from the very first frame.** The state left out values that each board needs: values held inside the CPU, timers, the interrupt queue, the video chip's private video memory, and more.
- **Some games could not start netplay at all** (and had no usable save states or rewind), because the core wrongly decided they cannot be saved.
- **A few boards had huge states** (20~53 MB) because big ROM banks that never change were saved again and again. Netplay keeps dozens of states for rewinding, which ran a 1 GB handheld out of memory.
- **Music went wrong after a load, and netplay hitched now and then.** Two fixes taken from upstream: after loading a state, the YM2151 sound chip rebuilt every channel with the wrong algorithm, and the input values a board had latched were not in the state, so the first frame after a rollback ran with the wrong buttons.

Since 2026-12-26 it is also **faster on small CPUs**: see [Speed](#speed-bf12). Since 2026-12-27 **a coin button held a little too long still counts** (patch 0014), and **save states bring back the right picture and sound** in all but two of the 265 sets we can run, even right after starting a game (patch 0015). Since 2026-12-31 `robocop` gets its background back, and in a test with 1,474 sets **288 more go on correctly after a load**, among them eighteen that used to crash (patch 0022). Since 2026-12-31 **games with a lot of graphics start much sooner**: `fromanc4` shows its first picture after 8.5 seconds instead of 20.6 (patch 0023).

The goal is netplay and save states that work, not more accurate emulation. Since patch 0015 the sound chips are part of the state as well.

## What we changed

Twenty-nine patches, applied in order on top of upstream commit `61305d6`. 0009 and 0010 are upstream fixes, taken as they are. Code comments and log lines that contain `hanbang` just mark places we changed; we did not rename them.

1. **Complete the save state** (patches 0001, 0003 and 0005 to 0008). Many boards kept values outside the registered state, or derived data that was never rebuilt after a load. We register the missing values and rebuild derived data right after loading.
   - 0001 is the broad one (39 files, +835 / -81): the CPU scheduler (frame, vblank, CPU halts, local clocks, 64-bit cycle counts), persistent timers (phase and order), the IRQ event queue, the missing T-11, M6809 and Z80 registers, YM2151 timers, and each board's private video RAM, registers and latches. Derived caches are rebuilt after loading, and pointers are saved as offsets instead of addresses. It also appends `-blankfix1` to the core's version string. Boards covered: Nintendo Vs., Bally Sente, Taito SJ, Atari System 2, MegaSys1, Sega System 1, Taito L, Leland / Ataxx, DECO Cassette, HD63484, Namco ND-1 (YGV608), Paradise, Toaplan 1, Williams and Super Qix.
   - 0003, 0005, 0007 and 0008 then add one board family each (see the [Patches](#patches) table): the HuC6280 CPU and HuC6270 video chip, the Atari GT board, Atari System 1 / Gauntlet, and the Vs. System MMC3 mapper with its protection counters.
   - 0005 also fixes a bug in `atarigen.c`: it registered five `UINT8` variables as `INT32`, so saving and loading overwrote the neighboring memory.
   - 0006 narrows 0005: its persistent timers changed the host's picture on other Atari boards, so only `atarigt` uses them and the other boards go back to the original `timer_set`.
2. **Stop wrongly refusing to serialize** (0002). `GAME_DOESNT_SERIALIZE` was defined as `0x0420`, which is exactly `GAME_IMPERFECT_SOUND` (`0x0400`) plus `GAME_WRONG_COLORS` (`0x0020`). Every game marked "imperfect sound" or "wrong colors" therefore counted as unserializable, reported a state size of 0, and netplay could not even start. The clash had been in the source since 2018 (about 323 games by upstream's count, and 13 of the 215 two-or-more-player MAME 2003-Plus games on our game list). The fix is one line: the flag gets its own bit, `0x0800`.
3. **Keep large ROM banks out of the state** (0004). Banks that never change (several MB, up to 48 MB) were saved with every state, so a state was 20~53 MB, and netplay holds dozens of rewind states. `register_banks()` now skips every bank of 1 MB or more that never appears in a write map (that is, ROM) and logs one `hanbang: read-only bank` line for each bank it skips.
4. **Take two fixes from upstream** (0009, 0010). They were merged upstream in October 2026, after our base commit, and they apply as they are on top of our patches.
   - 0009 (upstream `b52156ee`, PR #2041): after a load, `ym2151_postload_refresh()` passed the channel and the algorithm to `set_connect()` the wrong way round, so every FM channel was rebuilt with the wrong algorithm until the game wrote that register again. One line. The state layout does not change, so older states still load.
   - 0010 (upstream `32775973`, PR #2053, plus the `hd6309.c` part of `6266128c`, PR #2176): the input values each board latched at the last VBLANK are saved in the state, so the first frame after a load or a rollback reads the same buttons as the original run. The HD6309 CPU also saves its D and W accumulators and the cycles of an interrupt taken outside the execute loop. This changes the state layout, so states from bf8 and earlier no longer load.
5. **Version label** (0011): `-blankfix1` becomes `-blankfix1-bf9`, so the core info tells this build apart from the previous one.
6. **Sega Model 1** (0012): `vf` closed the guest's emulator a few seconds after joining. The state did not say which math function the game was in the middle of calling on the geometry chip, so after a load or a rollback the chip ran the wrong function, returned no result, and the core called `exit(0)`. That function, the ROM bank and the sound queue are saved now, and the `exit(0)` is gone. Upstream has since replaced its whole Model 1 driver (PR #2089), and the new one has its own save state code, so there is nothing to send upstream.
7. **Speed** (0013): the Sega System 32 sprite drawing and layer mixing are rewritten, and the V60 CPU remembers where it fetches its instructions from instead of looking the address up in the memory map for every byte. The same patch fixes a small bug in `taito_l.c`: the length of `puzznic`'s protection reply was in bytes instead of entries, so the game read 27 values past the end of an array.
8. **Coins** (0014): on a real machine the coin closes its switch only for a moment. Some games (about 40 of those we play with this core) take a longer signal for a jammed coin: they ignore it, or stop with "COIN ERROR", when you hold the button for 0.3 to 0.7 seconds. The button now counts as pressed for 6 frames at most, until you let go. `shackled` is left alone, because its protection chip only looks at the coin switch now and then and gives more time the longer you hold it. The frame counters are part of the state, so rewind and netplay stay in sync.
9. **Save states, once more** (0015): so far we had only looked at the guest's picture shortly after a load. This time we ran all 265 sets we have in two separate processes, loaded the same state right after the start, from a different scene and after a long run, and compared picture **and sound** frame by frame. We also compared the memory of both processes variable by variable. In the previous build 160 of the 265 differed (92 of them in the picture). In this one two still do (see [Known limits](#known-limits)), and in five more only the very first picture after the load is different. Now the values that about 390 source files had left out are registered: sound chips (FM, ADPCM, OKI, PSG and discrete circuits), CPU cores, one-shot timers, tilemap and palette caches, sample banks, volumes and filters. Some chips also lost the values they get at power-on. Then we started every set twice and compared the two states byte by byte: 37 sets had bytes that change from run to run, because memory was never cleared. With RetroArch's periodic netplay check on (`netplay_check_frames`), two devices can then report a difference that is not there and send the state again. All memory now starts from zero. The Irem GA20 sound chip even wrote memory addresses into the state, so `inthunt` crashed when you loaded a state after restarting the program. A state that a frontend hands over before the first frame ("load state on launch") used to be refused; it is loaded now. States made by the previous release (bf12) still load: the picture comes back as before, and the values the old file does not hold keep what the running game has.
10. **Clicks in the sound** (0016): the OKI ADPCM chips (MSM6295, MSM5205) and the TMS5220 and TMS5110 speech chips make their samples at a low rate and stretch them to the output rate. When a block ended exactly on a sample, the code read one sample more than it had made. That was whatever happened to be on the stack, and it came out as a click, up to full volume. 12 of the 238 sets we ran make different sound with the fix. The bug is as old as MAME 0.78. Upstream fixed it on 2026-12-17 ([#2247](https://github.com/libretro/mame2003-plus-libretro/pull/2247)); our base is older.
11. **Netplay that drifts apart, once more** (0017): netplay guesses the other player's buttons, and when the guess was wrong it goes back a few frames and runs them again. We did the same in a virtual machine with 238 sets and compared every picture that a player would see. 11 sets went another way after a rollback, now 1. The state did not say how long a coin or start button still counts as pressed (`indyheat`, `blockcar`: the coin was lost on one device), how the odd sample of a frame is counted (`paradise`, `uopoko`), in which order timers of the same moment fire, and whether the 8080 accepts interrupts (`polaris`, `ozmawars`). In `darius2`, `contcirc` and `chasehq`, colours that the game had not set yet were bright in one run and black in the other. `aladmdb` closed the emulator whenever a state was saved, and that is fixed too.
12. **Small fixes, most of them from upstream** (0018): `toki` played some samples wrong or not at all. The analog stick did nothing in games with a 16-bit steering port, such as `topspeed`. With a D-pad, steering wheels that center themselves now return as fast as they turn. In `cameltry` the sprites were one frame ahead of the background. In `shackled`, two ROM banks lay outside the loaded data, which could crash the game behind the secret door on level 12.
13. **Joining at any moment** (0019): this time the guest joined after 900, 1,600, 1,900, 2,300 and 3,100 frames, then ran a few frames ahead with wrong buttons and went back, the way netplay does. We compared every picture and, at the end, every byte of the state. With bf15 the picture went another way in 18 of 232 sets when joining at three of those moments; with this build it does in none at any of the five. The causes:
    - Games read random numbers from the C library's `rand()`, whose seed is not in the state. What a game can read now comes from a generator that is saved. Sound and drawing keep the old one.
    - After a load, the 6821 PIA sent its outputs again, which restarted sounds and timers.
    - Some games wait for a sound chip, and how many samples it makes in a frame depends on what the mixer had left over from the frame before. That was not saved (`punchout`).
    - `armwrest` kept the old colors on its top screen after a palette change it had not drawn.
    - `asterix` came back with the tile and sprite banks of another scene.
    - `finalizr` kept old columns at the right edge, and `platoon` could pick different sprites on the two devices for a crowded line.
    - The coin lockout was not saved (`extrmatn`), and neither were the sprites that `ninjakd2` leaves on the screen on purpose.
    - Pictures that depended on frames drawn long before: the depth buffer of the Cave boards, and in `wrestwar` the background pages after a tile bank change and the columns at the edge of the screen.
14. **More speed** (0020): tilemaps redraw only the tiles that changed. The Namco road (`suzuka8h`, `finallap` and their relatives) is drawn row by row; the slowest frame of `suzuka8h` went from 113 ms to 11 ms on the RG35XX Pro.
15. **Random numbers, timers and a few pictures** (0021):
    - `mame_rand()` works from a table, and only part of that table was in the state. `jjparads` crashed when a guest joined, and in `jjparad2` the two sides went different ways. Sixteen drivers call this function.
    - Saving a state crashed the core when the game had just set a timer that has no callback. `fromance` does this all the time, so it crashed even in single player. The bug was in our own patch 0015, so please update if you have an older build from here.
    - The DECO Cassette games choose the colors of their tiles with one bit. Tiles that were already drawn kept the old colors when the bit changed, so the roadside in `chwy` was wrong in single player and could differ between two devices.
    - `gladiatr` left the last picture on the screen while the game had the display switched off.
    - `gstriker` did not save the scroll registers of its text layer, and `splash` did not draw its pixel layer again after a load.
16. **Values that many games still missed** (0022): after a load, the background of `robocop` was black. The driver did not save the registers of its screen layers or its protection chip. Six more games of that family had the same gap (`baddudes`, `hippodrm`, `midres`, `secretag`, `bouldash`, `birdtry`), and in `sraider`, `zerohour`, `mrsdyna` and `ladybug` the stars jumped. So this time we did not stop at the games we play. We ran all 1,474 sets that work here for 1,500 frames with random buttons, saved, loaded the state in a newly started core and compared 300 frames of picture and sound.
    - With bf17, 355 sets went on differently and 18 crashed on loading. Now 89 still differ (see [Known limits](#known-limits)) and none crashes. No set got worse.
    - Most of the missing values were registers, sprite lists and counters that a driver keeps to itself. The biggest groups are CPS-2, Namco System 1 (`pacmania`, `dspirit`, `blazer` and others crashed), SSV, NMK16, Toaplan 2, MS32 and Konami's older boards.
    - Another 182 drivers, most of which had registered nothing of their own, register their values too. Depending on the moment you loaded, `s1945` lost its background and `mikie` its colors. In `bublbobl`, `kaneko16` and `segas16b` we saw no difference in our test, but values of theirs were missing as well.
    - Some drivers copy a sound or graphics bank out of the ROM. The state had the number of the bank, but the copy was not made again after a load.
    - `bigtwin` and `drgnmst` crashed the moment you saved a state. Now they save and load. This fix comes from newer upstream source.
    - `exerion` could crash while you played. Its driver reserved less memory than the game uses, so the game wrote over other data. We compared the two sizes in all 5,231 sets and found the same mistake in `masao`, `tekipaki`, `ghox`, `topland` and `ainferno`. They are fixed too, but we have not run those five.
17. **Waiting for a game to start** (0023): most of that time went into three things that have nothing to do with the game itself.
    - The graphics were unpacked one bit at a time. For the layouts that nearly all games use, eight or four pixels are done at once now.
    - After that, the memory that was not needed any more was filled with random numbers, byte by byte, and then freed.
    - With a reference CRC, `crc_only` skips an extra SHA1 calculation. SHA1-only entries keep their check. Linux ARM64 uses CRC instructions when supported.
18. **Sounds that went on differently after a load** (0024): four kinds of sound were still not in the state.
    - Sounds that the core works out from a circuit (`canyon`, `asteroid`, `polaris` and others): the charge of each capacitor and the phase of each oscillator were missing.
    - Samples that a driver decodes itself (`genpeitd`, `rthunder`, `wndrmomo`, `ninjakd2`, `rdaction`, `tmnt`, `kageki`) fell silent when you saved while one was playing.
    - Of the I8039 family of sound processors only the I8039 itself was saved, not the I8035, I8048 and N7751 (`bodyslam`, `topspeed`).
    - The voices of the OKIM6295 were missing in `mouja`, which writes to that chip in its own way.
19. **Loading a state after a reset** (0025): `avspirit`, `bigrun`, `f1gpstar`, `peekaboo` and `rodland` refused every state once the game had been reset, and `knckhead` crashed at a reset. Both work now.
20. **A state redraws only what changed** (0026): netplay loads a state whenever a button of the other side comes late, and every tile of every tilemap was drawn again after it. In games with large maps that one frame took much longer than a frame may take. The core now remembers what each tile was drawn from and draws only the ones that differ.
21. **The second pad works in games with one set of controls** (0027). Many cabinets have one joystick and two players take turns on it, so pad 2 did nothing when it was the second player's turn.
    - `jailbrek`, `mx5000`, `polaris`, Ghouls'n Ghosts, Strider and Willow have a switch for two sets of controls. It is on from the start now. If you changed it yourself, your setting stays.
    - In 40 more games the directions and buttons of pad 2 count as pad 1 (the list is `src/mame2003/share_panel_table.h`). Coin and start stay apart.
    - `rungun` starts as a game for two. It was set to four players on one screen, where pads 1 and 2 are on the same team.
    - `brutforc`: the coins of players 2 and 3 were swapped.
22. **Where the stick was** (0028): a stick that is let go puts a wheel or a paddle back to its centre, so the first frame after a load depends on where the stick was before. That was not in the state, and the two sides of a netplay game could drift apart by a step.
23. **Older Namco System 1 states** (0029). Reject a load if the bank selectors are missing or out of range.
    - `ddribble` (Double Dribble) crashed right after it started, in the original core as well. It runs now.
    - In normal play the other games do not change: in 4,100 frames with the same buttons, 1,470 of the 1,474 sets give the same picture and sound as bf17. The other four are `exerion`, which no longer overwrites its own data, `ddribble`, and `bloxeed` and `gground`, which differ from run to run in bf17 too.

### Speed (bf12)

Average time per frame on an RG35XX Pro (Cortex-A53, default clock governor, no display, 2,400 frames with buttons pressed). A frame has to fit in 16.7 ms.

| Set | bf11 | bf12 |
|---|---|---|
| `vf` | 14.0 ms | 13.6 ms |
| `radr` | 20.3 ms | 12.8 ms |
| `radm` | 22.7 ms | 15.1 ms |

- In RetroArch, with the CPU fixed at its highest clock (1.5 GHz), `vf` holds 60 fps, `radr` stays between 57 and 60 fps, and `radm` between 54 and 57 fps in the races.
- Across the 261 sets we could run in a virtual machine, the average frame takes 23% less time. Part of that comes from compiler settings, not from the patch: see [Build from source](#build-from-source).
- The optimizations do not change the picture. We ran the same 261 sets for 3,000 frames each and compared every frame with a build of the same source without them: no difference. Saving a state, running 90 frames, loading it and running them again gives the same result as bf11 did.
- Compared with bf11 itself, 13 sets (`vf` among them) differ slightly after a few hundred frames. That comes only from `-ffp-contract=off`: built with bf11's settings, the new source gives bf11's exact frames. So use the **same build on both devices** for netplay.

### How it was tested

Every test used the same method. The host (A) runs 20 s or 60 s and saves a state. A guest (B) in a **fresh process** starts the same ROM, runs 2 frames, then loads that state. With no input, 300 frames are run, and a hash of each raw frame is compared with the host's (`300/300` means not one frame differs). We also compared the host's own video with the core before the fix, to check that the emulation itself was not changed. These tests ran on a Mac and in a virtual machine; real-device tests were done separately.

| Patch | Result |
|---|---|
| 0001 | 26 sets tested (the 23 sets reported with a blank guest screen, plus 3 of the 4 control sets; the fourth cannot save states at all). On the stock core, 22 sets showed a diverging guest screen. After the fix, all 26 sets × (20 s, 60 s) = 52 conditions gave 300/300. With the guest run for 120 frames first: 52/52. Loading the same state three more times: 156/156. Host video, stock core versus fixed core: identical in 52/52. Loading after a reset and scenes after cassette loading were identical too. |
| 0002 | One-line fix. 13 of the 215 two-or-more-player MAME 2003-Plus games on our game list failed netplay setup because of the flag clash. After the fix, 11 of them connect and run; the other two have very large states and run on FBNeo instead. |
| 0003 | Two sets that use the HuC6280 CPU (state taken at 20 s). `battlera`: guest screen 0/300 to 300/300, state 23,656 to 156,010 bytes. `actfancr`: 92/300 to 300/300, state 56,672 to 56,735 bytes. A control set that does not use the HuC6280 has a byte-identical state. |
| 0004 | State size drops from the 20~53 MB range to 1.6~3.2 MB (CAGE sound-board family from about 20 MB to 1.6 MB, ST-V family to 3.2 MB). Three tested sets without big read-only banks keep the same state size. |
| 0005 | One CAGE-family set (`primrage`): states taken at 20, 60, 120 and 180 s all go from 0~16/300 to 300/300. Rewinding inside one process is identical too; before the fix, the first rewind killed the process with `Unimplemented op` from the sound DSP. State size 1,589,080 to 2,273,679 bytes. |
| 0006 | 15 Atari sets plus 4 sets from other boards: the host's screen matches the 0004 build in 19 of 19 (300/300). With 0005 alone, one Atari game matched in only 2/300 and another in 195/300. |
| 0007 | `gauntlet`: 0 to 300. Two System 1 boards: `marble` 299 to 300, `roadblst` 294 to 300. The host's screen in 19 regression sets is identical to the 0006 build. State size grows by 5 bytes (`gauntlet`) and 170 bytes (System 1). |
| 0008 | 24 Vs. System sets: 22 already matched, and the 2 sets that use protection counters go from 0 to 300 (also from a 60 s state). The host's screen is identical to the 0007 build for these 24 sets and 4 more. |
| 0009 | `imgfight`, state taken at 20 s, guest audio compared with the host's (best match within ±25 ms): 0.5 s after the load the waveform is the same with this build (correlation 1.000) and not before (0.192). Later in the run both builds differ by the same amount, because other sound state (the mixer's pending samples, sample chips) is still missing. In `gaunt2` and `rodland` both builds were already above 0.99, since those games rewrite the register at almost every note. |
| 0010 | Coin held from 3 frames before the save to 3 frames after it (the guest presses it only after loading): `rodland` guest screen 1/600 → 600/600; `gaunt2` and `imgfight` were already 600/600. HD6309 boards with no input: `mx5000` from a 60 s state 0/600 → 600/600 (from 20 s: 600 in both builds), `ghostb` 600 in both. The host alone gives exactly the same video and audio as bf8 in all 14 runs (7 sets). State size grows by 120 bytes, or 128 on HD6309 boards. These runs used 600 frames instead of 300. |
| Real devices | Each time the core changed, representative games were connected on two real handhelds and the host and guest screens were compared by photo. Across several passes, all 215 two-or-more-player MAME 2003-Plus games on our game list were connected at least once (recorded 2026-10-21). bf9 (2026-10-29): installed on both devices with `install.sh --from` (the previous file went to `hanbang_cores/backup/`); `rodland` over netplay connected, and of two pairs of simultaneous screenshots the second was identical (the first differed only by moving sprites, the shots being a fraction of a second apart). A mahjong game through [`arcade-mahjong-pad`](../arcade-mahjong-pad/) starts on bf9. |
| 0012 | `vf`, states taken after 300 and 900 frames, guest rolling back 0, 3, 5 or 7 frames at a time: the guest's screen hashes match the host's in every run. Before the fix, the guest process ended with exit code 0 when it rolled back 3 frames. On two real devices, three netplay sessions out of three connected and stayed on the same screen (2026-12-25). The device test used the same source plus four more ROM sets of ours. |
| 0022 | 1,474 sets, saved after 1,500 frames with random buttons and loaded in a new process at frame 40, 300 frames compared. We count a set as fine when at most 3 pictures and 2 pieces of sound differ: 1,066 sets with bf17, 1,354 with bf18. With no difference at all it is 1,033 and 1,337. Saved after 1,300 frames and loaded at frame 900, it was 1,197 and 1,378 (by the first count). 31 sets cannot save a state at all, before and after; `bigtwin`, `drgnmst`, `exerion` and `ddribble` could not with bf17 and can now. This looks at one scene of each set, so it does not find everything: `robocop` passed it with bf17 too. The 11 games named above were also saved at four moments and compared for 900 frames: 88 of 88 runs show the same picture. States of bf17 load in all 1,439 sets where bf17 could save one, and only 14 Namco System 1 games crash after that, as they did with bf17. This was done in a virtual machine. On an RG35XX Pro we did it by hand with `robocop`, `amidar` and `megazone`: save, play on, load. For `robocop` we also closed RetroArch in between, and the background is there now. |
| 0023 | We unpacked the graphics of 270 sets both ways, 862 million pixels, and the result was the same byte for byte. Then 266 sets ran for 4,100 frames with the same buttons before and after the change: no picture and no sound differed, and the states load both ways. On an RG35XX Pro, from choosing the game to its first picture (second start, so the ROMs were still in memory): `fromanc4` 20.6 to 8.5 seconds, `fromancr` 15.7 to 7.3, `groundfx` 10.5 to 7.0, `undrfire` 10.4 to 6.9, `salmndr2` 7.7 to 6.5. Games with few graphics start as before. |
| 0024 | 265 sets ran for 4,100 frames before and after the change with the same buttons: no picture and no sound differed, and states load both ways except into the older build where 0024 added a value. In `canyon`, 337 of the 400 frames after a load used to sound different and one does now; in `genpeitd` it went from 16 to 1. |
| 0025 | 267 sets: save, reset, load, then 200 frames next to a run without the reset. The pictures are the same in all of them. In `nstocker` and `undrfire` the crosshair stays hidden after a reset until the gun moves, as it is meant to. |
| 0026 to 0028 | 266 sets ran for 4,100 frames before and after the change with the same buttons on both pads. Apart from the 40 games in which pad 2 counts as pad 1 now, only `jailbrek`, `mx5000`, `polaris`, `rungun` and `brutforc` differ, whose switches or coins were changed. The states of the version before all load. |
| 0029 | A Linux VM rejected a bf17 state in `pacmania` and kept running. With new states in `pacmania`, `dspirit`, `robocop` and `fromanc2`, replay matched video and audio for 70 frames and the final state. |

### Known limits

- Apart from the coin test for 0010, the tests are input-free. Two-player input, latency, rewind and audio sync were only checked on representative games on the devices.
- **RetroArch 1.22 and large states:** if the guest is dropped about five seconds after joining, see the [FAQ](../../README.md#faq).
- `ghostb`: a loaded state can keep a different phase of the sound sequence. The picture is the same.
- `nstocker` and `undrfire`: when you load a state into a game that has been running for a while, a few pixels can differ.
- 89 of the 1,474 sets we ran still go on differently after a load, 64 in the picture and 25 only in the sound. In the vector games (`gravitar`, `esb`, `tacscan`, `omegrace` and others) it is a few dots. In some others the picture is plainly wrong after a load, for example `cloud9`, `battlane`, `gt97`, `timekill`, `hardhea2`, `3kokushi` and `kingball`. In `galaxian`, `dkong` and the Namco NA-1 games it is only the sound.
- Some boards have bigger states now (CAGE family: 1.59 MB to 2.27 MB; with 0022, `gdfs` and `eaglshot` need 4.2 MB more). Rewind keeps several states, so memory use rises accordingly.
- A correct state does not help if the device is too slow. The ST-V family runs at only 30~40 fps even when playing alone, and the CAGE sound-board family at about 46 fps (77% of full speed), so we do not offer those for netplay.
- A state holds up to 32 pending one-shot timers. If a game had more at that moment, the rest would be missing after a load. We don't know of a game that does.
- A state that another build of this source made loads without its one-shot timers, so the game can go on differently. For netplay use the same file on both devices.
- Drivers we could not run for lack of ROMs: `tmek` and Midway V-Unit (same DSP core). For some Atari drivers without ROMs, only the host-screen regression test was done.

## Core options

None added or changed. The only visible difference in the core info is the version label, which ends in `-blankfix1-bf21.1`.

## Install on KNULLI

Download `arcade-mame2003-plus-linux-aarch64.zip` from the [latest release](https://github.com/Squirbie/handheld-link-cores/releases/latest) and unzip it. This is how we installed it:

1. **Where the file goes:** `/userdata/system/hanbang_cores/mame2003_plus_libretro.so` (default path used by the prebuilt files), on the SD card. The file RetroArch looks for, `/usr/lib/libretro/mame2003_plus_libretro.so`, is a **symlink** to it. The core lives on the SD card because KNULLI's overlay is a RAM disk, so a big file there eats memory. If you delete that folder, some arcade games will not start.
2. **Swapping the file:** only while no game is running (EmulationStation's local web API reports `runningGame` as "NO GAME"). Copy the new file over as `mame2003_plus_libretro.so.hbnew`, check the md5, run `chmod 755`, replace the old file with `mv -f`, then `sync`. Before replacing, keep the previous file in the same folder under an old name (we used a suffix such as `.bf8`). RetroArch loads the core when a game starts, so no restart is needed.
3. **Use the same file on both devices.** Different state sizes or layouts can prevent a connection or cause a desync after joining. Compare both md5 values.
4. **Per game:** if this core is not the default for the system, add one line to `knulli.conf`: `arcade["<ROM name>.zip"].core=mame2003_plus`.
   - **Turn off the light gun mapping as well:** add `arcade.lightgun_map=0` to `knulli.conf` (or `arcade["<ROM name>.zip"].lightgun_map=0` for one game). KNULLI maps light gun buttons onto the gamepad, and this core reads both, so one press counts as two: L1 and R1 act as button 1, B presses buttons 1 and 3, Y presses buttons 3 and 4. KNULLI turns the mapping off by itself only for the stock core name `mame078plus`, not for `mame2003_plus`. Checked on the device in *Mario Bros.*: R1 made Mario jump before the change and does nothing after it. The stock MAME 2010 core (`mame0139`) needs the same line.
5. **Check:** the md5, and the version in the core info reads `61305d6-blankfix1-bf21.1`. With RetroArch logging on, games that have large banks print a `hanbang: read-only bank` line.
6. **Rolling back** · Restore your backup. Older cores may reject new states. Keep a separate copy of older states and in-game saves.

### Other devices and systems

- **The file is for aarch64 Linux only.** For Android take [`newer-base/`](newer-base/README.md), which has a ready-made file. On 32-bit ARM, x86, Windows or macOS, apply the patches to the upstream source and build for that platform.
- **glibc 2.33 or newer** (libm 2.29 or newer) is required, because it was built with GCC 12.2 on Debian 12. On older Linux, rebuild it there. It worked without problems on KNULLI.
- **Netplay was only tested with the same file on both sides.** Mixing it with the stock core or another build leaves the guest unable to join, or diverging.
- **Save states** · Namco System 1 rejects older states missing bank selectors. This includes the 14 games such as `pacmania` that crashed on a bf17 state. Other bf16 and bf17 states generally load, sometimes with temporary graphics errors due to missing values. For bf12 and bf15, also exclude `finalap2`, `finallap`, `suzuka8h`, `suzuk8h2`, `tceptor` and `tceptor2`. States from bf14, upstream or earlier builds are unsupported. bf16 and bf17 can read new states only for games where 0022, 0024 and 0028 added no fields.
- **Memory:** depending on the board, the state grows (0005) or shrinks (0004). It was tested on a device with 1 GB of RAM.
- It was tested only on the RG35XX Pro (H700) with KNULLI and RetroArch 1.22. Other front ends' netplay implementations were not checked.

### Companion scripts

Two scripts in [`knulli-scripts/`](../../knulli-scripts/) work together with this core (see [`knulli-scripts/README.md`](../../knulli-scripts/README.md) for where they go):

- [`hb_joinask.py`](../../knulli-scripts/hb_joinask.py) asks "join or play solo?" when a room for the same game is already open.
- [`netplay_sram_flush.py`](../../knulli-scripts/netplay_sram_flush.py) writes in-game saves to a file right away during netplay.

Arcade mahjong games that read their keys from a keyboard need a separate wrapper core: see [`arcade-mahjong-pad`](../arcade-mahjong-pad/).

## Build from source

We build it on Debian 12 (aarch64) with GCC 12.2.0. The commands below give a working core; the published file uses a few more compiler settings, listed after them. The result needs glibc 2.33 or newer.

```sh
git clone https://github.com/libretro/mame2003-plus-libretro.git
cd mame2003-plus-libretro
git checkout 61305d60329d6a9abf7ddad1c3657b3253c5e64d
( for p in /path/to/patches/00*.patch; do git apply "$p" || exit 1; done ) &&
make CC="gcc -ffp-contract=off"   # add -jN if you have the RAM; platform=unix is picked automatically on aarch64 Linux
# result: mame2003_plus_libretro.so
```

If a patch does not apply, `make` does not start.

- The published file (bf21.1) was built with `CC="gcc -mtune=cortex-a53 -fvisibility=hidden -ffp-contract=off"` and profile-guided optimization: a first build with `-fprofile-generate -fprofile-update=single` plays every set on our game list for 2,400 frames, and the second build uses `-fprofile-use -fprofile-partial-training`. The profile is not published, so your md5 will differ from ours.
- Keep `-ffp-contract=off`. Without it GCC merges multiplications and additions, and the geometry in `vf` comes out slightly different, which matters when two devices with different builds play together.
- **Android:** use [`newer-base/`](newer-base/README.md). If you build this older source for Android anyway, replace `-ffast-math -funroll-loops` with `-ffp-contract=off` in `jni/Android.mk` first. With `-ffast-math` the CPUs get a cycle more or less now and then, and sound and picture move against the Linux build. We have not built these 29 patches for Android.
- To check only that the source compiles on a Mac (the result is a `dylib`):
  ```sh
  make -j6 platform=osx ARCH=arm64 'CC=clang -std=gnu89 -fcommon -Dfdopen=fdopen -Wno-error=incompatible-function-pointer-types'
  ```
- If the patches are applied inside a `git` checkout, the version label in the core info becomes `<short hash>-blankfix1-bf21.1`.

## Patches

Apply them in the order of [`patches/series`](patches/series). Later patches continue in files fixed by earlier ones (`atarigen.c`: 0005, then 0006, then 0007).

| Order | File | What it does |
|---|---|---|
| 1 | `0001-state-completeness-blankfix1.patch` | Saves the CPU scheduler, persistent timers, IRQ event queue, the missing T-11 / M6809 / Z80 registers, YM2151 timers and each board's private video RAM, registers and latches; rebuilds derived caches after loading; appends `-blankfix1` to the version string (39 files, +835 / -81). |
| 2 | `0002-driver-h-game-doesnt-serialize-own-bit.patch` | Changes `GAME_DOESNT_SERIALIZE` in `src/driver.h` from `0x0420` to `0x0800`, so it no longer overlaps `GAME_IMPERFECT_SOUND` (`0x0400`) plus `GAME_WRONG_COLORS` (`0x0020`); also fixes a typo in the comment. |
| 3 | `0003-h6280-huc6270-battlera-state.patch` | Registers the HuC6280 CPU (PC, registers, eight MMR registers, timer, IRQ), the HuC6270 video chip (128 KB VRAM, registers, palette) and the driver values of the `battlera` board; rebuilds the tile, sprite and color caches after loading (3 files, +77 / -6). |
| 4 | `0004-register-banks-skip-readonly-large-banks.patch` | `register_banks()` in `mame-memory.c` leaves out banks of 1 MB or more that never appear in a write map (ROM), and logs one `hanbang: read-only bank` line per skipped bank (+12). |
| 5 | `0005-tms32031-cage-atarirle-atarigt-state.patch` | Registers the TMS32031 DSP, the CAGE sound board (latches, DMA, timers, sound buffer), the four sprite (RLE) screen buffers and the tile, color, scroll and protection state of the Atari GT board; corrects the five `UINT8` variables that `atarigen.c` registered as `INT32`; turns the VBLANK / scanline callbacks into saved persistent timers (6 files, +117 / -9). |
| 6 | `0006-atarigen-persistent-timers-atarigt-only.patch` | Uses 0005's persistent timers only on `atarigt`; every other Atari board goes back to the original `timer_set`, because the persistent timers had changed those boards' host picture (+52 / -15). |
| 7 | `0007-atari-system1-gauntlet-slapstic-atarimo-state.patch` | After loading, rebuilds the slapstic (protection chip) bank's ROM copy, the sprite display-list cache and the playfield scroll / tile bank; registers Atari System 1's priority pens, three line-interrupt timers and joystick / 6522 values. Emulation itself is unchanged, only registration and post-load handling (6 files, +85 / -1). |
| 8 | `0008-vsnes-mmc3-and-protection-state.patch` | Registers the Vs. System (NES-based) MMC3 mapper values, the hidden `last_bank` and the mirroring setting; after loading, re-applies the PRG / CHR banks and mirroring and re-installs the IRQ callback; registers the protection counters (`prot_index`, `security_counter`, `VSindex`) (`vsnes_machine.c`, +45 / -7). |
| 9 | `0009-ym2151-postload-connect-args-upstream-b52156ee.patch` | Upstream `b52156ee` (PR #2041): `ym2151_postload_refresh()` calls `set_connect(op, channel, algorithm)` in the right order (`ym2151.c`, 1 line). |
| 10 | `0010-input-port-latch-hd6309-state-upstream-32775973-6266128c.patch` | Upstream `32775973` (PR #2053): registers the latched input port values and VBLANK values (`inptport.c`, +6). From upstream `6266128c` (PR #2176), only the `hd6309.c` part: registers the D and W accumulators and `extra_cycles` (+3). |
| 11 | `0011-version-label-bf9.patch` | Changes the version suffix from `-blankfix1` to `-blankfix1-bf9` (`mame2003.c`, 1 line). |
| 12 | `0012-sega-model1-state-bf11.patch` | Sega Model 1 (`vf`): saves the geometry chip's pending function, its parameter count, half-written words and bounds, the ROM bank, the last interrupt and the sound queue; re-applies the function and the bank after loading; an empty result queue returns 0 instead of calling `exit(0)` (`model1_machine.c`, `model1.c`). Also changes the version suffix to `-bf11`. |
| 13 | `0013-segas32-mixer-v60-fetch-bf12.patch` | Sega System 32: draws each sprite row along the destination for shrunk sprites, mixes the layers from per-row visibility lists and has a fast path without blending (`segas32.c`, `segaic24.c`). V60: caches the memory block that instructions are fetched from, and drops the cache whenever a bank or memory map changes (`v60.c`, `v60mem.c`, `v60fetch.c`, `mame-memory.c`, `memory.h`). `puzznic`: reply length in entries (`taito_l.c`). Changes the version suffix to `-bf12`. |
| 14 | `0014-short-coin-pulse-bf13.patch` | A held coin button is passed on for 6 frames at most (`inptport.c`). The counters are saved in the state. Changes the version suffix to `-bf13`. |
| 15 | `0015-states-restore-correctly-bf14.patch` | Registers the values that were missing from the state in about 390 files (the generated blocks are marked `values that the driver did not register`), saves one-shot timers, sets sample banks, volumes and filters again after loading, clears every block of memory when it is allocated, keeps addresses out of the state (Irem GA20), and accepts a state that is given before the first frame. Also redraws the four background layers of `cyclwarr` and `bigfight` (`tatsumi`): page wrap-around, tile colours, opaque and priority bits. Changes the version suffix to `-bf14`. |
| 16 | `0016-sound-clicks-oki6295-tms5220-tms5110.patch` | The ADPCM (MSM6295, MSM5205), TMS5220 and TMS5110 streams never read past the samples they have just made (`adpcm.c`, `5220intf.c`, `5110intf.c`). |
| 17 | `0017-netplay-coin-press-timers-i8080-bf15.patch` | Registers the hold counters of coin and start buttons and the joystick history (`inptport.c`), the fraction of a sample carried from frame to frame (`mame2003.c`, `mixer.c`) and the interrupt enable flag of the 8080 and 8085 (`i8085.c`); keeps the order of interrupt timers after loading (`cpuint.c`); starts the Taito TC0110PCR palettes black (`taitoic.c`); does not register a region of size zero (`mame-memory.c`, the crash of `aladmdb`). The new values are optional, so older states still load. Changes the version suffix to `-bf15`. |
| 18 | `0018-toki-samples-analog-sticks-shackled-cameltry.patch` | From upstream: the sample ROM of `toki` (`toki.c`, f073a5af), analog sticks on 16-bit ports and self-centering controls (`inptport.c`, b2855ef3 and 0aaf055d), the sprite delay of `cameltry` (`taito_f2.c`, b235c48d). The last 32 KB ROM of `shackled` and `breywood` also fills the upper half of its 64 KB slot (`dec8.c`). |
| 19 | `0019-netplay-random-numbers-pia-late-items-bf16.patch` | `state_rand()` replaces `rand()` wherever a game can read the number. The 6821 PIA does not send its outputs again after loading, and it is saved in the games that never call `pia_init` too. A state that was cut short is refused. Model 1 and System 24 boards decode only the characters that differ after loading. Registers the coin lockout, what each mixer channel carries over to the next frame, the next word of the VLM5030 and other values that were missing; clears one-shot timers; `ninjakd2` keeps its overdraw going in frames that are not drawn; clears the Cave depth buffer after loading; fixes the page bookkeeping and the edge columns of Sega System 16. The new values are optional, so older states still load. Changes the version suffix to `-bf16`. |
| 20 | `0020-faster-tilemaps-namco-road.patch` | Tilemaps draw only the tiles that changed (`tilemap.c`), and the Namco road is drawn one row at a time (`namcoic.c`). The picture is the same. |
| 21 | `0021-mame-rand-null-timers-deco-colors-bf17.patch` | Saves the whole table of `mame_rand()` (`random.c`, `state.c`), keeps timers without a callback (`timer.c`), redraws the tiles when their colors change (`decocass_vidhrdw.c`) blanks the screen while the display is off (`gladiatr_vidhrdw.c`), and restores the picture of `gstriker` and `splash`. States from the earlier builds still load. |
| 22 | `0022-more-values-in-the-state-bf18.patch` | Changes 555 source files to put values into the state that were still missing: video registers and memory, sprite lists, latches and counters inside functions. Copies sound and graphics banks out of the ROM again after loading (38 places), makes decoded characters and backgrounds again (`galspnbl`, `galpanic`, `gottlieb`, `toaplan2`), gives five Alpha 68k II sets a program region as large as their memory map, gives `exerion` and five other games all the memory their map asks for, and no longer crashes when `bigtwin` or `drgnmst` saves a state or when `ddribble` starts. The new values are optional, so older states still load. Changes the version suffix to `-bf18`. |
| 23 | `0023-games-start-sooner.patch` | `src/gfxfast.c` uses tables for groups of eight or four pixels and other common layouts. Padded layouts use the original path. Skip the random fill just before freeing disposable ROM regions and use CRC alone when a reference CRC exists. |
| 24 | `0024-circuit-sounds-samples-i8035-in-the-state.patch` | Puts into the state what sound circuits, samples decoded by drivers, the I8035/I8048/N7751 and the OKIM6295 of `mouja` need to go on. The new values are optional, so older states still load. Changes the version suffix to `-bf20`. |
| 25 | `0025-states-after-a-reset.patch` | Loads a state after a reset in games that make their tilemaps while running, and writes the vectors of Namco NA-1 again at a reset. |
| 26 | `0026-a-state-draws-only-the-tiles-that-changed.patch` | After a load, draws only the tiles that came out different. |
| 27 | `0027-the-second-pad.patch` | Pad 2 works in games with one set of controls. Default switches of `jailbrek`, `mx5000`, `polaris`, Ghouls'n Ghosts, Strider, Willow and `rungun`; coins of `brutforc` and `ataxx`. |
| 28 | `0028-stick-in-the-state-bf21.patch` | Puts the position of the sticks into the states of games with analog controls. Changes the version suffix to `-bf21`. |
| 29 | `0029-check-namco-system-1-banks-before-loading.patch` | Validate the Namco System 1 bank selectors before loading. |

**Build chain** (first 8 hex digits of each md5): the stock core on the device, `9566440f` (full md5 `9566440fcc8d1825831e18f1aa3e147e`, built from the same commit, version label `61305d60`), then 0001 `9971dced`, 0002 `cd9cc09f`, 0003 `4852947b`, 0004 `427e1497`, 0005 `f6c2666f`, 0006 `48670ebc`, 0007 `f10ff081`, 0008 `30e1ebc1`, 0009 to 0011 together `5dbeaf45`, 0012 `3e89f965`, 0013 `35547bae`, 0014 and 0015 together `02bb29b6`, 0016 to 0018 `43fee284`, 0019 and 0020 `b2c85426`, 0021 `2192481b`, 0022 `636650cf`, 0023 `f0138fc1`, 0024 `87bdf978`, 0025 to 0028 together `878b5ab0` → 0029 **`19bc252a`**, the shipped file. We called these builds bf1 to bf9 and bf11 to bf21.1. The 0004 and 0005 builds were intermediate steps that were never installed on the devices, but their patches are in every later build.

**md5 of the patch files in this folder** (first 8 hex digits): 0001 `833927e3`, 0002 `1a35f0df`, 0003 `d247010c`, 0004 `646ca82d`, 0005 `dd3a13f1`, 0006 `0b6f686e`, 0007 `4d8a3c0a`, 0008 `41781480`, 0009 `0632bcfc`, 0010 `76c08faf`, 0011 `a9aa80d5`, 0012 `fb4e69e8`, 0013 `b101b393`, 0014 `21552118`, 0015 `0d48b208`, 0016 `38807dc6`, 0017 `81b57155`, 0018 `3e79642c`, 0019 `41660a39`, 0020 `bc9b5387`, 0021 `4ddce81b`, 0022 `09594c93`, 0023 `b3c973f5`, 0024 `cecf7222`, 0025 `e3ab7cab`, 0026 `31cdaa1a`, 0027 `b2f6d512`, 0028 `9f25bd63`, 0029 `11ee66e9`.

**Notes on the patch files**

- 0002 and 0004: only the header lines were normalized; the changes themselves are as they were.
- 0006 started out as a Python script. The patch was made by running the script on a source tree with 0001 to 0005 applied and saving the difference; the content is the same as the script's.
- 0008: the header was normalized and the context was cut from 3 lines to 1, so that a credit comment with a contributor's e-mail address in the original source is not copied into the patch. Applying it gives exactly the same file as the original patch.
- 0009 and 0010: copied from the upstream commits without changes. Upstream `6266128c` also covers several sound chips; only its `hd6309.c` part is in 0010.

### What is verified, and what is not

- **Verified:** all twenty-nine patches apply in order, in one go, to a clean checkout of `61305d6`, and the shipped file was built from exactly that tree (2026-12-31). The "before" file fingerprint (the `index` line) of 0001 matches that commit's file.
- **Verified:** strings in the shipped `.so` match the patches: `hanbang: read-only bank` (0004); `VSindex`, `security_counter`, `prot_index`, `mirror_reg` (0008); `HuC6270_vram`, `adpcm_toggle` (0003); `expanded_mram`, `protmode` (0005); `next_timer_scanline`, `playfield_yscroll_applied`, `trakball_cur` (0007); `cpu_scheduler` (0001); `port values` and `extra_cycles` (0010). Its version label reads `61305d6-blankfix1-bf21.1`.
- **Verified:** the source with 0001 to 0011 compiles and links on a Mac (Apple clang 21, arm64) without errors (2026-10-29, warnings off). The shipped file was built separately with GCC on aarch64 Linux, so it is a different file from that Mac `dylib`.
- **0008 detail:** the finished diff was used, not the original script version. The script alone would miss two lines (`#include "state.h"` and the `VSindex` registration) that the diff contains, which matches `VSindex` being in the shipped core.
- **Not verified:** the 0002 build (`cd9cc09f`) no longer exists as a file, so it is known from records only. The exact command line and options of the bf8 build were not recorded, and rebuilding bf8 in the same virtual machine gave a different md5 (same code size). bf9 was built with plain `make -j2` in that tree, and building it a second time gave the same md5 `5dbeaf45`. Of the 29 board files that 0001 touches, a few (the `decocass`, `leland`, `taitosj` and `williams` machine files, among others) could not be compared with upstream history because the lookup hit an API rate limit.

## Upstream status

Compared with upstream `master` on 2026-10-29; PR states checked on 2026-12-28. Four fixes have been sent and merged: 0003 as [#2177](https://github.com/libretro/mame2003-plus-libretro/pull/2177), 0004 as [#2178](https://github.com/libretro/mame2003-plus-libretro/pull/2178) (both on 2026-10-29), the `puzznic` fix as [#2261](https://github.com/libretro/mame2003-plus-libretro/pull/2261) (2026-12-25) and part of 0015 as [#2262](https://github.com/libretro/mame2003-plus-libretro/pull/2262) (2026-12-27). Patch 0014 has not been sent, and 0015 as a whole is too large and too close to our older base to send as it is. English PR drafts are in [`../MANIFEST.arcade.jsonl`](../MANIFEST.arcade.jsonl) (`upstream_pr_candidate` and `more_pr_candidates`) and are summarized in [`UPSTREAM.md`](../../UPSTREAM.md). #2262 is the part of 0015 that clears memory when it is allocated, plus a small fix in `adpcm.c`. In our own test on upstream it took the number of sets whose state changes from run to run from 42 to 0. A tester then ran 5,926 sets on x86-64 Linux, and there it went from 566 to 8.

- **0009 and 0010 come from upstream**, so there is nothing to send for them.
- **0002 is already upstream, so there is nothing to send.** We fixed the `GAME_DOESNT_SERIALIZE` overlap on 2026-10-21. Upstream made the same fix on 2026-10-24, with the same value `0x0800`: commit `ea58c97b5743c1e488dc6ba9556199bd19cf4efe`, [PR #2131](https://github.com/libretro/mame2003-plus-libretro/pull/2131) ("GAME_DOESNT_SERIALIZE: own flag bit, it was IMPERFECT_SOUND | WRONG_COLORS", related to issue #212).
- **The rest has to be re-cut first.** On the same day, upstream also merged its own timer and CPU-scheduling save-state work (PR #2133, `c47cda1f`). Our other patches were written against `61305d6` on top of our own timer work, so they must be rebased onto current upstream and retested before they can be sent.
- **0001 is not planned as one PR.** It is 39 files, and in October 2026 upstream landed overlapping work with a different approach: timers and CPU scheduling (#2133), the interrupt event queue (#2048), YM2151 timers (#2042), Z80 extra cycles (#2133), sound (#2043, #2049) and random numbers (#2132). What upstream still lacks (the M6809 and T-11 registers, the soft-reset address refresh in `state.c`, board-private video RAM and latches) would have to be rewritten and split per board.
- **Still missing upstream, and worth sending after a rebase:** 0005 and 0006 (Atari GT state and the `UINT8`-registered-as-`INT32` bug, which could go first on its own), and 0007 and 0008 (registration and post-load handling only, low risk). In the files they touch, upstream has no relevant commits after our base commit; `atarirle_vidhrdw.c` only has random-number and blood-color commits. They must be adapted to upstream's new timer-state approach, so they may not apply as they are.

## License

MAME 2003-Plus is under the classic **MAME non-commercial license** (the MAME 0.78 Usage and Distribution License). The text is in the upstream `LICENSE.md`, and this repository keeps a copy at [`LICENSES/mame2003-plus-libretro_LICENSE.md`](../../LICENSES/mame2003-plus-libretro_LICENSE.md). The patches and the modified core follow the same terms. In short:

- MAME is a non-profit project. **You may not sell the source or the binary.** Selling a device or memory card with this core on it is not allowed either.
- If you distribute a compiled binary, you must also distribute the source or tell people where to get it. The complete source of this file, with the 29 patches applied, is [`source-arcade-mame2003-plus.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-arcade-mame2003-plus.tar.xz) in the same release.
- Derivative works are allowed only if their source is freely available. They must not be called "MAME" and must make clear they are not an official distribution, which is why we call this an unofficial modified build.
- ROM images are copyrighted material. Do not distribute the emulator on the same medium as illegal ROM copies. There are no ROMs in this repository.
