<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# PCSX Rearmed PS1 Link — PlayStation link-cable play for two devices

> A libretro core plan for running two PlayStation consoles joined by an emulated link cable inside one core, so PS1 link-cable games can be played on two handhelds over RetroArch netplay. Not yet built — see Status below.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/ps1-pcsx-rearmed-link-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | |
|---|---|
| **Core file** | `pcsx_rearmed_link_libretro.so` — not yet built; no prebuilt file exists for this package |
| **Version** | none yet — awaiting a base commit and patches |
| **md5** | none yet |
| **Upstream** | [libretro/pcsx_rearmed](https://github.com/libretro/pcsx_rearmed) — base commit to be chosen |
| **License** | GPL-2.0-or-later (upstream); patches follow the same terms |
| **Tested on** | none yet |

## Status: planned, not implemented

This package is a placeholder for the PS1 core requested in [issue #1](https://github.com/Squirbie/handheld-link-cores/issues/1) (Library standardization). No patch set, no prebuilt core, and no base commit exist yet.

What would be needed to ship it:

1. Pick a base commit of libretro/pcsx_rearmed and record it in `patches/series`.
2. Add patches that serialize the full PS1 state (SPU, GPU, CDROM, MDEC, controller pak / memory card) so rollback netplay stays in sync.
3. Add a link path: either two PS1 consoles in one core in lockstep (like mGBA Dual) or a netpacket path that sends link bytes between two devices.
4. Add per-player memory cards so the guest keeps its own save.
5. Build for aarch64 Linux and record the md5.

Until then this row exists only in the manifest and the README table.

## What it would do

PS1 games that used a link cable (or the serial/IrDA port) need both devices to see the same console state. This core would put two PlayStations inside one core and wire them with an emulated link cable, so the host's screen shows console 1P and the guest's screen shows console 2P.

- **Stays in sync.** Deterministic save states plus rollback netplay keep both devices identical.
- **Everyone keeps their own save.** Per-player memory card mode lets the guest play on their own card.
- **Link-cable games.** Games that only open a link session when a cable is present would work over Wi-Fi.

## Core options

None defined yet.

## Install on KNULLI

Not available yet — no prebuilt file exists.

## Build from source

```sh
# Placeholder — replace with the real base commit and patch series once they exist
git clone https://github.com/libretro/pcsx_rearmed && cd pcsx_rearmed
# git checkout <BASE_COMMIT>
# PATCHES=/path/to/handheld-link-cores/cores/ps1-pcsx-rearmed-link/patches
# for p in "$PATCHES"/*.patch; do patch -p1 < "$p" || break; done
# make -f Makefile.libretro platform=unix
```

## Patches

None yet. `patches/` is empty until a base commit and patch set are chosen.

## Upstream status

Not planned yet. PCSX Rearmed's netplay/serial state would need upstream work before a link-cable feature is a realistic PR candidate. The setup-specific parts (two consoles in one core, per-player memory cards) belong in this repo, not upstream.

## License

- Upstream PCSX Rearmed uses GPL-2.0-or-later; modified versions must ship complete source.
- Any patches written here follow the same terms.
