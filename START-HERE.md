# Start here — XI: Reimagined installation

This guide is for Windows players who already have a working FFXI Forever Offline installation. You do **not** need to install every add-on or gameplay mod to get the controller menus.

## 1. Choose your version and what you want

| Your Forever launcher version | What to install |
| --- | --- |
| **0.5.7** | [Current Progression collection](PROGRESSION.md) — the recommended documented build. |
| **0.5.0** | [Legacy collection](FOREVER.md) — use the 0.5.0 files only. |
| **0.5.10 or any other version** | Not officially validated. Aether's compatibility check may pass on some installations, but this does not establish compatibility with the plugin binary, full client or server mods. Do not force incompatible files or import the 0.5.7 server mods into another version. |

Your **Forever version**, **Ashita version** and **XIRML version** are three different things. XIRML must match your actual Ashita version, not the number in the Forever launcher.

- **Just the modern menus and controller interface?** Start with XIRML and Aether below. The gameplay mods, Echo, Voices and optional tools are not required for the basic Aether interface.
- **The full gameplay overhaul?** Complete the client setup first, then follow [the matching server mod installation order](PROGRESSION.md#deploy-the-server-mods) (0.5.7) or [the legacy guide](FOREVER.md) (0.5.0).
- **Already have a working installation?** Use [the update instructions](PROGRESSION.md#existing-players), not the fresh-install beta.

## 2. Find the real Ashita folder

Open the Forever installation in File Explorer. Find the Ashita folder actually used by your launcher. It contains `addons`, `config` and `plugins`. Your folder may be on C:, D: or another drive.

Close the game and Ashita. Copy the whole Ashita folder to a safe location outside the game. If adding gameplay mods, also stop the server and back up the world and launcher mod backups.

Create a **separate temporary setup folder**, for example `C:\XI-Setup`. This is where you extract downloads; it is NOT where Ashita lives. Do not move your game or install the ZIP directly into the game root.

## 3. Install the two prerequisites

| Requirement | What to do |
| --- | --- |
| Python 3.9+ | If already installed, do not reinstall. In Windows Command Prompt run `py -3 --version`. If that fails, follow [Python setup](AETHER-FOREVER-INSTALL.md#3-open-command-prompt-in-the-right-place). |
| XIRML | [Download the upstream release asset](https://github.com/sruon/xirml/releases) matching your Ashita version. The reviewed Ashita 4.30 package is `xirml-635d532-ashita-4.30.zip`. Do not download Source code. If there is no matching release, stop rather than forcing an older DLL. |

Extract XIRML and merge its plugin and configuration folders into the actual Ashita folder. Verify:

```text
Ashita/
  plugins/xirml.dll
  config/xirml/settings.ini
  config/xirml/data/contracts/en-US.json
  config/xirml/ui/templates/
```

Launch the game, type `/load xirml` in game chat if needed, then `/xirml`. If the plugin loads but says **"client resources differ from imported data; declared menus stay native"**, some native menus have been deliberately left unchanged because the resource signatures differ. This is not necessarily a DLL loading failure. Close the game and run Aether's guarded installer check next; do not replace any DAT. See [the detailed XIRML setup](AETHER-FOREVER-INSTALL.md#2-check-xirml-first).

## 4. Check and apply Aether

For 0.5.7 use the **Client** portion of the [complete collection](PROGRESSION.md) for the base installer, and its updated progression add-ons afterward. For 0.5.0 use [the legacy collection](FOREVER.md). Follow the edition-specific guide for any additional integration files.

Find the extracted folder containing **INSTALL-AETHER.py** and its supporting `addons`, `config` and `compatibility` folders. In File Explorer click the address bar of that folder, type `cmd`, press Enter. Use **Command Prompt**, not PowerShell or in-game chat.

Enter these commands one at a time. Replace the example path with your own actual Ashita path.

```bat
set "ASHITA=D:\Games\FFXI Forever Offline\Ashita"
py -3 INSTALL-AETHER.py --ashita "%ASHITA%"
```

> **If you see "Compatibility checks passed" or "Check only": the check is finished, but Aether has not been installed yet.**

Close FFXI and Ashita if either is still running. In the **same Command Prompt** run:

```bat
py -3 INSTALL-AETHER.py --ashita "%ASHITA%" --apply
```

Wait for **Installed** and keep the printed backup path. **Skip the manual DAT command if the normal check passed.** Only use the [DAT troubleshooting steps](AETHER-FOREVER-INSTALL.md#only-if-the-check-fails) if the installer cannot locate the file. If the installer reports an unknown DAT or contract, stop — do not force it.

## 5. Launch and confirm the menus

For the latest 0.5.7 collection, finish the [client instructions](PROGRESSION.md#fresh-installation), including the supplied progression add-ons. Do not layer older R2 patches over this release. If you only want Aether, you can test the base menus first.

Launch Forever and enter these in **game chat**, one at a time (skip anything already loaded):

```text
/load xirml
/xirml chat off
/addon load aether
/aether status
```

Open the main menu, check the party panel, equipment, Magic and Status, and confirm that the controller can move and back out. [Optional portrait setup](AETHER-FOREVER-INSTALL.md#5-prepare-portraits-once). If the original XIRML resource warning persists after applying, stop and check the actual Ashita path, versions and installer output; do not force files.

## 6. Add only the features you want

- **Ashita add-ons** go in the real `Ashita/addons` folder, with no extra nested `addons/addons` or duplicate add-on folder. They are loaded in Ashita, not Forever Mods.
- **Forever gameplay mods** are individual ZIP files imported intact via the launcher Mods manager. Extract the outer collection first; never import the entire collection ZIP. Use the version-specific [deployment order](PROGRESSION.md#deploy-the-server-mods) or [legacy instructions](FOREVER.md).
- **Optional voice, map and other integrations** have separate prerequisites; see the [project guide](README.md#guides-and-walkthroughs).

A [guided Windows installer beta](PROGRESSION.md) exists for fresh 0.5.7 installs. It is not a dependency downloader or a universal one-click installer; it still expects a working Forever, matching XIRML, Python and the upstream map/Journal integrations. Use the manual route if you already have a modded setup.

## Still stuck?

Include your Forever version, Ashita version, XIRML version, whether the game works without XI: Reimagined, which step you reached and the exact error or final installer output. Remove private paths and character information. A successful check on 0.5.10 does not mean the complete mod stack is supported there.

[Full Aether installation and rollback](AETHER-FOREVER-INSTALL.md) · [Current progression setup](PROGRESSION.md) · [All editions](FOREVER.md)
