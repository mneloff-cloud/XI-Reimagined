"""XI: Voices experimental Chatterbox Nano companion, by Minzara and Asher.
Local XIS1 bridge. No game/server memory access. No cloud inference.
"""
import argparse, collections, hashlib, json, logging, os, pathlib, re, socket, sqlite3, threading, time, urllib.request, wave

ROOT = pathlib.Path(__file__).resolve().parent
PORT = 49153
LOG = logging.getLogger('XI-Voices')
MAX_TEXT = 1500
os.environ.setdefault('HF_HUB_DISABLE_XET', '1')
os.environ.setdefault('HF_HOME', str(ROOT/'hf-cache'))

def read_json(path, default):
    try: return json.loads(path.read_text(encoding='utf-8'))
    except FileNotFoundError: return default

def write_json(path, obj):
    tmp = path.with_suffix('.tmp')
    tmp.write_text(json.dumps(obj, indent=2, ensure_ascii=False), encoding='utf-8')
    os.replace(tmp,path)

def clean_text(raw):
    # FFXI English text uses Shift-JIS with in-band display control sequences.
    raw = re.sub(rb'[\x1e\x1f][\s\S]', b'', raw)
    raw = re.sub(rb'[\x07\x08\x0b\x0c\x1b][\s\S]?', b'', raw)
    raw = raw.replace(b'\x7f\x31', b'').replace(b'\x7f\x34', b'')
    try: text = raw.decode('utf-8')
    except UnicodeDecodeError: text = raw.decode('cp932',errors='replace')
    text = re.sub(r'[\x00-\x1f\x7f\ufffd]', ' ', text)
    return ' '.join(text.split()).strip()

def parse_packet(data):
    try:
        header, raw = data.split(b'\n',1)
        magic,cmd,req,mode,zone = header.decode('ascii').split('\t')
        if magic!='XIS1' or cmd not in ('ping','stop','speak','quit','status'): return None
        if not re.fullmatch(r'[A-Za-z0-9_-]{1,100}',req): return None
        return cmd,req,int(mode),int(zone),raw
    except (ValueError,UnicodeError): return None

def split_dialogue(raw):
    line=clean_text(raw)
    m=re.match(r'^(.{1,48}?)\s+:\s+(.+)$',line)
    if m: return m.group(1).strip(),m.group(2).strip()
    # The game sometimes uses a colon without a preceding space.
    m=re.match(r'^([\w .\'’\-]{1,48}):\s+(.+)$',line)
    if m: return m.group(1).strip(),m.group(2).strip()
    return 'Narrator',line

# A small initial main cast. Reserve these references before assigning ordinary NPCs.
MAIN_CAST={'lion':'female','prishe':'female','shantotto':'female','curilla':'female',
           'semih lafihna':'female','ulmia':'female','naja salaheem':'female',
           'zeid':'male','aldo':'male','trion':'male','pieuje':'male','ajido-marujido':'male',
           'tenzen':'male','volker':'male','raogrimm':'male','nag\'molada':'male','narrator':'male'}

def norm(name): return ' '.join(name.casefold().split())

def load_npc_genders():
    """Read locally installed metadata, never modify it. Accept only explicit labels.
    Unknown/ambiguous formats safely produce no hint; no gender guess from names.
    """
    found=collections.defaultdict(set)
    for p in (ROOT.parent/'companion/data/npc_associations.json', ROOT.parent/'companion/data/release_npc_overrides.json'):
        try: obj=read_json(p,{})
        except Exception: continue
        def visit(x):
            if isinstance(x,dict):
                name=x.get('name') or x.get('npc_name')
                g=str(x.get('gender') or x.get('sex') or '').lower()
                g={'m':'male','f':'female'}.get(g,g)
                if isinstance(name,str) and g in ('male','female'): found[norm(name)].add(g)
                for v in x.values(): visit(v)
            elif isinstance(x,list):
                for v in x: visit(v)
        visit(obj)
    return {n:next(iter(g)) for n,g in found.items() if len(g)==1}

