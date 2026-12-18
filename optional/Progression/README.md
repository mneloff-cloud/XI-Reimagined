# Streamlined Progression for XIFEdit 2.0.10

## Latest gameplay screenshots

[![progression menu](../../docs/screenshots/current/progression-menu.jpg)](../../docs/screenshots/current/progression-menu.jpg)

[![progression categories](../../docs/screenshots/current/progression-categories.jpg)](../../docs/screenshots/current/progression-categories.jpg)

[![inventory and titles](../../docs/screenshots/current/inventory-and-titles.jpg)](../../docs/screenshots/current/inventory-and-titles.jpg)

[![currency](../../docs/screenshots/current/currency.jpg)](../../docs/screenshots/current/currency.jpg)

[![connect](../../docs/screenshots/current/connect.jpg)](../../docs/screenshots/current/connect.jpg)



I wanted the character editor within reach of the controller. This optional patch adds a menu to NaturalGhast’s **XI Forever Character Editor**. Use only on your own local Forever Offline world. The original client and matching server module are required. Skip this for hosted worlds, visitors and co-op.

## Before installing

1. Install the current [Aether package](../../AETHER-FOREVER-INSTALL.md). Confirm the original editor already works with `/addon load xifedit` and `/xifedit`. If the server refuses access, stop. Check with your Forever distribution for the matching editor and `server/modules/custom/late/xifedit.lua`. Neither is redistributed here.
2. Close the game. Back up the world database, character progress and `Ashita/addons/xifedit`. Keep your backup outside Ashita. **Applying edits in the editor can permanently change your character.**
3. Extract the ZIP outside Ashita. In the full collection open `optional/Progression`. With Python 3.11 and its Windows launcher installed, double-click **INSTALL.cmd**. Enter the folder containing addons. The installer checks the exact original Lua file and saves the original under `xi-progression-backups`. For a dry run type `py -3 INSTALL.py --check` in that folder.
4. On subsequent updates repeat step 3. Already installed means no change. For a mismatch, leave the editor alone. A modified copy can report the same version.

## Playing

Load Aether and XIFEdit each session. With the main menu open press **LT/L2** on XInput or enter `/aether system`. Select **Streamlined Progression**. Use the D-pad to move, A/Cross to select and B/Circle to go back. Left/right adjusts eligible values. Check the review screen before confirming. Try backing out without saving first. `/xiprogression` opens the separate progression view. The editor also retains `/xifedit`.

If the panel stays empty, check both client and server versions, local ownership and write access to the editor folder. Keep xi_progression_state.txt private. To roll back, exit the game and restore the saved xifedit.lua to addons/xifedit. Restoring a script cannot reverse saved world changes.
