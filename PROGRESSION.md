# Progression · Forever Offline 0.5.7

[Complete 0.5.7 collection](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Reimagined-Progression-0.5.7.zip) · [Client drop-in](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Progression-Client-0.5.7.zip) · [Three progression mods](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Progression-Mods-0.5.7.zip)

[Equipment, camp and reward tables](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/REWARDS.md) · [Checksums](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/SHA256SUMS.txt) · [Fresh Windows setup beta](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Setup-Progression-0.5.7.zip)

This release targets **Forever Offline 0.5.7 only**. Check the launcher before copying anything. It combines Guild R2, the Journey panels and three matching server mods. No intermediate patches are needed. Gameplay saves, client settings and the game itself are separate.

> First-time player? Use [Start Here](START-HERE.md) for Python, XIRML, folder examples and the exact Aether check/apply sequence. If you only want the interface, test Aether before importing gameplay mods. The 0.5.7 setup beta does not automatically install third-party prerequisites, and 0.5.10 has not been validated.

## Compatibility audit

The December 27 compatibility audit reports all 36 regional tables passing simulated deployment, including nine previously conflicting Hunts tables, with conflict protection retained. Simulated rollback covered 408 file paths including Anatomy. Live gameplay and Native Display DAT validation remain pending.

## Existing players

1. Exit the game and stop the server. Back up the world, launcher mod backups and Ashita, including config, portraits, macros and Coliseum career files. Keep a separate copy outside the game.
2. Through Forever Mods, disable and restore **Anatomy → Expanded → Coliseum → Hunts**, skipping anything absent. Restore any older Seventh Bell or Ballista modifications too. Stop at any conflict. Keep other working mods in place.
3. Extract the **client drop-in** to a temporary folder. Merge its **addons** folder into the Ashita folder your launcher uses. Confirm `Ashita/addons/aether/xij_journey.lua` exists and there is only one addons folder. Keep your existing XIRML and Journal setup.
4. Extract the **three progression mods** download once. Import the three inner ZIPs intact in Forever Mods, in the order below. Do not import the outer collection. Deploy Anatomy last if used. Never overwrite launcher-managed files afterward.

## Fresh installation

