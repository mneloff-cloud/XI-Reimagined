# XI: Echo 0.3.28 — Inventory Cleanup

I used to finish a fight and scroll back through a wall of combat text just to find out what dropped. I'd like to get through most of a session without needing that window.

I use Chronicle for NPC dialogue and Impact for the hits themselves. Echo gives player and party conversations, combat and status alerts, and important system notices room of their own. I want to spot XP, a newly learned spell or ability, or an item reward at a glance. At a shop, I want to know whether a purchase went through or my inventory is full.

Try `/xecho settings` to adjust the display. If you missed a message, check `/xecho history` for this session. If something isn't getting through, type `/xecho off` to restore normal chat routing. Native slash commands are still available.

Preserves native slash commands, choices and unrecognized text where possible. See [current test notes](README.txt).

Copy `echo` into `Ashita/addons` and `/addon load echo` after other normal message listeners. Native reactive window sizing ON, minimum displayed lines 0, resize time 3 helps the old log collapse; this does not permanently remove the native renderer. Avoid running conflicting chat filters. Use `/xecho off` immediately if necessary.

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
/xecho trace on|off
/xecho reset
/addon unload echo
```
`/xecho strict` now directs users to `/chronicle npcquiet on|off`. Native `/echo` remains unchanged. Numeric examples are adjustable settings, not promised defaults. Some inventory patterns and new notifications need actual-game verification. Trace mode is for diagnostics only.
