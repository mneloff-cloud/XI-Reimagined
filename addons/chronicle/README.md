# XI: Chronicle 0.7.15

[Current 0.5.7 progression](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Reimagined-Progression-0.5.7.zip) · [Setup and upgrade](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/PROGRESSION.md) · [Reward catalog](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/REWARDS.md)

Expanded Vana’diel 0.2.8 · Coliseum 0.3.2 · Hunts, Camps and Legends 0.5.7.5. For this release, install the progression client after the base integrations. Do not apply earlier R2 files afterward. The original download instructions below apply to earlier builds. [Chronicle progression edition](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Chronicle-0.7.15-Progression.zip). Load Chronicle before the first match for Coliseum introductions. Tagged lines fall back to normal chat without the overlay.

**December 19** · The December 19 package keeps the 0.7.15 dialogue and shop positioning behavior. Use `/chronicle settings` to adjust placement. Check NPC and shop dialogue at your resolution. Gameplay confirmation is pending. [Update guide](../../DEC19-UPDATE.md)

**December 18** · This build changes how Chronicle holds live conversations and shop greetings on screen. The positioning fix is **awaiting gameplay confirmation**. Keep your existing settings when updating.

## Latest gameplay screenshots

[![npc dialogue](../../docs/screenshots/current/npc-dialogue.jpg)](../../docs/screenshots/current/npc-dialogue.jpg)

[![lore compendium](../../docs/screenshots/current/lore-compendium.jpg)](../../docs/screenshots/current/lore-compendium.jpg)

[![inn dialogue](../../docs/screenshots/current/inn-dialogue.jpg)](../../docs/screenshots/current/inn-dialogue.jpg)

[![shop dialogue](../../docs/screenshots/current/shop-dialogue.jpg)](../../docs/screenshots/current/shop-dialogue.jpg)

[![npc conversation](../../docs/screenshots/current/npc-conversation.jpg)](../../docs/screenshots/current/npc-conversation.jpg)



[Project home](../../README.md) · [Gameplay gallery](../../docs/screenshots/README.md)

## Story and lore

Read NPC dialogue, revisit discoveries in the Lore Compendium and optionally hear narration through Voices.


Merchant greetings can now stay in the dialogue panel while transaction screens and choices keep native input. From 0.7.12 back up and replace only `chronicle.lua` with the game closed.

You can open the Lore archive manually in battle. Automatic entries still have combat checks. This update also adjusts dialogue handling around shops and trade.

**From 0.7.10** close the game, back up the folder and replace only `chronicle.lua`. The full update below is for older or incomplete installations.

Open the **Lore Compendium** with `/chronicle lore compendium` or RB/R1 in Aether’s main menu. Use `/chronicle lore archive` to revisit discoveries and `/chronicle lore close` to exit. Keep saved settings for visits and discoveries. [Lore sources](LORE-SOURCES.md) may contain spoilers.

For automatic narration load Voices 0.5.4 and start its companion first. Test `/xiv test`, then use `/chronicle lore voice on` and `/chronicle lore archivevoice on`. Use off in place of on to silence either. Text works without audio. Use `/chronicle test` for a preview. The verify command changes your display preset.

I kept leaning forward to read NPC dialogue in the chat window. When I'm following a quest, I want to know who's talking and what they said without losing my place every time a new message comes in.

[![Location discovery and lore in Southern San d’Oria](../../docs/screenshots/chronicle/location-discovery.png)](../../docs/screenshots/chronicle/location-discovery.png)

| Speaking with a gate guard | Original dialogue choices |
|---|---|
| [![Speaking with a gate guard](../../docs/screenshots/chronicle/npc-dialogue.png)](../../docs/screenshots/chronicle/npc-dialogue.png) | [![Original dialogue choices](../../docs/screenshots/chronicle/native-choices.png)](../../docs/screenshots/chronicle/native-choices.png) |

I can read the conversation in Chronicle and still use the game’s original choices.

<details>
<summary>See the Interact prompt before a conversation</summary>

[![Field interaction prompt at the gate](../../docs/screenshots/combined/interact.png)](../../docs/screenshots/combined/interact.png)

</details>

## Start here on Windows

**Updating?** Close the game. Back up your add-on and settings outside Ashita. Merge every supplied Lua file in `chronicle` into `Ashita/addons/chronicle` and place the included `aether/xi_focus.lua` in `Ashita/addons/aether`. Keep all other files. Restore your copies to roll back. If the shared file is missing the add-on cannot start.

### Fresh installation

Both the standalone ZIP and full collection include the required helper. Copy `aether/xi_focus.lua` to `Ashita/addons/aether/xi_focus.lua`, creating that folder if needed. You can skip loading Aether, Python and XIRML.

1. **Once:** Close the game. [Download the ZIP](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Chronicle-0.7.15-Dec19.zip), right-click it and choose **Extract All**. Open the extracted `addons` folder in either download.
2. Open the Ashita v4 folder your Forever launcher uses. Back up any existing `chronicle` folder outside Ashita. Copy the whole `chronicle` folder into `Ashita\addons`. Check for `Ashita\addons\chronicle\chronicle.lua` with only one `chronicle` folder.
3. **When you play:** If you use Voices, load it first. After logging in, type `/addon load chronicle` in game chat and press Enter. Skip this command if your launcher already loads it.
4. **Check it:** Enter `/chronicle test`. A sample dialogue box should appear. Use `/chronicle settings` to adjust the text. Talk to an NPC with a choice and check that you can answer before trying cinematic mode.

If two dialogue boxes overlap, disable Balloon or another dialogue overlay. If a menu disappears, try `/chronicle cinematic off` and `/chronicle npcquiet off`.

To stop it, type `/addon unload chronicle`. If your launcher loads it automatically, disable that entry before your next session.

I use `/chronicle settings` to choose a layout, theme, and text size that work from the couch. If I miss a direction, I can open `/chronicle history` to reread it. Cinematic hiding is optional, and I still make choices through the game's menus.

New installations use the larger dialogue renderer. To keep an existing layout, try `/chronicle test` first. **`/chronicle verify` changes your settings** to the TV preset and shows a sample. Use it only if you want to switch. Try `/chronicle compact` for a smaller panel, `/chronicle auto` to adapt to dialogue, or `/chronicle comic` for speech bubbles. Return with `/chronicle classic`. Use `/chronicle fontinfo` to check rendering. Remove any personal paths from diagnostic logs before sharing.

## Reading the Compendium

Use the D-pad to choose a category. A opens the list and then the entry. Up/down moves one entry, left/right or LB/RB skips five in a list, and B goes back. On the detail page A advances to the next entry. On a keyboard use arrows, Enter and Escape. Close other custom panels first.

Discovery narration and reading saved entries have separate switches. To listen, start the Voices companion and load the Voices add-on. Use `/xiv stop` to interrupt speech. If you only want text, turn both voice options off.

## Commands

Enter one command at a time in game chat. Pick one option where you see `|`. Leave out the brackets around optional choices. The numbers are examples.

```text
/chronicle settings
/chronicle lore compendium
/chronicle lore archive
/chronicle lore source
/chronicle lore close
/chronicle lore on|off
/chronicle lore voice on|off
/chronicle lore archivevoice on|off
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

## Technical references

[Ashita example](https://github.com/AshitaXI/example), [ItemWatch](https://github.com/AshitaXI/Ashita-v4beta/tree/main/addons/itemwatch) and [Balloon for Ashita](https://github.com/onimitch/ffxi-balloon-ashitav4) informed overlay, NPC and prompt handling. See [lore sources](LORE-SOURCES.md) for local history and geography.
