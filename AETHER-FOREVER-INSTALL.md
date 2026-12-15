# Aether + Echo — Forever Offline installation

This is a cumulative public development update: Aether 0.6.3 Serenity and Echo 0.3.34, plus the exact menu-contract changes and theme/templates needed for the recovered Forever setup. It is not a new XIRML DLL, not a game DAT patch, and not a clean installation of Forever. **No personal drive paths, settings.ini overwrite, or private caches are supplied.**

## 1. Prerequisites

- Windows, FFXI Forever Offline, Ashita v4, compatible XIRML installed with its normal `config/xirml` resources (https://github.com/sruon/xirml). Use the compatible plugin/build you already have; exact upstream release not established by the recovered files. XIris 1.0.12 was referenced in the original private checkpoint but is a separate external dependency, not a replacement for XIRML.
- Python 3.9+ (the installer uses only the standard library). Portrait conversion also uses Pillow, or the existing Forever launcher Python environment.
- Close FFXI and Ashita. Back up your current Ashita folder and local settings. Disable competing HUD overlays (HXUI was disabled in the working setup). Do not delete the game or overwrite the DAT.

## 2. Apply the Forever fix and Aether together

Extract this package to a clean temporary folder outside Ashita. Keep it for rollback. Do NOT copy the whole ZIP into `Ashita/addons`. In that extracted folder open a Command Prompt. Run the check with your actual Ashita path (example only):

```bat
py -3 INSTALL-AETHER.py --ashita "D:\Games\FFXI Forever Offline\Ashita"
```

If it cannot locate your DAT, supply `--dat "D:\...\ROM\119\51.DAT"`. The installer checks the known Forever DAT fingerprint (SHA256 `df44e6c084723258fd8dc952f6289b39b6b6a39285f2ac1ad4f6d968569e523b`, 4,315,296 bytes) and the exact compatible stock/corrected contract content. If either differs, it **stops without writing anything**. Other versions or DAT mods need their own verified compatibility work; never simply change the hash or copy a game DAT from someone else.

If the check passes, repeat it with `--apply`. Keep your own paths and any `--dat` option.

```bat
py -3 INSTALL-AETHER.py --ashita "D:\Games\FFXI Forever Offline\Ashita" --apply
```

The installer creates a timestamped backup beside Ashita, patches the local contract, merges necessary XIRML settings (does not replace the entire settings file), installs the Aether/Echo Lua, eight templates, xi-aether theme and portrait scripts. Keep the backup path it prints. The reference INI in `compatibility/xirml` is documentation, not a file to overwrite manually.

What the fix changes: corrects two Status artwork indices from 843/844 to 845/846, updates the known DAT fingerprint, and points `menuwind`, `socialme`, and `playermo` at Aether's templates. Other contract fields are preserved. XIRML uses `replace = all`, `theme = xi-aether`, custom panel templates, and native chat exclusions (`chat = off`) so Echo can receive ordinary native text. The supplied patch is a compatibility delta rather than a redistributed full contract.

## 3. Start and test

For a fresh install only, run `AETHER-PREPARE-PORTRAITS.cmd` from your Ashita folder while the game is closed. It converts your existing local Forever faces into 40x48 RGB cache files; no downloaded artwork. Optional `AETHER-PORTRAIT-HD.cmd` makes a separate 44x52 cache without deleting the fallback. If already working, do not rebuild. If conversion fails, Aether attempts its built-in decoder or job portrait; run `AETHER-PORTRAIT-CHECK.cmd` and `/aether status` for diagnostics.

Launch Forever with XIRML enabled. If needed:

```text
/load xirml
/xirml reload
/xirml theme xi-aether
/xirml chat off
/addon load aether
/addon load echo
/xecho on
/xecho test
/xecho diagnose
/aether status
```

Load Voices before Chronicle, Echo after ordinary text listeners, and Trace last only if diagnosing. If Echo was already loaded, unload it before reloading the updated file. Test main menu, action menu, inventory, equipment, Magic, Gil, Status, party selection, NPC choices, slash input, combat/target HUD, portrait rendering, and Echo notices during and after menus. `/aether preview` is useful for the overlay alone; it is not a native menu compatibility test. `/xirml edit` can help tune placement; `/aether width 72` adjusts the party panel. The old native chat must remain available, with XIRML chat replacement off. For the old log to collapse, enable Reactive Window Sizing, Minimum Lines 0, Resize Time 3.

## 4. Recovery and limitations

If chat is missing, `/xecho off` or `/addon unload echo`; `/aether off` or `/addon unload aether` disables the overlay. Restore the previous XIRML settings and contracts too if menus are broken. With the game closed, return to the extracted package folder. First run the following command without `--apply` and review the paths. Then run it with `--apply`:

```bat
py -3 RESTORE-AETHER.py --ashita "D:\Games\FFXI Forever Offline\Ashita" --backup "D:\Games\FFXI Forever Offline\XI-Aether-backup-..." --apply
```

Use the actual backup directory printed by the installer. Without `--apply`, restore is a dry run. This restores existing files and removes only recorded newly installed files; local generated portraits/cache files are not removed. Back up again if you changed things since installation. An upstream XIRML or Forever update may replace contracts/settings; recheck compatibility before applying again.

The original contract fix was confirmed working for core menus in the developer's setup, except the native nation/rank profile. Later Serenity layout, empty command strip, notification placement and this public installer still need real Windows/in-game testing. The tiny coordinate readout is unresolved. Do not claim that every menu or every Forever build works. See the per-addon READMEs and patch history for detail.
