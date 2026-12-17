# Legacy only • Journal source reporting 0.3.7

For Aether 0.7.41 use the [new integration](../Atlas/README.md) on Journal 0.4.5. Never combine these patches.

# Journal Controller V2 • optional development preview

I wanted to check my next objective from the couch. The V0.4.7 source tag reports 0.3.7 internally. The release download reporting 0.4.7 has a different layout and is unsupported. This separate patch adds controller navigation inside it. You can use it without Aether.

## New installation

1. Start with a working [Kxteel Journal](https://github.com/Kxteel/ffxi-journal/tree/V0.4.7). Check that `Ashita\addons\journal` contains both `journal.lua` and `ui.lua`. In game, try `/addon load journal` and `/journal` first. Keep any working Forever changes.
2. Close FFXI and Ashita. Back up your Journal folder and saved settings outside Ashita. Use the guarded script in this repository folder. The historical V2 ZIP predates the version check. Keep it separate from the current collection.
3. Open Command Prompt and run `py -3 --version`. If that fails, install [Python for Windows](https://www.python.org/downloads/windows/) with the launcher. Python 3.11 works for this script.
4. Double-click **INSTALL-JOURNAL-CONTROLLER-V2.cmd**. Paste the path to the Ashita folder containing `addons`, without a trailing slash. Press Enter. Save the backup path when you see **Installed**. If you see **NOT INSTALLED**, stop. The installer checks the V0.4.7 source layout and refuses unfamiliar code. Leave your existing Journal intact.
5. Start the game and load Journal as in step 1. Open the main menu outside combat and press **X/Square** with Aether 0.7.31, or type `/journal`. Try browsing and backing out before changing any tracking.

## Update existing installation

V2 fixes installer detection of the optional toolbar text. If V1 already works, skip this. If installation failed before, use V2 directly. After updating Journal, test navigation first. If the update replaced the patched file, back up the new version and repeat the steps above. Never copy an old patched file over a newer Journal.

For a read-only check, open Command Prompt inside the extracted patch folder and run `py -3 INSTALL-JOURNAL-CONTROLLER-V2.py --ashita "YOUR ASHITA PATH" --check` with your own path.

## Controller guide

| Button | List | Objective sheet |
|---|---|---|
| D-pad up/down | Browse entries | Select objective |
| D-pad left/right | Change category | Scroll |
| A | Open objectives | Toggle the selected objective |
| B | Back | Close sheet first |
| X | Pin or unpin | Pin or unpin |
| Y | Switch missions and quests | Toggle compass target |
| LB/RB | Jump five entries | Scroll |

Search, text entry and some extra windows still need a mouse or keyboard. The personal installer worked on my setup. The public patch was checked against upstream source offline. Windows input handoff, DirectInput mappings and controller behavior still need live testing.

## Rollback

Close the game. Save a copy of the patched file elsewhere. Copy the printed `ui.lua.pre-xi-controller-….bak` back into the same Journal folder as `ui.lua`, replacing only that file. Use the backup from the matching Journal version. The installer leaves data, settings and progress files alone. Restoring the interface won't undo tracking choices made in game.

## Credits

Journal © 2026 Kxteel. [Upstream](https://github.com/Kxteel/ffxi-journal) credits AndreWesleyPS for the original base add-on. Keep the original credits and notices. This download contains the XI: Reimagined patch only. Journal, fonts and quest data are separate.
