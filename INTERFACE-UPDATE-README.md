# XI: Reimagined — The Interface & Party Management Update

Developmental public update. Independent Windows and in-game confirmation is pending.

## Updating Hotfix 2

Close FFXI and Ashita. Back up the following files outside Ashita, keeping their folders together.

- `addons/aether/aether.lua`
- `addons/aether/controller_bridge.lua`
- `addons/echo/echo.lua`
- `addons/boussole/xi_atlas.lua`

Extract the update into a temporary folder. Copy only the files for add-ons you already use into the matching Ashita folders. Copy both Aether files together. Merge folders and keep your settings, portraits and other files. Restart fully. To roll back, close the game and restore the files you backed up.

Start with the complete collection for a fresh setup or earlier builds. The small ZIP assumes the December 18 Hotfix 2 dependencies, including XIRML for Aether and the installed Boussole and Journal integration for Atlas. Some party controls require corresponding Forever server support. Recovery v2 does not install or undo this update. Do not copy the older experimental 0.7.42 scaling files over 0.7.43.

## Changes

Aether 0.7.43 reorganizes Squad Management and adds Camp level ranges and a reference level. Open a member’s **Character & equipment** screen to browse slots, read available item descriptions and manage Auto-equip locks. Use the Lore and Ledger buttons to switch members. Advanced gear management still uses the native squad interface. Full attributes and equipment textures aren’t included.

Under **Add-on settings**, choose **Tactical menu size** (80–130%). This affects the field panel. The build also adjusts the Journal layout and allows mounted access in supported states.

Echo 0.3.57 routes recognized recruitment receipts, including arrivals and departures, to squad notices. If you miss one, check `/xecho history` or use `/xecho off` to compare native chat.

Atlas 0.14 adds a map legend, a clearer focus border and updated controller hints. Press X to switch between the map and list. The D-pad pans or selects according to focus. Mounted access depends on the game state. The Journal objective handoff remains available.
