# XI: Voices 0.5.4 — Q4 0.6.2 + Precache 0.1.0

**December 19** · Keep the existing 0.5.4 bridge and Q4 0.6.2 if already up to date. Cached playback and cancellation remain enabled. Keep your local casting and audio library. Use `START-VOICES-Q4-LATENCY.cmd` for Q4. Uncached dialogue can still take time. [Update guide](../../DEC19-UPDATE.md)

**December 18** · With Voices closed, update the whole Voices folder or copy the Q4 update over your existing Voices installation. Keep your local paths, casting, models and audio library. The updated engine can play cached WAVs sooner and interrupt stale generation. New lines can still take time. CPU is the default. Only try `XI_Q4_GPU=1` for the decoder if your ONNX Runtime already supports CUDA. Remove that variable to return to CPU.

## Latest gameplay screenshots

[![npc dialogue](../../docs/screenshots/current/npc-dialogue.jpg)](../../docs/screenshots/current/npc-dialogue.jpg)

[![lore compendium](../../docs/screenshots/current/lore-compendium.jpg)](../../docs/screenshots/current/lore-compendium.jpg)



[Project home](../../README.md) · [Gameplay gallery](../../docs/screenshots/README.md)

## A voiced adventure

Voices works alongside Chronicle to bring local NPC speech and optional lore narration to the dialogue experience. The screenshot below shows Chronicle's text interface, not audio playback.

[![A voiced adventure](../../docs/screenshots/chronicle/npc-dialogue.png)](../../docs/screenshots/chronicle/npc-dialogue.png)



**Q4 update even on 0.6.2** — Close the companion, back up and replace `nano_q4_latency.py`. The engine now checks your configured `XI_VOICE_LIBRARY` audio folder for matching compressed lines and segments. If no match is usable it generates the line locally. Preserve your model folder, casting and library.

The 0.5.4 bridge adds automatic Chronicle lore narration. If the companion already works, close the game, back up and replace `xivoices.lua` if older than 0.5.4 and update Q4 above. Keep assets, overrides and the library. Try `/xiv test` before enabling `/chronicle lore voice on`. Use `/xiv stop` to interrupt playback.

I love hearing familiar characters speak when I come back to a town in an RPG. I wanted that feeling in Vana'diel. Voices tries to give each NPC a voice I'll recognize next time. If a voice feels wrong, I can correct the assignment.

The first time an NPC says a line, generating it can take time. With precaching enabled, Voices can save compressed audio and reuse it on the next visit. It can also scan supported local dialogue data and work ahead during idle time. Live dialogue gets priority. My goal is for a cached line to start almost immediately, though performance depends on your computer and some scenes may be missed.

If you're trying this for the first time, get live Q4 speech working with `/xiv test` before starting the precache companion. Choose the library location and storage limits below to fit your drive.

Lua bridge 0.5.4. Local NPC speech, persistent casting, optional corrections, Q4 CPU inference and a compressed Ogg library. The goal is an offline, voiced JRPG experience, with repeated dialogue playing from cache and optional idle-time generation. No cloud speech API or API key. This is experimental, not a full voice catalogue or complete cutscene extraction.

## Start here on Windows

Voices has two parts. A window on your desktop makes the speech. The add-on inside FFXI sends it dialogue. You need both running.

**Already installed?** Update the Lua file as described above, then skip to step 3. For basic speech you only need two Windows files, one for setup and one for playing. Leave the precache and casting tools alone for now.

### 1. Get set up once

- [Download Voices](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Voices-0.5.4-Dec19.zip), right-click the ZIP and choose **Extract All**. Copy the extracted `addons/xivoices` folder into `Ashita\addons`. In the complete package, look inside `addons` for that folder. Make sure you have `Ashita\addons\xivoices\xivoices.lua`. If you see two xivoices folders nested inside each other, move the inner one up.
- You can keep Python 3.14. This setup also needs **64-bit Python 3.11**. To check, press Windows + R, type `cmd`, press Enter and paste this line.

```bat
py -3.11 -c "import sys; print(sys.version.split()[0], sys.maxsize.bit_length()+1, 'bit')"
```

If it prints a version starting with `3.11.` followed by `64 bit`, you're ready for Git. If it fails or shows 32 bit, download the [Python 3.11.9 Windows installer (64-bit)](https://www.python.org/ftp/python/3.11.9/python-3.11.9-amd64.exe). Run the .exe, keep the Python launcher enabled if offered, and choose Install Now. Open a fresh Command Prompt and repeat the check.

