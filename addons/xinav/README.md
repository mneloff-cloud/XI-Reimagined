# Native Navigation Probe 0.1.0 • diagnostic only

[Download XI-Native-Navigation-Probe-0.1.0-20261218.zip](https://github.com/mneloff-cloud/XI-Reimagined/raw/downloads/XI-Native-Navigation-Probe-0.1.0-20261218.zip) · Development preview for Windows and Forever Offline

This records native menu navigation for troubleshooting. It does not fix navigation or take over input.

## Install or update

Exit FFXI. Extract the ZIP. Copy the xinav folder from the addons folder in either ZIP into Ashita/addons. For an update back up and replace only xinav.lua. Check that Ashita/logs exists.

## Record one problem

Type `/addon load xinav`, then `/xinav on`. Reproduce a D-pad problem once. Type `/xinav status` to check samples, then `/xinav off` and `/addon unload xinav`. If the file is empty check folder permissions and repeat with a native menu open. Review `logs/xinav-native-menu.log` privately before sharing any excerpt.

## Rollback

Leave the probe unloaded. Close the game and remove the new folder or restore the backup.
