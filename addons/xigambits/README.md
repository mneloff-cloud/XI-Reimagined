# Gambit Library 1.1.1 · December 20 development preview

Choose a squad member, browse builds for their job and inspect the rules before saving or assigning. The original Gambits editor remains available.

## Installation

1. Close the game. Back up Aether, Gambits, xigambits, personal imports, settings and server rule sets. Use Forever Offline with Ashita v4, Squads and the installed Gambits editor. This release uses Gambits/share_code.lua and Gambits/squad_editor.lua from Forever. The reference editor version is 0.4.64.
2. Extract to a temporary directory. For a new install, follow the collection’s AETHER-FOREVER-INSTALL.md first. For a December 19 install, merge the supplied addons/aether files together and copy addons/xigambits into Ashita/addons. Preserve your imports, XIRML setup and settings. The standalone library ZIP requires Aether’s xi_focus.lua helper. Use the update ZIP for the new Aether menu entry.
3. Start the game. Load Gambits and Aether as usual, then enter /addon load xigambits. To load automatically, add that line once after the existing loads in your Ashita startup script.
4. Open Squad Management from Aether and select **Gambit Library**, or use /xigambits. If members do not appear, check that the matching Forever server is running and close competing interfaces.

## Controller and files

Use the D-pad to select a row and left or right to move five rows. A/Cross confirms and B/Circle returns by default. Choose **Controller setup** to swap those buttons. The library adds no field shortcut. Use /xigambits close to dismiss it.

Put plain text files inside Ashita/addons/xigambits/imports. Use simple filenames with a .txt extension and one complete GS share code per line. Select a member, then **Refresh builds**. The library reads up to 40 import files, skips files over 256 KiB and displays up to 100 unique codes. No build codes are bundled. Export a Rule Set from the Forever Gambits editor or use a trusted shared build. Keep personal files in imports.

**View rules** previews a build. **Use this build** starts guided saving and assignment. **Save copy only** leaves the selected member unchanged. Check the result before retrying. Use the original editor for gear or alliance bindings and unsupported codes. Importing a file does not automatically assign an entire squad.

## Rollback

Close the game, remove the xigambits startup line if added and restore both backed-up Aether files. Keep personal imports. Restoring client files does not undo saved server assignments. Use the original editor to restore those choices.
