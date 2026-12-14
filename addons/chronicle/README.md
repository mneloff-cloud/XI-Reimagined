# XI: Chronicle 0.6.5

Designed to make NPC conversations feel like a traditional Final Fantasy dialogue box instead of a chat log. Large TV-friendly type, speaker names, classic/comic layouts, optional cinematic UI hiding and recent dialogue history. Native choices remain under game control. See [development notes](README.txt) for prior behavior and tests.

Copy `chronicle` into `Ashita/addons`, disable Balloon if it conflicts, and `/addon load chronicle`. Preview with `/chronicle test`. Test real NPC choices before enabling quiet/cinematic options.

## Commands
```text
/chronicle settings
/chronicle test [comic|size]
/chronicle classic
/chronicle comic
/chronicle theme midnight|dusk|slate
/chronicle font 90
/chronicle renderer direct|native|imgui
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
