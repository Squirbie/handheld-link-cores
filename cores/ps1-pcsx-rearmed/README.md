<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# PCSX ReARMed fixes — PlayStation netplay that stays in sync

> PCSX ReARMed that counts time the same way on both devices and saves everything it needs to continue exactly. With the stock core the two screens of a netplay session could slowly show different things, for example in Tekken 3.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/ps1-pcsx-rearmed-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | |
|---|---|
| Core file | `pcsx_rearmed_libretro.so` (linux aarch64, 1,637,176 bytes) |
| Version | `r24l-9aefd42-hb6` as reported by the core (core name `PCSX-ReARMed`) |
| md5 | `0f799e00210e6bfcb999def03e54c705` |
| sha256 | `efab103c715816c8b12c2ab2d70910dac9e3c82444d0a76cbd3f78f705cf523a` |
| Upstream | [libretro/pcsx_rearmed](https://github.com/libretro/pcsx_rearmed) @ [`9aefd42`](https://github.com/libretro/pcsx_rearmed/commit/9aefd427e47e1cdf94578e1913054bc14a44bab6) (2024-02-14), the commit of KNULLI's stock core |
| License | GPL-2.0-or-later |
| Tested on | Anbernic RG35XX Pro · KNULLI |

## Which base do I need?

This folder has patches for two versions of the upstream source.

| | This page | [`newer-base/`](newer-base/README.md) |
|---|---|---|
| Upstream | `9aefd42` (2024-02) with five patches | `c881679` (2026-10) with three patches |
| Ready-made file | aarch64 Linux | [Android arm64](../../android/README.md) |
| Take it for | the RG35XX family with KNULLI | Android, or your own build on current source |

Both players need the same file. Don't mix the two bases.

## What it does

- **What was wrong.** RetroArch netplay guesses the other player's buttons, and when the guess was wrong it goes back a few frames and plays them again. The replayed frames have to come out exactly as they do on the other device. Two things got in the way. The dynamic recompiler counts a few cycles more or less for the same code depending on which piece was compiled first, and after going back the order changes. And a save state left out some values, mostly about sound and timers.
- **How often.** We took twelve games for two or more players and let a second copy of the core join a running game from its state, the way a netplay guest does. Every six frames, we rolled back eight frames and replayed them. With the stock core **3 of the 12 drifted apart** within 600 frames: Tekken 3, Final Fantasy IX and Tales of Destiny. In Tekken 3 it was 140 of 600 frames.
- **After the fix: 0 of 12**, for the picture and for the sound, from four different points and for 900 frames each.
- **Checked on two real devices.** We played Tekken 3, Let's & Go!!, Puyo Puyo Box and Final Fantasy IX between two RG35XX Pro over Wi-Fi and compared the RAM, the hardware registers and the CPU registers of every frame, 8,074 frames in all. None differed, with hundreds of replays in between.
- **If you have the file from 2026-12-29 (hb1), please update.** It asked RetroArch whether netplay was running at a moment when the answer is always no. Our test program always said yes, so we didn't notice, but on a real device the change to the recompiler never switched on. The core now asks while a state is being saved or loaded, which is when RetroArch answers.
- **An older picture could flash by.** RetroArch does not show the frames it replays. When a game draws 30 new pictures a second, a new picture can fall into one of those hidden frames, and the core then said "same as before" for the next one, so the screen kept showing the older picture. When we rolled back four frames every three frames, Final Fantasy IX showed a different picture on the two sides in 43 of 900 frames. Now it is 0.
- **Music no longer skips when a state is loaded.** A state now holds the CD and XA music that was waiting to be played, up to 14,838 queued 32-bit samples in total. Before, there was only room for a part of it. If more than that is waiting, the core saves it the old way.
- **New on the evening of 2026-12-29 (hb5).** A reset that was asked for just before a state is loaded no longer runs after the load and throws the loaded state away. And the core now refuses a state buffer that is too small. We ran all 56 PlayStation games on our list with random buttons, once with hb4 and once with hb5, and the picture was the same in every frame. Tekken 3 between two RG35XX Pro over Wi-Fi showed the same fight on both screens.
- **New on 2026-12-31 (hb6).** A sprite wider than the renderer's buffer could write past its end. That only happens with garbage commands, but it could crash the core or spoil the picture. The fix comes from upstream. We ran four games for 3,300 frames each in a virtual machine, next to hb5: picture and sound were the same in every frame.
- **Playing alone.** The recompiler works as before; the change is only switched on during netplay. We ran all 50 PlayStation games on our list for 3,600 frames on the device, once with the stock core and once with this one. The picture was the same in every frame, and so was the speed.

## What we changed

Five patches on top of `9aefd42`:

| Order | File | What it does |
|---|---|---|
| 1 | [`0001-one-entry-per-block-in-netplay.patch`](patches/0001-one-entry-per-block-in-netplay.patch) | During netplay a compiled block can only be entered at its start, so the cycles it counts no longer depend on what was compiled before. Frameskip is off during netplay, because a skipped frame isn't drawn into the video memory, and that is part of the state. |
| 2 | [`0002-complete-states.patch`](patches/0002-complete-states.patch) | Completes the save states: CD and XA music, what was left out of the sound channels, timers, the GPU registers and the size of the CD buffer. Older states still load. |
| 3 | [`0003-picture-after-replays.patch`](patches/0003-picture-after-replays.patch) | Always hands over the picture during netplay, even when it is the same as the one before. |
| 4 | [`0004-states-size-check-and-pending-reset.patch`](patches/0004-states-size-check-and-pending-reset.patch) | Checks the size of the state buffer, and a load cancels a reset that is still waiting (the second part is upstream [`67be4b2`](https://github.com/libretro/pcsx_rearmed/commit/67be4b2311a89a186d454fb5630f8f7b383b44b4)). |
| 5 | [`0005-wide-sprites-stay-in-the-block-buffer.patch`](patches/0005-wide-sprites-stay-in-the-block-buffer.patch) | Draws very wide 16-bit sprites in columns, so a row stays inside the block buffer (upstream [`6abb64e`](https://github.com/libretro/pcsx_rearmed/commit/6abb64e)). |

What the second patch does:

- a state now holds the waiting CD and XA samples (up to 14,838 queued 32-bit samples in total), the kind of data in the sound interpolation buffer, the "card was changed" flags of the memory cards and the part of a cycle the CPU had left;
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
cat > $HB.new < pcsx_rearmed_libretro.so       # check that its md5 is 0f799e00… first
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

Save the commands as a file, for example `build.sh`, and run it with `sh build.sh`. It stops at the first command that fails, so nothing is built when a patch doesn't apply.

```sh
set -e        # stop at the first command that fails

# the patches (this repository)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/ps1-pcsx-rearmed"

# upstream at the base commit
git clone https://github.com/libretro/pcsx_rearmed.git
cd pcsx_rearmed
git checkout 9aefd427e47e1cdf94578e1913054bc14a44bab6
git submodule update --init

# apply the patches in order
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1

make -f Makefile.libretro platform=unix CC="cc -mcpu=cortex-a53" GIT_VERSION="-9aefd42-hb6"      # Debian 12 aarch64, gcc 12
```

## Known limits

- During netplay the recompiler does a little more work. Averaged over those 50 games, a frame takes 3.0 ms on the RG35XX Pro instead of 2.6; there are 16.7 ms for one.
- States from this core and from the stock core have the same size, and each core can load the other's. The stock core just ignores the new values (checked with the same six games).
- We checked the games on our list. If another game drifts apart, please open an issue with the name of the game.

## Upstream status

Not sent yet. Upstream's current code (`e18c574`, 2026-12-13) still moves healthy timers when it loads a state; the CD volume fix is there already. We built that code with only the timer change, and in three games it did not stop the pictures from drifting, because other parts of the state are missing there too. The patches, ported to source from October 2026, are in [`newer-base/`](newer-base/README.md).

## License

PCSX ReARMed is under the GNU GPL, version 2 or (at your option) any later version ([`LICENSES/pcsx_rearmed_COPYING`](../../LICENSES/pcsx_rearmed_COPYING)), and so are these patches. The upstream commit above plus the five patches is the complete source of this file.
