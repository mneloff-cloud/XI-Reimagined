# XI: Reimagined

*Preserve the world. Reimagine the experience.*

**A controller-first, single-player-inspired adventure through Vana’diel.** Built for FFXI Forever Offline and Ashita v4 on Windows.

[![Aether party interface — earlier development build](docs/screenshots/current/adventure-journal.jpg)](docs/screenshots/README.md)

> All screenshots and gameplay videos currently shown are from earlier development builds. They illustrate the experience, not the exact current interface. Anatomy and the latest Guild & Journal changes may not appear in these captures.

[Gameplay gallery](docs/screenshots/README.md) · [Video showcase](https://youtu.be/0RyMWM3Vqwc) · [Player walkthrough](docs/screenshots/TOUR.md) · [Changelog](CHANGELOG.md)

## New here? Start with installation

**[START HERE — step-by-step setup for new players](START-HERE.md)** · [Aether compatibility and troubleshooting](AETHER-FOREVER-INSTALL.md)

- **Only want the modern controller menus?** Start with the matching XIRML plugin and Aether. Gameplay mods and voice tools are optional.
- **Forever 0.5.7** is the current progression target. **0.5.0** is preserved as Legacy. **0.5.10 and other versions are not officially validated.** Aether's compatibility check is not a guarantee of full-stack support.
- **Already passed the Aether check?** [Apply the installer next](AETHER-FOREVER-INSTALL.md#apply-aether-after-a-successful-check), not the optional DAT diagnostic.

## Forever 0.5.7 · Progression

**[Complete 0.5.7 collection](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Reimagined-Progression-0.5.7.zip) · [Client drop-in](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Progression-Client-0.5.7.zip) · [Three progression mods](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Progression-Mods-0.5.7.zip)**

[Install or update](PROGRESSION.md) · [Reward catalog](REWARDS.md) · [Fresh Windows installer (beta)](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Setup-Progression-0.5.7.zip) · [Checksums](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/SHA256SUMS.txt)

In Adventure Journal, check your story rewards and bind favorite equipment at the Forge. Open the Guild with RT/R2 for camps, hunts, Abyssea and the Coliseum. Some original missions remain unfinished. [Story coverage](PROGRESSION.md#story-coverage-and-limits)

| Individual download | What you get |
|---|---|
| [Expanded Vana’diel 0.2.8](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Expanded-0.2.8-Forever-0.5.7.zip) | [Adventure Rewards, Forge and regional encounters](mods/expanded/README.md) |
| [Coliseum 0.3.2](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Coliseum-0.3.2-Forever-0.5.7.zip) | [Tournament brackets, rivals and Victor Marks](mods/coliseum/README.md) |
| [Hunts, Camps and Legends 0.5.7.5](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Hunts-0.5.7.5-Forever-0.5.7.zip) | [22 camps, training and exchange rewards](mods/hunts/README.md) |
| [Aether progression](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Aether-0.7.49-Progression.zip) · [Chronicle](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Chronicle-0.7.15-Progression.zip) · [Coliseum overlay](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Coliseum-Client-0.3.2.zip) | Controller menus, dialogue and TV presentation |
| [Gear Shift 0.2.3](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Gear-Shift-0.2.3.zip) · [Echo 0.3.70](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Echo-0.3.70.zip) · [Engage 0.2.16](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Engage-0.2.16.zip) | Action equipment, Coliseum notices and field controls |

**Upgrading?** Restore Anatomy, Expanded, Coliseum and Hunts first. Copy the client files, then deploy the mods in reverse order. The client includes [Gear Shift 0.2.3](addons/gearshift/README.md). Screenshots and videos are historical demonstrations.

**Compatibility audit:** The December 27 compatibility audit reports all 36 regional tables passing simulated deployment, including nine previously conflicting Hunts tables, with conflict protection retained. Simulated rollback covered 408 file paths including Anatomy. Live gameplay and Native Display DAT validation remain pending.

## What the 0.5.7 progression overhaul adds

### Expanded Vana’diel — a level-75 adventure across expansions

- **World access and balance:** enables expansion flags, removes content restrictions and retains the level-75 cap. Supported field tables scale levels above 75; all 36 regional tables now pass simulated deployment, including nine previously conflicting Hunts tables.
- **Original story restoration:** ports Shantotto missions 6–14 and two battlefields, repairs selected Seekers and Wings progression checks and waiting periods, and adapts Balamor’s Ruse and Maiden of the Dusk into offline field encounters. Uses installed native events rather than replacing the original narrative.
- **Adventure Rewards:** missions, quests, unique hunts, Coliseum wins, camps, regional marks and story milestones earn accomplishment seals. Review and claim rewards through Journal.
- **Forge & Ascension:** bind favorite equipped weapons or armor, earn up to nine ranks and specialize as Striker, Guardian, Arcanist, Healer or Minstrel. Up to four active bindings contribute bonuses; unequipping removes their effects.
- **Legendary equipment:** 36 job-filtered level-75 legendary offers and 16 regular equipment offers, with story or accomplishment requirements. No automatic equipment grants.
- **Regional camps and marks:** establish camps at field tiers 25, 50 or 75, recover HP/MP, reveal marks and earn seals for discoveries and first clears.
- **Abyssea:** 16 guided optional encounters using native quests, Maw registration, Traverser Stones and Visitant status.

**Story coverage is partial:** late Rhapsodies, Resurgence, Crystalline Prophecy and some Wings/Seekers battles remain unfinished. [Detailed mechanics and mission audit](mods/expanded/README.md).

### Coliseum — The Crown of Vana’diel

Enter tournaments at levels 10–75 with one, two, three or six fighters per side and brackets of eight, sixteen or thirty-two companies. Fight rivals, review rematches, travel directly with your summoned squad, and earn Victor Marks. Seventeen reward offers require currency, wins, level and sometimes a championship. Chronicle presents tagged rival introductions; the overlay provides match notices and an original victory cue. [Coliseum guide](mods/coliseum/README.md).

### Hunts, Camps & Legends — the Adventurers’ Guild

Track Field Marks, claim hunt milestones, exchange Scylds, complete Fields/Grounds training pages and discover 22 leveling camps. Active nearby combat sustains camp bonuses; 60 active minutes earns mastery. Forty exchange offers provide additional goals. Field retirement can affect other characters and quests. [Guild guide](mods/hunts/README.md) · [Current reward tables](REWARDS.md).

### Gear Shift and integrated controls

Configure action-specific equipment swaps for weapon skills, spells and job abilities, with combat equipment restoration. Aether exposes the action-equipment menu, Journal hosts Adventure Rewards and Forge, and RT/R2 opens the Guild. Chronicle handles Coliseum introductions while Echo handles reward notices. [Gear Shift guide](addons/gearshift/README.md) · [Player instructions](PROGRESSION.md).

## Earlier editions · Guided Installer (Beta)

[![Download guided installer](https://img.shields.io/badge/Download-Installer%20ZIP%20(Beta)-2867B2?style=for-the-badge)](https://github.com/mneloff-cloud/XI-Reimagined/archive/refs/heads/windows-setup.zip)

**Earlier releases only. For progression use the setup above.** The download has been confirmed; complete Windows installation testing is pending. This beta is for fresh installations only.

**Three steps:** Download and extract the ZIP → double-click the installer → import your chosen gameplay mods in Forever.

 Download the ZIP, extract it, review the included script, then double-click **Install XI Reimagined.cmd**. Select your Forever edition and Ashita folder. If Windows blocks PowerShell scripts, follow the manual setup guide rather than bypassing policy. The script checks release checksums, runs Aether's compatibility check, backs up Ashita and copies the bundled add-ons plus Guild R2. It prepares individual gameplay ZIPs in a desktop folder for import through Forever Mods.

Requires compatible XIRML and Python 3.9+ already installed. Back up your world and stop the game/server first. Optional tools, Voices companion, portraits and in-game loading still need their normal setup. Existing modded installations should follow the manual update guide instead. No execution-policy bypass or automatic server edits.

[Manual setup and mod order](FOREVER.md) · [XIRML prerequisites](AETHER-FOREVER-INSTALL.md)

## Earlier collections and downloads

**[Forever 0.5.0 — Legacy](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/dual-1/XI-Reimagined-Forever-0.5.0-Legacy.zip)** · **[Forever 0.5.7 — Previous Dual 1](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/dual-1/XI-Reimagined-Forever-0.5.7-Current.zip)**

[Guild & Journal R2](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/GUILD.md) · [Drop-in client](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Guild-Journal-R2.zip) · [Legacy Hunts 0.5.6.1](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Hunts-0.5.6.1-Forever-0.5.0-Guild-R2.zip) · [Current Hunts 0.5.7.1](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Hunts-0.5.7.1-Forever-0.5.7-Guild-R2.zip)

Restore previous Hunts before copying the drop-in client, then enable the matching Hunts ZIP. Journal is owner-confirmed. R2 awaits live testing.

[Installation, compatibility and individual downloads](FOREVER.md) · [Anatomy guide](mods/anatomy/README.md) · [Checksums](releases/dual-1/SHA256SUMS.txt)

With Engage 0.2.15 and optional Anatomy, hold R1/RB to target a limb, weaken a weapon arm or set up a cinematic Total Break. Both editions include the same controller features. Choose the one matching your launcher.


## Make Vana’diel your own

| Tactical combat | Adventure and exploration |
|---|---|
| **Anatomy:** target individual body parts, weaken arms, immobilize ordinary enemies, coordinate squad attacks and trigger cinematic Total Break. | **Adventurers' Guild:** regional hunts, Field Marks, bonus EXP, Scylds and extra loot; track marks on Atlas. |
| **Aether:** party portraits, readable menus, squad roles, camp management, pullers, equipment and Gambits. | **Journal & Atlas:** objective checklists, map pins, minimap, quest navigation and return to the originating page. |
| **Impact & Engage:** animated combat feedback, quick attacks and precision targeting. | **Chronicle, Voices & Echo:** readable dialogue, local NPC speech, lore, loot and XP notifications. |

[Anatomy combat guide](mods/anatomy/README.md) · [Guild & Journal guide](GUILD.md) · [Full gameplay changes](GAMEPLAY_CHANGES.md)

## Add-ons

**Current progression additions:** [Gear Shift](addons/gearshift/README.md), [Coliseum overlay](mods/coliseum/README.md), [Aether, Chronicle, Echo and Engage updates](PROGRESSION.md). The earlier individual downloads below are retained for compatibility and history.

For the progression edition use the new links above. The previous downloads remain available below. Client-side features are modular; choose the ones you want. Install through Ashita, not the Forever Mods manager.

| Download ZIP | Version | What it does | Instructions |
|---|---|---|---|
| [Gambit Library](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Gambit-Library-1.1.1.zip) | 1.1.1 | Controller build browser for Forever Squads. Use Aether 0.7.46 for the menu entry | [Guide](DEC20-UPDATE.md) |
| [Aether R2 drop-in](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Aether-0.7.46-Guild-R2.zip) · [Base](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/dual-1/XI-Aether-0.7.46-Dual-1.zip) | 0.7.46 | Tactical commands, squads, Camp, roles and Gambits. Requires compatible XIRML | [Guide](addons/aether/README.md) |
| [Echo](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Echo-0.3.69.zip) | 0.3.69 | XP Impact, chains, Adventure Ledger and notices | [Guide](addons/echo/README.md) |
| [Chronicle](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Chronicle-0.7.15-Dec19.zip) | 0.7.15 | Large dialogue, Lore Compendium and narration | [Guide](addons/chronicle/README.md) |
| [Impact](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Impact-0.4.33.zip) | 0.4.33 | Animated damage, healing and defensive feedback | [Guide](addons/impact/README.md) |
| [Engage](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/dual-1/XI-Engage-0.2.15.zip) | 0.2.15 | A/Cross field attack and targeting | [Guide](addons/engage/README.md) |
| [Trace](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Trace-0.1.3.zip) | 0.1.3 | Optional troubleshooting log | [Guide](addons/xitrace/README.md) |
| [Voices](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Voices-0.5.4-Dec19.zip) | Lua 0.5.4 / Q4 0.6.2 / Precache 0.1.0 | Local NPC speech with a separate Windows companion | [Guide](addons/xivoices/README.md) |
| [Atlas R2 drop-in](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Atlas-0.15-Guild-R2.zip) · [Base](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Atlas-0.15-Dec21.zip) | 0.15 | Map and minimap through Boussole and Journal | [Guide](optional/Atlas/README.md) |
| [Jump](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Jump-0.1.3-Experimental.zip) | 0.1.3 | Experimental, local Forever Offline only. Native code can crash the game | [Guide](optional/Jump/README.md) |

## Optional integrations and tools

| Download ZIP | Version | Use | Instructions |
|---|---|---|---|
| [Streamlined Progression](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Progression-XIFEdit-2.0.10-Compatibility.zip) | XIFEdit 2.0.10 | Optional local Forever editor controls, matching server required | [Guide](optional/Progression/README.md) |
| [Ashita Lua libraries](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/Ashita-Shared-Lua-Compatibility.zip) | v4 | Only for missing dependencies on a matching setup | [Guide](optional/Ashita-Libraries/README.md) |
| [Native menu enlargement](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Native-Menu-TV-20261218.zip) | TV | Already included in current Aether | [Guide](optional/Native-Menu-TV/README.md) |
| [Navigation Probe](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Native-Navigation-Probe-0.1.0-20261218.zip) | 0.1.0 | Diagnostic logging only | [Guide](addons/xinav/README.md) |
| [Voices Q4 Latency](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Voices-Q4-0.6.2-Compatibility.zip) | 0.6.2 | Existing voice setup | [Guide](tools/q4/README.md) |
| [Voices Precache](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Voices-Precache-0.1.0.zip) | 0.1.0 | Experimental local audio library | [Guide](tools/pre/README.md) |
| [NPC casting helper](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Voices-NPC-Casting.zip) | Optional | Correct a voice assignment | [Guide](tools/cast/README.md) |
| [Journal integration R2 drop-in](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Journal-0.4.5-Bridge-R2.zip) · [Base](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/Journal-0.4.5-Dec21.zip) | 0.4.5 | Adventure Journal data and controller navigation. Also included in Atlas | [Guide](optional/Atlas/README.md) |
| [tCrossBar TV](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/tCrossBar-2.21-TV-V2-Compatibility.zip) | V2 for 2.21 | Optional larger binding editor | [Guide](optional/tCrossBar-TV/README.md) |

**Aether and Echo install separately.** For Aether use the [Forever guide](AETHER-FOREVER-INSTALL.md). For Voices, [start the Windows companion](addons/xivoices/README.md#start-here-on-windows) before loading the add-on. Both optional XIRML experiments are in the Aether ZIP and off by default. [Trade counts](AETHER-FOREVER-INSTALL.md#experimental-trade-counts) and the [alternate DAT test](ALTERNATE-DAT-TEST.txt) are separate and cannot be combined.

[Alternate DAT companion only](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Aether-0.7.41-Alternate-DAT-Experimental-Compatibility.zip) · [All releases](https://github.com/mneloff-cloud/XI-Reimagined/releases)


## Gameplay Mods

Optional gameplay overhauls for Forever Offline. Install the matching edition through Forever's Mods manager, separately from Ashita add-ons.

| Mod | What it changes | Guide |
|---|---|---|
| **Anatomy** | Tactical limb targeting, injuries, weakened arms, rooted legs and cinematic Total Break | [Combat guide](mods/anatomy/README.md) |
| [Expanded Vana’diel](mods/expanded/README.md) | Expansion access, canonical mission repairs, Forge, accomplishment rewards and Abyssea | [Guide](mods/expanded/README.md) |
| [Coliseum](mods/coliseum/README.md) | Rival tournaments, brackets, championship rewards and direct travel | [Guide](mods/coliseum/README.md) |
| Arsenal | Weapon progression | [Guide](mods/arsenal/README.md) |
| Recast | Special ability recasts | [Guide](mods/recast/README.md) |
| Evolution | Job progression and buffs | [Guide](mods/evolution/README.md) |
| Reforged | Equipment stats and requirements | [Guide](mods/reforged/README.md) |
| Native Display | Local equipment text matching Reforged; experimental | [Guide](mods/native-display/README.md) |
| [Hunts 0.5.7.5](mods/hunts/README.md) · [Previous R2](GUILD.md) | Contracts, rewards and Field Marks | [Guide](mods/hunts/README.md) |
| Gambit Ability Level Sync | Optional squad ability alignment with Evolution | [Guide](mods/gambit-sync/README.md) |

[**Choose your version and download mods**](FOREVER.md) · [Gameplay comparison tables](GAMEPLAY_CHANGES.md) · [Mod installation and compatibility](mods/README.md)


## Installation

1. Start with a working Forever installation and back up your world and Ashita.
2. [Choose the matching edition](FOREVER.md), extract the collection outside the game and follow the client setup instructions.
3. Install [Aether and XIRML](AETHER-FOREVER-INSTALL.md), then the desired add-ons. [Full client installation and load commands](PROJECT-REFERENCE.md#installation).
4. For progression use the [0.5.7 client and matching Hunts](PROGRESSION.md). Do not layer the older R2 drop-in over this release.
5. Import optional gameplay mod ZIPs individually through Forever Mods. Follow the [progression deployment order](PROGRESSION.md#deploy-the-server-mods) or the [earlier edition guide](FOREVER.md).

## Controller quick reference

| Context | Xbox / PlayStation | Action |
|---|---|---|
| Aether main menu | X / Square | Journal |
| Aether main menu | Y / Triangle | Squads and Gambits |
| Aether main menu | LB / L1 | Adventure Ledger |
| Aether main menu | RB / R1 | Lore Compendium |
| Aether main menu | LT / L2 | System settings |
| Guild shortcut (field, documented R2 build) | RT / R2 | Adventurers' Guild; live confirmation pending, fallback `/aether guild` |
| Field | LB / L1 | Tactical commands |
| Field | A / Cross | Engage attack or native interaction |
| Field | X / Square | Atlas |
| Anatomy combat | Hold RB / R1 + right stick or D-pad | Aim at a body part |
| Anatomy combat | D-pad Left / Right | Cycle parts / enemies |

## Downloads

[Current 0.5.7 progression](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Reimagined-Progression-0.5.7.zip) · [Setup and upgrade](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/PROGRESSION.md) · [Reward catalog](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/REWARDS.md)

[Both editions and individual mod downloads](FOREVER.md) · [Previous Guild & Journal drop-ins](GUILD.md) · [All releases](https://github.com/mneloff-cloud/XI-Reimagined/releases) · [Historical downloads and extended reference](PROJECT-REFERENCE.md#downloads)

## Update an existing installation

For the current edition use the [progression upgrade order](PROGRESSION.md#existing-players). The earlier instructions below predate this update.

[Edition upgrade and rollback](FOREVER.md#update-or-restore) · [Guild update](GUILD.md) · [Detailed client update table](PROJECT-REFERENCE.md#update-an-existing-installation)

## Guides and walkthroughs

| I want to… | Start here |
|---|---|
| Build a party, set a camp, assign pullers and configure Gambits | [Aether guide](addons/aether/README.md) · [Gambit Library](DEC20-UPDATE.md) |
| Fight with limb targeting and squad tactics | [Anatomy guide](mods/anatomy/README.md) · [Engage guide](addons/engage/README.md) |
| Hunt NMs and claim rewards | [Hunts guide](mods/hunts/README.md) · [Guild guide](GUILD.md) |
| Track quests and explore | [Atlas and Journal](optional/Atlas/README.md) |
| Hear NPC dialogue and revisit lore | [Voices](addons/xivoices/README.md) · [Chronicle](addons/chronicle/README.md) |
| Customize combat feedback and notifications | [Impact](addons/impact/README.md) · [Echo](addons/echo/README.md) |
| Compare every gameplay change | [Detailed balance tables](GAMEPLAY_CHANGES.md) |
| Troubleshoot or restore | [Start here / installation FAQ](START-HERE.md) · [Aether troubleshooting](AETHER-FOREVER-INSTALL.md#first-checks-and-common-problems) · [Extended reference](PROJECT-REFERENCE.md#rollback) · [Trace](addons/xitrace/README.md) |

## Gameplay showcase — earlier build

[![Watch XI: Reimagined gameplay on YouTube](https://i.ytimg.com/vi/0RyMWM3Vqwc/hqdefault.jpg)](https://youtu.be/0RyMWM3Vqwc)

[Watch the gameplay showcase on YouTube](https://youtu.be/0RyMWM3Vqwc) — see the controller-first interface and tactical party commands in action.


## Development status

[Current collection and individual downloads](FOREVER.md) · [SHA-256 checksums](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/SHA256SUMS-Gameplay.txt)

Current development snapshots, not a stable release or a guarantee of compatibility. Some recent revisions were tested against simulated messages or renderers rather than the actual game. Public Voices path and fresh-install changes are not yet Windows-tested. Read the individual notes.

See [the release checks](CHANGELOG.md) for what was tested. The trade correction is experimental.

## Reporting issues

If something is broken, include the add-on version, client setup, what happened and the actual error if available. Trace can help; review logs for names and other private text before sharing. No support schedule or promised fixes.

## Credits and licenses

Minzara — concept, design direction and in-game testing. Asher (ChatGPT) — implementation assistance. Independent fan project; not affiliated with Square Enix, Ashita or FFXI Forever. No game client, DAT files, third-party binaries, voice models, recorded audio or personal caches are distributed. Third-party sources and assets keep their own licenses. The Voices GPL notice is included; reference attribution is in `references.json` and the Voices guide. See [XIRML credits and GPL terms](compatibility/xirml/CREDITS.md) for the menu adaptations. No blanket repository license is selected.

Atlas integrates [looney’s Boussole](https://github.com/loonsies/boussole) and [Kxteel’s Journal](https://github.com/Kxteel/ffxi-journal). The [Journal patch](optional/Atlas/README.md) credits the original contributors. Experimental [Jump](optional/Jump/README.md) uses the pinned [NaturalGhast XI:HQ](https://github.com/NaturalGhast/xihq) engine.

The optional [tCrossBar TV patch](optional/tCrossBar-TV/README.md) credits ThornyFFXI and includes the upstream license and Ashita GPL notices.

---

## Beyond Vana'diel

If you've enjoyed my work on XI: Reimagined, I also write an original fantasy saga called **ASHIRA**. It's another world I've been building out of my love for RPGs, storytelling, and adventure.

[Explore ASHIRA on Amazon](https://a.co/d/0cerRnSI)

Thanks for playing and supporting my creative projects!
