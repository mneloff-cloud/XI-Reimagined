# XI: Chronicle 0.7.3

I kept leaning forward to read NPC dialogue in the chat window. When I'm following a quest, I want to know who's talking and what they said without losing my place every time a new message comes in.

## Start here on Windows

**Updating?** If you have Chronicle 0.7.3, skip the file copy. Otherwise close FFXI and Ashita, save a backup of the chronicle folder outside Ashita and replace only `Ashita\addons\chronicle\chronicle.lua` with the file from the extracted ZIP. Keep your settings. Continue at step 3.

**Rollback:** Close the game and restore the saved Lua file and any settings you changed. On a first install, disable automatic loading and move the new folder out of Ashita.

### Fresh installation

You can use this on its own. No Python or XIRML setup is needed.

1. **Once:** Close the game. [Download the ZIP](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Chronicle-0.7.3.zip), right-click it and choose **Extract All**. In the complete package, open the extracted `addons` folder instead.
2. Open the Ashita v4 folder your Forever launcher uses. Back up any existing `chronicle` folder outside Ashita. Copy the whole `chronicle` folder into `Ashita\addons`. Check for `Ashita\addons\chronicle\chronicle.lua` with only one `chronicle` folder.
3. **When you play:** If you use Voices, load it first. After logging in, type `/addon load chronicle` in game chat and press Enter. Skip this command if your launcher already loads it.
4. **Check it:** Enter `/chronicle test`. A sample dialogue box should appear. Use `/chronicle settings` to adjust the text. Talk to an NPC with a choice and check that you can answer before trying cinematic mode.

If two dialogue boxes overlap, disable Balloon or another dialogue overlay. If a menu disappears, try `/chronicle cinematic off` and `/chronicle npcquiet off`.

To stop it, type `/addon unload chronicle`. If your launcher loads it automatically, disable that entry before your next session.

I use `/chronicle settings` to choose a layout, theme, and text size that work from the couch. If I miss a direction, I can open `/chronicle history` to reread it. Cinematic hiding is optional, and I still make choices through the game's menus.

New installations use the larger dialogue renderer. To keep an existing layout, try `/chronicle test` first. **`/chronicle verify` changes your settings** to the TV preset and shows a sample. Use it only if you want to switch. Try `/chronicle compact` for a smaller panel, `/chronicle auto` to adapt to dialogue, or `/chronicle comic` for speech bubbles. Return with `/chronicle classic`. Use `/chronicle fontinfo` to check rendering. Remove any personal paths from diagnostic logs before sharing.

## Commands

Enter one command at a time in game chat. Pick one option where you see `|`. Leave out the brackets around optional choices. The numbers are examples.

```text
/chronicle settings
/chronicle test [classic|compact|auto|comic|size]
/chronicle verify
/chronicle compact
/chronicle auto
/chronicle classic
/chronicle comic
/chronicle theme sovereign|midnight|dusk|slate
/chronicle font 90
/chronicle renderer pixels|story|direct|native|imgui
/chronicle fontinfo
/chronicle width .75
/chronicle bottom .30
/chronicle opacity .95
/chronicle delay 15
/chronicle speed 0
/chronicle history
/chronicle clear
/chronicle hide
/chronicle on|off
/chronicle extra on|off
/chronicle systems on|off
/chronicle combat on|off
/chronicle dismiss on|off
/chronicle npcquiet on|off
/chronicle cinematic on|off
/chronicle debug
/chronicle reset
/addon unload chronicle
```
Alias `/chr`. Choose one alternative separated by `|`; brackets mean optional. Restore native display with `npcquiet off`, `cinematic off` or unload. Renderer and text size vary across clients; newer modes and dialogue capture need live verification.
