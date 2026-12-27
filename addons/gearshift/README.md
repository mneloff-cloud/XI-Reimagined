# XI: Gear Shift 0.2.3 · Forever 0.5.7

[Download Gear Shift](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Gear-Shift-0.2.3.zip) · [Current 0.5.7 progression](https://github.com/mneloff-cloud/XI-Reimagined/raw/main/releases/progression-057/XI-Reimagined-Progression-0.5.7.zip) · [Setup and upgrade](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/PROGRESSION.md) · [Reward catalog](https://github.com/mneloff-cloud/XI-Reimagined/blob/main/REWARDS.md)

Gear Shift is an experimental equipment editor. Use a saved action profile for a particular spell, ability or weapon skill, or save up to three complete 16-slot loadouts. No personal profiles are included.

1. Exit Ashita. Back up your add-ons and settings. Extract the ZIP outside the game and merge **addons** into Ashita. Check for `addons/gearshift/gearshift.lua` and `engine.lua`. Keep the supplied Aether focus and Engage precision helpers.
2. Load with `/addon load gearshift`. Open **Gearshift / Action equipment** in Aether’s command hub or type `/gearshift`. Use the D-pad, Confirm and Back. Automatic changes start off.
3. Choose Weapon skills, Spells or Job abilities, select an action and assign equipment by slot. Leave other slots on **Keep current equipment**. Review **Saved assignments**. To capture a whole outfit use **Equipment loadouts**.
4. Use `/gearshift on` only when ready. Try one known item first. Matching commands such as `/ma "Cure" <me>` can trigger a swap. Subtarget selectors such as `<stpc>` are skipped. The engine checks equipment before forwarding the action and attempts to restore previous gear after a result or timeout.

Check `/gearshift status`, use `/gearshift cancel` to stop a pending swap, `/gearshift off` to disable automatic swaps and `/gearshift close` to dismiss the editor. Check equipment manually after cancellation, zoning or a target change. Missing items, duplicates and items occupying another slot can block a swap. Avoid competing equipment managers. To roll back, disable swaps, unload the add-on and restore the backed-up folder and settings. Controller and actual gear changes still need gameplay testing.
