# Gameplay changes · Forever Offline 0.5.0 and 0.5.7

## December 27 · Forever 0.5.7 progression

[Current 0.5.7 progression](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Reimagined-Progression-0.5.7.zip) · [Setup and upgrade](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/PROGRESSION.md) · [Reward catalog](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/REWARDS.md)

### Adventure Rewards and Forge

Press X/Square in Aether’s main menu or use `/aether journal`. **Adventure Rewards** reviews completed deeds outside combat. Left/right changes tabs, up/down selects a row, confirm acts and Back cancels a prompt or returns. Select equipment to claim it. No automatic equipment grants. Check free inventory and avoid duplicate base items.

Seals come from counted missions (2 each, first 60), quests (1 each, first 60), unique marks (first 30), Coliseum wins (first 10), camps (1), regional marks (2), mission logs represented (2) and up to eight story milestones (8 each). Spending reduces available seals but keeps earned Forge rank.

**Forge & Ascension** lets you bind an equipped main, ranged, head, body, hands, legs or feet item by ID. A matching equipped item must meet the current level requirement. Every 16 earned points adds a rank up to 9. Effective rank is capped at one per ten levels, with two additional ranks at 75. Up to four active bindings count. With R effective ranks and B counted bindings, HP rises by 3×R×B and accuracy and magic accuracy by R×B. Striker favors attack and STR, Guardian defense and VIT, Arcanist magic attack and INT, Healer cure potency and MND, Minstrel CHR and MP. Unequipping removes the associated bonus. Release bindings to clear them without losing the equipment.

**Legends** has 36 free level-75 offers filtered by job. Meet the ToAU finale or 45-mission route, or the Adoulin finale or 90-mission plus 25-quest route, depending on the item. The 16 regular offers use seals. See the catalog for job masks decoded into job names.

**Gearshift / Action equipment** in Aether’s command hub sends `/gearshift frommenu` to a separately installed Gearshift add-on. It is intended for action-specific swaps and restoring combat equipment. The client includes Gear Shift 0.2.3. Load it with `/addon load gearshift`. Type `/gearshift` to configure weapon skills, spells or job abilities. Swaps start disabled. Assign a slot, then use `/gearshift on`. Check `/gearshift status` and use `/gearshift off` to stop automatic swaps. Forge works independently. Keep your own profiles.

## Story coverage and limits

Journal remains the story tracker. Its manual checklist does not grant mission credit. Expansion flags and alternate rewards do not complete unfinished canonical content. The supplied audit identifies missing Rhapsodies scripts from **Where Divinities Collide** onward, 47 Resurgence placeholders including the epilogue, 11 Crystalline Prophecy placeholders and gaps in Wings and Seekers battlefields. Shantotto restoration and targeted mission repairs are partial. [Mission audit](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/mods/expanded/STORY_CHECK.csv) records the earlier source review. “Inspect in game” is not a pass.


### Mission changes to verify

* A Shantotto Ascension keeps Forever missions 1–5. After Enemy of the Empire I, bring the Black Book to Gustav Tunnel and examine the Outcropping. The port covers 6–14, including both battlefields, through An Uneasy Peace and the Fin flag. Test Battaru Royale at Full Moon Fountain, Project Shantottofication at Sacrificial Chamber, then the return to Windurst Walls via Waters or Woods. The server uses your installed client's events. No cutscene assets are included.
* Seekers of Adoulin waives three coalition spending checks. Twelve mission files across Seekers and Wings shorten selected next-day waits for new transitions. Existing stored timers expire normally. Behind the Sluices uses five actors, counts four distinct defeats and permits recovering the crank at the Storage Container after failure. Test the Antiquated Sluice Gate, then return to Rala for the native scene.
* Two experimental offline field encounters use native templates instead of the unavailable full instances. At Balamor’s Ruse, defeat an eligible local mob for the simulacrum, examine Sluice Gate #5, win and examine again. At Maiden of the Dusk, bring Primal Glow to the Ornate Door in Walk of Echoes, view the lead-in and examine again to face both phases. These adaptations differ in location, mechanics and roster. Only the initiating character gets progress. No custom dialogue. Existing event handlers handle completion.

The server preset enables the listed expansion flags, disables content restriction and sets the level cap to 75. The field adjustment leaves levels through 75 intact, scales the excess to one fifth rounded up and applies per-zone caps. The December 27 compatibility audit reports all 36 regional tables passing simulated deployment, including nine previously conflicting Hunts tables, with conflict protection retained. Simulated rollback covered 408 file paths including Anatomy. Live gameplay and Native Display DAT validation remain pending. Do not bypass conflict protection.


### Coliseum

Choose **Guild → Coliseum → Play** at levels 10–75. Select 1, 2, 3 or 6 fighters per side and 8, 16 or 32 companies. Bring the selected number of living nearby members including yourself. For direct travel use yourself and your summoned squad only. Choose Fight Now or use `!coliseum queue`. The queue expires after 180 seconds. Use `!coliseum return` after fighting. Review Rivals for rematches and Rewards for 17 offers gated by Victor Marks, wins, level and sometimes a crown. Owning the base item blocks purchase. Do not retry an unresolved transaction blindly.

Chronicle displays tagged introductions as dialogue. The overlay adds TV-sized match notices and tracking. Use `/coliseum test` to preview presentation. The original six-second victory cue is included. Toggle it with `/coliseum sound`. Echo 0.3.70 separates Coliseum rewards and quest notices. Keep Hunts’ separate original fanfare.



### Adventurers’ Guild

Tap RT/R2 with the other trigger released on a single XInput controller or use `/aether guild`. The Guild is also in the Journal. **Hunts & Camps** includes Field Marks, training pages, the Scyld exchange and 22 camp locations. Field retirement persists across characters and can affect quests. Select a nearby camp in your level range. Stay within 100 yalms horizontally and 12 vertically. Combat by you or nearby party members keeps activity ticking for up to two minutes. Mastery requires 60 active minutes in a session. Zoning ends the session. Claim Guild milestones manually. Check the catalog before spending Scylds.

**Regional camps & hunts** uses a separate Journey system. At the required field tier (25, 50 or 75), establish a camp to recover HP/MP, earn a seal and reveal a mark. First clear awards two seals. **Abyssea** lists guided encounters. Register the corresponding quest at its Maw, bring a Traverser Stone and obtain Visitant status. The 16 optional encounters do not recreate every native battlefield or reward.

## Earlier editions

> Historical balance tables below describe earlier builds, not the current 0.5.7 progression economy. For current equipment prices, unlock requirements, 40 Guild exchange offers, 17 Coliseum rewards, 52 Journey equipment offers and 22 camps, use the [current reward catalog](REWARDS.md). For current mechanics and installation use [Progression](PROGRESSION.md).

[Guild & Journal R2](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/GUILD.md) · [Drop-in client](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Guild-Journal-R2.zip) · [Legacy Hunts 0.5.6.1](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Hunts-0.5.6.1-Forever-0.5.0-Guild-R2.zip) · [Current Hunts 0.5.7.1](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Hunts-0.5.7.1-Forever-0.5.7-Guild-R2.zip)

Restore previous Hunts before copying the drop-in client, then enable the matching Hunts ZIP. Journal is owner-confirmed. R2 awaits live testing.

The new Guild entry, Atlas return and personal checklist change the interface only. No new rewards, spawn rules or progression changes. Checking a step cannot advance a server quest.

[Both editions and downloads](FOREVER.md) · [Anatomy controls and setup](mods/anatomy/README.md)

## Gameplay handbook

*Preserve the world. Reimagine the experience.*

The design goal is a controller-first, single-player-inspired level-75 adventure: more meaningful equipment, more frequent tactical decisions, less waiting, and reasons to explore familiar zones. These are optional changes, not a claim of stock balance.

