"""Install the known Forever XIRML fix and Aether overlay into an existing Ashita root."""
import argparse, hashlib, json, pathlib, re, shutil, datetime, sys
ROOT=pathlib.Path(__file__).resolve().parent
PATCH=json.loads((ROOT/'compatibility/xirml/contract-patch.json').read_text(encoding='utf-8'))
DEC18=dict(PATCH['dat'],sha256='3c3f0503e5e5b3b43c111514052b8975822c292108f5e928afc3db6c68d2bcae',fnv1a64='b14a48303b1de895')
CURRENT=dict(DEC18,sha256='c823ebd2ff1cb0278a65041be9053f326ed45ff6d5d4be11c5c11a744e1ae6e4',fnv1a64='975a5e1f725066bb',bytes=4316656)
def digest(d):
    return hashlib.sha256(json.dumps(d,sort_keys=True,separators=(',',':'),ensure_ascii=False).encode()).hexdigest()
def patched_contract(d):
    update=json.loads((ROOT/'compatibility/xirml/menu-update.json').read_text(encoding='utf-8'))
    if digest(d)==update['target']: return d
    if digest(d) not in PATCH['source_hashes']:
        raise ValueError('Unrecognized XIRML contract revision. No files changed. Use the matching XIRML/Forever build; do not force this patch.')
    d=json.loads(json.dumps(d)); d['provenance']['dat']=PATCH['dat'].copy()
    screens={s['id']:s for s in d['screens']}
    shapes=screens[PATCH['status_screen']]['controls'][PATCH['status_control_index']]['shapes']
    for i,n in enumerate(PATCH['status_new_indices']): shapes[i]['index']=n
    for key,value in PATCH['screen_documents'].items(): screens[key]['document']=value
    if digest(d)!=PATCH['target_hash']: raise ValueError('Patched contract does not match the recovered working contract.')
    for key,value in update['documents'].items(): screens[key]['document']=value
    d['screens'].extend(update['additional'])
    if digest(d)!=update['target']: raise ValueError('Unexpected merchant layout. No files changed.')
    return d

def for_client(current,actual):
    current=json.loads(json.dumps(current))
    known=(DEC18,CURRENT,PATCH['dat'])
    target=next((d for d in known if d['sha256']==actual),None)
    if not target: raise ValueError('Unknown client')
    if current.get('provenance',{}).get('dat') in known:
        current['provenance']['dat']=PATCH['dat'].copy()
    job=next((d for d in current.get('screens',[]) if d['id']=='jobcselu'),None)
    custom=job and job.get('document')=='aether-job-select.rml'
    if custom: job['document']='contract.rml'
    new=patched_contract(current)
    if custom: next(d for d in new['screens'] if d['id']=='jobcselu')['document']='aether-job-select.rml'
    new['provenance']['dat']=target.copy()
    return new

