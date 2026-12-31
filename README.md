<p align="center"><a href="README.md"><img src="docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/banner-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/images/banner-light.svg">
    <img alt="Handheld Link Cores: link-cable and local-wireless multiplayer for two handhelds, over Wi-Fi" src="docs/images/banner-light.svg" width="100%">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/Squirbie/handheld-link-cores/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/Squirbie/handheld-link-cores?sort=date&display_name=tag&style=flat-square&label=release&color=2f81f7"></a>
  <img alt="Platform: Linux aarch64 and Android arm64" src="https://img.shields.io/badge/platform-Linux%20aarch64%20%C2%B7%20Android%20arm64-475569?style=flat-square">
  <img alt="Tested on RG35XX Pro with KNULLI" src="https://img.shields.io/badge/tested%20on-RG35XX%20Pro%20%C2%B7%20KNULLI-475569?style=flat-square">
  <img alt="20 cores plus DSperate" src="https://img.shields.io/badge/cores-20%20%2B%20DSperate-3fb950?style=flat-square">
  <a href="#license"><img alt="License: per core" src="https://img.shields.io/badge/license-per%20core-f0883e?style=flat-square"></a>
</p>

<p align="center">
  <b>Play link-cable games on two handhelds, over Wi-Fi.</b><br>
  Patched emulator cores that turn RetroArch netplay into a link cable for Game Boy, Game Boy Advance, WonderSwan, Neo Geo Pocket and Game Gear,
  DS local wireless that holds up on home Wi-Fi, netplay fixes that keep arcade and MSX in sync, and DOS IPX netplay without crashes.
</p>

<p align="center">
  <a href="#highlights">Highlights</a> ·
  <a href="#whats-inside">What's inside</a> ·
  <a href="#download">Download</a> ·
  <a href="#quick-start-knulli">Quick start</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#faq">FAQ</a> ·
  <a href="#license">License</a>
</p>

---

## Highlights

<table>
<tr>
<td width="33%" valign="top">

**🔗 A link cable over Wi-Fi**

Two consoles run inside one core in lockstep, and RetroArch netplay keeps both devices identical. GBA, WonderSwan, Neo Geo Pocket and Game Gear link-cable games behave as if a real cable were plugged in.

</td>
<td width="33%" valign="top">

**📡 DS local wireless**

DSperate (built on melonDS) links two devices over your home network with far fewer dropouts. Download play, three-player rooms and same-game matchmaking work too.

</td>
<td width="33%" valign="top">

**🎮 Game Boy link and infrared**

Gambatte paces every byte so each game's timing window is met, and it carries the Game Boy Color infrared port as well.

</td>
</tr>
<tr>
<td width="33%" valign="top">

**💾 Everyone keeps their own save**

The guest's own save plays in the host's P2 slot and goes back to the guest when the session ends. Paired versions — two different editions that link to each other — connect too.

</td>
<td width="33%" valign="top">

**🕹️ Arcade netplay that stays in sync**

MAME 2003-Plus save states now carry the scheduler, timers, IRQ queues and board memory, so guests stop drifting. FBNeo's Taito F3 states shrink from 4.8 MB to 0.63 MB.

</td>
<td width="33%" valign="top">

**🧰 Small fixes that matter**

Mega Drive, 32X and PlayStation netplay that stays in sync, MSX in-game saves that stick, work RAM for NES mappers 14 and 176, DOS IPX netplay without crashes, and arcade mahjong keys on a gamepad.

</td>
</tr>
</table>

<p align="center">
  <img src="docs/images/join-window-en.png" width="440" alt="The Join / Solo prompt: 'A room for this game is open', Host Player 1, [A] Join, [B] Solo">
</p>
<p align="center"><sub>Start the same game on the second device and it offers to join the room that is already open — no menus, no IP addresses. After 10 seconds it starts solo.</sub></p>

## Gallery

Real screens from two RG35XX Pro handhelds linked over Wi-Fi. Left is device 1 (host), right is device 2 (guest).

<table>
<tr>
<td width="50%"><img src="docs/images/gallery/compare.png" alt="How it differs from normal netplay: one shared console versus two consoles in lockstep inside one core"></td>
<td width="50%"><img src="docs/images/gallery/ds-card.png" alt="DS on a low-end single-screen handheld: 58 to 59 fps while linked, fewer Wi-Fi dropouts, popup screens"></td>
</tr>
<tr>
<td><img src="docs/images/gallery/gba-link.png" alt="GBA link cable over Wi-Fi: each handheld shows its own player in a two-player match"></td>
<td><img src="docs/images/gallery/ds-wireless.png" alt="DS local wireless: two handhelds in the same world, each on its own screen"></td>
</tr>
<tr>
<td><img src="docs/images/gallery/gb-link.png" alt="Game Boy link battle: device 1 shows 'your turn', device 2 shows 'opponent's turn'"></td>
<td><img src="docs/images/gallery/ngp-link.png" alt="Neo Geo Pocket link cable: each handheld picks its own fighter"></td>
</tr>
</table>

