# XI: Echo 0.3.37 — Sovereign

I used to finish a fight and scroll back through a wall of combat text just to find out what dropped. I'd like to get through most of a session without needing that window.

## Start here on Windows

Install Echo separately even if you just installed Wayfinder. If you have an older Echo version, follow steps 1 and 2 to update it. For Echo alone you can skip XIRML, Python and Aether.

1. **Once:** Close the game. [Download the ZIP](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Echo-0.3.37-Sovereign-Public.zip), right-click it and choose **Extract All**. In the complete package, open the extracted `addons` folder instead.
2. Open the Ashita v4 folder your Forever launcher uses. Back up any existing `echo` folder outside Ashita. Copy the whole `echo` folder into `Ashita\addons`. Check for `Ashita\addons\echo\echo.lua` with only one `echo` folder.
3. **When you play:** Load after Voices and other dialogue listeners. If XIRML is running, type `/xirml chat off` before loading Echo. After logging in, type `/addon load echo` in game chat and press Enter. Skip this command if your launcher already loads it.
4. **Check it:** Close any menus, enter `/xecho test` and look for sample messages. Try `/xecho history` to review the session.

If chat disappears, use `/xecho off` immediately. Disable competing chat filters. Try `/xecho on`, then `/xecho diagnose` to see counts and the last fault. To help the old log collapse, set Reactive Window Sizing to On, Minimum Lines to 0 and Resize Time to 3.

To stop it, type `/addon unload echo`. If your launcher loads it automatically, disable that entry before your next session.

I use Chronicle for NPC dialogue and Impact for the hits themselves. Echo gives player and party conversations, combat and status alerts, and important system notices room of their own. I want to spot XP, a newly learned spell or ability, or an item reward at a glance. At a shop, I want to know whether a purchase went through or my inventory is full.

Try `/xecho settings` to adjust the display. If you missed a message, check `/xecho history` for this session. If something isn't getting through, type `/xecho off` to restore normal chat routing. Native slash commands are still available.

This keeps the 0.3.34 fixes. A notice can wait while I'm in a menu. When I close it, combat actions already over eight seconds old are dropped so I don't get a replay of the fight. Banners and combat messages now have separate lanes.

Preserves native slash commands, choices and unrecognized text where possible. See [version notes](README.txt) and [patch history](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/AETHER-ECHO-CHANGELOG.md).

## What's new in 0.3.37

Sovereign updates notification lettering, history and settings to match Aether. You can still use Echo on its own. Try `/xecho test`, then open `/xecho history` and `/xecho settings` to see the changes.

The Quiet Ledger changes from 0.3.36 filter recognized background records that Forever sends through chat for Squads and Gambits. Actual warnings, player conversations and native choices should still come through. If something goes missing, use `/xecho off` and compare the original chat. The screenshots below show earlier gameplay.

### Earlier Vana’diel styling

Matching dark teal party dialogue, crystal/gold trim, simpler speech headings, and context-aware `SPOILS OF BATTLE` / `ADVENTURE REWARDS` titles. The 0.3.34 notification routing and filters are retained: menu-deferred notices, separate banner/combat lanes and stale combat-action expiry. Aether is optional. The standalone ZIP contains only Echo.

| Party chat during combat | Victory and party chatter |
|---|---|
| [![Party dialogue overlay during combat](../../docs/screenshots/echo/01-party-conversation.png)](../../docs/screenshots/echo/01-party-conversation.png) | [![Victory and adventure rewards with party chatter](../../docs/screenshots/echo/02-victory-and-rewards.png)](../../docs/screenshots/echo/02-victory-and-rewards.png) |

### After the fight

I can see the reward summary below the victory banner while the action finishes.

| Loot summary | Rewards during spell effects |
|---|---|
| [![Adventure reward summary and victory banner](../../docs/screenshots/echo/03-loot-summary.png)](../../docs/screenshots/echo/03-loot-summary.png) | [![Party spell effects with victory and reward notices](../../docs/screenshots/combined/02-battle-victory.png)](../../docs/screenshots/combined/02-battle-victory.png) |

[View all 24 screenshots](../../docs/screenshots/README.md)

## Commands

Enter one command at a time in game chat. Pick one option where you see `|`. Leave out the brackets around optional choices. The numbers are examples.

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
Echo works independently; Aether is optional. If using XIRML, `/xirml chat off` is necessary to keep native chat and slash input available to Echo. The Aether installer also sets this and excludes native chat windows from replacement. Do not run competing chat filters. Echo 0.3.29/0.3.30 fixed unload recovery and added diagnostics; 0.3.31/0.3.32 adjusted decoration; 0.3.33 defers notices behind menus and groups loot; 0.3.34 separates banner and combat lanes and expires deferred combat actions older than eight seconds. Original session history remains (600 entries). `/xecho diagnose` prints event/block/draw counts and the last fault. Actual 0.3.37 rendering is not confirmed. Real squad weapon skill configuration warnings are not interface bugs.
