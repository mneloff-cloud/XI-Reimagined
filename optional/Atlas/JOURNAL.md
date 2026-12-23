# Adventure Journal • Journal 0.4.5

[Guild & Journal R2](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/GUILD.md) · [Drop-in client](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Guild-Journal-R2.zip) · [Legacy Hunts 0.5.6.1](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Hunts-0.5.6.1-Forever-0.5.0-Guild-R2.zip) · [Current Hunts 0.5.7.1](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Hunts-0.5.7.1-Forever-0.5.7-Guild-R2.zip)

Restore previous Hunts before copying the drop-in client, then enable the matching Hunts ZIP. Journal is owner-confirmed. R2 awaits live testing.

Use RT/R2 or `/aether guild` for Hunts. In Journal, select an active step to mark complete or incomplete. This checklist is personal. Back from Atlas restores the previous page. The instructions below cover initial setup before R2.

[Install or update](README.md#choose-one-download) · [Controller help](README.md#controls) · [Restore a backup](README.md#rollback) · [Gallery](../../docs/screenshots/TOUR.md#journal)

I use the main menu to answer two questions. What was I doing last time, and what can I pick up in this area? Aether displays the list. Kxteel’s Journal supplies the records and Atlas adds maps.

## Set up once

1. Start with [Aether 0.7.46](../../AETHER-FOREVER-INSTALL.md). Install the **Journal.0.4.6.zip** asset from [V0.4.5](https://github.com/Kxteel/ffxi-journal/releases/tag/V0.4.5). Check that `Ashita/addons/journal/journal.lua` reports **0.4.5**. The source archive and legacy Controller V2 are different builds.
2. Exit the game and back up Journal and config. Use **INSTALL-ATLAS.cmd** with Boussole 1.19 for maps, or **INSTALL-JOURNAL.cmd** for Journal alone. Run only one. For an upgrade, follow the [version checks](README.md#updating). Keep your current data separate if switching upstream builds.
3. After login load Aether and use `/addon load journal`. Keep it loaded. For maps also run `/addon load boussole`. Atlas has no separate add-on to load.

## Find the next step

At the main menu press **X/Square** or type `/aether journal`. Move with the D-pad, select with A/Cross and go back with B/Circle.

[![Adventure Journal home with Active objectives selected](../../docs/screenshots/current/journal-utilities.jpg)](../../docs/screenshots/current/journal-utilities.jpg)

[![Active adventures with Chocobo on the Loose selected](../../docs/screenshots/current/upper-jeuno-map.jpg)](../../docs/screenshots/current/upper-jeuno-map.jpg)

Select a quest and choose **Track this objective** for the minimap. Open a step and choose **Show this objective on Atlas** for a destination. Some steps only have a zone or an approximate grid. You can cycle the tracker with `/atlas tracker next` or hide it with `/atlas tracker off`.

[![Selbina map with the objective list and current quest step](../../docs/screenshots/current/selbina-map-objectives.jpg)](../../docs/screenshots/current/selbina-map-objectives.jpg)

## Browse side quests

[![Side quests selected in Adventure Journal](../../docs/screenshots/current/side-quests.jpg)](../../docs/screenshots/current/side-quests.jpg)

[![Side quest list showing active and possible quest starts](../../docs/screenshots/current/quest-details.jpg)](../../docs/screenshots/current/quest-details.jpg)

A possible quest start is a lead. Talk to the NPC to check requirements. A nearby alert is a feature of the original Journal. The small sound filename in this capture is incidental.

[![Journal’s nearby quest alert for Test My Mettle](../../docs/screenshots/current/nearby-quest.jpg)](../../docs/screenshots/current/nearby-quest.jpg)

## Search the original Journal

Use **Quest archive / search** or `/journal` for the upstream interface. The item catalog shown here is a beta Journal tool.

[![Quest archive and search shortcut to the original Journal](../../docs/screenshots/current/expedition-planner.jpg)](../../docs/screenshots/current/expedition-planner.jpg)

[![Original Journal item catalog beta over the party menu](../../docs/screenshots/current/item-catalog.jpg)](../../docs/screenshots/current/item-catalog.jpg)

**Empty list?** Close chat after entering `/journal atlas-export`. Wait for a refresh, then reopen the list. If the original Journal cannot open, check the folder depth and version before attempting a reinstall. For a stuck map try `/atlas hide`. Keep notes and progress exports private.
