from pathlib import Path
import sys, re, shutil, datetime
import argparse, hashlib, json
def digest(data): return hashlib.sha256(data).hexdigest()
def fingerprint(s): return digest(s.encode())
HERE=Path(__file__).resolve().parent
MARK='XI ATLAS BRIDGE 0.4'
def once(s,old,new,label):
    if s.count(old)!=1: raise ValueError('Unrecognized '+label+'; no files changed')
    return s.replace(old,new,1)
def get(p): return p.read_text(encoding='utf-8-sig')

OLD={'boussole/xi_atlas.lua': 'a9e79a11a3ec7c2a39891803f50e8fcce06691ea7faf8a94099f1fdf1dfc4a46', 'journal/xi_atlas_export.lua': '968df8a701c8733065147f3ce7396ad168315adab5c8ee4a0550611ead70686f'}
PREVIOUS={'boussole/xi_atlas.lua': 'e07f6a1f472fb7cb4789824639c4f3e1f8a0335dc81d674bf95e5c497366d042', 'journal/xi_atlas_export.lua': 'dd3110cd1557b7a9513c0bd9c6d5b5d371dad99c0139a713f70119497d2a83a3'}
STOCK='0c8fa922ddafafdfa03bf9cd8f1546f353ff89b7b5de80fd58e737ea88401010'
HOOKED='9ccfe703dd36a9d10823b2935e171f30249fd7a9054f8ed9ea4115967c17d240'

def hook(bs):
    bs=once(bs,"local minimap = require('src.minimap')", "local minimap = require('src.minimap')\n-- "+MARK+"\nlocal atlas = require('xi_atlas')",'Boussole imports')
    bs=once(bs,'    ui.update()\n\n    if not boussole.zoning then\n        minimap.update()\n    end','    ui.update()\n    if not atlas.update() and not boussole.zoning then minimap.update() end','Boussole render hook')
    bs=once(bs,'    local args = cmd.command:args()','    if atlas.command(cmd) then return end\n    local args = cmd.command:args()','Boussole command hook')
    if fingerprint(bs)!=HOOKED: raise ValueError("Unexpected Boussole output")
    return bs

def build(root, journal):
    a=root/'addons'
    changes={}
    if not re.search(r"(?m)^addon\.name='aether';[^\n]*addon\.version='0\.7\.4[1234]';",get(a/'aether/aether.lua')):
        raise ValueError('Expected public Aether 0.7.41, 0.7.42, 0.7.43 or 0.7.44. Install Aether 0.7.44 first.')
    for n in ('aether/xi_focus.lua','aether/controller_bridge.lua','journal/data/npc_positions.lua','journal/data/zone_links.lua'):
        if not (a/n).is_file(): raise ValueError('Missing '+n)
    edits=json.loads(get(HERE/'journal-edits.json'))
    for n in ('journal.lua','ui.lua','logic.lua'):
        before,after,ops=edits[n]
        p=a/'journal'/n
        s=get(p)
        if n=='ui.lua' and fingerprint(s)==edits['upgrade'][0]:
            before,after,ops=edits['upgrade']
        if fingerprint(s)==after: continue
        if fingerprint(s)!=before: raise ValueError('Expected original Journal 0.4.5 file: '+str(p))
        lines=s.splitlines(True)
        for i,j,added in reversed(ops): lines[i:j]=[added]
        result=''.join(lines)
        if fingerprint(result)!=after: raise ValueError('Journal patch failed verification')
        changes[p]=result.encode()
    if not journal:
        p=a/'boussole/boussole.lua'
        bs=get(p)
        if fingerprint(bs)==STOCK: changes[p]=hook(bs).encode()
        elif fingerprint(bs)!=HOOKED: raise ValueError('Expected stock Boussole 1.19 or the matching Atlas hook')
        src=get(a/'boussole/src/map.lua')
        if not all('function map.'+f in src for f in ('world_to_map_coords','get_floor_id','get_player_zone','get_floors_for_zone','get_map_for_floor','get_custom_floor_id')):
            raise ValueError('Incompatible map API')
        get(a/'boussole/src/ui.lua')
        if 'function texture.load_map_texture' not in get(a/'boussole/src/texture.lua'): raise ValueError('Incompatible texture API')
        before,after,ops=json.loads(get(HERE/'minimap-edits.json'))
        p=a/'boussole/src/minimap.lua'
        s=get(p)
        if fingerprint(s)==before:
            lines=s.splitlines(True)
            for i,j,added in reversed(ops): lines[i:j]=[added]
            result=''.join(lines)
            if fingerprint(result)!=after: raise ValueError('Minimap patch failed verification')
            changes[p]=result.encode()
        elif fingerprint(s)!=after: raise ValueError('Expected matching Boussole 1.19 minimap.lua')
    for n,old in OLD.items():
        if journal and n.startswith('boussole/'): continue
        p=a/n
        new=get(HERE/'addons'/n)
        if p.exists():
            if get(p)==new: continue
            if fingerprint(get(p)) not in (old,PREVIOUS[n],'5ae75466f57c7fabe11f0e84a5d380d9889977f3aecc9959572692c5e0aca2f9' if n=='boussole/xi_atlas.lua' else None,'2f79869d7d469e68fb933eaa421e82c1bd818a74d173122863374b5857c5e63c' if n=='boussole/xi_atlas.lua' else None,'1676aa680a152d6610043307acc0320f5a5a88ad32a26d7a2259906c645a90ea' if n=='boussole/xi_atlas.lua' else None): raise ValueError('Unknown local edits in '+str(p))
        changes[p]=new.encode()
    return changes

