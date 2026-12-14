"""Read-only FFXI DAT dialogue discovery. Conservative static speaker resolution.
References: XiEvents (atom0s), XI Tinkerer dialog/event structure docs,
Ashita v4 DAT table lookup, XI-Test-Client dialogue notes. No external code/data bundled.
"""
import pathlib, struct, os, re, csv, json, sqlite3, logging
LOG=logging.getLogger('XI-Precache')

def u32(b,p): return struct.unpack_from('<I',b,p)[0]
def u16(b,p): return struct.unpack_from('<H',b,p)[0]

def find_game(root):
    root=pathlib.Path(root)
    def valid(p): return (p/'FTABLE.DAT').is_file() and (p/'VTABLE.DAT').is_file() and (p/'ROM').is_dir()
    candidates=[root,root/'FINAL FANTASY XI',root/'SquareEnix'/'FINAL FANTASY XI']
    try:
        import winreg
        for hive in (winreg.HKEY_LOCAL_MACHINE,winreg.HKEY_CURRENT_USER):
            for key in (r'SOFTWARE\PlayOnlineUS\InstallFolder',r'SOFTWARE\PlayOnline\InstallFolder',r'SOFTWARE\WOW6432Node\PlayOnlineUS\InstallFolder'):
                try:
                    with winreg.OpenKey(hive,key) as k: candidates.append(pathlib.Path(winreg.QueryValueEx(k,'0001')[0]))
                except OSError: pass
    except ImportError: pass
    for p in candidates[:3]:
        if valid(p): return p
    if root.is_dir():
        for current,dirs,files in os.walk(root):
            p=pathlib.Path(current)
            if valid(p): return p
            depth=len(p.relative_to(root).parts)
            dirs[:]=[d for d in dirs if depth<5 and not re.match(r'(?i)^(ROM\d*|sound\d*|cache.*|q4-runtime|\.venv|addons|textures|backup.*)$',d) and not (p/d).is_symlink()]
    for p in candidates[3:]:
        if valid(p): return p
    return None

