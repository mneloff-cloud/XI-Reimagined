# XI: Atlas 0.15 and Journal 0.4.5

[Current 0.5.7 progression](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Reimagined-Progression-0.5.7.zip) · [Setup and upgrade](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/PROGRESSION.md) · [Reward catalog](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/REWARDS.md)

Expanded Vana’diel 0.2.8 · Coliseum 0.3.2 · Hunts, Camps and Legends 0.5.7.5. For this release, install the progression client after the base integrations. Do not apply earlier R2 files afterward. The original download instructions below apply to earlier builds.

[Guild & Journal R2](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/GUILD.md) · [Drop-in client](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Guild-Journal-R2.zip) · [Legacy Hunts 0.5.6.1](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Hunts-0.5.6.1-Forever-0.5.0-Guild-R2.zip) · [Current Hunts 0.5.7.1](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Hunts-0.5.7.1-Forever-0.5.7-Guild-R2.zip)

Restore previous Hunts before copying the drop-in client, then enable the matching Hunts ZIP. Journal is owner-confirmed. R2 awaits live testing.

Use RT/R2 or `/aether guild` for Hunts. In Journal, select an active step to mark complete or incomplete. This checklist is personal. Back from Atlas restores the previous page. The instructions below cover initial setup before R2.

**December 19** · In Aether’s **Add-on settings**, use **Atlas main map & theme** for marker sizes, theme, opacity and zoom speed. **Atlas minimap** controls size, position, zoom and information text. Atlas reads these preferences from `Ashita/config/addons/xi-atlas-visual.txt`. Keep your existing file. The Journal handoff and optional objective tracker remain available. [Update guide](../../DEC19-UPDATE.md)

Atlas 0.15 adds a map legend, a clearer focus border and updated controller hints. Press X to switch between the map and list. The D-pad pans or selects according to focus. Mounted access depends on the game state. The Journal objective handoff remains available.

Developmental public update. Independent Windows and in-game confirmation is pending. [December 21 update for December 20 installs](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Reimagined-Dec21-Update.zip) · [Update and rollback instructions](../../DEC19-UPDATE.md)

**December 18** · The map and minimap now show Vana’diel time using Ashita’s `addons/libs/ffxi/time.lua`. If the clock is missing, check your matching Ashita libraries. Rerun **INSTALL-ATLAS.cmd** to update both displays. Keep **minimap-edits.json** beside the installer. It backs up and patches the recognized Boussole 1.19 `src/minimap.lua`. If it reports an unknown file, save your edits and restore the matching upstream version before retrying. Journal-only installs leave the minimap alone. [Journal controls](JOURNAL.md)

## Atlas — maps and navigation

[![minimap](../../docs/screenshots/current/minimap.jpg)](../../docs/screenshots/current/minimap.jpg)

[![selbina minimap](../../docs/screenshots/current/selbina-minimap.jpg)](../../docs/screenshots/current/selbina-minimap.jpg)

[![upper jeuno map](../../docs/screenshots/current/upper-jeuno-map.jpg)](../../docs/screenshots/current/upper-jeuno-map.jpg)

[![world map zoom](../../docs/screenshots/current/world-map-zoom.jpg)](../../docs/screenshots/current/world-map-zoom.jpg)

[![selbina map objectives](../../docs/screenshots/current/selbina-map-objectives.jpg)](../../docs/screenshots/current/selbina-map-objectives.jpg)

[![nearby quest](../../docs/screenshots/current/nearby-quest.jpg)](../../docs/screenshots/current/nearby-quest.jpg)

## Journal 0.4.5 — adventure planning

[![quest details](../../docs/screenshots/current/quest-details.jpg)](../../docs/screenshots/current/quest-details.jpg)

[![journal utilities](../../docs/screenshots/current/journal-utilities.jpg)](../../docs/screenshots/current/journal-utilities.jpg)

[![item catalog](../../docs/screenshots/current/item-catalog.jpg)](../../docs/screenshots/current/item-catalog.jpg)

[![side quests](../../docs/screenshots/current/side-quests.jpg)](../../docs/screenshots/current/side-quests.jpg)

[![expedition planner](../../docs/screenshots/current/expedition-planner.jpg)](../../docs/screenshots/current/expedition-planner.jpg)

[Project home](../../README.md) · [Gameplay gallery](../../docs/screenshots/README.md)

## Exploration and objectives

Use the minimap for heading and party direction, then open the larger map for supported Journal objectives.


[Download XI-Atlas-0.15-Dec21.zip](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Atlas-0.15-Dec21.zip) · Development preview for Windows and Forever Offline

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

## Choose one download

- **Maps and Journal** — [Atlas 0.15](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Atlas-0.15-Dec21.zip) includes the Journal patch. Run **INSTALL-ATLAS.cmd** once. In the full collection look in `optional/Atlas`.
- **Journal alone** — [Journal 0.4.5 integration](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/Journal-0.4.5-Dec21.zip) uses **INSTALL-JOURNAL.cmd**. Leave the Python file beside it. You can add Atlas later. Map buttons and compact tracking need Atlas. The integration hides the old floating pin display but keeps pin data.