[Anatomy](#anatomy-019-and-0110) · [Jobs](#evolution) · [Special abilities](#recast) · [Weapons](#arsenal) · [Equipment](#reforged) · [Tooltips](#native-display) · [Hunts and exploration](#hunts) · [Squad compatibility](#gambit-sync)

| Area | Design intent and practical changes |
|---|---|
| **Anatomy** | Combat becomes a tactical choice rather than simply reducing a health bar. Aim for legs to control movement, arms to reduce offensive pressure, or coordinate the squad to expose the torso. The rare fatal head strike is a gamble, not the default strategy. |
| **Jobs** | The aim is to make jobs feel complete within the level-75 adventure, reduce downtime and let party roles emerge earlier. Provoke every 10 seconds instead of 30 helps tanks respond; earlier Chivalry and Devotion support sustained adventuring. The tables distinguish unlocks, recasts, MP costs, traits and duration floors. |
| **Special abilities** | Signature abilities should be part of an adventure rather than saved for an entire evening. The listed two-hour abilities become ten-minute tools; selected weaker specials receive additional effects. This changes encounter pacing and is not intended as stock balance. |
| **Weapons** | Weapon skill progression is compressed into the level-75 journey so players encounter more of each weapon’s moveset while leveling. For example, Shoulder Tackle moves from 40 to 15 skill and Asuran Fists from 250 to 170. Skill points are not job levels. Reforged, not Arsenal, changes equipped weapon damage and stats. |
| **Equipment** | The equipment philosophy is to make gear progression meaningful across the level-75 journey, including role-oriented survival and mana bonuses. For example, Hexed Haubert moves from level 99 to 75 and gains 16 HP and 3 VIT; Hexed Doublet gains 16 MP and 4 magic accuracy. Weapon damage and maximum hits are also changed by this module. Use the item CSV to compare individual weapons and armor rather than assuming every item receives the same bonuses. |
| **Tooltips** | The client should describe the gear the server actually uses. This optional local patch is cosmetic and does not grant stats; Reforged is the gameplay authority. |
| **Hunts and exploration** | The goal is to turn notorious monsters into a reason to explore Vana’diel rather than wait for timers. Field marks, bonus experience, Scylds, milestone rewards, trails and exchange items create a parallel adventure progression. Training pages and active camps reward staying engaged in a region. Native marks retain their own conditions; world-wide retirement and pending loot are important exceptions. |
| **Squad compatibility** | Earlier job unlocks should also be usable by squad AI where supported. This compatibility layer aligns existing ability rows rather than rewriting AI or inventing abilities. |

**Equipment lookup:** [Every named item and its stat changes](mods/reforged/Equipment.csv) · [Every raw field change](mods/reforged/Fields.csv). **Hunt lookup:** the Hunts section includes the full mark catalog, milestones, trails, exchange and camp tables.

[Return to project home](README.md) · [Installation and editions](FOREVER.md) · [Guild interface](GUILD.md)

## Anatomy 0.1.9 and 0.1.10

### Design intent

Combat becomes a tactical choice rather than simply reducing a health bar. Aim for legs to control movement, arms to reduce offensive pressure, or coordinate the squad to expose the torso. The rare fatal head strike is a gamble, not the default strategy.

In stock combat you target the enemy as a whole. Anatomy lets you pick a part as well. I can aim at the legs to stop a runner or weaken the weapon arm while my squad works on the guard. Only profiled enemies participate. This changes server combat and requires Forever Offline and Engage 0.2.15.

Hold **R1/RB** and point the right stick or D-pad at a marker. Release to commit. Click the left stick while aiming to return to torso. Tap D-pad Left in battle to cycle intact parts or Right to cycle enemies. Movement and conflicting hotbar inputs pause during precision on supported controllers. Use tap cycling if stick input fails.

Vital head breaks instantly kill eligible ordinary living enemies. Protected heads weaken accuracy and magic accuracy. Eyes suffer
severe accuracy penalties. Weapon arms and pincers weaken attack and accuracy,
but never disable native attacks, ranged attacks or TP moves. Legs immobilize
ordinary enemies until 25% integrity returns. Other part-specific move gates
remain. NMs retain their native movement. Native Bind is respected.
Injured non-torso parts recover after 15 seconds without a hit to that part,
at approximately 2.5% maximum integrity per second (minimum one point).
Penalties unwind progressively. Total Break pauses recovery for 20 seconds,
then recovery resumes and torso protection returns when a part recovers.
Each new complete break can trigger the cinematic again. No body HP is healed.


```text
Part              Base aim     Durability*    Full break
Torso              100%         body HP       ordinary strikes
Main arm            85%          19%          -34 ATTP/RATTP, -14 ACC
Guard arm           85%          19%          -25 DEFP, -22 ATTP, -15 EVA
Legs                90%          16%          immobilized, -32 EVA
Wings               76%          18%          -40 EVA, -15 ACC
Tail                84%          17%          -20 EVA, -20 ATTP
Shell               92%          24%          -38 DEFP, -20 MDEF
Pincers             85%          18%          -36 ATTP, -15 ACC
Core                61%          31%          -60 MACC, -35 MATT, -25 DEFP
Head                 1%           8%          -24 ACC, -30 MACC
Eyes                32%          10%          -100 ACC/RACC, -40 MACC

```

\* Fraction of original max HP. Head injury uses a separate 1% roll per resolved damage event, rising to 2% with either eyes or legs destroyed and 3% with both. Normal body damage is unchanged. Eyes retain their normal leg-break bonus. Behind the target gives tail +12 (positional bonus
not shown on HUD). At 75/50/25/0% integrity a quarter more of the final
penalty applies. All damage still hits body once. The same resolved damage
also wears down the selected part, with 30% bonus for blunt/H2H vs shell
or core, 25% for slashing vs arms, wings, tail or pincers and 15% for
piercing vs head or eyes. Magic rolls precision for part wear separately
after normal damage. Physical and ranged rolls use the patched Lua hit
functions, including weapon skills calling those functions. Guaranteed hits can bypass other parts’ native aim penalties, but head injury always requires the independent precision roll on supported damage callbacks.

### Reinforced torso and Total Break
Ordinary profiled mobs have +60% native maximum HP, or +45% when
their original max HP is below 150. Current HP percentage is preserved
when anatomy is attached. Limb durability is calculated from ORIGINAL
max HP, not the enlarged torso pool. Native max HP is restored on reset.
The damage-taken guard remains -25% normally, -13% on low-HP mobs,
and -33% on NMs. Destroying one part never removes this guard.
Only when EVERY present non-torso, non-vital-head part reaches zero integrity is the
guard removed and ordinary mobs gain +35% damage taken. Total break
triggers once per complete break cycle, with its own gold burst, HUD alert
and original audio cue. Vital heads are excluded from Total Break requirements.
NMs retain native max HP, and total break removes their added guard
without adding the +35% vulnerability. Existing native damage modifiers
and caps still apply. Only profiled enemies are modified.
Protected head destruction applies -24 ACC and -30 MACC.
Hydra and Cerberus lack a single fatal head. Battlefield, unkillable,
charmed and master-owned mobs are excluded. Other scripted field fights
may still be affected. Avoid story fights until live-tested.

## Edition differences

The tables below compare against stock 0.5.0. Current ports retain these mod payloads with updated installer checks. They are not a new measurement of the stock 0.5.7 balance. The optional squad sync aligns ability levels with Evolution. Native Display 0.4.1 remains a local, fingerprint-checked preview.

[Downloads](mods/README.md) · [Changelog](CHANGELOG.md) · [Evolution](#evolution) · [Recast](#recast) · [Arsenal](#arsenal) · [Reforged](#reforged) · [Native Display](#native-display) · [Hunts](#hunts) · [Gambit Sync](#gambit-sync)

**Experimental.** These are source comparisons and isolated installer checks against [Forever server v0.5.0](https://github.com/Hurami89/xi-forever-offline-server/tree/7d608038360a5bf7baafb1a9c07f281216a181b2). No live world, client, loot or damage tests. Use a separate save. Stop the server, close the game and back up your world and Ashita first. Import each desired ZIP separately in Forever Mods. Enable it and restart. Remove in reverse dependency order. Restoring scripts does not reverse earned rewards, character flags or badge eligibility.

Read arrows as before → after. Single values stay the same. A dash means no explicit field. Times are seconds unless marked. Evolution reads base and era catalogs even when a given era isn't active. Its tables use the reference installer’s input order and actual generated overrides. Check your own era and module order if the running value differs. Where stock depends on the casting source, the table states the exact rule instead of assigning a single timer.

## Evolution

### Design intent

The aim is to make jobs feel complete within the level-75 adventure, reduce downtime and let party roles emerge earlier. Provoke every 10 seconds instead of 30 helps tanks respond; earlier Chivalry and Devotion support sustained adventuring. The tables distinguish unlocks, recasts, MP costs, traits and duration floors.

**0.2.1** replaces 0.2.0. Disable Sync first. Restore stock effect scripts before enabling the replacement. The installer checks hashes. No new pet commands or merit unlocks. Provoke can be used more frequently, and Flash and Foil cap existing MP cost and recast at 10. These affect tanking uptime. They do not directly raise cumulative or volatile enmity. Cure and Curaga cost 85% of listed MP, selected elemental spells 80%, rounded up. Healing power is unchanged by this overlay. Elemental ninjutsu cast time halves with a 0.5 s floor and no increase to faster casts.

### Job abilities

The first value is the effective installer baseline. Only strictly lower level and recast targets are emitted.


|Job|Ability|Unlock level|Recast (s)|
|---|---|---|---|
|WAR|Berserk|15|300 → 180|
|WAR|Warcry|35|300 → 120|
|WAR|Aggressor|45|300 → 180|
|WAR|Retaliation|60 → 15|180|
|WAR|Restraint|77 → 40|600|
|WAR|Blood Rage|87 → 75|300 → 180|
|WAR|Warriors Charge|75|900 → 180|
|WAR|Provoke|5|30 → 10|
|MNK|Chakra|35|300 → 90|
|MNK|Focus|25|300 → 120|
|MNK|Dodge|15|300 → 120|
|MNK|Footwork|65 → 15|300|
|MNK|Perfect Counter|79 → 40|60|
|MNK|Impetus|88 → 75|300 → 120|
|WHM|Divine Seal|15|600 → 180|
|WHM|Devotion|75 → 25|1200 → 180|
|WHM|Martyr|75 → 45|1200 → 180|
|WHM|Sacrosanctity|95 → 75|600 → 180|
|WHM|Afflatus Solace|40 → 15|60|
|WHM|Afflatus Misery|40 → 20|60|
|BLM|Elemental Seal|15|600 → 180|
|BLM|Mana Wall|76 → 20|600|
|BLM|Enmity Douse|87 → 45|600|
|BLM|Manawell|95 → 75|600 → 120|
|RDM|Convert|40|600 → 300|
|RDM|Spontaneity|95 → 40|600|
|RDM|Saboteur|83 → 75|180 → 120|
|RDM|Composure|50 → 15|300|
|THF|Sneak Attack|15|60 → 30|
|THF|Trick Attack|30|60 → 30|
|THF|Mug|35 → 20|900 → 180|
|THF|Collaborator|65 → 25|60|
|THF|Accomplice|65 → 40|300|
|THF|Bully|93 → 55|180|
|THF|Conspirator|87 → 75|300 → 120|
|THF|Feint|75|600 → 120|
|THF|Steal|5|300 → 180|
|PLD|Shield Bash|15|300 → 60|
|PLD|Chivalry|75 → 25|1200 → 180|
|PLD|Divine Emblem|78 → 45|180|
|PLD|Rampart|62|300 → 180|
|DRK|Last Resort|15|300 → 180|
|DRK|Souleater|30|360 → 180|
|DRK|Weapon Bash|20|300 → 60|
|DRK|Nether Void|78 → 25|300|
|DRK|Arcane Crest|87 → 45|300|
|DRK|Scarlet Delirium|95 → 75|90|
|BST|Ready|25|60 → 30|
|BST|Reward|12|180 → 90|
|BST|Sic|25|120 → 60|
|BST|Spur|83 → 20|180|
|BST|Run Wild|93 → 75|900 → 180|
|BRD|Pianissimo|45 → 15|5|
|BRD|Nightingale|75|1200 → 180|
|BRD|Troubadour|75|1200 → 180|
|BRD|Tenuto|83 → 40|5|
|BRD|Marcato|95 → 75|600 → 120|
|RNG|Barrage|30|300 → 120|
|RNG|Velocity Shot|45 → 15|300 → 60|
|RNG|Scavenge|10|300 → 120|
|RNG|Double Shot|79 → 40|180|
|RNG|Decoy Shot|95 → 75|300 → 120|
|SAM|Meditate|30|180 → 90|
|SAM|Sekkanoki|60 → 20|300|
|SAM|Sengikori|77 → 45|180|
|SAM|Hagakure|95 → 75|180 → 120|
|NIN|Yonin|40 → 15|300 → 180|
|NIN|Innin|40 → 20|300 → 180|
|NIN|Sange|75|900 → 180|
|NIN|Futae|77 → 40|180|
|NIN|Issekigan|95 → 75|300 → 120|
|DRG|Jump|10|90 → 45|
|DRG|Spirit Jump|77 → 25|60 → 45|
|DRG|High Jump|35|180 → 60|
|DRG|Super Jump|50|180 → 120|
|DRG|Spirit Link|25|180 → 90|
|DRG|Steady Wing|95 → 45|300|
|DRG|Soul Jump|85 → 75|120 → 60|
|SMN|Avatars Favor|55 → 20|30|
|SMN|Mana Cede|87 → 40|300|
|SMN|Apogee|70|180 → 120|
|BLU|Efflux|83 → 25|180|
|BLU|Unbridled Learning|95 → 75|300 → 120|
|BLU|Diffusion|75 → 45|600|
|COR|Double Up|5|7 → 5|
|COR|Snake Eye|75|900 → 180|
|COR|Fold|75|900 → 180|
|COR|Triple Shot|87 → 75|300 → 120|
|COR|Random Deal|50 → 30|1200|
|PUP|Deploy|1|10 → 5|
|PUP|Retrieve|10|10 → 5|
|PUP|Tactical Switch|79 → 20|180|
|PUP|Cooldown|95 → 40|300|


### Magic


|Spell|Cast (s)|Recast (s)|MP|
|---|---|---|---|
|Katon Ichi|4 → 2.0|30|1161|
|Katon Ni|1.5 → 0.75|45|1161|
|Katon San|2.5 → 1.25|60|1161|
|Hyoton Ichi|4 → 2.0|30|1164|
|Hyoton Ni|1.5 → 0.75|45|1164|
|Hyoton San|2.5 → 1.25|60|1164|
|Huton Ichi|4 → 2.0|30|1167|
|Huton Ni|1.5 → 0.75|45|1167|
|Huton San|2.5 → 1.25|60|1167|
|Doton Ichi|4 → 2.0|30|1170|
|Doton Ni|1.5 → 0.75|45|1170|
|Doton San|2.5 → 1.25|60|1170|
|Raiton Ichi|4 → 2.0|30|1173|
|Raiton Ni|1.5 → 0.75|45|1173|
|Raiton San|2.5 → 1.25|60|1173|
|Suiton Ichi|4 → 2.0|30|1176|
|Suiton Ni|1.5 → 0.75|45|1176|
|Suiton San|2.5 → 1.25|60|1176|
|Cure|2|5|8 → 7|
|Cure Ii|2.25|5.5|24 → 21|
|Cure Iii|2.5|6|46 → 40|
|Cure Iv|2.5|8|88 → 75|
|Cure V|2.5|10|135 → 115|
|Cure Vi|2|15|227 → 193|
|Curaga|4.5|10|60 → 51|
|Curaga Ii|4.75|10.25|120 → 102|
|Curaga Iii|5|10.5|180 → 153|
|Curaga Iv|5.25|10.75|260 → 221|
|Curaga V|5.5|11|380 → 323|
|Flash|0.5|45 → 10|25 → 10|
|Fire|2.25|10.25|24 → 20|
|Fire Ii|4.25|18.5|68 → 55|
|Fire Iii|6|26.5|113 → 91|
|Fire Iv|8|34.75|157 → 126|
|Fire V|7.5|45|228 → 183|
|Blizzard|2.5|11.5|30 → 24|
|Blizzard Ii|4.5|19.75|77 → 62|
|Blizzard Iii|6.25|27.75|120 → 96|
|Blizzard Iv|8.25|36|164 → 132|
|Blizzard V|7.5|45|267 → 214|
|Aero|2|9|18 → 15|
|Aero Ii|3.75|17|59 → 48|
|Aero Iii|5.75|25.25|106 → 85|
|Aero Iv|7.5|33.25|150 → 120|
|Aero V|7.5|45|198 → 159|
|Stone|1.5|6.5|9 → 8|
|Stone Ii|3.25|14.5|43 → 35|
|Stone Iii|5.25|22.5|92 → 74|
|Stone Iv|7|30.75|138 → 111|
|Stone V|7.5|45|156 → 125|
|Thunder|3|13|37 → 30|
|Thunder Ii|4.75|21|86 → 69|
|Thunder Iii|6.75|29.25|128 → 103|
|Thunder Iv|8.5|37.25|171 → 137|
|Thunder V|7.5|45|306 → 245|
|Water|1.75|7.75|13 → 11|
|Water Ii|3.5|15.75|51 → 41|
|Water Iii|5.5|24|98 → 79|
|Water Iv|7.25|32|144 → 116|
|Water V|7.5|45|175 → 140|
|Aeroga|3|13.5|57 → 46|
|Aeroga Ii|5|21.75|138 → 111|
|Aeroga Iii|6.75|29.75|252 → 202|
|Aeroga Iv|8.75|38.75|396 → 317|
|Aeroga V|10.5|45.75|571 → 457|
|Stonega|2.5|11|37 → 30|
|Stonega Ii|4.25|19|109 → 88|
|Stonega Iii|6.25|27.25|211 → 169|
|Stonega Iv|8.25|34.75|345 → 276|
|Stonega V|10.25|41.75|512 → 410|
|Waterga|2.75|12.25|47 → 38|
|Waterga Ii|4.5|20.25|123 → 99|
|Waterga Iii|6.5|28.5|231 → 185|
|Waterga Iv|8.25|36|371 → 297|
|Waterga V|10.25|45|541 → 433|
|Flare|19|44.5|383 → 307|
|Flare Ii|10|90|287 → 230|
|Freeze|17.75|41.5|307 → 246|
|Freeze Ii|10|90|287 → 230|
|Tornado|18|42.25|322 → 258|
|Tornado Ii|10|90|287 → 230|
|Quake|18.25|42.75|337 → 270|
|Quake Ii|10|90|287 → 230|
|Burst|18.5|43.25|352 → 282|
|Burst Ii|10|90|287 → 230|
|Flood|18.75|43.75|368 → 295|
|Flood Ii|10|90|287 → 230|
|Aeroja|7|45|338 → 271|
|Stoneja|7|45|298 → 239|
|Waterja|7|45|318 → 255|
|Foil|1|45 → 10|48 → 10|
|Fire Vi|10.5|60|339 → 272|
|Blizzard Vi|10.5|60|386 → 309|
|Aero Vi|10.5|60|299 → 240|
|Stone Vi|10.5|60|237 → 190|
|Thunder Vi|10.5|60|437 → 350|
|Water Vi|10.5|60|266 → 213|


### Effect duration floors

Only finite player effects are extended. Each retains the longer of its original duration and the floor below. Zero duration and non-player targets keep original timing. No added potency or charges from the duration floor.


|Effect|Original|Modified|
|---|---|---|
|Aggressor|Source duration D|max(D, 300 s)|
|Aquaveil|Source duration D|max(D, 1800 s)|
|Ballad|Source duration D|max(D, 900 s)|
|Baraero|Source duration D|max(D, 3600 s)|
|Baramnesia|Source duration D|max(D, 3600 s)|
|Barblind|Source duration D|max(D, 3600 s)|
|Barblizzard|Source duration D|max(D, 3600 s)|
|Barfire|Source duration D|max(D, 3600 s)|
|Barparalyze|Source duration D|max(D, 3600 s)|
|Barpetrify|Source duration D|max(D, 3600 s)|
|Barpoison|Source duration D|max(D, 3600 s)|
|Barsilence|Source duration D|max(D, 3600 s)|
|Barsleep|Source duration D|max(D, 3600 s)|
|Barstone|Source duration D|max(D, 3600 s)|
|Barthunder|Source duration D|max(D, 3600 s)|
|Barvirus|Source duration D|max(D, 3600 s)|
|Barwater|Source duration D|max(D, 3600 s)|
|Berserk|Source duration D|max(D, 300 s)|
|Blaze Spikes|Source duration D|max(D, 1800 s)|
|Blink|Source duration D|max(D, 1800 s)|
|Carol|Source duration D|max(D, 900 s)|
|Copy Image|Source duration D|max(D, 1800 s)|
|Defender|Source duration D|max(D, 300 s)|
|Dodge|Source duration D|max(D, 300 s)|
|Enaero|Source duration D|max(D, 1800 s)|
|Enaero Ii|Source duration D|max(D, 1800 s)|
|Enblizzard|Source duration D|max(D, 1800 s)|
|Enblizzard Ii|Source duration D|max(D, 1800 s)|
|Enfire|Source duration D|max(D, 1800 s)|
|Enfire Ii|Source duration D|max(D, 1800 s)|
|Enstone|Source duration D|max(D, 1800 s)|
|Enstone Ii|Source duration D|max(D, 1800 s)|
|Enthunder|Source duration D|max(D, 1800 s)|
|Enthunder Ii|Source duration D|max(D, 1800 s)|
|Enwater|Source duration D|max(D, 1800 s)|
|Enwater Ii|Source duration D|max(D, 1800 s)|
|Etude|Source duration D|max(D, 900 s)|
|Focus|Source duration D|max(D, 300 s)|
|Haste|Source duration D|max(D, 1800 s)|
|Ice Spikes|Source duration D|max(D, 1800 s)|
|Invisible|Source duration D|max(D, 1800 s)|
|Last Resort|Source duration D|max(D, 300 s)|
|Madrigal|Source duration D|max(D, 900 s)|
|Mambo|Source duration D|max(D, 900 s)|
|March|Source duration D|max(D, 900 s)|
|Minne|Source duration D|max(D, 900 s)|
|Minuet|Source duration D|max(D, 900 s)|
|Paeon|Source duration D|max(D, 900 s)|
|Phalanx|Source duration D|max(D, 1800 s)|
|Prelude|Source duration D|max(D, 900 s)|
|Protect|Source duration D|max(D, 7200 s)|
|Refresh|Source duration D|max(D, 1800 s)|
|Regen|Source duration D|max(D, 600 s)|
|Scherzo|Source duration D|max(D, 900 s)|
|Shell|Source duration D|max(D, 7200 s)|
|Shock Spikes|Source duration D|max(D, 1800 s)|
|Sneak|Source duration D|max(D, 1800 s)|
|Stoneskin|Source duration D|max(D, 1800 s)|


### Traits

Ranks are raw server modifier values. Post-75 ranks that receive a level override can be reached earlier. Auto Regain was absent in the reference catalog and skipped.


|Trait|Field|Rank|Before|After|
|---|---|---|---|---|
|Accuracy Bonus|Modifier|1|acc 10, racc 10|acc 12, racc 12|
|Accuracy Bonus|Modifier|2|acc 22, racc 22|acc 27, racc 27|
|Accuracy Bonus|Modifier|3|acc 35, racc 35|acc 42, racc 42|
|Accuracy Bonus|Modifier|4|acc 48, racc 48|acc 58, racc 58|
|Accuracy Bonus|Modifier|5|acc 60, racc 60|acc 72, racc 72|
|Accuracy Bonus|Modifier|6|acc 73, racc 73|acc 88, racc 88|
|Accuracy Bonus|DNC level|3|76|55|
|Accuracy Bonus|DRG level|3|76|55|
|Accuracy Bonus|RNG level|5|86|62|
|Accuracy Bonus|RNG level|6|96|72|
|Accuracy Bonus|RUN level|3|90|66|
|Attack Bonus|Modifier|1|att 10, ratt 10|att 12, ratt 12|
|Attack Bonus|Modifier|2|att 22, ratt 22|att 27, ratt 27|
|Attack Bonus|Modifier|3|att 35, ratt 35|att 42, ratt 42|
|Attack Bonus|Modifier|4|att 48, ratt 48|att 58, ratt 58|
|Attack Bonus|Modifier|5|att 60, ratt 60|att 72, ratt 72|
|Attack Bonus|Modifier|6|att 72, ratt 72|att 87, ratt 87|
|Attack Bonus|Modifier|7|att 84, ratt 84|att 101, ratt 101|
|Attack Bonus|Modifier|8|att 96, ratt 96|att 116, ratt 116|
|Attack Bonus|DRG level|2|91|67|
|Attack Bonus|DRK level|5|76|55|
|Attack Bonus|DRK level|6|83|59|
|Attack Bonus|DRK level|7|91|67|
|Attack Bonus|DRK level|8|99|75|
|Attack Bonus|WAR level|3|90|66|
|Auto Refresh|Modifier|1|refresh 1|refresh 1|
|Auto Refresh|Modifier|2|refresh 2|refresh 5|
|Auto Refresh|BLM level|1|—|20|
|Auto Refresh|BLU level|1|—|25|
|Auto Refresh|DRK level|1|—|30|
|Auto Refresh|GEO level|1|—|20|
|Auto Refresh|PLD level|1|35|25|
|Auto Refresh|RDM level|1|—|20|
|Auto Refresh|RUN level|1|—|25|
|Auto Refresh|SCH level|1|—|20|
|Auto Refresh|SMN level|1|25|15|
|Auto Refresh|SMN level|2|90|75|
|Auto Refresh|WHM level|1|—|20|
|Blood Boon|Modifier|1|blood_boon 20|blood_boon 24|
|Blood Boon|Modifier|2|blood_boon 23|blood_boon 28|
|Blood Boon|Modifier|3|blood_boon 26|blood_boon 32|
|Blood Boon|Modifier|4|blood_boon 29|blood_boon 35|
|Blood Boon|SMN level|3|80|56|
|Blood Boon|SMN level|4|90|66|
|Conserve Mp|Modifier|1|conserve_mp 25|conserve_mp 30|
|Conserve Mp|Modifier|2|conserve_mp 28|conserve_mp 34|
|Conserve Mp|Modifier|3|conserve_mp 31|conserve_mp 38|
|Conserve Mp|Modifier|4|conserve_mp 34|conserve_mp 41|
|Conserve Mp|Modifier|5|conserve_mp 37|conserve_mp 45|
|Conserve Mp|Modifier|6|conserve_mp 40|conserve_mp 48|
|Conserve Mp|Modifier|7|conserve_mp 43|conserve_mp 52|
|Conserve Mp|BLM level|2|76|55|
|Conserve Mp|BLM level|3|86|62|
|Conserve Mp|GEO level|6|85|61|
|Conserve Mp|GEO level|7|99|75|
|Conserve Tp|Modifier|1|conserve_tp 15|conserve_tp 18|
|Conserve Tp|Modifier|2|conserve_tp 18|conserve_tp 22|
|Conserve Tp|Modifier|3|conserve_tp 21|conserve_tp 26|
|Conserve Tp|Modifier|4|conserve_tp 24|conserve_tp 29|
|Conserve Tp|Modifier|5|conserve_tp 26|conserve_tp 32|
|Conserve Tp|DNC level|1|77|55|
|Conserve Tp|DNC level|2|87|63|
|Conserve Tp|DNC level|3|97|73|
|Conserve Tp|DRG level|4|84|60|
|Conserve Tp|DRG level|5|97|73|
|Conserve Tp|RNG level|1|80|56|
|Conserve Tp|RNG level|2|91|67|
|Counter|Modifier|1|counter 10|counter 12|
|Counter|Modifier|2|counter 12|counter 15|
|Counter|MNK level|2|81|57|
|Critical Attack Bonus|Modifier|1|crit_dmg_increase 5|crit_dmg_increase 6|
|Critical Attack Bonus|Modifier|2|crit_dmg_increase 8|crit_dmg_increase 10|
|Critical Attack Bonus|Modifier|3|crit_dmg_increase 11|crit_dmg_increase 14|
|Critical Attack Bonus|Modifier|4|crit_dmg_increase 14|crit_dmg_increase 17|
|Critical Attack Bonus|DNC level|1|80|56|
|Critical Attack Bonus|DNC level|2|88|64|
|Critical Attack Bonus|DNC level|3|99|75|
|Critical Attack Bonus|DRK level|1|85|61|
|Critical Attack Bonus|DRK level|2|95|71|
|Critical Attack Bonus|THF level|1|78|55|
|Critical Attack Bonus|THF level|2|84|60|
|Critical Attack Bonus|THF level|3|91|67|
|Critical Attack Bonus|THF level|4|97|73|
|Critical Attack Bonus|WAR level|1|78|55|
|Critical Attack Bonus|WAR level|2|86|62|
|Critical Defense Bonus|Modifier|1|crit_def_bonus 5|crit_def_bonus 6|
|Critical Defense Bonus|Modifier|2|crit_def_bonus 8|crit_def_bonus 10|
|Critical Defense Bonus|Modifier|3|crit_def_bonus 11|crit_def_bonus 14|
|Critical Defense Bonus|Modifier|4|crit_def_bonus 14|crit_def_bonus 17|
|Critical Defense Bonus|BRD level|1|80|56|
|Critical Defense Bonus|BRD level|2|91|67|
|Critical Defense Bonus|DRG level|1|85|61|
|Critical Defense Bonus|DRG level|2|95|71|
|Critical Defense Bonus|PLD level|1|79|55|
|Critical Defense Bonus|PLD level|2|85|61|
|Critical Defense Bonus|PLD level|3|91|67|
|Critical Defense Bonus|PLD level|4|96|72|
|Critical Defense Bonus|PUP level|1|85|61|
|Critical Defense Bonus|PUP level|2|95|71|
|Defense Bonus|Modifier|1|def 10|def 12|
|Defense Bonus|Modifier|2|def 22|def 27|
|Defense Bonus|Modifier|3|def 35|def 42|
|Defense Bonus|Modifier|4|def 48|def 58|
|Defense Bonus|Modifier|5|def 60|def 72|
|Defense Bonus|Modifier|6|def 72|def 87|
|Defense Bonus|PLD level|5|76|55|
|Defense Bonus|PLD level|6|91|67|
|Defense Bonus|WAR level|3|86|62|
|Double Attack|Modifier|1|double_attack 10|double_attack 12|
|Double Attack|Modifier|2|double_attack 12|double_attack 15|
|Double Attack|Modifier|3|double_attack 14|double_attack 17|
|Double Attack|Modifier|4|double_attack 16|double_attack 20|
|Double Attack|Modifier|5|double_attack 18|double_attack 22|
|Double Attack|WAR level|4|85|61|
|Double Attack|WAR level|5|99|75|
|Evasion Bonus|Modifier|1|eva 10|eva 12|
|Evasion Bonus|Modifier|2|eva 22|eva 27|
|Evasion Bonus|Modifier|3|eva 35|eva 42|
|Evasion Bonus|Modifier|4|eva 48|eva 58|
|Evasion Bonus|Modifier|5|eva 60|eva 72|
|Evasion Bonus|Modifier|6|eva 72|eva 87|
|Evasion Bonus|DNC level|4|86|62|
|Evasion Bonus|PUP level|4|76|55|
|Evasion Bonus|THF level|5|76|55|
|Evasion Bonus|THF level|6|88|64|
|Kick Attacks|Modifier|1|kick_attack_rate 10|kick_attack_rate 12|
|Kick Attacks|Modifier|2|kick_attack_rate 12|kick_attack_rate 15|
|Kick Attacks|Modifier|3|kick_attack_rate 14|kick_attack_rate 17|
|Kick Attacks|MNK level|3|76|55|
|Magic Attack Bonus|Modifier|1|matt 20|matt 24|
|Magic Attack Bonus|Modifier|2|matt 24|matt 29|
|Magic Attack Bonus|Modifier|3|matt 28|matt 34|
|Magic Attack Bonus|Modifier|4|matt 32|matt 39|
|Magic Attack Bonus|Modifier|5|matt 36|matt 44|
|Magic Attack Bonus|Modifier|6|matt 40|matt 48|
|Magic Attack Bonus|BLM level|5|81|57|
|Magic Attack Bonus|BLM level|6|91|67|
|Magic Attack Bonus|RDM level|3|86|62|
|Magic Defense Bonus|Modifier|1|mdef 10|mdef 12|
|Magic Defense Bonus|Modifier|2|mdef 12|mdef 15|
|Magic Defense Bonus|Modifier|3|mdef 14|mdef 17|
|Magic Defense Bonus|Modifier|4|mdef 16|mdef 20|
|Magic Defense Bonus|Modifier|5|mdef 18|mdef 22|
|Magic Defense Bonus|Modifier|6|mdef 20|mdef 24|
|Magic Defense Bonus|Modifier|7|mdef 22|mdef 27|
|Magic Defense Bonus|RDM level|3|96|72|
|Magic Defense Bonus|RUN level|5|76|55|
|Magic Defense Bonus|RUN level|6|91|67|
|Magic Defense Bonus|RUN level|7|99|75|
|Magic Defense Bonus|WHM level|5|81|57|
|Magic Defense Bonus|WHM level|6|91|67|
|Max Hp Boost|Modifier|1|base_hp 30|base_hp 36|
|Max Hp Boost|Modifier|2|base_hp 60|base_hp 72|
|Max Hp Boost|Modifier|3|base_hp 120|base_hp 144|
|Max Hp Boost|Modifier|4|base_hp 180|base_hp 216|
|Max Hp Boost|Modifier|5|base_hp 240|base_hp 288|
|Max Hp Boost|Modifier|6|base_hp 280|base_hp 336|
|Max Hp Boost|NIN level|4|80|56|
|Max Hp Boost|NIN level|5|99|75|
|Max Hp Boost|PLD level|2|85|61|
|Max Hp Boost|RUN level|4|80|56|
|Max Hp Boost|RUN level|5|99|75|
|Max Hp Boost|WAR level|4|90|66|
|Max Mp Boost|Modifier|1|base_mp 10|base_mp 12|
|Max Mp Boost|Modifier|2|base_mp 20|base_mp 24|
|Max Mp Boost|Modifier|3|base_mp 40|base_mp 48|
|Max Mp Boost|Modifier|4|base_mp 60|base_mp 72|
|Max Mp Boost|Modifier|5|base_mp 80|base_mp 96|
|Max Mp Boost|Modifier|6|base_mp 100|base_mp 120|
|Max Mp Boost|GEO level|3|90|66|
|Max Mp Boost|SCH level|2|88|64|
|Max Mp Boost|SMN level|5|76|55|
|Max Mp Boost|SMN level|6|96|72|
|Rapid Shot|Modifier|1|rapid_shot 25|rapid_shot 30|
|Rapid Shot|Modifier|2|rapid_shot 30|rapid_shot 36|
|Rapid Shot|COR level|2|91|67|
|Shield Defense Bonus|Modifier|1|shield_def_bonus 2|shield_def_bonus 3|
|Shield Defense Bonus|Modifier|2|shield_def_bonus 4|shield_def_bonus 5|
|Shield Defense Bonus|Modifier|3|shield_def_bonus 6|shield_def_bonus 8|
|Shield Defense Bonus|Modifier|4|shield_def_bonus 8|shield_def_bonus 10|
|Shield Defense Bonus|PLD level|1|77|55|
|Shield Defense Bonus|PLD level|2|82|58|
|Shield Defense Bonus|PLD level|3|88|64|
|Shield Defense Bonus|PLD level|4|93|69|
|Shield Defense Bonus|WAR level|1|80|56|
|Shield Defense Bonus|WAR level|2|88|64|
|Shield Defense Bonus|WAR level|3|99|75|
|Shield Defense Bonus|WHM level|1|85|61|
|Shield Defense Bonus|WHM level|2|95|71|
|Shield Mastery|Modifier|1|shield_mastery_tp 10|shield_mastery_tp 12|
|Shield Mastery|Modifier|2|shield_mastery_tp 20|shield_mastery_tp 24|
|Shield Mastery|Modifier|3|shield_mastery_tp 30|shield_mastery_tp 36|
|Shield Mastery|Modifier|4|shield_mastery_tp 40|shield_mastery_tp 48|
|Shield Mastery|PLD level|4|96|72|
|Shield Mastery|RDM level|1|87|63|
|Shield Mastery|RDM level|2|97|73|
|Shield Mastery|WAR level|1|80|56|
|Shield Mastery|WAR level|2|87|63|
|Shield Mastery|WAR level|3|94|70|
|Skillchain Bonus|Modifier|1|skillchainbonus 8|skillchainbonus 10|
|Skillchain Bonus|Modifier|2|skillchainbonus 12|skillchainbonus 15|
|Skillchain Bonus|Modifier|3|skillchainbonus 16|skillchainbonus 20|
|Skillchain Bonus|Modifier|4|skillchainbonus 20|skillchainbonus 24|
|Skillchain Bonus|Modifier|5|skillchainbonus 23|skillchainbonus 28|
|Skillchain Bonus|DNC level|4|84|60|
|Skillchain Bonus|DNC level|5|97|73|
|Skillchain Bonus|MNK level|1|85|61|
|Skillchain Bonus|MNK level|2|95|71|
|Skillchain Bonus|NIN level|1|85|61|
|Skillchain Bonus|NIN level|2|95|71|
|Skillchain Bonus|SAM level|1|78|55|
|Skillchain Bonus|SAM level|2|88|64|
|Skillchain Bonus|SAM level|3|98|74|
|Store Tp|Modifier|1|storetp 10|storetp 12|
|Store Tp|Modifier|2|storetp 15|storetp 18|
|Store Tp|Modifier|3|storetp 20|storetp 24|
|Store Tp|Modifier|4|storetp 25|storetp 30|
|Store Tp|Modifier|5|storetp 30|storetp 36|
|Store Tp|SAM level|5|90|66|
|Stout Servant|Modifier|1|none 5|none 6|
|Stout Servant|Modifier|2|none 7|none 9|
|Stout Servant|Modifier|3|none 9|none 11|
|Stout Servant|BST level|1|78|55|
|Stout Servant|BST level|2|88|64|
|Stout Servant|BST level|3|98|74|
|Stout Servant|PUP level|1|78|55|
|Stout Servant|PUP level|2|88|64|
|Stout Servant|PUP level|3|98|74|
|Stout Servant|SMN level|1|85|61|
|Stout Servant|SMN level|2|95|71|
|Subtle Blow|Modifier|1|subtle_blow 5|subtle_blow 6|
|Subtle Blow|Modifier|2|subtle_blow 10|subtle_blow 12|
|Subtle Blow|Modifier|3|subtle_blow 15|subtle_blow 18|
|Subtle Blow|Modifier|4|subtle_blow 20|subtle_blow 24|
|Subtle Blow|Modifier|5|subtle_blow 25|subtle_blow 30|
|Subtle Blow|Modifier|6|subtle_blow 27|subtle_blow 33|
|Subtle Blow|DNC level|4|86|62|
|Subtle Blow|MNK level|5|91|67|
|Subtle Blow|NIN level|6|91|67|
|Tactical Guard|Modifier|1|tactical_guard 30|tactical_guard 36|
|Tactical Guard|Modifier|2|tactical_guard 45|tactical_guard 54|
|Tactical Guard|Modifier|3|tactical_guard 60|tactical_guard 72|
|Tactical Guard|MNK level|1|77|55|
|Tactical Guard|MNK level|2|87|63|
|Tactical Guard|MNK level|3|97|73|
|Tactical Guard|PUP level|1|80|56|
|Tactical Guard|PUP level|2|90|66|
|Tactical Parry|Modifier|1|tactical_parry 20|tactical_parry 24|
|Tactical Parry|Modifier|2|tactical_parry 30|tactical_parry 36|
|Tactical Parry|Modifier|3|tactical_parry 40|tactical_parry 48|
|Tactical Parry|Modifier|4|tactical_parry 50|tactical_parry 60|
|Tactical Parry|DNC level|1|77|55|
|Tactical Parry|DNC level|2|84|60|
|Tactical Parry|DNC level|3|91|67|
|Tactical Parry|DNC level|4|97|73|
|Tactical Parry|DRK level|1|88|64|
|Tactical Parry|DRK level|2|98|74|
|Tactical Parry|NIN level|1|77|55|
|Tactical Parry|NIN level|2|87|63|
|Tactical Parry|NIN level|3|97|73|
|Tactical Parry|RUN level|3|85|61|
|Triple Attack|Modifier|1|triple_attack 5|triple_attack 6|
|Triple Attack|Modifier|2|triple_attack 6|triple_attack 8|
|Triple Attack|THF level|2|95|71|


## Recast

### Design intent

Signature abilities should be part of an adventure rather than saved for an entire evening. The listed two-hour abilities become ten-minute tools; selected weaker specials receive additional effects. This changes encounter pacing and is not intended as stock balance.

**0.2.0** replaces the listed special recasts with 600 seconds. No added level or duration overrides except the Regen below. The base ability table is shown before any era-specific recast changes. Effect entries below are additions to the stock scripts, in raw server units. Other specials keep their original effects.


|Job|Ability|Unlock level|Recast (s)|
|---|---|---|---|
|WAR|Mighty Strikes|—|7200 → 600|
|MNK|Hundred Fists|—|7200 → 600|
|WHM|Benediction|—|7200 → 600|
|BLM|Manafont|—|7200 → 600|
|RDM|Chainspell|—|7200 → 600|
|THF|Perfect Dodge|—|7200 → 600|
|PLD|Invincible|—|7200 → 600|
|DRK|Blood Weapon|—|7200 → 600|
|BST|Familiar|—|7200 → 600|
|BRD|Soul Voice|—|7200 → 600|
|RNG|Eagle Eye Shot|—|7200 → 600|
|SAM|Meikyo Shisui|—|7200 → 600|
|NIN|Mijin Gakure|—|7200 → 600|
|DRG|Spirit Surge|—|7200 → 600|
|SMN|Astral Flow|—|7200 → 600|
|BLU|Azure Lore|—|7200 → 600|
|COR|Wild Card|—|7200 → 600|
|PUP|Overdrive|—|7200 → 600|
|DNC|Trance|—|7200 → 600|
|SCH|Tabula Rasa|—|7200 → 600|



|Special|Before|Added modifiers or changed behavior|
|---|---|---|
|Azure Lore|Stock effect|MATT 40, MACC 40, SKILLCHAINBONUS 25|
|Blood Weapon|Stock effect|ATTP 25, STORETP 30|
|Invincible|Stock effect|UDMGMAGIC -5000, ENMITY 50|
|Manafont|Stock effect|MATT 50, MACC 50|
|Meikyo Shisui|Stock effect|SKILLCHAINBONUS 25|
|Overdrive|Stock effect|ATTP 40, DEFP 40|
|Perfect Dodge|Stock effect|CRITHITRATE 100, TRIPLE_ATTACK 25, CRIT_DMG_INCREASE 25|
|Spirit Surge|Stock effect|STORETP 30|
|Benediction|Doom removal power 33|101. If no Regen, add 60 s at max(5, floor(main level / 2)) per 3 s tick|
|Mijin Gakure|floor(HP × 0.8), user dies|floor(HP × 1.2), scripted self-death removed|
|Eagle Eye Shot|5.0 at all three fTP points|7.5 at all three points|


## Arsenal

### Design intent

Weapon skill progression is compressed into the level-75 journey so players encounter more of each weapon’s moveset while leveling. For example, Shoulder Tackle moves from 40 to 15 skill and Asuran Fists from 250 to 170. Skill points are not job levels. Reforged, not Arsenal, changes equipped weapon damage and stats.

**0.1.2** changes weapon skill thresholds and proficiency ranks. Skill points are not character levels. Stock unlock requirements and main-job-only flags are cleared on these rows. Jobs listed are the replacement eligibility list. This leaves weapon damage formulas, animations and equipment permission tables alone. Compare against the base tables before era restrictions.


|Weapon|Skill|Skill points|Eligible jobs|Old unlock|Old main only|
|---|---|---|---|---|---|
|Hand To Hand|Combo|5|war mnk thf nin pup dnc|—|False|
|Hand To Hand|Shoulder Tackle|40 → 15|war mnk thf nin pup dnc|—|False|
|Hand To Hand|One Inch Punch|75 → 35|mnk pup → war mnk thf nin pup dnc|—|False|
|Hand To Hand|Backhand Blow|100 → 55|war mnk thf nin pup dnc|—|False|
|Hand To Hand|Spinning Attack|150 → 75|war mnk thf nin pup dnc|—|False|
|Hand To Hand|Raging Fists|125 → 95|mnk pup → war mnk thf nin pup dnc|—|False|
|Hand To Hand|Howling Fist|200 → 115|mnk pup → war mnk thf nin pup dnc|—|True|
|Hand To Hand|Dragon Kick|225 → 135|mnk pup → war mnk thf nin pup dnc|—|True|
|Hand To Hand|Tornado Kick|300 → 150|mnk pup → war mnk thf nin pup dnc|—|False|
|Hand To Hand|Asuran Fists|250 → 170|mnk pup → war mnk thf nin pup dnc|asuran_fists|True|
|Hand To Hand|Ascetics Fury|— → 190|mnk → war mnk thf nin pup dnc|ascetics_fury|True|
|Hand To Hand|Shijin Spiral|357 → 210|mnk pup|shijin_spiral|True|
|Hand To Hand|Final Heaven|— → 230|— → mnk pup|—|True|
|Hand To Hand|Stringing Pummel|— → 250|pup|stringing_pummel|True|
|Hand To Hand|Victory Smite|— → 270|mnk pup|victory_smite|True|
|Dagger|Wasp Sting|5|war blm rdm thf pld drk bst brd rng sam nin drg smn cor pup dnc sch geo|—|False|
|Dagger|Gust Slash|40 → 15|war blm rdm thf pld drk bst brd rng sam nin drg smn cor pup dnc sch geo|—|False|
|Dagger|Shadowstitch|70 → 30|war blm rdm thf pld drk bst brd rng sam nin drg smn cor pup dnc sch geo|—|False|
|Dagger|Viper Bite|100 → 50|rdm thf brd rng nin dnc → war blm rdm thf pld drk bst brd rng sam nin drg smn cor pup dnc sch geo|—|False|
|Dagger|Energy Steal|150 → 65|war blm rdm thf pld drk bst brd rng sam nin drg smn cor pup dnc sch geo|—|False|
|Dagger|Cyclone|125 → 85|rdm thf brd rng nin dnc → war blm rdm thf pld drk bst brd rng sam nin drg smn cor pup dnc sch geo|—|False|
|Dagger|Energy Drain|175 → 100|rdm thf brd rng nin dnc → war blm rdm thf pld drk bst brd rng sam nin drg smn cor pup dnc sch geo|—|False|
|Dagger|Dancing Edge|200 → 115|thf dnc → war blm rdm thf pld drk bst brd rng sam nin drg smn cor pup dnc sch geo|—|True|
|Dagger|Shark Bite|225 → 135|thf dnc → war blm rdm thf pld drk bst brd rng sam nin drg smn cor pup dnc sch geo|—|True|
|Dagger|Aeolian Edge|290 → 150|rdm thf brd rng nin dnc → war blm rdm thf pld drk bst brd rng sam nin drg smn cor pup dnc sch geo|—|False|
|Dagger|Evisceration|230 → 170|war rdm thf bst brd rng nin cor dnc → war blm rdm thf pld drk bst brd rng sam nin drg smn cor pup dnc sch geo|evisceration|True|
|Dagger|Mandalic Stab|— → 185|thf → war blm rdm thf pld drk bst brd rng sam nin drg smn cor pup dnc sch geo|mandalic_stab|True|
|Dagger|Mordant Rime|— → 200|brd → war blm rdm thf pld drk bst brd rng sam nin drg smn cor pup dnc sch geo|mordant_rime|True|
|Dagger|Pyrrhic Kleos|— → 220|dnc|pyrrhic_kleos|True|
|Dagger|Exenterator|357 → 235|war rdm thf bst brd rng nin cor dnc|exenterator|True|
|Dagger|Mercy Stroke|— → 255|— → rdm thf brd cor dnc|—|True|
|Dagger|Rudras Storm|— → 270|thf brd dnc → rdm thf brd cor dnc|rudras_storm|True|
|Sword|Fast Blade|5|war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|—|False|
|Sword|Burning Blade|30 → 15|war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|—|False|
|Sword|Flat Blade|75 → 30|war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|—|False|
|Sword|Red Lotus Blade|50 → 45|war rdm pld drk blu run → war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|—|False|
|Sword|Shining Blade|100 → 65|war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|—|False|
|Sword|Seraph Blade|125 → 80|war rdm pld drk blu run → war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|—|False|
|Sword|Circle Blade|150 → 95|war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|—|False|
|Sword|Spirits Within|175 → 110|war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|—|False|
|Sword|Vorpal Blade|200 → 125|war rdm pld drk blu run → war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|—|False|
|Sword|Swift Blade|225 → 140|pld run → war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|—|True|
|Sword|Sanguine Blade|300 → 160|war rdm pld drk blu run → war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|—|False|
|Sword|Savage Blade|240 → 175|war rdm pld drk blu cor run → war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|savage_blade|True|
|Sword|Atonement|— → 190|pld → war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|atonement|True|
|Sword|Death Blossom|— → 205|rdm → war rdm thf pld drk bst brd rng sam nin drg blu cor dnc run|death_blossom|True|
|Sword|Expiacion|— → 220|blu|expiacion|True|
|Sword|Requiescat|357 → 240|war rdm pld drk sam blu cor run|requiescat|True|
|Sword|Knights Of Round|— → 255|— → war rdm pld drk blu cor run|—|True|
|Sword|Chant Du Cygne|— → 270|rdm pld blu → war rdm pld drk blu cor run|chant_du_cygne|True|
|Great Sword|Hard Slash|5|war pld drk run|—|False|
|Great Sword|Power Slash|30 → 15|war pld drk run|—|False|
|Great Sword|Frostbite|70 → 35|war pld drk run|—|False|
|Great Sword|Freezebite|100 → 60|war pld drk run|—|False|
|Great Sword|Shockwave|150 → 80|war pld drk run|—|False|
|Great Sword|Crescent Moon|175 → 100|war pld drk run|—|False|
|Great Sword|Sickle Moon|200 → 120|pld drk run → war pld drk run|—|True|
|Great Sword|Spinning Slash|225 → 140|pld drk run → war pld drk run|—|True|
|Great Sword|Herculean Slash|290 → 165|war pld drk run|—|False|
|Great Sword|Ground Strike|250 → 185|war pld drk run|ground_strike|False|
|Great Sword|Dimidiation|— → 205|run|dimidiation|True|
|Great Sword|Scourge|— → 230|— → war pld drk run|—|True|
|Great Sword|Resolution|357 → 250|war pld drk run|resolution|True|
|Great Sword|Torcleaver|— → 270|pld drk → war pld drk run|torcleaver|True|
|Axe|Raging Axe|5|war drk bst rng run|—|False|
|Axe|Smash Axe|40 → 15|war drk bst rng run|—|False|
|Axe|Gale Axe|70 → 35|war drk bst rng run|—|False|
|Axe|Avalanche Axe|100 → 60|war drk bst rng run|—|False|
|Axe|Spinning Axe|150 → 80|war drk bst run → war drk bst rng run|—|False|
|Axe|Rampage|175 → 100|war drk bst rng run|—|False|
|Axe|Calamity|200 → 120|war bst → war drk bst rng run|—|True|
|Axe|Mistral Axe|225 → 140|war bst → war drk bst rng run|—|True|
|Axe|Bora Axe|290 → 165|war drk bst run → war drk bst rng run|—|False|
|Axe|Decimation|240 → 185|war drk bst rng run|decimation|True|
|Axe|Primal Rend|— → 205|bst|primal_rend|True|
|Axe|Onslaught|— → 230|— → war drk bst|—|True|
|Axe|Cloudsplitter|— → 250|war bst → war drk bst|cloudsplitter|True|
|Axe|Ruinator|357 → 270|war drk bst rng run|ruinator|True|
|Great Axe|Shield Break|5|war drk run|—|False|
|Great Axe|Iron Tempest|40 → 15|war drk run|—|False|
|Great Axe|Sturmwind|70 → 35|war drk run|—|False|
|Great Axe|Armor Break|100 → 60|war drk run|—|False|
|Great Axe|Keen Edge|150 → 80|war drk run|—|False|
|Great Axe|Weapon Break|175 → 100|war drk run|—|False|
|Great Axe|Raging Rush|200 → 120|war → war drk run|—|True|
|Great Axe|Full Break|225 → 140|war → war drk run|—|True|
|Great Axe|Fell Cleave|300 → 165|war drk run|—|False|
|Great Axe|Steel Cyclone|240 → 185|war drk run|steel_cyclone|True|
|Great Axe|Kings Justice|— → 205|war|kings_justice|True|
|Great Axe|Metatron Torment|— → 230|— → war drk|—|True|
|Great Axe|Upheaval|357 → 250|war drk run|upheaval|True|
|Great Axe|Ukkos Fury|— → 270|war|ukkos_fury|True|
|Scythe|Slice|5|war blm drk bst|—|False|
|Scythe|Dark Harvest|30 → 15|war blm drk bst|—|False|
|Scythe|Shadow Of Death|70 → 35|war drk → war blm drk bst|—|False|
|Scythe|Nightmare Scythe|100 → 60|war blm drk bst|—|False|
|Scythe|Spinning Scythe|125 → 80|war blm drk bst|—|False|
|Scythe|Vorpal Scythe|150 → 100|war blm drk bst|—|False|
|Scythe|Guillotine|200 → 120|drk → war blm drk bst|—|True|
|Scythe|Cross Reaper|225 → 140|drk → war blm drk bst|—|True|
|Scythe|Infernal Scythe|300 → 165|war drk → war blm drk bst|—|False|
|Scythe|Spiral Hell|240 → 185|war drk bst → war blm drk bst|spiral_hell|True|
|Scythe|Insurgency|— → 205|drk|insurgency|True|
|Scythe|Catastrophe|— → 230|— → war drk bst|—|True|
|Scythe|Quietus|— → 250|drk|quietus|True|
|Scythe|Entropy|357 → 270|war drk bst|entropy|True|
|Polearm|Double Thrust|5|war pld sam drg|—|False|
|Polearm|Thunder Thrust|30 → 15|war pld sam drg|—|False|
|Polearm|Raiden Thrust|70 → 35|war pld drg → war pld sam drg|—|False|
|Polearm|Leg Sweep|100 → 60|war pld sam drg|—|False|
|Polearm|Penta Thrust|150 → 80|war pld sam drg|—|False|
|Polearm|Vorpal Thrust|175 → 100|war pld sam drg|—|False|
|Polearm|Skewer|200 → 120|drg → war pld sam drg|—|True|
|Polearm|Wheeling Thrust|225 → 140|drg → war pld sam drg|—|True|
|Polearm|Sonic Thrust|300 → 165|war pld drg → war pld sam drg|—|False|
|Polearm|Impulse Drive|240 → 185|war sam drg → war pld sam drg|impulse_drive|True|
|Polearm|Drakesbane|— → 205|drg|drakesbane|True|
|Polearm|Geirskogul|— → 230|— → war sam drg|—|True|
|Polearm|Camlanns Torment|— → 250|drg|camlanns_torment|True|
|Polearm|Stardiver|357 → 270|war sam drg|stardiver|True|
|Katana|Blade Rin|5|nin|—|False|
|Katana|Blade Retsu|30 → 15|nin|—|False|
|Katana|Blade Teki|70 → 35|nin|—|False|
|Katana|Blade To|100 → 60|nin|—|False|
|Katana|Blade Chi|150 → 80|nin|—|False|
|Katana|Blade Ei|175 → 100|nin|—|False|
|Katana|Blade Jin|200 → 120|nin|—|True|
|Katana|Blade Ten|225 → 140|nin|—|True|
|Katana|Blade Yu|290 → 165|nin|—|True|
|Katana|Blade Ku|250 → 185|nin|blade_ku|True|
|Katana|Blade Kamu|— → 205|nin|blade_kamu|True|
|Katana|Blade Metsu|— → 230|— → nin|—|True|
|Katana|Blade Shun|357 → 250|nin|blade_shun|True|
|Katana|Blade Hi|— → 270|nin|blade_hi|True|
|Great Katana|Tachi Enpi|5|sam nin|—|False|
|Great Katana|Tachi Hobaku|30 → 15|sam nin|—|False|
|Great Katana|Tachi Goten|70 → 35|sam nin|—|False|
|Great Katana|Tachi Kagero|100 → 60|sam nin|—|False|
|Great Katana|Tachi Jinpu|150 → 80|sam nin|—|False|
|Great Katana|Tachi Koki|175 → 100|sam nin|—|False|
|Great Katana|Tachi Yukikaze|200 → 120|sam → sam nin|—|True|
|Great Katana|Tachi Gekko|225 → 140|sam → sam nin|—|True|
|Great Katana|Tachi Ageha|300 → 165|sam nin|—|False|
|Great Katana|Tachi Kasha|250 → 185|sam → sam nin|tachi_kasha|True|
|Great Katana|Tachi Rana|— → 205|sam|tachi_rana|True|
|Great Katana|Tachi Kaiten|— → 230|— → sam|—|True|
|Great Katana|Tachi Shoha|357 → 250|sam|tachi_shoha|True|
|Great Katana|Tachi Fudo|— → 270|sam|tachi_fudo|True|
|Club|Shining Strike|5|war mnk whm blm rdm thf pld drk bst brd rng sam nin drg smn blu pup sch geo run|—|False|
|Club|Seraph Strike|40 → 15|war whm pld drk sam blu geo → war mnk whm blm rdm thf pld drk bst brd rng sam nin drg smn blu pup sch geo run|—|False|
|Club|Brainshaker|70 → 35|war mnk whm blm rdm thf pld drk bst brd rng sam nin drg smn blu pup sch geo run|—|False|
|Club|Starlight|100 → 50|war mnk whm blm rdm thf pld drk bst brd rng sam nin drg smn blu pup sch geo run|—|False|
|Club|Moonlight|125 → 70|war whm pld drk sam blu geo → war mnk whm blm rdm thf pld drk bst brd rng sam nin drg smn blu pup sch geo run|—|False|
|Club|Skullbreaker|150 → 90|war mnk whm blm rdm thf pld drk bst brd rng sam nin drg smn blu pup sch geo run|—|False|
|Club|True Strike|175 → 105|war mnk whm blm rdm thf pld drk bst brd rng sam nin drg smn blu pup sch geo run|—|False|
|Club|Judgment|200 → 125|war whm pld drk sam blu geo → war mnk whm blm rdm thf pld drk bst brd rng sam nin drg smn blu pup sch geo run|—|False|
|Club|Flash Nova|290 → 140|war whm pld drk sam blu geo → war mnk whm blm rdm thf pld drk bst brd rng sam nin drg smn blu pup sch geo run|—|False|
|Club|Hexa Strike|220 → 160|whm geo → war mnk whm blm rdm thf pld drk bst brd rng sam nin drg smn blu pup sch geo run|—|True|
|Club|Black Halo|230 → 180|war mnk whm blm pld smn blu sch geo run → war mnk whm blm rdm thf pld drk bst brd rng sam nin drg smn blu pup sch geo run|black_halo|True|
|Club|Mystic Boon|— → 195|whm → war mnk whm blm rdm thf pld drk bst brd rng sam nin drg smn blu pup sch geo run|mystic_boon|True|
|Club|Dagan|— → 215|whm|dagan|True|
|Club|Exudation|— → 235|geo|exudation|True|
|Club|Randgrith|— → 250|— → war whm pld blu geo|—|True|
|Club|Realmrazer|357 → 270|war mnk whm blm pld smn blu sch geo run|realmrazer|True|
|Staff|Heavy Swing|5|war mnk whm blm pld brd drg smn sch geo|—|False|
|Staff|Rock Crusher|40 → 15|war mnk whm blm pld brd drg smn sch geo|—|False|
|Staff|Earth Crusher|70 → 35|war mnk whm pld geo → war mnk whm blm pld brd drg smn sch geo|—|False|
|Staff|Starburst|100 → 50|war mnk whm blm pld brd drg smn sch geo|—|False|
|Staff|Sunburst|150 → 70|war mnk whm pld geo → war mnk whm blm pld brd drg smn sch geo|—|False|
|Staff|Shell Crusher|175 → 90|war mnk whm blm pld brd drg smn sch geo|—|False|
|Staff|Full Swing|200 → 105|war mnk whm blm pld brd drg smn sch geo|—|False|
|Staff|Spirit Taker|215 → 125|war mnk whm blm pld brd drg smn sch geo|—|False|
|Staff|Cataclysm|290 → 140|war mnk whm pld geo → war mnk whm blm pld brd drg smn sch geo|—|False|
|Staff|Retribution|230 → 160|war mnk whm blm pld brd drg smn sch geo|retribution|True|
|Staff|Vidohunir|— → 180|blm → war mnk whm blm pld brd drg smn sch geo|vidohunir|True|
|Staff|Garland Of Bliss|— → 195|smn → war mnk whm blm pld brd drg smn sch geo|garland_of_bliss|True|
|Staff|Omniscience|— → 215|sch|omniscience|True|
|Staff|Myrkr|— → 235|blm smn sch → war mnk whm blm pld smn sch|myrkr|True|
|Staff|Gate Of Tartarus|— → 250|— → war mnk whm blm pld smn sch|—|True|
|Staff|Shattersoul|357 → 270|war mnk whm blm pld brd drg smn sch geo|shattersoul|True|
|Archery|Flaming Arrow|5|rng → war rdm thf rng sam nin|—|False|
|Archery|Piercing Arrow|40 → 15|rng → war rdm thf rng sam nin|—|False|
|Archery|Dulling Arrow|80 → 45|rng → war rdm thf rng sam nin|—|False|
|Archery|Sidewinder|175 → 70|rng → war rdm thf rng sam nin|—|False|
|Archery|Blast Arrow|200 → 100|rng → war rdm thf rng sam nin|—|True|
|Archery|Arching Arrow|225 → 130|rng → war rdm thf rng sam nin|—|True|
|Archery|Refulgent Arrow|290 → 155|rng → war rdm thf rng sam nin|—|False|
|Archery|Empyreal Arrow|250 → 185|rng → war rdm thf rng sam nin|empyreal_arrow|True|
|Archery|Namas Arrow|— → 215|— → war rdm thf rng sam nin|—|True|
|Archery|Apex Arrow|357 → 240|rng sam → war rdm thf rng sam nin|apex_arrow|True|
|Archery|Jishnus Radiance|— → 270|rng → war rdm thf rng sam nin|jishnus_radiance|True|
|Marksmanship|Hot Shot|5|rng cor → war thf drk rng nin cor|—|False|
|Marksmanship|Split Shot|40 → 15|rng cor → war thf drk rng nin cor|—|False|
|Marksmanship|Sniper Shot|80 → 40|rng cor → war thf drk rng nin cor|—|False|
|Marksmanship|Slug Shot|175 → 60|rng cor → war thf drk rng nin cor|—|False|
|Marksmanship|Blast Shot|200 → 85|rng → war thf drk rng nin cor|—|True|
|Marksmanship|Heavy Shot|225 → 110|rng → war thf drk rng nin cor|—|True|
|Marksmanship|Numbing Shot|290 → 130|rng cor → war thf drk rng nin cor|—|False|
|Marksmanship|Detonator|250 → 155|rng cor → war thf drk rng nin cor|detonator|True|
|Marksmanship|Trueflight|— → 175|rng → war thf drk rng nin cor|trueflight|True|
|Marksmanship|Leaden Salute|— → 200|cor → war thf drk rng nin cor|leaden_salute|True|
|Marksmanship|Coronach|— → 225|— → war thf drk rng nin cor|—|True|
|Marksmanship|Wildfire|— → 245|rng cor → war thf drk rng nin cor|wildfire|True|
|Marksmanship|Last Stand|357 → 270|thf rng cor → war thf drk rng nin cor|last_stand|True|


### Changed ranks


|Weapon|Job|Before|After|
|---|---|---|---|
|Hand To Hand|WAR|d|b_plus|
|Dagger|BRD|b_minus|a_plus|
|Dagger|WAR|b_minus|b_plus|
|Dagger|RDM|b|a|
|Dagger|COR|b_plus|a|
|Sword|WAR|b|a|
|Sword|RDM|b|a_plus|
|Sword|DRK|b_minus|a|
|Sword|NIN|c|b_plus|
|Sword|COR|b_minus|a|
|Great Sword|WAR|b_plus|a|
|Great Sword|DRK|a|a_plus|
|Great Sword|PLD|b|a|
|Axe|WAR|a|a_plus|
|Axe|DRK|b_minus|a|
|Great Axe|DRK|b_minus|a|
|Scythe|WAR|b_plus|a|
|Scythe|BST|b_minus|a|
|Polearm|WAR|b_minus|a|
|Polearm|SAM|b_minus|a|
|Club|PLD|a|a_plus|
|Club|WAR|b_minus|a|
|Club|MNK|c_plus|b_plus|
|Club|WHM|b_plus|a_plus|
|Club|GEO|b_plus|a_plus|
|Club|SMN|c_plus|b_plus|
|Club|BLU|b_minus|a|
|Staff|WAR|b|a|
|Staff|MNK|b|a|
|Staff|BLM|b_minus|a_plus|
|Staff|SMN|b|a_plus|
|Staff|SCH|c_plus|a_plus|
|Staff|WHM|c_plus|a|
|Staff|BRD|c_plus|b_plus|
|Archery|WAR|d|b_plus|
|Archery|RDM|d|b_plus|
|Archery|SAM|c_plus|a|
|Archery|THF|c_minus|b|
|Archery|NIN|e|b|
|Marksmanship|WAR|d|b_plus|
|Marksmanship|COR|b|a_plus|
|Marksmanship|THF|c_plus|a|
|Marksmanship|NIN|c|b_plus|
|Marksmanship|DRK|e|b|


## Reforged

### Design intent

The equipment philosophy is to make gear progression meaningful across the level-75 journey, including role-oriented survival and mana bonuses. For example, Hexed Haubert moves from level 99 to 75 and gains 16 HP and 3 VIT; Hexed Doublet gains 16 MP and 4 magic accuracy. Weapon damage and maximum hits are also changed by this module. Use the item CSV to compare individual weapons and armor rather than assuming every item receives the same bonuses.

**0.4.0** applies a verified SQL plan to equipment levels, weapon damage, maximum hits and player and companion modifiers. These affect tanking, attacks and sustain through equipped stats. There is no global change to hate rules. The public CSV omits client tooltip text. The [complete item comparison](mods/reforged/Equipment.csv) gives the name, jobs, level, role and individual stat deltas. The raw numeric export below is authoritative for each changed field. Haste uses hundredths of one percent. A missing old modifier means an insertion. Fisher’s Torque (10925) accepts starting level 81 or 75. The plan records the detected baseline for rollback.

Remove an older display package first, then the older gameplay package. Install gameplay before the optional display. Do not force a database mismatch. Restore the saved world if a manual database change prevents removal.


|Table|Changed fields|Affected items|
|---|---|---|
|item_equipment|3773|3773|
|item_weapon|600|600|
|item_mods|32739|13961|
|item_mods_pet|765|363|


[Every field before and after (CSV)](mods/reforged/Fields.csv). For companion modifiers the key is modifier ID / pet type.

## Native Display

### Design intent

The client should describe the gear the server actually uses. This optional local patch is cosmetic and does not grant stats; Reforged is the gameplay authority.

**0.4.0** is the English tooltip companion for Reforged. Original descriptions can still show stock values after server changes. The display updates local level and weapon damage fields, multi-hit text, unambiguous positive bonuses and additional modifier lines. Ambiguous bonuses use RF adds increments. Display alone grants no stats. The two reference files ROM/118/108.DAT and 109.DAT cover 4,911 and 5,794 changes. Up to 3,415 additional armor entries require a compatible local English table. See the Reforged CSV for values. [Install or restore the experimental local patch](mods/native-display/README.md). All 10,705 reconstructed test records matched the reference. Untouched full client files and live launcher behavior remain unverified.

## Hunts

### Design intent

The goal is to turn notorious monsters into a reason to explore Vana’diel rather than wait for timers. Field marks, bonus experience, Scylds, milestone rewards, trails and exchange items create a parallel adventure progression. Training pages and active camps reward staying engaged in a region. Native marks retain their own conditions; world-wide retirement and pending loot are important exceptions.

**0.5.6** requires a compatible Aether controller bridge and Atlas. Install them first. Disable Hunts before updating either add-on and reapply last. The installer checks stock Lua files, specific spawn data and menu anchors. It does not replace Echo. Open Journal → Hunts, use LB/RB to switch tabs, A to track or claim, X to open Atlas and Y for tab-specific actions including pending loot retry.

Stock hunts use a contract, fees, a report and a wait until Vana’diel midnight. The mod adds field eligibility, zeroes the next-hunt timer on reward, and pays 200 EXP per bounty point on a first clear or 100 on later eligible reports. Every tenth unique clear adds 5,000 EXP. Scylds stop at 1,000. Failed credits retry on opening Hunts. Bonus EXP attempts to include active squad members. Ordinary kill EXP and drops are separate.

**World-wide retirement matters.** Field marks can spawn without a contract. Retirement persists across characters, so repeat kills for other quests may be affected. The repeat EXP formula does not promise a respawn. Native marks retain their own spawn conditions. A nearby living player must receive the kill callback. Eligible field clears attempt one of each listed item, including alternatives. Rare duplicates are skipped and full inventories can leave pending deliveries. These item IDs are extra grants, not stock drop rates.


|ID|Mark|Grade|Zone|Level|Mode|Fee|Scylds|First EXP|Extra item IDs|
|---|---|---|---|---|---|---|---|---|---|
|147|Fungus Beetle|F|West Ronfaure|10-15|Field|0|5 → 10|2000|12371,894,846|
|148|Jaggedy-Eared Jack|F|West Ronfaure|9-10|Field|0|5 → 10|2000|856,4358,13112|
|149|Amanita|F|West Ronfaure|5-6|Field|0|5 → 10|2000|19043|
|150|Swamfisk|F|East Ronfaure|11-15|Field|0|5 → 10|2000|17594,868,4484|
|151|Bigmouth Billy|F|East Ronfaure|9-10|Field|0|5 → 10|2000|643,644,769,770,771,772,773,774,775,776|
|152|Rambukk|F|East Ronfaure|12-13|Field|0|5 → 10|2000|2851|
|153|Nihniknoovi|F|La Theine Plateau|14|Field|0|5 → 10|2000|15503|
|154|Tumbling Truffle|F|La Theine Plateau|19-20|Field|15 → 0|5 → 10|2000|4374,12485|
|155|Slumbering Samwell|F|La Theine Plateau|17-18|Field|15 → 0|5 → 10|2000|2832|
|156|Lumbering Lambert|E|La Theine Plateau|27-28|Field|0|10 → 20|4000|910,895,859|
|157|Panzer Percival|F|Jugner Forest|25-26|Field|0|5 → 10|2000|894,846,16714,889|
|158|Fraelissa|F|Jugner Forest|34-35|Field|0|5 → 10|2000|17211,701,700,702,703|
|159|Sappy Sycamore|E|Jugner Forest|41-42|Field|40 → 0|10 → 20|4000|16027|
|160|Supplespine Mujwuj|D|Jugner Forest|50|Field|40 → 0|15 → 30|6000|2847|
|161|Tottering Toby|E|Batallia Downs|27-28|Field|25 → 0|10 → 20|4000|953,13013,574|
|162|Skirling Liger|E|Batallia Downs|42-43|Field|40 → 0|10 → 20|4000|16014|
|163|Eyegouger|C|Batallia Downs|46|Field|0|20 → 40|8000|16021|
|164|Prankster Maverix|C|Batallia Downs|51-52|Field|0|20 → 40|8000|15945|
|165|Hercules Beetle|E|Carpenters Landing|34|Field|0|10 → 20|4000|894,15422,846|
|166|Mycophile|E|Carpenters Landing|35|Field|30 → 0|10 → 20|4000|14884|
|167|Orctrap|D|Carpenters Landing|37-38|Field|0|15 → 30|6000|1617,17792,15291|
|168|Tempest Tigon|E|Carpenters Landing|42-43|Field|0|10 → 20|4000|16026|
|169|Orcish Wallbreacher|F|Ghelsba Outpost|15-16|Field|0|5 → 10|2000|16701|
|170|Thousandarm Deshglesh|F|Ghelsba Outpost|11-13|Field|0|5 → 10|2000|16856,13227|
|171|Orcish Barricader|F|Ghelsba Outpost|17-18|Field|0|5 → 10|2000|12342|
|172|Hundredscar Hajwaj|F|Fort Ghelsba|12-13|Field|10 → 0|5 → 10|2000|13051,17412|
|173|Kegpaunch Doshgnosh|F|Fort Ghelsba|22-23|Field|0|5 → 10|2000|11529|
|174|Chariotbuster Byakzak|F|Fort Ghelsba|23-24|Field|0|5 → 10|2000|17708|
|175|Barbastelle|F|King Ranperres Tomb|15-17|Field|0|5 → 10|2000|17967|
|176|Ankou|F|King Ranperres Tomb|21-22|Field|0|5 → 10|2000|18604|
|177|Gwyllgi|E|King Ranperres Tomb|31-32|Field|0|10 → 20|4000|15940|
|178|Arioch|C|Bostaunieux Oubliette|56-62|Field|0|25 → 50|10000|1272,922,930|
|179|Shii|B|Bostaunieux Oubliette|70-71|Field|0|30 → 60|12000|16980,858,940|
|180|Manes|B|Bostaunieux Oubliette|72-73|Field|0|30 → 60|12000|1279|
|181|Donggu|D|Ordelles Caves|42-44|Field|40 → 0|15 → 30|6000|16022|
|182|Bombast|E|Ordelles Caves|42-44|Field|40 → 0|10 → 20|4000|16017|
|183|Agar Agar|C|Ordelles Caves|64-66|Field|0|20 → 40|8000|16030|
|184|Skull of Gluttony|C|The Eldieme Necropolis|60|Field|0|25 → 50|10000|801,16830|
|185|Skull of Greed|C|The Eldieme Necropolis|60|Field|0|25 → 50|10000|810,16831|
|186|Skull of Sloth|C|The Eldieme Necropolis|60|Field|0|25 → 50|10000|805,17136|
|187|Skull of Lust|C|The Eldieme Necropolis|60|Field|0|25 → 50|10000|797,16765|
|188|Skull of Pride|C|The Eldieme Necropolis|60|Field|0|25 → 50|10000|791,17522|
|189|Skull of Envy|C|The Eldieme Necropolis|60|Field|0|25 → 50|10000|784,16870|
|190|Skull of Wrath|C|The Eldieme Necropolis|60|Field|0|25 → 50|10000|803,16679|
|191|Cwn Cyrff|C|The Eldieme Necropolis|63|Field|0|25 → 50|10000|17709|
|192|Hawkeyed Dnatbat|E|Davoi|26-28|Field|25 → 0|10 → 20|4000|16755,17184|
|193|Tigerbane Bakdak|F|Davoi|31-32|Field|0|5 → 10|2000|4876,4877,4878,16673,16672|
|194|Steelbiter Gudrud|F|Davoi|33-34|Field|0|5 → 10|2000|16853,13615|
|195|Poisonhand Gnadgad|D|Davoi|39-40|Field|35 → 0|15 → 30|6000|12923,13728|
|196|Blubbery Bulge|C|Davoi|45-47|Field|0|20 → 40|8000|637|
|197|Stinging Sophie|F|North Gustaberg|9-10|Field|0|5 → 10|2000|912,16486,4370,846|
|198|Maighdean Uaine|F|North Gustaberg|11|Field|0|5 → 10|2000|14803|
|199|Bedrock Barry|F|North Gustaberg|11-12|Field|0|5 → 10|2000|2842|
|200|Leaping Lizzy|F|South Gustaberg|10-11|Field|0|5 → 10|2000|926,15351,852|
|201|Tococo|F|South Gustaberg|4-5|Field|0|5 → 10|2000|16296|
|202|Carnero|F|South Gustaberg|11-12|Field|10 → 0|5 → 10|2000|17811,882,505,4372,1898|
|203|Stray Mary|F|Konschtat Highlands|19-20|Field|0|5 → 10|2000|4527,505,4372,4378,17366,882|
|204|Ghillie Dhu|F|Konschtat Highlands|16-18|Field|0|5 → 10|2000|19160|
|205|Rampaging Ram|E|Konschtat Highlands|27-28|Field|0|10 → 20|4000|911,895,859|
|206|Highlander Lizard|E|Konschtat Highlands|27-28|Field|25 → 0|10 → 20|4000|2834|
|207|Metal Shears|F|Valkurm Dunes|22-23|Field|0|5 → 10|2000|2854|
|208|Golden Bat|E|Valkurm Dunes|26-27|Field|0|10 → 20|4000|922,13576,924|
|209|Valkurm Emperor|E|Valkurm Dunes|29-30|Field|0|10 → 20|4000|846,15224|
|210|Hippomaritimus|E|Valkurm Dunes|37-38|Field|0|10 → 20|4000|11339|
|211|Bloodpool Vorax|F|Pashhow Marshlands|24-25|Field|0|5 → 10|2000|924,13058,1125|
|212|Jolly Green|E|Pashhow Marshlands|27-28|Field|0|10 → 20|4000|959,13228,919,1237|
|213|Toxic Tamlyn|D|Pashhow Marshlands|44-45|Field|0|15 → 30|6000|2855|
|214|Ni'Zho Bladebender|D|Pashhow Marshlands|43-45|Field|40 → 0|15 → 30|6000|16032|
|215|Black Triple Stars|E|Rolanberry Fields|26-27|Field|0|10 → 20|4000|891|
|216|Drooling Daisy|D|Rolanberry Fields|39-40|Field|0|15 → 30|6000|920,13838|
|217|Ravenous Crawler|E|Rolanberry Fields|42-43|Field|0|10 → 20|4000|16020|
|218|Eldritch Edge|C|Rolanberry Fields|55|Field|0|20 → 40|8000|16037|
|219|Bu'Ghi Howlblade|F|Palborough Mines|12|Field|0|5 → 10|2000|12340,13071|
|220|Zi'Ghi Boneeater|F|Palborough Mines|15-16|Field|15 → 0|5 → 10|2000|12797,16934|
|221|Qu'Vho Deathhurler|F|Palborough Mines|17|Field|0|5 → 10|2000|15052|
|222|Be'Hya Hundredwall|F|Palborough Mines|23-24|Field|0|5 → 10|2000|2841|
|223|Teporingo|F|Dangruf Wadi|20|Field|0|5 → 10|2000|19045|
|224|Chocoboleech|F|Dangruf Wadi|24-25|Field|0|5 → 10|2000|18412|
|225|Geyser Lizard|E|Dangruf Wadi|28-30|Field|0|10 → 20|4000|12567,852,4362|
|226|Cargo Crab Colin|E|Korroloka Tunnel|34-37|Field|0|10 → 20|4000|4400,881,17650|
|227|Falcatus Aranei|E|Korroloka Tunnel|32|Field|0|10 → 20|4000|838,18040|
|228|Dame Blanche|D|Korroloka Tunnel|34-35|Field|0|15 → 30|6000|1280|
|229|Thoon|E|Korroloka Tunnel|42-43|Field|40 → 0|10 → 20|4000|16024|
|230|Smothered Schmidt|D|Gusgen Mines|36-38|Field|0|15 → 30|6000|825,940,529|
|231|Crushed Krause|D|Gusgen Mines|37-38|Field|0|15 → 30|6000|825,13508,940,529|
|232|Pulverized Pfeffer|D|Gusgen Mines|36-38|Field|0|15 → 30|6000|825,13509,940,529|
|233|Burned Bergmann|D|Gusgen Mines|36-38|Field|0|15 → 30|6000|825,13510,940,529|
|234|Wounded Wurfel|D|Gusgen Mines|36-38|Field|0|15 → 30|6000|825,13511,940,529|
|235|Asphyxiated Amsel|D|Gusgen Mines|36-38|Field|0|15 → 30|6000|825,13512,940,529|
|236|Demonic Tiphia|C|Crawlers Nest|60|Field|0|25 → 50|10000|18254,4508|
|237|Dynast Beetle|C|Crawlers Nest|56|Field|0|20 → 40|8000|15853|
|238|Aqrabuamelu|B|Crawlers Nest|72-75|Field|0|30 → 60|12000|2818,2817|
|239|Bi'Gho Headtaker|F|Beadeaux|25|Field|20 → 0|5 → 10|2000|17230,16720|
|240|Ge'Dha Evileye|E|Beadeaux|30|Field|0|10 → 20|4000|4744,4745,13073,13731|
|241|Da'Dha Hundredmask|E|Beadeaux|30|Field|25 → 0|10 → 20|4000|16754,16819|
|242|Zo'Khu Blackcloud|D|Beadeaux|36-38|Field|0|15 → 30|6000|13839,12343|
|243|Ga'Bhu Unvanquished|D|Beadeaux|47-48|Field|45 → 0|15 → 30|6000|16821,13841|
|244|Bugbear Strongman|D|Oldton Movalpolos|50|Field|45 → 0|15 → 30|6000|15369,14334,1624|
|245|Goblin Wolfman|C|Oldton Movalpolos|50|Field|0|20 → 40|8000|15506,507,508|
|246|Bugbear Muscleman|D|Oldton Movalpolos|52-53|Field|50 → 0|15 → 30|6000|2827|
|247|Swashstox Beadblinker|B|Newton Movalpolos|80|Field|75 → 0|35 → 70|14000|1781,15371,13172|
|248|Bugbear Matman|B|Newton Movalpolos|78|Field|75 → 0|35 → 70|14000|15349,1781,1650,1624|
|249|Sword Sorcerer Solisoq|B|Newton Movalpolos|83|Field|80 → 0|35 → 70|14000|2811,2819,2815|
|250|Tom Tit Tat|F|West Sarutabaruta|9-10|Field|0|5 → 10|2000|4368,834,16443,4369|
|251|Nunyenunc|F|West Sarutabaruta|12|Field|0|5 → 10|2000|18394|
|252|Numbing Norman|F|West Sarutabaruta|12-13|Field|0|5 → 10|2000|19305|
|253|Spiny Spipi|F|East Sarutabaruta|9-10|Field|0|5 → 10|2000|816,13607|
|254|Sharp-Eared Ropipi|F|East Sarutabaruta|10-11|Field|0|5 → 10|2000|15218|
|255|Duke Decapod|F|East Sarutabaruta|7-8|Field|0|5 → 10|2000|16185|
|256|Yara Ma Yha Who|F|Tahrongi Canyon|14|Field|10 → 0|5 → 10|2000|15546,953,572,573,575|
|257|Serpopard Ishtar|F|Tahrongi Canyon|19-20|Field|0|5 → 10|2000|893,4359,857,13086,938|
|258|Habrok|F|Tahrongi Canyon|16-18|Field|0|5 → 10|2000|11528|
|259|Herbage Hunter|E|Tahrongi Canyon|29|Field|0|10 → 20|4000|11493|
|260|Wake Warder Wanda|F|Buburimu Peninsula|22-23|Field|0|5 → 10|2000|18605|
|261|Buburimboo|E|Buburimu Peninsula|30-31|Field|0|10 → 20|4000|868,13057|
|262|Helldiver|E|Buburimu Peninsula|29-30|Field|0|10 → 20|4000|847,17281|
|263|Backoo|D|Buburimu Peninsula|37|Field|35 → 0|15 → 30|6000|2826|
|264|Serra|D|Bibiki Bay|44-46|Field|0|15 → 30|6000|15347,868,4484|
|265|Intulo|D|Bibiki Bay|46-47|Field|0|15 → 30|6000|14759,15372,1623|
|266|Shankha|D|Bibiki Bay|52-53|Field|0|15 → 30|6000|16187|
|267|Splacknuck|B|Bibiki Bay|69-70|Field|65 → 0|30 → 60|12000|16298|
|268|Daggerclaw Dracos|E|Meriphataud Mountains|27-28|Field|0|10 → 20|4000|853,16434|
|269|Patripatan|E|Meriphataud Mountains|27-30|Field|0|10 → 20|4000|19230|
|270|Chonchon|E|Meriphataud Mountains|42-43|Field|0|10 → 20|4000|15941|
|271|Naa Zeku the Unwaiting|C|Meriphataud Mountains|49|Field|45 → 0|20 → 40|8000|16018|
|272|Deadly Dodo|D|Sauromugue Champaign|39-40|Field|0|15 → 30|6000|4435,854,842,1014|
|273|Bashe|D|Sauromugue Champaign|54-55|Field|0|15 → 30|6000|16031|
|274|Thunderclaw Thuban|D|Sauromugue Champaign|47-48|Field|0|15 → 30|6000|16028|
|275|Blighting Brand|C|Sauromugue Champaign|54-55|Field|0|20 → 40|8000|16038|
|276|Sekhmet|D|Attohwa Chasm|52-53|Field|0|15 → 30|6000|16374|
|277|Ambusher Antlion|B|Attohwa Chasm|75-77|Field|0|30 → 60|12000|14467,1616|
|278|Citipati|B|Attohwa Chasm|67-70|Field|0|30 → 60|12000|15374,1614,18001|
|279|Sargas|B|Attohwa Chasm|77-78|Field|75 → 0|35 → 70|14000|2811,2812|
|280|Juu Duzu the Whirlwind|F|Giddeus|13|Field|0|5 → 10|2000|13052,17183|
|281|Hoo Mjuu the Torrent|F|Giddeus|16-17|Field|15 → 0|5 → 10|2000|12798,4746,17132|
|282|Vuu Puqu the Beguiler|F|Giddeus|21-22|Field|0|5 → 10|2000|4994,13072,13837|
|283|Quu Xijo the Illusory|F|Giddeus|24-25|Field|0|5 → 10|2000|2838|
|284|Canal Moocher|B|Toraimarai Canal|73-74|Field|0|30 → 60|12000|2817,2820|
|285|Konjac|B|Toraimarai Canal|78|Field|75 → 0|35 → 70|14000|2812,2813|
|286|Brazen Bones|B|Toraimarai Canal|82-83|Field|0|35 → 70|14000|16303|
|287|Nocuous Weapon|F|Inner Horutoto Ruins|25-27|Field|0|5 → 10|2000|19044|
|288|Maltha|F|Inner Horutoto Ruins|22-23|Field|0|5 → 10|2000|14464,637|
|289|Slendlix Spindlethumb|F|Inner Horutoto Ruins|33-34|Field|0|5 → 10|2000|11494|
|290|Desmodont|F|Outer Horutoto Ruins|26-27|Field|0|5 → 10|2000|11531|
|291|Ah Puch|E|Outer Horutoto Ruins|29-30|Field|0|10 → 20|4000|18610|
|292|Legalox Heftyhind|E|Outer Horutoto Ruins|32-33|Field|0|10 → 20|4000|2846|
|293|Trembler Tabitha|D|Maze of Shakhrami|55|Field|0|15 → 30|6000|2848|
|294|Lesath|E|Maze of Shakhrami|43-44|Field|0|10 → 20|4000|16015|
|295|Gloombound Lurker|D|Maze of Shakhrami|47-48|Field|0|15 → 30|6000|2844|
|296|Hellion|C|Labyrinth of Onzozo|66|Field|60 → 0|25 → 50|10000|18041,849,940|
|297|Peg Powler|C|Labyrinth of Onzozo|61-62|Field|0|25 → 50|10000|16728,4484,792|
|298|Soulstealer Skullnix|B|Labyrinth of Onzozo|69-72|Field|0|30 → 60|12000|510,511,748,17982|
|299|Narasimha|B|Labyrinth of Onzozo|75-77|Field|75 → 0|30 → 60|12000|1163,1293,1123|
|300|Hazmat|C|Garlaige Citadel|57-58|Field|0|25 → 50|10000|11404|
|301|Hovering Hotpot|C|Garlaige Citadel|58-60|Field|0|25 → 50|10000|19121|
|302|Frogamander|C|Garlaige Citadel|72-73|Field|0|25 → 50|10000|15944|
|303|Moo Ouzi the Swiftblade|E|Castle Oztroja|30|Field|25 → 0|10 → 20|4000|16935,16936|
|304|Saa Doyi the Fervid|E|Castle Oztroja|37-39|Field|0|10 → 20|4000|2857|
|305|Yaa Haqa the Profane|D|Castle Oztroja|43|Field|40 → 0|15 → 30|6000|13730,13732|
|306|Lii Jixa the Somnolist|E|Castle Oztroja|43|Field|40 → 0|10 → 20|4000|18607|
|307|Trickster Kinetix|E|Qufim Island|35-36|Field|0|10 → 20|4000|16657|
|308|Slippery Sucker|D|Qufim Island|41-42|Field|0|15 → 30|6000|16023|
|309|Qoofim|D|Qufim Island|47-48|Field|0|15 → 30|6000|16033|
|310|Atkorkamuy|C|Qufim Island|73-74|Field|0|25 → 50|10000|2813,2816|
|311|Kirata|D|Beaucedine Glacier|41|Field|0|15 → 30|6000|884,18359,861|
|312|Gargantua|D|Beaucedine Glacier|47-48|Field|0|15 → 30|6000|644,13115,955|
|313|Calcabrina|C|Beaucedine Glacier|52-55|Field|0|20 → 40|8000|2853|
|314|Humbaba|C|Beaucedine Glacier|62|Field|60 → 0|25 → 50|10000|2829|
|315|Shadow Eye|D|Xarcabard|48-49|Field|0|15 → 30|6000|921,13114,935|
|316|Duke Focalor|D|Xarcabard|51-52|Field|0|15 → 30|6000|2852|
|317|Timeworn Warrior|C|Xarcabard|57-58|Field|0|25 → 50|10000|19238|
|318|Barbaric Weapon|B|Xarcabard|73-74|Field|0|30 → 60|12000|15056|
|319|Bonnacon|C|Uleguerand Range|69|Field|0|25 → 50|10000|5152,1628,18052,15323|
|320|Frost Flambeau|C|Uleguerand Range|72-74|Field|70 → 0|25 → 50|10000|2819,2820|
|321|Skvader|B|Uleguerand Range|77-78|Field|75 → 0|35 → 70|14000|2820,2821|
|322|Magnotaur|A|Uleguerand Range|83|Field|0|40 → 80|16000|18770|
|323|Elusive Edwin|D|The Sanctuary of ZiTah|46-47|Field|0|15 → 30|6000|16019|
|324|Keeper of Halidom|C|The Sanctuary of ZiTah|56-58|Field|0|20 → 40|8000|919,1237,16990|
|325|Bastet|C|The Sanctuary of ZiTah|62|Field|0|25 → 50|10000|2830|
|326|Huwasi|C|The Sanctuary of ZiTah|64-65|Field|0|25 → 50|10000|2840|
|327|Nightmare Vase|C|RoMaeve|70-73|Field|0|25 → 50|10000|954,914,942,16913|
|328|Rogue Receptacle|B|RoMaeve|67-68|Field|0|30 → 60|12000|11533|
|329|Martinet|C|RoMaeve|72-74|Field|0|25 → 50|10000|2817,2812|
|330|Nargun|B|RoMaeve|77-79|Field|75 → 0|35 → 70|14000|2817,2815|
|331|Enkelados|D|Upper Delkfutts Tower|40|Field|35 → 0|15 → 30|6000|497,12292,499,14020|
|332|Ixtab|C|Upper Delkfutts Tower|71|Field|0|25 → 50|10000|940,1281|
|333|Autarch|B|Upper Delkfutts Tower|83-85|Field|85 → 0|35 → 70|14000|18507|
|334|Eurytos|E|Middle Delkfutts Tower|32|Field|0|10 → 20|4000|497,499,14018,12290|
|335|Polybotes|E|Middle Delkfutts Tower|34|Field|0|10 → 20|4000|497,499,14018,12290|
|336|Rhoitos|E|Middle Delkfutts Tower|34|Field|0|10 → 20|4000|497,499,14018,12290|
|337|Ophion|E|Middle Delkfutts Tower|34|Field|0|10 → 20|4000|497,499,14018,12290|
|338|Rhoikos|E|Middle Delkfutts Tower|34|Field|0|10 → 20|4000|497,499,14018,12290|
|339|Ogygos|E|Middle Delkfutts Tower|35|Field|0|10 → 20|4000|497,12292,499,14019|
|340|Epialtes|E|Lower Delkfutts Tower|32|Field|0|10 → 20|4000|497,499,14018,12290|
|341|Hippolytos|E|Lower Delkfutts Tower|32|Field|0|10 → 20|4000|497,499,14018,12290|
|342|Eurymedon|E|Lower Delkfutts Tower|32|Field|30 → 0|10 → 20|4000|497,499,14018,12290|
|343|Tyrant|E|Lower Delkfutts Tower|40-42|Field|40 → 0|10 → 20|4000|2845|
|344|Hyakume|D|Ranguemont Pass|43|Field|0|15 → 30|6000|—|
|345|Mucoid Mass|D|Ranguemont Pass|45-48|Field|0|15 → 30|6000|16186|
|346|Gloom Eye|B|Ranguemont Pass|73-74|Field|0|30 → 60|12000|16300|
|347|Mind Hoarder|C|FeiYin|61-62|Field|0|20 → 40|8000|16299|
|348|Jenglot|C|FeiYin|73|Field|0|25 → 50|10000|2821,2822|
|349|Sluagh|B|FeiYin|77|Field|75 → 0|35 → 70|14000|2856|
|350|Marquis Naberius|C|Castle Zvahl Baileys|63-64|Field|0|20 → 40|8000|2831|
|351|Likho|C|Castle Zvahl Baileys|67-68|Field|0|25 → 50|10000|2849|
|352|Marquis Sabnock|B|Castle Zvahl Baileys|73-75|Field|70 → 0|30 → 60|12000|19239|
|353|Baronet Romwe|C|Castle Zvahl Keep|68|Field|0|25 → 50|10000|902,16711,886|
|354|Baron Vapula|C|Castle Zvahl Keep|68|Field|0|25 → 50|10000|902,4803,886,4794|
|355|Count Bifrons|C|Castle Zvahl Keep|68|Field|0|25 → 50|10000|902,16792,886,4875|
|356|Viscount Morax|C|Castle Zvahl Keep|68|Field|65 → 0|25 → 50|10000|886,902,4903|
|357|Ellyllon|C|The Boyahda Tree|65-66|Field|0|25 → 50|10000|4374,13913,4386,4449|
|358|Aquarius|C|The Boyahda Tree|69-71|Field|0|25 → 50|10000|881,4400,17925|
|359|Unut|B|The Boyahda Tree|69-71|Field|0|30 → 60|12000|856,14287|
|360|Leshonki|B|The Boyahda Tree|79-81|Field|75 → 0|35 → 70|14000|574,1263,1236,953|
|361|Koropokkur|E|Yuhtunga Jungle|36-37|Field|0|10 → 20|4000|11338|
|362|Mischievous Micholas|D|Yuhtunga Jungle|53-55|Field|0|15 → 30|6000|4468,17296,17618,4432,4596,4412|
|363|Bayawak|C|Yuhtunga Jungle|67-70|Field|0|25 → 50|10000|19237|
|364|Pyuu the Spatemaker|B|Yuhtunga Jungle|73-74|Field|0|30 → 60|12000|2850|
|365|Powderer Penny|D|Yhoator Jungle|49|Field|45 → 0|15 → 30|6000|16016|
|366|Edacious Opo-opo|C|Yhoator Jungle|55|Field|0|20 → 40|8000|4468,14465|
|367|Acolnahuacatl|C|Yhoator Jungle|67-68|Field|0|25 → 50|10000|11534|
|368|Hoar-knuckled Rimberry|B|Yhoator Jungle|73|Field|0|30 → 60|12000|16034|
|369|Namtar|D|Sea Serpent Grotto|39-41|Field|0|15 → 30|6000|880,1273,940|
|370|Wuur the Sandcomber|D|Sea Serpent Grotto|42-44|Field|0|15 → 30|6000|18137,624,5792,4443,5793|
|371|Masan|C|Sea Serpent Grotto|39|Field|0|20 → 40|8000|1271,924,930|
|372|Fyuu the Seabellow|C|Sea Serpent Grotto|48|Field|45 → 0|20 → 40|8000|14286,624,5792,4443,5793|
|373|Qull the Shellbuster|C|Sea Serpent Grotto|49-51|Field|45 → 0|20 → 40|8000|17503,624,5792,4443,5793|
|374|Seww the Squidlimbed|D|Sea Serpent Grotto|48-49|Field|45 → 0|15 → 30|6000|1483|
|375|Pahh the Gullcaller|C|Sea Serpent Grotto|56-58|Field|0|25 → 50|10000|16882,624,5792,4443,5793|
|376|Sea Hog|C|Sea Serpent Grotto|62-63|Field|0|20 → 40|8000|1274,4484|
|377|Yarr the Pearleyed|C|Sea Serpent Grotto|64-66|Field|0|20 → 40|8000|624,4443,5792,4484,5793,4613,4750,4719,4741,4618|
|378|Voll the Sharkfinned|C|Sea Serpent Grotto|64-66|Field|0|20 → 40|8000|13875,624,5792,4443,4484|
|379|Denn the Orcavoiced|C|Sea Serpent Grotto|64-65|Field|0|20 → 40|8000|4484,624,5792,4443,5793,4981,5073,5005,5000,5039,5040,5041,5042,5043,5044,5045|
|380|Mouu the Waverider|C|Sea Serpent Grotto|64-66|Field|60 → 0|20 → 40|8000|16883,624,5792,4443,4484,5793|
|381|Worr the Clawfisted|C|Sea Serpent Grotto|60-61|Field|0|25 → 50|10000|17504,624,5792,4443,5793|
|382|Zuug the Shoreleaper|B|Sea Serpent Grotto|70|Field|0|30 → 60|12000|16884,624,5792,4443,5793|
|383|Manipulator|C|Temple of Uggalepih|59-61|Field|0|25 → 50|10000|12378,1165,914|
|384|Flauros|C|Temple of Uggalepih|59-61|Field|0|20 → 40|8000|1282,1591,4377,863,927|
|385|Death from Above|C|Temple of Uggalepih|57-59|Field|0|25 → 50|10000|17980,4370,4508|
|386|Habetrot|C|Temple of Uggalepih|57-59|Field|0|25 → 50|10000|1295|
|387|Beryl-footed Molberry|C|Temple of Uggalepih|61-63|Field|0|25 → 50|10000|1119,1162,16899,1443|
|388|Sozu Sarberry|C|Temple of Uggalepih|66|Field|0|20 → 40|8000|1119,1162,17303,4962,4953,4956,1443,16924|
|389|Sozu Terberry|C|Temple of Uggalepih|65|Field|0|20 → 40|8000|—|
|390|Sozu Rogberry|C|Temple of Uggalepih|65-66|Field|0|25 → 50|10000|1119,1162,16480,1443|
|391|Sacrificial Goblet|B|Temple of Uggalepih|66-68|Field|0|30 → 60|12000|12381,954,914|
|392|Crimson-toothed Pawberry|B|Temple of Uggalepih|70-71|Field|0|30 → 60|12000|1119,1162,1443,4902,14062|
|393|Sozu Bliberry|C|Den of Rancor|65-66|Field|0|20 → 40|8000|1119,1162,4809,4780,1443|
|394|Friar Rush|B|Den of Rancor|70|Field|65 → 0|30 → 60|12000|18139,928,17316|
|395|Celeste-eyed Tozberry|B|Den of Rancor|67-69|Field|0|30 → 60|12000|16912,1119,1162,1443|
|396|Tawny-fingered Mugberry|B|Den of Rancor|70-72|Field|0|30 → 60|12000|1119,1162,13147,1443|
|397|Bistre-hearted Malberry|B|Den of Rancor|71-73|Field|0|30 → 60|12000|1119,1162,17455,4809,4780,4808,4779,4822|
|398|Ogama|B|Den of Rancor|80-82|Field|0|35 → 70|14000|16911,849,940|
|399|Foreseer Oramix|B|Ifrits Cauldron|69-72|Field|0|30 → 60|12000|17563,511,510,4719,4613,4618,4741|
|400|Tyrannic Tunnok|B|Ifrits Cauldron|74-76|Field|0|30 → 60|12000|17927,897,896,901|
|401|Lindwurm|B|Ifrits Cauldron|74-76|Field|0|30 → 60|12000|1277,17983,853|
|402|Vouivre|B|Ifrits Cauldron|79-81|Field|0|35 → 70|14000|16885,1124,1122,866|
|403|Tarasque|B|Ifrits Cauldron|72-74|Field|75 → 0|35 → 70|14000|18042,1276|
|404|Tegmine|C|Cape Teriggan|71-72|Field|0|25 → 50|10000|2814,2813|
|405|Frostmane|B|Cape Teriggan|80|Field|75 → 0|30 → 60|12000|1116,1163,1123,16944|
|406|Zmey Gorynych|B|Cape Teriggan|78|Field|0|35 → 70|14000|2811,2813|
|407|Killer Jonny|A|Cape Teriggan|85|Field|80 → 0|40 → 80|16000|17969|
|408|Dune Widow|D|Eastern Altepa Desert|45-47|Field|40 → 0|15 → 30|6000|838,13137|
|409|Nandi|D|Eastern Altepa Desert|48-49|Field|45 → 0|15 → 30|6000|16025|
|410|Donnergugi|F|Eastern Altepa Desert|60|Field|0|5 → 10|2000|2833|
|411|Sabotender Corrido|C|Eastern Altepa Desert|72-73|Field|0|25 → 50|10000|2818,2816|
|412|Cactuar Cantautor|C|Western Altepa Desert|55-59|Field|0|20 → 40|8000|916,1236,14128|
|413|Dahu|C|Western Altepa Desert|57|Field|0|25 → 50|10000|2835|
|414|Picolaton|C|Western Altepa Desert|61-64|Field|0|25 → 50|10000|11343|
|415|Calchas|B|Western Altepa Desert|74-75|Field|70 → 0|30 → 60|12000|19278|
|416|Cancer|C|Kuftal Tunnel|65|Field|0|25 → 50|10000|4400,936,16945,881|
|417|Sabotender Mariachi|B|Kuftal Tunnel|68-70|Field|0|30 → 60|12000|916,17981,1236,1592|
|418|Amemet|C|Kuftal Tunnel|65-66|Field|0|25 → 50|10000|1275|
|419|Yowie|C|Kuftal Tunnel|69-71|Field|0|25 → 50|10000|1296,853|
|420|Arachne|C|Kuftal Tunnel|67-69|Field|0|25 → 50|10000|1270|
|421|Bloodthirster Madkix|B|Kuftal Tunnel|70-72|Field|0|30 → 60|12000|507,508,748,17926|
|422|Pelican|A|Kuftal Tunnel|80-81|Field|0|40 → 80|16000|12382,4435,854|
|423|Goblinsavior Heronox|C|Gustav Tunnel|51-52|Field|0|20 → 40|8000|507,508,748,16727|
|424|Taxim|B|Gustav Tunnel|78-80|Field|75 → 0|35 → 70|14000|880,17564,4788,4789,4759,4760,4814|
|425|Baobhan Sith|B|Gustav Tunnel|79-81|Field|75 → 0|30 → 60|12000|1281|
|426|Centurio X-I|C|Quicksand Caves|56-58|Field|55 → 0|25 → 50|10000|1121,643,13803,4769,644,4798,4799,645,4770,4818,646|
|427|Sagittarius X-XIII|C|Quicksand Caves|55-57|Field|55 → 0|25 → 50|10000|1121,17199,643,644,645,646|
|428|Diamond Daig|B|Quicksand Caves|70|Field|0|30 → 60|12000|14063,889,894,846|
|429|Antican Magister|C|Quicksand Caves|65-66|Field|0|20 → 40|8000|16686,644,1118|
|430|Antican Proconsul|C|Quicksand Caves|65|Field|0|20 → 40|8000|644,4770,4799|
|431|Antican Praefectus|C|Quicksand Caves|65|Field|0|20 → 40|8000|16604,644,1118|
|432|Antican Tribunus|C|Quicksand Caves|65|Field|0|20 → 40|8000|644,1121,17191|
|433|Sabotender Bailarin|C|Quicksand Caves|59-61|Field|0|20 → 40|8000|18138,1592|
|434|Tribunus VII-I|C|Quicksand Caves|60-62|Field|0|25 → 50|10000|1118,17924,643,644,645,646|
|435|Nussknacker|B|Quicksand Caves|60-61|Field|0|30 → 60|12000|926,14064,852,4362|
|436|Triarius X-XV|B|Quicksand Caves|72-74|Field|0|30 → 60|12000|1118,16734,643,644,645,646|
|437|Proconsul XII|C|Quicksand Caves|70-72|Field|0|25 → 50|10000|1118,643,644,645,646,17651|
|438|Sabotender Bailarina|A|Quicksand Caves|80-81|Field|75 → 0|40 → 80|16000|14168,1592,1236,916|
|439|Megalobugard|D|Lufaise Meadows|50|Field|0|15 → 30|6000|15324,14659,1640,1718|
|440|Yal-un Eke|C|Lufaise Meadows|52|Field|0|20 → 40|8000|—|
|441|Sengann|C|Lufaise Meadows|58|Field|55 → 0|20 → 40|8000|—|
|442|Flockbock|A|Lufaise Meadows|83|Field|80 → 0|40 → 80|16000|2836|
|443|Odqan|D|Misareaux Coast|49-51|Field|0|15 → 30|6000|1667,14658,1630,15373|
|444|Goaftrap|D|Misareaux Coast|50-51|Field|0|15 → 30|6000|16035|
|445|Ziphius|C|Misareaux Coast|55|Field|0|20 → 40|8000|14807|
|446|Okyupete|C|Misareaux Coast|57-60|Field|0|25 → 50|10000|16297|
|447|Zoraal Ja's Pkuucha|C|Wajaom Woodlands|75|Field|0|25 → 50|10000|15979,17953|
|448|Jaded Jody|B|Wajaom Woodlands|80|Field|0|35 → 70|14000|18741,15613,2307|
|449|Chelicerata|B|Wajaom Woodlands|78|Field|75 → 0|35 → 70|14000|2815,2816|
|450|Gharial|B|Wajaom Woodlands|82-83|Field|0|35 → 70|14000|17971|
|451|Harvestman|C|Bhaflau Thickets|72-73|Field|0|25 → 50|10000|2814,2811|
|452|Emergent Elm|B|Bhaflau Thickets|77-78|Field|75 → 0|35 → 70|14000|18386,15701|
|453|Nis Puk|B|Bhaflau Thickets|77|Field|75 → 0|35 → 70|14000|15946|
|454|Mahishasura|A|Bhaflau Thickets|80|Field|75 → 0|40 → 80|16000|19235|
|455|Energetic Eruca|B|Mount Zhayolm|80|Field|75 → 0|35 → 70|14000|18584,14947|
|456|Chary Apkallu|A|Mount Zhayolm|77-78|Field|75 → 0|40 → 80|16000|2815,2818|
|457|Ignamoth|A|Mount Zhayolm|84|Field|80 → 0|40 → 80|16000|19232|
|458|Fahrafahr the Bloodied|B|Mount Zhayolm|80|Field|85 → 0|35 → 70|14000|18872|
|459|Venomfang|B|Mamook|78|Field|75 → 0|35 → 70|14000|—|
|460|Zizzy Zillah|B|Mamook|83|Field|80 → 0|35 → 70|14000|18437,14945|
|461|Firedance Magmaal Ja|A|Mamook|80-82|Field|85 → 0|40 → 80|16000|19234|
|462|Lizardtrap|C|Aydeewa Subterrane|71-72|Field|0|25 → 50|10000|11496|
|463|Crystal Eater|B|Aydeewa Subterrane|75|Field|0|30 → 60|12000|15978,16072|
|464|Bluestreak Gyugyuroon|B|Aydeewa Subterrane|80|Field|75 → 0|30 → 60|12000|15531,18706|
|465|Copper Borer|B|Halvung|82|Field|80 → 0|35 → 70|14000|11536|
|466|Big Bomb|A|Halvung|83|Field|80 → 0|40 → 80|16000|17471,18707|
|467|Flammeri|A|Halvung|79-80|Field|85 → 0|40 → 80|16000|—|
|468|Peallaidh|C|Caedarva Mire|75|Field|0|25 → 50|10000|14946|
|469|Zikko|B|Caedarva Mire|80|Field|75 → 0|35 → 70|14000|15896,18390|
|470|Aynu-kaysey|B|Caedarva Mire|82-83|Field|80 → 0|35 → 70|14000|19123|
|471|Vidhuwa the Wrathborn|A|Caedarva Mire||Native|85 → 0|40 → 80|16000|—|
|472|Bloody Bones|B|Arrapago Reef|83|Field|80 → 0|35 → 70|14000|15529,18066|
|473|Amikiri|A|Gustav Tunnel|80-82|Field|80 → 0|40 → 80|16000|897,896,16968,901|
|474|Euryale|A|Arrapago Reef|87|Field|85 → 0|40 → 80|16000|19125|
|475|Ungur|A|Gustav Tunnel|81-83|Field|80 → 0|40 → 80|16000|18141,1124,1122,866|
|476|Boompadu|B|Alzadaal Undersea Ruins|82|Field|80 → 0|35 → 70|14000|16375|
|477|Cookieduster Lipiroon|A|Alzadaal Undersea Ruins|80-82|Field|85 → 0|40 → 80|16000|19233|
|478|Oupire|A|Alzadaal Undersea Ruins|85|Field|100 → 0|45 → 90|18000|2810,2825,646,739,19280|
|479|Skogs Fru|D|East Ronfaure [S]|60-65|Field|0|15 → 30|6000|15817,2506|
|480|Myradrosh|D|East Ronfaure [S]|53|Field|0|15 → 30|6000|11342|
|481|Goblintrap|C|East Ronfaure [S]|60|Field|0|20 → 40|8000|16036|
|482|Melusine|C|East Ronfaure [S]|73|Field|0|25 → 50|10000|2808,2809|
|483|Boll Weevil|C|Jugner Forest [S]|56-57|Field|0|20 → 40|8000|15852|
|484|Drumskull Zogdregg|B|Jugner Forest [S]|83-85|Field|80 → 0|35 → 70|14000|2822,2820|
|485|Vulkodlac|A|Jugner Forest [S]|74-78|Field|80 → 0|40 → 80|16000|2521,15915|
|486|Voirloup|A|Jugner Forest [S]|89|Field|85 → 0|40 → 80|16000|18771|
|487|Warabouc|C|Vunkerl Inlet [S]|72-73|Field|0|25 → 50|10000|2812,2820|
|488|Big Bang|B|Vunkerl Inlet [S]|75|Field|75 → 0|35 → 70|14000|2814|
|489|Pallas|B|Upper Delkfutts Tower, Vunkerl Inlet [S]|72-83|Field|80 → 0|35 → 70|14000|497,12292,499,14021,16173|
|490|Judgmental Julika|B|Vunkerl Inlet [S]|82|Field|80 → 0|35 → 70|14000|19124|
|491|La Velue|D|Batallia Downs [S]|62-67|Field|0|15 → 30|6000|18445|
|492|Chaneque|C|Batallia Downs [S]|56-57|Field|0|20 → 40|8000|18767|
|493|Habergoass|C|Batallia Downs [S]|64|Field|0|25 → 50|10000|11405|
|494|Burlibix Brawnback|B|Batallia Downs [S]|75|Field|0|30 → 60|12000|15854|
|495|Laelaps|B|The Eldieme Necropolis [S]|78|Field|75 → 0|35 → 70|14000|2813,2821|
|496|Tethra|A|The Eldieme Necropolis [S]|80|Field|100 → 0|45 → 90|18000|2858,2275,747,2859,18617,16302|
|497|Ethniu|A|The Eldieme Necropolis [S]|80|Field|100 → 0|45 → 90|18000|2858,2275,747,2859,19128,16376|
|498|Gloomanita|D|North Gustaberg [S]|42-53|Field|0|15 → 30|6000|17959,5680|
|499|Olgoi-Khorkhoi|D|North Gustaberg [S]|53-54|Field|0|15 → 30|6000|18768|
|500|Ankabut|C|North Gustaberg [S]|50-53|Field|0|20 → 40|8000|19277|
|501|Peaseblossom|C|North Gustaberg [S]|74|Field|0|25 → 50|10000|2808,2809|
|502|Sarcopsylla|C|Grauberg [S]|72|Field|70 → 0|25 → 50|10000|11408|
|503|Scitalis|B|Grauberg [S]|83|Field|80 → 0|35 → 70|14000|16150,1124,1122|
|504|Kotan-kor Kamuy|B|Grauberg [S]|80|Field|80 → 0|35 → 70|14000|17854|
|505|Vasiliceratops|A|Grauberg [S]|88-89|Field|85 → 0|40 → 80|16000|18508|
|506|Croque-mitaine|B|Pashhow Marshlands [S]|78|Field|0|35 → 70|14000|—|
|507|Kinepikwa|B|Pashhow Marshlands [S]|57-79|Field|75 → 0|35 → 70|14000|16238,2523,2524|
|508|Sugaar|B|Pashhow Marshlands [S]|83|Field|80 → 0|35 → 70|14000|11409|
|509|Nommo|A|Pashhow Marshlands [S]|88|Field|85 → 0|40 → 80|16000|19306|
|510|Lamina|C|Rolanberry Fields [S]|57-58|Field|0|20 → 40|8000|15851|
|511|Dyinyinga|C|Rolanberry Fields [S]|65-68|Field|0|20 → 40|8000|15759,2509|
|512|Erle|C|Rolanberry Fields [S]|62|Field|0|25 → 50|10000|19122|
|513|Delicieuse Delphine|B|Rolanberry Fields [S]|72-73|Field|0|30 → 60|12000|11406|
|514|Abatwa|B|Crawlers Nest [S]|78-81|Field|75 → 0|35 → 70|14000|2818,2822|
|515|Morille Mortelle|B|Crawlers Nest [S]|82-83|Field|80 → 0|35 → 70|14000|11497|
|516|Lugh|A|Crawlers Nest [S]|80-82|Field|100 → 0|45 → 90|18000|2858,2275,747,2859,17767,11410|
|517|Jeduah|F|West Sarutabaruta [S]|17-18|Field|0|5 → 10|2000|17750,2507|
|518|Belladonna|D|West Sarutabaruta [S]|53-54|Field|0|15 → 30|6000|15943|
|519|Ramponneau|C|West Sarutabaruta [S]|47-54|Field|0|20 → 40|8000|15942|
|520|Tiffenotte|C|West Sarutabaruta [S]|72|Field|0|25 → 50|10000|2808,2809|
|521|Emela-ntouka|D|Fort Karugo-Narugo [S]|52|Field|0|15 → 30|6000|19120|
|522|Ratatoskr|C|Fort Karugo-Narugo [S]|55-58|Field|0|25 → 50|10000|2837|
|523|Kirtimukha|C|Fort Karugo-Narugo [S]|65|Field|0|20 → 40|8000|18428,2513,2514|
|524|Demoiselle Desolee|B|Fort Karugo-Narugo [S]|83-84|Field|80 → 0|35 → 70|14000|2814|
|525|Muq Shabeel|C|Meriphataud Mountains [S]|72|Field|0|25 → 50|10000|2819,2821|
|526|Bloodlapper|B|Meriphataud Mountains [S]|80|Field|75 → 0|35 → 70|14000|2522,15013|
|527|Hemodrosophila|B|Meriphataud Mountains [S]||Field|80 → 0|35 → 70|14000|18608|
|528|Centipedal Centruroides|A|Meriphataud Mountains [S]|81-83|Field|85 → 0|40 → 80|16000|17970|
|529|Balam-Quitz|D|Sauromugue Champaign [S]|69-75|Field|0|15 → 30|6000|16237,2512,5667|
|530|Hyakinthos|C|Sauromugue Champaign [S]|58-59|Field|0|20 → 40|8000|15850|
|531|Herensugue|C|Sauromugue Champaign [S]|63-64|Field|0|25 → 50|10000|2828|
|532|Coquecigrue|B|Sauromugue Champaign [S]|68|Field|0|30 → 60|12000|2839|
|533|Citadel Pipistrelles|B|Garlaige Citadel [S]|77|Field|75 → 0|35 → 70|14000|2818,2814|
|534|Buarainech|A|Garlaige Citadel [S]|80-81|Field|100 → 0|45 → 90|18000|2858,2275,747,2859,19307,11411|
|535|Elatha|A|Garlaige Citadel [S]|80-81|Field|100 → 0|45 → 90|18000|2858,2275,747,2859,19162,15057|
|536|Came-cruse|B|Beaucedine Glacier [S]|82|Field|80 → 0|35 → 70|14000|2819,2822|
|537|Becut|B|Beaucedine Glacier [S]||Native|80 → 0|35 → 70|14000|—|
|538|Grand'Goule|A|Beaucedine Glacier [S]|83|Field|85 → 0|40 → 80|16000|18453|
|539|Scylla|A|Beaucedine Glacier [S]|85|Field|100 → 0|45 → 90|18000|2810,2755,2824,1311,1312,19126|
|540|Tikbalang|B|Xarcabard [S]|83|Field|80 → 0|35 → 70|14000|18609|
|541|Prince Orobas|A|Xarcabard [S]|87|Field|85 → 0|40 → 80|16000|19161|
|542|Graoully|A|Xarcabard [S]|90|Field|85 → 0|40 → 80|16000|17766|
|543|Zirnitra|A|Xarcabard [S]|85|Field|100 → 0|45 → 90|18000|2810,2750,2823,647,19236|
|544|Krabkatoa|S|East Ronfaure, East Ronfaure [S], Jugner Forest, Jugner Forest [S]|85-90|Native|125 → 0|50 → 100|20000|2884,11632,11502,2879,703,700,887,702,737,644,902,745,866,653,746,895,645,738,654,4172,823,1132,4174,859,4173,830,4175,1262,1258,1255,1256,1261,1259,1260,1257,1116,942,844,1465,1122|
|545|Yacumama|A|East Ronfaure, East Ronfaure [S], Jugner Forest, Jugner Forest [S]|82|Native|0|40 → 80|16000|11586|
|546|Capricornus|A|East Ronfaure, East Ronfaure [S], Jugner Forest, Jugner Forest [S]|82|Native|0|40 → 80|16000|15954|
|547|Blobdingnag|S|North Gustaberg, North Gustaberg [S], Pashhow Marshlands, Pashhow Marshlands [S]|85|Native|125 → 0|50 → 100|20000|2882,11631,11585,2876,703,700,887,702,737,644,902,745,866,653,746,895,645,738,654,4172,823,1132,4174,859,4173,830,4175,1262,1258,1255,1256,1261,1259,1260,1257,1116,942,844,1465,1122|
|548|Shoggoth|A|North Gustaberg, North Gustaberg [S], Pashhow Marshlands, Pashhow Marshlands [S]|82|Native|0|40 → 80|16000|19245|
|549|Lamprey Lord|A|North Gustaberg, North Gustaberg [S], Pashhow Marshlands, Pashhow Marshlands [S]|82|Native|0|40 → 80|16000|16054|
|550|Orcus|S|Meriphataud Mountains, Meriphataud Mountains [S], West Sarutabaruta, West Sarutabaruta [S]|85|Native|125 → 0|50 → 100|20000|2885,11630,15948,2880,703,700,887,702,737,644,902,745,866,653,746,895,645,738,654,4172,823,1132,4174,859,4173,830,4175,1262,1258,1255,1256,1261,1259,1260,1257,1116,942,844,1465,1122|
|551|Jyeshtha|A|Meriphataud Mountains, Meriphataud Mountains [S], West Sarutabaruta, West Sarutabaruta [S]|82|Native|0|40 → 80|16000|15955|
|552|Farruca Fly|A|Meriphataud Mountains, Meriphataud Mountains [S], West Sarutabaruta, West Sarutabaruta [S]|82|Native|0|40 → 80|16000|11635|
|553|Verthandi|S|Batallia Downs, Batallia Downs [S], Rolanberry Fields, Rolanberry Fields [S], Sauromugue Champaign, Sauromugue Champaign [S]|85|Native|125 → 0|50 → 100|20000|2881,11634,19244,2875,703,700,887,702,737,644,902,745,866,653,746,895,645,738,654,4172,823,1132,4174,859,4173,830,4175,1262,1258,1255,1256,1261,1259,1260,1257,1116,942,844,1465,1122|
|554|Urd|A|Batallia Downs, Batallia Downs [S], Rolanberry Fields, Rolanberry Fields [S], Sauromugue Champaign, Sauromugue Champaign [S]|82|Native|0|40 → 80|16000|16055|
|555|Skuld|A|Batallia Downs, Batallia Downs [S], Rolanberry Fields, Rolanberry Fields [S], Sauromugue Champaign, Sauromugue Champaign [S]|82|Native|0|40 → 80|16000|11544|
|556|Lord Ruthven|S|Beaucedine Glacier, Beaucedine Glacier [S], Xarcabard, Xarcabard [S]|85|Native|125 → 0|50 → 100|20000|2883,11628,15953,2877,703,700,887,702,737,644,902,745,866,653,746,895,645,738,654,4172,823,1132,4174,859,4173,830,4175,1262,1258,1255,1256,1261,1259,1260,1257,1116,942,844,1465,1122|
|557|Erebus|A|Beaucedine Glacier, Beaucedine Glacier [S], Xarcabard, Xarcabard [S]|82|Native|0|40 → 80|16000|11587|
|558|Feuerunke|A|Beaucedine Glacier, Beaucedine Glacier [S], Xarcabard, Xarcabard [S]|82|Native|0|40 → 80|16000|16056|
|559|Yilbegan|S|Batallia Downs, Batallia Downs [S], Beaucedine Glacier, Beaucedine Glacier [S], East Ronfaure, East Ronfaure [S], Jugner Forest, Jugner Forest [S], Konschtat Highlands, La Theine Plateau, Meriphataud Mountains, Meriphataud Mountains [S], North Gustaberg, North Gustaberg [S], Pashhow Marshlands, Pashhow Marshlands [S], Rolanberry Fields, Rolanberry Fields [S], Sauromugue Champaign, Sauromugue Champaign [S], Tahrongi Canyon, West Sarutabaruta, West Sarutabaruta [S], Xarcabard, Xarcabard [S]|90-92|Native|150 → 0|60 → 120|24000|19248,11629,11633,14162,2878,703,700,887,702,737,644,902,745,866,653,746,895,645,738,654,4172,823,1132,4174,859,4173,830,4175,1262,1258,1255,1256,1261,1259,1260,1257,1116,942,844,1465,1122|


### Claim rewards

Milestones have an EXP route of 5,000 + 100 per required mark. Item entries below come from the supplied schedule. Availability depends on the claim route. Each completed trail grants EXP and attempts the listed item if not already owned.


|Unique marks|Item ID|Reward|Alternate EXP|
|---|---|---|---|
|5|15351|Bounding Boots|5500|
|10|15224|Empress Hairpin|6000|
|15|10429|Moogle Masque|6500|
|20|10250|Moogle Suit|7000|
|25|15515|Peacock Amulet|7500|
|35|14724|Moldavite Earring|8500|
|50|12579|Scorpion Harness|10000|
|65|18912|Ark Saber|11500|
|75|14813|Brutal Earring|12500|
|90|18563|Ark Scythe|14000|
|100|17652|Joyeuse|15000|
|125|26798|Behemoth Masque|17500|
|150|26954|Behemoth Suit|20000|
|175|26517|Shadow Lord Shirt|22500|
|200|16555|Ridill|25000|
|250|26490|Ark Shield|30000|
|300|13566|Defending Ring|35000|
|350|18464|Ark Tachi|40000|
|400|18545|Ark Tabar|45000|
|413|17440|Kraken Club|46300|



|Trail|EXP|Required IDs|Reward ID|Reward|
|---|---|---|---|---|
|The Ronfaure Watch|6500|148,147,150|15351|Bounding Boots|
|Beneath the Crown|9000|175,176,177|14724|Moldavite Earring|
|The Copper Road|7500|197,200,203|14986|Ochimusha Kote|
|A Weaver's Debt|7500|250,253,257|12605|Nobles Tunic|
|The Salt Road|14000|209,262,310|17187|Eurytos Bow|
|When Giants Walk|15500|156,205,152|15457|Swift Belt|
|Seven Deadly Skulls|45000|184,185,186,187,188,189,190|10429|Moogle Masque|
|The Last Eclipse|100000|544,547,550,553,556,559|18563|Ark Scythe|


### Exchange


|Item ID|Item|Scylds|Unique wins|
|---|---|---|---|
|4116|Hi-Potion|3||
|4132|Hi-Ether|4||
|4155|Remedy|5||
|4181|Instant Warp|8||
|4172|Reraiser|15||
|4213|Icarus Wing|25||
|4144|Hi-Elixir|35||
|15351|Bounding Boots|60|3|
|15224|Empress Hairpin|90|5|
|14986|Ochimusha Kote|130|8|
|14724|Moldavite Earring|160|10|
|15515|Peacock Amulet|200|12|
|15457|Swift Belt|220|14|
|12579|Scorpion Harness|270|16|
|17187|Eurytos Bow|320|18|
|17813|Soboro Sukehiro|350|20|
|12605|Nobles Tunic|400|22|
|14813|Brutal Earring|550|30|
|13916|Pumpkin Head|10|1|
|15178|Dream Hat|20|2|
|14519|Dream Robe|35|3|
|15752|Dream Boots|20|2|
|16075|Witch Hat|45|4|
|11300|Eerie Cloak|60|5|
|16109|Egg Helm|70|6|
|11500|Chocobo Beret|90|8|
|16118|Moogle Cap|120|10|
|15297|Rabbit Belt|20|1|
|15299|Mandragora Belt|25|2|
|18102|Pitchfork|40|3|
|18863|Dream Bell|50|4|
|17074|Chocobo Wand|80|6|
|18401|Moogle Rod|100|8|
|18103|Pitchfork +1|160|12|


### Training and camps

Training page EXP becomes floor(1.5 × eligible stock payout). Gil and tabs become floor(1.25 × stock amount), with the existing 50,000 tab cap. Guild rewards track future progress only. Camps require a living player within 100 yalms horizontally and 12 vertically with engagement within 120 seconds. A session minute awards floor(base × factor). The factors for minutes 1, 5, 15, 30, 45 and 60 are 0.5, 1, 1.5, 2, 2.5 and 3. First mastery is at 60 active minutes. These are new periodic awards, not a multiplier on kills.


|Camp|Zone|Base|Minute 1 / 5 / 15 / 30 / 45 / 60|
|---|---|---|---|
|Dunes Watch|Valkurm Dunes|10|5 / 10 / 15 / 20 / 25 / 30|
|Qufim Watch|Qufim Island|20|10 / 20 / 30 / 40 / 50 / 60|
|Kazham Trail|Yuhtunga Jungle|25|12 / 25 / 37 / 50 / 62 / 75|
|Jungle Expedition|Yhoator Jungle|28|14 / 28 / 42 / 56 / 70 / 84|
|Citadel Watch|Garlaige Citadel|32|16 / 32 / 48 / 64 / 80 / 96|
|Nest Expedition|Crawlers Nest|35|17 / 35 / 52 / 70 / 87 / 105|
|Peninsula Watch|Buburimu Peninsula|15|7 / 15 / 22 / 30 / 37 / 45|
|Tunnel Watch|Kuftal Tunnel|50|25 / 50 / 75 / 100 / 125 / 150|
|Cape Watch|Cape Teriggan|55|27 / 55 / 82 / 110 / 137 / 165|
|Ancient Tree|The Boyahda Tree|55|27 / 55 / 82 / 110 / 137 / 165|



|Guild goal|Count|EXP|Gil|Item ID (0 = none)|
|---|---|---|---|---|
|Fields pages|5|500|500|0|
|Fields pages|10|750|1000|4116|
|Fields pages|25|1500|1500|15762|
|Fields pages|50|2500|2500|14790|
|Fields pages|100|4000|4000|15763|
|Fields pages|250|6000|6000|28540|
|Fields pages|500|10000|10000|0|
|Grounds pages|5|500|500|0|
|Grounds pages|10|750|1000|4116|
|Grounds pages|25|1500|1500|15762|
|Grounds pages|50|2500|2500|14790|
|Grounds pages|100|4000|4000|15763|
|Grounds pages|250|6000|6000|28540|
|Grounds pages|500|10000|10000|0|
|Camp discoveries|1|250|250|0|
|Camp discoveries|5|750|750|4116|
|Camp discoveries|10|1500|1500|15762|
|Masteries|1|1000|1000|0|
|Masteries|5|2500|2500|14790|
|Masteries|10|5000|5000|28540|
|Active minutes|6000|10000|10000|0|


## Gambit Sync

### Design intent

Earlier job unlocks should also be usable by squad AI where supported. This compatibility layer aligns existing ability rows rather than rewriting AI or inventing abilities.

**Evolution Gambit Ability Level Sync 0.1.0** is optional. Enable Evolution 0.2.x first and stop the server. Stock squad AI consults a static ability level table and can reject a newly available skill. Sync reads Evolution’s generated overlay and lowers only existing matching rows. It leaves special abilities, merit, pet, main-job and expansion restrictions intact. It does not edit saved Gambits, change AI priorities or create missing rows. Disable Sync before replacing Evolution. Re-enable after generating the new overlay. A different source hash stops installation.


|Ability|Stock squad level|Synced|
|---|---|---|
|mug|35|20|
|accomplice|65|40|
|random_deal|50|30|
|martyr|75|45|
|devotion|75|25|
|chivalry|75|25|
|diffusion|75|45|
|velocity_shot|45|15|
|retaliation|60|15|
|footwork|65|15|
|pianissimo|20|15|
|sekkanoki|40|20|
|collaborator|65|25|
|afflatus_solace|40|15|
|afflatus_misery|40|20|
|composure|50|15|
|yonin|40|15|
|innin|40|20|
|avatars_favor|55|20|
|restraint|77|40|
|perfect_counter|79|40|
|mana_wall|76|20|
|divine_emblem|78|45|
|nether_void|78|25|
|double_shot|79|40|
|sengikori|77|45|
|futae|77|40|
|spirit_jump|77|25|
|tactical_switch|79|20|
|blood_rage|87|75|
|impetus|88|75|
|sacrosanctity|95|75|
|enmity_douse|87|45|
|manawell|95|75|
|saboteur|83|75|
|spontaneity|95|40|
|conspirator|87|75|
|arcane_crest|87|45|
|scarlet_delirium|95|75|
|spur|83|20|
|run_wild|93|75|
|tenuto|83|40|
|marcato|95|75|
|decoy_shot|95|75|
|hagakure|95|75|
|issekigan|95|75|
|soul_jump|85|75|
|steady_wing|95|45|
|mana_cede|87|40|
|efflux|83|25|
|unbridled_learning|95|75|
|triple_shot|87|75|
|cooldown|95|40|
|bully|93|55|
