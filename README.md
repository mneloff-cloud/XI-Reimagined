# XI: Reimagined

*Preserve the world. Reimagine the experience.*

I originally made these add-ons for myself. I play Final Fantasy XI offline, and I wanted it to feel more like a single-player Final Fantasy RPG. I wanted bigger dialogue, less chat clutter, more impact to combat, easier controller use, and NPCs that actually talk.

I figured other people might enjoy some of this too, so I'm sharing it. I'm not trying to make some professionally supported mod pack. I mostly test things by playing the game myself and change whatever bothers me. Feel free to send bug reports if you find something, but I can't promise I'll fix everything or test every setup. I'm making the game I want to play.

## Add-ons

| Add-on | Current development version | Purpose |
|---|---|---|
| [Chronicle](addons/chronicle/README.md) | 0.6.5 | Large JRPG-style dialogue and cinematic presentation |
| [Impact](addons/impact/README.md) | 0.4.20 Shock | Modern animated damage, weapon skills, and combat feedback |
| [Echo](addons/echo/README.md) | 0.3.28 | Cleaner chat, combat, progression and system notifications |
| [Engage](addons/engage/README.md) | 0.2.0 | More natural controller-friendly offensive targeting |
| [Voices](addons/xivoices/README.md) | Lua 0.5.0 / Q4 0.6.2 / Precache 0.1.0 | Local NPC voices, stable casting, compressed audio and background precaching |
| [Trace](addons/xitrace/README.md) | 0.1.2 | Optional diagnostics for development and bug reports |

## XI: Aether (in development)

I'm working on XI: Aether, a menu overhaul and the final piece I have planned for XI: Reimagined. I play on a TV with a controller, so I want the menus to be easier to read from the couch and more natural to navigate.

There's no download yet. I'll add one here once I've had a chance to test it in-game.

## Installation

Windows / Ashita v4; developed around FFXI Forever Offline. These are client-side add-ons, not an offline server, game client or replacement launcher. Other setups have not been verified. Download this repository as ZIP, extract, and copy the desired folders from `addons/` into your own `Ashita/addons/` directory. Keep a backup of your previous versions and local settings. Voices needs additional setup; read its guide before starting. Enable in your launcher or load in game:

```text
/addon load xivoices
/addon load chronicle
/addon load impact
/addon load engage
/addon load echo
/addon load xitrace
```

Load Voices before other dialogue listeners where possible; Echo after ordinary text listeners; Trace last, only when diagnosing. Disable conflicting overlays. You don't need every add-on. If chat disappears, `/xecho off` or `/addon unload echo`. Use `/addon unload <folder>` for other add-ons. Keep native menu choices and slash input available. After Impact is working, you may set native Damage Display to Log to avoid duplicate floating numbers.

## Development status

Current development snapshots, not a stable release or a guarantee of compatibility. Some recent revisions were tested against simulated messages or renderers rather than the actual game. Public Voices path and fresh-install changes are not yet Windows-tested. Read the individual notes.

## Reporting issues

If something is broken, include the add-on version, client setup, what happened and the actual error if available. Trace can help; review logs for names and other private text before sharing. No support schedule or promised fixes.

## Credits and licenses

Minzara — concept, design direction and in-game testing. Asher (ChatGPT) — implementation assistance. Independent fan project; not affiliated with Square Enix, Ashita or FFXI Forever. No game client, DAT files, third-party binaries, voice models, recorded audio or personal caches are distributed. Third-party sources and assets keep their own licenses. The Voices GPL notice is included; reference attribution is in `references.json` and the Voices guide. No blanket repository license is selected.
