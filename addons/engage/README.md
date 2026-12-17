# XI: Engage 0.2.4

With one XInput controller, unmodified **A** can start a field attack when the game allows it. Check your target first. Disable it with `/engage fieldattack off` or hide only the prompt with `/engage attackhint off`. Use on to restore either. Aether’s helpers coordinate prompts and menu focus. If a shortcut conflicts with another binding, stick with the macros below.

I got tired of cycling through enemies with a controller every time I wanted to start a fight. I made Engage so I could put Attack on tCrossBar and press it when I'm ready. I still choose when to fight and which action to use.

## Start here on Windows

**For field attacks and prompts**, also copy `xi_focus.lua` and `field_shortcuts.lua` from the supplied aether folder to `Ashita/addons/aether`. Create that folder if needed. Skip this step if Aether 0.7.31 is installed. Without these helpers stick to slash commands.

**Updating?** If you have Engage 0.2.4, skip the file copy. Otherwise close FFXI and Ashita, save a backup of the engage folder outside Ashita and replace only `Ashita\addons\engage\engage.lua` with the file from the extracted ZIP. Keep your settings. Continue at step 3.

**Rollback:** Close the game and restore the saved Lua file and any settings you changed. On a first install, disable automatic loading and move the new folder out of Ashita.

### Fresh installation

You can try this in chat before setting up any tCrossBar buttons.

1. **Once:** Close the game. [Download the ZIP](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Engage-0.2.4.zip), right-click it and choose **Extract All**. In the complete package, open the extracted `addons` folder instead.
2. Open the Ashita v4 folder your Forever launcher uses. Back up any existing `engage` folder outside Ashita. Copy the whole `engage` folder into `Ashita\addons`. Check for `Ashita\addons\engage\engage.lua` with only one `engage` folder.
3. **When you play:** After logging in, type `/addon load engage` in game chat and press Enter. Skip this command if your launcher already loads it.
4. **Check it:** Enter `/engage scan`. Look in chat for your selected target and nearest candidate. The scan does not attack. Seeing no candidate is normal when nothing eligible is nearby.

If the scan works but a menu action does nothing, try the tCrossBar macro below. Use `/engage status` to check settings and `/engage cancel` to cancel a pending request.

To stop it, type `/addon unload engage`. If your launcher loads it automatically, disable that entry before your next session.

## Try one button first

Once you've loaded Engage, make a tCrossBar button called **Attack**. The whole macro is `/attack`. You can also bind `/engage attack` directly. Try `/engage scan` in a safe area first to see what's nearby.

With the default settings, here's what happens when you press Attack.

1. If you've already picked a valid enemy, Engage keeps it.
2. Otherwise it tries your party's battle target.
3. If that doesn't work, it looks for the nearest eligible living monster within 24 yalms, either unclaimed or claimed by your party. It checks the selected enemy's ID before attacking.

In a crowd, pick the enemy yourself first. If you only want to assist on the party's battle target, an explicit `<bt>` prevents the nearest-enemy fallback. You can also turn that fallback off with `/engage nearest off`.

[![Field shortcuts and party HUD](../../docs/screenshots/combined/field-controls.png)](../../docs/screenshots/combined/field-controls.png)

The field prompt shows Attack on A/Cross.

| Targeting a Will-o’-the-Wisp with the hotbar open | Trust selected in the combat menu |
|---|---|
| [![Targeting a Will-o’-the-Wisp with the hotbar open](../../docs/screenshots/combined/targeting.png)](../../docs/screenshots/combined/targeting.png) | [![Trust selected in the combat menu](../../docs/screenshots/combined/trust-command.png)](../../docs/screenshots/combined/trust-command.png) |

Here’s the selected target and command menu during a fight. Try the macro above to see how Engage picks a target. [View the screenshot gallery](../../docs/screenshots/README.md)

## Put other actions on tCrossBar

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

Uses native actions and targeting rules; no server changes or recast bypass. See [original detailed instructions](README.txt).

## Commands

Enter one command at a time in game chat. Pick one option where you see `|`. Leave out the brackets around optional choices. The numbers are examples.

```text
/engage on|off
/engage status
/engage scan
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
Boolean options (use `/engage <option> on|off`): `party`, `nearest`, `autoattack`, `spells`, `abilities`, `weaponskills`, `ranged`, `subtarget`, `exact`, `verbose`. Note that bare `ranged` issues an attack, while `ranged on/off` changes its setting. Range 5–35 yalms, draw delay .3–2.5 seconds, timeout 1–5 seconds. Uses ordinary offensive command handling, not all native menu actions. Test targets in a safe area.
