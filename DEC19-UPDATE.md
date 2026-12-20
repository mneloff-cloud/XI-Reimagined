# XI: Reimagined — December 19 • XP Impact & Interface Controls

Development preview. Windows and live gameplay checks are still pending.

## Upgrade from December 18 Hotfix 2 or the Interface update

1. Close the game and Ashita. Back up the files below outside Ashita and save a copy of your config folder.
2. Extract the small update to a temporary folder. Copy only the files for add-ons you already use into the matching folders in Ashita. Merge folders. Keep your portraits, settings, macros and other files.

| Component | Files under Ashita |
|---|---|
| Aether and Squads | `addons/aether/aether.lua` and `addons/aether/controller_bridge.lua` together |
| Echo | `addons/echo/echo.lua` |
| Impact | `addons/impact/impact.lua` |
| Atlas with existing Boussole and Journal integration | `addons/boussole/xi_atlas.lua` |

3. Restart fully and load your usual add-ons. Test the party HUD, open Journal and Atlas, then try a zone change. If Echo controls are empty, load Echo 0.3.64 and reopen settings. Check that Ashita can write to `config/addons`.
4. To undo the update, close the game and restore the backed-up files and any settings you changed. Recovery v2 is for specific older files. It cannot roll back this update.

**New or older installation?** Use the [complete collection and installation guide](https://github.com/mneloff-cloud/XI-Reimagined#installation). The small update does not install XIRML, Boussole, Journal or other dependencies. Keep the December 18 DAT correction. Jump remains optional and local Forever Offline only.

## Aether

Open **Add-on settings → Party HUD** to change the size, position and background or hide individual party slots. Hiding a slot leaves the squad member in the party. Other categories cover tactical controls, the target HUD, Atlas and Echo. Check the category before confirming a reset. Camp and equipment commands still require matching Forever server support.

## Echo

**XP Impact** gives XP and limit points their own animated display. Awards rise and pulse, with up to three visible at once. The emphasis grows through chain 10 and the label keeps counting after that. Echo pairs matching chat and packet receipts to avoid double popups. You don’t need Impact for this. Load Echo before using Aether’s **Echo notifications** controls. Try `/xecho test` for a sample and check real chains in battle.

## Atlas

In Aether’s **Add-on settings**, use **Atlas main map & theme** for marker sizes, theme, opacity and zoom speed. **Atlas minimap** controls size, position, zoom and information text. Atlas reads these preferences from `Ashita/config/addons/xi-atlas-visual.txt`. Keep your existing file. The Journal handoff and optional objective tracker remain available.

## Impact

Impact now prepares fonts in stages during idle frames after startup. Your existing size and filters stay in place. Try `/impact test ws` after loading. XP and chain effects are handled by Echo.

## Chronicle

The December 19 package keeps the 0.7.15 dialogue and shop positioning behavior. Use `/chronicle settings` to adjust placement. Check NPC and shop dialogue at your resolution. Gameplay confirmation is pending.

## Xivoices

Keep the existing 0.5.4 bridge and Q4 0.6.2 if already up to date. Cached playback and cancellation remain enabled. Keep your local casting and audio library. Use `START-VOICES-Q4-LATENCY.cmd` for Q4. Uncached dialogue can still take time.
