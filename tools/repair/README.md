# XI Compatibility Repair

**Use this only if Aether and XIRML were already working before the December 18 Forever update.** For a fresh install, use the [Aether installer](../../AETHER-FOREVER-INSTALL.md). If your menus work, skip this utility.

1. Close the game and Ashita. Back up your Ashita configuration.
2. Extract the standalone ZIP. Copy the CMD and PS1 files together into your Ashita folder, beside the **addons** and **plugins** folders. In the full collection they’re under **tools/repair**.
3. Double-click **XI-Compatibility-Repair.cmd**. If asked, paste the full path to your own game's **ROM\119\51.DAT** without quotes. The script reads this file and never writes to it.
4. Look for **Repair complete** or **Already current**. Restart Ashita and check the main menu and Status. To undo a repair, close Ashita and copy the contents of the printed **rollback/compat-…** folder back into Ashita, preserving the folders.

## What changed

The confirmed December 18 fix matches XIRML’s English menu contract to the updated Forever file. Both game files are 4,315,296 bytes. Size alone cannot identify the right one.

| ROM/119/51.DAT | SHA-256 | FNV-1a 64 |
|---|---|---|
| Earlier | `df44e6c084723258fd8dc952f6289b39b6b6a39285f2ac1ad4f6d968569e523b` | `bad9bd62337089fd` |
| December 18 | `3c3f0503e5e5b3b43c111514052b8975822c292108f5e928afc3db6c68d2bcae` | `b14a48303b1de895` |

The utility accepts only the December 18 game file. It checks existing **data/contracts/en-US.json** files under **config/xirml**, **config/config/xirml** and **plugins/xirml** inside Ashita. It updates only the two earlier fingerprints in the DAT metadata. It doesn’t validate individual menu shapes or install missing resources.

**Unknown fingerprint or contract?** Stop and share the hash, file size and XIRML version after removing personal paths. Each new fingerprint needs separate validation against the menu layout before repair. Don’t edit hashes by hand or replace game files. Windows execution of the public utility still needs confirmation.
