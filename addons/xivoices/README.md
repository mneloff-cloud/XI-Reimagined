# XI: Voices — Q4 0.6.2 + Precache 0.1.0

I love hearing familiar characters speak when I come back to a town in an RPG. I wanted that feeling in Vana'diel. Voices tries to give each NPC a voice I'll recognize next time. If a voice feels wrong, I can correct the assignment.

The first time an NPC says a line, generating it can take time. With precaching enabled, Voices can save compressed audio and reuse it on the next visit. It can also scan supported local dialogue data and work ahead during idle time. Live dialogue gets priority. My goal is for a cached line to start almost immediately, though performance depends on your computer and some scenes may be missed.

If you're trying this for the first time, get live Q4 speech working with `/xiv test` before starting the precache companion. Choose the library location and storage limits below to fit your drive.

Lua bridge 0.5.0. Local NPC speech, persistent casting, optional corrections, Q4 CPU inference and a compressed Ogg library. The goal is an offline, voiced JRPG experience, with repeated dialogue playing from cache and optional idle-time generation. No cloud speech API or API key. This is experimental, not a full voice catalogue or complete cutscene extraction.

## First-time public installation (Windows)

1. Install 64-bit Python 3.11 with the `py` launcher and Git for Windows. Copy `xivoices` into `Ashita/addons`. Keep XISpeaks disabled to avoid duplicate speech.
2. Run `SETUP-VOICES.cmd`. It creates a separate Python environment and downloads CPU dependencies and attributed voice references. Several GB may be needed. It does **not** patch the game or XISpeaks. The public fresh-install route is new and not verified on Windows; upstream dependency changes may require adjustments.
3. Run `START-VOICES-Q4-LATENCY.cmd`. On first start it asks before downloading the pinned Q4 model and ONNX runtime (~500 MB model; allow at least 2 GB on the addon drive). Listen to the two previews and approve only if usable. Wait until READY. Use `/addon load xivoices` and `/xiv test` in game. Nano is the public default. Leave one companion window open only.
4. For precaching, close the Q4 companion, then run `START-VOICES-PRECACHE.cmd`. It needs the approved Q4 installation. Test `/xiv test` again. Use `START-VOICES-COMPRESSED-ONLY.cmd` if you do not want idle scanning/generation.

Existing installations: set `XI_VOICE_ASSETS` to your existing Nano assets folder (the directory containing `.venv`, `available.json`, and `references/`). It may be inside XISpeaks from an older setup; XISpeaks itself is not required for Q4 speech. If available, existing confirmed NPC association data is read from the old catalog; alternatively place a lawfully obtained compatible `npc_associations.json` in `xivoices`. No original cast files are included. Pocket mode requires a separately installed compatible companion and is not bundled.

## Paths and storage

Default assets: `xivoices/voice-assets/`. Default compressed library: `%LOCALAPPDATA%/XI-Reimagined/Voices`. Default game root: three levels above the addon folder (usual Forever layout); scanner also checks known subfolders and registry locations. To override any path, copy `VOICE-PATHS.local.example.cmd` to `VOICE-PATHS.local.cmd`, uncomment/edit the relevant entries. For DAT scanning choose the folder containing `FTABLE.DAT`, `VTABLE.DAT`, and `ROM` or a parent containing it. No drive letters required. No fallback to a different drive if the configured drive is absent.

Public default cap: 10 GB compressed audio, with 10 GB free-space reserve; both adjustable in the local file. These values are intentionally more conservative than the original personal build (100/30 GB). CPU defaults: six inference threads, eight decoder threads, 4x limited playback gain; lower threads/gain if necessary. Q4 runtime and its ordinary cache remain inside xivoices. Compressed library contains `audio/`, `queue.sqlite3`, `scan-report.json`, `precache.log`, `temp/` and `imports/`. It may still need space for temporary live audio. No prebuilt cache or game dialogue is included.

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

Automatic assignments are stable, with some main characters reserving voices. Unknown NPC gender is not guaranteed. Use correction helper or edit `casting-overrides.json` (NPC name to `male`, `female` or existing reference ID) with the companion closed. Do not publish personal casting files. New dialogue supersedes pending speech; latency, pauses, missed cutscenes and incomplete static DAT parsing are possible. Background generation uses a single model and prioritizes live dialogue, but may still use CPU. No guarantee of complete coverage, voice quality, or zero lag. Public launcher paths and installation need Windows testing.

## Credits and upstream material

Minzara & Asher. XISpeaks by Daeloth (GPL-3.0-or-later): https://github.com/lord-daeloth/XISpeaks ; [GPL notice](LICENSE-GPL-3.0.txt). Chatterbox by Resemble AI: https://github.com/resemble-ai/chatterbox ; Nano: https://huggingface.co/ResembleAI/chatterbox-nano ; Q4 conversion by Masterx: https://huggingface.co/Masterx/chatterbox-nano-ONNX (pinned revision in source). VCTK corpus CSTR / University of Edinburgh, via Kyutai tts-voices, CC BY 4.0: https://creativecommons.org/licenses/by/4.0/ . Per-reference source/attribution in [references.json](references.json). Downloaded software/models retain upstream licenses; no weights or reference recordings included. See [precache development notes](development-notes/PRECACHE-README.txt) for DAT format references and prior test details; historical notes do not override current setup.
