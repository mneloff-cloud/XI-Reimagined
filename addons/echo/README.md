# XI: Echo 0.3.34 — Serenity compatibility

I used to finish a fight and scroll back through a wall of combat text just to find out what dropped. I'd like to get through most of a session without needing that window.

I use Chronicle for NPC dialogue and Impact for the hits themselves. Echo gives player and party conversations, combat and status alerts, and important system notices room of their own. I want to spot XP, a newly learned spell or ability, or an item reward at a glance. At a shop, I want to know whether a purchase went through or my inventory is full.

Try `/xecho settings` to adjust the display. If you missed a message, check `/xecho history` for this session. If something isn't getting through, type `/xecho off` to restore normal chat routing. Native slash commands are still available.

With 0.3.34, a notice can wait while I'm in a menu. When I close it, combat actions already over eight seconds old are dropped so I don't get a replay of the fight. Banners and combat messages now have separate lanes.

Preserves native slash commands, choices and unrecognized text where possible. See [version notes](README.txt) and [patch history](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/AETHER-ECHO-CHANGELOG.md).

Copy `echo` into `Ashita/addons` and `/addon load echo` after other normal message listeners. Native reactive window sizing ON, minimum displayed lines 0, resize time 3 helps the old log collapse; this does not permanently remove the native renderer. Avoid running conflicting chat filters. Use `/xecho off` immediately if necessary.

[![Echo · Victory and rewards](../../docs/screenshots/07-echo-victory-rewards.png)](../../docs/screenshots/07-echo-victory-rewards.png)

I can see who won the fight and what dropped. This time it was 129 gil, hare meat and a rabbit hide. [View all nine screenshots](../../docs/screenshots/README.md)

## Commands
```text
/xecho settings
/xecho test
/xecho history
/xecho clear
/xecho help
/xecho on|off
/xecho hide on|off
/xecho world on|off
/xecho combat on|off
/xecho compact on|off
/xecho system on|off
/xecho status on|off
/xecho emotes on|off
/xecho font 48
/xecho seconds 9
/xecho opacity .96
/xecho height 1.8
/xecho battlex 95
/xecho battley 35
/xecho diagnose
/xecho trace on|off
/xecho reset
/addon unload echo
```
`/xecho strict` now directs users to `/chronicle npcquiet on|off`. Native `/echo` remains unchanged. Numeric examples are adjustable settings, not promised defaults. Some inventory patterns and new notifications need actual-game verification. Trace mode is for diagnostics only.

## Aether / XIRML compatibility
Echo works independently; Aether is optional. If using XIRML, `/xirml chat off` is necessary to keep native chat and slash input available to Echo. The Aether installer also sets this and excludes native chat windows from replacement. Do not run competing chat filters. Echo 0.3.29/0.3.30 fixed unload recovery and added diagnostics; 0.3.31/0.3.32 adjusted decoration; 0.3.33 defers notices behind menus and groups loot; 0.3.34 separates banner and combat lanes and expires deferred combat actions older than eight seconds. Original session history remains (600 entries). `/xecho diagnose` prints event/block/draw counts and the last fault. Actual 0.3.34 rendering is not confirmed. Real squad weapon skill configuration warnings are not interface bugs.
