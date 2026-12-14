# XI: Trace 0.1.2

When a reward doesn't show up in Echo, my first question is what the client actually received. I made Trace so I could look at the message around the time it happened. I use the same approach when Impact misses a combat event or Chronicle skips a line.

For a bug report, load Trace last, reproduce the problem, then unload it. Note what you expected to see and when it happened. Look through the log and share only the relevant lines after removing names and private text. You can leave Trace off the rest of the time.

```text
/addon load xitrace
/addon unload xitrace
```
Load after Echo. Logs are in `Ashita/addons/xitrace/XI-Trace.log`; rotation creates `XI-Trace.log.previous` at 8 MiB. Review logs before sharing. Ordinary chat is skipped, but captured names and system/NPC text may still be private. No events are modified. See [full capture notes](README.txt).