## New installation

1. Start with a working game, Ashita 4.30 and [Aether 0.7.46](../../AETHER-FOREVER-INSTALL.md). Install [Python 3.11 for Windows](https://www.python.org/downloads/release/python-3119/) with the Windows launcher. In a new Command Prompt type `py -3 --version` to check that Python starts.
2. Open [Kxteel’s Journal V0.4.5 release](https://github.com/Kxteel/ffxi-journal/releases/tag/V0.4.5). Under **Assets** select **Journal.0.4.6.zip**. Its journal.lua reports **0.4.5**. Skip GitHub’s source archives. Extract the contents into `Ashita/addons/journal`. Check that `journal.lua`, `ui.lua`, `logic.lua` and the data folder sit directly there.
3. For maps also install [looney’s Boussole 1.19](https://github.com/loonsies/boussole/tree/1.19) following the author’s instructions. Look for `Ashita/addons/boussole/boussole.lua` and its src folder. Avoid nested folders like journal/journal.
4. In game try `/addon load journal`, then `/journal`. For maps try `/addon load boussole` too. Fix any upstream errors first. Close the game and Ashita. Back up those folders and config outside Ashita.
5. Right-click the downloaded XI ZIP, choose **Extract All** outside Ashita and run the one launcher above. Enter your Ashita folder containing **addons**. Wait for **Completed** or **Already current**. Keep the printed backup location. If you see **STOPPED**, check the named file and version before trying again.
6. Start the game. Load Aether, then `/addon load journal`, then optionally `/addon load boussole`. **Keep Journal loaded** for data refresh. Type `/journal atlas-export` after login. For maps try `/atlas show` and close chat. Disable duplicate minimaps only once this works.

## Updating

**December 18** — Run the combined installer again even on Atlas 0.12. Journal hands launcher duties to Aether. The updated resolver uses named zones and grids through row 16, with approximate positions marked on the map. Previous public integrations are recognized. The standalone Journal installer updates only the Journal side.

- Back up first. Update Aether, then use the same launcher as a fresh install. It checks original and integrated files before writing. It recognizes the earlier public Boussole hook and modules. Upgrade from 0.12 or 0.13 to 0.15.
- **Already using Journal 0.4.7, Controller V2 or a modified Journal?** Keep that setup if you don’t want to switch. To switch, move the entire old Journal folder outside Ashita and install a clean copy from step 2. Keep separate backups of settings and progress. Compatibility across upstream versions is unverified. Never mix the two versions or run Controller V2 on 0.4.5.
- For unknown edits restore clean matching upstream folders first. Save local work separately. To preview without writing, open Command Prompt in the extracted folder and run `py -3 INSTALL-ATLAS.py --check` (add `--journal-only` for Journal alone).

## Try a quest

In Aether's main menu press **X/Square**. Choose Active objectives, a quest and a step. Use **Show this objective on Atlas**. In the original Journal open an objective sheet and press **Y/Triangle** for the map. Atlas can preview a destination zone if enough information is available. Treat grids and routes as hints. Unknown destinations may only show text.

Use **B/Circle** to back out one level at a time. Check that the main menu takes input again after Journal, Atlas, Echo’s Ledger and Chronicle’s Lore. A map opened from the field returns to the field. If input sticks, close chat and try `/atlas hide`. Check that the shared Aether files are current. These are gameplay checks to try, not confirmed Windows results.

Use `/atlas tracker on`, `/atlas tracker next` or `/atlas tracker off` for the compact display. Leave local xi-*.tsv files under config/addons private. They can contain character names, notes and progress.

## Controls

- Field X/Square opens the map with a single available XInput pad, triggers released and menus closed. X in Aether’s main menu still opens Journal. Try `/atlas field off` if the shortcut conflicts. On DirectInput bind `/atlas show`.
- D-pad pans. X switches focus to objectives. Up/down selects and left/right filters. A centers or cycles destination floors, LB/RB zoom, Y opens Journal and B backs out.
- `/atlas mini` toggles the minimap. Use `/atlas npc off` or `/atlas npc on` for NPCs. Try `/atlas refresh` and `/journal atlas-export` for stale data. Keep local progress snapshots private.
- `/atlas hide` closes the large map. `/atlas redirect off` leaves slash /map to the original handler. Native menu dispatch may differ. `/atlas off` disables Atlas and `/atlas on` restores it.

Use `/atlas status` to check readiness, input focus and field binding state. After `/atlas off`, type `/atlas on` to restore the minimap and slash redirect. Re-enable the X shortcut separately with `/atlas field on`.

## Rollback

Close the game. Run **RESTORE.cmd**. Enter the Ashita folder, then the full timestamp folder printed during installation under `xi-atlas-backups`. Undo multiple installs newest first. If a file changed afterward the tool stops. Use your manual backups for older installers or to return to another Journal version.

Journal © Kxteel and contributors. Boussole by looney. Keep their original credits and license notices. I couldn’t verify a Journal redistribution license. This download contains integration edits and helpers only. You provide the original add-ons.
