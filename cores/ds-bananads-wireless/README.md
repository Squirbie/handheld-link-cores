<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# BananaDS: local wireless that needs no setup

> Source patches for BananaDS, the melonDS-based DS emulator of BananaOS. Two handhelds on one home network find each other for DS local wireless, can meet over Nintendo WFC "with friends", and use a direct Wi-Fi link while they play.

[← All cores](../../README.md)

| | |
|---|---|
| What is here | source patches only, no built file |
| Upstream | [Bananalinux/SuperDrastic](https://github.com/Bananalinux/SuperDrastic) at [`b735f96`](https://github.com/Bananalinux/SuperDrastic/commit/b735f96b3acf8bfaba12004c7a7d53a3e95d5355) (2026-12-03, folder `bananads/`), with [melonDS](https://github.com/melonDS-emu/melonDS) `906e9eb` |
| License | GPL-3.0-or-later (BananaDS and melonDS) |
| Tested on | two Anbernic RG DS Plus (RK3568) running BananaOS 0.8.1 |

These patches turn on and use the melonDS LAN fixes of [`ds-melonds-lan`](../ds-melonds-lan/). If you build another frontend on melonDS, that folder is the one you need, and this one shows how the settings can be wired up.

## What it does

- **No address to type.** Stock BananaDS has melonDS's LAN code, but you have to enter the other device's address, and a router may change it. With `wifi.local=auto` a game listens for about three seconds for another handheld and joins it, or opens a session itself. When the other one quits, it looks again.
- **Nintendo WFC with a friend in the same house.** Nintendo's library connects two consoles behind one router directly to each other's own address. In melonDS every DS has the same address, so each one tried to reach itself and "with friends" searched forever. Now each DS gets its own address and the packets go between the two handhelds.
- **A direct Wi-Fi link while you play.** The two handhelds ask the system's Wi-Fi program (`wpa_supplicant`) for a TDLS link, so packets skip the router. The round trip on two RG DS Plus went from 14–20 ms to about 4 ms. The link is taken down after the game, and also when it does badly.
- **Steadier wireless.** Longer waits, lost frames sent again, and the top CPU clock while two games are linked. What these do is described in [`ds-melonds-lan`](../ds-melonds-lan/).

A game that uses neither wireless nor WFC runs as before. Every part can be turned off; the settings are described in `bananads/docs/SETTINGS.md` after you apply the patches.

## What was tested

| Test | Result |
|---|---|
| Two RG DS Plus, Mario Kart DS, the second game started after the room was opened (2026-12-25) | found the room, direct link after 0.25 s, about 60 fps on both during the race, 0 missed replies |
| Two copies on a Mac with a fake `wpa_supplicant`, six sessions | the direct link came and went as it should; no request at all with the setting off |
| WFC "with friends" | tested between two copies on a computer; not yet tried on two handhelds with this version |
| These patches alone on the upstream commit (2026-12-29) | all apply, it builds on a Mac, and BananaDS's own test program passes |

The devices also ran other patches of ours that are not about playing together.

## How to apply

Save the commands as a file and run it with `sh`. It stops at the first patch that doesn't apply.

```sh
set -e        # stop at the first command that fails

git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
R="$PWD/handheld-link-cores/cores"
git clone https://github.com/Bananalinux/SuperDrastic.git
git -C SuperDrastic checkout b735f96b3acf8bfaba12004c7a7d53a3e95d5355
git clone https://github.com/melonDS-emu/melonDS.git
git -C melonDS checkout 906e9ebb27da8c6a715cd7abab4abfe8a8d29427

add() {       # add <source folder> <patch folder>
  while read -r p; do
    case "$p" in ''|'#'*) continue ;; esac
    git -C "$1" apply --whitespace=nowarn "$2/$p" || exit 1
  done < "$2/series" || exit 1
}
add SuperDrastic "$R/ds-bananads-wireless/patches/bananads"
for p in SuperDrastic/bananads/patches/melonds/*.patch; do      # BananaDS's own melonDS patches
  git -C melonDS apply --whitespace=nowarn "$PWD/$p" || exit 1
done
add melonDS "$R/ds-melonds-lan/patches"
add melonDS "$R/ds-bananads-wireless/patches/melonds"
```

Then build BananaDS as its [README](https://github.com/Bananalinux/SuperDrastic/blob/b735f96b3acf8bfaba12004c7a7d53a3e95d5355/bananads/README.md) says, with `-DBANANADS_LAN=ON`, `-DBANANADS_MELONDS_DIR=<the melonDS folder>` and `-DBANANADS_MELONDS_PATCHES=OFF` (they are applied already). LAN needs ENet; we use 1.3.18.

## Patches

For SuperDrastic, in the order of [`patches/bananads/series`](patches/bananads/series):

| Order | Patch | What it does |
|---|---|---|
| 1 | [`0001`](patches/bananads/0001-keep-the-wfc-settings-between-sessions-pr19.patch) | Keeps the Nintendo WFC settings (the friend code) when the game is closed. This is [pull request #19](https://github.com/Bananalinux/SuperDrastic/pull/19) by pixeladodev, copied because the later patches build on it |
| 2 | [`0002`](patches/bananads/0002-find-each-other-on-one-network.patch) | `wifi.local=auto`: two handhelds on one network find each other, no address to type |
| 3 | [`0003`](patches/bananads/0003-settings-for-the-wireless-waits.patch) | Settings for how long the DS wireless waits, and a log line on how the link does |
| 4 | [`0004`](patches/bananads/0004-settings-for-the-horizon.patch) | Settings for the "horizon" of [`ds-melonds-lan`](../ds-melonds-lan/) |
| 5 | [`0005`](patches/bananads/0005-top-cpu-clock-while-linked.patch) | Holds the top CPU clock while two DS radios are linked |
| 6 | [`0006`](patches/bananads/0006-queue-fix-and-longer-waits.patch) | Turns on the queue fix; waits up to 400 ms, drops frames older than 500 ms |
| 7 | [`0007`](patches/bananads/0007-send-a-lost-frame-again.patch) | A lost wireless frame is sent again |
| 8 | [`0008`](patches/bananads/0008-horizon-and-resending-on-by-default.patch) | Both of these on by default |
| 9 | [`0009`](patches/bananads/0009-cpugov-rebases-only-after-a-link.patch) | A small fix for 0005 |
| 10 | [`0010`](patches/bananads/0010-mark-wireless-packets-as-voice.patch) | Marks the packets as voice, which Wi-Fi sends first |
| 11 | [`0011`](patches/bananads/0011-two-handhelds-behind-one-router-over-wfc.patch) | `wifi.home_wfc`: two handhelds behind one router can meet over Nintendo WFC with friends |
| 12 | [`0012`](patches/bananads/0012-mark-wfc-bridge-packets-as-voice.patch) | The voice mark for those packets too |
| 13 | [`0013`](patches/bananads/0013-auto-and-home-wfc-on-by-default.patch) | `auto` and `home_wfc` on by default |
| 14 | [`0014`](patches/bananads/0014-direct-wifi-link-while-playing.patch) | `wifi.local_tdls`: a direct Wi-Fi link (TDLS) between the two while they play |
| 15 | [`0015`](patches/bananads/0015-log-the-regular-frames-kept.patch) | One more number in the log line |

For melonDS: [`0001-net-slirp-choose-the-ds-address.patch`](patches/melonds/0001-net-slirp-choose-the-ds-address.patch) lets the frontend choose the DS's address, which `wifi.home_wfc` needs.

## Upstream status

Not sent. Pull request #19 (patch 1) was still open on 2026-12-29.

## License

BananaDS and melonDS are under the GNU GPL, version 3 or (at your option) any later version, and so are these patches. The text of version 3 is in [`LICENSES/melonds-ds_LICENSE`](../../LICENSES/melonds-ds_LICENSE). The rest of SuperDrastic is under the MIT license; these patches do not touch it.
