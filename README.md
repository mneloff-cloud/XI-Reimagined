# XI: Reimagined — Start here

Guided Windows installer (Beta) for Forever Offline 0.5.0 and 0.5.7.

## Before you start

- Fresh installation only. Already using XI: Reimagined? Follow the [update guide](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/FOREVER.md) instead.
- Start stock Forever once, then close the game and stop the server. Back up your world.
- Install Python 3.9 or newer with the Windows py launcher, and compatible XIRML. [Dependency instructions](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/AETHER-FOREVER-INSTALL.md).
- Extract the entire ZIP before running anything.

## Install

1. Review Install-XI-Reimagined.ps1, then double-click **Install XI Reimagined.cmd**.
2. Confirm the fresh-install and backup prompt, enter your Forever version, and select the Ashita folder containing addons, config and plugins.
3. Wait for downloads and compatibility checks. Confirm installation only if the checks pass.
4. Keep the desktop setup folder: it contains your Ashita backup and prepared mod ZIPs.

If Windows blocks PowerShell or a check fails, stop and use the manual guide. Do not bypass security policy or force compatibility checks.

## Finish in Forever

Open Forever's Mods manager and import the individual ZIPs from the installer-created Import-in-Forever folder. Do not import the installer ZIP itself. Enable only the mods you want. Evolution goes before Gambit Sync, Reforged before optional Native Display (start PLAY once with Display off, then exit), and Hunts before Anatomy. See the [full mod order](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/FOREVER.md).

Start the server and game. Follow the [add-on loading instructions](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/README.md#installation) and [Aether first checks](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/AETHER-FOREVER-INSTALL.md). Optional Voices companion, portraits and other tools have separate setup steps.

## Need help?

[Main project](https://github.com/mneloff-cloud/XI-Reimagined) · [Manual installation](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/FOREVER.md)

The installer is in beta: download packaging confirmed, full Windows installation not yet verified. It does not automatically activate server mods or install upstream dependencies.
