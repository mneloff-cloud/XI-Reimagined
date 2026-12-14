# XI: Echo 0.3.28 — Inventory Cleanup

The goal is to move useful information out of the old chat log: separate player/party speech, readable combat alerts, progression/rewards, item and shop messages, and session history. Preserves native slash commands, choices and unrecognized text where possible. See [current test notes](README.txt).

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
