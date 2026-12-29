<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# MAME 2010: save states and netplay

> MAME 2010 (MAME 0.139) with save states that hold everything the games need. RetroArch does not let you save or play over netplay with the stock core, because the core's info file says it can't. Changing only that line is not enough: many games then carry on differently from where they were saved. This build fills in the missing values, and it is faster on small CPUs.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-mame2010-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | |
|---|---|
| Core file | `mame2010_libretro.so` (linux aarch64, 68,192,376 bytes, stripped) |
| Version | `0.139 16a9093` as reported by the core (core name `MAME 2010`) |
| md5 | `d463c87b667dbf97e89256626760df96` |
| sha256 | `d20d241301e3555dbb57c39cd367eb56eaf42eb424f5c9329849d507662ba1ab` |
| Upstream | [libretro/mame2010-libretro](https://github.com/libretro/mame2010-libretro) @ [`16a9093`](https://github.com/libretro/mame2010-libretro/commit/16a9093cf0fded4895c035e7fb01e88f38eaf08d) (2026-11-22) |
| License | MAME license: **non-commercial, so it may not be sold**, and modified versions must ship complete source (see the License section below) |
| Complete source | [`source-arcade-mame2010.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-arcade-mame2010.tar.xz) in the same release |
| Tested on | Anbernic RG35XX Pro · KNULLI, and a pair of Cortex-A55 handhelds (see [How it was tested](#how-it-was-tested)) |

> **Unofficial modified build.** Please do not ask the MAME or libretro developers about problems with this build. No ROMs or BIOS files are included. The games need ROM sets of MAME 0.139.

## What it does

- **What was wrong.** RetroArch reads `savestate = "false"` in the core's info file and refuses save states, rewind and netplay. The core itself can save, but values were missing from its states: parts of the CPUs, the sound chips and the video chips, one-shot timers, and the registers of many boards. We changed only that line for eight games and loaded each state in a freshly started program. Five of them (`glfgreat`, `finalap3`, `onna34ro`, `roughrac` and `radarscp`) carried on differently.
- **After the fix.** All the games we ran carry on from a saved state exactly as the original run did, in picture and sound. That makes netplay possible, since netplay works by sending a state to the other device and by going back a few frames.
- **Faster.** Games with rotated tilemaps, Konami GX games and the Crystal System games take less time per frame (see [Speed](#speed)).
- **No messages in the way.** Two on-screen texts of the emulator no longer appear: "Coinlock disabled" and the requests to report problems to the MAME developers. The first one also made the two screens of a netplay session differ.

## What we changed

Nine patches on top of `16a9093`, applied in the order of [`patches/series`](patches/series). The Linux file above was built before patch 9 and has the first eight. The Android file has all nine.

| Order | File | What it does |
|---|---|---|
| 1 | [`0001-build-path-default-slash.patch`](patches/0001-build-path-default-slash.patch) | Makes `16a9093` compile: `path_default_slash()` was removed from libretro-common and only the macro `PATH_DEFAULT_SLASH()` is left. The same change is open upstream as [#176](https://github.com/libretro/mame2010-libretro/pull/176) by Rafael Ieda. |
| 2 | [`0002-save-states-engine.patch`](patches/0002-save-states-engine.patch) | The shared part of MAME: timers and the order in which they fire, how the CPUs take turns, sound that was mixed but not played yet, held buttons and coins, memory banks, the clock, frame skipping. States are also made faster, because their size is computed only once. |
| 3 | [`0003-save-states-cpu-and-sound-chips.patch`](patches/0003-save-states-cpu-and-sound-chips.patch) | Missing values of CPUs (68000, M6805, M6809, H8, SE3208, TMS57002), helper chips (8255, EEPROM, DS1302, MSM6242, TMP68301, i8243) and sound chips (YM2151, the FM family, C140, C352, K053260, K054539, MSM5232, MultiPCM, OKI6295, ST-0016, VRender0, discrete circuits). |
| 4 | [`0004-save-states-boards.patch`](patches/0004-save-states-boards.patch) | Missing values of boards: Namco System 2, Sega System 16, 24 and 32, Konami GX, TMNT hardware, Taito, Toaplan 2, Seta ST-0016, Atari GT, Crystal System, `ddenlovr`, `galastrm`, `realbrk`, `retofinv`, `dkong`, `vicdual` and YGV608. |
| 5 | [`0005-save-states-ram-over-rom-subsino.patch`](patches/0005-save-states-ram-over-rom-subsino.patch) | RAM that is mapped on top of a ROM was taken for part of the ROM and left out. Also registers the Subsino driver (`tisub`, `stisub`), which saved nothing at all. |
| 6 | [`0006-save-states-goldstar.patch`](patches/0006-save-states-goldstar.patch) | The registers of the Gold Star family (`goldstar`, `cmaster` and relatives). |
| 7 | [`0007-speed-tilemaps-wait-loops-konami-gx.patch`](patches/0007-speed-tilemaps-wait-loops-konami-gx.patch) | Speed: rotated tilemaps use the CPU cache better, tiles are no longer checked again when nothing changed, the 68000 skips a common wait loop, and the Konami GX sound DSP runs only while the game asks for it (nothing it computes is heard in this driver). |
| 8 | [`0008-speed-se3208-vrender0.patch`](patches/0008-speed-se3208-vrender0.patch) | Speed: faster SE3208 CPU and VRender0 drawing (`crysking`, `evosocc` and other Crystal System games). |
| 9 | [`0009-h8-flag-string-one-byte-too-short.patch`](patches/0009-h8-flag-string-one-byte-too-short.patch) | The H8 CPU code writes nine bytes into an eight-byte text buffer when a game starts. We saw no effect on Linux, but Android stops the program there, so `ncv1` crashed at the start. |

One typo in patch 7 (`maxcol` compared with the number of rows) is open upstream as [#178](https://github.com/libretro/mame2010-libretro/pull/178).

The core also needs a changed info file, [`mame2010_libretro.info`](mame2010_libretro.info). It is the stock one with two lines changed: `savestate = "true"` and `savestate_features = "deterministic"`.

## Speed

Average time per frame, core only. A frame has to fit in 16.7 ms.

| Set | Device | Before | After |
|---|---|---|---|
| `fourtrax` | Cortex-A55 handheld | 14.7 ms | 6.7 ms |
| `finalap3` | Cortex-A55 handheld | 9.8 ms | 6.0 ms |
| `crysking` | RG35XX Pro | 21.2 ms | 8.4 ms |

- `crysking` still has slow frames of 17 to 22 ms: during the first second, and then two or three in every second.
- Part of the speed comes from the compiler (profile-guided optimization, see below), not from the patches.

## How it was tested

- **On the RG35XX Pro.** The 13 games we use this core for (`ncv1`, `finalap3`, `fourtrax`, `headon`, `aceattaca`, `ddenlovr`, `renju`, `cmaster`, `realbrk` and a variant of it, `tisub`, `stisub`, `crysking`) carried on from their saved states. This was done with the builds just before this one, without patch 8. In `cmaster` a few pixels differed in 36 frames. Patch 6 came after that; with it we saved `cmaster` in RetroArch, closed the program and continued from the state.
- **32 games on the Cortex-A55 handhelds, without a display.** That build had the save state patches 1 to 4 and patch 7. A state was loaded into a newly started program, after 2 and after 60 frames. The next 300 frames were the same in picture and sound in all 32 games.
- **Going back, as netplay does.** We went back 49 times in 500 frames, in 29 of those 32 games (all but `crysking`, `evosocc` and `primrage`, see [Known limits](#known-limits)). There was no difference. `ghoxj`, `tekipaki`, `retofinv` and `galastrm` were run for 900 frames with 168 returns, also without a difference.
- **This file and the Android file, in an arm64 Android emulator.** We ran 11 games (`headon`, `cmaster`, `tisub`, `stisub`, `ncv1`, `renju`, `aceattaca`, `fourtrax`, `finalap3`, `realbrk`, `crysking`) with a small test program that presses buttons, 1,800 frames each and 900 for `crysking`. Going back eight frames every ten frames changed nothing in picture or sound, and neither did loading a state into a newly started program and playing 300 more frames. There was one exception: with the Linux file the sound of `fourtrax` came out in two slightly different versions from one run to the next, also without going back. Its picture was always the same.
- **Real netplay.** Netplay sessions between the two Cortex-A55 handhelds were compared frame by frame with that build. We have **not** played netplay sessions with exactly this file, and we have not played every game over netplay.

## Core options

None added or changed. Leave the sound sample rate alone once you have states: their size depends on it, so older ones no longer load. For netplay it has to be the same on both devices.

## Install on KNULLI

KNULLI calls this core `mame0139`, and its image has no info file under that name. So the core and the info file both get that name. Download `arcade-mame2010-linux-aarch64.zip` from [Releases](https://github.com/Squirbie/handheld-link-cores/releases) and unzip it. With no game running:

```sh
HB=/userdata/system/hanbang_cores/mame0139_libretro.so
mkdir -p /userdata/system/hanbang_cores
cat > $HB.new < mame2010_libretro.so       # check that its md5 is d463c87b… first
chmod 755 $HB.new && mv -f $HB.new $HB && sync
mount -o remount,rw /
ln -sfn $HB /usr/lib/libretro/mame0139_libretro.so
cp mame2010_libretro.info /usr/share/libretro/info/mame0139_libretro.info
rm -f /usr/share/libretro/info/core_info.cache       # RetroArch keeps the old info in here; it makes a new one
knulli-save-overlay
```

- **Choose the core per game** in `/userdata/system/knulli.conf`: `arcade["<ROM name>.zip"].core=mame0139`
- **Turn off the light gun mapping:** add `arcade.lightgun_map=0` to `knulli.conf`. KNULLI maps light gun buttons onto the gamepad and this core reads both, so one press counts as two buttons.
- **Undo.** `rm /overlay/overlay/usr/lib/libretro/mame0139_libretro.so /overlay/overlay/usr/share/libretro/info/mame0139_libretro.info && knulli-save-overlay`, then reboot. Use these overlay paths. If you delete the visible path (`/usr/lib/libretro/…`), the overlay records a "whiteout" and the stock core disappears too.
- Put the **same file** on both devices for netplay.

### Other devices and operating systems

- The `.so` is for **aarch64 Linux** with glibc 2.34 or newer and is tuned for the Cortex-A53. Elsewhere the core is called `mame2010_libretro.so`, and the info file goes next to the other info files as `mame2010_libretro.info`.
- Build for the CPU you have. A core built for the Cortex-A55 stopped at once on the Cortex-A53 of the RG35XX Pro.
- For Android there is a ready-made file in the [Android package](../../android/README.md). We ran it in an emulator only, not on a real device.
- **Don't mix the Android and the Linux file in netplay.** In the emulator the sound of 9 of the 11 games was not exactly the same in the two, and in `fourtrax` and `finalap3` the picture differed too.

## Build from source

Save the commands as a file, for example `build.sh`, and run it with `sh build.sh`. It stops at the first command that fails, so nothing is built when a patch doesn't apply.

```sh
set -e        # stop at the first command that fails

# the patches (this repository)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/arcade-mame2010"

# upstream at the base commit
git clone https://github.com/libretro/mame2010-libretro.git
cd mame2010-libretro
git checkout 16a9093cf0fded4895c035e7fb01e88f38eaf08d

# apply the patches in order
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply --whitespace=nowarn "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1

make platform=unix PTR64=1 CC="gcc -mcpu=cortex-a53" LD=g++ \
  PLATCFLAGS="-D__LIBRETRO__ -fstrict-aliasing -fno-merge-constants -DALIGN_INTS -DALIGN_SHORTS -mcpu=cortex-a53"      # Debian 12 aarch64, gcc 12
strip mame2010_libretro.so
```

- Many files of this project have Windows line endings, and so do the patches. If you use `patch` instead of `git apply`, run it as `patch -p1 --binary`.
- The published file was built twice with these options: once to record a profile while 13 games ran, and once with that profile (`-fprofile-use -fprofile-partial-training`). The profile is not published, so a file you build yourself has another md5 and is a little slower.
- To check your tree before `make`, run `git add -A && git write-tree`. With all nine patches the result is `38e91d42711c960fb9a2115ce2176edfe16d87b2`. With the first eight, the source of the Linux file, it is `968a04019d31bb6126bdbed7a923d8a8d4f8db05`.

For Android (arm64) with NDK 28, in the patched source folder:

```sh
ndk-build -C jni APP_ABI=arm64-v8a APP_PLATFORM=android-21 APP_LDFLAGS=-Wl,-z,max-page-size=16384 GIT_VERSION='" 16a9093"'
# libs/arm64-v8a/libretro.so -> mame2010_libretro_android.so
```

## Known limits

- **Too big for netplay:** a state of `crysking` and `evosocc` is 26 MB, and `primrage` needs too much time per frame. Use save states only in these.
- **Both devices need the same file.** A state remembers one-shot timers by their place in the core file, so a differently built core loads the state but leaves those timers out. Up to 32 of them are kept.
- **Don't open MAME's own menu during netplay** (R3 by default). Whether it is open is not part of the state, so the two pictures no longer match.
- **Buttons changed in MAME's own menu** are stored in a `cfg` file, and both devices need the same one. RetroArch gives a netplay guest another save folder (`.netplay` inside the normal one), so the file has to be there too. We found this in `finalap3`, where the default puts the gear shift and the gas pedal on the same button.
- We only checked the games described under [How it was tested](#how-it-was-tested). MAME 0.139 has thousands more, and other boards may still have gaps. If a game drifts apart, please open an issue with its name.
- States of the stock core do not load.

## Upstream status

- Patch 1 is open as [#176](https://github.com/libretro/mame2010-libretro/pull/176) (not ours), and the typo in patch 7 as [#178](https://github.com/libretro/mame2010-libretro/pull/178) (ours). Both were open on 2026-12-29.
- The rest has not been sent.

## License

MAME 2010 is under the **MAME license**, which is **non-commercial** (full text in [`LICENSE.txt`](LICENSE.txt), a copy of the upstream `docs/license.txt`): it may not be sold or used in a commercial product or activity, and that includes selling a device or an image that contains it. Modified versions must come with their complete source. The upstream commit above plus the first eight patches is the complete source of the Linux file, and with patch 9 that of the Android file. The source archive in the release has all nine applied. The patches are under the same terms.
