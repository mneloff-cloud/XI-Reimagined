# XI: Aether 0.6.3 — Serenity (development preview)

I wanted the main menu to feel like a real single-player Final Fantasy party screen, not another tiny MMO window. Aether adds a large, TV-readable party and character presentation over native XIRML menus, with HP/MP/TP/EXP, portraits, status effects, a compact battle HUD, and a selected-target display. I still want the original commands and controller navigation to work. It integrates with existing Gambits and Forever squad information; it does not replace their logic or change combat rules.

## Start here on Windows

1. **Before installing:** Back up Ashita. [XIRML](https://github.com/sruon/xirml/releases) draws the menu panels. If it's already working, keep it. Otherwise follow [the plugin walkthrough](../../AETHER-FOREVER-INSTALL.md#2-check-xirml-first) to match it to Ashita v4. I can't confirm a specific release for every Forever setup.
2. **Once:** [Get Aether + Echo](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/Aether-0.6.3-Echo-0.3.34-dev.zip) or use the full package. Extract outside Ashita. Follow the [installation and rollback guide](../../AETHER-FOREVER-INSTALL.md) to check Python, verify your menu files and run the installer. Copying just the Lua folder misses the fixes. Stop on a mismatch. Save your backup path and skip the older patches.
3. **Each session:** [Start XIRML, Aether and Echo in order](../../AETHER-FOREVER-INSTALL.md#each-time-you-play). Disable HXUI if you see overlapping displays. Use `/aether status` and open the main menu to check the party panel. Other clients, resolutions and plugin revisions are unverified.
4. **If something goes wrong:** Try `/aether off` for the overlay or `/xecho off` for chat. If menus still fail, close the game and [restore the installer backup](../../AETHER-FOREVER-INSTALL.md#rollback).

[![Aether · Party menu](../../docs/screenshots/01-aether-full-party.png)](../../docs/screenshots/01-aether-full-party.png)

Aether party menu from the Harmony build. [View all nine screenshots](../../docs/screenshots/README.md)

## Commands

Type one command at a time in game chat. For example, type `/aether battle off` to hide the compact battle panel and `/aether battle on` to bring it back.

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
