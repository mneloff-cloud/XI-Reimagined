# Native menu enlargement • optional TV patch

[Download XI-Native-Menu-TV-20261218.zip](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Native-Menu-TV-20261218.zip) · Development preview for Windows and Forever Offline

I use this for larger action rows on the TV. It changes the [Aether XIRML](../../compatibility/xirml/CREDITS.md) template only. It leaves combat, hotbars and trade alone.

**Skip this on the December 18 Aether package.** It already includes these larger action rows. The instructions below are for older matching templates.

## Install or update

1. Get [Aether menus working](../../AETHER-FOREVER-INSTALL.md). Close the game. Save a copy of `config/xirml/ui/templates/aether-action.rml` outside Ashita.
2. Extract outside Ashita, open `optional/Native-Menu-TV` in the collection or the standalone folder and run **ENLARGE-NATIVE-MENU.cmd**. Enter your Ashita path. Windows PowerShell checks the expected rows and prints the backup path. Stop on a mismatch.
3. Open the action menu after restarting. There is no separate load command. Repeat only if a later update replaces the template. An already enlarged template needs no changes.

## Rollback

Close the game. Restore the matching .before-tv backup as aether-action.rml. If text clips on your screen, use the original size.
