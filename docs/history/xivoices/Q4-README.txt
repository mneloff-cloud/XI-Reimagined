ARCHIVED DEVELOPMENT NOTES — for reference only.
Current instructions: https://github.com/mneloff-cloud/XI-Reimagined/tree/main/addons/xivoices

XI: Voices 0.6.0 - experimental Chatterbox Nano Q4 CPU companion
Minzara and Asher

Close the old voice window. Extract xivoices over the existing addon folder.
Start START-VOICES-Q4.cmd. It asks before downloading about 496 MB of model
files plus ONNX Runtime and small dependencies. All new files are stored under
xivoices/q4-runtime on your addon drive; allow at least 2 GB free. It reuses
original Python, voice references, casting data and old audio cache, without
installing packages into the original virtual environment or patching Lua.
The original START-VOICES-FAST.cmd remains available.

On first start it plays two freshly generated sample lines and prints timings.
Approve only if both sentences are complete, natural and sufficiently fast.
Once READY, in FFXI use /xiv backend nano if you installed the 0.5 Pocket
update; earlier versions already use Nano. Then /xiv test. Leave XISpeaks off.
Test NEW NPC dialogue: repeated lines may use old cached audio.
Subsequent launches do not repeat the preview or download complete files.
To repeat the preview, run START-VOICES-Q4.cmd --preview from a command prompt.
If a download fails, rerunning retains completed files. No GPU needed.

This is a new inference implementation, not a verified speed improvement.
The Q4 conversion is community-maintained; naturalness, completeness and
latency on your Windows computer have not been established. No real model
execution has been performed in the development container. Q4 does not
promise streaming; existing segment playback is reused for long lines.
Q4 audio is cached separately; original cache remains untouched except for
normal access timestamps. The existing companion prunes the Q4 cache to
512 MB. All character assignments are read from the existing casting data.

Model: https://huggingface.co/Masterx/chatterbox-nano-ONNX (MIT)
Pinned revision: dd54e272a5706eebebcd781d69cfb47463441218
Original: https://huggingface.co/ResembleAI/chatterbox-nano (MIT)
Graph contract reference: https://huggingface.co/ResembleAI/chatterbox-turbo-ONNX
Model license and notice are downloaded alongside graph files. The Q4 adapter
uses the existing Perth watermark implementation. Use authorized reference voices.
