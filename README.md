# XI: Reimagined

*Preserve the world. Reimagine the experience.*

[![Adventure dashboard — six-member party, portraits, jobs, resources and buffs](docs/screenshots/aether/01-adventure-party.png)](docs/screenshots/aether/01-adventure-party.png)

I can check all six party members, their jobs and their buffs from the main menu. [View all 24 screenshots](docs/screenshots/README.md)

*These captures are from my own Forever setup. Some screens have changed since I recorded them.*

I love Final Fantasy XI. I want to keep Vana'diel, its story, and the way combat works. What I want to change is how it feels to play from the couch.

I play FFXI Forever Offline on a TV with a controller. When I press Attack, I want to get into the fight without cycling through targets. When someone in town tells me where to go next, I want to see their name, read what they're saying from across the room, and hear them speak. That's my idea of playing XI like a single-player Final Fantasy RPG.

I originally made these add-ons for myself and figured other people might enjoy them too. I mostly test them by playing. Bug reports are welcome, though I can't promise regular support, fixes, or compatibility with every setup.

## Downloads

**[Download all seven add-ons and both optional patches](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Reimagined-Aether-0.7.14.zip)** · [What changed](CHANGELOG.md)

I use Windows, FFXI Forever Offline and Ashita v4. Start with a working game. Every ZIP is cumulative. Pick the complete package or just the add-ons you want. Earlier release nicknames are labels for old versions. **You can skip every earlier patch.**

