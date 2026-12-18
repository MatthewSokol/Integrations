# CurseForge setup for Integrations

## 1 Create the project (your account)

CurseForge > Create Project > World of Warcraft > Addon. Done: project ID **1885182**, now in the TOC. The project can stay unpublished until the first Beta.

| Field | Value |
| --- | --- |
| 1.1 Name | Integrations |
| 1.2 Slug | integrations (it's free: checked 2026-12-18) |
| 1.3 Summary | Hub for bridge addons, plus pairings for yours |
| 1.4 Game version / flavor | WoW Forever (1.60.1, interface 16001) |
| 1.5 Primary category | Miscellaneous |
| 1.6 Other categories | none |
| 1.7 License | MIT |
| 1.8 Description | Paste `README.md` from "# Integrations" down (screenshots come later) |
| 1.9 Logo | `docs/icon.png` (400x400, from `docs/icon-source.png`) |

## 2 Icon prompt for ChatGPT

```
Create a square game-addon icon for a World of Warcraft addon called "Integrations": a hub that connects pairs of other addons with small "bridge" addons.

Subject: two interlocking chain links or rings, one warm gold and one cool sky blue, linked in the middle. A small stone arch bridge may sit subtly behind or beneath them.
Style: World of Warcraft UI icon art. Painterly but clean, slightly embossed metal with a soft rim light, in the spirit of Blizzard's ability and item icons without copying any real one.
Composition: centered, bold silhouette, fills about 80% of the frame. It must stay readable at 16x16 pixels, so no fine detail, no text, no letters, no logos.
Background: a dark charcoal-brown round badge with a thin bronze rim, on a fully transparent background.
Output: 1024x1024 PNG with an alpha channel, square, no drop shadow outside the badge.
```

Done: `Integrations/Icon.tga` (64x64) and `docs/icon.png` (400x400) come from `docs/icon-source.png`.

## 3 Later

- 3.1 The two bridges need CurseForge projects too, so Integrations can link players to them (their Get buttons show a CurseForge search until then).
- 3.2 Screenshots: after the first in-game test, from `/intg demo shots`.
