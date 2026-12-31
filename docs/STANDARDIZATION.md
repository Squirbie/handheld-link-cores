# Library standardization — cross-CFW adoption of handheld-link cores

> Handheld Link Cores: link-cable and local-wireless multiplayer for two handhelds, over Wi-Fi.
> This document defines the contract that lets any Linux CFW (KNULLI, muOS, ROCKNIX, Batocera, …) adopt these cores and run cross-platform netplay.

## Why standardize

Every Linux CFW today rolls its own netplay implementation — Slot for Anbernic XX devices, NX Redux for Trimui Brick, and so on. Two devices running different CFWs cannot link up because each ships a different patched core, a different install path, and a different way to start a netplay room.

This project ships one set of patched libretro cores with a fixed, documented interface. If CFWs standardize on the same cores and the same integration points, then:

- Any two handhelds, regardless of CFW, can host and join the same netplay room.
- A fix landed in one core benefits every CFW at once.
- CFW maintainers stop maintaining their own netplay patches and instead track these cores.

## What a core must provide (the interface contract)

Every core folder in this repo follows the same layout so CFWs can integrate them generically.

### 1. Folder layout

```
cores/<package>/
  README.md            English description (base commit, patches, options, install)
  README.ko.md         Korean translation
  patches/             Patch files applied in order
  patches/series       Ordered list of patches (when more than one)
  all-in-one/          Optional single combined patch against the base commit
```

A package name is lowercase, dash-separated: `<system>-<core>-<variant>`, e.g. `gba-mgba-dual`, `ds-melonds-ds`, `arcade-mame2003-plus`.

### 2. Core file

- One prebuilt `.so` per release, named `<package>_libretro.so` (or `<variant>_libretro.so`).
- Built for `aarch64 Linux` by default; other platforms rebuild from the patches.
- The md5 of the released file is recorded in `MANIFEST.*.jsonl` and in the package README.

### 3. Core info file (`.info`)

Cores shipped under a new name need a `*.libretro.info` file with `display_name` set. It goes next to the `.so` in `/usr/share/libretro/info/`. Cores that replace a stock core under the stock name do not need a new info file.

### 4. Save files

- Console 1P / host uses the normal `.srm` next to the ROM.
- Console 2P / guest uses `<ROM name>.p2.sav` (per-player saves) on the host; the guest writes nothing to the host's save.
- Dual cores keep both consoles' state in one save state, plus a ROM fingerprint.

### 5. Netplay features flag

Each core advertises `netplay` in EmulationStation's feature table so the "start netplay game" entry appears:

```xml
<core name="<core_file_without_.so>" features="netplay" />
```

### 6. Install paths (KNULLI defaults, overridable)

- Core: `/userdata/system/hanbang_cores/<file>.so`, symlinked into `/usr/lib/libretro/`.
- Info: `/usr/share/libretro/info/<file>.info`.
- Config per game: `/userdata/system/knulli.conf` → `<system>["<ROM>"].core=<core_name>`.
- Glue scripts: `/userdata/system/scripts/` and `/userdata/system/claude/`.

### 7. Upstream provenance

Every package records, in its README and in `MANIFEST.*.jsonl`:

- `upstream_repo` — the upstream repository URL.
- `upstream_base` — the base commit/tag the patches apply to.
- `patches` — the patch files, in order.
- `upstream_pr_candidate` — whether a fix belongs upstream, and why.

This lets any CFW rebuild from the same source and the same patches.

## Adding a new system

1. Create `cores/<package>/` with `README.md`, `README.ko.md`, and `patches/`.
2. Add a manifest entry to `cores/MANIFEST.<group>.jsonl` (group = `gb`, `ds`, `arcade`, `misc`).
3. Add a row to the "What's inside" table in `README.md` (English) and `README.ko.md` (Korean).
4. Add the package to `ALL_PKGS` and `pkg_meta()` in `install.sh`.
5. Add a test to `test/` that validates the new package's contract.

## Systems tracked here

