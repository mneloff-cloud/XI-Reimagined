# Client update from December 21

Close FFXI. If you use Hunts, disable and restore it through Forever before replacing any client files. Back up Ashita, then extract the client update into a temporary folder. Copy echo.lua, engage.lua and impact.lua from their folders into the matching folders inside Ashita/addons. Keep your settings. Restart, check each loaded version and enable Hunts last. To undo, disable Hunts first and restore the three saved files.

For older installs use the [full installation guide](README.md#installation). Install [optional gameplay mods](mods/README.md) separately using Forever Offline 0.5.0. Back up your world first.

- Echo 0.3.69 — Routes Hunts events and filters duplicate chat alongside XP chains.
- Engage 0.2.5 — A/Cross still attacks in the field. With XInput, B opens the menu and clicking the right stick checks a target. Try `/engage menu` or `/engage check`. Use `/engage checkbutton 6` for left stick, `7` for right or `-1` to disable the shortcut.
- Impact 0.4.33 — Reuses font and text measurements during combat.
