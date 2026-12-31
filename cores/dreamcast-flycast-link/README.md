<p align="center"><a href="README.md"><img src="../../docs/images/lang-en-on.svg" height="44" alt="English (selected)"></a><a href="README.ko.md"><img src="../../docs/images/lang-ko-off.svg" height="44" alt="한국어"></a></p>

# Flycast Dreamcast Link — Dreamcast modem/broadband play for two devices

> A libretro core plan for running two Dreamcast consoles joined by an emulated modem/broadband link inside one core, so Dreamcast network games can be played on two handhelds over RetroArch netplay. Not yet built — see Status below.

[![Download](https://img.shields.io/badge/download-linux%20aarch64-2f81f7?style=for-the-badge&logo=github)](https://github.com/Squirbie/handheld-link-cores/releases/latest/download/dreamcast-flycast-link-linux-aarch64.zip) &nbsp; [← All cores](../../README.md)

| | |
|---|---|
| **Core file** | `flycast_link_libretro.so` — not yet built; no prebuilt file exists for this package |
| **Version** | none yet — awaiting a base commit and patches |
| **md5** | none yet |
| **Upstream** | [libretro/flycast](https://github.com/libretro/flycast) — base commit to be chosen |
| **License** | GPL-2.0-or-later (upstream); patches follow the same terms |
| **Tested on** | none yet |

## Status: planned, not implemented

This package is a placeholder for the Dreamcast core requested in [issue #1](https://github.com/Squirbie/handheld-link-cores/issues/1) (Library standardization). No patch set, no prebuilt core, and no base commit exist yet.

What would be needed to ship it:

1. Pick a base commit of libretro/flycast and record it in `patches/series`.
2. Add patches that serialize the full Dreamcast state (SH-4, AICA sound, GD-ROM, PowerVR) so rollback netplay stays in sync.
3. Add a link path: bridge the Dreamcast's modem/broadband adapter calls into netplay packets between two devices.
4. Add per-device VMU memory cards so the guest keeps its own save.
5. Build for aarch64 Linux and record the md5.

Until then this row exists only in the manifest and the README table.

## What it would do

Dreamcast games that used the modem or broadband adapter (Phantasy Star Online, ChuChu Rocket!, and others) need both devices to see the same console state. This core would put two Dreamcasts inside one core and wire them with an emulated link, so the host's screen shows console 1P and the guest's screen shows console 2P.

- **Stays in sync.** Deterministic save states plus rollback netplay keep both devices identical.
- **Everyone keeps their own save.** Per-device VMU mode lets the guest play on their own memory card.
- **Network games.** Games that only open a session when a modem/broadband adapter is present would work over Wi-Fi.

## Core options

None defined yet.

## Install on KNULLI

Not available yet — no prebuilt file exists.

## Build from source

```sh
# Placeholder — replace with the real base commit and patch series once they exist
git clone https://github.com/libretro/flycast && cd flycast
# git checkout <BASE_COMMIT>
# PATCHES=/path/to/handheld-link-cores/cores/dreamcast-flycast-link/patches
# for p in "$PATCHES"/*.patch; do patch -p1 < "$p" || break; done
# make -f Makefile.libretro platform=unix
```

## Patches

None yet. `patches/` is empty until a base commit and patch set are chosen.

## Upstream status

Not planned yet. Flycast's netplay/modem state would need upstream work before a link feature is a realistic PR candidate. The setup-specific parts (two consoles in one core, per-device VMUs) belong in this repo, not upstream.

## License

- Upstream Flycast uses GPL-2.0-or-later; modified versions must ship complete source.
- Any patches written here follow the same terms.
