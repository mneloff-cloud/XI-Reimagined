# Voices Q4 Latency 0.6.2

[Download XI-Voices-Q4-0.6.2.zip](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Voices-Q4-0.6.2.zip) · Development preview for Windows and Forever Offline

## New installation

Start with [the full Voices setup](../../addons/xivoices/README.md). This smaller update requires a working Q4 environment, model assets and Python. If you installed the current Voices ZIP, the tool is already there.

## Update just this tool

Close the game and voice window. Back up xivoices outside Ashita. Extract this optional ZIP and merge its xivoices folder into Ashita/addons. Keep VOICE-PATHS.local.cmd, models, casting overrides and caches. In the full collection the scripts are in addons/xivoices.

## Use

Close any other speech window. Start **START-VOICES-Q4-LATENCY.cmd**. Wait for READY and keep it open. In game use `/addon load xivoices`, `/xiv backend nano` and `/xiv test`. If silent check `/xiv status` and the desktop window.

## Rollback

Close the companion and restore only the changed scripts from your backup. A missing Python or assets message means you need to check the full setup and local paths first.
