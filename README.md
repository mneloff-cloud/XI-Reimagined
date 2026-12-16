# XI: Reimagined

*Preserve the world. Reimagine the experience.*

[![Adventure dashboard — six-member party, portraits, jobs, resources and buffs](docs/screenshots/aether/01-adventure-party.png)](docs/screenshots/aether/01-adventure-party.png)

I can check all six party members, their jobs and their buffs from the main menu. [View all 24 screenshots](docs/screenshots/README.md)

*These captures are from my own Forever setup. Some screens have changed since I recorded them.*

I love Final Fantasy XI. I want to keep Vana'diel, its story, and the way combat works. What I want to change is how it feels to play from the couch.

I play FFXI Forever Offline on a TV with a controller. When I press Attack, I want to get into the fight without cycling through targets. When someone in town tells me where to go next, I want to see their name, read what they're saying from across the room, and hear them speak. That's my idea of playing XI like a single-player Final Fantasy RPG.

I originally made these add-ons for myself and figured other people might enjoy them too. I mostly test them by playing. Bug reports are welcome, though I can't promise regular support, fixes, or compatibility with every setup.

## Downloads

If you’re reading this on Windows, you can open any README.md file with Notepad. On GitHub, use the named ZIP links below. The automatic Source code links on release pages include the entire repository.

**First time here?** I’d start with one add-on, check it works, then add the next one. I use Windows, FFXI Forever Offline and Ashita v4. You’ll need a working game first. These downloads don’t include a game client, server or launcher.