| System | Package | Upstream | Status |
|---|---|---|---|
| Nintendo DS | `ds-melonds-ds` | rafaelvcaetano/melonDS-android | shipped |
| Nintendo DS | `ds-dsperate` | beebono/DSperate | shipped |
| Game Boy / Color | `gb-gambatte-link` | libretro/gambatte-libretro | shipped |
| Game Boy Advance | `gba-mgba-dual` | libretro/mgba + tangobattle/mgba | shipped |
| Game Boy Advance | `gba-gpsp-rfu` | libretro/gpsp | shipped |
| WonderSwan | `wswan-mednafen-dual` | libretro/beetle-wswan-libretro | shipped |
| Neo Geo Pocket | `ngp-mednafen-dual` | libretro/beetle-ngp-libretro | shipped |
| Game Gear | `gg-genesisplusgx-dual` | libretro/Genesis-Plus-GX | shipped |
| MSX | `msx-bluemsx` | libretro/blueMSX-libretro | shipped |
| NES / Famicom | `nes-fceumm-mapper14` | libretro/libretro-fceumm | shipped |
| DOS | `dos-dosbox-pure-ipx` | schelling/dosbox-pure | shipped |
| Arcade | `arcade-mame2003-plus` | libretro/mame2003-plus-libretro | shipped |
| Arcade | `arcade-fbneo` | libretro/FBNeo | shipped |
| Arcade | `arcade-mahjong-pad` | wraps FBNeo / MAME | shipped |
| Sony PlayStation (PS1) | `ps1-pcsx-rearmed-link` | libretro/pcsx_rearmed | planned (see below) |
| Sega Dreamcast | `dreamcast-flycast-link` | libretro/flycast | planned (see below) |
| Nintendo 64 | `n64-mupen64plus-link` | libretro/mupen64plus | planned (see below) |

## Planned systems: PS1, Dreamcast, N64

The issue asks for PS1, Dreamcast, and N64. NX Redux ships implementations of these; here is how each would be added to this library, following the same contract.

### PS1 — `ps1-pcsx-rearmed-link` (libretro/pcsx_rearmed)

PCSX Rearmed is the PS1 libretro core already present on most CFWs (`pcsx_rearmed`). PS1 games that link over a link cable (or over netplay) need:

- A deterministic save state (so rollback does not drift) — the SPU, GPU, CDROM and MDEC state must all be serialized.
- A link path: either a dual-PS1 front end in one core (two consoles, lockstep, like mGBA Dual) or a netpacket path that sends link bytes between two devices.
- Per-player memory cards so the guest keeps its own save.

Upstream: https://github.com/libretro/pcsx_rearmed — the patches would live in `cores/ps1-pcsx-rearmed-link/patches/` against a chosen base commit, with a `patches/series` file.

Not yet built: no patch set or prebuilt core exists for PS1 link in this repo. A CFW that wants PS1 netplay should start from the pcsx_rearmed base, serialize the missing state, and add a link/transport layer.

### Dreamcast — `dreamcast-flycast-link` (libretro/flycast)

Flycast is the Dreamcast libretro core (`flycast`). Dreamcast games that used the modem or broadband adapter (e.g. Phantasy Star Online, ChuChu Rocket!) need:

- A network/bridge transport that turns the Dreamcast's dial-up/broadband calls into netplay packets between two handhelds.
- Deterministic save states (the SH-4, AICA sound, GD-ROM and PowerVR state).
- A per-device save (VMU) so the guest keeps its own memory card.

Upstream: https://github.com/libretro/flycast — patches in `cores/dreamcast-flycast-link/patches/`.

Not yet built: no patch set or prebuilt core exists for Dreamcast link in this repo.

### Nintendo 64 — `n64-mupen64plus-link` (libretro/mupen64plus)

Mupen64Plus is the N64 libretro core (`mupen64plus_next` / `mupen64plus`). N64 games that used the Controller Pak or the Transfer Pak (Game Boy ↔ N64) need:

- Deterministic save states (RSP, RDP, VI, AI, PI, SI, RTC and controller pak).
- A link path for Controller Pak / Transfer Pak traffic between two devices.
- Per-player saves so the guest keeps its own Controller Pak.

Upstream: https://github.com/libretro/mupen64plus-libretro (and the upstream mupen64plus projects) — patches in `cores/n64-mupen64plus-link/patches/`.

Not yet built: no patch set or prebuilt core exists for N64 link in this repo.

## How a CFW adopts the library

1. Pick the packages it wants from `ALL_PKGS` in `install.sh`.
2. Download each release zip, verify it against `SHA256SUMS.txt`.
3. Put each core `.so` in `/userdata/system/hanbang_cores/` (or the CFW's core folder) and symlink/link it into the libretro core directory.
4. Install each core's `.info` file (for cores under a new name) into `/usr/share/libretro/info/`.
5. Add `<core name="<core>" features="netplay" />` to the EmulationStation feature table.
6. Map games to cores in `knulli.conf` (or the CFW's equivalent) using the core name.
7. Install `knulli-scripts` for the one-button Join / Solo prompt, per-player saves and DS direct link.

## Contributing back

If a fix belongs upstream, send it there (see `UPSTREAM.md` for the ready-to-send PR texts). Keep setup-specific features (dual consoles in one core, per-player saves, CFW glue) in this repo.

Standardizing on these cores means every CFW runs the same code, so a netplay room opened on a KNULLI device can be joined from a muOS, ROCKNIX or Batocera device — cross-platform netplay.