class Casting:
    def __init__(self, refs, path=ROOT/'casting.json', hints=None):
        self.refs={r['id']:r for r in refs}; self.path=path; self.hints=hints or {}
        state=read_json(path,{})
        self.assigned=state.get('assigned',{}); self.zones=state.get('zones',{})
        self.manual=state.get('manual',{}); self.reserved=state.get('reserved',{})
        for name,g in MAIN_CAST.items():
            if self.reserved.get(name) in self.refs: continue
            used=set(self.reserved.values())
            candidates=[v for v,r in self.refs.items() if r['gender']==g and v not in used]
            group=[v for v,r in self.refs.items() if r['gender']==g]
            if candidates and sum(v in used for v in group)<len(group)//2: self.reserved[name]=sorted(candidates,key=lambda v:hashlib.sha256((name+v).encode()).hexdigest())[0]
        self.save()
    def save(self): write_json(self.path,dict(assigned=self.assigned,zones=self.zones,manual=self.manual,reserved=self.reserved))
    def choose(self,name,zone):
        n=norm(name); key=n # stable across zones; same-named distinct NPCs may share a voice.
        if self.manual.get(n) in self.refs: return self.manual[n]
        if self.reserved.get(n) in self.refs: return self.reserved[n]
        if self.assigned.get(key) in self.refs and self.assigned[key] not in self.reserved.values():
            v=self.assigned[key]; z=self.zones.setdefault(str(zone),[])
            if v not in z: z.append(v); self.save()
            return v
        used=collections.Counter(self.assigned.values()); z=self.zones.setdefault(str(zone),[])
        pool=[v for v in self.refs if v not in self.reserved.values()]
        if not pool: raise RuntimeError('No unreserved reference voices; add more.')
        g=MAIN_CAST.get(n) or self.hints.get(n)
        if g:
            eligible=[v for v in pool if self.refs[v]['gender']==g]
            if eligible: pool=eligible
        v=min(pool,key=lambda v:(v in z,used[v],hashlib.sha256((key+v).encode()).hexdigest()))
        self.assigned[key]=v
        if v not in z:z.append(v)
        self.save(); return v


def prepare_references():
    import soundfile as sf
    dest=ROOT/'references'; dest.mkdir(exist_ok=True)
    rows=read_json(ROOT/'references.json',[]); valid=[]
    for i,r in enumerate(rows,1):
        path=dest/(r['id']+'.wav')
        try:
            if not path.exists():
                print(f'Reference {i}/{len(rows)}: {r["id"]}',flush=True)
                req=urllib.request.Request(r['download'],headers={'User-Agent':'XI-Voices/0.1'})
                tmp=path.with_suffix('.part')
                with urllib.request.urlopen(req,timeout=25) as res, tmp.open('wb') as out:
                    remaining=25*1024*1024
                    while True:
                        chunk=res.read(65536)
                        if not chunk:break
                        remaining-=len(chunk)
                        if remaining<0:raise ValueError('reference exceeds size cap')
                        out.write(chunk)
                os.replace(tmp,path)
            info=sf.info(str(path))
            if info.duration<=5.0: print(f'  skipped: {info.duration:.1f}s (Nano requires >5s)',flush=True);continue
            valid.append(r)
        except Exception as e: print(f'  skipped: {e}',flush=True)
    write_json(ROOT/'available.json',valid)
    print(f'Usable references: {len(valid)}/{len(rows)}',flush=True)
    return valid

class Engine:
    def __init__(self, model_path, threads=4):
        import torch
        from chatterbox.tts_turbo import ChatterboxTurboTTS
        torch.set_num_threads(max(1,threads)); self.torch=torch
        self.model=ChatterboxTurboTTS.from_local(str(model_path),device='cpu',nano=True)
        self.cache=ROOT/'cache'; self.cache.mkdir(exist_ok=True)
    def generate(self, text, voice):
        import soundfile as sf
        ref=ROOT/'references'/(voice+'.wav')
        digest=hashlib.sha256(ref.read_bytes()).hexdigest()
        key=hashlib.sha256(('nano-v1|'+digest+'|'+text).encode()).hexdigest(); path=self.cache/(key+'.wav')
        if path.exists():return path
        # Split long lines at natural boundaries to avoid model truncation.
        pieces=[]; current=''
        for word in text.split():
            if current and len(current)+len(word)>240:pieces.append(current);current=''
            current=(current+' '+word).strip()
        if current:pieces.append(current)
        chunks=[]
        for piece in pieces:
            with self.torch.inference_mode(): audio=self.model.generate(piece,audio_prompt_path=str(ref))
            chunks.append(audio.detach().cpu().reshape(-1))
        if not chunks:raise ValueError('empty audio')
        output=self.torch.cat(chunks).numpy()
        tmp=path.with_suffix('.tmp.wav'); sf.write(str(tmp),output,self.model.sr,subtype='PCM_16');os.replace(tmp,path)
        return path

