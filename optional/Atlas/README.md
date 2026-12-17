# XI: Atlas 0.12

[Download XI-Atlas-0.12.zip](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Atlas-0.12.zip) · Development preview for Windows and Forever Offline

I like being able to glance at my party’s direction on the minimap, then open the bigger map to find an objective. Atlas adds player and party direction, nearby NPCs and Journal markers. Grid positions are approximate. Some objectives only have a zone name. This build doesn’t browse every zone.

| Valkurm Dunes map and objectives | Zoomed map near the outpost |
|---|---|
| [![Valkurm Dunes map and objectives](../../docs/screenshots/atlas/valkurm-dunes.png)](../../docs/screenshots/atlas/valkurm-dunes.png) | [![Zoomed map near the outpost](../../docs/screenshots/atlas/map-zoom.png)](../../docs/screenshots/atlas/map-zoom.png) |

| Minimap and field shortcuts on the beach | Arriving in Southern San d’Oria |
|---|---|
| [![Minimap and field shortcuts on the beach](../../docs/screenshots/atlas/beach-minimap.png)](../../docs/screenshots/atlas/beach-minimap.png) | [![Arriving in Southern San d’Oria](../../docs/screenshots/atlas/city-arrival.png)](../../docs/screenshots/atlas/city-arrival.png) |

| Nearby quest on the city map | Southern San d’Oria objectives and landmarks |
|---|---|
| [![Nearby quest on the city map](../../docs/screenshots/atlas/quest-nearby.png)](../../docs/screenshots/atlas/quest-nearby.png) | [![Southern San d’Oria objectives and landmarks](../../docs/screenshots/atlas/city-map.png)](../../docs/screenshots/atlas/city-map.png) |

<details>
<summary>See the minimap while exploring the palm grove</summary>

[![Running through the palms](../../docs/screenshots/combined/palms.png)](../../docs/screenshots/combined/palms.png)

</details>

## New installation

1. Use Ashita 4.30 and [Aether 0.7.31](../../AETHER-FOREVER-INSTALL.md). Get [Boussole 1.19 by looney](https://github.com/loonsies/boussole/tree/1.19) and [Kxteel’s Journal V0.4.7](https://github.com/Kxteel/ffxi-journal/tree/V0.4.7). Follow their installation guides. Keep upstream data, credits and licenses. Journal Controller V2 is optional.
2. Look inside Ashita for `addons/boussole/boussole.lua`, `addons/journal/journal.lua` and `addons/aether/xi_focus.lua`. Test both upstream add-ons before patching. Close the game and back up both folders outside Ashita.
3. Extract this ZIP outside Ashita. In the full collection open `optional/Atlas`. With Python 3.11 and the Windows launcher installed, double-click **INSTALL-ATLAS.cmd**. Enter the Ashita folder containing addons. Wait for **INSTALLED** and save the backup location. If you get **NOT INSTALLED**, check versions and filenames. Never force a mismatched patch.
4. In game load Journal and Boussole with `/addon load journal` and `/addon load boussole`. Type `/atlas show`, then close chat. Atlas runs inside them. Disable duplicate minimaps only after this works.

## Controls

- Field X/Square opens the map with a single available XInput pad, triggers released and menus closed. X in Aether’s main menu still opens Journal. Try `/atlas field off` if the shortcut conflicts. On DirectInput bind `/atlas show`.
- D-pad pans. X switches focus to objectives. Up/down selects and left/right filters. A centers, LB/RB zoom, Y opens Journal and B backs out.
- `/atlas mini` toggles the minimap. Use `/atlas npc off` or `/atlas npc on` for NPCs. Try `/atlas refresh` and `/journal atlas-export` for stale data. Keep local progress snapshots private.
- `/atlas hide` closes the large map. `/atlas redirect off` leaves slash /map to the original handler. Native menu dispatch may differ. `/atlas off` disables Atlas and `/atlas on` restores it.

Use `/atlas status` to check readiness, input focus and field binding state. After `/atlas off`, type `/atlas on` to restore the minimap and slash redirect. Re-enable the X shortcut separately with `/atlas field on`.

## Update and rollback

Close the game. If both main Lua files contain **XI ATLAS BRIDGE 0.4** (the integration marker), back up and replace only `addons/boussole/xi_atlas.lua` and `addons/journal/xi_atlas_export.lua` from this patch. Restore those copies to undo. If partly patched or on an older bridge, restore matching originals first. For a fresh patch rollback, copy the backed-up addons tree from `xi-atlas-backups` under Ashita back to its original locations and remove the two new modules. Keep character data and any separate Journal UI patch.
