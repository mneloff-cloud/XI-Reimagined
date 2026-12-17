from pathlib import Path
import sys, re, shutil, datetime
ROOT=Path(sys.argv[1]) if len(sys.argv)>1 else Path(input('Ashita folder: ').strip().strip(chr(34)))
HERE=Path(__file__).resolve().parent
MARK='XI ATLAS BRIDGE 0.4'
def once(s,old,new,label):
    if s.count(old)!=1: raise ValueError('Unrecognized '+label+'; no files changed')
    return s.replace(old,new,1)
def get(p): return p.read_text(encoding='utf-8-sig')
def build(root):
    a=root/'addons'; b=a/'boussole'/'boussole.lua'; j=a/'journal'/'journal.lua'; ae=a/'aether'/'aether.lua'; br=a/'aether'/'controller_bridge.lua'
    for p in (a/'aether'/'xi_focus.lua',b,j,a/'boussole'/'src'/'map.lua',a/'boussole'/'src'/'ui.lua',a/'journal'/'data'/'npc_positions.lua'):
        if not p.is_file(): raise ValueError('Missing '+str(p))
    bs,js=map(get,(b,j))
    if any('XI ATLAS BRIDGE' in s for s in (bs,js)): raise ValueError('Atlas already installed or partially installed; restore backup before retrying')
    if not re.search(r'addon.version\s*=\s*[\'\"]1\.19[\'\"]',bs): raise ValueError('This build requires Boussole 1.19 (Ashita 4.30)')
    if not all(s in get(a/'boussole'/'src'/'map.lua') for s in ('function map.world_to_map_coords','function map.get_floor_id','function map.get_player_zone')): raise ValueError('Map engine API not recognized')
    if not all(s in get(a/'journal'/'logic.lua') for s in ('function M.GetActiveNow','function M.GetQuestIconKind','function M.GetPins','function M.GetCompassZoneName')): raise ValueError('Journal data API not recognized')
    bs=once(bs,"local minimap = require('src.minimap')", "local minimap = require('src.minimap')\n-- "+MARK+"\nlocal atlas = require('xi_atlas')",'Boussole imports')
    bs=once(bs,'    ui.update()\n\n    if not boussole.zoning then\n        minimap.update()\n    end','    ui.update()\n    if not atlas.update() and not boussole.zoning then minimap.update() end','Boussole render hook')
    bs=once(bs,'    local args = cmd.command:args()','    if atlas.command(cmd) then return end\n    local args = cmd.command:args()','Boussole command hook')
    js=once(js,"local logic = require('logic')", "local logic = require('logic')\n-- "+MARK+"\nlocal atlas_export = require('xi_atlas_export')\nlocal atlas_last = 0\nlocal atlas_error = false\nlocal function atlas_refresh()\n    local ok,err=pcall(atlas_export.export,logic)\n    if not ok and not atlas_error then atlas_error=true; print('[Atlas] Journal export: '..tostring(err)) end\nend",'Journal imports')
    js=once(js,"ashita.events.register('command', 'journal_command', function(e)\n", "ashita.events.register('command', 'journal_command', function(e)\n    local args=e.command:args()\n    if (args[1] or ''):lower()=='/journal' and (args[2] or ''):lower()=='atlas-export' then e.blocked=true; atlas_last=os.time(); atlas_refresh(); return end\n    if (args[1] or ''):lower()=='/journal' and (args[2] or ''):lower()=='atlas-open' then e.blocked=true; local ok,opened=pcall(atlas_export.open,logic,args[3],args[4],args[5]); if not ok or not opened then logic.SetJournalMini(false); logic.SetJournalVisible(true) end; return end\n",'Journal command hook')
    js=once(js,'    ui.Draw()\n', '    ui.Draw()\n    if GetPlayerEntity() and os.time()-atlas_last>=15 then atlas_last=os.time(); atlas_refresh() end\n','Journal draw hook')
    return {b:bs,j:js,a/'boussole'/'xi_atlas.lua':get(HERE/'addons/boussole/xi_atlas.lua'),a/'journal'/'xi_atlas_export.lua':get(HERE/'addons/journal/xi_atlas_export.lua')}

def install(root):
    changes=build(root)
    backup=root/'xi-atlas-backups'/datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
    # Validate all transformations before writing; never overwrite an existing unrelated module.
    for p in changes:
        if p.name in ('xi_atlas.lua','xi_atlas_export.lua') and p.exists(): raise ValueError('Existing Atlas module: '+str(p))
    for p in changes:
        if p.exists():
            dest=backup/p.relative_to(root); dest.parent.mkdir(parents=True,exist_ok=True); shutil.copy2(p,dest)
    written=[]
    try:
        for p,s in changes.items():
            written.append(p); p.write_bytes(s.encode('utf-8'))
    except Exception:
        for p in written:
            src=backup/p.relative_to(root)
            if src.exists(): shutil.copy2(src,p)
            elif p.exists(): p.unlink()
        raise
    print('INSTALLED: XI Atlas 0.12 public preview. Backup:',backup)
    print('Load Journal and Boussole. Test /atlas show and /map. Aether is unchanged. Disable the old Minimap plugin separately.')
if __name__=='__main__':
    try: install(ROOT)
    except Exception as ex: print('NOT INSTALLED:',ex); sys.exit(1)
