ARCHIVED DEVELOPMENT NOTES — for reference only.
Current instructions: https://github.com/mneloff-cloud/XI-Reimagined/tree/main/addons/xivoices

XI Voices Q4 0.6.2 experimental latency launcher
Minzara & Asher
Requires the already approved Q4 0.6.1 setup. Extract into Ashita/addons.
Close every existing voice companion before starting START-VOICES-Q4-LATENCY.cmd.
Leave the in-game backend set to nano. No new downloads are expected when the
existing Q4 files are complete. Original launchers and scripts are untouched.

This uses the same Q4 model, sampling settings, speaker catalog, prepared-voice
cache, audio cache, 4x playback gain and peak limiter. It uses validated speech
token embedding lookups, partial top-k sorting, bounded ONNX thread spinning,
and earlier first-clause playback where a natural pause exists. It is not true
streaming: each segment still needs to be decoded in full. More segmentation
can change prosody or add gaps; short lines without a natural pause will not
benefit from segmentation. Exact ties in sampling can be ordered differently.

If the new launcher causes lag, audio gaps or poorer delivery, close it and
run START-VOICES-Q4-FAST.cmd again. No driver or game changes. Real-world speed
has not been measured on your Windows PC.
