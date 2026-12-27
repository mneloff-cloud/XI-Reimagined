# XI: Echo 0.3.70

[Download Echo 0.3.70](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Echo-0.3.70.zip) · [Current 0.5.7 progression](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Reimagined-Progression-0.5.7.zip) · [Setup and upgrade](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/PROGRESSION.md) · [Reward catalog](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/REWARDS.md)

Coliseum victories, awards and marks use reward notices. Other Coliseum messages use quest notices.

## Earlier release and setup reference

Routes Hunts events and filters duplicate chat alongside XP chains.

Combat notices get more time on screen and a fallback position during battle. XP chain effects remain enabled. Use `/xecho combat on` if needed. [Update and rollback](../../DEC21-UPDATE.md)

**December 19** · **XP Impact** gives XP and limit points their own animated display. Awards rise and pulse, with up to three visible at once. The emphasis grows through chain 10 and the label keeps counting after that. Echo pairs matching chat and packet receipts to avoid double popups. You don’t need Impact for this. Load Echo before using Aether’s **Echo notifications** controls. Try `/xecho test` for a sample and check real chains in battle. [Update guide](../../DEC19-UPDATE.md)

Echo 0.3.69 routes recognized recruitment receipts, including arrivals and departures, to squad notices. If you miss one, check `/xecho history` or use `/xecho off` to compare native chat.

Developmental public update. Independent Windows and in-game confirmation is pending. [Client update for December 21 installs](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Reimagined-Gameplay-Client-Update.zip) · [Update and rollback instructions](../../DEC19-UPDATE.md)

**December 18** · Side notices have more room and larger minimum text. When a menu closes, Echo skips expired notices and avoids replaying ones already shown. Check `/xecho history` if you missed a message.

## Latest gameplay screenshots

[![party message](../../docs/screenshots/current/party-message.jpg)](../../docs/screenshots/current/party-message.jpg)

[![party dialogue](../../docs/screenshots/current/party-dialogue.jpg)](../../docs/screenshots/current/party-dialogue.jpg)

[![pull notification](../../docs/screenshots/current/pull-notification.jpg)](../../docs/screenshots/current/pull-notification.jpg)

[![combat notification](../../docs/screenshots/current/combat-notification.jpg)](../../docs/screenshots/current/combat-notification.jpg)

[![level notification](../../docs/screenshots/current/level-notification.jpg)](../../docs/screenshots/current/level-notification.jpg)

[![party feedback](../../docs/screenshots/current/party-feedback.jpg)](../../docs/screenshots/current/party-feedback.jpg)

[![quest notification](../../docs/screenshots/current/quest-notification.jpg)](../../docs/screenshots/current/quest-notification.jpg)



[Project home](../../README.md) · [Gameplay gallery](../../docs/screenshots/README.md)

## Adventure feedback without the chat wall

Follow battle alerts, party dialogue, rewards and your Adventure Ledger while keeping the field visible.



I shortened the wait for temporary notices and drop stale ones when a menu closes. Keep the Ledger files. From 0.3.47 replace only `echo.lua` with the game closed.

I moved notices toward the left to leave more room for my character and the party display. Check your own layout with `/xecho settings`.

**From 0.3.46** close the game, back up the folder and replace only `echo.lua`. The full update below is for older or incomplete installations.

Open the **Adventure Ledger** with `/xecho summary` or LB/L1 in Aether’s main menu. Use `/xecho history` to revisit messages. Lifetime counters depend on what Echo has seen. Journal progress uses Atlas’s local export. Preserve the xi-ledger files under `config/addons`. If notices disappear, try `/xecho test` or restore normal routing with `/xecho off`.

I used to finish a fight and scroll back through a wall of combat text just to find out what dropped. I'd like to get through most of a session without needing that window.

## Start here on Windows

**Updating?** Close the game. Back up your add-on and settings outside Ashita. Merge every supplied Lua file in `echo` into `Ashita/addons/echo` and place the included `aether/xi_focus.lua` in `Ashita/addons/aether`. Keep all other files. Restore your copies to roll back. If the shared file is missing the add-on cannot start.

### Fresh installation

Both the standalone ZIP and full collection include the required helper. Copy `aether/xi_focus.lua` to `Ashita/addons/aether/xi_focus.lua`, creating that folder if needed. You can skip loading Aether, Python and XIRML.

1. **Once:** Close the game. [Download the ZIP](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Echo-0.3.69.zip), right-click it and choose **Extract All**. Open the extracted `addons` folder in either download.
2. Open the Ashita v4 folder your Forever launcher uses. Back up any existing `echo` folder outside Ashita. Copy the whole `echo` folder into `Ashita\addons`. Check for `Ashita\addons\echo\echo.lua` with only one `echo` folder.
3. **When you play:** Load after Voices and other dialogue listeners. If XIRML is running, type `/xirml chat off` before loading Echo. After logging in, type `/addon load echo` in game chat and press Enter. Skip this command if your launcher already loads it.
4. **Check it:** Close any menus, enter `/xecho test` and look for sample messages. Try `/xecho history` to review the session.

