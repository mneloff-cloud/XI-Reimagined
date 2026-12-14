# XI: Engage 0.2.0

A controller-friendly way to select a valid enemy and issue an offensive action without repeatedly cycling targets. Uses native actions and targeting rules; no server changes or recast bypass. See [original detailed instructions](README.txt).

Copy `engage` into `Ashita/addons`, load with `/addon load engage` and inspect using `/engage scan`.

## Commands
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
