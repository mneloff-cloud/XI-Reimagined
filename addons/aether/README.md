# XI: Aether 0.6.3 — Serenity (development preview)

I wanted the main menu to feel like a real single-player Final Fantasy party screen, not another tiny MMO window. Aether adds a large, TV-readable party and character presentation over native XIRML menus, with HP/MP/TP/EXP, portraits, status effects, a compact battle HUD, and a selected-target display. I still want the original commands and controller navigation to work. It integrates with existing Gambits and Forever squad information; it does not replace their logic or change combat rules.

[![Aether · Party menu](../../docs/screenshots/01-aether-full-party.png)](../../docs/screenshots/01-aether-full-party.png)

Aether party menu from the Harmony build. [View all nine screenshots](../../docs/screenshots/README.md)

## Required setup — read this first

Aether **requires a compatible installed XIRML plugin and its stock resources** (https://github.com/sruon/xirml). The exact Forever menu contracts need compatibility changes. Copying only the Lua folder is not enough. Follow the [complete installation guide](../../AETHER-FOREVER-INSTALL.md), which includes the local contract patch, XIRML theme/templates, settings changes, and Echo compatibility. Do not install older Aether patches afterward. Developed for Forever Offline; other clients, resolutions and XIRML revisions are not verified. HXUI should be disabled when reproducing this setup to avoid duplicate HUDs.

## Commands

| Command | Purpose |
|---|---|
| `/aether help` | Command list |
| `/aether preview` | Toggle a temporary demonstration |
| `/aether open` / `/aether close` | Show or hide party presentation |
| `/aether on` / `/aether off` | Enable or disable Aether |
| `/aether auto on` / `off` | Automatically follow native menus |
| `/aether width 72` | Party panel width in percent (52–84) |
| `/aether dock 100` | Command passthrough height (50–100; 100 is the safe default) |
| `/aether dim 0` | Command-side dimming (0–35) |
| `/aether battle on` / `off` | Compact combat party HUD |
| `/aether target on` / `off` | Target HUD |
| `/aether echo on` / `off` | Automatic XIRML native-chat compatibility request |
| `/aether trace on` / `off` | Menu diagnostics |
| `/aether status` | Menu signature, combat, portrait information |
| `/aether portraits` | Clear portrait lookup/cache state and retry |
| `/aether face Name 1 0` | Manual race (1–8) and face (0–15) override |
| `/aether face Name auto` | Restore automatic portrait lookup |
| `/aether exp` | Refresh squad EXP information; open main menu afterward |
| `/aether gambits` | Open existing Gambits editor |
| `/aether squad` | Explain existing squad management; no automatic squad call |
| `/addon unload aether` | Unload overlay |

Portraits are read from the user's own Forever assets; optional cache converters in the Ashita root avoid problematic texture rendering. The game and assets are not distributed. If the face is not available, a job portrait is used. The fallback native menu remains necessary for some screens; native nation/rank profile and the tiny unidentified coordinate display are unresolved. Party EXP/effects depend on actual client/squad data; unavailable data is not invented. The original core menu contract worked in Matt’s setup; Serenity itself and this new public installer have not been live-tested. Read the [patch history](../../AETHER-ECHO-CHANGELOG.md).
