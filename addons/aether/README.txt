# XI: Aether 0.7.3 — Crystal (development preview)

I wanted the main menu to feel like a real single-player Final Fantasy party screen, not another tiny MMO window. Aether adds a large, TV-readable party and character presentation over native XIRML menus, with HP/MP/TP/EXP, portraits, status effects, a compact battle HUD, and a selected-target display. I still want the original commands and controller navigation to work. It integrates with existing Gambits and Forever squad information; it does not replace their logic or change combat rules.

## Start here on Windows

1. **Before installing:** Back up Ashita. [XIRML](https://github.com/sruon/xirml/releases) draws the menu panels. If it's already working, keep it. Otherwise follow [the plugin walkthrough](../../AETHER-FOREVER-INSTALL.md#2-check-xirml-first) to match it to Ashita v4. I can't confirm a specific release for every Forever setup.
2. **Once:** [Get Aether Crystal](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Aether-0.7.3-Crystal-Public.zip) or use the full package. Extract outside Ashita. Follow the [installation and rollback guide](../../AETHER-FOREVER-INSTALL.md) to check Python, verify your menu files and run the installer. Copying just the Lua folder misses the fixes. Stop on a mismatch. Save your backup path and skip the older patches.
3. **Each session:** [Start XIRML and Aether, then Echo if installed](../../AETHER-FOREVER-INSTALL.md#each-time-you-play). Disable HXUI if you see overlapping displays. Use `/aether status` and open the main menu to check the party panel. Other clients, resolutions and plugin revisions are unverified.
4. **If something goes wrong:** Try `/aether off` for the overlay or `/xecho off` for chat. If menus still fail, close the game and [restore the installer backup](../../AETHER-FOREVER-INSTALL.md#rollback).

[![Adventure dashboard — six-member party, portraits, jobs, resources and buffs](../../docs/screenshots/aether/01-adventure-party.png)](../../docs/screenshots/aether/01-adventure-party.png)

I can check all six party members, their jobs and their buffs from the main menu. [View all 24 screenshots](../../docs/screenshots/README.md)

## Command Deck and Gambits

The Deck uses Forever’s existing Squads and Gambits commands. It needs those features on your server. The original editors stay available.

1. Open the native main menu out of combat. I use Start. Press **Y/Triangle** or enter `/aether manage`. Try viewing a member’s gear first.
2. Use Up/Down to move through the five visible rows and wrap around. Left/Right jump pages. Use A/Cross to confirm and B/Circle to go back. Controller mappings can differ. Try `/aether deck swap` if DirectInput confirm and cancel are reversed.
3. Choose a member and category. You can manage supported gear, jobs, character and combat settings, and saved Gambit sets. Edit, duplicate or reorder a rule, review it, then choose **Save**. Refresh before retrying if the server doesn't reply. For advanced rule creation use the original editor via `/aether gambits`.
4. Use `/aether deck off` to disable the experimental controller bridge for the session. The normal menu still works.

**Echo is separate.** Crystal defaults to native chat for Echo compatibility. For XIRML chat without Echo, enter `/aether echo off` and then select your XIRML chat settings. For the optional experimental menu file profile, see the [alternate DAT notes](../../ALTERNATE-DAT-TEST.txt).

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
| `/aether manage` | Open/close Squad Management when native main menu is open out of combat |
| `/aether deck on` / `off` | Enable/disable controller bridge for this session |
| `/aether deck swap` | Swap DirectInput confirm and cancel |
| `/aether nav up/down/left/right/ok/back` | Send one navigation action to active Deck (choose one) |

## Limitations / support

The original core menu contract worked in the developer's setup. Crystal and this public package still need real Windows/Ashita/controller testing. Previous Crystal development notes report Lua parsing and simulated controller/editor/geometry checks passing. Native nation/rank profile and tiny coordinate readout remain unresolved. Portraits use local Forever assets with fallback; squad data is shown only when available. Other server protocols are not guaranteed compatible. See the optional alternate DAT test notes for one additional fingerprint; it is not the default installer and has not been live-tested. No general support promise. Credits and GPL notices for XIRML adaptations are in `compatibility/xirml` at the package root.
