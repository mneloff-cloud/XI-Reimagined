# Optional TV binding editor V2 for tCrossBar 2.21

I made the binding window easier to read from the couch. This changes the editor text, buttons and panels. It leaves your hotbar icon scale, palettes and macro bindings alone. Advanced appearance controls still use the mouse.

[![Hotbar and combat commands](../../docs/screenshots/current/combat-effects-hotbar.jpg)](../../docs/screenshots/current/combat-effects-hotbar.jpg)

This shows the hotbar during combat. The TV patch enlarges the binding editor.

**Looking for Attack?** [Engage](../../addons/engage/README.md) already binds A/Cross in the field on XInput. Install this patch only if you want a bigger editor.

## Fresh installation

1. You need [ThornyFFXI’s tCrossBar](https://github.com/ThornyFFXI/tCrossBar) already working in Ashita. Check that `Ashita\addons\tCrossBar\tCrossBar.lua` says version 2.21. Skip this patch for any other version.
2. Close FFXI and Ashita. Back up your tCrossBar add-on folder, configuration and macros outside Ashita.
3. Extract the ZIP outside Ashita. In the complete package open `optional\tCrossBar-TV`. Double-click **Install-TV-V2-Upgrade.cmd**. Paste the path to your **Ashita folder** when asked. It should contain `addons`.
4. Look for **TV v2 installed**. Save the two backup names printed in the window. Restart and open your usual binding editor. Check text size and confirm your existing bindings still work. For larger hotbar icons, use `/tc`, choose **Scale** and then **Apply**. Single and double layouts have separate scales.

## Update from V1

Use the same installer once. A complete V1 installation can go directly to V2. If V2 is already installed, skip this step. If the script reports a partial patch or unexpected layout, stop. Restore both matching 2.21 files from one backup before trying again. Never replace the entire tCrossBar configuration to fix the editor.

## Rollback

With the game closed, open `Ashita\addons\tCrossBar`. Find the matching pair of `.xi-tv2-…bak` files from this run. Copy them to a temporary folder and rename the copies to `bindinggui.lua` and `controller.lua`. Copy these two files back over the patched versions. Keep the backups.

## Credits and testing

ThornyFFXI created tCrossBar. This optional patch adapts its binding editor. Keep the [upstream MIT notice](LICENSE-tCrossBar.txt) and the [GPL text](LICENSE-GPL-3.0.txt) for Ashita components carrying the Ashita Development Team’s GPL-3.0-or-later notice. The original add-on is distributed separately.

Tested with PowerShell 7 on Linux using upstream 2.21 files and a simulated V1 layout. Windows PowerShell, controller input and in-game sizing still need testing.
