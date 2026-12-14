# XI: Reimagined

*Preserve the world. Reimagine the experience.*

I love Final Fantasy XI. I want to keep Vana'diel, its story, and the way combat works. What I want to change is how it feels to play from the couch.

I play FFXI Forever Offline on a TV with a controller. When I press Attack, I want to get into the fight without cycling through targets. When someone in town tells me where to go next, I want to see their name, read what they're saying from across the room, and hear them speak. That's my idea of playing XI like a single-player Final Fantasy RPG.

I originally made these add-ons for myself and figured other people might enjoy them too. I mostly test them by playing. Bug reports are welcome, though I can't promise regular support, fixes, or compatibility with every setup.

## Add-ons

| Add-on | Current development version | Purpose |
|---|---|---|
| [Chronicle](addons/chronicle/README.md) | 0.6.5 | Large JRPG-style dialogue and cinematic presentation |
| [Impact](addons/impact/README.md) | 0.4.20 Shock | Modern animated damage, weapon skills, and combat feedback |
| [Echo](addons/echo/README.md) | 0.3.28 | Cleaner chat, combat, progression and system notifications |
| [Engage](addons/engage/README.md) | 0.2.0 | Attack or use an offensive action without manually cycling targets |
| [Voices](addons/xivoices/README.md) | Lua 0.5.0 / Q4 0.6.2 / Precache 0.1.0 | Local NPC voices, stable casting, compressed audio and background precaching |
| [Trace](addons/xitrace/README.md) | 0.1.2 | Optional diagnostics for development and bug reports |

## How I use them together

### Starting a fight with Engage

With [Engage](addons/engage/README.md) loaded, make an **Attack** button in tCrossBar with a one-line macro, `/attack`. You can also bind `/engage attack` directly. I can pick a particular enemy when it matters, or just press Attack without selecting one first.

By default, Engage keeps my current valid enemy, then tries the party's battle target if I need one, then looks for the nearest eligible enemy. That last step can start a fight with an unclaimed monster nearby, so I pick my target first in a crowd.

Each of these can go on its own button, too.

| What I want to do | tCrossBar macro |
|---|---|
| Make a ranged attack | `/engage ranged` |
| Use a weapon skill | `/engage ws "Combo"` |
| Cast an offensive spell | `/engage ma "Fire"` |
| Use a job ability | `/engage ja "Provoke"` |

I choose the action. Engage helps with targeting and drawing my weapon where appropriate. TP, recasts, ammunition, and normal combat restrictions still apply. It leaves heals, buffs, and self-targeted actions alone and won't pick another enemy after a kill.

### Seeing what happened

When Combo lands, I want it to look different from an ordinary hit. [Impact](addons/impact/README.md) gives critical hits, weapon skills, magic bursts, and skillchains their own colors and motion. Try `/impact test shock`, then use `/impact settings` to tone down anything that gets in the way.

After the fight, I want to see what I earned without digging through damage messages. [Echo](addons/echo/README.md) separates conversation, combat alerts, and status changes from things like XP, learned spells and abilities, loot, purchases, inventory updates, and system notices. My goal is to rarely need the chat log. I can still type slash commands, adjust `/xecho settings`, or check `/xecho history`. If messages go missing, `/xecho off` restores normal chat routing.

### Following the story

In town, [Chronicle](addons/chronicle/README.md) puts the NPC's name and dialogue in a box I can read from the couch. I can adjust the layout and type in `/chronicle settings` and still use the game's own choices.

[Voices](addons/xivoices/README.md) adds locally generated speech and remembers voice assignments. The Q4 backend needs no paid speech service or API key. Its optional precache system can work on supported local dialogue in the background while giving live lines priority. The idea is for familiar lines to play almost immediately from compressed audio. Timing, casting, and cutscene coverage still vary.

### When something goes missing

If I get an item but never see the notification, I use [Trace](addons/xitrace/README.md) to check what reached the client. It's a passive troubleshooting tool. You can leave it off for normal play. Check logs for private text before sharing.

## XI: Aether (in development)

Aether is the final piece I have planned for XI: Reimagined. I'd like checking my character, changing equipment, finding an item, and browsing abilities to feel like parts of one consistent menu system. My goal is to make it easy to read on a TV and navigate with a controller. I'm still working on it, and there's no public download yet.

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
