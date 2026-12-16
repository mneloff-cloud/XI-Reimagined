# XI: Reimagined update history

## Aether 0.7.14, Echo 0.3.40 and optional Journal Controller V2

- Squad Management now groups members, Camp, Party Roles, group commands and presets. Y/Triangle opens Squads. X/Square calls Journal. Camp supports multiple enemies and members can hold multiple roles.
- Echo reserves space around the character and party HUD, deferring overflow. Live placement needs checking.
- The optional Journal patch adds objective selection, scrolling, pinning, compass control and mission/quest switching. V2 accepts layouts without the toolbar legend. Offline checks covered installation, mismatch refusal, repeat installation and rollback. Controller handoff needs in-game testing.
- [Update Aether](AETHER-FOREVER-INSTALL.md#update-a-working-installation) and replace Echo’s echo.lua separately. All other add-ons, tCrossBar TV V2 and XIRML assets carry over. Trade remains experimental and optional.

## December 15, 2026 public preview

All current downloads are cumulative. [Choose a download](README.md#downloads) or [update an existing installation](README.md#update-an-existing-installation).

| Component | Changes |
|---|---|
| Aether 0.7.12 | Controller access to Camp and Party roles, current party selection in the panel and no detached pointer. Keeps the Command Deck, Gambits, guided weapon skill setup and session drafts. |
| XIRML | Updated party template alongside both theme files. Existing installations use the five-file update. The separate experimental trade tool changes eight quantity fields on the recognized standard contract only. The alternate DAT tool remains optional. |
| Echo 0.3.39 | Side placement, previous layout option, updated reward routing and message filtering. |
| Chronicle 0.7.3 | Larger dialogue renderer, compact and automatic layouts, comic mode and a TV preset. Existing display choices are retained. |
| Impact 0.4.22 | New movement, fonts and dark glyph outlines without solid backgrounds. |
| Optional tCrossBar TV V2 | Larger binding editor for 2.21. Includes an upgrade from V1. |
| Unchanged | Engage 0.2.0, Trace 0.1.2 and Voices Lua 0.5.0 / Q4 0.6.2 / Precache 0.1.0 keep their existing code. |

## What was checked

Lua parsing, Python syntax, ZIP contents and links were checked. The standard and alternate contract transformations were checked against the matching upstream contract. A simulated installation tested rejection, backup and restore. The optional trade test used the recognized contract and a simulated DAT check. The TV patch was exercised in Linux PowerShell against clean 2.21, simulated V1, repeat, partial and unsupported inputs.

Live Windows installation, game rendering, controller behavior, server responses and the trade experiment remain unverified. The trade test leaves XIRML drawing the handover screen.

[Earlier Aether and Echo changes](AETHER-ECHO-CHANGELOG.md) · [Previous downloads](https://github.com/mneloff-cloud/XI-Reimagined/releases)