def merged_settings(s):
    # Only change the keys required for the Aether/XIRML/Echo combination.
    ref=(ROOT/'compatibility/xirml/settings.reference.ini').read_text(encoding='utf-8')
    keys={}
    for line in ref.splitlines():
        m=re.match(r'^([\w.]+)\s*=\s*(.*)$',line)
        if m and (m[1].startswith('template.') or m[1] in ('replace','theme','chat','enabled','equip_order','nameplate_hp')): keys[m[1]]=m[2]
    # Preserve the existing deny list and add native chat exclusions.
    if not re.search(r'^\s*\[xirml\]\s*$',s,re.M|re.I): raise ValueError('No [xirml] section found.')
    start=re.search(r'^\s*\[xirml\]\s*$',s,re.M|re.I).end(); next_sec=re.search(r'^\s*\[.*?\]\s*$',s[start:],re.M); end=start+next_sec.start() if next_sec else len(s)
    section=s[start:end]; m=re.search(r'^[ \t]*deny[ \t]*=[ \t]*([^\r\n;]*)',section,re.M|re.I)
    deny=[x.strip() for x in (m[1] if m else '').split(',') if x.strip()]
    for key in ('chdummy','cnqframe','mapframe','logwindo','logwin2','fulllog','inline'):
        if key not in deny: deny.append(key)
    keys['deny']=', '.join(deny)
    for key,value in keys.items():
        pattern=r'^[ \t]*'+re.escape(key)+r'[ \t]*=[^\r\n]*'
        section,n=re.subn(pattern,lambda _:f'{key} = {value}',section,flags=re.M|re.I)
        if not n: section=section.rstrip()+'\n'+f'{key} = {value}'+'\n'
    return s[:start]+section+s[end:]

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--ashita',type=pathlib.Path,required=True,help='Existing Ashita folder, not the addons folder')
    ap.add_argument('--dat',type=pathlib.Path,help='Path to your installed ROM/119/51.DAT if not detected automatically')
    ap.add_argument('--apply',action='store_true',help='Actually apply (without this flag, only checks)')
    a=ap.parse_args(); root=a.ashita.resolve()
    cp=root/'config/xirml/data/contracts/en-US.json'; ini=root/'config/xirml/settings.ini'
    if not cp.is_file() or not ini.is_file(): raise ValueError('Existing XIRML settings and en-US contract required. Install/enable a compatible XIRML first.')
    if not (root/'config/xirml/ui/templates').is_dir(): raise ValueError('Existing XIRML stock UI resources required.')
    dat=a.dat or root.parent/'Game/SquareEnix/FINAL FANTASY XI/ROM/119/51.DAT'
    if not dat.is_file(): raise ValueError('Cannot find the local ROM/119/51.DAT. Supply --dat with the correct full path.')
    raw=dat.read_bytes(); actual=hashlib.sha256(raw).hexdigest()
    if (actual,len(raw)) not in {(d['sha256'],d['bytes']) for d in (PATCH['dat'],DEC18,CURRENT)}:
        raise ValueError(f'Local DAT does not match the known Forever fix (SHA256 {actual}, {len(raw)} bytes). No files changed. Do not force or replace the DAT.')
    current=json.loads(cp.read_text(encoding='utf-8-sig'))
    new=for_client(current,actual)
    conf=merged_settings(ini.read_text(encoding='utf-8-sig'))
    for rel in ('addons/aether/aether.lua','addons/aether/controller_bridge.lua',
                'addons/aether/xi_focus.lua','addons/aether/field_guide.lua',
                'addons/aether/field_shortcuts.lua','addons/aether/playtime.lua',
                'config/xirml/ui/templates/aether-action.rml',
                'config/xirml/ui/templates/aether-equipment.rml',
                'config/xirml/ui/templates/aether-main.rml',
                'config/xirml/ui/templates/aether-party.rml',
                'config/xirml/ui/templates/aether-status.rml',
                'config/xirml/ui/templates/aether-target-hidden.rml',
                'config/xirml/ui/templates/aether-vitals-hidden.rml',
                'config/xirml/ui/templates/aether-merchant.rml',
                'config/xirml/ui/templates/merchant-choice.rml',
                'config/xirml/ui/templates/market-list.rml',
                'config/xirml/ui/templates/item-card.rml',
                'config/xirml/ui/templates/item-jobs.rcss',
                'config/xirml/ui/templates/inventory.rml',
                'config/xirml/ui/templates/equipment.rml',
                'config/xirml/ui/templates/strip.rml',
                'config/xirml/ui/themes/xi-aether/components.rcss',
                'config/xirml/ui/themes/xi-aether/theme.json',
                'config/xirml/ui/themes/xi-aether/theme.rcss',
                'config/xirml/ui/themes/xi-aether/theme.rml',
                'AETHER-PREPARE-PORTRAITS.cmd','AETHER-PREPARE-PORTRAITS.py','AETHER-PORTRAIT-HD.cmd',
                'AETHER-PORTRAIT-HD.py','AETHER-PORTRAIT-CHECK.cmd','RESTORE-AETHER.py'):
        if not (ROOT/rel).is_file(): raise ValueError('Incomplete package. Extract the entire ZIP. Missing '+rel)
    planned={cp:json.dumps(new,ensure_ascii=False,indent=2)+'\n',ini:conf}
    for rel in ('addons/aether','config/xirml/ui'):
        for f in (ROOT/rel).rglob('*'):
            if f.is_file() and f.suffix.lower() in ('.lua','.md','.txt','.rml','.rcss','.json') and 'portrait-cache' not in f.parts:
                planned[root/f.relative_to(ROOT)]=f.read_bytes()
    for f in ROOT.glob('AETHER-*'):
        if f.is_file() and f.suffix.lower() in ('.py','.cmd'): planned[root/f.name]=f.read_bytes()
    for f in planned:
        if not f.resolve().is_relative_to(root): raise ValueError('Destination outside Ashita: '+str(f))
    print(f'Compatibility checks passed for {root}; {len(planned)} files planned.')
    if not a.apply: print('Check only. Close FFXI and Ashita, then rerun with --apply.');return
    backup=root.parent/('XI-Aether-backup-'+datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')); backup.mkdir()
    manifest=[]
    for f,data in planned.items():
        relative=f.relative_to(root); existed=f.exists(); manifest.append({'path':relative.as_posix(),'existed':existed})
        if existed:
            b=backup/relative;b.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(f,b)
    (backup/'manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')
    print('Backup:',backup)
    for f,data in planned.items():
        f.parent.mkdir(parents=True,exist_ok=True); tmp=f.with_name(f.name+'.xi-temp');tmp.write_bytes(data.encode('utf-8') if isinstance(data,str) else data);tmp.replace(f)
    print('Installed. Keep the backup. No DATs modified. See README for startup and rollback.')
if __name__=='__main__':
    try: main()
    except Exception as e: print('ERROR:',e,file=sys.stderr);sys.exit(1)
