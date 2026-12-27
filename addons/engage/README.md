# XI: Engage 0.2.16

[Download Engage 0.2.16](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Engage-0.2.16.zip) · [Current 0.5.7 progression](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Reimagined-Progression-0.5.7.zip) · [Setup and upgrade](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/PROGRESSION.md) · [Reward catalog](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/REWARDS.md)

Maintains Anatomy precision controls and the shared input gate. This revision keeps the public settings behavior.

## Earlier release and setup reference

[Anatomy and R1 precision aiming](https://github.com/mneloff-cloud/XI-Reimagined/tree/main/mods/anatomy) require the matching optional Forever mod for injuries. Restore Anatomy before upgrading Engage. Copy the full folder, then enable Anatomy again.

A/Cross still attacks in the field. With XInput, B opens the menu and clicking the right stick checks a target. Try `/engage menu` or `/engage check`. Use `/engage checkbutton 6` for left stick, `7` for right or `-1` to disable the shortcut.

## Latest gameplay screenshots

[![controller targeting](../../docs/screenshots/current/controller-targeting.jpg)](../../docs/screenshots/current/controller-targeting.jpg)

[![hotbar](../../docs/screenshots/current/hotbar.jpg)](../../docs/screenshots/current/hotbar.jpg)

[![magic combat](../../docs/screenshots/current/magic-combat.jpg)](../../docs/screenshots/current/magic-combat.jpg)



[Project home](../../README.md) · [Gameplay gallery](../../docs/screenshots/README.md)

## Controller-first field targeting

Start eligible fights with A/Cross while retaining normal NPC interaction and combat restrictions.



The current field binding remains **A/Cross**. If you already have the 0.2.4 build, update the entire Engage folder.

Even if your older copy says 0.2.4, replace it once. The new scan excludes party and alliance IDs and checks enemy flags. In the field, leave A/Cross free for interaction by selecting the NPC. Test with `/engage scan` before attacking.

I wanted to start a fight from the couch without cycling through targets. With Engage loaded, I press **A / Cross** in the field. This is on by default with one XInput controller. No tCrossBar setup or macro is required.

## Start here on Windows

**For field attacks and prompts**, also copy `xi_focus.lua` and `field_shortcuts.lua` from the supplied aether folder to `Ashita/addons/aether`. Create that folder if needed. Skip this step if Aether 0.7.41 is installed. Without these helpers stick to slash commands.

**Updating?** Close FFXI and Ashita, save a backup of the engage folder outside Ashita and copy the entire `addons/engage` folder including sounds and helpers with the file from the extracted ZIP. Keep your settings. Continue at step 3.

**Rollback:** Close the game and restore the saved folder and any settings you changed. On a first install, disable automatic loading and move the new folder out of Ashita.

### Fresh installation

Start with a safe target check in chat.

1. **Once:** Close the game. [Download the ZIP](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/dual-1/XI-Engage-0.2.15.zip), right-click it and choose **Extract All**. Open the extracted `addons` folder in either download.
2. Open the Ashita v4 folder your Forever launcher uses. Back up any existing `engage` folder outside Ashita. Copy the whole `engage` folder into `Ashita\addons`. Check for `Ashita\addons\engage\engage.lua` with only one `engage` folder.
3. **When you play:** After logging in, type `/addon load engage` in game chat and press Enter. Skip this command if your launcher already loads it.
4. **Check it:** Enter `/engage scan`. Look in chat for your selected target and nearest candidate. The scan does not attack. Seeing no candidate is normal when nothing eligible is nearby.

## Try one button first

1. Stand out of combat with one XInput controller connected. Close menus, chat and any targeting prompt. Release the triggers, D-pad and other buttons.
2. Select one eligible enemy and tap **A / Cross**. In a crowd I always choose my target first.
3. With no selection, the button can start a fight if nearest targeting is enabled, there’s an eligible enemy in range (24 yalms by default), and no nearby interaction takes priority. Engage tries the party’s battle target before the nearest eligible monster. That can include an unclaimed enemy.

**Interact** means Engage leaves the button to the game. It also leaves A alone if the selected target is ineligible. With no target, a nearby NPC or other non-monster within six yalms can prevent an attack. **Attack** can stay visible between targets even when an attack is unavailable.

### If A does nothing

Check both helper files above. Run `/engage status`, then `/engage on` and `/engage fieldattack on`. Use `/engage scan` and select an eligible enemy. Close chat before pressing A. Check whether Windows sees two controllers, including virtual ones. A DirectInput-only pad needs a separate command binding.

- `/engage attackhint off` hides the prompt only. Use `/engage attackhint on` to show it.
- `/engage fieldattack off` disables the shortcut and keeps commands available.
- `/engage nearest off` requires an eligible selected target for the field button.
- `/engage cancel` cancels a pending request. Use `/addon unload engage` to stop the add-on.

[![Field shortcuts and party HUD](../../docs/screenshots/combined/field-controls.png)](../../docs/screenshots/combined/field-controls.png)

The field prompt shows Attack on A/Cross.

| Targeting a Will-o’-the-Wisp with the hotbar open | Trust selected in the combat menu |
|---|---|
| [![Targeting a Will-o’-the-Wisp with the hotbar open](../../docs/screenshots/combined/targeting.png)](../../docs/screenshots/combined/targeting.png) | [![Trust selected in the combat menu](../../docs/screenshots/combined/trust-command.png)](../../docs/screenshots/combined/trust-command.png) |

Here’s the selected target and command menu during a fight. [View the screenshot gallery](../../docs/screenshots/README.md)

## Optional tCrossBar buttons

If you prefer a macro, bind `/attack` or `/engage attack`. Existing bindings still work.

Use one line per button. You can ask for the action directly without pressing Attack first.

```text
/engage ranged
/engage ws "Combo"
/engage ma "Fire"
/engage ja "Provoke"
```

Engage handles targeting and engagement where appropriate. You still need the usual TP, ammunition, and available recasts. Heals, buffs, and self-targeted actions keep their normal behavior. Engage won't choose your next action or pull another enemy after a kill. Native menu actions that never send a slash command may bypass it.

<details>
<summary>See the current target and party during a spell</summary>

[![Battle magic and the six-member party HUD](../../docs/screenshots/combined/combat-magic.png)](../../docs/screenshots/combined/combat-magic.png)

</details>

## How targeting works

The field button checks whether A is free before requesting an attack. Slash commands use their own targeting rules. An explicit `<bt>` keeps a command from falling back to the nearest monster.

## Commands

Enter one command at a time in game chat. Pick one option where you see `|`. Leave out the brackets around optional choices. The numbers are examples.

```text
/engage on|off
/engage status
/engage scan
/engage fieldattack on|off
/engage attackhint on|off
/engage cancel
/engage reset
/engage help
/engage attack
/engage ranged
/engage ws "Combo"
/engage ma "Dia" <t>
/engage ja "Provoke" <t>
/engage range 24
/engage drawdelay .65
/engage timeout 3
/addon unload engage
```
Boolean options (use `/engage <option> on|off`): `fieldattack`, `attackhint`, `party`, `nearest`, `autoattack`, `spells`, `abilities`, `weaponskills`, `ranged`, `subtarget`, `exact`, `verbose`. Note that bare `ranged` issues an attack, while `ranged on/off` changes its setting. Range 5–35 yalms, draw delay .3–2.5 seconds, timeout 1–5 seconds. Uses ordinary offensive command handling, not all native menu actions. Test targets in a safe area.
