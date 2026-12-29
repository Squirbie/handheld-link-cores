<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# melonDS LAN — local wireless that survives real Wi-Fi

> Source patches for melonDS's own LAN multiplayer (`src/net/LAN.cpp`), made for two handhelds on one home network. Lost or late packets no longer break the DS's wireless link, and a player whose game starts after the room was opened can still join.

[← All cores](../../README.md)

| | |
|---|---|
| What is here | source patches only, no built file |
| Upstream | [melonDS-emu/melonDS](https://github.com/melonDS-emu/melonDS) at `906e9ebb27da8c6a715cd7abab4abfe8a8d29427` |
| License | GPL-3.0-or-later (same as upstream) |
| Tested on | two Anbernic RG DS Plus (RK3568) running BananaOS 0.8.1 with BananaDS, a frontend built on this melonDS commit |

These patches are for programs that use melonDS's LAN class: melonDS itself and frontends built on it. The [melonDS DS libretro core](../ds-melonds-ds/) is a different project with its own repository. It links two devices through RetroArch netplay and does not use this code.

## What it does

- **A slow or lost packet no longer ends the link (0002, 0005, 0006).** Stock melonDS waits 25 ms for the other side, and throws away a frame older than 16 ms. Both can be set now. All queued frames are taken at once instead of one per call, and a lost frame can be sent again by ENet.
- **Joining after the room was opened (0011, 0012).** If the second player started the game after the first one had opened a room, the room did not show up or could not be entered. The host now tells a late player that its wireless is on.
- **Less waiting for each other (0003).** The host promises "nothing more from me before this time", so the client can run ahead to that point. In a test between two processes with a 5 ms round trip, a Mario Kart DS race went from 48.0 to 51.3 frames per second. Both sides need the patch and the setting.
- **Regular frames are kept (0010).** While the host waited for replies, any other frame that arrived was thrown away, so a DS that was joining had to try again.
- **Lengths and player numbers from the network are checked (0009).** Stock code used them as they came, and a bad packet could read or write outside the buffers.
- **Smaller changes.** Two devices that open a room at the same moment can see each other, and leaving takes effect at once (0001). The session's packets can be marked as voice traffic, which Wi-Fi sends first (0008). `Linked()` tells the frontend whether two consoles are really connected (0004, 0007).

## Turning it on

Patches 0001, 0009, 0011 and 0012 work by themselves. The others keep melonDS's own behavior until the frontend calls the setters, before it starts hosting or joining. These are the values BananaDS uses:

```cpp
lan.SetMPTiming(400, 0, 500);  // wait up to 400 ms, fixed; drop frames older than 500 ms
lan.SetKeepAll(true);          // ENet's throttle never drops wireless frames
lan.SetQueueFix(true);         // 0005 and 0010
lan.SetResend(true);           // 0006
lan.SetHorizon(true, 512);     // 0003
lan.SetLocalTOS(0xB8);         // 0008; 0 = no mark
```

`TakeMPStats()` returns the number of missed replies, timeouts and late frames since the last call, which helps when you compare settings.

## How to apply

Save the commands as a file, for example `apply.sh`, and run it with `sh apply.sh`. It stops at the first patch that doesn't apply.

```sh
set -e        # stop at the first command that fails

# the patches (this repository)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/ds-melonds-lan"

# upstream at the base commit
git clone https://github.com/melonDS-emu/melonDS.git
cd melonDS
git checkout 906e9ebb27da8c6a715cd7abab4abfe8a8d29427

# apply the patches in order
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1
```

Then build melonDS the way its [BUILD.md](https://github.com/melonDS-emu/melonDS/blob/906e9ebb27da8c6a715cd7abab4abfe8a8d29427/BUILD.md) says.

## What was tested

| Test | Result |
|---|---|
| Two RG DS Plus on home Wi-Fi, a Mario Kart DS race (2026-12-25) | about 60 fps on both, 0 missed replies, 0 timeouts |
| The second game started after the room was opened, same devices | the room showed up and could be entered |
| Two virtual machines, 1% packet loss and about 2 ms round trip, one race | 0 missed replies, 0 timeouts, 0 late frames |
| 14 tests with malformed packets under a memory checker | all pass; the stock source fails 9 of them |

The devices ran BananaDS with its other patches as well. On the plain upstream commit we checked that all twelve patches apply in order and that the changed files compile. We have not played with the upstream desktop program built from them.

## Credits

The horizon and the queue fixes follow the ones we first wrote for [DSperate](../ds-dsperate/). The packet checks and the kept frames follow DSperate v4.6.0 (`b7b9c6b`, `692d0d8`). DSperate is under GPL-3.0 as well.

## License

melonDS is under the GNU GPL, version 3 or (at your option) any later version, and so are these patches. The text of version 3 is in [`LICENSES/melonds-ds_LICENSE`](../../LICENSES/melonds-ds_LICENSE).