Start unmodified Forever once, then exit. The complete download contains **Client** and **Mods**. Extract to an empty staging folder. Use the [Aether and XIRML guide](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/AETHER-FOREVER-INSTALL.md) with Client as your source. Install XIRML’s matching DLL in `Ashita/plugins`, keeping the upstream config and UI resources together. Run the guarded Aether check before applying. Install [Boussole 1.19 and Journal 0.4.5](https://github.com/mneloff-cloud/XI-Reimagined/tree/main/optional/Atlas) using the base integration first. Copy the supplied updated add-on folders last, before enabling mods. Keep the upstream Journal entry point. The Current setup beta automates the base client copy only. It assumes Python, XIRML and the upstream map and Journal integrations are ready.

Other optional pairs use Evolution before Gambit Sync and Reforged before Native Display. The unchanged local Native Display 0.4.1 still needs live equipment file validation. It can be left off. Keep Anatomy until the end.

## Deploy the server mods

1. [Hunts, Camps and Legends 0.5.7.5](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Hunts-0.5.7.5-Forever-0.5.7.zip) provides the Guild ledger, field marks and training.
2. [Coliseum 0.3.2](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Coliseum-0.3.2-Forever-0.5.7.zip) provides tournaments and rivals. Requires the stock Forever crowds data.
3. [Expanded Vana’diel 0.2.8](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Expanded-0.2.8-Forever-0.5.7.zip) provides Journey, Forge and story changes. Select the **Expanded Vanadiel** preset and confirm the level cap is **75**. This enables expansion flags and disables the content restriction. Keep the stock custom/late module active. Avoid Altonis and other mission replacements.
4. Restart the server and Ashita. Load Aether, Journal and Boussole, then use `/addon load chronicle` and `/addon load echo`. Aether 0.7.49 requests the Coliseum overlay automatically. If it is absent use `/addon load xicoliseum`. The Journey and Coliseum panel files inside Aether load through its menus. Use the individual ZIPs only with matching dependencies.

## Where to play

### Adventure Rewards and Forge

Press X/Square in Aether’s main menu or use `/aether journal`. **Adventure Rewards** reviews completed deeds outside combat. Left/right changes tabs, up/down selects a row, confirm acts and Back cancels a prompt or returns. Select equipment to claim it. No automatic equipment grants. Check free inventory and avoid duplicate base items.

Seals come from counted missions (2 each, first 60), quests (1 each, first 60), unique marks (first 30), Coliseum wins (first 10), camps (1), regional marks (2), mission logs represented (2) and up to eight story milestones (8 each). Spending reduces available seals but keeps earned Forge rank.

**Forge & Ascension** lets you bind an equipped main, ranged, head, body, hands, legs or feet item by ID. A matching equipped item must meet the current level requirement. Every 16 earned points adds a rank up to 9. Effective rank is capped at one per ten levels, with two additional ranks at 75. Up to four active bindings count. With R effective ranks and B counted bindings, HP rises by 3×R×B and accuracy and magic accuracy by R×B. Striker favors attack and STR, Guardian defense and VIT, Arcanist magic attack and INT, Healer cure potency and MND, Minstrel CHR and MP. Unequipping removes the associated bonus. Release bindings to clear them without losing the equipment.

**Legends** has 36 free level-75 offers filtered by job. Meet the ToAU finale or 45-mission route, or the Adoulin finale or 90-mission plus 25-quest route, depending on the item. The 16 regular offers use seals. See the catalog for job masks decoded into job names.

**Gearshift / Action equipment** in Aether’s command hub sends `/gearshift frommenu` to a separately installed Gearshift add-on. It is intended for action-specific swaps and restoring combat equipment. The client includes Gear Shift 0.2.3. Load it with `/addon load gearshift`. Type `/gearshift` to configure weapon skills, spells or job abilities. Swaps start disabled. Assign a slot, then use `/gearshift on`. Check `/gearshift status` and use `/gearshift off` to stop automatic swaps. Forge works independently. Keep your own profiles.

### Adventurers’ Guild

Tap RT/R2 with the other trigger released on a single XInput controller or use `/aether guild`. The Guild is also in the Journal. **Hunts & Camps** includes Field Marks, training pages, the Scyld exchange and 22 camp locations. Field retirement persists across characters and can affect quests. Select a nearby camp in your level range. Stay within 100 yalms horizontally and 12 vertically. Combat by you or nearby party members keeps activity ticking for up to two minutes. Mastery requires 60 active minutes in a session. Zoning ends the session. Claim Guild milestones manually. Check the catalog before spending Scylds.

**Regional camps & hunts** uses a separate Journey system. At the required field tier (25, 50 or 75), establish a camp to recover HP/MP, earn a seal and reveal a mark. First clear awards two seals. **Abyssea** lists guided encounters. Register the corresponding quest at its Maw, bring a Traverser Stone and obtain Visitant status. The 16 optional encounters do not recreate every native battlefield or reward.

### Coliseum

Choose **Guild → Coliseum → Play** at levels 10–75. Select 1, 2, 3 or 6 fighters per side and 8, 16 or 32 companies. Bring the selected number of living nearby members including yourself. For direct travel use yourself and your summoned squad only. Choose Fight Now or use `!coliseum queue`. The queue expires after 180 seconds. Use `!coliseum return` after fighting. Review Rivals for rematches and Rewards for 17 offers gated by Victor Marks, wins, level and sometimes a crown. Owning the base item blocks purchase. Do not retry an unresolved transaction blindly.

Chronicle displays tagged introductions as dialogue. The overlay adds TV-sized match notices and tracking. Use `/coliseum test` to preview presentation. The original six-second victory cue is included. Toggle it with `/coliseum sound`. Echo 0.3.70 separates Coliseum rewards and quest notices. Keep Hunts’ separate original fanfare.

## Story coverage and limits

Journal remains the story tracker. Its manual checklist does not grant mission credit. Expansion flags and alternate rewards do not complete unfinished canonical content. The supplied audit identifies missing Rhapsodies scripts from **Where Divinities Collide** onward, 47 Resurgence placeholders including the epilogue, 11 Crystalline Prophecy placeholders and gaps in Wings and Seekers battlefields. Shantotto restoration and targeted mission repairs are partial. [Mission audit](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/mods/expanded/STORY_CHECK.csv) records the earlier source review. “Inspect in game” is not a pass.

## Troubleshooting and rollback

If the menu is missing, check the folder nesting and loaded add-ons. For a stalled response, leave combat and events, reopen the panel and check that the server can write Ashita/config/addons/xijourney. Keep server and client on the same installation. If you see a hash conflict, restore the original file via Mods. Never force a different build. Keep a save backup before testing rewards. If a claim is uncertain, check inventory and use the review action before retrying.

To revert, release Forge bindings, stop both programs, restore mods in reverse order and restore the matching client and world backups. Removing scripts alone cannot undo purchases, career progress or Field Mark retirement. Windows setup and live gameplay remain unverified.
