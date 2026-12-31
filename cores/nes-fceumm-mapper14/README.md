<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# FCEUmm fixes — mapper 14 (SL1632), mapper 176 (FS005) and 512 KB VRC4

> FCEUmm with 8 KB of work RAM added to NES mapper 14 (SL1632), so the 512 KB + 512 KB Korean translation of "Downtown Special - Kunio-kun no Jidaigeki Da yo Zenin Shuugou!" boots instead of stopping at a black screen. Since 2026-12-25 it also reads the `$5000`–`$5FFF` work RAM of mapper 176 submapper 2 (FS005), so the Korean translation of "Chaos World" runs at full speed. Since 2026-12-26 it reaches the second half of a 512 KB program on mappers 21 and 25 (VRC4), so the Korean translations of the two "Ganbare Goemon Gaiden" games start.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/nes-fceumm-mapper14-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | |
|---|---|
| Core file | `fceumm_libretro.so` (linux aarch64, 4,262,424 bytes, not stripped) |
| Version | `(SVN)-63643ba-hb11` as reported by the core (core name `FCEUmm`) |
| md5 | `d7575136a248d017686db2e7136348ba` |
| sha256 | `a6bf8d695a30bedcfdb65f41cee123e39552675aa288e79091bc8acc6dc8aa7a` |
| Upstream | [libretro/libretro-fceumm](https://github.com/libretro/libretro-fceumm) at `63643ba` ("Remove FCEUD_SoundToggle", 2024-01-25); the stock FCEUmm on the tested device is the same commit |
| License | GPL-2.0-or-later |
| Tested on | Anbernic RG35XX Pro · KNULLI, with `hb5`, and one netplay game each with `hb6`, `hb8` and `hb11`. `hb7` and `hb8` each change one detail of the check that came with `hb6`, and `hb10` adds to the states; see below for what was tested where |

## What it does

Work RAM is extra memory on the cartridge board that a game can use as scratch space (and, if the board has a battery, to keep save data). Stock FCEUmm gives NES mapper 14 (the SL1632 board) none, and that is why one ROM in particular never started.

- **What was wrong.** The Korean translation of "Downtown Special - Kunio-kun no Jidaigeki Da yo Zenin Shuugou!" (mapper 14, 512 KB program, 512 KB graphics) reads and writes the work-RAM area (`$6000`–`$7FFF`) 11,735 times. Stock FCEUmm's mapper 14 has **0 bytes** of work RAM, and on top of that it sends every write to `$4100`–`$FFFF` to the mapper registers, so writes to `$6000`–`$7FFF` vanished even if RAM had been attached. The game stopped at a black screen.
- **The fix.** The core attaches 8 KB of work RAM (it is saved too, if the ROM header has the battery flag) and splits the register writes into `$4100`–`$5FFF` and `$8000`–`$FFFF`, so `$6000`–`$7FFF` goes to the RAM.
- **The result.** The game runs at 60–61 fps from the Korean title screen through the game modes (1P vs COM, 1P vs 2P, co-op, versus) and into the fights.
- **One core for everything.** We used to launch this one ROM on the Mesen core. Mesen is heavy on this handheld (45–49 fps even in single player), and with the two devices on different cores, link play could not connect either. Now the ROM runs on FCEUmm like every other NES game.

### Mapper 176 submapper 2 (hb2, 2026-12-25)

- **What was wrong.** The Korean translation of "Chaos World" sits on an FS005 board (mapper 176, submapper 2) and switches on that board's extended work RAM (`$A001 = $AC`). In that mode `$5000`–`$5FFF` is RAM too. FCEUmm stored the writes, but never set up a read handler for that range, so every read came back as open bus and the screen stayed black.
- **The fix.** Reads of `$5000`–`$5FFF` now come from the work RAM, only on submapper 2, and only while the RAM is extended and the `$5xxx` registers are off. That is exactly the condition under which the existing code already stores the writes.
- **The result.** The game runs at 59 fps (the display's full rate) and gets as far as creating a character. On Mesen, the only core that used to run it here, it reached 48.6 fps.
- **The ROM header has to say submapper 2.** The translated ROM we have says submapper 0 with 16 KB of battery RAM. We changed byte 8 from `$00` to `$20` (submapper 2) and bytes 10–11 from `$80 $07` to `$90 $0C` (32 KB of battery RAM, 256 KB of graphics RAM). We tried all four combinations on the device: only the new core with the corrected header starts, the other three stay black.

### Mappers 21 and 25 with a 512 KB program (hb3, 2026-12-26)

- **What was wrong.** The Korean translations of "Ganbare Goemon Gaiden - Kieta Ougon Kiseru" and "Ganbare Goemon Gaiden 2 - Tenka no Zaihou" double the program from 256 KB to 512 KB. A real VRC4 addresses at most 256 KB, and FCEUmm followed that: on mapper 21 every bank came from the first 256 KB, on mapper 25 every bank came from the second. These ROMs need both halves, the switchable banks from the first one and the two fixed banks (with the start-up code) from the very end of the ROM, so both games stayed on a black screen.
- **The fix.** When the program is exactly 512 KB and the cartridge has graphics ROM, the fixed banks are the last two banks of the whole ROM. The bank registers still pick one of the first 32 banks. Every other size takes the old path unchanged.
- **The result.** Both games start on the device. We played them as far as the name entry screen and the first scene. We ran all 306 NES and Famicom Disk System files on our game list through the previous build and this one, 2,400 frames each with buttons pressed: 304 gave the same picture in every frame, and the two that differ are these two games.

### Netplay states (hb4, 2026-12-29)

- **What was wrong.** Netplay copies the state of one device to the other, and two small things were missing from it. Mapper 64 divides its IRQ clock by four and did not save that divider, so "Skull & Crossbones" drifted apart. On the Famicom Disk System the state did not say whether the insert and select buttons were being held, so a disk change could happen twice on one side: "Super Lode Runner", "Super Lode Runner II" and "Moero TwinBee" went different ways once those buttons had been used.
- **The fix.** Both are part of the state now. States made with older versions still load.
- **The result.** We let a second copy of the core join all 105 two-player NES and Disk System games on our list, at three different moments, and replayed frames the way netplay does. Every game stayed in step.

### Broken letters after loading a state (hb5, 2026-12-29)

- **What was wrong.** On mapper 19 (Namco 163) a game can write a page number of `$E0` or higher while the chip's RAM is switched off. FCEUmm then leaves the old page on screen, but the state only held the number that was written. After starting the game again and loading a state, a different page was drawn. In a fan translation of "Megami Tensei II" about half of the letters turned into green patterns, in single player too.
- **The fix.** The state now also holds the page that each window really shows.
- **The result.** We loaded a state of that game at three moments and compared the next 300 frames. Before, all 300 differed at the first moment; now none do. The other three mapper 19 games we have and the 105 two-player games give the same result as before. A state saved by an older version still loads, but it does not hold the missing page, so its letters stay broken until the game draws them again.

### Damaged states are refused (hb6, 2026-12-29)

- **What was wrong.** The core said "loaded" to whatever it was given. With one byte missing at the end of a 13,726-byte state it still reported success, and 16 zero bytes counted as a state too. A state that arrives incomplete could leave the game half in one moment and half in another, and RetroArch had no way to notice.
- **The fix.** The core now looks through the whole state before it changes anything: the header, the length of every part, and every field it saves. If something is missing or the lengths don't fit, it says "failed" and the running game stays as it was. It does not notice a wrong value inside a field of the right length.
- **The result.** We ran 84 games, at least one for each mapper in our collection and all the Disk System games, for 900 frames next to `hb5`, saving and loading every five frames. Picture and sound were the same in every frame. States cut off at 14 different places were refused at three moments in every game, and the game went on unharmed. States made by `hb3` still load.
- This test ran on aarch64 Linux in a virtual machine. On two RG35XX Pro we played one two-player game over netplay with `hb6` (2026-12-29); the full game list ran only in the virtual machine. Of the 322 object files only the two with the check differ from `hb5` (`src/state.o` and `libretro/libretro.o`). The state format is the same, so `hb5` and `hb6` can load each other's states.

### Older states of mapper 14 games load again (hb7, 2026-12-30)

- **What was wrong.** The check in `hb6` refuses a state in which a field is missing. Mapper 14 has had its 8 KB of work RAM only since `hb1`, so a state made with the stock core doesn't hold that field. `hb5` loaded such a state and the game simply went on; `hb6` refused it. In our collection this concerned two games, the Korean translations of "Downtown Nekketsu Monogatari" and "Downtown Special".
- **The fix.** A mapper can now tell the check about a field that older versions did not save. Mapper 14 does that for its work RAM. In every other game the check is the same as in `hb6`, and a state that was cut off is still refused.
- **The result.** We ran 300 NES and Disk System games next to `hb5`: picture and sound were the same in every frame. States made with the stock core, `hb1`, `hb3` and `hb5` all load. In every game, nine shortened states and an empty one were refused.
- This test ran on aarch64 Linux in a virtual machine. On one RG35XX Pro we only saved and loaded a state of this ROM (2026-12-30). The state format did not change, so `hb5`, `hb6` and `hb7` can load each other's states.

### States from newer FCEUmm versions load (hb8, 2026-12-31)

- **What was wrong.** Current FCEUmm builds save two more fields (`FAC3` and `TBTG`), which makes their states 32 bytes larger. This core refused every state larger than its own. In netplay a guest gets the running game as a state from the host, so a guest with this core could not join a host with a current stock core.
- **The fix.** The size limit is gone. The fields are looked up by name, so the two unknown ones are skipped, and the check from `hb6` still refuses a state that was cut off or damaged.
- **The result.** We took 13 games with different mappers and a stock FCEUmm from December 2026. Each core loaded all the states of the other. Then we loaded the same stock state into both, pressed buttons for almost a minute and compared the states they saved: every shared field was the same except `FAC1` and `FAC2`, two values of the sound filter. Next to `hb7` the picture and the sound were the same in every frame.
- This test ran on aarch64 Linux in a virtual machine.

### A frame that is run again ends in the same state (hb10, 2026-12-31)

- **What was wrong.** Netplay goes back a few frames and runs them again whenever a button of the other side comes late. That only works when a state holds everything that decides what comes next. A few values of the sound chips were not in it: the sample byte that the DMC channel has read but not played yet, the clocks of the Disk System's sound chip, the level of the VRC6 saw wave, and an envelope or sweep that was told to start again but had not done so yet. MMC1 also forgot when its last reset write was, and mapper 165 put back only some of its picture banks after a load. We ran 306 games with random buttons, went back and ran the same frames again: 66 of them ended in another state. RetroArch compares the two sides' states regularly and sends the whole state again when they differ.
- **The fix.** These values are in the state now.
- **The result.** All 306 games end in the same state. In 40 games, `hb8` and `hb10` loaded each other's states and went on with the same picture.
- **States of the newest FCEUmm.** FCEUmm of 2026-12-29 leaves out three more fields and has renamed others. Of 44 games, 36 load its states in this core. The other eight are refused, as they were by `hb8`: the six Disk System games and two games whose mapper saves its fields under new names. It loads all of ours.
- This test ran on aarch64 Linux in a virtual machine.

### State size and mapper 342 (hb11, 2026-12-31)

Only the first 63 extra fields used to be saved. The table now holds up to 256 and reports a failed save on overflow. Mapper 342 uses the allocated work RAM length. The core computes the required state size directly. Values missing from old states cannot be recovered. Three games and five test ROMs in a Linux VM and an Android emulator included a 1,062,397-byte state. Replaying 70 frames matched video, audio and the final state.

## What we changed

There are nine patches. The first is [`patches/mapper14_wram.patch`](patches/mapper14_wram.patch), two places in `src/mappers/mapper014.c`. The comments we added start with `hanbang:`; that is only our marker for "changed here".

1. In `UNLSL1632_Init`, `GenMMC3_Init(info, 256, 512, 0, 0)` becomes `GenMMC3_Init(info, 512, 512, 8, info->battery)`: the program size goes from 256 to 512 KB, the work RAM from 0 to 8 KB, and the battery flag comes from the ROM header.
2. In `UNLSL1632Power`, the write handler `SetWriteHandler(0x4100, 0xFFFF, UNLSL1632CMDWrite)` is split in two, `0x4100`–`0x5FFF` and `0x8000`–`0xFFFF`, which leaves `$6000`–`$7FFF` to the work-RAM handlers that `GenMMC3Power` sets up.
3. This is the same behavior as Mesen's `MMC3_14`, which attaches MMC3's default RAM; that is why the ROM already ran on Mesen.

```diff
--- a/src/mappers/mapper014.c
+++ b/src/mappers/mapper014.c
@@ -98,11 +98,14 @@
 
 static void UNLSL1632Power(void) {
 	GenMMC3Power();
-	SetWriteHandler(0x4100, 0xFFFF, UNLSL1632CMDWrite);
+	/* hanbang: leave $6000-$7FFF to the work RAM handlers set by GenMMC3Power */
+	SetWriteHandler(0x4100, 0x5FFF, UNLSL1632CMDWrite);
+	SetWriteHandler(0x8000, 0xFFFF, UNLSL1632CMDWrite);
 }
 
 void UNLSL1632_Init(CartInfo *info) {
-	GenMMC3_Init(info, 256, 512, 0, 0);
+	/* hanbang: 8KB work RAM at $6000 (Downtown Special Korean 512K/512K hack uses it; Mesen gives it too) */
+	GenMMC3_Init(info, 512, 512, 8, info->battery);
 	cwrap = UNLSL1632CW;
 	info->Power = UNLSL1632Power;
 	GameStateRestore = StateRestore;
```

The second is [`patches/mapper176_fs005_wram.patch`](patches/mapper176_fs005_wram.patch), in `src/mappers/mapper176.c`: one small read function, and one line that installs it for submapper 2.

```diff
--- a/src/mappers/mapper176.c
+++ b/src/mappers/mapper176.c
@@ -293,6 +293,15 @@
       CartBW(A, V);
 }
 
+/* hanbang: with the RAM configuration register on and the $5xxx registers off (FS005),
+ * $5000-$5FFF is work RAM. Write5000 already stores there; without this handler reads were open bus. */
+static uint8 Read5000(uint32 A)
+{
+   if (WRAM_EXTENDED && !FK23_ENABLED)
+      return CartBR(A);
+   return cpu.openbus;
+}
+
 static void Write8000(uint32 A, uint8 V)
 {
    latch = V;
@@ -441,6 +450,8 @@
    if (WRAMSIZE)
    {
       SetReadHandler(0x6000, 0x7FFF, CartBR);
+      if (subType == 2)
+         SetReadHandler(0x5000, 0x5FFF, Read5000); /* hanbang */
       SetWriteHandler(0x6000, 0x7FFF, CartBW);
       FCEU_CheatAddRAM(WRAMSIZE >> 10, 0x6000, WRAM);
    }
```

The third is [`patches/vrc4_512k_prg.patch`](patches/vrc4_512k_prg.patch), in `src/mappers/hw/vrc2and4.c`. A flag is set only for a 512 KB program with graphics ROM, and only that flag changes where the fixed banks come from.

```diff
--- a/src/mappers/hw/vrc2and4.c
+++ b/src/mappers/hw/vrc2and4.c
@@ -37,6 +37,14 @@
 
 static uint8 prgMask = 0x1F;
 
+/* hanbang: 512K PRG on mapper 21/25 (Korean translations of the two Ganbare Goemon Gaiden games).
+ * The registers still select one of the first 32 banks, the fixed banks are the last two of the ROM. */
+static uint8 prg512;
+
+static uint8 FixedBank(uint8 V) {
+	return prg512 ? V : ((V & prgMask) | big_bank);
+}
+
 static SFORMAT StateRegs[] =
 {
 	{ prgreg, 4, "PREG" },
@@ -63,13 +71,13 @@
 static void Sync(void) {
 	if (regcmd & 2) {
 		setprg8(0xC000, prgreg[0] | big_bank);
-		setprg8(0x8000, (prgreg[2] & prgMask) | big_bank);
+		setprg8(0x8000, FixedBank(prgreg[2]));
 	} else {
 		setprg8(0x8000, prgreg[0] | big_bank);
-		setprg8(0xC000, (prgreg[2] & prgMask) | big_bank);
+		setprg8(0xC000, FixedBank(prgreg[2]));
 	}
 	setprg8(0xA000, prgreg[1] | big_bank);
-	setprg8(0xE000, (prgreg[3] & prgMask) | big_bank);
+	setprg8(0xE000, FixedBank(prgreg[3]));
 	if (UNIFchrrama)
 		setchr8(0);
 	else {
@@ -183,7 +191,7 @@
 }
 
 static void M25Power(void) {
-	big_bank = 0x20;
+	big_bank = prg512 ? 0x00 : 0x20;
 	VRC24PowerCommon(M22Write);
 }
 
@@ -220,6 +228,7 @@
 	GameStateRestore = StateRestore;
 
 	prgMask = 0x1F;
+	prg512 = 0;
 	prgreg[2] = ~1;
 	prgreg[3] = ~0;
 
@@ -252,6 +261,7 @@
 	is22 = 0;
 	info->Power = M21Power;
 	VRC24_Init(info, 1);
+	prg512 = (info->PRGRomSize == 512 * 1024) && info->CHRRomSize;
 }
 
 void Mapper22_Init(CartInfo *info) {
@@ -273,6 +283,7 @@
 	is22 = 0;
 	info->Power = M25Power;
 	VRC24_Init(info, 1);
+	prg512 = (info->PRGRomSize == 512 * 1024) && info->CHRRomSize;
 }
 
 void UNLT230_Init(CartInfo *info) {
```

The other three, [`patches/netplay_states.patch`](patches/netplay_states.patch), [`patches/state_checks.patch`](patches/state_checks.patch) and [`patches/state_checks_mapper14.patch`](patches/state_checks_mapper14.patch), are described above and in the [table below](#patches).

## Install on KNULLI

This is how we install it. Download `nes-fceumm-mapper14-linux-aarch64.zip` from [Releases](https://github.com/Squirbie/handheld-link-cores/releases) and unzip it.

**Replace the stock core under its stock name.** Then the `.info` file, the EmulationStation (ES) feature settings and `knulli.conf` stay untouched, and every NES/Famicom game uses this core. Keep the file in `/userdata/system/hanbang_cores/` (default path used by the prebuilt files) and point RetroArch's core path at it with a symlink. With no game running:

```sh
HB=/userdata/system/hanbang_cores/fceumm_libretro.so
mkdir -p /userdata/system/hanbang_cores
cat > $HB.new < fceumm_libretro.so       # check that its md5 is d7575136… first
chmod 755 $HB.new && mv -f $HB.new $HB && sync
mount -o remount,rw /
ln -sfn $HB /usr/lib/libretro/fceumm_libretro.so
knulli-save-overlay
```

- **Undo.** Remove the file on the overlay side, using the overlay path: `rm /overlay/overlay/usr/lib/libretro/fceumm_libretro.so && knulli-save-overlay`, then reboot. Be careful not to delete the visible path (`/usr/lib/libretro/…`) instead: the overlay then records a "whiteout" and the file disappears entirely. Keep a copy of the original core somewhere safe (the stock one on the tested device has md5 `4661bc574366aa7a1bd10f388f555544`).
- If `knulli.conf` has lines that launch these ROMs with Mesen, delete them. This core is enough.
- Put the **same file** on both devices for link play. That is the safest: netplay also connects when the version strings differ, but the emulation state can drift apart.

### Other devices and operating systems

- The `.so` is for **aarch64 Linux** (it requires glibc 2.33 or later, `libc` and `libm`). Other CPUs and operating systems need a rebuild from the patch.
- **The patch does not apply to the latest upstream as it is.** Upstream later moved `src/mappers/` to `src/boards/` and rewrote mapper 14 on top of `asic_mmc3.h` (`src/boards/14.c`; seen at `ac0d00a` on 2026-10-11). We have not checked whether this ROM runs on the new implementation.
- Known limits (unrelated to this patch): the Korean translation of Megami Tensei II shows a broken title picture on all three cores we tried, because it expands the graphics RAM to 256 KB with an unusual patch. Its Korean text only displays correctly in FCEUmm, so we keep it on FCEUmm. Light-gun games such as Duck Hunt (Zapper) only accept a mouse, so they can't be used on this handheld.

## Build from source

Save the commands as a file, for example `build.sh`, and run it with `sh build.sh`. It stops at the first command that fails, so nothing is built when a patch doesn't apply.

```sh
set -e        # stop at the first command that fails

# the patches (this repository)
git clone --depth 1 https://github.com/Squirbie/handheld-link-cores.git
CORE="$PWD/handheld-link-cores/cores/nes-fceumm-mapper14"

# upstream at the base commit
git clone https://github.com/libretro/libretro-fceumm.git
cd libretro-fceumm
git checkout 63643ba02c8eaea15dbe167ef907f3da7a3e6fd7

# apply the patches in order
while read -r p; do
  case "$p" in ''|'#'*) continue ;; esac
  git apply "$CORE/patches/$p" || exit 1
done < "$CORE/patches/series" || exit 1

make -f Makefile.libretro platform=unix GIT_VERSION="-63643ba-hb11"      # Debian 12 aarch64, gcc 12, -O2
# → fceumm_libretro.so
```

- The version text the core reports, `(SVN)-63643ba-hb11`, comes from `GIT_VERSION`. RetroArch netplay connects as long as the core **name** (`FCEUmm`) matches, and only warns when the version text differs (checked in RetroArch's source), so a device that still has the stock core can connect as well.
- During development we built in a VM (Debian 12, gcc 12.2.0, `-O2`) without any extra CPU flags. On 2026-12-25 the command above, run with only the first patch and the `hb1` name, reproduced the previous release's file byte for byte. On 2026-12-29 the first three patches gave `hb3` and the first four gave `hb5` byte for byte again, and on 2026-12-30 the first six gave `hb7`. On 2026-12-31 the first eight gave the previous build, `hb10`.
- `netplay_states.patch` changes files with Windows line endings. If you use `patch` instead of `git apply`, run it as `patch -p1 --binary`.

## Patches

| Order | File | What it does |
|---|---|---|
| 1 | [`mapper14_wram.patch`](patches/mapper14_wram.patch) | Gives mapper 14 8 KB of work RAM and splits the register write range so `$6000`–`$7FFF` reaches it (two places in `src/mappers/mapper014.c`); the build with only this patch was `hb1`, md5 `d944c5c6451efea1aaab950317886426` |
| 2 | [`mapper176_fs005_wram.patch`](patches/mapper176_fs005_wram.patch) | Lets mapper 176 submapper 2 read its extended work RAM at `$5000`–`$5FFF` (`src/mappers/mapper176.c`); the build with the first two is `hb2`, md5 `086d17747d3922b1939ea85b5279fe53` |
| 3 | [`vrc4_512k_prg.patch`](patches/vrc4_512k_prg.patch) | Takes the fixed banks from the end of a 512 KB program on mappers 21 and 25 (`src/mappers/hw/vrc2and4.c`); the build with the first three is `hb3`, md5 `e53ae89d5cf36050d76ca9aaee46e8eb` |
| 4 | [`netplay_states.patch`](patches/netplay_states.patch) | Saves the mapper 64 IRQ divider, the held disk buttons and the picture pages mapper 19 really shows (`src/mappers/mapper064.c`, `src/mappers/mapper210.c`, `src/fds.c`, `src/fds.h`, `libretro/libretro.c`), and accepts the slightly smaller states of older versions; the build with the first four is `hb5`, md5 `f753d98ce2e3d75142c4fe0d5eda1d79` |
| 5 | [`state_checks.patch`](patches/state_checks.patch) | Looks through a whole state before loading it and refuses one that was cut off or damaged (`src/state.c`, `src/state.h`, `libretro/libretro.c`); the build with the first five is `hb6`, md5 `43fb3729cbae0d9b6f533c890b9ccb5c` |
| 6 | [`state_checks_mapper14.patch`](patches/state_checks_mapper14.patch) | Lets a mapper name a field that older versions did not save, and does so for the work RAM of mapper 14, so states made without it load again (`src/state.c`, `src/state.h`, `src/mappers/mapper014.c`); the build with the first six is `hb7`, md5 `c2443edbb0a850c201390c39700f6442` |
| 7 | [`states_of_newer_versions.patch`](patches/states_of_newer_versions.patch) | Loads the slightly larger states of newer FCEUmm versions (`libretro/libretro.c`); the build with the first seven is `hb8`, md5 `88261c22e7480e97949f340d3201c4a3` |
| 8 | [`states_of_the_sound.patch`](patches/states_of_the_sound.patch) | Puts the missing values of the sound chips and of MMC1 into the state, and loads states without the fields that FCEUmm dropped in December 2026; the build with all eight is `hb10`, md5 `dbc0c3fe89d2e15ce5d39349cda1dec5` |
| 9 | [`state_sizes_and_extra_fields.patch`](patches/state_sizes_and_extra_fields.patch) | Fix mapper 342 work RAM length, extra field storage and state sizing. `hb11`, md5 `d7575136a248d017686db2e7136348ba` |

- **Checked** (on the web, 2026-10-29): upstream `63643ba`'s `src/mappers/mapper014.c` (110 lines) still contains the two lines the patch removes, `SetWriteHandler(0x4100, 0xFFFF, UNLSL1632CMDWrite);` and `GenMMC3_Init(info, 256, 512, 0, 0);`.
- **Checked** (2026-12-25): built `hb1` and `hb2` side by side and compared all 322 object files. **Only `mapper176.o` and `libretro.o` (the version text) differ**, so every other mapper is the same code as before. Two other mapper 176 games, the Korean translations of "Hiryuu no Ken II" and "Hiryuu no Ken Special" (submapper 0), start as before, and "Hiryuu no Ken Special" stayed in step on two devices over netplay at 59 fps.
- **Did the first patch break other games?** (during development) We took 44 games from the 234 NES titles on one test device: one ROM per mapper, the mapper 14 titles and the Disk System. Each ran for 600 frames on the stock core and on this one, and we compared the last screens. **43 were pixel-identical.** The one difference is this ROM (black screen on stock, title screen here, which is the fix). One of the 43, Megami Tensei II (Korean), differed at first only because it loaded a save file written by the earlier stock run; after deleting the save and running both again, they matched. CPU use in the same scene matched stock too (RetroArch main thread 44–47% vs 40–48%).

## Upstream status

Not sending it for now. In the old implementation at `63643ba` (`src/mappers/mapper014.c`) this was a clear defect: no work RAM, and the registers intercepting `$6000`–`$7FFF` writes. But upstream has since moved the file to `src/boards/14.c` and rewritten mapper 14 on top of `asic_mmc3.h` (seen at `ac0d00a`, 2026-10-11), so this patch no longer applies. If the same Korean ROM still shows a black screen with the new implementation, send a small PR or issue then, written against the new code. The mapper 176 gap was still there upstream: `src/boards/fk23c.c` had no read handler for `$5000`–`$5FFF` either when we looked on 2026-12-25, so we sent a small PR against the new file ([#670](https://github.com/libretro/libretro-fceumm/pull/670)), and it was merged on 2026-12-27. The 512 KB VRC4 fix has nothing to send: upstream's rewritten VRC4 (`src/boards/21_22_23_25.c`, read at `8fdf9a1` on 2026-12-26) already allows programs of that size. The details are in `upstream_pr_candidate` of [`cores/MANIFEST.misc.jsonl`](../MANIFEST.misc.jsonl).

## License

Upstream FCEUmm is licensed under the **GPL-2.0-or-later** (`Copying` is GPLv2, kept in [`LICENSES/libretro-fceumm_Copying`](../../LICENSES/libretro-fceumm_Copying); the file headers say "version 2 … or (at your option) any later version"). This patch is under the same terms, and when we distribute the core binary, we publish the modified source (this patch) with it.
