# Aether on Forever Offline

> **New player? [Start here: a single step-by-step setup guide](START-HERE.md).** If you already see **Compatibility checks passed**, go straight to [Apply Aether](#apply-aether-after-a-successful-check). The check itself does not install anything. Forever 0.5.10 and other unlisted builds are not officially validated. A matching XIRML build is required for your actual Ashita version.

[Current 0.5.7 progression](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Reimagined-Progression-0.5.7.zip) · [Setup and upgrade](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/PROGRESSION.md) · [Reward catalog](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/REWARDS.md)

Expanded Vana’diel 0.2.8 · Coliseum 0.3.2 · Hunts, Camps and Legends 0.5.7.5. For this release, install the progression client after the base integrations. Do not apply earlier R2 files afterward. The original download instructions below apply to earlier builds.

[Dual edition setup](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/FOREVER.md) · Use the Dual 1 installer for Forever 0.5.7. The owner verified the menu contract in game. Use the optional Job Selection patch last. Legacy recovery scripts are for older builds.

[Optional two-column job menu](optional/XIRML-Job-Selection/README.md) · Apply last after the base install.

**December 20** adds Gambit Library under Squad Management. Install the separate xigambits folder and load it after Forever Gambits for this entry. [Installation and rollback](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/DEC20-UPDATE.md).

Aether 0.7.44 reorganized Squad Management and adds Camp level ranges and a reference level. Open a member’s **Character & equipment** screen to browse slots, read available item descriptions and manage Auto-equip locks. Use the Lore and Ledger buttons to switch members. Advanced gear management still uses the native squad interface. Full attributes and equipment textures aren’t included.

Under **Add-on settings**, choose **Tactical menu size** (80–130%). This affects the field panel. The build also adjusts the Journal layout and allows mounted access in supported states.

Developmental public update. Independent Windows and in-game confirmation is pending. [December 20 update for December 19 installs](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Reimagined-Dec21-Update.zip) · [Update and rollback instructions](DEC20-UPDATE.md)


**Menus stopped working after the December 18 update?** If XIRML and Aether were already installed, use [XI Compatibility Repair](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Compatibility-Repair-v2.zip) and follow the [repair guide](tools/repair/README.md). New users can go straight to the normal installer below. It checks the contract and recognizes both validated 4,315,296-byte versions of `ROM/119/51.DAT`. Unknown fingerprints require validation first. The smaller alternate profile remains experimental. Skip the trade test on the new DAT.

[Get Aether 0.7.46](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/dual-1/XI-Aether-0.7.46-Dual-1.zip) · [Commands and controller guide](addons/aether/README.md) · [Rollback](#rollback)

- **First installation or missing menus** — [Start with step 1](#1-find-ashita-and-back-it-up). Use the latest ZIP only. Aether includes the XIRML theme and templates. You supply the compatible plugin.
- **Working Aether installation** — Use the file list below. Earlier build names are versions of Aether. No patch chain is required.
- **Already updated** — [Start the game](#each-time-you-play). Echo is [installed separately](https://github.com/mneloff-cloud/XI-Reimagined/tree/main/addons/echo).

## Update a working installation

**Even if the screen says 0.7.41**, this update includes merchant, inventory, job display and market layouts. The previous two-file shortcut will miss those changes.

1. Save drafts and close the game. Back up Ashita including config, macros and portraits outside the game. Undo any optional trade test with its own backup first.
2. Keep your working XIRML plugin. Extract the new package outside Ashita. [Open Command Prompt in the package](#3-open-command-prompt-in-the-right-place) and run the check and apply steps below. Use the alternate installer only for its listed DAT. It keeps its separate experimental contract. The new market and delivery screens are verified against the standard contract only.
3. Skip portrait preparation if your cache works. [Load Aether](#each-time-you-play), check equipment, open a shop without buying and back out. Try LT/L2 or `/aether system` from the main menu. The [optional editor](optional/Progression/README.md) requires its own local server component. Update [Journal and Atlas](optional/Atlas/README.md) separately.
4. If a check fails, keep the backup and stop. [Restore the installer backup](#rollback) to undo an applied update.

## Fresh installation

Forever’s menu files differ between builds. The original core fix worked on my system. I checked the file layout and stock contract in upstream build 635d532 for Ashita 4.30. The DLL used by the original installation was absent from the backup. This public update needs Windows and in-game testing. The nation/rank profile and small coordinate readout are still unresolved.

## 1. Find Ashita and back it up

1. Close FFXI and Ashita. Open your Forever installation in Windows File Explorer. Find the Ashita folder used by your launcher. Inside it you should see `addons`, `config` and `plugins`.
2. Copy that whole Ashita folder somewhere safe **before installing XIRML**. The later installer backup only covers the files Aether changes.
3. In File Explorer, turn on **View → Show → File name extensions** if available. That makes it easier to tell .cmd, .ini and .py files apart.
4. Disable overlapping HUDs such as HXUI while testing. Leave your game data alone.

## 2. Check XIRML first

If you already use XIRML, keep it and check the files below first. You don't need to update a working plugin just to try Aether.

If you don't have XIRML yet:

1. Check your Ashita version in the launcher or Ashita startup messages. Open [XIRML releases by sruon](https://github.com/sruon/xirml/releases). Under **Assets**, choose the XIRML ZIP marked for your Ashita version. Skip GitHub’s automatic “Source code” downloads. If you can't find a match, stop here. “Latest” alone doesn't establish compatibility with Forever.
2. Right-click the ZIP, choose **Extract All**, and open the extracted folder. Copy the contents containing the plugin and configuration folders into your Ashita folder, keeping the folders together. Check that the files landed under the existing `plugins` and `config` folders. Avoid an extra nested Ashita folder.
3. Launch the game and type `/load xirml` in game chat if it isn't already loaded. Type `/xirml` to open settings. If the plugin fails to load, check the [upstream instructions](https://github.com/sruon/xirml#install) and your Ashita version first. Close FFXI and Ashita before continuing.

**Check the folder layout before patching.** For Ashita 4.30 the [upstream releases](https://github.com/sruon/xirml/releases) asset I checked was `xirml-635d532-ashita-4.30.zip`. Keep the whole matching bundle together, including licenses. The plugin itself is a separate download.

```text
Ashita/
  plugins/xirml.dll
  config/xirml/settings.ini
  config/xirml/data/contracts/en-US.json
  config/xirml/ui/templates/
  config/xirml/ui/themes/
  config/xirml/ui/fonts/
  licenses/
```

The DLL sits directly beside other plugin DLLs. If it landed in `plugins/xirml/xirml.dll`, move it up one level. If the plugin loads with blank menus, check for a nested `config/config` folder and missing fonts, data or templates. Restore the full matching upstream bundle before running the Aether installer. Never overwrite a working settings file without a backup.

Check these files again:

- `config\xirml\settings.ini`
- `config\xirml\data\contracts\en-US.json` (the menu layout file, also called a contract)
- `config\xirml\ui\templates` with the original XIRML templates

If any are missing, check that you extracted the complete plugin package to the right place. Keep the stock resources. Don't rename another language file or copy `settings.reference.ini` over your own settings. The Aether package doesn't include the plugin, a complete contract or game data. XIris 1.0.12 appeared in the earlier setup and is separate from XIRML.

## 3. Open Command Prompt in the right place

Extract the Aether ZIP (or the Client portion of the matching full package) to a **new staging folder outside Ashita**, e.g. `C:\\XI-Setup`. You do not install Aether *into* this staging folder; it holds the installer and source files. The installer writes to your actual Ashita folder. Keep the staging folder for rollback. Find the folder containing `INSTALL-AETHER.py`, `RESTORE-AETHER.py`, `addons`, `config` and `compatibility`.

Click the File Explorer address bar in **that folder**, type `cmd` and press Enter. A Command Prompt opens. Enter each command below separately in that window. Keep it open through step 4.

```bat
py -3 --version
```

Aether needs Python 3.9 or newer. If you see a suitable version, continue. If Windows can't find `py`, install [Python 3.11.9 for 64-bit Windows](https://www.python.org/ftp/python/3.11.9/python-3.11.9-amd64.exe) with the launcher enabled, then open a fresh Command Prompt as above. This version also works for the Voices setup requirement. You can keep other Python versions installed.

## 4. Check first, then install

In File Explorer, open your actual Ashita folder and copy its full address. Replace the example path below with yours. Keep the quotes. This sets a shortcut for this Command Prompt window only.

```bat
set "ASHITA=D:\Games\FFXI Forever Offline\Ashita"
```

Run the check. This command won't install anything.

```bat
py -3 INSTALL-AETHER.py --ashita "%ASHITA%"
```

### Apply Aether after a successful check

**If the check says "Compatibility checks passed" or "Check only", run this next.** The check did not change anything. No extra DAT command is necessary if the default check passed.

Close FFXI and Ashita completely. Keep the same Command Prompt window open, then run:

```bat
py -3 INSTALL-AETHER.py --ashita "%ASHITA%" --apply
```

If you closed Command Prompt, reopen it in the extracted package folder and repeat the `set "ASHITA=..."` step first. This variable is not saved across windows. Save the **Backup** folder path printed in the window. Wait for **Installed**. If installation stops after printing the backup path, keep the game closed and see [rollback](#rollback).

### Only if the check fails

Do not run these steps if the normal compatibility check passed.

- **Can't open INSTALL-AETHER.py** — Reopen Command Prompt in the extracted package folder and repeat the path step.
- **Missing settings, contract or templates** — Check the Ashita path and [step 2](#2-check-xirml-first).
- **Cannot find the local DAT** — Locate your own game's `ROM\119\51.DAT`. Substitute the actual path below. This is a diagnostic check, not an install.
- **DAT mismatch or unrecognized contract** — Stop. Do not force the patch, change fingerprints or replace the DAT. Share the error and your Forever, Ashita and XIRML versions after removing personal paths.

Only when the installer cannot locate the DAT automatically:

```bat
py -3 INSTALL-AETHER.py --ashita "%ASHITA%" --dat "D:\Games\FINAL FANTASY XI\ROM\119\51.DAT"
```

If that exact command passes, repeat it with `--apply` at the end, keeping the same DAT path. Otherwise stop.

**Optional alternate DAT test:** If the standard check reports exactly 4,283,184 bytes and the SHA256 in [these notes](ALTERNATE-DAT-TEST.txt), follow those steps instead. This is experimental; it does not fix an unknown contract. For any other mismatch, stop. Never replace your game DAT.

This installs all six Aether Lua files, including the controller bridge and shared helpers, fourteen RML templates plus item-jobs.rcss, the xi-aether theme and the portrait tools. It updates your local contract and merges XIRML settings. It never writes to the DAT. **Echo is optional and installed separately.** [Update Echo separately](https://github.com/mneloff-cloud/XI-Reimagined/tree/main/addons/echo) for 0.3.47. The Aether installer leaves your Echo folder alone.

## 5. Prepare portraits once

For a fresh install, with the game closed, open the **Ashita folder** and double-click `AETHER-PREPARE-PORTRAITS.cmd`. It uses your existing Forever face images. Skip this if portraits already work.

- The standard cache is 40 × 48. Optional `AETHER-PORTRAIT-HD.cmd` makes a 44 × 52 version alongside it.
- If Python reports a missing PIL module, run `py -3 -m pip install Pillow` in Command Prompt and retry. The scripts can also use Forever’s launcher environment.
- If faces are missing, double-click `AETHER-PORTRAIT-CHECK.cmd` in Ashita. Check for your Forever installation’s `assets\faces` folder. In game try `/aether portraits`, then `/aether status`. Aether can fall back to its own decoder or a job portrait.

## Each time you play

Launch Forever and log in. Type these in **game chat**, one at a time. Skip any load command your launcher already ran. If you use Voices or Chronicle, load those before Echo.

```text
/load xirml
/xirml chat off
/addon load aether
/aether status
```

If you installed Echo separately, enter `/addon load echo` then `/xecho on` after the other listeners. If you prefer XIRML chat without Echo, enter `/aether echo off` and set your preferred XIRML chat options.

Turning XIRML chat off leaves the game's own chat and slash commands available to Echo. Aether also requests this automatically. Leave Trace off unless diagnosing a problem.

## First checks and common problems

**XIRML says “client resources differ from imported data; declared menus stay native”:** The plugin may have loaded successfully while intentionally declining to replace mismatched menus. Before applying Aether, this can be a reason to run the normal guarded check, not to replace game data. If the warning remains after a successful installation, verify the real Ashita directory, matching XIRML version and installed contract. Stop if menus remain broken. A passing file check is not proof of full compatibility with Forever 0.5.10 or a newer Ashita DLL.

1. Enter `/aether status` and open the main menu. Look for the party panel. Check equipment, inventory, Magic, Gil, Status and party selection. Try an NPC choice and make sure you can still type in chat. Check the target and battle displays during normal play.
2. **Only with Echo:** Close the menus. Enter `/xecho test` and look for sample notices. Try `/xecho diagnose` for counters and the last fault. Some messages wait until menus close. If you see the old chat box, try Reactive Window Sizing On, Minimum Lines 0 and Resize Time 3.
3. If the theme is missing, try `/xirml reload`, then `/xirml theme xi-aether`, then `/xirml chat off`. A working `/aether preview` only checks the overlay. Open real menus too. Use `/xirml edit` to position panels and `/aether width 72` to adjust party width.
4. If chat goes missing, type `/xecho off` or `/addon unload echo`. For overlay problems try `/aether off` or `/addon unload aether`. If menus remain broken, restore the previous files below.

Aether yields to known Mog House and storage menus. If a sorting window still overlaps, try the matching command in chat, one at a time. Each command toggles that window, so repeat it to undo the change.

```text
/xirml native itmsortw
/xirml native itmsort2
/xirml native sortyn
```

### Compare your menus

Open these screens in game and check that you can move the cursor, read each panel and back out. These captures show my setup before some later fixes. Select an image to see it full size.

| Equipment and inventory | Status and job levels |
|---|---|
| [![Equipment and inventory](docs/screenshots/xirml/01-equipment-and-inventory.png)](docs/screenshots/xirml/01-equipment-and-inventory.png) | [![Status and job levels](docs/screenshots/xirml/02-status-menu.png)](docs/screenshots/xirml/02-status-menu.png) |

| Magic and spell selection | Full party dashboard |
|---|---|
| [![Magic and spell selection](docs/screenshots/xirml/03-magic-list.png)](docs/screenshots/xirml/03-magic-list.png) | [![Full party dashboard](docs/screenshots/aether/01-adventure-party.png)](docs/screenshots/aether/01-adventure-party.png) |

## Try the Command Deck

At the main menu, LB/L1 opens Echo’s Ledger and RB/R1 opens Chronicle’s Lore if those add-ons are loaded. Out in the field, LB opens tactical orders on XInput. Use `/aether tactical status` to check availability. Close chat and release the triggers before trying it.

With Forever’s Squads and Gambits available, open the native main menu outside combat. Press Y/Triangle or enter `/aether manage`. Choose **Squad members** and view gear first. Back at the main menu, X/Square calls `/journal` if Journal is loaded. Use A/Cross to confirm and B/Circle to return. Changes to a draft rule require **Save**. Refresh if a reply is missing. Try `/aether deck off` to disable the experimental controller bridge for this session. [All controls](addons/aether/README.md#command-deck-and-gambits). Aether still needs live controller testing.

| Squad roster and party members | Member commands and Gambits |
|---|---|
| [![Squad roster and party members](docs/screenshots/aether/squad-members.png)](docs/screenshots/aether/squad-members.png) | [![Member commands and Gambits](docs/screenshots/aether/member-commands.png)](docs/screenshots/aether/member-commands.png) |

[Try guided weapon skill setup](addons/aether/README.md#quick-weapon-skill-setup). Unsaved drafts last only for this session.

## Experimental trade counts

**Skip this unless you are testing incorrect quantities in the modern trade screen.** It is unverified and separate from the normal update. It only accepts the standard patched Aether contract and the 4,315,296-byte DAT with its expected hash. It leaves the modern XIRML screen enabled. Do not use it with the alternate DAT profile.

Close the game. Open Command Prompt in the extracted package as in step 3. Set `ASHITA` as in step 4 in this same window. Run the first line alone. If the check passes and you want to test it, run the second. If you used `--dat` earlier, append the same option and quoted path to both commands.

```bat
py -3 TEST-TRADE.py --ashita "%ASHITA%"
py -3 TEST-TRADE.py --ashita "%ASHITA%" --apply
```

Keep the printed **XI-Trade-backup** folder. Check the eight quantity positions with expendable items and cancel before confirming a trade. If anything looks wrong, close the game and use the rollback steps with the **trade** backup. Restore that backup before running the regular installer again. No DAT or chat settings are changed.

## Rollback

**Manual update:** restore the files you replaced from your own backup and remove only files you added. For a trade test, use its backup first. For an installer run, use the corresponding installer backup. The procedure below is for backups containing `manifest.json`.

Close FFXI and Ashita. Save a copy of any changes you’ve made since installing. Open Command Prompt beside `RESTORE-AETHER.py` as in step 3. Replace **both** example paths below. Use the exact backup printed during your installation.

```bat
set "ASHITA=D:\Games\FFXI Forever Offline\Ashita"
set "BACKUP=D:\Games\FFXI Forever Offline\XI-Aether-backup-REPLACE-ME"
py -3 RESTORE-AETHER.py --ashita "%ASHITA%" --backup "%BACKUP%"
```

Review the list. If the locations are correct, run:

```bat
py -3 RESTORE-AETHER.py --ashita "%ASHITA%" --backup "%BACKUP%" --apply
```

Wait for **Restored**. This puts back the original files and removes new files recorded by the installer. Generated portrait caches stay in place. Disable any startup entries you added. If you also need to undo a separate XIRML installation, use the full backup from step 1.

## Compatibility details

The installer checks the local DAT (4,315,296 bytes, December 18 SHA256 `3c3f0503e5e5b3b43c111514052b8975822c292108f5e928afc3db6c68d2bcae` or earlier SHA256 `df44e6c084723258fd8dc952f6289b39b6b6a39285f2ac1ad4f6d968569e523b`) and known contract fingerprints. It corrects Status artwork indices 843/844 to 845/846, updates the contract’s DAT fingerprint and adds the merchant, auction, delivery and string input layouts. Template settings route the main and battle menus. It sets `replace = all`, `theme = xi-aether`, panel templates and native chat exclusions. Passing this check doesn't test the plugin binary or guarantee every screen works. Recheck after Forever or XIRML updates.

[Commands](addons/aether/README.md) · [Echo](https://github.com/mneloff-cloud/XI-Reimagined/tree/main/addons/echo) · [Credits and licensing](compatibility/xirml/CREDITS.md) · [Historical patch notes](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/AETHER-ECHO-CHANGELOG.md)
