# NPC voice casting helper

[Download XI-Voices-NPC-Casting.zip](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Voices-NPC-Casting.zip) · Development preview for Windows and Forever Offline

## New installation

Start with [the full Voices setup](../../addons/xivoices/README.md). This smaller update requires a working Q4 environment, model assets and Python. If you installed the current Voices ZIP, the tool is already there.

## Update just this tool

Close the game and voice window. Back up xivoices outside Ashita. Extract this optional ZIP and merge its xivoices folder into Ashita/addons. Keep VOICE-PATHS.local.cmd, models, casting overrides and caches. In the full collection the scripts are in addons/xivoices.

## Use

Back up casting-overrides.json. Double-click **CORRECT-NPC-VOICE.cmd**, enter the NPC name, choose M or F and review before confirming. Restart the companion and talk to that NPC again. If the voice stays the same check spelling and the override file. Restore your saved overrides to undo.

## Rollback

Close the companion and restore only the changed scripts from your backup. A missing Python or assets message means you need to check the full setup and local paths first.
