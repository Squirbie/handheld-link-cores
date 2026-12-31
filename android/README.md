<p align="center"><a href="README.md"><img src="../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# The cores for Android (arm64)

> The patched cores of this repository, built for the 64-bit Android version of RetroArch. They come in one zip.

[![Download](https://img.shields.io/badge/download-Android%20arm64-2f81f7?style=for-the-badge&logo=android)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/handheld-link-cores-android-arm64.zip) &nbsp; [← All cores](../README.md)

| | |
|---|---|
| Package | `handheld-link-cores-android-arm64.zip`: the cores, info files, licenses, a README and `SHA256SUMS` |
| Needs | An arm64 device with Android 7 or newer (Android 9 or newer for blueMSX) and RetroArch for arm64 |
| Built with | Android NDK 28.2.13676358, with 16 KB memory pages |
| Source | One `source-*.tar.xz` per core on the [Releases](https://github.com/Squirbie/handheld-link-cores/releases) page, with the patches applied |
| License | Per core. Six of the cores may not be sold, see [License](#license) |
| Tested on | Google's arm64 emulator with Android 16 only |

> **We have not run these files on a real Android device yet.** We also have not tried them inside the RetroArch app or in a netplay session between two Android devices. [What we did test](#what-was-tested) is below. If you try them, please open an issue and tell us how it went.

No ROMs, BIOS files or firmware are included. Please don't ask the authors of the original cores about problems with these builds.

## Files

<!-- files -->
| File | System | Name | Size | md5 | Patches |
|---|---|---|---:|---|---|
| `gambatte_libretro_android.so` | Game Boy / Color | replaces the stock core | 4.5 MB | `7762cd8899cbba9ea9ae98adc7337a5d` | [`gb-gambatte-link`](../cores/gb-gambatte-link/README.md) |
| `mgba_dual_libretro_android.so` | Game Boy Advance, link cable | new name | 1.0 MB | `9b1419a1ddee2224cd98baf613aa7d44` | [`gba-mgba-dual`](../cores/gba-mgba-dual/README.md) |
| `gpsp_libretro_android.so` | Game Boy Advance, Wireless Adapter | replaces the stock core | 777 KB | `990b02a536e46df8cb481f57410b9a8a` | [`gba-gpsp-rfu`](../cores/gba-gpsp-rfu/README.md) |
| `mednafen_wswan_dual_libretro_android.so` | WonderSwan / Color | new name | 2.3 MB | `b5d2b11d64170dc8f5f4be331289aa9a` | [`wswan-mednafen-dual`](../cores/wswan-mednafen-dual/README.md) |
| `mednafen_ngp_dual_libretro_android.so` | Neo Geo Pocket / Color | new name | 902 KB | `118bd606bb3fcd827907db766fb064fb` | [`ngp-mednafen-dual`](../cores/ngp-mednafen-dual/README.md) |
| `genesisplusgx_gg_dual_libretro_android.so` | Game Gear | new name | 12.6 MB | `7cde98a10082015407dbde8e705fdfc8` | [`gg-genesisplusgx-dual`](../cores/gg-genesisplusgx-dual/README.md) |
| `genesis_plus_gx_libretro_android.so` | Mega Drive | replaces the stock core | 6.3 MB | `3e946f0c22acbaa41da4343b2fcdf019` | [`md-genesisplusgx`](../cores/md-genesisplusgx/README.md) |
| `picodrive_libretro_android.so` | Sega 32X | replaces the stock core | 1.8 MB | `c28c60171f88d250cdc436cc02fc6f62` | [`md32x-picodrive`](../cores/md32x-picodrive/README.md) |
| `pcsx_rearmed_libretro_android.so` | PlayStation | replaces the stock core | 1.6 MB | `6aa2312c78dce8f3e6446b50b3cc6ab6` | [`ps1-pcsx-rearmed/newer-base`](../cores/ps1-pcsx-rearmed/newer-base/README.md) |
| `melondsds_libretro_android.so` | Nintendo DS | replaces the stock core | 6.3 MB | `1b31b56349a0ec0f9bc783f522faaa9a` | [`ds-melonds-ds`](../cores/ds-melonds-ds/README.md) |
| `bluemsx_libretro_android.so` | MSX | replaces the stock core | 1.9 MB | `8b22c1579684ae21b2bc6599e73b2045` | [`msx-bluemsx`](../cores/msx-bluemsx/README.md) |
| `fceumm_libretro_android.so` | NES / Famicom | replaces the stock core | 4.0 MB | `d50f5d6b3e2fc98e7f89039255ef6c00` | [`nes-fceumm-mapper14`](../cores/nes-fceumm-mapper14/README.md) |
| `dosbox_pure_libretro_android.so` | DOS | replaces the stock core | 3.4 MB | `5d9347dcb79d0f5b35bf921d7e6f4b89` | [`dos-dosbox-pure-ipx`](../cores/dos-dosbox-pure-ipx/README.md) |
| `mame2003_plus_libretro_android.so` | Arcade | replaces the stock core | 44.6 MB | `203191ca7cca6858976fd6e370f2a7d3` | [`arcade-mame2003-plus/newer-base`](../cores/arcade-mame2003-plus/newer-base/README.md) |
| `mame2010_libretro_android.so` | Arcade | replaces the stock core | 68.3 MB | `5982d8711677bd8cd7a756b06f585e4c` | [`arcade-mame2010`](../cores/arcade-mame2010/README.md) |
| `fbneo_libretro_android.so` | Arcade | replaces the stock core | 80.4 MB | `491c1ff4fda74461e59887b0017aaf21` | [`arcade-fbneo`](../cores/arcade-fbneo/README.md) |
<!-- /files -->

- **Replaces the stock core:** the file has the same name as RetroArch's own core and takes its place. If you update that core in RetroArch's updater, the stock file comes back. That is also the way to undo it.
- **New name:** the core is added next to the stock one.

## Install

The menu names are those of RetroArch 1.22.2.

1. Unzip the package on the device, for example in the Download folder.
2. In RetroArch open **Load Core › Install or Restore a Core**, go to that folder and pick a file from `cores`. Repeat this for each core you want.
3. Load a game with that core.

### Info files

RetroArch reads a small `.info` file for every core. *Install or Restore a Core* doesn't copy it, and the default folder for it is inside the app, where you can't put files.

- The four cores with a new name work without it. They are then listed under their file name.
- **For netplay with `bluemsx`, `mame2003_plus` and `mame2010` you have to do something.** RetroArch's own info files say that the save states of these cores are not good enough for netplay, and RetroArch then refuses to start it. With our patches they are. The simple way is to switch on **Settings › Core › Bypass Core Info Save States Features** on both devices. It is an advanced setting, so you may have to turn on *Show Advanced Settings* first.
- The other way is to use the files in the `info` folder of the zip. Set **Settings › Directory › Core Info** to a folder you can write to, run **Online Updater › Update Core Info Files**, copy our files over the ones in that folder and restart RetroArch.

We read these steps in RetroArch's source. We have not gone through them on a device.

## Netplay

- Both devices need the **same core file** and the same game file.
- **Android with a Linux handheld:** not tried. Don't expect it to work with MAME 2003-Plus, MAME 2010 or PlayStation. Their save states hold data that only the same file can read, or the Android file comes from newer source than the Linux package. The FBNeo file belongs to the new Linux build `fbneo2026`, not to the old `fbneo`.
- **`mgba_dual`, `mednafen_wswan_dual`, `mednafen_ngp_dual` and `genesisplusgx_gg_dual`** run two consoles with a link cable inside one core. The host sees player 1. On the device that joins, set the core option for the screen to `2P` (`mgba_dual_screen`, `wswan_dual_screen`, `ngp_dual_screen`, `gg_dual_screen`).
- The [`knulli-scripts`](../knulli-scripts/) don't run on Android. So there is no window that asks whether to join, and the four dual cores keep player 2's save on the host's device instead of handing it to the guest.

## What was tested

A small test program loaded each core in the Android 16 emulator (arm64), pressed the same buttons as on Linux, and compared picture and sound every 60 frames.

| Core | Result |
|---|---|
| `gambatte` | 4 games, same picture and sound as the Linux file. The new file was also compared with the one before it in 11 games, saving and loading included: same |
| `mgba_dual` | 3 games, same. The current file was also compared with the one before it in 4 games, and nothing differed |
| `gpsp` | 7 games, same |
| `mednafen_wswan_dual` | 6 games, same |
| `mednafen_ngp_dual` | 3 games, same |
| `genesisplusgx_gg_dual` | 3 games, same |
| `genesis_plus_gx` | 3 games, same |
| `fceumm` | hb11 matched video, audio and final state over a 70-frame replay with three games and five test ROMs. Earlier tests — 4 games, same. 50 games, each with a different mapper, were also compared with a Mac build of the same source, and they were the same. The build at that time was compared with the one before it in 18 games, saving and loading included: same |
| `bluemsx` | 6 games, same picture. In one of them the sound differed at one of the 40 points |
| `picodrive` | 4 games for the 32X and 1 for the Mega Drive, same |
| `fbneo` | Android 16 arm64 emulator, 12 games in 17 cases. The final build matched the non-PGO build on the same source. Across Linux and Android, 930 frames of video and audio matched in all cases. `invaders` had different save bytes. `konamigt` could sound different after a restore on both platforms. |
| `mame2003_plus` | hb22.1 matched video, audio and final state over a 70-frame replay with four games. Earlier tests — 49 games, same. That includes 300 frames after loading a state in a restarted core. With the file before that one, 8 games were also taken back 40 frames over and over, as netplay does, with no difference. Gamshara now and then goes a different way from one run to the next, on Android and on Linux. The build at that time was compared with the last release's in 13 games, saving and loading included: same |
| `mame2010` | 11 games. The picture was the same as with the Linux file in 9 of them and the sound in 2. Going back a few frames and loading a state changed nothing. Don't mix it with the Linux file in netplay |
| `pcsx_rearmed` | 2 games run. Even the same file does not give exactly the same frames every time, so we could not compare it with Linux. Taken back 40 frames 17 times, one game repeated them exactly. In Tekken 3, 6 of 680 pictures were different |
| `melondsds` | 4 games ran for 3,000 frames next to the file before this one. In 3 of them picture and sound were the same. The fourth, a Korean translation of Dragon Quest Monsters: Joker 2 Professional, used to stop on a black screen and now goes on. Not compared with Linux |
| `dosbox_pure` | 5 games started, ran for 1,500 frames with a save and a load, and closed again. They can't be compared with Linux frame by frame: even the same file goes a little differently each time, on Linux as well |

The link cable and netplay were not part of this. They were tested on Linux only.

The script that makes the zip also checks every file: arm64, 16 KB alignment, all functions of the libretro API, and that it only uses libraries and functions that the oldest supported Android version has.

## Different from the Linux packages

| Core | Difference |
|---|---|
| `melondsds` | Without patch [`0001`](../cores/ds-melonds-ds/patches/0001-rom-file-mapping.patch), which relies on the memory allocator of glibc. So big games need more free memory than on Linux. Software renderer only, no OpenGL |
| `dosbox_pure` | Has the stock file name. The Linux package calls the same core `dosbox_pure_hb_ipx` |
| `pcsx_rearmed` | Newer upstream source, see [`newer-base`](../cores/ps1-pcsx-rearmed/newer-base/) |
| `mame2003_plus` | Newer upstream source, see [`newer-base`](../cores/arcade-mame2003-plus/newer-base/) |
| `fbneo` | Same source and patches as the new Linux build `fbneo2026`, see [`arcade-fbneo`](../cores/arcade-fbneo/). It has the stock file name here |

## Build from source

[`build.sh`](build.sh) builds each of the files. We made the published files with it from the source archives, on a Mac. A second build in another folder gave the same bytes, so you can check them with the md5 in the table above. We have not tried it on another system. The script needs Android NDK 28.2.13676358, make and bash, and for some cores cmake, ninja or perl. Take the source archive of the core from the release page, which has the patches applied and a copy of the script:

```sh
tar xf source-gb-gambatte-link.tar.xz
cd source-gb-gambatte-link
NDK=/path/to/android-ndk ./build-android.sh gambatte gambatte-libretro
# -> out/gambatte_libretro_android.so
```

The name of the core and its folder for every other archive are in its `SOURCE.txt`. The archives of MAME 2003-Plus and PlayStation that belong to the Android files are the ones with `newer-base` in their name.

## License

Every core keeps the license of its upstream project. The texts are in the `LICENSES` folder of the zip.

- `genesisplusgx_gg_dual`, `genesis_plus_gx`, `picodrive`, `mame2003_plus`, `mame2010` and `fbneo` are **non-commercial**. You may not sell them or ship them on a device you sell.
- The others are under the GPL, `mgba_dual` under the MPL 2.0.
- The info files are changed copies from [libretro-core-info](https://github.com/libretro/libretro-core-info) (MIT).
