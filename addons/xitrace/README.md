# XI: Trace 0.1.2

An optional passive developer diagnostic logger. It helps identify text that should be displayed, suppressed or categorized by Echo and related add-ons. Not required for playing.

```text
/addon load xitrace
/addon unload xitrace
```
Load after Echo. Logs are in `Ashita/addons/xitrace/XI-Trace.log`; rotation creates `XI-Trace.log.previous` at 8 MiB. Review logs before sharing. Ordinary chat is skipped, but captured names and system/NPC text may still be private. No events are modified. See [full capture notes](README.txt).
