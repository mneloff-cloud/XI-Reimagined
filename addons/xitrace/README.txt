START HERE: Open README.md in this folder with Notepad for the current setup steps.
Or read them online at https://github.com/mneloff-cloud/XI-Reimagined/blob/main/addons/xitrace/README.md
The notes below include earlier development instructions. Follow the current guide for installation.

XI: Trace 0.1.2 - expanded passive diagnostic logger for Ashita v4

1. /addon unload xitrace (if loaded)
2. Extract xitrace into Ashita/addons, overwrite only xitrace.lua and README.txt.
3. /addon load xitrace (after Echo)
4. Play normally, then upload Ashita/addons/xitrace/XI-Trace.log.

No changes to Echo, Impact, Chronicle, Voices or other addons. Existing log is
appended to, not overwritten. A version header marks the new session.

Captures skillchains, shadow absorption, counters, evasion, sleep, spell and
status messages, sales and purchases, squad notices, rewards, chest messages,
regional and zone notices, countdowns and damage. Already-blocked routine
numerical damage is sampled once per message mode per minute to reduce disk
work. All matched unblocked damage and other categories are retained. Ordinary
player chat channels are skipped. Other unmatched messages are not recorded.
No incoming event fields are changed. No UI or chat messages are injected.
The blocked flag describes the callback snapshot, not the final game state.
Review logs before sharing: names and matching NPC/system text may be present.
At 8 MiB, log rotates into XI-Trace.log.previous (send both if necessary).
The file is flushed per captured record; a write error disables logging.
No game restart is required. /addon unload xitrace stops logging.

0.1.2: Adds targeted capture of item discard, failed acquisition, lost items,
XP/LP text, learning/level-up messages and personal defeat wording. Ordinary
player chat channels remain excluded. This does not inspect XP packets and
cannot prove a packet-only notification displayed. No changes to filtering.