## What's inside

| System | Package | What it fixes | Based on |
|---|---|---|---|
| Nintendo DS | [`ds-melonds-ds`](cores/ds-melonds-ds/) | Maps large ROM files instead of loading them into RAM, so 256–512 MB games no longer run out of memory. Fixes two-device netplay waits (a real clock, and blank replies count as replies) and adds DraStic-style controls, layouts and a small picture-in-picture screen. | [melonDS DS](https://github.com/JesseTG/melonds-ds) v1.4.0 |
| Nintendo DS | [`ds-dsperate`](cores/ds-dsperate/) | Two-device local wireless over Wi-Fi without dropouts. A host with no guest plays solo, saves are fsync'd, same-game groups match automatically, three players can join, download play is fixed, and an IPC FIFO timing fix ends the white screen when no firmware dump is present. | [DSperate](https://github.com/beebono/DSperate) v3.0.3 |
| Nintendo DS | [`ds-melonds-lan`](cores/ds-melonds-lan/) | Source patches for melonDS's own LAN play on home Wi-Fi: lost or late packets no longer break the link, a late player can still join, and malformed packets are dropped. No built file. | [melonDS](https://github.com/melonDS-emu/melonDS) `906e9eb` |
| Nintendo DS | [`ds-bananads-wireless`](cores/ds-bananads-wireless/) | Source patches for BananaDS, the DS emulator of BananaOS: two handhelds find each other without typing an address, meet over Nintendo WFC in the same house, and use a direct Wi-Fi link while they play. No built file. | [SuperDrastic](https://github.com/Bananalinux/SuperDrastic) `b735f96` |
| Game Boy / Color | [`gb-gambatte-link`](cores/gb-gambatte-link/) | Uses a RetroArch netplay room as the link cable and as the GBC infrared port. Bytes are paced to fit each game's time limits, and two Gambatte bugs are fixed: a serial byte shift and a reset while the boot ROM is mapped. Since 2026-12-30 games that trade bytes in every frame, such as Tetris DX, keep their speed. | [gambatte-libretro](https://github.com/libretro/gambatte-libretro) `4041d5a` |
| Game Boy Advance | [`gba-mgba-dual`](cores/gba-mgba-dual/) | Runs two GBAs on a lockstep link cable inside one core, so link-cable games work over netplay. Linking works in any order, each player keeps their own save, paired versions link, and Single-Pak games boot player 2 from the BIOS without a cartridge. | [mgba](https://github.com/libretro/mgba) `7a12d6d` + [tangobattle/mgba](https://github.com/tangobattle/mgba) |
| Game Boy Advance | [`gba-gpsp-rfu`](cores/gba-gpsp-rfu/) | Keeps the GBA Wireless Adapter (RFU) alive through Wi-Fi lag and bursts: a 128-slot packet queue, 1.2-second disconnect detection, late replies kept, and fewer waits. Made for Pokémon FireRed, LeafGreen and Emerald trades and battles. Ruby and Sapphire trade over the link cable too. | [gpsp](https://github.com/libretro/gpsp) `6d362f6` |
| WonderSwan | [`wswan-mednafen-dual`](cores/wswan-mednafen-dual/) | Two WonderSwans and a rewritten serial port in one core, with save states that stay identical on both devices. Adds per-player saves, portrait screens, per-game timing, Shanghai Pocket mode and paired versions. | [beetle-wswan-libretro](https://github.com/libretro/beetle-wswan-libretro) `4b01295` |
| Neo Geo Pocket | [`ngp-mednafen-dual`](cores/ngp-mednafen-dual/) | Links two consoles through serial channel 0 and the BIOS link calls, with deterministic clock, flash and Z80 state. Adds per-player saves and paired versions (Card Fighters SNK ↔ Capcom, Dive Alert Becky ↔ Matt). | [beetle-ngp-libretro](https://github.com/libretro/beetle-ngp-libretro) `139fe34` |
| Game Gear | [`gg-genesisplusgx-dual`](cores/gg-genesisplusgx-dual/) | Emulates the Gear-to-Gear cable (parallel, UART serial and NMI) and runs two consoles line by line. Each player keeps their own save. | [Genesis Plus GX](https://github.com/libretro/Genesis-Plus-GX) `302fe82` |
| Mega Drive | [`md-genesisplusgx`](cores/md-genesisplusgx/) | Complete save states, so netplay no longer drifts apart. With the stock core 14 of the 82 multiplayer Mega Drive games we checked ended up with different screens on the two devices, now none do. Also fewer sound clicks during netplay and run-ahead. | [Genesis Plus GX](https://github.com/libretro/Genesis-Plus-GX) `302fe82` |
| Sega 32X | [`md32x-picodrive`](cores/md32x-picodrive/) | Exact 32X save states. Cosmic Carnage and Star Wars Arcade no longer drift apart in netplay, and wrong sprites in Cosmic Carnage are fixed. | [PicoDrive](https://github.com/libretro/picodrive) `ea492cc` |
| PlayStation | [`ps1-pcsx-rearmed`](cores/ps1-pcsx-rearmed/) | Netplay that stays in sync. With the stock core 3 of the 12 multiplayer games we checked drifted apart, Tekken 3 among them; now none do. Music no longer skips when a state is loaded. The folder also has patches for newer upstream source ([newer-base](cores/ps1-pcsx-rearmed/newer-base/)); the Android file is built from them. | [PCSX ReARMed](https://github.com/libretro/pcsx_rearmed) `9aefd42` |
| MSX | [`msx-bluemsx`](cores/msx-bluemsx/) | In-game saves (cartridge SRAM and flash) are written to files, disk swapping works, and save states are complete and repeatable, so two-device netplay no longer drifts apart. Pad buttons can press MSX keys, and there is an on-screen keyboard. | [blueMSX-libretro](https://github.com/libretro/blueMSX-libretro) `572c918` |
| NES / Famicom | [`nes-fceumm-mapper14`](cores/nes-fceumm-mapper14/) | Gives mapper 14 (SL1632) 8 KB of work RAM and sends $6000–$7FFF writes to it, which fixes the black screen in a fan translation of Downtown Special. Mapper 176 submapper 2 (FS005) can read its $5000–$5FFF work RAM, so a fan translation of Chaos World no longer needs Mesen. A 512 KB program works on mappers 21 and 25 (VRC4), so fan translations of both Ganbare Goemon Gaiden games start. | [libretro-fceumm](https://github.com/libretro/libretro-fceumm) `63643ba` |
| DOS | [`dos-dosbox-pure-ipx`](cores/dos-dosbox-pure-ipx/) | Restarts DOS once when netplay begins, so IPX and the modem start clean and RetroArch no longer crashes when you host Heretic or Hexen over IPX. Closing a game no longer hangs either. | [DOSBox Pure](https://codeberg.org/schelling/dosbox-pure) 0.9.9 |
| Arcade | [`arcade-mame2003-plus`](cores/arcade-mame2003-plus/) | Save states now hold the scheduler, timers, IRQ queues, CPUs and per-board video memory, so netplay guests stop going blank or drifting. Games flagged "imperfect sound" or "wrong colors" can save state again, and large read-only ROM banks stay out of states. Since 2026-12-26 it is also faster on small CPUs. Since 2026-12-27 a coin button held a little too long still counts, and a state loaded from another scene brings back the right picture and sound. Since 2026-12-30 `robocop` gets its background back, and 288 more sets go on correctly after a load. The folder also has patches for newer upstream source ([newer-base](cores/arcade-mame2003-plus/newer-base/)): faster PlayStation-based boards and the Android file. | [mame2003-plus-libretro](https://github.com/libretro/mame2003-plus-libretro) `61305d6` |
| Arcade | [`arcade-mame2010`](cores/arcade-mame2010/) | MAME 2010 with complete save states, so saving, rewind and netplay work. The stock info file blocks all three. Also faster on small CPUs. | [MAME 2010](https://github.com/libretro/mame2010-libretro) `16a9093` |
| Arcade | [`arcade-fbneo`](cores/arcade-fbneo/) | Two builds. The new one is built from a December 2026 source with 62 patches covering netplay and rewind, coin and save state fixes, and faster Taito F3, Kaneko, Sega, Namco and Hyperstone games. The old one is the stock core with 9 bytes changed; keep it if you still need save states made with it. | [FBNeo](https://github.com/libretro/FBNeo) v1.0.0.03 |
| Arcade | [`arcade-mahjong-pad`](cores/arcade-mahjong-pad/) | A wrapper core that answers the keyboard-only mahjong keys (A–N, Kan, Pon, Chi, Reach, Ron) from the gamepad and draws an A–N key row on screen. The selected key is part of the save state, so netplay and rewinds keep it. It also lets two players start a match in four two-screen Nintendo VS. games. | wraps FBNeo and MAME 2003-Plus |
| Sony PlayStation | [`ps1-pcsx-rearmed-link`](cores/ps1-pcsx-rearmed-link/) | Planned placeholder for PS1 link-cable play. No patches or prebuilt core yet — awaiting a base commit and a link path (two PS1s in one core, lockstep, or netpacket). | [libretro/pcsx_rearmed](https://github.com/libretro/pcsx_rearmed) |
| Sega Dreamcast | [`dreamcast-flycast-link`](cores/dreamcast-flycast-link/) | Planned placeholder for Dreamcast modem/broadband link play. No patches or prebuilt core yet — awaiting a base commit and a bridge from the modem/broadband calls into netplay packets. | [libretro/flycast](https://github.com/libretro/flycast) |
| Nintendo 64 | [`n64-mupen64plus-link`](cores/n64-mupen64plus-link/) | Planned placeholder for N64 Controller Pak / Transfer Pak link play. No patches or prebuilt core yet — awaiting a base commit and a bridge from Controller Pak / Transfer Pak traffic into netplay packets. | [libretro/mupen64plus-libretro](https://github.com/libretro/mupen64plus-libretro) |
| RetroArch | [`retroarch-netplay`](frontend/retroarch-netplay/) | Four source patches for netplay itself: less memory with large save states (537 → 196 MiB on the host with a 4.25 MiB state), a guest no longer stays one frame behind, the guest stays connected when the host loads a save state, and joining from the menu keeps the core that is running. No built file. | [RetroArch](https://github.com/libretro/RetroArch) v1.22.2 |
| Android | [`android`](android/) | 16 of these cores built for RetroArch on Android (arm64), with install steps, test results and the build script. | the folders above |

Every folder has its own README (English and Korean) with the base commit, the patches in order, core options, install steps and the upstream license.
The KNULLI glue — join prompt, per-player saves, DS direct link, PSP ad-hoc relay — lives in [`knulli-scripts/`](knulli-scripts/).

## Download

Releases are dated (`YYYY.MM.DD`). Each package is a zip with the prebuilt file(s), an `.info` file for cores with a new name, the upstream license and a short README. Checksums are in [`SHA256SUMS.txt`](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/SHA256SUMS.txt).

| Package | Contents | Size |
|---|---|---|
| [**Everything**](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/handheld-link-cores-all-linux-aarch64.zip) | All packages below in one zip | 87.5 MB |
| [ds-melonds-ds](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/ds-melonds-ds-linux-aarch64.zip) | `melondsds_libretro.so` | 2.0 MB |
| [ds-dsperate](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/ds-dsperate-linux-aarch64.zip) | `dsperate` + launch glue | 3.2 MB |
| [gb-gambatte-link](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/gb-gambatte-link-linux-aarch64.zip) | `gambatte_libretro.so` | 478 KB |
| [gba-mgba-dual](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/gba-mgba-dual-linux-aarch64.zip) | `mgba_dual_libretro.so` + `.info` | 392 KB |
| [gba-gpsp-rfu](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/gba-gpsp-rfu-linux-aarch64.zip) | `gpsp_libretro.so` | 266 KB |
| [wswan-mednafen-dual](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/wswan-mednafen-dual-linux-aarch64.zip) | `mednafen_wswan_dual_libretro.so` + `.info` | 218 KB |
| [ngp-mednafen-dual](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/ngp-mednafen-dual-linux-aarch64.zip) | `mednafen_ngp_dual_libretro.so` + `.info` | 219 KB |
| [gg-genesisplusgx-dual](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/gg-genesisplusgx-dual-linux-aarch64.zip) | `genesisplusgx_gg_dual_libretro.so` + `.info` | 1.7 MB |
| [md-genesisplusgx](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/md-genesisplusgx-linux-aarch64.zip) | `genesisplusgx_libretro.so` | 860 KB |
| [md32x-picodrive](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/md32x-picodrive-linux-aarch64.zip) | `picodrive_libretro.so` | 930 KB |
| [ps1-pcsx-rearmed](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/ps1-pcsx-rearmed-linux-aarch64.zip) | `pcsx_rearmed_libretro.so` | 552 KB |
| [msx-bluemsx](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/msx-bluemsx-linux-aarch64.zip) | `bluemsx_libretro.so` | 761 KB |
| [nes-fceumm-mapper14](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/nes-fceumm-mapper14-linux-aarch64.zip) | `fceumm_libretro.so` | 525 KB |
| [dos-dosbox-pure-ipx](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/dos-dosbox-pure-ipx-linux-aarch64.zip) | `dosbox_pure_hb_ipx_libretro.so` | 1.2 MB |
| [arcade-mame2003-plus](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-mame2003-plus-linux-aarch64.zip) | `mame2003_plus_libretro.so` | 11.1 MB |
| [arcade-mame2010](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-mame2010-linux-aarch64.zip) | `mame2010_libretro.so` + `.info` | 19.7 MB |
| [arcade-fbneo2026](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-fbneo2026-linux-aarch64.zip) | `fbneo2026_libretro.so` + `.info` | 20.1 MB |
| [arcade-fbneo](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-fbneo-linux-aarch64.zip) | `fbneo_libretro.so` | 21.0 MB |
| [arcade-mahjong-pad](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/arcade-mahjong-pad-linux-aarch64.zip) | `fbneo_mj_libretro.so` + `fbneo2026_mj_libretro.so` + `mame2003_plus_mj_libretro.so` + `.info` | 41 KB |
| [knulli-scripts](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/knulli-scripts.zip) | Glue scripts, launcher patch, Galmuri pixel fonts | 2.2 MB |
| [**Android (arm64)**](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/handheld-link-cores-android-arm64.zip) | 16 cores for RetroArch on Android, see [`android/`](android/) | 56.6 MB |

The Android files have only been tried in an emulator, not on a real device. Install steps and test results are in [`android/`](android/).

`source-*.tar.xz` on the release page holds the complete source of each core with our patches applied. You only need it to build a core yourself.

No ROMs, BIOS, firmware or saves are included. Use files you are allowed to use.

## Quick start (KNULLI)

One command over SSH on the device (as root). Pick the package names from the table below:

```sh
curl -fsSL https://raw.githubusercontent.com/Squirbie/handheld-link-cores/main/install.sh | sh -s -- gba-mgba-dual knulli-scripts
```

No `curl`? `wget -qO- https://raw.githubusercontent.com/Squirbie/handheld-link-cores/main/install.sh | sh -s -- gba-mgba-dual`

To read the script first, or to pick from a numbered list, save it and run it:

```sh
curl -fsSL -o install.sh https://raw.githubusercontent.com/Squirbie/handheld-link-cores/main/install.sh
sh install.sh            # numbered list
sh install.sh --list     # package names and what is installed
```

| I want to … | Install this package |
|---|---|
| Link-cable multiplayer for Game Boy Advance games | `gba-mgba-dual` |
| Wireless Adapter trades and battles (Pokémon FireRed, LeafGreen, Emerald) | `gba-gpsp-rfu` |
| Link cable and infrared for Game Boy / Game Boy Color | `gb-gambatte-link` |
| Link cable for WonderSwan | `wswan-mednafen-dual` |
| Link cable for Neo Geo Pocket | `ngp-mednafen-dual` |
| Gear-to-Gear cable for Game Gear (non-commercial license) | `gg-genesisplusgx-dual` |
| Mega Drive netplay that stays in sync (non-commercial license) | `md-genesisplusgx` |
| 32X netplay that stays in sync (non-commercial license) | `md32x-picodrive` |
| PlayStation netplay that stays in sync | `ps1-pcsx-rearmed` |
| Nintendo DS local wireless between two devices | `ds-dsperate` |
| Big DS ROMs and steadier DS netplay in RetroArch | `ds-melonds-ds` |
| Arcade netplay that stays in sync (non-commercial license) | `arcade-mame2003-plus`, `arcade-fbneo2026` or `arcade-fbneo` |
| Arcade games of MAME 0.139: save states and netplay (non-commercial license) | `arcade-mame2010` |
| Mahjong keys on the gamepad for arcade mahjong games (non-commercial license) | `arcade-mahjong-pad` (installs the original FBNeo and MAME 2003-Plus packages too. Add `arcade-fbneo2026` for `fbneo2026_mj`) |
| MSX saves that stick and MSX netplay that stays in sync | `msx-bluemsx` |
| NES mappers 14, 176, 21 and 25 (four fan translations that stopped at a black screen) | `nes-fceumm-mapper14` |
| DOS IPX netplay without crashes | `dos-dosbox-pure-ipx` |
| The one-button **Join / Solo** prompt, per-player saves, DS direct link | `knulli-scripts` (recommended with the cores above) |
| Everything | `--all` |

**Both devices need the same packages and the same game file.** Then pick the core for a game in EmulationStation (game → advanced settings → core) and start the same game on both devices. With `knulli-scripts`, the second device offers **Join / Solo**.

What the script does:

- Downloads each package from the latest release and checks it against `SHA256SUMS.txt`. On a mismatch it stops.
- Follows each package README: cores go to `/userdata/system/hanbang_cores/` and are linked into `/usr/lib/libretro/`, cores with a new name get their `.info`, and the overlay is saved once at the end. No reboot needed.
- Anything it would overwrite that it did not put there itself (such as a stock core of the same name) is first moved to `/userdata/system/hanbang_cores/backup/`, and `--uninstall` puts it back.
- Writes what it installed to `/userdata/system/hanbang_cores/installed.txt`, so running it again is safe. It never edits `knulli.conf`.
- `--dry-run` shows what would happen without changing anything. If a KNULLI update brought a stock core back, run the same command again.
- It also handles older KNULLI builds (the 2024/12 release and the 2025 ones): it finds the launcher whichever Python the build has (3.11, 3.12, …), patches it without the `patch` command when there is none, and saves the overlay with `batocera-save-overlay` where there is no `knulli-save-overlay`. Builds from before 2024/12 have a different launcher, so the launcher patch is skipped there with a warning.
- When an update replaces one of the helper scripts in `/userdata/system/claude/` with a different version, the file as it was is kept as `hanbang_cores/backup/<name>.previous`, in case you had edited a table in it.

> [!NOTE]
> `install.sh` is new (2026-10-29). If anything goes wrong, the manual steps below always work, and an issue with the output helps a lot.

### Install by hand

Example for **mGBA Dual**, over SSH on the device. Every package README has the exact lines for its core.

```sh
# 1) put the core in place (default folder used by the prebuilt files)
mkdir -p /userdata/system/hanbang_cores
cp mgba_dual_libretro.so /userdata/system/hanbang_cores/

# 2) let RetroArch find it — KNULLI keeps /usr in an overlay
mount -o remount,rw /
ln -sfn /userdata/system/hanbang_cores/mgba_dual_libretro.so /usr/lib/libretro/mgba_dual_libretro.so
cp mgba_dual_libretro.info /usr/share/libretro/info/   # only for cores with a new name
knulli-save-overlay                                    # older KNULLI builds: batocera-save-overlay
```

3. Pick the core for a game in `/userdata/system/knulli.conf` (`batocera.conf` on older builds) — for example `gba["My Game.gba"].core=mgba_dual` — or in the game's advanced settings in EmulationStation.
4. Repeat on the second device. **Use matching core builds and game files for predictable results.** For paired games, follow the instructions for that core.
5. Host a netplay room on one device and join it from the other — or install [`knulli-scripts/`](knulli-scripts/) to get the one-button **Join / Solo** prompt.

> [!NOTE]
> `hanbang_cores/` and `/userdata/system/claude/` are the default paths baked into the prebuilt files (the mahjong wrapper and DSperate call them). `hb_` and `hanbang` in the source mark our changes, so `grep -rn hanbang` finds every one of them.

## How it works

There are three ways to put a link cable on Wi-Fi, and each core uses the one that fits its hardware:

```mermaid
flowchart LR
  subgraph A["Device 1 · host"]
    A1["RetroArch netplay"] --> A2["Dual core<br/>console 1 + console 2<br/>wired together in lockstep"]
    A2 --> A3["shows player 1"]
  end
  subgraph B["Device 2 · guest"]
    B1["RetroArch netplay"] --> B2["Dual core<br/>console 1 + console 2<br/>wired together in lockstep"]
    B2 --> B3["shows player 2"]
  end
  A1 <-- "only button presses travel" --> B1
```

| Approach | Used by | What travels over Wi-Fi |
|---|---|---|
| **Dual core** — both consoles run on both devices, and each device shows its own player | GBA (mGBA Dual), WonderSwan, Neo Geo Pocket, Game Gear | Button presses only. Netplay's rollback keeps both devices identical, which is why most patches make save states exact. |
| **Netpacket** — each device runs its own console and the link traffic is sent as packets | Game Boy / Color (Gambatte), GBA Wireless Adapter (gpSP), DS (melonDS DS) | Link bytes and wireless frames, paced so games stay inside their time limits |
| **LAN multiplayer** — the emulator's own local wireless over UDP | DS (DSperate) | DS wireless frames, with Wi-Fi-friendly timing |

Arcade and MSX use plain netplay; their fixes make save states complete, so rollback does not drift. DOS uses plain netplay too; its fix restarts DOS once with IPX on when netplay begins.

## Compatibility

| Device / OS | Status |
|---|---|
| KNULLI on Allwinner H700 devices (RG35XX Pro, Plus, H, SP, 2024, RG40XX, RG CubeXX …) | Prebuilt files are made for this. Tested on two RG35XX Pro. |
| Other aarch64 Linux (muOS, ROCKNIX, Batocera …) | The cores often run as they are; if the system's glibc is older or different, rebuild from the patches. The KNULLI glue scripts need adapting. |
| Android (arm64) with RetroArch | 16 cores are ready to install, see [`android/`](android/). Tried in an emulator only. The KNULLI scripts do not run there; use RetroArch's own netplay menu. |
| Windows, macOS, x86 Linux | Build from the patches for that platform. |

## Build from source

Every package folder lists the upstream repository, the base commit and a `patches/series` file. Check out the base commit, apply the patches in order and build the libretro target as usual:

```sh
set -e        # stop at the first command that fails (save this as a file and run it with sh)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/gba-gpsp-rfu"
git clone https://github.com/libretro/gpsp.git && cd gpsp
git checkout 6d362f608b1ea758062c8a0720f921946229ecf6
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1
make platform=unix
```

Some folders also include an `all-in-one/` patch against the base commit. Build notes for the H700 are in each folder's README.

## Upstream status

These fixes help more people when they live upstream, so on 2026-10-29 we sent them there. Eight have been merged so far, and upstream put three more changes in with commits of its own (checked on 2026-12-29). The PR texts and the remaining candidates are in [`UPSTREAM.md`](UPSTREAM.md).

| Upstream | Our base | Upstream commits since | Status |
|---|---|---|---|
| melonDS DS | v1.4.0 | 0 | Branch ready ([Squirbie/melonds-ds `netpacket-wallclock-timeout`](https://github.com/Squirbie/melonds-ds/tree/netpacket-wallclock-timeout)); this project asks for PR text written by a person |
| Beetle WonderSwan | `4b01295` | 0 | Merged (2026-12-24): [libretro/beetle-wswan-libretro#105](https://github.com/libretro/beetle-wswan-libretro/pull/105) |
| Beetle NeoPop | `139fe34` | 4 (none in our files) | Open: [libretro/beetle-ngp-libretro#121](https://github.com/libretro/beetle-ngp-libretro/pull/121) |
| FBNeo | v1.0.0.03 | 4,157 | Merged as a two-line source fix: [finalburnneo/FBNeo#2845](https://github.com/finalburnneo/FBNeo/pull/2845). The other patches are only in this repository; we no longer send changes to FBNeo |
| DSperate | v3.0.3 | 411 | Merged (IPC FIFO timing): [beebono/DSperate#34](https://github.com/beebono/DSperate/pull/34) |
| gambatte | `4041d5a` | 114 | Open: [libretro/gambatte-libretro#289](https://github.com/libretro/gambatte-libretro/pull/289) (reset during the boot ROM). The partial serial shift fix is already in upstream through [#292](https://github.com/libretro/gambatte-libretro/pull/292) |
| gpSP | `6d362f6` | 74 (three of them are in our patches 0006 and 0008) | Both pull requests were closed, and upstream made the changes in its own commits on 2026-12-25: the sender check ([#294](https://github.com/libretro/gpsp/pull/294), [`d3f32e4`](https://github.com/libretro/gpsp/commit/d3f32e4)) and the link-cable pacing ([#314](https://github.com/libretro/gpsp/pull/314), [`2fa6a6b`](https://github.com/libretro/gpsp/commit/2fa6a6bd)) |
| blueMSX | `572c918` | 110 | Open: save areas that came back closed after a load ([#215](https://github.com/libretro/blueMSX-libretro/pull/215)). Closed: upstream fixed two bugs itself ([#212](https://github.com/libretro/blueMSX-libretro/pull/212)). The other save-state fixes are not sent yet |
| MAME 2003-Plus | `61305d6` | 615 | The flag-bit fix landed upstream on 2026-10-24 ([#2131](https://github.com/libretro/mame2003-plus-libretro/pull/2131)). Merged: [#2177](https://github.com/libretro/mame2003-plus-libretro/pull/2177) (H6280 / battlera, re-tested on master: 0/300 → 300/300), [#2178](https://github.com/libretro/mame2003-plus-libretro/pull/2178) (read-only banks), [#2261](https://github.com/libretro/mame2003-plus-libretro/pull/2261) (`puzznic` read past an array), and [#2262](https://github.com/libretro/mame2003-plus-libretro/pull/2262) (memory starts from zero). The Atari and Vs. System fixes need more work on current master. |
| FCEUmm | `63643ba` | rewritten | Merged 2026-12-27: [libretro/libretro-fceumm#670](https://github.com/libretro/libretro-fceumm/pull/670) (mapper 176 work RAM, written against the new code). The other two mappers were rewritten upstream |
| PCSX ReARMed | `9aefd42` | 1,266 | Not sent. Patches for source from October 2026 are in [`newer-base`](cores/ps1-pcsx-rearmed/newer-base/) |
| MAME 2010 | `16a9093` | 0 | Open: a typo in the tilemap code ([libretro/mame2010-libretro#178](https://github.com/libretro/mame2010-libretro/pull/178)). The other patches are not sent |
| RetroArch | v1.22.2 | — | Open: a guest that gets a reset while it waits ([libretro/RetroArch#20430](https://github.com/libretro/RetroArch/pull/20430)). The other patches are not sent |
| mGBA Dual, GG Dual, DOSBox Pure, PicoDrive, Mahjong Pad | — | — | Not sent: setup-specific features, or upstream rewrote the code |

## FAQ

<details>
<summary><b>Are games, BIOS or firmware included?</b></summary>

No. This repository and its releases contain only patches, documentation, scripts and prebuilt emulator files.
</details>

<details>
<summary><b>Do both devices need exactly the same files?</b></summary>

Use matching builds and ROMs where possible. Some combinations can connect despite a version difference and then drift out of sync. mGBA Dual also supports different ROMs in paired mode. See its [compatibility notes](cores/gba-mgba-dual/README.md).
</details>

<details>
<summary><b>Can I use the cores without the KNULLI scripts?</b></summary>

Yes. The cores work with RetroArch's normal netplay menu. The scripts add the one-button Join / Solo prompt, sending the guest's save home, the DS direct link and similar conveniences.
</details>

<details>
<summary><b>The guest connects, then drops after about five seconds. Why?</b></summary>

This happens in games with large save states, mostly newer arcade boards. The RetroArch 1.22 host sends only what fits in the socket's send buffer (about 230 KB on our devices), then waits for the guest without sending the rest, and hangs up after five seconds. RetroArch's development version already keeps sending while it waits. On 1.22, make the buffer larger on both devices before starting the game (as root, until the next reboot):

```sh
echo "4096 4194304 8388608" > /proc/sys/net/ipv4/tcp_wmem
```

The hook in [`knulli-scripts/`](knulli-scripts/) does this at every game start.
</details>

<details>
<summary><b>Which RetroArch settings help with two devices at home?</b></summary>

- `netplay_nat_traversal = "false"` skips the wait while RetroArch tries to open a port on the router.
- `netplay_max_connections = "1"` keeps a third device out of a two-player game.
- `netplay_check_frames = "0"` turns off the regular state comparison, which can interrupt games with large save states every few seconds. With it off, RetroArch no longer notices or repairs two devices that drift apart, so leave it on unless you see those interruptions.
</details>

<details>
<summary><b>Can I sell devices with these preinstalled?</b></summary>

Not with MAME 2003-Plus, MAME 2010, FBNeo, Genesis Plus GX or PicoDrive: their licenses forbid commercial use. The GPL and MPL cores allow it if you follow their terms, including sharing the source — these patches.
</details>

## Contributing

Issues and pull requests are welcome, especially test reports from other devices and systems. If a fix belongs upstream, help landing it there is even better.

## License

- Each core keeps its **upstream license**, and its patches are under the same terms. The license texts are in [`LICENSES/`](LICENSES/).
- **MAME 2003-Plus, MAME 2010, FinalBurn Neo, Genesis Plus GX and PicoDrive are non-commercial**: you may not sell them or ship them on devices you sell.
- Our own scripts, the launcher patch and the docs are **GPL-3.0-or-later** ([`LICENSE`](LICENSE)).
- The Mahjong Pad wrapper (`hb_mjpad.c`) is offered under the same terms as the core it wraps (FinalBurn Neo license / MAME license).
- The Galmuri pixel fonts in the `knulli-scripts` package are under the SIL Open Font License 1.1.

Game and console names are trademarks of their owners. This project is not affiliated with any of them.

## Credits

[KNULLI](https://knulli.org) · [RetroArch](https://github.com/libretro/RetroArch) · [melonDS](https://github.com/melonDS-emu/melonDS) · [melonDS DS](https://github.com/JesseTG/melonds-ds) · [DSperate](https://github.com/beebono/DSperate) · [SuperDrastic / BananaDS](https://github.com/Bananalinux/SuperDrastic) · [mGBA](https://github.com/mgba-emu/mgba) · [tangobattle/mgba](https://github.com/tangobattle/mgba) · [gpSP](https://github.com/libretro/gpsp) · [Gambatte](https://github.com/libretro/gambatte-libretro) · [Mednafen / Beetle](https://github.com/libretro/beetle-wswan-libretro) · [Genesis Plus GX](https://github.com/libretro/Genesis-Plus-GX) · [PicoDrive](https://github.com/libretro/picodrive) · [PCSX ReARMed](https://github.com/libretro/pcsx_rearmed) · [blueMSX](https://github.com/libretro/blueMSX-libretro) · [FCEUmm](https://github.com/libretro/libretro-fceumm) · [DOSBox Pure](https://codeberg.org/schelling/dosbox-pure) · [MAME 2003-Plus](https://github.com/libretro/mame2003-plus-libretro) · [MAME 2010](https://github.com/libretro/mame2010-libretro) · [FinalBurn Neo](https://github.com/finalburnneo/FBNeo) · [Galmuri](https://github.com/quiple/galmuri)

Thank you to everyone who built and maintains these projects.