class Tables:
    def __init__(self,root):
        self.root=root; self.v={}; self.f={}
        for n in range(1,20):
            p=root if n==1 else root/f'ROM{n}'; s='' if n==1 else str(n)
            v=p/f'VTABLE{s}.DAT'; f=p/f'FTABLE{s}.DAT'
            if not (v.is_file() and f.is_file()): continue
            vb=v.read_bytes(); fb=f.read_bytes()
            for i,r in enumerate(vb):
                if r and i*2+2<=len(fb): self.v[i]=r
            for i,(val,) in enumerate(struct.iter_unpack('<H',fb[:len(fb)//2*2])):
                if val: self.f[i]=val
    def path(self,i):
        r=self.v.get(i); f=self.f.get(i)
        if not r or f is None:return None
        p=self.root/('ROM' if r==1 else f'ROM{r}')/str(f>>7)/(str(f&127)+'.DAT')
        return p if p.is_file() else None

def dialog_entries(b):
    if len(b)<8 or (u32(b,0)^0x10000000)+4!=len(b): raise ValueError('Not recognized dialogue header')
    size=u32(b,4)^0x80808080
    if size%4 or not 4<=size<=len(b)-4: raise ValueError('Invalid dialogue offsets')
    starts=[(u32(b,p)^0x80808080)+4 for p in range(4,4+size,4)]+[len(b)]
    if starts[0]!=4+size or any(a>z or a<4+size or z>len(b) for a,z in zip(starts,starts[1:])): raise ValueError('Invalid offsets')
    return [bytes(x^128 for x in b[a:z]) for a,z in zip(starts,starts[1:])]

def plain_entry(raw):
    # Skip dynamic substitutions, branches, menus, and unfamiliar control codes.
    # This intentionally favors cache-key fidelity over speculative coverage.
    buf=bytearray(); i=0
    while i<len(raw):
        c=raw[i]; i+=1
        if c in (0,0x7f,0x0a):break
        if c==7:buf.extend(b' ');continue
        if c in (0x1e,0x1f):
            if i>=len(raw):return None
            i+=1;continue
        if c<32:return None
        buf.append(c)
    try: t=buf.decode('cp932')
    except UnicodeError:return None
    t=' '.join(t.split())
    if not 3<=len(t)<=1500 or not re.search(r'[A-Za-z]{2}',t) or re.search(r'[\u3000-\u30ff\u3400-\u9fff\uff00-\uffef]|[\[\]{}<>]|\$|\ufffd',t):return None
    return t

def entities(raw):
    if len(raw)%32: return {}
    out={}
    for p in range(0,len(raw),32):
        try:n=raw[p:p+28].split(b'\0',1)[0].decode('cp932').strip()
        except UnicodeError:continue
        i=u32(raw,p+28)
        if i and n and n!='none' and len(n)<=48 and re.fullmatch(r"[A-Za-z0-9 .\-'’_]+",n):out[i]=n
    return out

def event_messages(raw,names,entry_count):
    """Only walk verified instruction boundaries; stop on unsupported bytecodes.
    Resolve constant operands, never dynamic work-area values. No byte pattern hunting.
    """
    if len(raw)<4:return {}
    count=u32(raw,0); p=4+count*4
    if count>10000 or p>len(raw):return {}
    sizes=[u32(raw,4+i*4) for i in range(count)]
    if p+sum(sizes)>len(raw):return {}
    result={}
    # Known straight-line ops; branch or unknown opcode stops that event prefix.
    lens={0x1d:3,0x1e:5,0x23:1,0x2b:7,0x6f:1,0x70:1}
    for size in sizes:
        block=raw[p:p+size];p+=size
        if len(block)<16:continue
        owner=u32(block,0); n=u32(block,4); q=8+4*n
        if n>10000 or q+8>len(block):continue
        offsets=[u16(block,8+2*i) for i in range(n)]; nc=u32(block,q); q+=4
        if nc>32768 or q+nc*4+4>len(block):continue
        constants=[u32(block,q+4*i) for i in range(nc)];q+=nc*4
        length=u32(block,q);q+=4
        if q+length>len(block) or any(a>b or b>length for a,b in zip(offsets,offsets[1:]+[length])):continue
        def value(v):return constants[v&0x7fff] if v&0x8000 and (v&0x7fff)<len(constants) else None
        for a,z in zip(offsets,offsets[1:]+[length]):
            code=block[q+a:q+z]; k=0
            while k<len(code):
                op=code[k]; step=lens.get(op)
                if step is None or k+step>len(code):break
                if op in (0x1d,0x2b):
                    actor=owner if op==0x1d else u32(code,k+1)
                    idx=value(u16(code,k+(1 if op==0x1d else 5)))
                    name=names.get(actor)
                    if name and idx is not None and 0<=idx<entry_count:result.setdefault(idx,set()).add(name)
                k+=step
    return result

def connect(db):
    c=sqlite3.connect(str(db),timeout=30);c.execute('PRAGMA journal_mode=WAL');c.execute('PRAGMA busy_timeout=30000')
    c.execute('CREATE TABLE IF NOT EXISTS queue(id INTEGER PRIMARY KEY, speaker TEXT NOT NULL, words TEXT NOT NULL, source TEXT NOT NULL, state TEXT NOT NULL DEFAULT "pending", error TEXT, UNIQUE(speaker,words))')
    c.execute('CREATE INDEX IF NOT EXISTS queue_state ON queue(state,id)');c.commit();return c

def add(c,rows):
    c.executemany('INSERT OR IGNORE INTO queue(speaker,words,source) VALUES(?,?,?)',rows);c.commit()

def imports(c,folder):
    for p in sorted(folder.glob('*.csv')):
        try:
            with p.open(encoding='utf-8-sig',newline='') as f:
                rows=csv.DictReader(f)
                if not {'speaker','text'}.issubset(rows.fieldnames or []):raise ValueError('CSV requires speaker,text')
                batch=[]
                for r in rows:
                    name=' '.join(r['speaker'].split());words=' '.join(r['text'].split())
                    if 1<=len(name)<=48 and 3<=len(words)<=1500:batch.append((name,words,p.name))
                    if len(batch)>=500:add(c,batch);batch=[]
                add(c,batch)
        except Exception:LOG.exception('Unable to import %s',p)

def scan(root,db,folder,base,stop=lambda:False):
    c=connect(db);stats=dict(tables=0,entries=0,static=0,mapped=0,unmapped=0,skipped=0)
    try:
        imports(c,folder)
        if root is None:
            LOG.warning('Game DAT root not found; live cache and CSV imports still work.')
            (folder.parent/'scan-report.json').write_text(json.dumps(stats,indent=2),encoding='utf-8');return stats
        t=Tables(root);LOG.info('Scanning installed English zone dialogue: %s',root)
        # Prioritize home cities; then original 0-255 zone range. Additional
        # instance ranges are tentative and only accepted by strict header validation.
        order=[230,231,232,233,234,235,236,237,238,239,240,241,242,243,244,245,246,247,248,249,250]+list(range(256))
        specs=[(6420+z,6720+z,5820+z) for z in dict.fromkeys(order)]
        specs += [(67511+z,66911+z,None) for z in range(1000,1300)]
        # Additional dialogue files can be listed explicitly by id in optional dat-ranges.csv,
        # but never inferred from arbitrary assets or another language.
        mapping=folder/'dat-ranges.txt'
        if mapping.is_file():
            for line in mapping.read_text(encoding='utf-8-sig').splitlines():
                if re.fullmatch(r'\d+,\d+(,\d+)?',line.strip()):
                    nums=[int(x) for x in line.split(',')];specs.append(tuple(nums+[None]*(3-len(nums))))
        for did,nid,eid in dict.fromkeys(specs):
            if stop():break
            d=t.path(did)
            if not d:continue
            try: entries=dialog_entries(d.read_bytes())
            except (ValueError,OSError,struct.error):continue
            np=t.path(nid); names=entities(np.read_bytes()) if np else {}
            ep=t.path(eid) if eid is not None else None
            em=event_messages(ep.read_bytes(),names,len(entries)) if ep else {}
            valid={base.norm(n):n for n in names.values()};valid.update({n:n for n in base.MAIN_CAST});valid['narrator']='Narrator'
            stats['tables']+=1; stats['entries']+=len(entries);rows=[]
            for idx,raw in enumerate(entries):
                if stop():break
                text=plain_entry(raw)
                if not text:stats['skipped']+=1;continue
                stats['static']+=1
                name,words=base.split_dialogue(text.encode('utf-8'))
                if base.norm(name) in valid and (name!='Narrator' or re.match(r'^Narrator\s*:',text,re.I)):
                    pass
                elif len(em.get(idx,()))==1 and name=='Narrator':name=next(iter(em[idx]));words=text
                else:stats['unmapped']+=1;continue
                if not words or not re.search(r'[A-Za-z]{2}',words):continue
                rows.append((name,words,f'DAT {did}:{idx}'));stats['mapped']+=1
            add(c,rows)
            if stats['tables']%10==0:LOG.info('Scan: %d tables, %d entries, %d mapped candidates',stats['tables'],stats['entries'],stats['mapped'])
        stats['unique_queue_total']=c.execute('SELECT count(*) FROM queue').fetchone()[0]
        stats['scan_interrupted']=bool(stop())
        (folder.parent/'scan-report.json').write_text(json.dumps(stats,indent=2),encoding='utf-8')
        LOG.info('Scan complete: %s',stats)
        return stats
    finally:c.close()
