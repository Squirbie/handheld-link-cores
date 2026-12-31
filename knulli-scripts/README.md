<p align="center"><a href="README.md"><img src="../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# KNULLI scripts — the glue around the cores

> The cores work on their own with RetroArch's netplay menu. These scripts make it a one-button experience on KNULLI: the **Join / Solo** prompt, sending the guest's save home, a direct Wi-Fi link for DS, a PSP ad-hoc relay and a few quality-of-life services.

[![Download](https://img.shields.io/badge/download-knulli--scripts.zip-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/knulli-scripts.zip) &nbsp; [← All cores](../README.md)

<p align="center">
  <img src="../docs/images/join-window-en.png" width="420" alt="Join / Solo prompt">
</p>

## What's here

| File | What it does |
|---|---|
| `nds_save_sync.sh` | EmulationStation game-start / game-end hook — the entry point that calls the helpers below. It must be the **only** file in `/userdata/system/scripts/` (KNULLI runs every file there). Helpers left from the previous game are stopped by the PID saved when they started (a full process scan only once per helper after boot), and the card flush runs as the last step when a game ends. For standalone PPSSPP it tells `hb_pspadhoc` when an ad-hoc game starts and stops. For RetroArch games it raises the TCP send buffer, so a guest is not dropped while a large save state is on its way (see the [FAQ](../README.md#faq)). |
| `hb_joinask.py` | The **Join / Solo** prompt. When a game starts, it asks the local network whether a netplay room for the same game is open and, if so, offers to join it (solo after 10 s). Handles DSperate rooms and paired versions too. Shows Korean when `system.language` starts with `ko`, English otherwise (override with `HB_LANG`). |
| `hb_keys.py` | Reads the A / B buttons for the prompt (read-only, through python-evdev, which KNULLI ships). `hb_joinask.py` imports it, so the two go together. |
| `hb_fb.py` | Fits the prompt to the screen: centred on 720×480 and 720×720, rotated on the portrait 480×640 panel. Keep it next to `hb_joinask.py`. We checked the four screen sizes on a computer, not on those handhelds. |
| `launcher/emulatorlauncher.patch` | Small patch for KNULLI's `configgen/emulatorlauncher.py`: starts the guest after the prompt picked Join, and keeps the per-game core for guests joining from the ES netplay lobby. |
| `launcher/hb_patch.py` | Puts that patch in, or takes it out, without the `patch` command (some KNULLI builds have none). It only accepts an exact match of the surrounding lines. |
| `hb_ownsave.py` | Per-player saves for the dual-console cores (GBA, WonderSwan, Neo Geo Pocket, Game Gear): the guest's own save plays in the host's P2 slot and goes back to the guest afterwards. Also holds the table of paired versions. |
| `netplay_sram_flush.py` | Writes in-game saves to disk right away during netplay, and raises the CPU to its top clock while a session runs with `pcsx_rearmed`, `melondsds` or `mgba_dual`. To switch that off, create an empty file `/userdata/system/claude/netplay_boost.off`. |
| `nds_save_sync.py` | Keeps DS saves in step between DraStic, melonDS DS and DSperate. |
| `hb_direct.py` | Uses the home Wi-Fi network for discovery and a second wireless interface for a direct game link on supported devices. The direct link pauses when the home connection is lost. |
| `hb_dsmac.py` | Gives every device its own DS firmware MAC after an SD card was cloned. |
| `hb_pspadhoc.py` | PSP ad-hoc multiplayer: a local relay server plus automatic host selection. Since release 2026.11.24.1 (v2) only a device that is running an ad-hoc game announces itself and can become the server, every device picks the same one, a server with players keeps the job even after its own game ends, and a device with guests does not go to sleep. It works together with older (v1) devices on the same Wi-Fi. Setup: see **PSP ad-hoc** below. |
| `hb_dskeys.py` · `hb_dshold.py` · `hb_ds_remember.py` | DraStic helpers: button helper for handhelds whose DraStic hotkey is not MENU (MENU+B menu, MENU+Y / X save and load a state, hold MENU+→ to fast-forward), swap the screens while L2 is held, remember the large-screen layout per game. `install.sh` only copies the files. To turn the button helper on, see **DraStic button helper** below. The other two need more than the file: see **L2 swap and remembered layout**. |
| `hb_idlesave.py` | Saves a state and sleeps after a long idle time in game; saves and powers off just before the battery runs out. |
| `hb_wifimem.py` | Wi-Fi memory is disabled. If previously connected, recovery is checked after 25 and 70 seconds following wake. ConnMan restarts are suppressed during games and direct links. With Wi-Fi enabled, the script can retry a saved network after a disconnect. |
| `services/` | KNULLI service wrappers for `hb_idlesave`, `hb_wifimem`, `hb_dsmac` and `hb_pspadhoc`. `hb_wifimem`, `hb_dsmac` and `hb_pspadhoc` start once the menu is ready (`/tmp/emulationstation.ready`, or after 60 s at the latest), so they do not slow down the boot. |

## Install

From the root of the repository, the quick way is `sh install.sh knulli-scripts` (see [Quick start](../README.md#quick-start-knulli)). It does the steps below, finds the launcher whichever Python the build has (3.11, 3.12, …) and needs no `patch` command.

If an interrupted FBNeo guest backup (`.pre`) differs from the current save, it is kept in `saves/.netplay_backup/fbneo_guest/<system>/` as `.left` with `.1` appended if necessary. After a power cut keep both copies until you have checked them.

By hand, on the device over SSH, from the unpacked `knulli-scripts` folder:

```sh
# 1) scripts (default folder: DSperate's prebuilt binary calls hb_direct.py and hb_joinask.py from here)
mkdir -p /userdata/system/claude
cp *.py /userdata/system/claude/
cp -r fonts /userdata/system/claude/            # Galmuri pixel fonts for the prompt (OFL-1.1); optional

# 2) the ES hook — keep it the only file in this folder
mkdir -p /userdata/system/scripts /userdata/system/logs
cp nds_save_sync.sh /userdata/system/scripts/
chmod +x /userdata/system/scripts/nds_save_sync.sh

# 3) the launcher patch, so "Join" really starts the guest
mount -o remount,rw /
L=$(ls /usr/lib/python3*/site-packages/configgen/emulatorlauncher.py)    # python3.11 on the 2024/12 build, python3.12 on newer ones
cp "$L" /userdata/system/emulatorlauncher.py.before_patch                 # a copy of the original, just in case
python3 launcher/hb_patch.py apply launcher/emulatorlauncher.patch "$L"   # no patch command needed
knulli-save-overlay                                                       # older KNULLI builds: batocera-save-overlay

# 4) optional services: copy, then add their names to system.services in knulli.conf
mkdir -p /userdata/system/services
cp services/* /userdata/system/services/
for s in services/*; do chmod +x "/userdata/system/${s}"; done
```

- Turn the prompt off: `global.hb_joinask=0` in `/userdata/system/knulli.conf`, or create `/userdata/system/claude/hb_joinask.off`.
- Undo the launcher patch: `L=$(ls /usr/lib/python3*/site-packages/configgen/emulatorlauncher.py); python3 launcher/hb_patch.py reverse launcher/emulatorlauncher.patch "$L"`, then save the overlay again.
- Logs go to `/tmp` (RAM), for example `/tmp/hb_joinask.log`.

## Good to know

- **Slow Wi-Fi.** When a game starts, the prompt waits up to 0.8 s for a room to answer (0.4 s before release 2026.11.13). If a room is open and still no prompt appears, give it more time: `global.hb_joinask_wait=1.5` in `knulli.conf`, anything from 0.2 to 3.0 seconds. The wait only costs time when nobody answers; a room for the same game ends the search at once. `/tmp/hb_joinask.log` shows how long each search took and which rooms answered.
- **Rooms with a password.** The prompt skips rooms that have a netplay or spectator password, because it has no way to type one, so no window appears. Host without a password at home, or join that room from the netplay menu.
- **Paired versions go by file name.** `PAIRS` in `hb_ownsave.py` lists each pair by ROM file name without the extension. Upper and lower case do not matter, but everything else has to match, tags such as `(U) (V1.1)` included. Put your own names into that table on both devices, for example `(("Pokemon - Ruby Version (U) (V1.1)", "Ruby"), ("Pokemon - Sapphire Version (U) (V1.1)", "Sapphire")),` — the second word of each entry is the short name shown in the window. The guest also needs the host's game in the same ROM folder, as the same file. `LINK_FAMILIES` in `hb_joinask.py` goes by file name in the same way. An update with `install.sh` replaces both files with the new ones; the file as you had it is kept as `/userdata/system/hanbang_cores/backup/<name>.previous`, so copy your lines over again afterwards.
- **PSP ad-hoc.** On every device, turn on the `hb_pspadhoc` service and put `psp.ppsspp.Network.proAdhocServer=hbpsp` in `knulli.conf`. Then switch ad-hoc on for the games you play together: per game, with the exact file name (for example `psp["My Game (USA).iso"].ppsspp.Network.EnableWlan=True`), or for every PSP game with `psp.ppsspp.Network.EnableWlan=True`. The game hook checks `EnableWlan` in this order: a per-game line wins when the game has one (`=False` there leaves just that game out), otherwise the system-wide line counts (`True`, `true` or `1`). Only when neither line exists does it look at `EnableWlan` under `[Network]` in PPSSPP's own `/userdata/system/configs/ppsspp/PSP/SYSTEM/ppsspp.ini`, where PPSSPP saves its own networking setting (nothing else in that file is read). That value only lasts on builds whose launcher keeps the old `ppsspp.ini` (Python 3.11 or older, such as the 2024/12 build). Current KNULLI (Python 3.12) rebuilds that file at every game start, so a change made in PPSSPP's menu does not carry over to the next game. The hook notices such builds (their launcher still calls `readfp`, which Python 3.12 removed) and does not read that file there, because it only holds the previous game's value. On those builds, use the `knulli.conf` lines. With the system-wide line (or the PPSSPP setting), every PSP game started in standalone PPSSPP counts as an ad-hoc game, so that device can become the server while it runs. Only standalone PPSSPP is covered, not the RetroArch PPSSPP core. The first device to start the game (or the lowest IP when several start together) becomes the server and stays the server while anyone is logged in. If it leaves its game while others are still playing, it keeps serving and shows a one-line menu notice (Korean text for now). `python3 /userdata/system/claude/hb_pspadhoc.py --status` and `/tmp/hb_pspadhoc.log` show what it chose.
- **DraStic button helper.** `hb_dskeys.py` does nothing until you start it yourself. It is for handhelds where DraStic's hotkey is SELECT, which is what KNULLI sets on the RG35XX Pro. On the other H700 models KNULLI sets the hotkey to MENU, and DraStic already handles MENU+B, Y, X and → there, so leave the helper off. You can check in `/userdata/system/configs/advanced_drastic/config/drastic.cfg`: `controls_b[CONTROL_INDEX_HOT]` is `1033` for SELECT and `1035` for MENU.
  1. In `/userdata/system/configs/advanced_drastic/launch.sh`, put this line right above the one that runs `./drastic`: `python3 /userdata/system/claude/hb_dskeys.py >/dev/null 2>&1 & sleep 0.4`
  2. In `drastic.cfg`, change `controls_b[CONTROL_INDEX_MENU]` to `65535`, so that MENU alone no longer opens the menu. If a game has its own `config/<ROM name>.cfg`, change it there too.
  3. Leave these `controls_a` values at KNULLI's defaults, because the helper presses those keys: `MENU` 330, `SAVE_STATE` 48, `LOAD_STATE` 49, `FAST_FORWARD` 50.

  The game sees Y, X and → as well while you do this. On our own devices a separate library blocks them; it is not part of this repository.

  DraStic ignores the menu key for up to half a second after you let go of fast-forward. The helper now watches whether the menu really opened and presses the key again if it did not.
- **L2 swap and remembered layout.** `hb_dshold.py` goes in the same place in `launch.sh`: `python3 /userdata/system/claude/hb_dshold.py >/dev/null 2>&1 &`. It presses the key 7, so in `drastic.cfg` set `controls_a[CONTROL_INDEX_SWAP_SCREENS]` to `55`. `hb_ds_remember.py` only does something when `/tmp/hb_ds_big` contains `1`, meaning you left the game with the other screen enlarged. On our devices the library mentioned above writes that file, so the script is here for reference.
- **What changed in 2026.12.31.** Another pass over the same question. A DS save that was cut off halfway (not a chip size, and shorter than the other copy) no longer wins just because it is newer; it goes to the backup folder instead. `nds_save_sync.py` leaves both files alone when their lengths differ. `hb_idlesave.py` checks its copies of your save slots before it uses them, and if it cannot trust them it keeps them in `keep-review-*` and carries on. An FBNeo guest file that cannot be put back stays as `.keep`, and a second one no longer replaces the first. When you join a room for a paired version, the save watcher and the direct link now start with the core that is really used. `hb_direct.py` only accepted Wi-Fi chips whose address starts with `68:8f:c9`, the ones in our own two devices, so handhelds with a different batch of the chip always went through the router. The devices now exchange addresses. Both need working `wlan0` and `wlan1` interfaces and the new script. World Rally 2 joins the games that give each player their own screen. MAME 2003-Plus and MAME 2010 read their button settings from a `.cfg` file per game, and RetroArch 1.22.2 gives a netplay guest a separate save folder without those files, so the guest played with default buttons and some games went out of step. The hook now copies your own files there each time a game starts. If you changed buttons in the MAME menu, make the same change on both devices.
- **MAME guest saves.** At launch, only the selected MAME core copies its game configuration and `default.cfg` to the guest directory. A missing local configuration clears the corresponding stale guest copy. Existing guest NVRAM is kept even if there is no configuration directory.
- **What changed in 2026.12.29.4.** We read the scripts again from the start, looking for ways a save could get lost, and fixed ten files (`hb_dsperate.py` and `hb_dsperate_run.sh` in `../cores/ds-dsperate/glue/` are two of them). An empty or cut-off DS save is no longer copied over a good one. Copies are written next to the target, compared, and only then swapped in, reducing the risk of losing a save on a full card or after a power cut. A copy that fails is kept and tried again. If a sleep save fails, your own state slots are put back. The hook knows the new FBNeo build (`fbneo2026`) as well, and shows a guest the right-hand screen in three two-monitor games ([how](../cores/arcade-fbneo/README.md)). The DS direct link survives a second short Wi-Fi drop, and the PSP server lets a device sleep again when its Wi-Fi goes away in the middle of a session. We tested this on a computer with stand-in files (the cases we fixed fail with the old scripts and pass with the new ones). We have not played with the public copies on a device yet.
- **Older KNULLI builds (2024/12 – 2025).** They use `batocera-save-overlay` instead of `knulli-save-overlay` and `/userdata/system/batocera.conf` instead of `knulli.conf`; the 2024/12 build also has Python 3.11 and no `patch` command. `install.sh`, the prompt and the launcher patch handle all of that (checked against those releases' launcher sources; we have no device running such a build). Builds from before 2024/12 have a different launcher, so the launcher patch is skipped there with a warning. The PSP ad-hoc lines are read from `batocera.conf` when there is no `knulli.conf`, and without such lines PPSSPP's own networking setting counts (see **PSP ad-hoc**). The other switches (`global.hb_direct`, `global.hb_ds_autopop`) still read `knulli.conf` only, and the `hb_idlesave` service calls `knulli-settings-get`, `knulli-suspend` and `knulli-shutdown`, so it only works on builds that have those commands.

## Before you use them

- They were written for **KNULLI on the RG35XX Pro** and its paths. On other systems, adjust the paths and the hook first.
- The game tables inside (paired versions in `hb_ownsave.py`, link families and Single-Pak games in `hb_joinask.py`, DS groups in `../cores/ds-dsperate/glue/groups.txt`) match file names in our test library. Edit them to match your file names.
- Each file starts with a short English summary; the detailed notes below it are the original Korean design log.

## License

GPL-3.0-or-later (see [`LICENSE`](../LICENSE)). The Galmuri fonts in the release zip are under the SIL Open Font License 1.1 (`fonts/Galmuri-OFL.txt`).
