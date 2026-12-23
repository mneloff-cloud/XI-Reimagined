# XI: Anatomy · Breakpoint

[0.5.0 → 0.1.9](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/dual-1/0.5.0/XI-anatomy-0.1.9-Forever-0.5.0.zip) · [0.5.7 → 0.1.10](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/dual-1/0.5.7/XI-anatomy-0.1.10-Forever-0.5.7.zip)

[Installation and versions](../../FOREVER.md) · [Gameplay changes](../../GAMEPLAY_CHANGES.md) · [Changelog](../../CHANGELOG.md)

In stock combat you target the enemy as a whole. Anatomy lets you pick a part as well. I can aim at the legs to stop a runner or weaken the weapon arm while my squad works on the guard. Only profiled enemies participate. This changes server combat and requires Forever Offline and Engage 0.2.15.

Hold **R1/RB** and point the right stick or D-pad at a marker. Release to commit. Click the left stick while aiming to return to torso. Tap D-pad Left in battle to cycle intact parts or Right to cycle enemies. Movement and conflicting hotbar inputs pause during precision on supported controllers. Use tap cycling if stick input fails.

## Start or update

Close the game and server. Back up the world and Ashita. Restore older Anatomy in Mods first. Install [Engage 0.2.15](../../addons/engage/README.md) including its helpers and sounds. Import only the matching Anatomy ZIP through Forever Mods and enable it. Restart both, type `/addon load engage`, then `/anatomy status`. Try a normal enemy outside a mission. Never use this on public servers.

The server and client exchange state through the local Ashita config folder. If the HUD shows no injuries, check both use the same Ashita folder, run `/anatomy link` and `/anatomy sync`, then check status. Standalone mode cannot create server injuries. Unknown controller hooks may be skipped. Check installer messages if a hotbar competes for input. To remove, stop both, restore Anatomy via Mods before replacing client files and restore your saved folders if needed.

## Squad and display

Independent squad targeting is the default. Tanks favor arms, casters favor shells or cores. Members must be attacking your target. Native Gambits still choose actions. Use `/anatomy focus` to share your aim, `/anatomy solo` for squad torso hits or `/anatomy squad` to return to independent choices. Use `/anatomy assign Name legs` with a member’s name or replace legs with auto to reset.

Try `/anatomy preset balanced`, `/anatomy fx clean` or `/anatomy sound`. A gold burst, HUD alert and original fanfare mark Total Break. An open overlay can hide the HUD.

## Damage rules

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