- Install [Git for Windows](https://git-scm.com/download/win) using the defaults. Open a new Command Prompt and run `git --version`. You should see a version number.
- If you already have a working voice library or want custom storage, read the optional setup below before running any scripts. Allow several GB of free space and an internet connection for the first downloads. Leave XISpeaks disabled to avoid hearing lines twice.

### 2. Run setup once

Setup creates a separate Python environment and downloads the speech software and reference audio. It leaves your game and XISpeaks files alone.

Open the xivoices folder in File Explorer. Double-click **SETUP-VOICES.cmd**. Windows may hide the .cmd ending. Press Y to approve the downloads. Wait for **Reference setup complete**. If setup fails, keep the first error message and fix that before continuing.

### 3. Start the voice window each time you play

Double-click **START-VOICES-Q4-LATENCY.cmd** in that same folder. Only open one copy.

On the first run, type Y and press Enter to approve the Q4 model and runtime downloads. The model is about 500 MB. Allow at least 2 GB free on the add-on drive. Listen to both samples. If both play correctly, type Y and press Enter again. Just pressing Enter means no.

Wait for **READY - Q4 Nano CPU LATENCY MODE**. “Q4 files ready” is an earlier step. Leave the window open while you play. You can minimize it.

### 4. Test in FFXI

Once logged in, type each line separately into game chat. Skip the first line if your launcher already loaded Voices.

```text
/addon load xivoices
/xiv backend nano
/xiv on
/xiv test
```

You should hear “Welcome to Vana'diel. Our adventure begins here.” Now talk to an NPC. New lines can take a moment.

### If you hear nothing

Use `/xiv backend nano` with the included Q4 companion. If you hear nothing, check the desktop window for READY or errors, check Windows volume and output, then use `/xiv status` and retry `/xiv test`. “Test sent” only means the add-on sent the request.

When you're done, press Ctrl+C in the voice window. Next session, start at step 3.

If setup says Python or Git is missing, repeat **both** checks in step 1 in a newly opened Command Prompt. The setup file uses the same error message for both. A plain `python --version` can still show 3.14 even when 3.11 is installed correctly.

This is a development preview. The public setup still needs fresh Windows testing.

## Updating and rolling back

For older builds, close the game and companion, back up the xivoices folder and external library, then copy the supplied files into the existing folder. Leave `VOICE-PATHS.local.cmd`, casting overrides, voice assets and caches in place. Start one companion and test with `/xiv test`. To undo the update, close both programs and put the saved folder back. Restore the library only if you also changed it.

## Optional precaching and existing installations

For precaching, close the Q4 companion, then run `START-VOICES-PRECACHE.cmd`. It needs the approved Q4 installation. Test `/xiv test` again. Use `START-VOICES-COMPRESSED-ONLY.cmd` if you do not want idle scanning/generation.

Existing installations: set `XI_VOICE_ASSETS` to your existing Nano assets folder (the directory containing `.venv`, `available.json`, and `references/`). It may be inside XISpeaks from an older setup; XISpeaks itself is not required for Q4 speech. If available, existing confirmed NPC association data is read from the old catalog; alternatively place a lawfully obtained compatible `npc_associations.json` in `xivoices`. No original cast files are included. Pocket mode requires a separately installed compatible companion and is not bundled.

## Paths and storage

**Happy with the defaults? Skip this section.** To change the cache location or size, close the companion first. In File Explorer, turn on file name extensions. Make a copy of `VOICE-PATHS.local.example.cmd` named `VOICE-PATHS.local.cmd`. Right-click the copy and open it in Notepad. Remove the leading `rem ` only on the lines you want to use. For example, to allow up to 20 GB of compressed speech, replace the entire limit line with:

```bat
set "XI_VOICE_LIMIT_GB=20"
```

Save the file, check it didn't gain a .txt extension and restart the companion. Leave the other lines commented out to keep the defaults. The sample file contains example paths and sizes.

Default assets: `xivoices/voice-assets/`. Default compressed library: `%LOCALAPPDATA%/XI-Reimagined/Voices`. Default game root: three levels above the addon folder (usual Forever layout); scanner also checks known subfolders and registry locations. To override any path, copy `VOICE-PATHS.local.example.cmd` to `VOICE-PATHS.local.cmd`, uncomment/edit the relevant entries. For DAT scanning choose the folder containing `FTABLE.DAT`, `VTABLE.DAT`, and `ROM` or a parent containing it. No drive letters required. No fallback to a different drive if the configured drive is absent.

Public default cap: 10 GB compressed audio, with 10 GB free-space reserve; both adjustable in the local file. CPU defaults: six inference threads, eight decoder threads, 4x limited playback gain; lower threads/gain if necessary. Q4 runtime and its ordinary cache remain inside xivoices. Compressed library contains `audio/`, `queue.sqlite3`, `scan-report.json`, `precache.log`, `temp/` and `imports/`. It may still need space for temporary live audio. No prebuilt cache or game dialogue is included.

## In-game commands
```text
/xiv test
/xiv status
/xiv stop
/xiv on
/xiv off
/xiv debug
/xiv backend nano
/xiv backend pocket
/addon unload xivoices
```
`/xivoices` is an alias. `debug` toggles limited local dialogue diagnostics. Review logs before sharing. If using a separate Pocket companion, close Q4 first. No automatic game patching.

## Companion controls

For everyday speech, stick to `START-VOICES-Q4-LATENCY.cmd`. If you want to try saving generated lines, close that window first with Ctrl+C, then pick **one** of the other launchers listed below. To run an example with extra options, open the xivoices folder, type `cmd` in File Explorer's address bar and press Enter. Type the example in that window. Commands starting with a slash belong in game chat.

| Script | What it does |
|---|---|
| SETUP-VOICES.cmd | Prepares dependencies/reference audio without patching the game |
| START-VOICES-Q4-LATENCY.cmd | Live Q4 voice companion; first-run setup and preview |
| START-VOICES-Q4-LATENCY.cmd --preview | Repeat Q4 preview from a command prompt |
| START-VOICES-PRECACHE.cmd | Live speech and optional background generation |
| START-VOICES-COMPRESSED-ONLY.cmd | Compressed live speech without batch generation |
| SCAN-VOICES-ONLY.cmd | Count/discover candidates without model loading |
| PAUSE-PRECACHE.cmd | Pause background generation, keep live speech |
| RESUME-PRECACHE.cmd | Clear pause flag |
| RETRY-FAILED-PRECACHE.cmd | Requeue failed items; close other companion first |
| CORRECT-NPC-VOICE.cmd | Set manual male/female casting override |

Ctrl+C closes the companion; completed queue work remains. `START-VOICES-PRECACHE.cmd --idle-gap 5` adjusts the idle gap. Other CLI flags are documented by `xi_precache.py --help` and `nano_q4_latency.py --help` in the configured Python environment. Scan-only can operate without loading Q4; existing reference setup is still required by the launcher. Use only permitted local dialogue CSV imports (`speaker,text` columns in library `imports/`). Optional `dat-ranges.txt` accepts known dialogue, entity, event file IDs (event optional). Never redistribute extracted game dialogue.

## Casting and limitations

To change an NPC’s assigned voice, close the companion. Double-click `CORRECT-NPC-VOICE.cmd`, enter the NPC’s name, choose M or F and confirm with Y. Restart your usual companion and talk to the NPC again.

Automatic assignments are stable, with some main characters reserving voices. Unknown NPC gender is not guaranteed. Use correction helper or edit `casting-overrides.json` (NPC name to `male`, `female` or existing reference ID) with the companion closed. Do not publish personal casting files. New dialogue supersedes pending speech; latency, pauses, missed cutscenes and incomplete static DAT parsing are possible. Background generation uses a single model and prioritizes live dialogue, but may still use CPU. No guarantee of complete coverage, voice quality, or zero lag. Public launcher paths and installation need Windows testing.

## Credits and upstream material

Minzara & Asher. XISpeaks by Daeloth (GPL-3.0-or-later): https://github.com/lord-daeloth/XISpeaks ; [GPL notice](LICENSE-GPL-3.0.txt). Chatterbox by Resemble AI: https://github.com/resemble-ai/chatterbox ; Nano: https://huggingface.co/ResembleAI/chatterbox-nano ; Q4 conversion by Masterx: https://huggingface.co/Masterx/chatterbox-nano-ONNX (pinned revision in source). VCTK corpus CSTR / University of Edinburgh, via Kyutai tts-voices, CC BY 4.0: https://creativecommons.org/licenses/by/4.0/ . Per-reference source/attribution in [references.json](references.json). Downloaded software/models retain upstream licenses; no weights or reference recordings included.

The independent Precache parser draws on [XiEvents](https://github.com/atom0s/XiEvents), [xi-tinkerer](https://github.com/InoUno/xi-tinkerer), [Ashita DAT mappings](https://github.com/AshitaXI/Ashita-v4beta/blob/main/addons/libs/ffxi/dats.lua), [dialogue format](https://github.com/tagban/XI-Test-Client/wiki/Dialogue) and [file IDs](https://github.com/tagban/XI-Test-Client/wiki/File-Ids).
