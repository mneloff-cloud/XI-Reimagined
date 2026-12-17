# Voices Precache 0.1.0 • experimental

[Download XI-Voices-Precache-0.1.0.zip](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Voices-Precache-0.1.0.zip) · Development preview for Windows and Forever Offline

## New installation

Start with [the full Voices setup](../../addons/xivoices/README.md). This smaller update requires a working Q4 environment, model assets and Python. If you installed the current Voices ZIP, the tool is already there.

## Update just this tool

Close the game and voice window. Back up xivoices outside Ashita. Extract this optional ZIP and merge its xivoices folder into Ashita/addons. Keep VOICE-PATHS.local.cmd, models, casting overrides and caches. In the full collection the scripts are in addons/xivoices.

## Use

Stop the Q4 window first. In VOICE-PATHS.local.cmd set XI_GAME_ROOT to your game folder containing ROM and XI_VOICE_LIBRARY to a spacious drive, preferably outside C. Keep the same library for all launchers. Run **SCAN-VOICES-ONLY.cmd** to check scanning or **START-VOICES-PRECACHE.cmd** for background generation and live speech. Try `/xiv test`. Use PAUSE-PRECACHE.cmd and RESUME-PRECACHE.cmd as needed. Stop with Ctrl+C. If idle, check free space, game root and the companion log. Keep extracted content private.

## Rollback

Close the companion and restore only the changed scripts from your backup. A missing Python or assets message means you need to check the full setup and local paths first.
