<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# RetroArch netplay fixes: large states, a lost frame, loading a state as host, and the wrong core

> Four small source patches for RetroArch 1.22.2. They are about RetroArch itself, so they apply to netplay with any core that uses save states. Netplay takes less memory with cores that have large states, a guest no longer ends up one frame behind, the guest stays connected when the host loads a save state, and joining from the menu stays on the core that is running.

[← All cores](../../README.md)

| | |
|---|---|
| What is here | Source patches only. There is no prebuilt RetroArch in this repository or its releases |
| Upstream | [libretro/RetroArch](https://github.com/libretro/RetroArch) tag `v1.22.2`, commit [`69a4f0e`](https://github.com/libretro/RetroArch/commit/69a4f0ea1e8aaf442ae4858f2e7f2b31a1776576) (2025-11-20) |
| Files touched | `network/netplay/netplay_frontend.c`, `network/netplay/netplay_private.h`, `tasks/task_netplay_find_content.c` |
| License | GPL-3.0-or-later, the same as RetroArch |
| Tested with | two copies of RetroArch 1.22.2 built from this source, in a Linux aarch64 virtual machine |

## What it does

### 1. Less memory with large states

- **What was wrong.** During netplay RetroArch keeps one save state for every buffered frame: 62 on the guest, 124 on the host. With a small state that costs nothing. With a state of 4.25 MiB, about what PlayStation needs, it is 527 MiB on the host, and a handheld with 1 GB of RAM slows to a crawl or stops responding.
- **The fix.** The number of frames now depends on the size of the state: as many as fit in 96 MiB, but at least 10. The host still keeps twice as many as the guest. Up to about 1.5 MiB nothing changes.
- **The result.** With a test core whose state is 4.25 MiB:

  | | Stock 1.22.2 | Patched |
  |---|---|---|
  | Memory, host | 537 MiB | 196 MiB |
  | Memory, guest | 275 MiB | 102 MiB |
  | Connection | the guest was dropped early in the run | stayed up |
  | Frames compared / different | 43 / 0 | 574 / 0 |

  This is one run of each. We did not look into why the stock guest was dropped.

### 2. A guest that stays one frame behind

- **What was wrong.** When a guest receives a state for a frame it has not reached yet, RetroArch sets its frame counter one short and lets the frame that is just finishing make up for it. With input latency on, the guest can be told to wait at that same moment. Then no frame finishes, and the guest stays one frame behind for the rest of the session. Every button press lands one frame late on its side, so the two games drift apart as soon as somebody presses something. RetroArch shows no message about it.
- **When it happens.** `netplay_input_latency_frames_min` has to be 1 or more, and the state the guest receives has to be for a later frame than the one it is on. That is mostly the case in games whose state takes a while to arrive. With `netplay_check_frames` at 0 nothing corrects it afterwards.
- **The fix.** If the guest is waiting, has just been given a state or a reset, and is exactly one frame short, that frame is counted as finished.
- **The result.** See the next section. We could not make this one happen with the test core, so what we know comes from real devices.

### 3. Loading a state as host

- **What was wrong.** When the host loads a save state during netplay, RetroArch sends the guest the contents of that file. Some cores, FBNeo and MAME 2003-Plus among them, write a state of a different size during netplay than when saving to a file. The guest hangs up when the size is not the one it measured at the start.
- **The fix.** After loading, the host makes a new state from the running core and sends that, the same way it does when a guest joins.
- **The result.** With a test core that adds 4 KB to the states it saves to a file:

  | | Stock 1.22.2 | Patched |
  |---|---|---|
  | Connection | the guest was dropped | stayed up |
  | Frames compared / different | 557 / 232 | 559 / 0 |

  When the file has the same size as the netplay state, both versions stay connected with no different frames.

### 4. Joining with the wrong core

- **What was wrong.** When you join a room from RetroArch's netplay menu, RetroArch looks for a core with the name the host sent. It takes the first `.info` file with that name, even if a core of that name is running already. With two builds of one core installed, for example the old and the new FBNeo of this repository, it can switch to the other build. That one gets a save state it does not understand. We saw the guest crash right after *You have joined as player 2*.
- **The fix.** If the running core has the name the host sent, RetroArch stays on it.

## How we tested

**From source (patches 1 to 3).** We started two copies of RetroArch without video or sound in a Linux aarch64 virtual machine, one as host and one as guest, and connected them over the loopback interface. The test core and script are RetroArch's own `samples/network/netplay_e2e` from its development branch, changed so that the host can load a state, the saved file can have another size, and memory use is recorded. The core mixes both players' buttons and sticks into its memory and writes down a checksum for every frame, and the script compares the two lists. With a small state the stock and the patched version both gave 0 different frames, over 1,132 and 1,118 frames.

**On devices.** The two devices of a pair ran the same RetroArch 1.22.2 binary in which we had changed the same places in the machine code. Those binaries are not the source build above, and we do not publish them.

| Patch | Devices | What we saw |
|---|---|---|
| 1 | Anbernic RG DS Plus · BananaOS | Hosting Raiden Fighters 2 (4.56 MB per state) used to freeze the whole device. With the same limit as in the patch, 238 MB of memory stayed free and the game ran at 60 fps |
| 2 | two RG DS Plus · BananaOS | Seven arcade games (Soccer Superstars, Final Lap 3, Run and Gun 2, Rough Racer, Galactic Storm, Hot Rod, Four Trax): about 80 seconds of button presses each, every frame the same up to the last one. Before the fix no frame matched once a button had been pressed |
| 2 | two Anbernic RG35XX Pro · KNULLI | Galactic Storm: 2,453 frames differed before, none after. Nine more games on different cores gave the same button timing before and after, because the problem does not come up in them |
| 3 | two RG35XX Pro · KNULLI | We reproduced the disconnect, and after the fix eight games stayed connected |
| 4 | two RG35XX Pro · KNULLI | With several cores named FinalBurn Neo and MAME 2003-Plus installed, joining from the menu loaded the wrong one and the guest crashed. After the fix the guest stayed on the right core in FBNeo, NES, Neo Geo and mahjong games |
| 3 | two RG DS Plus · BananaOS | Snow Bros. 2, Street Fighter III: 3rd Strike and Pop'n Pop stayed connected and showed the same picture |

## What we changed

Four patches on top of `v1.22.2`, in the order of [`patches/series`](patches/series):

| Order | File | What it does |
|---|---|---|
| 1 | [`0001-fewer-buffered-frames-for-large-states.patch`](patches/0001-fewer-buffered-frames-for-large-states.patch) | Works out the number of buffered frames from the state size in `netplay_init_buffers()`, and uses the same number to decide when a device is too far ahead and has to wait |
| 2 | [`0002-count-the-frame-when-a-state-arrives-while-stalled.patch`](patches/0002-count-the-frame-when-a-state-arrives-while-stalled.patch) | One check at the top of `netplay_sync_input_post_frame()` |
| 3 | [`0003-send-a-fresh-state-after-the-host-loads-one.patch`](patches/0003-send-a-fresh-state-after-the-host-loads-one.patch) | Passes no file data on in `RARCH_NETPLAY_CTL_LOAD_SAVESTATE`, so the state is made again |
| 4 | [`0004-join-with-the-core-that-is-running.patch`](patches/0004-join-with-the-core-that-is-running.patch) | Six lines in `task_push_netplay_crc_scan()`. From source we only checked that it compiles |

Each patch also applies and compiles on its own, so you can leave one out.

## Build from source

Save the commands as a file, for example `build.sh`, and run it with `sh build.sh`. It stops at the first command that fails, so nothing is built when a patch doesn't apply.

```sh
set -e        # stop at the first command that fails

# the patches (this repository)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
P="$PWD/handheld-link-cores/frontend/retroarch-netplay/patches"

# RetroArch 1.22.2
git clone --depth 1 -b v1.22.2 https://github.com/libretro/RetroArch.git
cd RetroArch

# apply the patches in order
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$P/$p" || exit 1
done < "$P/series" || exit 1

./configure
make
```

Use the configure options of your system. If your firmware has its own RetroArch package, add the four files to its patch list. They were written for plain RetroArch 1.22.2. We have not tried them on RetroArch versions that a firmware has changed, for example the ones that turn the picture for a rotated screen.

Put the **same build** on both devices. We did not test a patched device together with an unpatched one.

## Known limits

- With large states a device waits sooner when the other one falls behind. At 4.25 MiB that is after 20 frames, a third of a second, instead of 60.
- The minimum is 10 buffered frames on the guest and 20 on the host. From about 9.6 MiB per state the memory therefore grows again.
- Cores that can only tell the size of their state after running for a while keep the usual 62 and 124 frames.
- **A guest that is much slower than the host can still be dropped when the host loads a state.** When the guest took three times as long per frame as the host (12 ms and 4 ms), it was dropped in 4 of 5 tries, with the patches and without them. RetroArch then logs `Netplay state load out of order!`. We have not fixed that.
- Large states also need time to be sent, and RetroArch 1.22 can hang up after five seconds. The [FAQ](../../README.md#faq) has a setting for that.

## Upstream status

Checked on 2026-12-29 against `master` at [`4e43908`](https://github.com/libretro/RetroArch/commit/4e4390822b7833800dceb8ac7ee0899ad6e77669). We only checked that the patches apply and that the changed file compiles. We did not run them on `master`.

| Patch | On `master` |
|---|---|
| 1 | Applies and compiles. `master` still keeps 62 and 124 frames, except for states over 32 MiB, where it no longer rewinds and keeps only one state. Not sent |
| 2 | **Do not use it there.** It applies, but does not compile, because the separate fields it reads are now bits in one flags field. `master` already handles a state that arrives ahead of the guest. The same problem after a reset is in our pull request [#20430](https://github.com/libretro/RetroArch/pull/20430), which is open |
| 3 | Applies and compiles. `master` still passes on the loaded file. Not sent |
| 4 | Not checked. Not sent |

## License

RetroArch is under the GNU GPL version 3 or later, and so are these patches. The text of the license is in [`LICENSE`](../../LICENSE).
