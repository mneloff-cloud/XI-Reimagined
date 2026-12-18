# Ashita v4 shared Lua libraries

Atlas 0.13 uses the included Ashita Development Team module `addons/libs/ffxi/time.lua` for the Vana’diel clock. Preserve the ffxi subfolder.

**Skip this if your Ashita libraries work.** I included the common, sugar, chat, switch, settings, ImGui, fonts, Win32 and Direct3D 8 Lua modules used by this build. These are Ashita Development Team sources under the included GPL terms. They require the matching Ashita runtime and LuaJIT. They have no separate load command.

For a missing module on the matching Forever installation, first check that you launched the correct copy of Ashita. Close the game and back up `Ashita/addons/libs`. Extract outside the game. Copy only missing files from `addons/libs` to the same path under Ashita, keeping subfolders intact. For example, fonts.lua belongs at `Ashita/addons/libs/fonts.lua`. Keep your current versions when updating. Never replace a newer set with this snapshot. If errors persist, restore the full matching libraries from your Ashita distribution. Remove files you added and restore your backup to undo.
