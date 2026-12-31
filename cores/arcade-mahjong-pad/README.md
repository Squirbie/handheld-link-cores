<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# Mahjong Pad — keyboard-only mahjong arcade games on a gamepad

> **State loading** · The MAME wrapper rejects incomplete tile or coin data after a current state. For `mjkjidai` the FBNeo wrapper saves an extra 4 KiB on Linux only after checking the mapping permissions and initial CRC.

> Two thin libretro wrapper cores that let arcade mahjong games on FBNeo and MAME 2003-Plus be played with a handheld's gamepad instead of a keyboard.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-mahjong-pad-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | |
|---|---|
| Core file | `fbneo_mj_libretro.so` (18,520 bytes), `fbneo2026_mj_libretro.so` (18,520 bytes) and `mame2003_plus_mj_libretro.so` (17,272 bytes), aarch64 Linux (all in the release zip `arcade-mahjong-pad-linux-aarch64.zip`) |
| Version | One source file, [`patches/hb_mjpad.c`](patches/hb_mjpad.c) (md5 `da20756e4663bf3d6fb5745d77a14b9a`), compiled three times with different options. The 2026.12.31 files include points 8–13 and the MAME state length check |
| md5 | `fbneo_mj_libretro.so`: `41348cdacf57738b40c17e80e7b512b9`<br>`fbneo2026_mj_libretro.so`: `22e4e05460fc9358414d399be3973673`<br>`mame2003_plus_mj_libretro.so`: `1e4f8127df6ab69fde7aef5e17c2f098`<br>sha256 of `fbneo_mj_libretro.so`: `349c1c7d3649900f0546626de5bfa63899a74edb33f27a29813090a601173503`<br>sha256 of `fbneo2026_mj_libretro.so`: `c50e4bac98d7fe764c7b67ca9e2eec5dc850972c5044a377b9a2baa8fa13b0bf`<br>sha256 of `mame2003_plus_mj_libretro.so`: `f12c65186448a92db8f39a98b4dfd721d69327684d7db1f4bdc982341186cf1b` |
| Wraps | `fbneo_libretro.so` from [arcade-fbneo](../arcade-fbneo/) (the old build, md5 `c942499fc72a61400d4e6a486841fb37`), `fbneo2026_libretro.so` from [arcade-fbneo2026](../arcade-fbneo/) (md5 `501db324df05f6f95fedcd8c8eb470f3`) and `mame2003_plus_libretro.so` from [arcade-mame2003-plus](../arcade-mame2003-plus/) (md5 `19bc252ac08fe493b1389fc39bfa39fb`). It opens them by file name, so a newer file under the same name works without rebuilding the wrapper |
| Upstream | None. This is original code: it contains no FBNeo or MAME source and loads the real core with `dlopen` at run time |
| License | The same terms as the core it wraps: the FinalBurn Neo license for `fbneo_mj` and `fbneo2026_mj`, the MAME license for `mame2003_plus_mj`. Both are non-commercial, so you may not sell them. See [License](#license) |
| Tested on | Two RG35XX Pro handhelds with KNULLI and RetroArch 1.22: one two-player mahjong game over netplay with each of the three files. The rest was checked in a Linux VM |

> No ROMs, BIOS files or saves are included in this repository; use only ROMs you own.

## What it does

Arcade mahjong games read their keys (A to N for the tiles, plus kan, pon, chi, riichi and ron) from a **keyboard only**. A handheld has no keyboard, so you could insert a coin and press start, but you could not discard a tile. These wrapper cores sit in front of the real core (FBNeo or MAME 2003-Plus). When the real core asks for the keyboard, the wrapper **answers with player 1's gamepad buttons** and draws a row of A to N cells at the bottom of the screen.

- Press left or right on the D-pad to pick a cell (A to N), then press A to discard that tile.
- In 29 of the games a gold marker with the letter sits right under the tile you picked. In other games there is a row of 14 cells at the bottom: the selected cell is gold and the others are drawn dark and translucent, so the tile graphics in the game are not hidden.
- Ron, riichi, pon, chi and kan each have their own button. Coin (SELECT) and start (START) are handled by the real core as before.
- We use it for 30 arcade games that read mahjong keys from the keyboard (23 on FBNeo, 7 on MAME 2003-Plus).
- The MAME 2003-Plus build also makes two players possible in five games that have nothing to do with mahjong: `vstennis`, `vsbball`, `balonfgt`, `wrecking` and `brutforc`. See [point 11](#what-we-changed).

### Controls

| Button | Action |
|---|---|
| Left / Right | Move the selection one cell (hold to repeat: it starts after 18 frames, then repeats every 6 frames) |
| Down / Up | Jump to the leftmost cell (A) / the rightmost cell (N, the tile you just drew) |
| A | Press the key of the selected cell (discard a tile, choose a menu item). The cell you started pressing stays held until you release |
| R2 | Press N (the tile you just drew) right away |
| B | Ron (`Z`) |
| X | Riichi (`Left Shift`) |
| Y | Pon (`Left Alt`) |
| L | Chi (`Space`) |
| R | Kan (`Left Ctrl`) |
| L2 | Show or hide the row at the bottom of the screen |
| SELECT / START | Coin / start, handled by the real core as before |

## What we changed

This is not a modification of the cores. It is a thin wrapper core placed in front of them, written as a single source file.

1. **Structure.** Both `.so` files export the `retro_*` functions of a libretro core. On first use they `dlopen` the real core and pass every call straight through to the functions found with `dlsym` (memory and cheats included). These are intercepted: `retro_set_environment` (to peek at the pixel format, `SET_PIXEL_FORMAT`), `retro_set_video_refresh` (to draw the row at the bottom), `retro_set_input_poll` / `retro_set_input_state` (to turn the pad into mahjong keys), and saving and loading a state (see 7).
2. **Input.** Keyboard queries (`RETRO_DEVICE_KEYBOARD`) from the real core are answered from player 1's pad (port 0). `A` to `N` come from the selected cell (or from R2 for N); `Z`, `LSHIFT`, `LALT`, `SPACE` and `LCTRL` come from B, X, Y, L and R. Any other query (a joystick, for example) is passed to the front end unchanged. **While the wrapper is active, a real keyboard is not forwarded to the core** (gamepad only).
3. **Video.** Software-rendered frames (`XRGB8888`, `RGB565`, `0RGB1555`) are copied, and the 14 cells are drawn into the bottom 7 rows (a 3×5 dot font; the selected cell has a `0xFEB713` gold background). Nothing is drawn if the frame is narrower than 70 or shorter than 40 pixels, or if the core uses a hardware framebuffer.
4. **When it switches on (the only difference between the two builds).**
   - **FBNeo build:** it switches on when the real core **first asks for the keyboard**. FBNeo asks only in games that have mahjong keys. The controller info (`SET_CONTROLLER_INFO`) could not be used to decide, because FBNeo removes the keyboard entry itself.
   - **MAME 2003-Plus build** (`-DHB_MJ_ALWAYS`): it is on from the start. MAME 2003-Plus asks for the keyboard whenever its input interface is `simultaneous` (the default `retropad` does not read the keyboard), and apart from the five games in point 11 this core is only used for mahjong games.
5. **Where the real core lives.** The path is set at compile time with `HB_MJ_REAL` (a string). At run time, the environment variable `HB_MJ_REAL`, if set, overrides it (meant for testing). The defaults are `/userdata/system/hanbang_cores/fbneo_libretro.so` (default path used by the prebuilt files) for the FBNeo build and `/userdata/system/hanbang_cores/mame2003_plus_libretro.so` for the MAME build. The `hb_` and `HB_` prefixes in file and symbol names just mark code we wrote; we did not rename them.
6. **What upstream does** (checked on 2026-10-29 in `libretro/FBNeo`, `src/burner/libretro/retro_input.cpp`). FBNeo binds the inputs named `mah a` to `mah n` to `RETROK_a` to `RETROK_n`, and `kan` = `LCTRL`, `pon` = `LALT`, `chi` = `SPACE`, `reach` = `LSHIFT`, `ron` = `z`. This is the same mapping the wrapper uses. The code was meant to give every player their own keyboard (port `nMaxPlayers` plus the player number), but it contains `if (nPlayer > 0) return 0;`, so **only player 1** gets keys. The comment right above points to https://github.com/finalburnneo/FBNeo/issues/2117. That is why two-player mahjong does not work on this setup (we list these games as 1 player). The wrapper answers keyboard queries from player 1's pad no matter which port they come in on.
7. **Save states.** The selected cell and the buttons that are being held go into the save state, in 16 bytes at the end. Before, loading a state took the game back but left the selection where it was, so A could discard another tile than the one that had been selected. States saved by an older version of the wrapper, or by the real core alone, still load; the selection then starts at N with no button held. A state saved with this version does not load in a wrapper from before 2026.12.29.4 or in the real core alone, because it is 16 bytes longer. Since 2026-12-30 these bytes also say whether the mahjong keys are switched on yet. Without that, a guest who had only just started the game could miss a button in the very first frame.
8. **States that are cut short** (FBNeo build, 2026-12-30). The old FBNeo build does not check how long a state is. Given one that had been cut short, it said "failed", but by then the first part was already in the game, which could make it crash or freeze soon after. The wrapper now looks at the length first. If it is wrong, nothing reaches the core and the running game goes on. A state saved during netplay can have another length than one saved alone; both still load either way. The new FBNeo build and MAME 2003-Plus check this themselves, so the wrapper hands them the state as it is.
9. **`mjkjidai`** (FBNeo build, 2026-12-30). FBNeo leaves the 4 KB of save RAM of this game out of its states, so a guest who joined a running game saw it go another way. The wrapper now puts that RAM into the state. Older states still load.
10. **Unloading** (2026-12-30). When RetroArch closes the wrapper, the real core is now closed with it. Before, the real core stayed in memory, and in our test program `mjnquest` and `mgakuen2` crashed when the wrapper was opened a second time.
11. **Two players in five games that are not mahjong** (MAME 2003-Plus build, 2026-12-30). The wrapper knows them by their ROM name. In these games it draws no row and answers no mahjong keys.
    - **`vstennis`, `vsbball`, `balonfgt`, `wrecking`** (Nintendo VS. System boards with two screens). When two players start a match, the right screen waits for its "2" button. MAME 2003-Plus reads that button only from the `=` key of a keyboard, and the player on the right screen only from pad 3, so with two pads the match never started. The wrapper now passes pad 2 on as pad 3 too and turns player 2's START into that key. It also tells the core that `input_interface` is `simultaneous`, so you do not have to set the option for these four.
    - **How to start a match:** both players insert a coin (SELECT), player 2 presses START, and presses START again when the right screen asks for it. In `vstennis`, L on either pad picks the match where both players are on one side against the computer.
    - **`brutforc`**: the core has the coin slots of players 2 and 3 the wrong way round, so player 2's coin went to player 3 and player 2 could not join. Our core has them right since `bf21` (2026-12-31), so the wrapper no longer swaps them. **Update the core and the wrapper together:** with only one of them new, the two coins are the wrong way round again.
    - In `wrecking` and `brutforc` a coin is passed on as a short pulse of fixed length, however long SELECT is held.
    - States of these games are 8 bytes longer than those of the real core. States saved with the real core alone still load.
12. **A marker right under the tile** (2026-12-31). The row at the bottom splits the whole width of the screen into 14, so its cells did not line up with the tiles and covered letters that the games themselves write there. We measured where the tiles are in 29 games (the `places` table). In these the row is gone, and only the chosen letter is shown, right under its tile. The marker is lower where there is little room below the tiles. If a game runs at another width than in the table, the row comes back.
13. **Three more games** (FBNeo build, 2026-12-31): `janjans1`, `janjans2` and `srmp4`. FBNeo lists a joystick for them, but the games do not react to the D-pad, so they need this wrapper too.

### Tested, and not tested

- **Additional check on 2026.12.31** · Use the MAME wrapper for `fromanc2`. In a Linux VM it rejected truncations of 1–15 bytes and a one-byte extension. Removing all 16 bytes yielded a valid plain core state. The older FBNeo reported zero state size for this game and crashed on reset.
- **Replay limits** · With the older FBNeo, `srmp4`, `mjnquest` and `janjans1` matched video but differed in audio across a 70-frame replay, with or without the wrapper. In front of `fbneo2026_libretro.so` (use `fbneo2026_mj` on both devices) they matched video, audio and final state in the netplay-context test for these games. Other games and older states may behave differently.
- **Tested (this version, 2026-12-30):** in a virtual machine, with 22 mahjong games on the old FBNeo build and 7 on MAME 2003-Plus.
  - We gave each FBNeo game about 150 states that were too short or too long. All of them were refused, and not one byte of the running game changed. With the version before, all four games we tried crashed or froze once more than about 1,000 bytes were missing.
  - States saved in normal play, for run-ahead and for netplay load in each other's place. The next 300 frames had the same picture and sound as when the state was loaded where it had been saved.
  - A second copy joined a running game and went back up to six frames every eight, for 600 frames. The picture was the same in every frame in all games but `mirage`, where 4 frames differ, as they did before. In `mjkjidai` 254 frames differed with the version before.
  - Without loading a state, picture and sound are the same as with the version before.
- **Tested (points 12 and 13, 2026-12-31):** in a virtual machine, with the old FBNeo build. Without the wrapper, the D-pad and four buttons changed nothing on the screen where you pick a tile. With it, we could pick and discard tiles in all three. We looked at the marker under tiles A, G and N in 27 games. In games that are not in the table the picture, the sound and the state are the same as with the version before, over 2,676 frames.
- **Tested (the five games in point 11, 2026-12-30):** in a virtual machine, with the MAME 2003-Plus core from our release.
  - In the four VS. games a match between two players starts and goes on, and in `vstennis` so does the one with both players on one side. In `brutforc` the coins of players 1, 2 and 3 go to their own places.
  - A second copy joined each running game at three different moments, after it had run for one or five seconds itself, and went back up to six frames every eight, for 600 frames. The picture was the same in every frame.
  - States of `vstennis`, `vsbball` and `balonfgt` that were saved with the real core alone load in the wrapper, and the next 900 frames have the same picture.
- **Tested (2026.12.29.4, which brought the bytes at the end of the state):** with a small stand-in core on a Mac: the selection, a held A button and the repeat timing go on the same after loading a state, states without the extra bytes load, and a state that the real core refuses leaves the selection alone. In a virtual machine we ran `mjnquest` and `mgakuen2` on both real cores. A second copy took the state of a running game and went back up to six frames every eight. With the version before that, the picture differed in 155 and in all 900 of 900 frames; with 2026.12.29.4 it was the same in every frame.
- **Tested (up to 2026.12.29.3, same key handling):** in a virtual-machine test bench that presses keys, 32 mahjong-key games (the list at that time) started and showed the mahjong table.
- **Tested (up to 2026.12.29.3):** on a device, one FBNeo mahjong game from inserting a coin and choosing 1 player, through to a game in progress and discarding tiles (including R2, left / right and L2); and two MAME mahjong games from credit, through the deal, into a game in progress.
- **Tested:** the source compiles without warnings in both configurations on a Mac (`-Wall -Wextra`, 2026-12-30). The key mapping in upstream FBNeo is the same as the wrapper's.
- **Not tested:** a whole netplay session, two-player mahjong games, FBNeo's other mahjong keys (such as `ff`), and a speed comparison with and without the wrapper. We ran this version on one RG35XX Pro with `akiss` and `mgakuen`, and saved and loaded a state in `akiss` (2026-12-30). `akiss` is slow there on the older FBNeo that ships with the system, about 28 fps. In front of the new `fbneo2026` build it runs at 59 fps (use `fbneo2026_mj`). For the five games in point 11, a wrapper with the same changes, built for our own setup, has been played on two RG35XX Pro. Of 2026.12.29.4 we only tried `fbneo_mj` there: `akiss` started over netplay on two RG35XX Pro, with the same picture and the same selected key on both (2026-12-29). With this version we started `bnstars` (`fbneo_mj`) and `fromanc2` (`mame2003_plus_mj`) over netplay on the same two devices. Both showed the same picture as the other device after the coin, START and a few presses of A (2026-12-31).

### Known limits

- **There is no two-player mahjong.** FBNeo does not read player 2's mahjong keys at all.
- The other mahjong keys that FBNeo reads (`ff`, `lc`, `bet`, `score`, `big`, `small`, `wup`) are not answered by the wrapper. Games that really need those keys cannot be played.
- Mahjong games played with a joystick (they do not use the keyboard) and some board mahjong games that have a joystick mode are better off on **plain FBNeo, without the wrapper**; we switched them back. KNULLI's config generator writes a `fbneo-dipswitch-<rom>-Controls=Joystick` line for each FBNeo game, and that line is not written when the game is launched with the wrapper core.
- Over netplay we only tried the first minute of a game. We have not played a whole round.

## Core options

| Where | Name | Value | What it does |
|---|---|---|---|
| RetroArch core option, set per game for the MAME build | `mame2003-plus_input_interface` | `simultaneous` | MAME 2003-Plus reads mahjong keys from the keyboard only in this input mode. The default, `retropad`, does not read the keyboard. The five games in point 11 do not need this line. |
| Environment variable, at run time | `HB_MJ_REAL` | The path of the real core's `.so` file | Overrides the compiled-in path (meant for testing). |
| Compile-time define | `HB_MJ_REAL` | A string path, for example `"/userdata/system/hanbang_cores/fbneo_libretro.so"` | Sets the default path of the real core. |
| Compile-time define | `HB_MJ_ALWAYS` | Defined or not | The wrapper is on from the start. It is used for the MAME build. |

## Install on KNULLI

Download `arcade-mahjong-pad-linux-aarch64.zip` from the [latest release](https://github.com/Squirbie/handheld-link-cores/releases/latest) and unzip it; it holds `fbneo_mj_libretro.so`, `fbneo2026_mj_libretro.so` and `mame2003_plus_mj_libretro.so`. The wrapper needs the real cores (see [arcade-fbneo](../arcade-fbneo/) and [arcade-mame2003-plus](../arcade-mame2003-plus/)) to be installed too. This is how we installed it:

1. **Where the files go:** put the `.so` files in `/userdata/system/hanbang_cores/` on the SD card, check the md5s, then create **symlinks** with the same names in `/usr/lib/libretro/`. The real cores, `fbneo_libretro.so`, `fbneo2026_libretro.so` (only for `fbneo2026_mj`) and `mame2003_plus_libretro.so`, must be in that same folder **under those names**, because the path is compiled into the wrapper.
2. **Info files:** a new core name needs a `.info` file. We copied the real core's `.info` and changed only `display_name`: `Arcade (FinalBurn Neo Mahjong Pad)`, `Arcade (FinalBurn Neo 2026 Mahjong Pad)` and `Arcade (MAME 2003-Plus Mahjong Pad)` (as `/usr/share/libretro/info/fbneo_mj_libretro.info`, `fbneo2026_mj_libretro.info` and `mame2003_plus_mj_libretro.info`).
3. **Saving:** the symlinks and `.info` files under `/usr` live in KNULLI's overlay, so save them with `knulli-save-overlay`.
4. **Per-game lines** (`/userdata/system/knulli.conf`) for each game chosen as described below:
   ```
   # FBNeo mahjong-key game
   arcade["<ROM name>.zip"].core=fbneo_mj
   arcade["<ROM name>.zip"].emulator=libretro

   # the same on the new FBNeo build (needs arcade-fbneo2026 too)
   arcade["<ROM name>.zip"].core=fbneo2026_mj
   arcade["<ROM name>.zip"].emulator=libretro

   # MAME 2003-Plus mahjong-key game
   arcade["<ROM name>.zip"].core=mame2003_plus_mj
   arcade["<ROM name>.zip"].emulator=libretro
   arcade["<ROM name>.zip"].retroarchcore.mame2003-plus_input_interface=simultaneous

   # the five games in point 11 (vstennis, vsbball, balonfgt, wrecking, brutforc)
   arcade["vstennis.zip"].core=mame2003_plus_mj
   arcade["vstennis.zip"].emulator=libretro
   ```
   For netplay, both devices need the same wrapper file and the same lines.
   If a game already has a different core line, check it before you touch it, and keep a copy of `knulli.conf` on the device before editing.
5. **Undo:** delete those lines for the game and it goes back to its original core.
6. It helps to list the controls (left / right, A, R2, B, X, Y, L, R, L2) in the game's menu description.

### `fbneo_mj` or `fbneo2026_mj`?

They are the same wrapper in front of different FBNeo builds. If you have [arcade-fbneo2026](../arcade-fbneo/) installed, pick `fbneo2026_mj`. On an RG35XX Pro `bnstars` ran at 25 fps with `fbneo_mj` and at 59 fps with `fbneo2026_mj`, and `akiss` went from 28 to 59. The three games under "Replay limits" also stay in sync there.

Save states are the one thing to watch. States of `akiss`, `bnstars`, `kirarast`, `suchie2`, `srmp7`, `ejsakura` and `ejanhs` made with `fbneo_mj` opened in `fbneo2026_mj` in our test. States of the other mahjong games we tried did not, so finish those games first or stay on `fbneo_mj`. For netplay, both devices need the same one.

### Choosing games

Use the wrapper only for games where the core asks for the mahjong keys on the keyboard, and for the five games in [point 11](#what-we-changed).

- FBNeo: games whose input list has names starting with `mah` (inside the core, `nMahjongKeyboards > 0`).
- MAME 2003-Plus: games with a mahjong keyboard input port (the input interface has to be `simultaneous`).
- We picked games by logging, in a virtual-machine test bench, which input codes the core asks for and looking for the mahjong keys (`A` to `N`). We check new games the same way.

### Other devices and systems

- **The files are for aarch64 Linux (glibc 2.17 or newer) only.** For any other system, build the source for that device. On Android, Windows or macOS you also have to adapt the `dlopen` path and the file extension (`.so`) to that OS.
- **The real core's path is compiled in.** Outside KNULLI, rebuild with `-DHB_MJ_REAL`, or point to the core with the environment variable `HB_MJ_REAL`.
- The real core does **not** have to be our patched build (a standard libretro core is fine, and the wrapper only makes sense for FBNeo or MAME 2003-Plus reading mahjong keys from the keyboard), but we only tested it with our own builds. For the new FBNeo build, `fbneo2026_libretro.so`, use `fbneo2026_mj`.
- The front end must be RetroArch (libretro), and the MAME build needs the core option `mame2003-plus_input_interface = simultaneous` for mahjong games.
- On a device with a keyboard you do not need it (this mode even blocks the real keyboard).

## Build from source

You need `libretro.h` (the libretro API header, which is part of [libretro-common](https://github.com/libretro/libretro-common) and the RetroArch sources). It is not included in this folder. Put the path of the folder that holds it in `LIBRETRO_INCLUDE`.

```sh
set -eu
LIBRETRO_INCLUDE="$HOME/libretro-common/include"

# FBNeo build (switches on when the real core first asks for the keyboard)
gcc -O2 -shared -fPIC -I"$LIBRETRO_INCLUDE" \
    -DHB_MJ_REAL='"/userdata/system/hanbang_cores/fbneo_libretro.so"' \
    -o fbneo_mj_libretro.so patches/hb_mjpad.c -ldl

# the same for the new FBNeo build
gcc -O2 -shared -fPIC -I"$LIBRETRO_INCLUDE" \
    -DHB_MJ_REAL='"/userdata/system/hanbang_cores/fbneo2026_libretro.so"' \
    -o fbneo2026_mj_libretro.so patches/hb_mjpad.c -ldl

# MAME 2003-Plus build (on from the start)
gcc -O2 -shared -fPIC -I"$LIBRETRO_INCLUDE" -DHB_MJ_ALWAYS \
    -DHB_MJ_REAL='"/userdata/system/hanbang_cores/mame2003_plus_libretro.so"' \
    -o mame2003_plus_mj_libretro.so patches/hb_mjpad.c -ldl
```

- Our files were made with Zig 0.15.2 (Clang 20.1.2): `zig cc -target aarch64-linux-gnu.2.17` in place of `gcc`, with `-s` added and the rest as above. They need `libc.so.6` and `libdl.so.2` (`GLIBC_2.17`). With GCC you get a file that works the same but has another md5.
- Checked: the source compiles without warnings in both configurations (`-Wall -Wextra`, 2026-12-30).

## Patches

| Order | File | What it does |
|---|---|---|
| 1 | `patches/hb_mjpad.c` | The complete wrapper source (not a patch), md5 `da20756e4663bf3d6fb5745d77a14b9a`. Both cores are built from this one file; they differ only in the compile options (`-DHB_MJ_ALWAYS` and the compiled-in path of the real core). The comments in the source are in Korean. |

## Upstream status

Nothing in upstream does what this wrapper does, and there is **nothing to send** (`worth: false` in [`../MANIFEST.arcade.jsonl`](../MANIFEST.arcade.jsonl)). The gap is on the front-end side: a gamepad has to stand in for a keyboard, and we solved that with an external wrapper built around our handheld's buttons, so there is no place in the cores to fix. FBNeo's libretro input code maps the mahjong keys to keyboard keys only and gives them to player 1 only (see above), and MAME 2003-Plus reads them through its keyboard input interface (`simultaneous`). If upstream ever wants this, a gamepad mahjong input mode in the libretro port would be the natural place for it.

## License

`hb_mjpad.c` is code we wrote. It is released under the **same terms as the core it wraps**: built as `fbneo_mj`, it follows the FinalBurn Neo license; built as `mame2003_plus_mj`, it follows the MAME license. Both are non-commercial licenses, so **you may not sell them**.

- The wrapper contains no FBNeo or MAME source; it loads the real core with `dlopen` at run time. Even so, selling a device or memory card that carries the wrapper together with the real core is not allowed, because the real core's non-commercial license applies.
- The wrapped cores keep their own licenses. The FBNeo one is the text for `74a9797`, [`74a9797_license.txt`](../arcade-fbneo/licenses/74a9797_license.txt). See [arcade-fbneo](../arcade-fbneo/README.md#license) and [arcade-mame2003-plus](../arcade-mame2003-plus/README.md#license).
- `libretro.h` (the libretro API header) is under the MIT license. It is not included in this folder.