class Server:
    def __init__(self,engine,casting,play,stop):
        self.engine=engine;self.casting=casting;self.play=play;self.stop=stop
        self.cv=threading.Condition();self.pending=None;self.generation=0;self.running=True;self.last_seen=time.monotonic();self.attached=False
        self.sock=socket.socket(socket.AF_INET,socket.SOCK_DGRAM);self.sock.bind(('127.0.0.1',PORT));self.sock.settimeout(.5)
    def respond(self,addr,kind,req):
        try:self.sock.sendto(f'XIV1\t{kind}\t{req}'.encode(),addr)
        except OSError:pass
    def cancel(self):
        with self.cv:self.generation+=1;self.pending=None;self.stop();self.cv.notify_all()
    def handle(self,data,addr):
        msg=parse_packet(data)
        if not msg:return
        cmd,req,mode,zone,raw=msg; self.attached=True;self.last_seen=time.monotonic()
        if cmd in ('ping','status'):self.respond(addr,'READY',req);return
        if cmd in ('stop','quit'):
            self.cancel()
            if cmd=='quit':self.running=False
            return
        if mode not in (142,150,151):self.respond(addr,'FAIL',req);return
        name,text=split_dialogue(raw)
        if not text or len(text)>MAX_TEXT:self.respond(addr,'FAIL',req);return
        with self.cv:
            self.generation+=1;self.stop();self.pending=(self.generation,addr,req,name,text,zone);self.cv.notify()
        self.respond(addr,'ACK',req)
    def worker(self):
        while self.running:
            with self.cv:
                self.cv.wait_for(lambda:self.pending is not None or not self.running,timeout=.5)
                if not self.running:return
                if self.pending is None:continue
                gen,addr,req,name,text,zone=self.pending;self.pending=None
            try:
                start=time.monotonic();voice=self.casting.choose(name,zone);path=self.engine.generate(text,voice)
                with self.cv:
                    if gen==self.generation and self.running:
                        self.play(path);self.respond(addr,'PLAY',req)
                        LOG.info('%s -> %s, ready in %.2fs',name,voice,time.monotonic()-start)
            except Exception:
                LOG.exception('Generation error')
                with self.cv:
                    if gen==self.generation:self.respond(addr,'FAIL',req)
    def run(self):
        threading.Thread(target=self.worker,daemon=True).start()
        try:
            while self.running:
                try: self.handle(*self.sock.recvfrom(16384))
                except socket.timeout: pass
                # Exit after the game closes (or 10 minutes without any client).
                if time.monotonic()-self.last_seen>(120 if self.attached else 600):break
        finally:
            self.running=False;self.cancel();self.sock.close()

def prepare(threads):
    from huggingface_hub import snapshot_download
    print('Downloading Chatterbox Nano weights...',flush=True)
    model=snapshot_download(repo_id='ResembleAI/chatterbox-nano',allow_patterns=['*.safetensors','*.json','*.txt','*.pt','*.model'])
    refs=prepare_references()
    if len(refs)<4:raise RuntimeError('Fewer than four valid voice clips; integration not installed.')
    engine=Engine(model,threads);print('Generating real test audio...',flush=True)
    out=engine.generate('Welcome to Vana’diel. Our adventure begins here.',refs[0]['id'])
    write_json(ROOT/'runtime.json',{'model_path':str(model),'threads':threads})
    import shutil
    shutil.copyfile(out,ROOT/'PREVIEW.wav');print('Preview saved: PREVIEW.wav',flush=True)


def main():
    parser=argparse.ArgumentParser();parser.add_argument('--prepare',action='store_true');parser.add_argument('--threads',type=int,default=4);args=parser.parse_args()
    logging.basicConfig(level=logging.INFO,format='%(asctime)s %(levelname)s %(message)s',handlers=[logging.StreamHandler(),logging.FileHandler(ROOT/'voices.log',encoding='utf-8')])
    if args.prepare:prepare(args.threads);return
    import winsound
    # Check port before loading the model, then bind atomically in Server.
    probe=socket.socket(socket.AF_INET,socket.SOCK_DGRAM)
    try:probe.bind(('127.0.0.1',PORT))
    except OSError:return
    finally:probe.close()
    os.environ['HF_HUB_OFFLINE']='1';os.environ['TRANSFORMERS_OFFLINE']='1'
    cfg=read_json(ROOT/'runtime.json',{});refs=read_json(ROOT/'available.json',[])
    if not refs:raise RuntimeError('Run SETUP first.')
    engine=Engine(cfg['model_path'],cfg.get('threads',4));casting=Casting(refs,hints=load_npc_genders())
    def play(p):winsound.PlaySound(str(p),winsound.SND_FILENAME|winsound.SND_ASYNC|winsound.SND_NODEFAULT)
    def stop():winsound.PlaySound(None,0)
    LOG.info('Nano ready: %d reference voices on CPU',len(refs));Server(engine,casting,play,stop).run()

if __name__=='__main__':main()
