START HERE: Open README.md in this folder with Notepad for the current setup steps.
Or read them online at https://github.com/mneloff-cloud/XI-Reimagined/blob/main/addons/impact/README.md
The notes below include earlier development instructions. Follow the current guide for installation.

XI: Impact 0.4.20 - Shock
Install: /addon unload impact, extract into Ashita\addons, overwrite impact, /addon load impact.
Based directly on 0.4.19 Surge. Adds a short, deterministic hit-text impulse to all 16 existing personal animation profiles: low/normal damage snap, stronger critical shake, weapon skill wind-up/slam/rebound, double-beat skillchain, ranged kick, defensive slips and softer healing.
No camera shake, new fonts, extra draw layers, new animation ticks, size changes, lifetime changes, packet/filter changes, or changes to the existing active-hit limits. Party damage behavior is unchanged. Existing native renderer and fallback behavior retained. The new effect uses the existing native Impact/Finale motion path; spark off removes its flash, and motion off removes its movement.
/impact shock off restores 0.4.19 visuals; /impact shock on enables (default).
/impact test shock previews low damage, crit, WS, evade, miss, ranged, square, chain and burst.
Mock Lua renderer comparison: 64 combinations of 16 profiles, two lanes, 720p/1080p; 6,784 frames per build. Exact 0.4.19 render output when disabled, same text, font heights, allocations and measurement counts when enabled, unchanged output after first ten ticks. Lane bounds, option toggle and preview tested. Extra position/color writes during existing ticks are possible; real game performance and appearance not yet verified.