[Jump to installation](#installation) · [Aether and XIRML walkthrough](AETHER-FOREVER-INSTALL.md) · [Voices walkthrough](addons/xivoices/README.md#start-here-on-windows)

- [All seven add-ons](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Reimagined-Wayfinder-dev.zip) for a fresh setup. Install only the ones you want.
- [Aether 0.7.7 Wayfinder for Forever](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Aether-0.7.7-Wayfinder-Public.zip) with the Command Deck for Squads and Gambits. Install Echo separately. This has the cumulative XIRML fix, theme, templates, portrait tools and rollback script. Skip the old patches.
- [Echo 0.3.37 Sovereign](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Echo-0.3.37-Sovereign-Public.zip) if you just want chat and notification changes. Copy the extracted `echo` folder into `Ashita/addons`. [Other individual downloads](https://github.com/mneloff-cloud/XI-Reimagined/releases).

- [Experimental alternate DAT test](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Aether-0.7.7-Alternate-DAT-Experimental.zip) for the specific 4,283,184-byte menu file only. [Read the test instructions](ALTERNATE-DAT-TEST.txt) before trying it. The regular Wayfinder package also includes this optional tool.

**Already installed XI: Reimagined? You do not need a fresh install.** [Update an existing Aether installation](AETHER-FOREVER-INSTALL.md#update-a-working-installation). For other add-ons, close the game, download the desired newer ZIP, back up the matching add-on folder and copy the new folder into `Ashita/addons`. Leave `Ashita/config`, portraits and saved macros in place.

Crystal (Aether 0.7.3), Sovereign (Aether 0.7.5 and Echo 0.3.37) and Wayfinder (Aether 0.7.7) are development build names, not separate add-ons or prerequisites. Use the numeric version shown in each download. Only run the full Aether installer if you are setting it up for the first time or need to repair the XIRML integration.

**[Download Voices alone](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XIVoices-0.6.2-dev.zip) · [Windows setup and first voice test](addons/xivoices/README.md#start-here-on-windows)**

Run `SETUP-VOICES.cmd` once. Each time you play, open `START-VOICES-Q4-LATENCY.cmd` and leave it running when you see **READY**. In game, load Voices and type `/xiv test`. Ignore the old Pocket startup message when using Q4.

**For Aether, start with the [Forever installation guide](AETHER-FOREVER-INSTALL.md).** You'll need an existing compatible XIRML installation. Copying the Lua folder alone won't fix the menus.

## Add-ons

| Add-on | Current development version | Purpose |
|---|---|---|
| [Aether](addons/aether/README.md) | 0.7.7 Wayfinder | Squad Management, Gambits, party menus and combat HUD for compatible Forever XIRML setups |
| [Chronicle](addons/chronicle/README.md) | 0.6.5 | Large JRPG-style dialogue and cinematic presentation |
| [Impact](addons/impact/README.md) | 0.4.20 Shock | Modern animated damage, weapon skills, and combat feedback |
| [Echo](addons/echo/README.md) | 0.3.37 | Cleaner chat, combat, progression and system notifications |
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

[![Combat targeting and command menu](docs/screenshots/combined/03-combat-target.png)](docs/screenshots/combined/03-combat-target.png)

*The target display and command menu during a fight.*

### Seeing what happened

When Combo lands, I want it to look different from an ordinary hit. [Impact](addons/impact/README.md) gives critical hits, weapon skills, magic bursts, and skillchains their own colors and motion. Try `/impact test shock`, then use `/impact settings` to tone down anything that gets in the way.

| Impact · Regular hit | Impact · Critical hit |
|---|---|
| [![Floating damage and victory feedback](docs/screenshots/impact/01-hit-and-victory.png)](docs/screenshots/impact/01-hit-and-victory.png) | [![Gold critical-hit feedback](docs/screenshots/impact/02-critical-hit.png)](docs/screenshots/impact/02-critical-hit.png) |

After the fight, I want to see what I earned without digging through damage messages. [Echo](addons/echo/README.md) separates conversation, combat alerts, and status changes from things like XP, learned spells and abilities, loot, purchases, inventory updates, and system notices. My goal is to rarely need the chat log. I can still type slash commands, adjust `/xecho settings`, or check `/xecho history`. If messages go missing, `/xecho off` restores normal chat routing.

Echo 0.3.37 Sovereign matches the new Aether theme. When I edit Gambits, Echo hides recognized background messages from Forever while keeping player notices visible. I can still see when a squad member needs a rule set up.

| Echo · Party conversation | Echo · Victory and rewards |
|---|---|
| [![Party dialogue overlay during combat](docs/screenshots/echo/01-party-conversation.png)](docs/screenshots/echo/01-party-conversation.png) | [![Victory and adventure rewards with party chatter](docs/screenshots/echo/02-victory-and-rewards.png)](docs/screenshots/echo/02-victory-and-rewards.png) |

### Following the story

In town, [Chronicle](addons/chronicle/README.md) puts the NPC's name and dialogue in a box I can read from the couch. I can adjust the layout and type in `/chronicle settings` and still use the game's own choices.

[Voices](addons/xivoices/README.md) adds locally generated speech and remembers voice assignments. The Q4 backend needs no paid speech service or API key. Its optional precache system can work on supported local dialogue in the background while giving live lines priority. The idea is for familiar lines to play almost immediately from compressed audio. Timing, casting, and cutscene coverage still vary.

### When something goes missing

If I get an item but never see the notification, I use [Trace](addons/xitrace/README.md) to check what reached the client. It's a passive troubleshooting tool. You can leave it off for normal play. Check logs for private text before sharing.

### Checking the party with Aether

I wanted opening the menu to feel like pulling up a party screen in a single-player Final Fantasy. With [Aether 0.7.7 Wayfinder](addons/aether/README.md), I can see faces, HP, MP, TP and available EXP from the couch while still using the game's menu controls. In combat there's a compact party HUD and a target display. `/aether exp` refreshes available squad information and `/aether gambits` opens the existing editor.

| Aether · Solo menu | Party display in combat |
|---|---|
| [![Solo adventure dashboard](docs/screenshots/aether/02-solo-adventure.png)](docs/screenshots/aether/02-solo-adventure.png) | [![Full party HUD, Echo dialogue and in-game spell effects](docs/screenshots/combined/01-party-in-battle.png)](docs/screenshots/combined/01-party-in-battle.png) |

I can now open the main menu out of combat and press **Y/Triangle** or type `/aether manage` to check a squad member’s gear or edit a saved Gambit rule. Wayfinder walks me through choosing a weapon skill and TP thresholds. [Review and save the rules](addons/aether/README.md#quick-weapon-skill-setup) before reloading the add-on. [Command Deck controls](addons/aether/README.md#command-deck-and-gambits) rely on Forever’s existing Squads and Gambits features.

| Squad roster | Saved Gambit sets |
|---|---|
| [![Squad roster and selected member](docs/screenshots/aether/03-squad-roster.png)](docs/screenshots/aether/03-squad-roster.png) | [![Saved Gambit rule sets and assignments](docs/screenshots/aether/07-gambit-presets.png)](docs/screenshots/aether/07-gambit-presets.png) |

### Browsing the XIRML menus

| Equipment and inventory | Magic and spell selection |
|---|---|
| [![Themed equipment and inventory interface](docs/screenshots/xirml/01-equipment-and-inventory.png)](docs/screenshots/xirml/01-equipment-and-inventory.png) | [![Themed magic list and spell selection](docs/screenshots/xirml/03-magic-list.png)](docs/screenshots/xirml/03-magic-list.png) |

The Forever menu contract fix finally got the core menus working for me. I've included it with the preview so you can apply it in one go. The latest Wayfinder layout, Echo rendering and public installer still need live testing. The nation/rank profile and a small coordinate readout remain unresolved.

## Installation

### Choose your setup

- **Aether Wayfinder** — [Follow the Forever guide](AETHER-FOREVER-INSTALL.md). Fresh installs need the XIRML plugin and Python. The installer only handles Aether. To update Echo too, copy its folder separately using the steps below.
- **Voices** — [Follow the Windows guide](addons/xivoices/README.md#start-here-on-windows). You need 64-bit Python 3.11, Git for Windows and a separate voice window running while you play.
- **Chronicle, Impact, Engage, standalone Echo or Trace** — Use the steps below. You can skip Python and XIRML for these.

### Once on your computer

1. Close FFXI and Ashita. Open the Ashita folder your launcher uses. Look for `addons`, `config` and `plugins`. Back up existing add-ons and settings outside that folder.
2. Right-click the downloaded ZIP and choose **Extract All**. Open the extracted folder. In the full package, open `addons`. In an individual download, the add-on folder is already there.
3. Copy just the folder you want into `Ashita\addons`. For example, Impact should end up at `Ashita\addons\impact\impact.lua`. If you see `impact\impact\impact.lua`, move the inner folder up one level.

### Each time you play

Launch Forever and log in. Type **one command at a time in game chat**, pressing Enter after each. Only load what you installed. Skip a load command if your launcher already ran it. If you use XIRML, run `/load xirml` first if needed, then `/xirml chat off`.

| Download | Load in this order | First check |
|---|---|---|
| [Voices](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XIVoices-0.6.2-dev.zip) | `/addon load xivoices` | Wait for READY in Windows, then try `/xiv test` |
| [Aether Wayfinder](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Aether-0.7.7-Wayfinder-Public.zip) | `/addon load aether` | `/aether status`, then open the party menu |
| [Chronicle](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/Chronicle-0.6.5-dev.zip) | `/addon load chronicle` | `/chronicle test` shows sample dialogue |
| [Impact](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/Impact-0.4.20-dev.zip) | `/addon load impact` | `/impact test shock` shows sample hits |
| [Engage](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/Engage-0.2.0-dev.zip) | `/addon load engage` | `/engage scan` checks nearby targets without attacking |
| [Echo alone](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Echo-0.3.37-Sovereign-Public.zip) | `/addon load echo` | `/xecho test` shows sample notifications |
| [Trace](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XITrace-0.1.2-dev.zip) | `/addon load xitrace` | Only for troubleshooting. Reproduce the problem, then `/addon unload xitrace` and check XI-Trace.log |

If Ashita can’t find an add-on, check the folder depth and spelling. If two overlays compete, unload one at a time, for example `/addon unload impact`. If chat disappears, use `/xecho off` or `/addon unload echo`. Keep native choices and slash input available. To undo a manual update, close the game and restore the folder you backed up. For Aether, [restore the installer backup](AETHER-FOREVER-INSTALL.md#rollback) as well.

## Development status

Current development snapshots, not a stable release or a guarantee of compatibility. Some recent revisions were tested against simulated messages or renderers rather than the actual game. Public Voices path and fresh-install changes are not yet Windows-tested. Read the individual notes.

## Reporting issues

If something is broken, include the add-on version, client setup, what happened and the actual error if available. Trace can help; review logs for names and other private text before sharing. No support schedule or promised fixes.

## Credits and licenses

Minzara — concept, design direction and in-game testing. Asher (ChatGPT) — implementation assistance. Independent fan project; not affiliated with Square Enix, Ashita or FFXI Forever. No game client, DAT files, third-party binaries, voice models, recorded audio or personal caches are distributed. Third-party sources and assets keep their own licenses. The Voices GPL notice is included; reference attribution is in `references.json` and the Voices guide. See [XIRML credits and GPL terms](compatibility/xirml/CREDITS.md) for the menu adaptations. No blanket repository license is selected.
