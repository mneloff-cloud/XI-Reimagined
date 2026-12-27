# Guild & Journal · R2

[Current 0.5.7 progression](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Reimagined-Progression-0.5.7.zip) · [Setup and upgrade](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/PROGRESSION.md) · [Reward catalog](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/REWARDS.md)

Expanded Vana’diel 0.2.8 · Coliseum 0.3.2 · Hunts, Camps and Legends 0.5.7.5. For this release, install the progression client after the base integrations. Do not apply earlier R2 files afterward. The original download instructions below apply to earlier builds.

[Download the combined add-on update](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Guild-Journal-R2.zip) · [Checksums](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/SHA256SUMS.txt)

This drop-in update includes R1 and the R2 hotfix for both Forever editions. Start with a working [Dual 1 installation](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/FOREVER.md), including Aether, XIRML, [Atlas, Boussole and Journal](https://github.com/mneloff-cloud/XI-Reimagined/tree/main/optional/Atlas). You don’t need to run an add-on installer or apply R1 first.

| Forever version | Hunts for the R2 client |
|---|---|
| 0.5.0 Legacy | [Hunts 0.5.6.1](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Hunts-0.5.6.1-Forever-0.5.0-Guild-R2.zip) |
| 0.5.7 Current | [Hunts 0.5.7.1](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Hunts-0.5.7.1-Forever-0.5.7-Guild-R2.zip) |

## Update in this order

1. Exit the game and stop the server. Back up the world and Ashita. In Forever Mods, disable and restore Anatomy if enabled, then restore old Hunts **before copying files**. Both can own client changes.
2. Extract the combined ZIP to a temporary folder. Copy its **addons** folder into the Ashita folder used by Forever. Merge matching folders and replace the supplied files. Check for `Ashita/addons/aether/controller_bridge.lua`. Avoid a second nested addons folder. Keep your settings, portraits and original Journal files.
3. For Guild access, import the matching **Hunts ZIP intact** through Forever Mods. The server mod checks for the new client hooks. Leave it off if you only want Journal. Re-enable Anatomy last and restart the server and game.
4. Load Aether, Journal and Boussole as usual. If Guild is unavailable, check the server mod version, restart Ashita and try `/aether guild` with menus closed. If a file conflict appears, restore the prior mod through the launcher before retrying. Never force an overwrite.

To roll back, stop both, restore Anatomy and Hunts in reverse order, then restore your pre-update client and matching earlier mods. Restore the world backup separately if needed.

## What changed

- In the field, tap **RT/R2** on an XInput controller with the other trigger released to open the Adventurers Guild. The command fallback is `/aether guild`. Hunts now has its own entry point. R2 loads the ledger when needed and uses the installed hunt map pins.
- From a hunt or Journal objective, open Atlas and press Back to return to the originating page. Journal keeps the previous selection and scroll position. Close other menus if the return is delayed.
- In an active quest or mission, open a step and choose **Mark objective complete** or **Mark incomplete**. The next unchecked item is your own checklist. Pinning changes navigation only. Game acceptance and completion remain authoritative. There is no universal automatic detection of intermediate quest stages.
- Hunts rewards, balance and spawn rules are unchanged. Field retirement still affects the world. Journal was confirmed working by the owner. The R2 client and combined integration await live testing.

## Individual drop-ins

[Aether](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Aether-0.7.46-Guild-R2.zip) · [Atlas including Journal bridge](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Atlas-0.15-Guild-R2.zip) · [Journal bridge only](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/guild-r2/XI-Journal-0.4.5-Bridge-R2.zip)

Use these for replacing individual components of an existing R2 setup. For the first update use the combined ZIP. Keep Kxteel’s Journal 0.4.5 and looney’s Boussole 1.19 installed with their original credits. The checklist handler lives in the XI bridge so the original Journal entry point stays in place. The update leaves XIRML contracts and controller settings alone.
