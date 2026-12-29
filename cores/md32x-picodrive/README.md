<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# PicoDrive: 32X netplay and rewind that stay in sync

> PicoDrive with exact 32X save states. RetroArch netplay goes back a few frames whenever it guessed the other player's buttons wrong and runs them again. In *Cosmic Carnage* and *Star Wars Arcade* the repeated frames came out differently, so the two screens drifted apart. One of the causes also drew wrong sprites in *Cosmic Carnage* when playing alone.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/md32x-picodrive-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | |
|---|---|
| Core file | `picodrive_libretro.so` (linux aarch64, 2,242,872 bytes, stripped) |
| Version | `2.05-ea492cc` as reported by the core (core name `PicoDrive`) |
| md5 | `3502da39d22b92416e1cf6caaa97256b` |
| sha256 | `5bc768db04420b6b3183f627f773e0895e950201d632253b5e323a5702de5095` |
| Upstream | [libretro/picodrive](https://github.com/libretro/picodrive) @ [`ea492cc`](https://github.com/libretro/picodrive/commit/ea492ccde64acd11eb0e492001b9274d4d410d90) (2026-12-23) |
| License | PicoDrive license (MAME style): **non-commercial, so it may not be sold**, and modified versions must ship complete source (see the License section below) |
| Complete source | [`source-md32x-picodrive.tar.xz`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/source-md32x-picodrive.tar.xz) in the same release |
| Tested on | Anbernic RG35XX Pro · KNULLI, and a Linux aarch64 virtual machine |

## What it does

The 32X has two SH2 CPUs. PicoDrive translates their code to ARM code while the game runs (a recompiler) and keeps the translated blocks. Three things went wrong there:

- **Wrong code was reused.** *Cosmic Carnage* changes its own sprite code all the time. PicoDrive recognized a block it had translated before by a 16-bit sum of its contents, and many different versions of that code have the same sum. So it sometimes ran the wrong one, and sprites were drawn wrong even without netplay. The check is now a 32-bit hash that also depends on the order.
- **Time depended on the past.** How long a stretch of SH2 code ran before the other CPUs got their turn depended on which blocks had been translated earlier. A device that had just loaded a state had translated other blocks than one that had been running for minutes, so *Star Wars Arcade* went another way. As soon as a state is saved or loaded, the timing now depends only on the game and the machine state.
- **The state was not complete.** The next event time, pending interrupts, the SH2 timers, the PWM sound position and the list of addresses the CPUs wait on were missing, and after loading an interrupt came once too early. These values are in the state now.

**After the fix:** we ran 14 32X games, five Mega Drive games and one Master System game in the virtual machine and went back again and again. No picture was different. In a second test another copy of the core joined the running game from its state, with both sides saving every frame as netplay does. In all 20 games the pictures and the states were the same for 2,400 frames.

**On two RG35XX Pro** we played *Cosmic Carnage* and *Star Wars Arcade* over netplay, and both showed the same scene.

**Speed.** Playing alone takes 0.3 to 2.7% less time per frame. During netplay, frames in which a state is saved take 2.8% longer in *Virtua Fighter*.

KNULLI's stock PicoDrive is an older version. There, parts of the picture were missing in *Virtua Fighter* after loading a state. Upstream has fixed that since, so this build has that fix too.

## What we changed

Two patches on top of `ea492cc`:

| Order | File | What it does |
|---|---|---|
| 1 | [`0001-32x-states-for-netplay-and-rewind.patch`](patches/0001-32x-states-for-netplay-and-rewind.patch) | The three fixes above, in nine files (`cpu/sh2/compiler.c` and `.h`, `pico/32x/`, `pico/state.c`, `pico/pico_int.h` and `platform/libretro/libretro.c`). Translated code is also kept when a state is loaded, as long as it still matches the memory, so going back costs less. |
| 2 | [`0002-states-clear-the-unused-end-of-the-buffer.patch`](patches/0002-states-clear-the-unused-end-of-the-buffer.patch) | Clears the unused end of the state buffer, so that two states of the same frame are also equal in a frontend that reuses its buffers. RetroArch hands out cleared buffers, so nothing changes there. **The Android file has this patch, the Linux file does not** (it is older). |

A 32X state grows from 679,181 to 696,094 bytes. **Old states still load.**

## Core options

None added or changed.

## Install on KNULLI

Download `md32x-picodrive-linux-aarch64.zip` from [Releases](https://github.com/Squirbie/handheld-link-cores/releases) and unzip it. It replaces the stock core under its stock name, so `knulli.conf` and the menus stay as they are. With no game running:

```sh
HB=/userdata/system/hanbang_cores/picodrive_libretro.so
mkdir -p /userdata/system/hanbang_cores
cat > $HB.new < picodrive_libretro.so       # check that its md5 is 3502da39… first
chmod 755 $HB.new && mv -f $HB.new $HB && sync
mount -o remount,rw /
ln -sfn $HB /usr/lib/libretro/picodrive_libretro.so
knulli-save-overlay
```

- **Undo.** Remove the file on the overlay side, using the overlay path: `rm /overlay/overlay/usr/lib/libretro/picodrive_libretro.so && knulli-save-overlay`, then reboot. Be careful not to delete the visible path (`/usr/lib/libretro/…`) instead: the overlay then records a "whiteout" and the file disappears entirely.
- Put the **same file** on both devices for netplay.

### Other devices and operating systems

The `.so` is for **aarch64 Linux** with glibc 2.33 or newer and is tuned for the Cortex-A53. For Android there is a ready-made file in the [Android package](../../android/README.md). Other CPUs and operating systems need a rebuild from the patches.

## Build from source

Save the commands as a file, for example `build.sh`, and run it with `sh build.sh`. It stops at the first command that fails, so nothing is built when a patch doesn't apply.

```sh
set -e        # stop at the first command that fails

# the patches (this repository)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/md32x-picodrive"

# upstream at the base commit
git clone https://github.com/libretro/picodrive.git
cd picodrive
git checkout ea492ccde64acd11eb0e492001b9274d4d410d90
git submodule update --init --recursive

# apply the patches in order
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply --whitespace=nowarn "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1

CFLAGS="-mcpu=cortex-a53 -O3" make -f Makefile.libretro platform=unix ARCH=aarch64 GIT_REVISION=-ea492cc      # Debian 12 aarch64, gcc 12
strip picodrive_libretro.so
```

- Two of the files (`pico_int.h` and `state.c`) have Windows line endings, and so do their parts of the patch. If you use `patch` instead of `git apply`, run it as `patch -p1 --binary`.
- GCC needs a lot of memory for `cpu/fame/famec.c`, more than our 2 GB virtual machine had. In the published file that one object was compiled with clang 22 and everything else with GCC 12.
- When we compiled the whole Linux core with clang, it crashed with an illegal instruction. We did not look into the reason. The Android build below also uses clang and runs.

### Android

The official Android build file (`jni/Android.mk`) switches the SH2 recompiler **off** on arm64. Switch it on:

```sh
# NDK 28, in the patched source folder
ndk-build -C jni APP_ABI=arm64-v8a APP_PLATFORM=android-24 APP_LDFLAGS=-Wl,-z,max-page-size=16384 GIT_REVISION=-ea492cc use_sh2drc=1
# libs/arm64-v8a/libretro.so -> picodrive_libretro_android.so
```

We compared this build with the Linux file above in an arm64 Android emulator, with four 32X games (*Cosmic Carnage*, *Doom*, *Star Wars Arcade*, *Virtua Fighter*) and 2,400 frames each. With `use_sh2drc=1` picture and sound are the same as on Linux, and it runs about four times as fast as without. Without it, the picture differs from frame 60 on, so such a build cannot play together with the Linux one. We also went back eight frames every ten frames with both files, and the picture stayed the same in all four games. A state saved with the Linux file went on with the same picture for 300 frames in the Android file. We have not tried it on a real Android device or over netplay between Android and Linux.

## Known limits

- After a state is loaded, and so after going back too, the sound is not exactly the same. That was so before this patch as well. The picture is not affected.
- The 20 games mentioned above are all we checked. If another game drifts apart, please open an issue with the name of the game.
- Mega Drive games run on [`md-genesisplusgx`](../md-genesisplusgx/) by default on KNULLI. Only the 32X needs this core.

## Upstream status

Not sent yet.

## License

PicoDrive is under its own **non-commercial license**, the same terms as the old MAME license (full text in [`COPYING`](COPYING), a copy of the upstream file). In short:

- It **may not be sold or used in a commercial product or activity**. That includes selling a device, a memory card or an image that contains this core.
- Modified versions must come with their complete source, including all components. The upstream commit above with its submodules plus these patches is the complete source, and the source archive in the release holds it with both patches applied. The Linux file was built before patch 2; leave that one out and you have its exact source.
- The license text and its disclaimer must stay with every copy.

PicoDrive is (c) Dave 2004, (c) notaz 2006-2010 and (c) irixxxx 2020-2024; other authors are named in the upstream [`AUTHORS`](https://github.com/libretro/picodrive/blob/ea492ccde64acd11eb0e492001b9274d4d410d90/AUTHORS) file. The patches are under the same terms.
