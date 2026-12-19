# XI: Jump 0.1.3 • experimental

**Hotfix 2** · For a known unsupported fall call, Jump uses the existing map and arc landing path. Other probe errors still stop the jump. With the game closed, back up and replace the xijump folder or use [Recovery v2](../../tools/repair/README.md) on the exact public 0.1.2 build. Keep Jump optional and local to Forever Offline.

## Latest gameplay screenshots

[![jump](../../docs/screenshots/current/jump.jpg)](../../docs/screenshots/current/jump.jpg)



[Project home](../../README.md) · [Gameplay gallery](../../docs/screenshots/README.md)

## Experimental movement

An optional local-offline movement experiment, not a requirement for the core experience.


[Download XI-Jump-0.1.3-Experimental.zip](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Jump-0.1.3-Experimental.zip) · Development preview for Windows and Forever Offline

**Local Forever Offline only. Never use on retail or in co-op.** This uses native collision and character height routines. It can crash the game. Leave it unloaded if unsure and keep it out of automatic startup.

| Jumping on the beach | Jumping on the hillside |
|---|---|
| [![Jumping on the beach](../../docs/screenshots/jump/beach.png)](../../docs/screenshots/jump/beach.png) | [![Jumping on the hillside](../../docs/screenshots/jump/grass.png)](../../docs/screenshots/jump/grass.png) |

| Jumping beside the cliff | Crossing the rocks |
|---|---|
| [![Jumping beside the cliff](../../docs/screenshots/jump/cliff.png)](../../docs/screenshots/jump/cliff.png) | [![Crossing the rocks](../../docs/screenshots/jump/rocks.png)](../../docs/screenshots/jump/rocks.png) |

## New installation

1. Install [Aether 0.7.31 or newer](../../AETHER-FOREVER-INSTALL.md) first. Check for xi_focus.lua and field_shortcuts.lua. Do not run XI:HQ alongside this adapter.
2. Exit FFXI. Extract the ZIP outside Ashita. For the complete package open `optional/Jump`. Run **INSTALL-JUMP.cmd** and enter your Ashita folder. Windows PowerShell checks the seven included modules and license from [NaturalGhast’s XI:HQ](https://github.com/NaturalGhast/xihq/tree/9c23868f41b89ab66ea2923c7d88521303827975). Wait for all eight verification messages and the installation message. Stop on any error. The adapter and upstream engine use GPL-3.0-or-later. See [license](LICENSE).
3. Enter a local world. Wait for zoning to finish and stand on flat outdoor ground. Type `/addon load xijump`. It can enable immediately. Check `/xijump status`. With one XInput pad, release triggers, close menus and chat, then press Y/Triangle.
4. Use `/xijump off`, `/xijump on` or `/xijump animation off` as needed. If unavailable, check the world, controller and Ashita version. Some clients lack required routines. Never bypass the checks or unload in midair.

## Update and rollback

Back up addons/xijump, exit the game and run the new installer once. It saves an existing folder under Ashita as xi-jump-backup followed by an ID. To undo, close the game, move the new folder outside Ashita and restore the old folder as addons/xijump. After a crash restart without loading Jump.
