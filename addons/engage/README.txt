START HERE: Open README.md in this folder with Notepad for the current setup steps.
Or read them online at https://github.com/mneloff-cloud/XI-Reimagined/blob/main/addons/engage/README.md
The notes below include earlier development instructions. Follow the current guide for installation.

XI: Engage 0.2.0 — Minzara and Asher
Experimental Ashita v4 addon for FFXI Forever Offline.

INSTALL: Copy engage folder into Ashita/addons, then enable it in Forever or type /addon load engage.
No server files, macros, DLLs or databases are changed. Uses normal game commands only.

Default: Intercepts standard offensive slash commands (including tCrossBar macros). Keeps a selected living monster; otherwise tries the party battle target, then scans the loaded entities for the nearest eligible monster. It requests selection with a local assist-response packet (0x058); native /targetbnpc is a fallback. Auto-selected targets must be alive, within 24 yalms and unclaimed or party-claimed. Selection must be confirmed by matching the exact entity ID before the attack command is issued. No repeated cycling. Explicit <bt> never falls back to a random monster. It does not intercept native menu actions if they do not emit a slash command. Bind /engage attack or /engage ranged to tCrossBar if necessary.

/attack, /a, /ra, /shoot, /throw, /range, /rangedattack, /ws, /weaponskill, /ma, /magic, /ja, /jobability are supported when their target is omitted, <t>, <bt>, <st>, or <stnpc>. Other explicit targets are left alone. Resource target masks identify enemy-only spells and job abilities; unknown abilities are left alone except a small known offensive list. Sneak Attack, Cure, Protect, Boost, Berserk and self-target macros are not changed. Self/party weapon skills (Starlight, Moonlight, Dagan, Myrkr) are excluded.

When idle, an offensive input selects a target and requests normal engagement, waits until engaged and for a configurable draw delay, then sends the original action once. If engagement does not succeed, ranged attacks/spells/abilities are attempted once with the same target; weapon skills are cancelled. No automated combat loops, no auto-pulls after kills, no cooldown/TP/ammo/range bypass. Pending commands cancel on target changes, zone, disengage slash command, new intercepted action, unload or toggle. Manual menu disengage during a pending idle request may not be detected until status changes; /engage cancel is explicit.

Commands:
 /engage on / off                enable/disable
 /engage help                    command list
 /engage status                  settings summary and pending phase
 /engage scan                    show confirmed target, status, nearest eligible enemy
 /engage exact on|off            local exact selection (default on); native fallback if off
 /engage cancel                  cancel queued action (does not disengage)
 /engage reset                   restore defaults
 /engage attack                  direct smart attack (tCrossBar binding)
 /engage ranged                  direct smart ranged attack
 /engage ws "Combo"               direct weapon skill
 /engage ma "Fire"                direct offensive spell
 /engage ja "Provoke"             direct offensive ability
 /engage range 24                auto-target distance (5–35 yalms)
 /engage drawdelay .65          wait after engagement (0.3–2.5 sec)
 /engage timeout 3               engagement timeout (1–5 sec)
 /engage party on|off            prefer party battle target
 /engage nearest on|off          allow native nearest enemy fallback
 /engage autoattack on|off       automatically engage on offensive input
 /engage spells on|off           intercept hostile magic
 /engage abilities on|off        intercept hostile job abilities
 /engage weaponskills on|off     intercept weapon skills
 /engage ranged on|off           intercept ranged attack macros
 /engage subtarget on|off        replace offensive <st> / <stnpc> prompts
 /engage verbose on|off          log commands and cancellation reasons
 /addon unload engage            unload addon

TEST: Outside town, choose a harmless low-level mob. Try /engage attack with no target. Disengage. Try /ra <t> or /engage ranged with ranged weapon and ammo equipped. Try /ws "Combo" <t> at sufficient TP while idle. Check self abilities still work normally. Adjust drawdelay upward if weapon skill fails while drawing. Use /engage verbose on for diagnostics. Test with your party and Gambits before broad use; other addons emitting the same slash commands may also be intercepted. Native target selection, resource data, command dispatch and timing need real-game validation.

UPDATE FROM 0.1.0
Uses a one-time scan per manual action, skips dead and other-party-claimed
monsters, selects the nearest eligible monster by ID and confirms the selection
before issuing /attack <t>. Uses a Windows monotonic wall clock and server
status for timing; default draw delay lowered to .65s (increase if skills fail).
No outgoing combat packets are fabricated; normal game commands remain in use.
Local 0x058 selection uses Ashita's documented AddIncomingPacket interface;
this method still needs live testing with Forever. If it does not select the
monster, try /engage exact off to use native selection; /engage scan helps
identify what the addon sees. Temporarily /xecho off to see diagnostics.
Mocked checks: nearest eligible selection, claim/dead filtering, attack, ranged,
Combo, Fire, self and heal bypass. This does not validate game-client behavior.
References:
https://github.com/AshitaXI/Ashita-v4beta/blob/main/addons/libs/annotations/SDK/IPacketManager.lua
https://github.com/Windower/Lua/blob/dev/addons/libs/packets/fields.lua
