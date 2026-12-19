# XI Compatibility Repair v2

## Update an existing December 18 installation

Close FFXI and Ashita. Extract the contents of the Recovery v2 ZIP directly into Ashita beside **addons**. From the collection, copy the contents of **tools/repair** there. Keep the scripts and manifest together.

1. If the DAT change broke your menus, run **XI-Compatibility-Repair.cmd** first. Skip this step if the contract is already corrected.
2. Run **XI-Oh-Shit-Repair.cmd** for public Aether 0.7.41 and optional Jump 0.1.2. Type **YES** only if you already use Jump in local Forever Offline and accept the collision risk. Skip Jump otherwise.
3. Check the messages. Unknown DATs stop repair. Missing, customized or unknown Lua files are skipped. Already updated files need no action. Back up local edits before using a full add-on download instead.
4. To undo the latest Lua repair, close the game and run **XI-Oh-Shit-Restore.cmd**. It checks current files and backups in **rollback/XI-Hotfix2**. If a file changed, compare it with the backup manually. This leaves the DAT correction intact.

## Contract repair only

**Use this only if Aether and XIRML were already working before the December 18 Forever update.** For a fresh install, use the [Aether installer](../../AETHER-FOREVER-INSTALL.md). If your menus work, skip this utility.

1. Close the game and Ashita. Back up your Ashita configuration.
2. Extract the standalone ZIP. Copy all CMD and PS1 files and hotfix-manifest.json together into your Ashita folder, beside the **addons** and **plugins** folders. In the full collection they’re under **tools/repair**.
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