def apply(root, changes, check):
    if not changes: print('Already current. No changes.'); return
    for p in changes:
        if p.resolve()!=p: raise ValueError('Linked path: '+str(p))
        print(p)
    if check: print('Checks passed. No changes.'); return
    backup=root/'xi-atlas-backups'/datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
    backup.mkdir(parents=True)
    manifest={}
    originals={}
    for p,data in changes.items():
        rel=p.relative_to(root)
        originals[p]=original=p.read_bytes() if p.exists() else None
        if original is not None:
            dest=backup/rel
            dest.parent.mkdir(parents=True,exist_ok=True)
            dest.write_bytes(original)
        manifest[rel.as_posix()]=[digest(b) if b is not None else None for b in (original,data)]
    (backup/'manifest.json').write_text(json.dumps(manifest,indent=2))
    written=[]
    def write(p,b):
        if b is None: p.unlink(missing_ok=True)
        else: p.write_bytes(b)
    print('Backup:',backup)
    try:
        for p,data in changes.items():
            written.append(p)
            write(p,data)
            if (p.read_bytes() if p.exists() else None)!=data: raise IOError(str(p))
    except Exception:
        for p in reversed(written): write(p,originals[p])
        raise
    print('Completed. Load Journal and keep it loaded. For Atlas also load Boussole.')

def restore(root,backup):
    if backup.parent!=root/'xi-atlas-backups': raise ValueError('Choose a timestamp folder in xi-atlas-backups')
    changes={}
    for n,(before,after) in json.loads(get(backup/'manifest.json')).items():
        if n not in ('addons/boussole/src/minimap.lua','addons/journal/journal.lua','addons/journal/ui.lua','addons/boussole/boussole.lua','addons/boussole/xi_atlas.lua','addons/journal/xi_atlas_export.lua'):
            raise ValueError('Unexpected backup path')
        p=root/n
        if (digest(p.read_bytes()) if p.exists() else None)!=after: raise ValueError('Changed since installation: '+n)
        if before is None and not n.split('/')[-1].startswith('xi_atlas'): raise ValueError('Missing original')
        data=(backup/n).read_bytes() if before is not None else None
        if data is not None and digest(data)!=before: raise ValueError('Damaged backup: '+n)
        changes[p]=data
    return changes

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('ashita',nargs='?')
    parser.add_argument('--journal-only',action='store_true')
    parser.add_argument('--check',action='store_true')
    parser.add_argument('--restore',nargs='?',const='')
    args=parser.parse_args()
    try:
        root=Path(args.ashita or input('Ashita folder containing addons: ').strip().strip('"')).resolve()
        if args.restore is not None:
            changes=restore(root,Path(args.restore or input('Backup timestamp folder: ').strip().strip('"')).resolve())
        else: changes=build(root,args.journal_only)
        apply(root,changes,args.check)
    except Exception as ex:
        print('STOPPED:',ex)
        sys.exit(1)
