# XI: Impact 0.4.33

Reuses font and text measurements during combat.

**December 19** · Impact now prepares fonts in stages during idle frames after startup. Your existing size and filters stay in place. Try `/impact test ws` after loading. XP and chain effects are handled by Echo. [Update guide](../../DEC19-UPDATE.md)

## Latest gameplay screenshots

[![impact damage](../../docs/screenshots/current/impact-damage.jpg)](../../docs/screenshots/current/impact-damage.jpg)

[![impact multiple hits](../../docs/screenshots/current/impact-multiple-hits.jpg)](../../docs/screenshots/current/impact-multiple-hits.jpg)

[![impact weapon skill](../../docs/screenshots/current/impact-weapon-skill.jpg)](../../docs/screenshots/current/impact-weapon-skill.jpg)

[![evade effect](../../docs/screenshots/current/evade-effect.jpg)](../../docs/screenshots/current/evade-effect.jpg)

[![impact hit](../../docs/screenshots/current/impact-hit.jpg)](../../docs/screenshots/current/impact-hit.jpg)

[![combat effects hotbar](../../docs/screenshots/current/combat-effects-hotbar.jpg)](../../docs/screenshots/current/combat-effects-hotbar.jpg)



[Project home](../../README.md) · [Gameplay gallery](../../docs/screenshots/README.md)

## Make combat readable at a glance

Distinguish ordinary hits, misses, defensive feedback and larger combat events with animated feedback.



Busy fights now skip some secondary effects when several hits overlap. Check criticals and normal hits with your existing settings before changing them.

I’ve lightened routine hit effects and adjusted spacing so it’s easier to follow a busy fight. Try `/impact test ws` to check the layout. Performance still depends on your setup.

Try `/impact test ws` for the updated weapon skill animations and outlined labels. Use `/impact test effects` or `/impact test defense` to preview other results. If labels overlap, adjust their size in `/impact settings`.

I wanted to feel the difference between a regular swing and landing a big weapon skill, even from across the room. A flash or a change in how a number moves tells me what happened while I'm still watching the fight.

## Start here on Windows

**Updating?** If you have Impact 0.4.33, skip the file copy. Otherwise close FFXI and Ashita, save a backup of the impact folder outside Ashita and replace only `Ashita\addons\impact\impact.lua` with the file from the extracted ZIP. Keep your settings. Continue at step 3.

**Rollback:** Close the game and restore the saved Lua file and any settings you changed. On a first install, disable automatic loading and move the new folder out of Ashita.

### Fresh installation

You can use this on its own. No Python or XIRML setup is needed.

1. **Once:** Close the game. [Download the ZIP](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Impact-0.4.33.zip), right-click it and choose **Extract All**. Open the extracted `addons` folder in either download.
2. Open the Ashita v4 folder your Forever launcher uses. Back up any existing `impact` folder outside Ashita. Copy the whole `impact` folder into `Ashita\addons`. Check for `Ashita\addons\impact\impact.lua` with only one `impact` folder.
3. **When you play:** After logging in, type `/addon load impact` in game chat and press Enter. Skip this command if your launcher already loads it.
4. **Check it:** Enter `/impact test ws`. Look for sample damage numbers. Try `/impact settings` to change the size. Once real hits show up, you can set the game’s Damage Display to Log to avoid double numbers.

If you see nothing, try `/impact on` and repeat the test. Party damage is optional. This preview still needs in-game testing.

To stop it, type `/addon unload impact`. If your launcher loads it automatically, disable that entry before your next session.

After loading Impact, try `/impact test ws` and open `/impact settings`. Start with size and position so you can see the numbers without covering the enemy. If a busy fight gets hard to follow, shorten the display time, dial back the effects, or turn individual animations off. You can keep incoming damage and healing visible and decide separately whether to show party damage.

Combat should feel satisfying without filling the screen with a damage meter. Personal hits, criticals, weapon skills, magic bursts, skillchains, ranged hits, healing and defensive results get differentiated text and animation. Version 0.4.28 adds stronger motion and uses black outlines around individual letters and numbers. Try `/impact boom off` to tone down movement, `/impact typeface off` for the previous font or `/impact contrast off` to reduce contrast.

### Reading a hit

| Zero damage and a miss | Hit and miss feedback |
|---|---|
| [![Zero damage and a miss](../../docs/screenshots/impact/zero-damage.png)](../../docs/screenshots/impact/zero-damage.png) | [![Hit and miss feedback](../../docs/screenshots/impact/hit-and-miss.png)](../../docs/screenshots/impact/hit-and-miss.png) |

| Two missed attacks | Damage from consecutive hits |
|---|---|
| [![Two missed attacks](../../docs/screenshots/impact/misses.png)](../../docs/screenshots/impact/misses.png) | [![Damage from consecutive hits](../../docs/screenshots/impact/paired-hits.png)](../../docs/screenshots/impact/paired-hits.png) |

[View the screenshot gallery](../../docs/screenshots/README.md)

<details>
<summary>See the battle display during spell effects</summary>

| Casting in combat | Spell effects around the target |
|---|---|
| [![Spell effects beside the party](../../docs/screenshots/combined/battle-effects.png)](../../docs/screenshots/combined/battle-effects.png) | [![Battle effects around the target](../../docs/screenshots/combined/spell-effects.png)](../../docs/screenshots/combined/spell-effects.png) |

</details>

## Commands

Enter one command at a time in game chat. Pick one option where you see `|`. Leave out the brackets around optional choices. The numbers are examples.

```text
/impact settings
/impact test [ws|miss|defense|effects|shock|thunder]
/impact sizes
/impact style impact|classic
/impact on|off
/impact clear
/impact debug
/impact reset
/impact size 64
/impact label_size 24
/impact miss_size 20
/impact seconds 3.4
/impact x .48
/impact y .38
/impact delay .30
/impact opacity .9
/impact party_size 29
/addon unload impact
```
Each of the following accepts `on` or `off` after `/impact <option>`:

`motion`, `scroll`, `polish`, `finale`, `spacing`, `afterglow`, `status_effects`, `radiance`, `kinetic`, `resonance`, `drift`, `surge`, `shock`, `boom`, `contrast`, `typeface`, `party_chains`, `flair`, `dazzle`, `pizzazz`, `spark`, `context`, `show_names`, `party`, `misses`, `pet`, `incoming`, `healing`.

Ranges: size 6–220, label/miss 8–60, seconds 1.5–7, x .30–.65, y .18–.55, delay 0–2, opacity .55–1, party size 6–100. Numbers above are examples. `shock off` restores the previous animation behavior. Unknown combat messages may not be captured.
