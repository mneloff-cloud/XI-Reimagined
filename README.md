# XI: Reimagined

*Preserve the world. Reimagine the experience.*

[![Aether · Party menu](docs/screenshots/01-aether-full-party.png)](docs/screenshots/01-aether-full-party.png)

Aether party menu from the Harmony build. [View all nine screenshots](docs/screenshots/README.md)

I love Final Fantasy XI. I want to keep Vana'diel, its story, and the way combat works. What I want to change is how it feels to play from the couch.

I play FFXI Forever Offline on a TV with a controller. When I press Attack, I want to get into the fight without cycling through targets. When someone in town tells me where to go next, I want to see their name, read what they're saying from across the room, and hear them speak. That's my idea of playing XI like a single-player Final Fantasy RPG.

I originally made these add-ons for myself and figured other people might enjoy them too. I mostly test them by playing. Bug reports are welcome, though I can't promise regular support, fixes, or compatibility with every setup.

## Downloads

- [All seven add-ons](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Reimagined-Serenity-dev.zip) for a fresh setup. Install only the ones you want.
- [Aether 0.6.3 + Echo 0.3.34 for Forever](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/Aether-0.6.3-Echo-0.3.34-dev.zip) if you're updating. This has the cumulative XIRML fix, theme, templates, portrait tools and rollback script. Skip the old patches.
- [Echo 0.3.34 alone](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/Echo-0.3.34-dev.zip) if you just want chat and notification changes. Copy the extracted `echo` folder into `Ashita/addons`. [Other individual downloads](https://github.com/mneloff-cloud/XI-Reimagined/releases).

**[Download Voices alone](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XIVoices-0.6.2-dev.zip) · [Windows setup and first voice test](addons/xivoices/README.md#start-here-on-windows)**

Run `SETUP-VOICES.cmd` once. Each time you play, open `START-VOICES-Q4-LATENCY.cmd` and leave it running when you see **READY**. In game, load Voices and type `/xiv test`. Ignore the old Pocket startup message when using Q4.

**For Aether, start with the [Forever installation guide](AETHER-FOREVER-INSTALL.md).** You'll need an existing compatible XIRML installation. Copying the Lua folder alone won't fix the menus.

## Add-ons

| Add-on | Current development version | Purpose |
|---|---|---|
| [Aether](addons/aether/README.md) | 0.6.3 Serenity | Party menus and combat HUD for compatible Forever XIRML setups |
| [Chronicle](addons/chronicle/README.md) | 0.6.5 | Large JRPG-style dialogue and cinematic presentation |
| [Impact](addons/impact/README.md) | 0.4.20 Shock | Modern animated damage, weapon skills, and combat feedback |
| [Echo](addons/echo/README.md) | 0.3.34 | Cleaner chat, combat, progression and system notifications |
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

### Checking the party with Aether

I wanted opening the menu to feel like pulling up a party screen in a single-player Final Fantasy. With [Aether 0.6.3 Serenity](addons/aether/README.md), I can see faces, HP, MP, TP and available EXP from the couch while still using the game's menu controls. In combat there's a compact party HUD and a target display. `/aether exp` refreshes available squad information and `/aether gambits` opens the existing editor.

The Forever menu contract fix finally got the core menus working for me. I've included it with the preview so you can apply it in one go. The latest Serenity layout, Echo rendering and public installer still need live testing. The nation/rank profile and a small coordinate readout remain unresolved.

## Installation

**Aether and Echo together:** Close the game and Ashita, back up Ashita, and extract the full or paired ZIP outside your installation. Run the [compatibility check](AETHER-FOREVER-INSTALL.md) before applying anything. Keep the backup path for rollback. The installer includes Echo. Follow the guide for portraits, startup and recovery. With XIRML, use `/xirml chat off` so Echo can receive native text. Check `/aether status` and `/xecho diagnose` after loading.

**Other add-ons:** Windows / Ashita v4; developed around FFXI Forever Offline. These are client-side add-ons, not an offline server, game client or replacement launcher. Other setups have not been verified. Download this repository as ZIP, extract, and copy the desired standalone folders from `addons/` into your own `Ashita/addons/` directory. Keep a backup of your previous versions and local settings. For Voices, [set up the Windows companion first](addons/xivoices/README.md#start-here-on-windows). Enable in your launcher or load in game:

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

Minzara — concept, design direction and in-game testing. Asher (ChatGPT) — implementation assistance. Independent fan project; not affiliated with Square Enix, Ashita or FFXI Forever. No game client, DAT files, third-party binaries, voice models, recorded audio or personal caches are distributed. Third-party sources and assets keep their own licenses. The Voices GPL notice is included; reference attribution is in `references.json` and the Voices guide. See [XIRML credits and GPL terms](compatibility/xirml/CREDITS.md) for the menu adaptations. No blanket repository license is selected.
