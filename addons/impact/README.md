# XI: Impact 0.4.23

Try `/impact test ws` for the updated weapon skill animations and outlined labels. Use `/impact test effects` or `/impact test defense` to preview other results. If labels overlap, adjust their size in `/impact settings`.

I wanted to feel the difference between a regular swing and landing a big weapon skill, even from across the room. A flash or a change in how a number moves tells me what happened while I'm still watching the fight.

## Start here on Windows

**Updating?** If you have Impact 0.4.23, skip the file copy. Otherwise close FFXI and Ashita, save a backup of the impact folder outside Ashita and replace only `Ashita\addons\impact\impact.lua` with the file from the extracted ZIP. Keep your settings. Continue at step 3.

**Rollback:** Close the game and restore the saved Lua file and any settings you changed. On a first install, disable automatic loading and move the new folder out of Ashita.

### Fresh installation

You can use this on its own. No Python or XIRML setup is needed.

1. **Once:** Close the game. [Download the ZIP](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Impact-0.4.23.zip), right-click it and choose **Extract All**. In the complete package, open the extracted `addons` folder instead.
2. Open the Ashita v4 folder your Forever launcher uses. Back up any existing `impact` folder outside Ashita. Copy the whole `impact` folder into `Ashita\addons`. Check for `Ashita\addons\impact\impact.lua` with only one `impact` folder.
3. **When you play:** After logging in, type `/addon load impact` in game chat and press Enter. Skip this command if your launcher already loads it.
4. **Check it:** Enter `/impact test thunder`. Look for sample damage numbers. Try `/impact settings` to change the size. Once real hits show up, you can set the game’s Damage Display to Log to avoid double numbers.

If you see nothing, try `/impact on` and repeat the test. Party damage is optional. The latest effects were checked with a simulated renderer and still need in-game testing.

To stop it, type `/addon unload impact`. If your launcher loads it automatically, disable that entry before your next session.

After loading Impact, try `/impact test thunder` and open `/impact settings`. Start with size and position so you can see the numbers without covering the enemy. If a busy fight gets hard to follow, shorten the display time, dial back the effects, or turn individual animations off. You can keep incoming damage and healing visible and decide separately whether to show party damage.

Combat should feel satisfying without filling the screen with a damage meter. Personal hits, criticals, weapon skills, magic bursts, skillchains, ranged hits, healing and defensive results get differentiated text and animation. Version 0.4.23 adds stronger motion and uses black outlines around individual letters and numbers. Try `/impact boom off` to tone down movement, `/impact typeface off` for the previous font or `/impact contrast off` to reduce contrast.

### Reading a hit

| Regular damage in white | Critical damage in gold |
|---|---|
| [![Floating damage and victory feedback](../../docs/screenshots/impact/01-hit-and-victory.png)](../../docs/screenshots/impact/01-hit-and-victory.png) | [![Gold critical-hit feedback](../../docs/screenshots/impact/02-critical-hit.png)](../../docs/screenshots/impact/02-critical-hit.png) |

When a critical hit ends a fight, I can still see the damage above Echo’s victory and reward messages.

[![Critical damage alongside Echo victory and rewards](../../docs/screenshots/impact/03-critical-and-victory.png)](../../docs/screenshots/impact/03-critical-and-victory.png)

[View all 24 screenshots](../../docs/screenshots/README.md)

## Commands

Enter one command at a time in game chat. Pick one option where you see `|`. Leave out the brackets around optional choices. The numbers are examples.

```text
/impact settings
/impact test [miss|defense|effects|shock|thunder]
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
