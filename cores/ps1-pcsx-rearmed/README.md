<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# PCSX ReARMed fixes — PlayStation netplay that stays in sync

> PCSX ReARMed that counts time the same way on both devices and saves everything it needs to continue exactly. With the stock core the two screens of a netplay session could slowly show different things, for example in Tekken 3.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/ps1-pcsx-rearmed-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | |
|---|---|
| Core file | `pcsx_rearmed_libretro.so` (linux aarch64, 1,636,768 bytes) |
| Version | `r24l-9aefd42-hb1` as reported by the core (core name `PCSX-ReARMed`) |
| md5 | `2a27dec526a066f09ae30b2a89fac48e` |
| sha256 | `965f2dfb2128b293c774f8c3a5da2a1634fe11a00693781787b5dd92df4a816f` |
| Upstream | [libretro/pcsx_rearmed](https://github.com/libretro/pcsx_rearmed) @ [`9aefd42`](https://github.com/libretro/pcsx_rearmed/commit/9aefd427e47e1cdf94578e1913054bc14a44bab6) (2024-02-14), the commit of KNULLI's stock core |
| License | GPL-2.0 |
| Tested on | Anbernic RG35XX Pro · KNULLI |

## What it does

- **What was wrong.** RetroArch netplay guesses the other player's buttons, and when the guess was wrong it goes back a few frames and plays them again. The replayed frames have to come out exactly as they do on the other device. Two things got in the way. The dynamic recompiler counts a few cycles more or less for the same code depending on which piece was compiled first, and after going back the order changes. And a save state left out some values, mostly about sound and timers.
- **How often.** We took twelve games for two or more players, let a second copy of the core join a running game from its state, the way a netplay guest does, and went back eight frames every six. With the stock core **3 of the 12 drifted apart** within 600 frames: Tekken 3, Final Fantasy IX and Tales of Destiny. In Tekken 3 it was 140 of 600 frames.
- **After the fix: 0 of 12**, for the picture and for the sound. Six of them were also run with a multitap, for 900 frames from two different points, with the same result.
- **Music no longer skips when a state is loaded.** A state now holds all the CD and XA music that was waiting to be played. Before, there was only room for a part of it.
- **Playing alone.** The recompiler works as before; the change is only switched on during netplay. We ran all 50 PlayStation games on our list for 3,600 frames on the device, once with the stock core and once with this one. The picture was the same in every frame, and so was the speed.

## What we changed

Two patches on top of `9aefd42`:

| Order | File | What it does |
|---|---|---|
| 1 | [`0001-one-entry-per-block-in-netplay.patch`](patches/0001-one-entry-per-block-in-netplay.patch) | During netplay a compiled block can only be entered at its start, so the cycles it counts no longer depend on what was compiled before. |
| 2 | [`0002-complete-states.patch`](patches/0002-complete-states.patch) | Completes the save states. |

What the second patch does:

- a state now holds the waiting CD and XA samples, the kind of data in the sound interpolation buffer, the "card was changed" flags of the memory cards and the part of a cycle the CPU had left;
- loading a state no longer moves healthy timers. The code that repairs timers from old states used to touch good ones too;
- saving now does to the emulated instruction cache what loading does, so both sides continue the same way;
- the left-to-right volume of CD audio was read from the wrong register. This is a fix from upstream.

The new values fill fields that were unused or come at the end, behind an ID. **Old states still load** (we checked six games, 1,129 frames each).

## Core options

None added or changed.

## Install on KNULLI

Download `ps1-pcsx-rearmed-linux-aarch64.zip` from [Releases](https://github.com/Squirbie/handheld-link-cores/releases) and unzip it. It replaces the stock core under its stock name, so `knulli.conf` and the menus stay as they are. With no game running:

```sh
HB=/userdata/system/hanbang_cores/pcsx_rearmed_libretro.so
mkdir -p /userdata/system/hanbang_cores
cat > $HB.new < pcsx_rearmed_libretro.so       # check that its md5 is 2a27dec5… first
chmod 755 $HB.new && mv -f $HB.new $HB && sync
mount -o remount,rw /
ln -sfn $HB /usr/lib/libretro/pcsx_rearmed_libretro.so
knulli-save-overlay
```

- **Undo.** Remove the file on the overlay side, using the overlay path: `rm /overlay/overlay/usr/lib/libretro/pcsx_rearmed_libretro.so && knulli-save-overlay`, then reboot. Be careful not to delete the visible path (`/usr/lib/libretro/…`) instead: the overlay then records a "whiteout" and the file disappears entirely.
- Put the **same file** on both devices for netplay, and use the same BIOS file and disc image.

### Other devices and operating systems

The `.so` is for **aarch64 Linux** and is tuned for the Cortex-A53. Other CPUs and operating systems need a rebuild from the patches.

## Build from source

```sh
git clone https://github.com/libretro/pcsx_rearmed
cd pcsx_rearmed
git checkout 9aefd427e47e1cdf94578e1913054bc14a44bab6
git submodule update --init
patch -p1 --binary < /path/to/patches/0001-one-entry-per-block-in-netplay.patch
patch -p1 --binary < /path/to/patches/0002-complete-states.patch
make -f Makefile.libretro platform=unix CC="cc -mcpu=cortex-a53" GIT_VERSION="-9aefd42-hb1"      # Debian 12 aarch64, gcc 12
```

## Known limits

- During netplay the recompiler does a little more work. Averaged over those 50 games, a frame takes 3.0 ms on the RG35XX Pro instead of 2.6; there are 16.7 ms for one.
- States from this core and from the stock core have the same size, and each core can load the other's. The stock core just ignores the new values (checked with the same six games).
- We checked the games on our list. If another game drifts apart, please open an issue with the name of the game.

## Upstream status

Not sent yet. Upstream's current code (`e18c574`, 2026-12-13) still moves healthy timers when it loads a state; the CD volume fix is there already. We built that code with only the timer change, and in three games it did not stop the pictures from drifting, because other parts of the state are missing there too. The rest of our second patch would have to be ported to the current code first.

## License

PCSX ReARMed is under the GNU GPL version 2 ([`LICENSES/pcsx_rearmed_COPYING`](../../LICENSES/pcsx_rearmed_COPYING)), and so are these patches. The upstream commit above plus the two patches is the complete source of this file.
