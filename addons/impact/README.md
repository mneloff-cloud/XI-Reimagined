# XI: Impact 0.4.20 — Shock

I wanted to feel the difference between a regular swing and landing a big weapon skill, even from across the room. A flash or a change in how a number moves tells me what happened while I'm still watching the fight.

After loading Impact, try `/impact test shock` and open `/impact settings`. Start with size and position so you can see the numbers without covering the enemy. If a busy fight gets hard to follow, shorten the display time, dial back the effects, or turn individual animations off. You can keep incoming damage and healing visible and decide separately whether to show party damage.

Combat should feel satisfying without filling the screen with a damage meter. Personal hits, criticals, weapon skills, magic bursts, skillchains, ranged hits, healing and defensive results get differentiated text and animation. Shock adds short impulses rather than camera shake or new layers. See [current test notes](README.txt).

Copy `impact` into `Ashita/addons`, `/addon load impact`, and `/impact test shock`. Once confirmed, set native damage display to Log if desired. Party damage can be enabled separately. Latest visuals have simulated renderer tests, not a live game performance guarantee.

[![Impact · Attack effects](../../docs/screenshots/06-impact-attack-effects.png)](../../docs/screenshots/06-impact-attack-effects.png)

Damage numbers stay above the action while a reward notice tells me there’s a treasure chest. [View all nine screenshots](../../docs/screenshots/README.md)

## Commands
```text
/impact settings
/impact test [miss|defense|effects|shock]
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

`motion`, `scroll`, `polish`, `finale`, `spacing`, `afterglow`, `status_effects`, `radiance`, `kinetic`, `resonance`, `drift`, `surge`, `shock`, `party_chains`, `flair`, `dazzle`, `pizzazz`, `spark`, `context`, `show_names`, `party`, `misses`, `pet`, `incoming`, `healing`.

Ranges: size 6–220, label/miss 8–60, seconds 1.5–7, x .30–.65, y .18–.55, delay 0–2, opacity .55–1, party size 6–100. Numbers above are examples. `shock off` restores the previous animation behavior. Unknown combat messages may not be captured.
