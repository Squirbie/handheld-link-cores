<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# Genesis Plus GX fixes — Mega Drive netplay that stays in sync

> Genesis Plus GX with complete save states. RetroArch netplay goes back a few frames whenever it guessed the other player's buttons wrong. With the stock core the replayed frames came out a little differently every time, and in about one Mega Drive game out of six the two screens ended up showing different things.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/md-genesisplusgx-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | |
|---|---|
| Core file | `genesisplusgx_libretro.so` (linux aarch64, 6,026,104 bytes, stripped) |
| Version | `v1.7.4-302fe82-hb3` as reported by the core (core name `Genesis Plus GX`) |
| md5 | `ffd7f6bde946ffb23fea11a1a2b13163` |
| sha256 | `d28b2aa44b8165526699f75d3b5b0f10c319c4dc22a52142aad1551055842b8d` |
| Upstream | [libretro/Genesis-Plus-GX](https://github.com/libretro/Genesis-Plus-GX) @ [`302fe82`](https://github.com/libretro/Genesis-Plus-GX/commit/302fe82fccbe2e036c3e13891db6513982a497ac) (2024-02-27), the commit of KNULLI's stock core |
| License | Genesis Plus GX License: **non-commercial, so it may not be sold**, and modified versions must ship complete source (see the License section below) |
| Complete source | [`source-md-genesisplusgx.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-md-genesisplusgx.tar.xz) in the same release |
| Tested on | Anbernic RG35XX Pro · KNULLI |

## What it does

- **What was wrong.** A save state of Genesis Plus GX is meant to let you continue a game, and for that it is good enough. It leaves out a few small counters, though. Netplay asks for more: after going back, the replayed frames have to come out exactly as they do on the other device. Because of the missing counters they did not. A timer in the game ticked at a slightly different moment, the random numbers went another way, and the two players were no longer looking at the same match.
- **How often.** We ran the 82 Mega Drive games for two or more players on our list, went back eight frames every 60 frames and compared every picture a player would see with a run that never went back. **14 of the 82 games showed something different**, up to every single frame from then on. The save state was different in 81 of them. The newest upstream version we built (`5d0164b`, 2026-12-25) gave 12 and 81.
- **After the fix: 0 and 0.** The same test, starting at four different points of each game (frames 60, 600, 1500 and 3000), gives the same pictures and the same states in all 82 games. The 15 Master System games on our list are the same too.
- **SG-1000 (hb3, 2026-12-29).** An earlier version of this page said the SG-1000 games had no problem. That was wrong. Our test went back in time inside a single run of the core, and it could not show this one. In a second test another copy of the core joins a running game from its state, the way a netplay guest does, and there 14 of 32 SG-1000 games drifted apart. The state did not say whether the pause button was being held, so the two sides disagreed about when it was pressed. With the third patch all 32 stay the same.
- **The sound clicks less.** Loading a state used to empty the sound resampler, so netplay and run-ahead made small clicks. For those two uses the core now keeps the resampler as it was.
- **Playing alone is unchanged.** Without netplay or run-ahead the picture and the sound are the same as before, frame by frame.

## What we changed

Three patches on top of `302fe82`:

| Order | File | What it does |
|---|---|---|
| 1 | [`0001-vdp-fifo-timing-during-dma.patch`](patches/0001-vdp-fifo-timing-during-dma.patch) | Taken from upstream, which rewrote the timing of the VDP's write queue during DMA after our base commit. |
| 2 | [`0002-netplay-complete-states-and-sound.patch`](patches/0002-netplay-complete-states-and-sound.patch) | Ours. Completes the state and keeps the sound resampler during netplay and run-ahead. |
| 3 | [`0003-pause-button-in-the-state.patch`](patches/0003-pause-button-in-the-state.patch) | Ours. Puts the held pause button of the SG-1000 and Master System in the state. |

What the second patch adds to a state:

- the cycle of the next 68000 bus refresh. This was the main cause and touched every game;
- the cycle at which the YM2612 stops being busy;
- the button counters of the 6-button pad and of the multitap;
- whether the VDP's write queue is in byte mode, and the latched H/V counter;
- the cycle of the last Z80 instruction fetch;
- the internal state of the serial EEPROM chips (the ones some sports games save to).

These values come after everything else, behind an ID. **Old states still load**, and the stock core can load the new ones.

During netplay and run-ahead, and only then, a state also holds the cartridge's backup memory, so that a save made in a frame that is played again is not written twice. An ordinary save state still leaves your save alone.

## Core options

None added or changed.

## Install on KNULLI

Download `md-genesisplusgx-linux-aarch64.zip` from [Releases](https://github.com/Squirbie/handheld-link-cores/releases) and unzip it. It replaces the stock core under its stock name, so `knulli.conf` and the menus stay as they are. With no game running:

```sh
HB=/userdata/system/hanbang_cores/genesisplusgx_libretro.so
mkdir -p /userdata/system/hanbang_cores
cat > $HB.new < genesisplusgx_libretro.so       # check that its md5 is ffd7f6bd… first
chmod 755 $HB.new && mv -f $HB.new $HB && sync
mount -o remount,rw /
ln -sfn $HB /usr/lib/libretro/genesisplusgx_libretro.so
knulli-save-overlay
```

- **Undo.** Remove the file on the overlay side, using the overlay path: `rm /overlay/overlay/usr/lib/libretro/genesisplusgx_libretro.so && knulli-save-overlay`, then reboot. Be careful not to delete the visible path (`/usr/lib/libretro/…`) instead: the overlay then records a "whiteout" and the file disappears entirely.
- Put the **same file** on both devices for netplay. RetroArch also connects when only one of them has it, but then the two sides drift apart as before.

### Other devices and operating systems

The `.so` is for **aarch64 Linux** and is tuned for the Cortex-A53. Other CPUs and operating systems need a rebuild from the patches.

## Build from source

Save the commands as a file, for example `build.sh`, and run it with `sh build.sh`. It stops at the first command that fails, so nothing is built when a patch doesn't apply.

```sh
set -e        # stop at the first command that fails

# the patches (this repository)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/md-genesisplusgx"

# upstream at the base commit
git clone https://github.com/libretro/Genesis-Plus-GX.git
cd Genesis-Plus-GX
git checkout 302fe82fccbe2e036c3e13891db6513982a497ac

# apply the patches in order
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1

make -f Makefile.libretro platform=unix CC="cc -mcpu=cortex-a53" GIT_VERSION="-302fe82-hb3"      # Debian 12 aarch64, gcc 12
strip genesis_plus_gx_libretro.so
# KNULLI calls the file genesisplusgx_libretro.so
```

- Many files of this project have Windows line endings, and so do the patches. If you use `patch` instead of `git apply`, run it as `patch -p1 --binary`.

## Known limits

- The Game Gear link core of this project ([`gg-genesisplusgx-dual`](../gg-genesisplusgx-dual/)) is a separate file. It keeps the two consoles in step in its own way and does not need this one.
- 32X games run on another core, PicoDrive. Ours is in [`md32x-picodrive`](../md32x-picodrive/).
- Mega-CD games keep their own RAM cartridge and disc position; we only checked the ones on our list.

## Upstream status

Not sent. The original author closed a pull request for two of these values in October 2026 ([ekeeke/Genesis-Plus-GX#672](https://github.com/ekeeke/Genesis-Plus-GX/pull/672)): a state is not meant to be exact down to the cycle there, and uses such as run-ahead are a matter for the libretro version. The author also asked for no more AI-generated pull requests, and we respect that. Anyone may take these patches under the license below.

## License

Genesis Plus GX is under its own **non-commercial license** ([`LICENSES/Genesis-Plus-GX_LICENSE.txt`](../../LICENSES/Genesis-Plus-GX_LICENSE.txt)): it may not be sold or used commercially, and modified versions must come with their complete source. The complete source of this file, with the three patches already applied, is [`source-md-genesisplusgx.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-md-genesisplusgx.tar.xz) in the same release. The patches are under the same terms. If you pass the core on, pass the source on with it.
