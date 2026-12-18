# XI: Trace 0.1.3

Trace buffers writes, ignores internal squad panel traffic and recognizes more casting interruptions. Allow at least three seconds for a flush or unload Trace before reading XI-Trace.log. Review the log for private chat before sharing.

When a reward doesn't show up in Echo, my first question is what the client actually received. I made Trace so I could look at the message around the time it happened. I use the same approach when Impact misses a combat event or Chronicle skips a line.

## Start here on Windows

**Updating?** If you have Trace 0.1.3, skip the file copy. Otherwise close FFXI and Ashita, save a backup of the xitrace folder outside Ashita and replace only `Ashita\addons\xitrace\xitrace.lua` with the file from the extracted ZIP. Keep your settings. Continue at step 3.

**Rollback:** Close the game and restore the saved Lua file and any settings you changed. On a first install, disable automatic loading and move the new folder out of Ashita.

### Fresh installation

Use this only while troubleshooting. Leave it off during normal play.

1. **Once:** Close the game. [Download the ZIP](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Trace-0.1.3.zip), right-click it and choose **Extract All**. Open the extracted `addons` folder in either download.
2. Open the Ashita v4 folder your Forever launcher uses. Back up any existing `xitrace` folder outside Ashita. Copy the whole `xitrace` folder into `Ashita\addons`. Check for `Ashita\addons\xitrace\xitrace.lua` with only one `xitrace` folder.
3. **When you play:** Load last, after Echo if you use it. After logging in, type `/addon load xitrace` in game chat and press Enter. Skip this command if your launcher already loads it.
4. **Check it:** Reproduce the issue once, then type `/addon unload xitrace`. Open `XI-Trace.log` in the xitrace folder with Notepad. Look for the time you loaded Trace and the messages around the problem.

If there’s no log, check that Ashita loaded Trace and that you can save files in its folder. Remove names and private text before sharing a short excerpt.

To stop it, type `/addon unload xitrace`. If your launcher loads it automatically, disable that entry before your next session.

Logs are in `Ashita/addons/xitrace/XI-Trace.log`; rotation creates `XI-Trace.log.previous` at 8 MiB. Review logs before sharing. Ordinary chat is skipped, but captured names and system/NPC text may still be private. No events are modified.

## What the log can tell you

Trace appends a session header and records matching combat, status, inventory, reward, squad, zone and progression messages. It samples already-blocked routine damage once per message mode per minute. The blocked flag describes what Trace saw when its callback ran. It cannot confirm a packet-only notification or the final display. A write error stops logging. Close the add-on and check folder permissions before retrying.