If chat disappears, use `/xecho off` immediately. Disable competing chat filters. Try `/xecho on`, then `/xecho diagnose` to see counts and the last fault. To help the old log collapse, set Reactive Window Sizing to On, Minimum Lines to 0 and Resize Time to 3.

To stop it, type `/addon unload echo`. If your launcher loads it automatically, disable that entry before your next session.

I use Chronicle for NPC dialogue and Impact for the hits themselves. Echo gives player and party conversations, combat and status alerts, and important system notices room of their own. I want to spot XP, a newly learned spell or ability, or an item reward at a glance. At a shop, I want to know whether a purchase went through or my inventory is full.

Try `/xecho settings` to adjust the display. If you missed a message, check `/xecho history` for this session. If something isn't getting through, type `/xecho off` to restore normal chat routing. Native slash commands are still available.

A notice can wait while I'm in a menu. When I close it, combat actions already over eight seconds old are dropped so I don't get a replay of the fight. Banners and combat messages now have separate lanes.

Preserves native slash commands, choices and unrecognized text where possible. See [patch history](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/AETHER-ECHO-CHANGELOG.md).

## Where messages appear

I left space for the character, target and lower-right party HUD. When the side columns fill up, extra notices wait for room. I still need to check the spacing in live play at different resolutions. Try `/xecho placement side`, then `/xecho test`. Use `/xecho placement legacy` for the earlier layout. Battle X and Y adjustments apply to legacy placement.

Echo filters recognized internal Forever records and routes rewards separately. Important squad warnings can still appear. If something seems missing, try `/xecho off` and compare the original chat. The screenshots show an earlier layout.

| Squad notice and party dialogue | Field notifications and party chat |
|---|---|
| [![Squad notice and party dialogue](../../docs/screenshots/echo/squad-dialogue.png)](../../docs/screenshots/echo/squad-dialogue.png) | [![Field notifications and party chat](../../docs/screenshots/echo/field-notifications.png)](../../docs/screenshots/echo/field-notifications.png) |

| Party chat beside the minimap | Spellcasting notice in the field |
|---|---|
| [![Party chat beside the minimap](../../docs/screenshots/echo/party-chat.png)](../../docs/screenshots/echo/party-chat.png) | [![Spellcasting notice in the field](../../docs/screenshots/echo/casting.png)](../../docs/screenshots/echo/casting.png) |

| Party status and the call for help | Knockout and return-home prompt |
|---|---|
| [![Party status and the call for help](../../docs/screenshots/echo/battle-notifications.png)](../../docs/screenshots/echo/battle-notifications.png) | [![Knockout and return-home prompt](../../docs/screenshots/echo/knockout.png)](../../docs/screenshots/echo/knockout.png) |

### After the fight

I can see the reward summary below the victory banner while the action finishes.

| Adventure Ledger rewards | Adventure Ledger locations |
|---|---|
| [![Adventure Ledger rewards](../../docs/screenshots/echo/ledger-rewards.png)](../../docs/screenshots/echo/ledger-rewards.png) | [![Adventure Ledger locations](../../docs/screenshots/echo/ledger-locations.png)](../../docs/screenshots/echo/ledger-locations.png) |

Earlier victory and reward display

[![Victory and rewards](../../docs/screenshots/echo/02-victory-and-rewards.png)](../../docs/screenshots/echo/02-victory-and-rewards.png)

[View the screenshot gallery](../../docs/screenshots/README.md)

## Using the Adventure Ledger

Open `/xecho summary` with chat closed afterward. Left/right or LB/RB switches between Overview, Combat, Progress, Exploration, Rewards and History. Up/down moves through pages. A advances a tab and B backs out. In History, X asks to clear session messages. A confirms and B cancels. The separate `/xecho clear` command clears messages immediately.

For Journal progress, use [Atlas](../../optional/Atlas/README.md) and load Journal. Keep the files named xi-ledger under config/addons when updating.

## Commands

Enter one command at a time in game chat. Pick one option where you see `|`. Leave out the brackets around optional choices. The numbers are examples.

```text
/xecho settings
/xecho test
/xecho summary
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
/xecho placement side|legacy
/xecho battlex 95
/xecho battley 35
/xecho diagnose
/xecho trace on|off
/xecho reset
/addon unload echo
```
`/xecho strict` now directs users to `/chronicle npcquiet on|off`. Native `/echo` remains unchanged. Numeric examples are adjustable settings, not promised defaults. Some inventory patterns and new notifications need actual-game verification. Trace mode is for diagnostics only.

## Using XIRML

Use `/xirml chat off` so Echo can receive native text. The Aether installer sets this too. Keep other chat filters off while testing. Use `/xecho diagnose` to see event, block and draw counts and the last fault. The updated layout and message handling need live testing.
