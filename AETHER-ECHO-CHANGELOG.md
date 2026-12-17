# Aether, Echo and Forever compatibility — recovered development notes

Historical patch instructions below are for reference. [Use the current installation guide](AETHER-FOREVER-INSTALL.md) and skip earlier patches.

## Collection with Aether 0.7.31

- Aether 0.7.31 adds tactical squad orders, field prompts, shared input focus and menu shortcuts. The updated party template goes with all six Lua files. Existing XIRML contract options remain. Trade counts are experimental and optional.
- Echo 0.3.46 adds the Adventure Ledger. Chronicle 0.7.10 adds the Lore Compendium. Voices 0.5.4 can narrate discoveries. Keep your settings and local records.
- Impact 0.4.23 revises weapon skill feedback. Engage 0.2.4 adds field attacks and a prompt.
- Atlas 0.12 integrates Boussole and Journal. Jump 0.1.2 is experimental and restricted to local Forever Offline. Native menu enlargement and Navigation Probe 0.1.0 are optional.
- Trace 0.1.2, Journal Controller V2, tCrossBar TV V2 and the existing public Q4, precache and casting tools remain available separately.

[Installation and downloads](README.md#downloads) · [Update only what you use](README.md#update-an-existing-installation)

## Aether 0.7.14, Echo 0.3.40 and optional Journal Controller V2

- Squad Management now groups members, Camp, Party Roles, group commands and presets. Y/Triangle opens Squads. X/Square calls Journal. Camp supports multiple enemies and members can hold multiple roles.
- Echo reserves space around the character and party HUD, deferring overflow. Live placement needs checking.
- The optional Journal patch adds objective selection, scrolling, pinning, compass control and mission/quest switching. V2 accepts layouts without the toolbar legend. Offline checks covered installation, mismatch refusal, repeat installation and rollback. Controller handoff needs in-game testing.
- [Update Aether](AETHER-FOREVER-INSTALL.md#update-a-working-installation) and replace Echo’s echo.lua separately. All other add-ons, tCrossBar TV V2 and XIRML assets carry over. Trade remains experimental and optional.

## Aether 0.7.12 and Echo 0.3.39

Aether adds Camp and Party roles, updates selection and pairs with the new party template. Echo adds side placement and revises notifications and filtering. [Current update steps](AETHER-FOREVER-INSTALL.md#update-a-working-installation) replace the older four-file instructions. Historical build names below identify earlier releases only.

## Aether 0.7.7

- Guided weapon skill setup, up to six preferred skills where supported, active rules first, and session drafts. Saving normalizes short rules to the 16-field condition format, including `SC_AVAILABLE.E`. A failed save keeps the draft. Refresh before retrying.
- Back works during pending requests. The Sovereign theme updates panel details and text. Aether yields to known Mog House, storage and sorting windows.
- This earlier release used a four-file update. The personal setup was reported stable. Earlier development checks simulated rule saving and rejection, navigation and drawing. Live Windows testing of the public package is still pending.

## Echo 0.3.37 Sovereign

Updated notifications, typography, history and settings. Keeps Quiet Ledger filtering. Public rendering still needs in-game testing.

## Echo 0.3.36 Quiet Ledger

Filters recognized internal Forever Squad and Gambit records while preserving player notices and native menu choices.

## Aether 0.7.3 Crystal

The new controller bridge opens Squad Management from the main menu. Crystal improves the shortcut layout, item names and Gambit condition descriptions. Echo now installs separately. The optional experimental companion accepts one additional DAT fingerprint. Live Windows and controller checks are pending.

## Echo 0.3.35 Vana'diel

New party dialogue styling and reward headings retain 0.3.34 routing, menu deferral and stale action expiry. Rendering still needs in-game testing.

## Earlier builds

Historical incremental notes, for context only. **Install the cumulative public package, not each old patch.** Rollback paths mentioned in older notes refer to the original private archives and are not included; use your installer backup instead. The original contract worked in the developer’s setup; later changes were not all live tested.

## XIRML_Forever_Contract_Test_Ready

XIRML Forever contract compatibility TEST

Close FFXI and Ashita. Back up config/xirml/data/contracts/en-US.json (a copy of the original supplied by the developer is also included under XIRML-Forever-rollback). Extract this ZIP into Ashita and overwrite the contract and settings files. Settings are already configured with replace = all and theme = ff7. Restart with Aether disabled. Test main menu, action menu, Magic, Gil and Status using a stock XIRML theme.

This is an experimental compatibility check, not a complete contract regeneration. Seven targeted static controls were compared; the Status control 13 uses artwork indices 845 and 846 rather than 843 and 844. The source DAT fingerprint (SHA256, FNV1a64, byte size) is updated to the locally supplied file. Other contracts, field definitions and generator provenance remain as supplied. The XIRML core's use of the fingerprint could not be verified; runtime validation and the other menus remain untested. No DLL, theme assets, or game DAT is changed. The included settings.ini restores replace = all and uses ff7.

Rollback: close the game and restore your backup of en-US.json, or copy XIRML-Forever-rollback/en-US.json over config/xirml/data/contracts/en-US.json.

## XI_Aether_0.5.0_Restoration

XI: Aether 0.5.0 Restoration — development build

Requires the already working XIRML Forever Contract Test Ready installation.
Close the game, extract this ZIP directly into Ashita, overwrite, then launch. If Aether does not load automatically, use /addon load aether.
Settings are ready: replace = all, theme = xi-aether. Based on the exact tested settings.ini; only the theme value changes.
The working contracts are deliberately NOT included or overwritten. No DLL, DAT, other addon, minimap or template changes.
Restores the Elysium TV live party frame and native XIRML controls. No pixel capture, fake native menu, or command interception. Old menu_overlay.lua/menu_pixels.lua/menu_guard.lua may remain on disk but are not loaded by this version. The layout migrates once to auto-on, 70% party width, no command mask or dim wash, optional extra battle overlay off.
Known issue: nation/rank profile remains native; this package does not attempt to fix that contract. In-game test still required.
Rollback: /addon unload aether and /xirml theme ff7 (or set theme = ff7 with game closed). The working Forever contracts remain in place.

## XI_Aether_0.5.1_Confluence

XI: Aether 0.5.1 — Confluence (development build)

Close FFXI, extract to Ashita, overwrite, then launch.
Requires your working Forever contract fix. No contracts, game DATs or DLLs included.
Both menuwind and socialme keep the main Aether party presentation active.
Larger command type, wider rail, compact live party cards and stronger metallic gradients.
The separate XIRML party panel uses aether-party.rml, which hides the idle panel when cursor <= 0, but preserves native party selection when the cursor is active. Aether supplies its own wider compact combat HUD when no menu is open. This conditional relies on XIRML reporting an inactive cursor as zero; verify in-game. If another addon draws a separate party HUD, this cannot hide that one.
If the party selector does not behave, set template.partywin = party.rml in config/xirml/settings.ini and /xirml reload; /aether battle off disables the extra battle HUD.
If the live commands still need exact docking, /xirml edit permits moving/resizing them; /aether width 52-84 adjusts the left panel. No native input is intercepted.
Nation/rank profile is unchanged. No in-game verification available here.

## XI_Aether_0.5.2_Vanguard

XI: Aether 0.5.2 - Vanguard (development build)

Close FFXI, extract into Ashita, overwrite, launch. Settings included.
The combat-only HUD checks the local player and active party members, with a short disengagement grace period, and is suppressed by the full party menu. The separate XIRML party panel retains the previous idle-hide behavior.
Aether reads existing Forever assets/faces/<race><1-8><a|b>.jpg using the live entity race and face. No image files copied from the web; no online requests. Custom portraits/<character>.png still override. If unavailable the job portrait remains. /aether status shows race/face and combat state.
Main command rail text is slightly smaller; lower-left playermo has its own approximately half-size template. Equipment details and dedicated status, magic skill, combat skill and job-level sheets enlarged. HUD status sheets unchanged.
The exact working Forever contract data is retained; only the document references for menuwind, socialme and playermo are changed. Original file in AETHER-ROLLBACK/en-US.json.original; restore it as config/xirml/data/contracts/en-US.json if these menus fail. No DATs or DLLs modified.
Aether is a passive presentation; no input or game memory writes. Nation/rank profile remains unresolved. The rail perimeter is styled without opaque masking over real buttons; precise docking needs in-game verification.
Credit: XIRML by sruon (GPL-3.0): https://github.com/sruon/xirml. Portrait naming/lookup from Forever's launcher_charcards.py: https://github.com/Hurami89/xi-forever-offline/blob/main/launcher_charcards.py. Character artwork belongs to Square Enix.

## XI_Aether_0.5.3_Lumina_Echo_0.3.29

XI: Aether 0.5.3 Lumina + Echo 0.3.29 (development build)
Requires installed Aether 0.5.2 Vanguard. Close FFXI, extract into Ashita, overwrite. No settings.ini, XIRML template, contract, game DAT or DLL changes.
Battle HUD: 344 wide instead of 370, 52px rows instead of 24, names up to 23px, vital numbers 18px. Main menu party side reduced from 76% to 73% of screen width to clear live command letters; /aether width 72 etc can fine tune. Main menu commands and working submenus unchanged.
Portraits: use local Forever face artwork and Ashita's standard D3DX file loader and ImGui Image. Check /aether status after opening main menu. /aether portraits clears the texture cache for retry; no images bundled. Exact rendering and face availability need in-game test.
Echo: fixes unload saving enabled=false. Enables once on upgrade, retains intentional off afterward. /xecho on, /xecho hide on, /xecho test. Other Echo filters remain as before. Chronicle and other addons not changed.

## XI_Aether_0.5.4_Sentinel_Echo_0.3.30

XI: Aether 0.5.4 Sentinel + Echo 0.3.30 — development build
Close FFXI, extract into Ashita, overwrite. Existing 0.5.2/0.5.3 installation required.
Aether: 322-wide x 46-high battle party rows, same legible text, selected enemy HP bar at top centre, toggled by /aether target on/off. Live current target read; no fabricated HP. XIRML nameplate HP enabled. Tiny footer spacing adjustment; actual commands untouched. Portrait loader attempts standard path and in-memory file load, drawlist and widget; exact failure preserved in /aether status. No new portrait assets supplied.
Echo: XIRML chat windows excluded in settings.ini; in-game /xirml chat off explicitly turns the chat replacement off if needed. /xecho on, /xecho test, /xecho diagnose. Diagnose gives event count, blocked count, preblocked count, frame/draw count and last error. The real cause of Echo's failure is not confirmed. Classification and Chronicle unchanged. No working contracts, DATs, DLLs or other addons touched. Test in-game.
If Echo still fails, copy /xecho diagnose output as text; /aether status gives face diagnostics. No screenshot required.

## XI_Aether_0.5.5_Wayfarer

XI: Aether 0.5.5 Wayfarer — development build
Close FFXI, extract into Ashita, overwrite. Requires 0.5.4 Sentinel installed.
Echo: existing Echo 0.3.30 stays untouched; Aether sends /xirml chat off after login (once per load) and settings retain chat exclusions. /aether echo off disables the automatic command; /aether echo on requests it again.
Enemy: live enemy HP bar at upper left; lower-right party HUD leaves room for native target window when a target exists.
Field: party HUD appears on lower-left action menu, relevant action submenus and subtarget selection, with actual target highlight if available. Native controller targeting remains unchanged; this HUD is display-only.
Portraits: separated race/face reads, exact install-root path, alternate local PNG/JPG files, explicit image UV/tint, simple Image fallback, individual manual overrides, and text diagnostics. This remains unverified in the live game. If faces remain missing, open the main menu then run AETHER-PORTRAIT-CHECK.cmd in Ashita and copy its output. /aether status is also useful. No more guessed images.
Main: slightly larger footer and edge trim; menu labels and row sizes unchanged. XIRML /xirml edit can precisely adjust the command panel if a gap remains.
No contracts, DLLs, DATs, Echo files or other addons changed.

## XI_Aether_0.5.6_Horizonlight

XI: Aether 0.5.6 Horizonlight — incremental update over Wayfarer 0.5.5
Close FFXI. Extract into Ashita, overwrite, launch. No extra setup.
Portraits: all six paths were readable but D3DX returned 0x88760B59. GDI+ decodes the existing image, then Aether uploads the pixels directly to a managed D3D8 texture. Original face files untouched. If this fails, the portrait diagnostic reports the exact new stage. Open the menu then run AETHER-PORTRAIT-CHECK.cmd. /aether portraits clears cached failures.
Target: both main target and subtarget appear at top center. XIRML targetwi and gaugewin get visually hidden templates to prevent duplicate text/HP bars. Existing party selection, input and menu contracts stay untouched. If you need the old target and gauge back, restore template.targetwi = target.rml and remove template.gaugewin from config/xirml/settings.ini while the game is closed.
Party: bottom-right anchored with 8px scaled margin; same dimensions. Main menu: small width/footer adjustment only; command text unchanged. Echo chat compatibility remains active.
No DATs, DLLs, contracts, Echo, Chronicle, or other addons changed. Requires Windows GDI+ (built into Windows). Live game behavior remains to be tested.

## XI_Aether_0.5.7_Astral

XI: Aether 0.5.7 - Astral
Private update for the working 0.5.6 Horizonlight installation.

1. Close FFXI. Extract this ZIP into Ashita and overwrite.
2. Run AETHER-PREPARE-PORTRAITS.cmd once. It uses Forever's own bundled Python/Pillow (or an existing local Python) to convert the 128 local faces to 40x48 RGB. No internet, no changes to the game files, no extra libraries to install if Forever's bundled Pillow is available.
3. Launch the game and open the big menu.
   If already running, /aether portraits clears the cached results.

This release draws the actual image pixels through ImGui's existing rectangle renderer; it does not use D3DX textures or ImGui Image. The local face cache is optional: without it Aether attempts GDI+ decoding directly. The tradeoff is a deliberately low-resolution portrait; this avoids relying on the failed texture loader. If both methods fail, the original job illustration is used and the exact reason is logged. The converter's own log is AETHER-PORTRAIT-PREPARE.log; AETHER-PORTRAIT-CHECK.cmd prints the Lua diagnostics.

Main menu: solid adventure heading and live current-zone footer, average party level, mean party HP, decorative keylines. Command placement and native controller handling remain as before. Battle HUD, target HUD, XIRML templates/settings/contracts, Echo and Chronicle are untouched.

Source syntax checked, cache conversion and renderer mock tested with synthetic images. Real Windows/FFXI execution has not been tested here.

## XI_Aether_0.5.8_Regalia_Echo_0.3.31

XI: Aether 0.5.8 Regalia + Echo 0.3.31
Close FFXI, extract into Ashita, overwrite.
The existing portrait-cache folder is not included or replaced. If portraits work now, do NOT run the converter again. For a fresh install only, run AETHER-PREPARE-PORTRAITS.cmd once.
The command rail includes a party-count label in its blank upper-left box and a fitted zone footer. Network display, command rows, party and target HUDs, XIRML contracts/settings and Echo filters are unchanged. Echo receives only optional edge decoration. No startup changes or new processes.
Rollback: use your previous Astral and Sentinel Echo Lua files if needed; portrait cache stays intact.

## XI_Aether_0.5.9_Sovereign_Echo_0.3.32

XI: Aether 0.5.9 — Sovereign / Echo 0.3.32
Close FFXI, extract this ZIP into your Ashita folder, overwrite and start the game.
No portrait preparation required if your existing 128-face cache is present.
This is a cosmetic update on Regalia; existing Forever XIRML contracts, settings, chat compatibility, and HUD behavior are unchanged.
The native main-menu template has cosmetic border changes only, preserving its controller bindings and geometry.
Aether's new opaque gutter strips are calibrated for the existing 720p / 16:9 layout at the default width.
Party HP (AVG) is the mean of reported member HP percentages, not a weighted HP pool. Total HP is current HP.
Lua syntax and mock drawing passed. Native RML markup is byte-identical to the prior template; its custom fit-content attribute is not standard XML. Actual in-game layout and RCSS rendering are not tested.
Rollback: re-extract Regalia and restore the Horizonlight aether-main.rml template (copy provided in rollback folder; do not extract it over config unless rolling back).

## XI_Aether_0.6.0_Concord

XI: Aether 0.6.0 - Concord

Close FFXI, extract into Ashita, overwrite and start the game.
Only addons/aether/aether.lua is replaced. No portrait cache regeneration. Echo, XIRML contracts/templates/settings, Gambits, Squad and combat HUD styling remain unchanged.

EXP: local player uses Ashita's exact EXP fields. Squad members use Forever's public squadpanel/squadexp/squadsheet responses, matched by name and job. Aether listens to existing responses and requests a full squad panel and compact EXP lines at least six seconds apart while the full menu is open. It does not modify any squad or gambit rules. Give the feed time to populate; /aether exp clears and refreshes it on opening the menu. If data is unavailable, no EXP number is guessed. Synced characters can have a different stored job level, shown alongside EXP when different.
Effects: compact original glyphs and abbreviated names from client status data; no native status icon textures required. If the client does not provide a member's effects, the menu marks them unavailable.

Reference: Forever's squadexp (UnNamedKiller), addons-src/squadexp/squadexp.lua and handoff.txt, https://github.com/Hurami89/xi-forever-offline. Aether uses the documented protocol independently; no original addon files modified or bundled.

Validation: Lua syntax and mock-render tests (720p/1080p/4:3, full menu, field, combat and preview) passed. Compact and legacy EXP responses, mismatched jobs and character-change reset were tested. Live Ashita/server response availability and exact gutter alignment remain unverified.
Rollback: restore rollback/aether.lua to addons/aether/aether.lua.

## XI_Aether_0.6.1_Clarion

XI: Aether 0.6.1 - Clarion

Close FFXI, extract into Ashita, overwrite and launch. No portrait conversion required.
Only addons/aether/aether.lua and config/xirml/ui/templates/aether-main.rml are replaced. The latter changes only its footer wording; no controls or sizing changes.

Home Nation now displays the full nation and Rank on separate lines. Menu Page labels the page indicator. The native command footer is a navigation hint. HP, MP, TP and EXP bars share the same horizontal alignment. Effects use longer readable names where room permits, with overflow counts. Rank points and the Gambits shortcut replace internal feed labels; next-level remaining EXP uses the existing player data. Location text is slightly larger.

Portrait cache, combat HUD, status data, squad EXP protocol, Echo, Gambits, Squad, XIRML settings and Forever contracts remain unchanged. No live game test performed.
Rollback: restore rollback/aether.lua to addons/aether/aether.lua and rollback/aether-main.rml.original to config/xirml/ui/templates/aether-main.rml.

## XI_Aether_0.6.2_Harmony_Echo_0.3.33

XI: Aether 0.6.2 - Harmony / XI: Echo 0.3.33

Close FFXI, extract into Ashita, overwrite, launch. No portrait preparation required. Working 40x48 portrait cache is retained. Optional: run AETHER-PORTRAIT-HD.cmd once with game closed to create separate 44x52 portrait caches; original .rgb files remain available as fallback. Remove .rgb44 files if the sharper cache causes rendering issues.

Aether: compact party status-effect markers (red debuffs, teal other effects), metallic corner details, target distance when exposed by the entity manager, friendly party target job/level and effect summary, and target bar suppression over known inventory/status/trade menus. Main footer readability increased. Enemy level and effects not guessed.
Echo: known main and full-size menu windows defer notices; pending notifications replay one per free lane after closing menus. Queue is capped at 48; original lines stay in the session history subject to its existing 600-line limit. Consecutive loot messages may combine in a single reward popup. Victory/reward/error headings; default battle notice position moved left only if old default was in use. Custom positions retained. Existing message filters, chat compatibility command, and XIRML contracts are unchanged.

Only addon Lua files are replaced. Gambits, Squad, Chronicle, game files, XIRML settings and templates are untouched. Debug/coordinate panel and blank native command-help strip intentionally untouched pending identification. No live FFXI test: local Lua 5.4 syntax and simulated rendering, XP parser, target suppression, Echo queue and loot grouping, 128 sample image conversions verified. Actual Ashita LuaJIT rendering and layout require in-game test.
Rollback: copy rollback/addons/aether/aether.lua and rollback/addons/echo/echo.lua back to their respective addon paths. The optional HD cache is separate and will simply be ignored by old Aether.

## XI_Aether_0.6.3_Serenity_Echo_0.3.34

XI: Aether 0.6.3 Serenity + Echo 0.3.34

Close FFXI. Extract into Ashita, overwrite, launch.
No portrait rebuild required.

- Echo victory/level/shout banners are narrowed and shifted into a separate corridor from party messages and minimap.
- Echo combat notices stay left of the minimap/right HUD, including older saved placement values. When a victory/banner is present they use a lower lane.
- Old deferred combat action notices expire after 8 seconds instead of replaying as new actions after a long menu session. Original session history remains.
- Target bar labels the local player SELF rather than 0.0 y.
- The XIRML strip template hides its glass panel when its text is empty. Nonempty command help still renders.
- Forever contracts, settings, portrait cache, Gambits, Squad and Chronicle not modified.

The tiny coordinate readout is not changed: its owner was not identified. Native fallback chat and real game notices remain visible. The existing squad weapon skill warnings are real configuration warnings, not interface errors.

Rollback: copy the matching files from rollback/ to the Ashita root, overwriting.
Actual game rendering must still be tested.