[First installation](#installation) · [Update one or more add-ons](#update-an-existing-installation) · [Undo an update](#rollback)

## Add-ons

| Download ZIP | Version | What it does | Instructions |
|---|---|---|---|
| [Aether](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Aether-0.7.14.zip) | 0.7.14 | Party menus, Camp, roles and Gambits. Requires compatible XIRML | [Guide](addons/aether/README.md) |
| [Echo](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Echo-0.3.40.zip) | 0.3.40 | Side notices that leave room for your character and party HUD | [Guide](addons/echo/README.md) |
| [Chronicle](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Chronicle-0.7.3.zip) | 0.7.3 | Large NPC dialogue and history | [Guide](addons/chronicle/README.md) |
| [Impact](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Impact-0.4.22.zip) | 0.4.22 | Animated damage, healing and defensive feedback | [Guide](addons/impact/README.md) |
| [Engage](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Engage-0.2.0.zip) | 0.2.0 | Controller-friendly targeting | [Guide](addons/engage/README.md) |
| [Trace](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Trace-0.1.2.zip) | 0.1.2 | Optional troubleshooting log | [Guide](addons/xitrace/README.md) |
| [Voices](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Voices-0.6.2.zip) | Lua 0.5.0 / Q4 0.6.2 / Precache 0.1.0 | Local NPC speech with a separate Windows companion | [Guide](addons/xivoices/README.md) |
| [Journal Controller](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/Journal-Controller-V2.zip) | V2 | Optional navigation for Kxteel’s Journal | [Guide](optional/Journal-Controller/README.md) |
| [tCrossBar TV](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/tCrossBar-2.21-TV-V2.zip) | V2 for 2.21 | Optional larger binding editor | [Guide](optional/tCrossBar-TV/README.md) |

**Aether and Echo install separately.** For Aether use the [Forever guide](AETHER-FOREVER-INSTALL.md). For Voices, [start the Windows companion](addons/xivoices/README.md#start-here-on-windows) before loading the add-on. Both optional XIRML experiments are in the Aether ZIP and off by default. [Trade counts](AETHER-FOREVER-INSTALL.md#experimental-trade-counts) and the [alternate DAT test](ALTERNATE-DAT-TEST.txt) are separate and cannot be combined.

[Alternate DAT companion only](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Aether-0.7.14-Alternate-DAT-Experimental.zip) · [All releases](https://github.com/mneloff-cloud/XI-Reimagined/releases)

## Installation

### Fresh installation

Download a named ZIP from the table above and choose **Extract All**. The complete ZIP also contains optional tools. Leave them alone unless you want their features.

### Choose your setup

- **Aether** — [Follow the Forever guide](AETHER-FOREVER-INSTALL.md). Fresh installs need the XIRML plugin and Python. The installer only handles Aether. To update Echo too, copy its folder separately using the steps below.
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
| [Voices](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Voices-0.6.2.zip) | `/addon load xivoices` | Wait for READY in Windows, then try `/xiv test` |
| [Aether](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Aether-0.7.14.zip) | `/addon load aether` | `/aether status`, then open the party menu |
| [Chronicle](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Chronicle-0.7.3.zip) | `/addon load chronicle` | `/chronicle test` shows sample dialogue |
| [Impact](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Impact-0.4.22.zip) | `/addon load impact` | `/impact test thunder` shows sample hits |
| [Engage](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Engage-0.2.0.zip) | `/addon load engage` | `/engage scan` checks nearby targets without attacking |
| [Echo alone](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Echo-0.3.40.zip) | `/addon load echo` | `/xecho test` shows sample notifications |
| [Trace](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Trace-0.1.2.zip) | `/addon load xitrace` | Only for troubleshooting. Reproduce the problem, then `/addon unload xitrace` and check XI-Trace.log |

If Ashita can’t find an add-on, check the folder depth and spelling. If two overlays compete, unload one at a time, for example `/addon unload impact`. If chat disappears, use `/xecho off` or `/addon unload echo`. Keep native choices and slash input available. To undo a manual update, close the game and restore the folder you backed up. For Aether, [use the rollback method for your install](AETHER-FOREVER-INSTALL.md#rollback).

## Update an existing installation

**Coming from the previous package?** Only Aether and Echo changed among the seven add-ons. Replace both Aether Lua files and `echo.lua` if you use both. Skip Chronicle 0.7.3, Impact 0.4.22 and tCrossBar TV V2 if already installed. No contract change is needed.

1. Save your Gambit drafts. Close FFXI, Ashita and any voice window. Back up your Ashita folder outside your installation, including settings, macros and portraits. Extract the new ZIP into an empty folder outside Ashita.
2. **Already have Aether and the modern menus working?** [Copy two Lua files from 0.7.12 or 0.7.13, or five files from older builds](AETHER-FOREVER-INSTALL.md#update-a-working-installation). Keep your XIRML plugin, settings, contract and portrait caches.
3. **Echo, Chronicle or Impact** — Copy just the matching Lua file into its existing folder. For example, copy `echo.lua` into `Ashita\addons\echo`. Use the same pattern for `chronicle.lua` and `impact.lua`. Update one at a time and try the checks under [Each time you play](#each-time-you-play).
4. **Engage, Trace and Voices** have unchanged code. Skip them if already installed. Leave voice assets, casting overrides and local paths in place. For the optional [TV patch](optional/tCrossBar-TV/README.md), use its own installer.
5. Never drag the whole package over Ashita. Leave your local configuration, macro folders and game files in place. Screenshots show my earlier setup and may differ from this preview.

## Optional patches

- **Journal** — X/Square in the main menu opens a loaded Journal. [Controller V2](optional/Journal-Controller/README.md) adds objective selection, scrolling and tracking. Skip it if your controls already work.
- **tCrossBar** — [TV V2](optional/tCrossBar-TV/README.md) enlarges the binding editor on 2.21. Keep your macros. Skip it if you already installed V2.
- **Trade correction** — Experimental and off by default. It keeps the modern trade window. Skip it during normal updates.

## Rollback

Close the game. For Journal, [restore its saved ui.lua](optional/Journal-Controller/README.md#rollback). For a manual update, put back the files you backed up, including any settings you changed. For an installer update, use [Aether’s backup procedure](AETHER-FOREVER-INSTALL.md#rollback) or [the TV patch backups](optional/tCrossBar-TV/README.md#rollback). If you tried the optional trade change, undo that first. Local backups cannot undo changes saved on the server.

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

When Combo lands, I want it to look different from an ordinary hit. [Impact](addons/impact/README.md) gives critical hits, weapon skills, magic bursts, and skillchains their own colors and motion. Try `/impact test thunder`, then use `/impact settings` to tone down anything that gets in the way.

| Impact · Regular hit | Impact · Critical hit |
|---|---|
| [![Floating damage and victory feedback](docs/screenshots/impact/01-hit-and-victory.png)](docs/screenshots/impact/01-hit-and-victory.png) | [![Gold critical-hit feedback](docs/screenshots/impact/02-critical-hit.png)](docs/screenshots/impact/02-critical-hit.png) |

After the fight, I want to see what I earned without digging through damage messages. [Echo](addons/echo/README.md) separates conversation, combat alerts, and status changes from things like XP, learned spells and abilities, loot, purchases, inventory updates, and system notices. My goal is to rarely need the chat log. I can still type slash commands, adjust `/xecho settings`, or check `/xecho history`. If messages go missing, `/xecho off` restores normal chat routing.

I keep notices to the side with `/xecho placement side`. To switch back, I use `/xecho placement legacy`. Echo filters recognized internal squad records while keeping player notices visible.

| Echo · Party conversation | Echo · Victory and rewards |
|---|---|
| [![Party dialogue overlay during combat](docs/screenshots/echo/01-party-conversation.png)](docs/screenshots/echo/01-party-conversation.png) | [![Victory and adventure rewards with party chatter](docs/screenshots/echo/02-victory-and-rewards.png)](docs/screenshots/echo/02-victory-and-rewards.png) |

### Following the story

In town, [Chronicle](addons/chronicle/README.md) puts the NPC's name and dialogue in a box I can read from the couch. I can adjust the layout and type in `/chronicle settings` and still use the game's own choices.

[Voices](addons/xivoices/README.md) adds locally generated speech and remembers voice assignments. The Q4 backend needs no paid speech service or API key. Its optional precache system can work on supported local dialogue in the background while giving live lines priority. The idea is for familiar lines to play almost immediately from compressed audio. Timing, casting, and cutscene coverage still vary.

### When something goes missing

If I get an item but never see the notification, I use [Trace](addons/xitrace/README.md) to check what reached the client. It's a passive troubleshooting tool. You can leave it off for normal play. Check logs for private text before sharing.

### Checking the party with Aether

I wanted opening the menu to feel like pulling up a party screen in a single-player Final Fantasy. With [Aether 0.7.14](addons/aether/README.md), I can see faces, HP, MP, TP and available EXP from the couch while still using the game's menu controls. In combat there's a compact party HUD and a target display. `/aether exp` refreshes available squad information and `/aether gambits` opens the existing editor.

| Aether · Solo menu | Party display in combat |
|---|---|
| [![Solo adventure dashboard](docs/screenshots/aether/02-solo-adventure.png)](docs/screenshots/aether/02-solo-adventure.png) | [![Full party HUD, Echo dialogue and in-game spell effects](docs/screenshots/combined/01-party-in-battle.png)](docs/screenshots/combined/01-party-in-battle.png) |

**Y/Triangle** opens Squad Management. Choose **Squad members** for one character, **Squad commands** for Call All, Dismiss All and group orders, or **Party presets** to save or recall a lineup. Rename presets in the original editor. **X/Square** opens Journal if loaded.

I use [Camp and Party roles](addons/aether/README.md#camp-and-party-roles) to check my squad’s setup. I can open the main menu out of combat and press **Y/Triangle** or type `/aether manage` to check a squad member’s gear or edit a saved Gambit rule. The setup guide walks me through choosing a weapon skill and TP thresholds. [Review and save the rules](addons/aether/README.md#quick-weapon-skill-setup) before reloading the add-on. [Command Deck controls](addons/aether/README.md#command-deck-and-gambits) rely on Forever’s existing Squads and Gambits features.

| Squad roster | Saved Gambit sets |
|---|---|
| [![Squad roster and selected member](docs/screenshots/aether/03-squad-roster.png)](docs/screenshots/aether/03-squad-roster.png) | [![Saved Gambit rule sets and assignments](docs/screenshots/aether/07-gambit-presets.png)](docs/screenshots/aether/07-gambit-presets.png) |

### Browsing the XIRML menus

| Equipment and inventory | Magic and spell selection |
|---|---|
| [![Themed equipment and inventory interface](docs/screenshots/xirml/01-equipment-and-inventory.png)](docs/screenshots/xirml/01-equipment-and-inventory.png) | [![Themed magic list and spell selection](docs/screenshots/xirml/03-magic-list.png)](docs/screenshots/xirml/03-magic-list.png) |

The Forever menu contract fix finally got the core menus working for me. I've included it with the preview so you can apply it in one go. The updated party layout, Echo rendering and public installer still need live testing. The nation/rank profile and a small coordinate readout remain unresolved.

## Development status

Current development snapshots, not a stable release or a guarantee of compatibility. Some recent revisions were tested against simulated messages or renderers rather than the actual game. Public Voices path and fresh-install changes are not yet Windows-tested. Read the individual notes.

See [the release checks](CHANGELOG.md) for what was tested. The trade correction is experimental.

## Reporting issues

If something is broken, include the add-on version, client setup, what happened and the actual error if available. Trace can help; review logs for names and other private text before sharing. No support schedule or promised fixes.

## Credits and licenses

Minzara — concept, design direction and in-game testing. Asher (ChatGPT) — implementation assistance. Independent fan project; not affiliated with Square Enix, Ashita or FFXI Forever. No game client, DAT files, third-party binaries, voice models, recorded audio or personal caches are distributed. Third-party sources and assets keep their own licenses. The Voices GPL notice is included; reference attribution is in `references.json` and the Voices guide. See [XIRML credits and GPL terms](compatibility/xirml/CREDITS.md) for the menu adaptations. No blanket repository license is selected.

The optional [tCrossBar TV patch](optional/tCrossBar-TV/README.md) credits ThornyFFXI and includes the upstream license and Ashita GPL notices.
