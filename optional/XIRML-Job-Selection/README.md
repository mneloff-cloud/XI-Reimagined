# Optional XIRML job selection

This two-column template is for the English XIRML job selection menu. Install Aether and verify your regular menus first. This installer does not change your game DAT.

1. Close FFXI and Ashita. Back up Ashita/config/xirml outside the game.
2. Extract this folder, run Install.cmd and enter the Forever folder that contains Ashita. Keep the RML file next to Install.ps1. Stop if the installer cannot identify the job menu.
3. Restart and check both columns. The public installer still needs Windows and in-game testing.

Before reinstalling the base Aether contract or to undo this change, close the game. From config/xirml/job-select-backup-* restore settings.ini to config/xirml and en-US.json to config/xirml/data/contracts. Restore the previous aether-job-select.rml to config/xirml/ui/templates or remove only that new template if there was none. Apply this optional step last.

Adapted for XI: Reimagined on December 21, 2026 from [XIRML by sruon](https://github.com/sruon/xirml). See [credits](CREDITS.md) and [GPLv3](LICENSE-GPL-3.0.txt).
