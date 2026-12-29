<p align="center"><a href="README.md"><img src="../../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# PCSX ReARMed fixes on newer source

> The netplay work of the [main folder](../README.md), moved to upstream's source of October 2026. Two devices that play over RetroArch netplay stay together after a guest joins and after frames are replayed. In our tests at most 2 of 600 saved states differed.

[← PCSX ReARMed](../README.md) &nbsp; [← All cores](../../../README.md)

| | |
|---|---|
| What is here | three source patches. The Android file built from them is in the [Android package](../../../android/README.md); there is no ready-made Linux file for this base |
| Upstream | [libretro/pcsx_rearmed](https://github.com/libretro/pcsx_rearmed) at [`c881679`](https://github.com/libretro/pcsx_rearmed/commit/c8816799b50388e61cfe237fe2cdbb7d8175f20a) (2026-10-02), full hash `c8816799b50388e61cfe237fe2cdbb7d8175f20a` |
| License | GPL-2.0-or-later (same as upstream) |
| Tested on | two Anbernic RG DS Plus (RK3568) with BananaOS 0.8.1. Android: only Google's arm64 emulator with Android 16, no real device |

If you have an RG35XX with KNULLI, take the ready-made file in the [main folder](../README.md). Both players need the same file; don't mix the two bases.

## What it does

The first patch does what patches 1 to 3 in the main folder do:

- During netplay a compiled block can only be entered at its start, frames are not skipped, and the picture is always handed over.
- A state holds what the stock core left out: the CD and XA sound that is waiting to be played (as much as there is room for), some flags of the sound channels, the memory cards' "card was changed" flags, the GPU registers as they were saved, and the size of the CD buffer. Healthy timers are left alone.

Three things are only needed on this newer source:

- **The compiler thread is off during netplay.** The newer recompiler works in a second thread and interprets the code until that is done, so the time it counted depended on how fast the thread was.
- **The list of compiled blocks stays out of netplay states.** It is different on each device.
- **The XA information is kept after a load** until the next save.

When no netplay state has come for 120 frames, the core goes back to its normal way of working. States made by the stock core of this version still load.

## Patches

| Order | File | What it does |
|---|---|---|
| 1 | [`0001-netplay-same-on-both-devices.patch`](patches/0001-netplay-same-on-both-devices.patch) | Everything described above |
| 2 | [`0002-states-size-check-and-pending-reset.patch`](patches/0002-states-size-check-and-pending-reset.patch) | The core wrote its whole state even when the frontend's buffer was smaller, and now refuses. A reset that was asked for before a load no longer runs after it (upstream [`67be4b2`](https://github.com/libretro/pcsx_rearmed/commit/67be4b2311a89a186d454fb5630f8f7b383b44b4)) |
| 3 | [`0003-seek-wide-sprites-and-unpolled-pads.patch`](patches/0003-seek-wide-sprites-and-unpolled-pads.patch) | Three upstream fixes: a CD seek that got stuck ([`48c793c`](https://github.com/libretro/pcsx_rearmed/commit/48c793c7be1a21932eccc1964307431508ce0c10)), writes past a buffer with very wide sprites ([`6abb64e`](https://github.com/libretro/pcsx_rearmed/commit/6abb64ed1a76c22f941e34b09e1ddcc40fb6b739)), and a pad that looked replugged after a load ([`ce0c44d`](https://github.com/libretro/pcsx_rearmed/commit/ce0c44d6c89b00792ead8960046795dcb8d7a2b0)) |

On a source that already has these upstream commits, leave out 0003 and the last part of 0002.

## What was tested

The RG DS Plus results are from the core with 0001 only.

| Test | Result |
|---|---|
| Tekken 3 and Puyo Puyo Box between two RG DS Plus, states compared | no difference |
| Ten other games for two or more players on one device, a second copy of the core joining from a state | 0 to 2 of 600 states differed in each game |
| Android arm64 build in the emulator | runs. This core is not exactly the same from one run to the next, so we could not compare the Android and the Linux build frame by frame. The differences were about as large in both |

We have not checked a session between an Android device and a Linux handheld.

## Build from source

Save the commands as a file, for example `build.sh`, and run it with `sh build.sh`. It stops at the first command that fails, so nothing is built when a patch doesn't apply.

```sh
set -e        # stop at the first command that fails

# the patches (this repository)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/ps1-pcsx-rearmed/newer-base"

# upstream at the base commit
git clone https://github.com/libretro/pcsx_rearmed.git
cd pcsx_rearmed
git checkout c8816799b50388e61cfe237fe2cdbb7d8175f20a
git submodule update --init

# apply the patches in order
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1

make -f Makefile.libretro platform=unix GIT_VERSION="-c881679-hb"
```

- `plugins/dfsound/freeze.c` has Windows line endings, and so does the patch for it. If you use `patch` instead of `git apply`, run it as `patch -p1 --binary`.
- `GIT_VERSION` sets the version text the core reports. Any other text works.

## License

PCSX ReARMed is under the GNU GPL, version 2 or (at your option) any later version ([`LICENSES/pcsx_rearmed_COPYING`](../../../LICENSES/pcsx_rearmed_COPYING)), and so are these patches.
