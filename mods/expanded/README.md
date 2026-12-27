# Expanded Vana’diel 0.2.8 · Forever 0.5.7

[Download mod](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Expanded-0.2.8-Forever-0.5.7.zip) · [Current 0.5.7 progression](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Reimagined-Progression-0.5.7.zip) · [Setup and upgrade](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/PROGRESSION.md) · [Reward catalog](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/REWARDS.md)

Use the matching client first. Import this ZIP intact through Forever Mods. Deploy Hunts, Coliseum, Expanded, then optional Anatomy. Reverse the order to restore. Back up the world and Ashita before changing versions.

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
