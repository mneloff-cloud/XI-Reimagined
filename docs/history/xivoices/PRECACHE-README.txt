ARCHIVED DEVELOPMENT NOTES — for reference only.
Current instructions: https://github.com/mneloff-cloud/XI-Reimagined/tree/main/addons/xivoices

XI: Voices - Precache 0.1.0 (experimental)
Minzara & Asher

INSTALL / START
1. Extract this ZIP into your Ashita/addons directory.
   It adds files to the existing xivoices folder. Do not replace the folder.
2. When ready, close the current START-VOICES-Q4-LATENCY companion window.
3. Double-click xivoices\START-VOICES-PRECACHE.cmd.
4. In game, retain the nano backend (/xiv backend nano if needed).
   /xiv test verifies the connection. No new Ashita addon is needed.
   After a game restart the existing Lua addon may default to Pocket again.

The new launcher is the live voice companion AND the precache worker.
Do NOT run it alongside the old companion. Same port, same existing Q4
model, same voice reference files, casting.json, casting-overrides.json,
4x playback gain and limiter. No new model downloads or drivers.
Original scripts and audio are not overwritten or deleted. The program
can assign voices to previously uncast NPCs using the current casting
algorithm; existing valid assignments and manual overrides are respected.

STORAGE
the configured voice library\audio  - Ogg Vorbis, 24 kHz mono, hash-sharded folders
the configured voice library\queue.sqlite3 - resumable, deduplicated queue
the configured voice library\scan-report.json - discovered/mapped/skipped counts
the configured voice library\precache.log - rotating logs (about 12 MB maximum)
the configured voice library\temp - temporary playback WAVs
the configured voice library\imports - optional local speaker,text CSV imports

Default compressed audio limit: 100 decimal GB; reserve 30 GB free.
At the limit, batch generation stops and live speech uses temporary WAV
files if needed. Cached legacy WAV files in the original cache are copied to compressed
storage opportunistically; no existing originals are deleted. The new
library is not subject to the old 512 MiB WAV eviction rule. Disk usage
includes audio clips and segments; other small files are outside the cap.
The new companion can read original cache keys and compressed equivalents.
The original launcher does NOT read the compressed library. Switching
back is safe, but its usual WAV caching behavior resumes.

BACKGROUND BEHAVIOR
One inference worker, no duplicate model in RAM. It checks for live
requests first, interrupts idle synthesis cooperatively at existing model
cancellation checks, waits until live audio has stopped plus a quiet gap,
and then resumes queued dialogue. An in-flight decoder call may finish
before the cancellation is observed. Background coordinator thread uses
below-normal priority on Windows, but ONNX worker threads can still use
CPU; no hard CPU cap or guarantee of zero lag. Default quiet gap 3 sec and
0.75 sec between batch jobs. Existing Q4 thread settings retained.

CONTROLS
START-VOICES-PRECACHE.cmd       live voices + batch generation
START-VOICES-COMPRESSED-ONLY.cmd live voices, no background scan/generation
SCAN-VOICES-ONLY.cmd            count candidates without loading model
PAUSE-PRECACHE.cmd              pause background, live remains enabled
RESUME-PRECACHE.cmd             clear persistent pause flag
RETRY-FAILED-PRECACHE.cmd       retry failed jobs; close other companion first
Ctrl+C in companion window       stop; completed jobs remain on disk

DISCOVERY / LIMITATIONS
Reads installed English dialogue DATs using the game file tables, with
read-only discovery in the original zone range (0-255) and supported
instance candidates. Resolves explicit NPC names and simple event
message instructions with constant operands. Unknown opcodes stop static
analysis of that event; dynamic text, menu choices, unresolved speakers
and unsupported controls are skipped. This is NOT a complete extraction
of every FFXI cutscene or expansion. Later-zone file IDs not mapped by
this version need extra mappings or local speaker/text exports. A named
speaker in game may differ from a static entity name; the live system
will generate the exact missing line if necessary. No internet scraping
or downloaded dialogue included. A voice override change may require
regeneration; live speech uses the current voice and key regardless.

For extra dialogue, put UTF-8 CSV files with columns speaker,text in
the configured voice library\imports. Only import text you have permission to use. Rerun
the scanner or restart Precache. Optional dat-ranges.txt in that folder
accepts one line of dialogueFileId,entityFileId,eventFileId (third optional)
for confirmed English DAT IDs. No guesses about arbitrary DATs are made.

If game root detection fails, the log says so; normal live compressed
speech and CSV import still work. You can set XI_GAME_ROOT in VOICE-PATHS.local.cmd to
the directory containing FTABLE.DAT, VTABLE.DAT and ROM, then relaunch.

TESTING
Validated Python syntax, real Ogg Vorbis write/read and frame counts,
legacy key migration with originals retained, synthetic DAT/FTABLE/VTABLE
and event fixtures, duplicate queue imports, capacity fallback, simulated
live-request cancellation and batch resumption. No real Windows Q4 model
or your installed game DATs were available for end-to-end testing.

Format references (independent parser implementation):
https://github.com/atom0s/XiEvents
https://github.com/InoUno/xi-tinkerer
https://github.com/AshitaXI/Ashita-v4beta/blob/main/addons/libs/ffxi/dats.lua
https://github.com/tagban/XI-Test-Client/wiki/Dialogue
https://github.com/tagban/XI-Test-Client/wiki/File-Ids
