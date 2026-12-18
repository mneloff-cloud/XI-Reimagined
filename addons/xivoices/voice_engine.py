"""Standalone XI Voices companion. Reuses already-installed Nano model assets read-only."""
import unicodedata
import copy
import argparse, collections, hashlib, json, logging, os, pathlib, re, socket, sqlite3, threading, time, urllib.request, wave, tempfile

ROOT = pathlib.Path(__file__).resolve().parent
PORT = 49154
LOG = logging.getLogger('XI-Voices')
MAX_TEXT = 1500
os.environ.setdefault('HF_HUB_DISABLE_XET', '1')
os.environ['HF_HUB_OFFLINE']='1'
os.environ['TRANSFORMERS_OFFLINE']='1'

def read_json(path, default):
    try: return json.loads(path.read_text(encoding='utf-8'))
    except FileNotFoundError: return default

def write_json(path, obj):
    tmp = path.with_suffix('.tmp')
    tmp.write_text(json.dumps(obj, indent=2, ensure_ascii=False), encoding='utf-8')
    os.replace(tmp,path)

def clean_text(raw):
    # FFXI English text uses Shift-JIS with in-band display control sequences.
    raw = re.sub(rb'\x7f[456][\x01-\x06]', b'', raw)
    raw = re.sub(rb'\x7f[1234567]', b'', raw)
    raw = re.sub(rb'[\x1e\x1f][\s\S]', b'', raw)
    raw = raw.replace(b'\x07', b' ')
    raw = re.sub(rb'[\x07\x08\x0b\x0c\x1b][\s\S]?', b'', raw)
    raw = raw.replace(b'\x7f\x31', b'').replace(b'\x7f\x34', b'')
    try: text = raw.decode('utf-8')
    except UnicodeDecodeError: text = raw.decode('cp932',errors='replace')
    text = re.sub(r'[\x00-\x1f\x7f\ufffd]', ' ', text)
    return ' '.join(text.split()).strip()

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

def norm(name): return ' '.join(unicodedata.normalize('NFKC',name).casefold().split())

GENDERS={'male':'male','female':'female','masculine':'male','feminine':'female','m':'male','f':'female'}

def load_cast_hints(assets):
    """Only confirmed catalog profiles; conflicts remain unassigned by metadata."""
    found=collections.defaultdict(set); races=collections.defaultdict(set)
    paths=[assets.parent/'companion'/'data'/'npc_associations.json',
           assets.parent/'companion'/'data'/'release_npc_overrides.json',
           ROOT/'npc_associations.json']
    for path in paths:
        if not path.is_file():continue
        try:
            data=read_json(path,{})
            rows=data.get('associations',{}) if isinstance(data,dict) else {}
            if not isinstance(rows,dict):continue
            for key,row in rows.items():
                if not isinstance(row,dict) or row.get('status')!='confirmed':continue
                profile=row.get('profile') or {}
                if not isinstance(profile,dict):continue
                n=norm(str(row.get('name') or key)); race=str(profile.get('race','')).lower()
                gender=GENDERS.get(str(profile.get('preference') or profile.get('gender') or '').lower())
                if gender:found[n].add(gender)
                if race:races[n].add(race)
            LOG.info('Read NPC catalog: %s',path)
        except Exception:LOG.warning('Unable to read NPC catalog: %s',path,exc_info=True)
    hints={n:next(iter(v)) for n,v in found.items() if len(v)==1}
    race_hints={n:next(iter(v)) for n,v in races.items() if len(v)==1}
    LOG.info('Confirmed NPC gender hints: %d; race hints: %d',len(hints),len(race_hints))
    return hints,race_hints


class Casting:
    def __init__(self, refs, path=ROOT/'casting.json', hints=None, races=None):
        self.refs={r['id']:r for r in refs}; self.path=path; self.hints=hints or {}; self.races=races or {}
        state=read_json(path,{})
        self.assigned=state.get('assigned',{}); self.zones=state.get('zones',{})
        self.manual=state.get('manual',{}); self.reserved=state.get('reserved',{})
        self.override_path=path.with_name('casting-overrides.json')
        self.manual_gender={}; self.manual_voice={}
        self.reload_overrides()
        for name,g in MAIN_CAST.items():
            if self.reserved.get(name) in self.refs and self.refs[self.reserved[name]]['gender']==g: continue
            self.reserved.pop(name,None)
            used=set(self.reserved.values())
            candidates=[v for v,r in self.refs.items() if r['gender']==g and v not in used]
            group=[v for v,r in self.refs.items() if r['gender']==g]
            if candidates and sum(v in used for v in group)<len(group)//2: self.reserved[name]=sorted(candidates,key=lambda v:hashlib.sha256((name+v).encode()).hexdigest())[0]
        self.save()
    def save(self): write_json(self.path,dict(assigned=self.assigned,zones=self.zones,manual=self.manual,reserved=self.reserved))
    def reload_overrides(self):
        try:
            rows=read_json(self.override_path,{})
            if not isinstance(rows,dict):return
            self.manual_gender={norm(k):GENDERS[v.lower()] for k,v in rows.items() if isinstance(v,str) and v.lower() in GENDERS}
            self.manual_voice={norm(k):v for k,v in rows.items() if isinstance(v,str) and v in self.refs}
        except Exception:LOG.warning('Invalid casting-overrides.json; keeping previous overrides',exc_info=True)
    def choose(self,name,zone):
        n=norm(name); key=n # stable across zones; same-named distinct NPCs may share a voice.
        self.reload_overrides()
        if n in self.manual_voice:return self.manual_voice[n]
        g=self.manual_gender.get(n) or MAIN_CAST.get(n) or self.hints.get(n)
        if n not in self.manual_gender and self.manual.get(n) in self.refs:return self.manual[n]
        if self.reserved.get(n) in self.refs and (not g or self.refs[self.reserved[n]]['gender']==g):return self.reserved[n]
        old=self.assigned.get(key)
        if old in self.refs and old not in self.reserved.values() and (not g or self.refs[old]['gender']==g):
            v=self.assigned[key]; z=self.zones.setdefault(str(zone),[])
            if v not in z: z.append(v); self.save()
            return v
        used=collections.Counter(self.assigned.values()); z=self.zones.setdefault(str(zone),[])
        pool=[v for v in self.refs if v not in self.reserved.values()]
        if not pool: raise RuntimeError('No unreserved reference voices; add more.')
        if g:
            eligible=[v for v in pool if self.refs[v]['gender']==g]
            if not eligible:eligible=[v for v in self.refs if self.refs[v]['gender']==g]
            if eligible:pool=eligible
            else:LOG.warning('No %s reference available for %s',g,name)
        v=min(pool,key=lambda v:(v in z,used[v],hashlib.sha256((key+v).encode()).hexdigest()))
        if old and old!=v:LOG.info('Corrected automatic casting: %s %s -> %s (%s)',name,old,v,g or 'unknown')
        self.assigned[key]=v
        if v not in z:z.append(v)
        self.save(); return v


class Superseded(Exception):
    pass

def dialogue_pieces(text, progressive=True):
    # Keep short lines and ordinary sentences intact; prioritize natural pauses.
    if not progressive:
        limit=240
    else:
        limit=150
    if len(text)<=limit and (not progressive or len(text)<=100): return [text]
    pieces=[]; remaining=text.strip()
    while len(remaining)>limit:
        target=100 if progressive and not pieces else limit
        # Prefer punctuation and fall back to a word boundary.
        boundaries=[m.end() for m in re.finditer(r'[!?;](?=\s)|(?<!\.)\.(?=\s)|,(?=\s)',remaining[:target]) if m.end()>=35]
        end=boundaries[-1] if boundaries else remaining.rfind(' ',0,target+1)
        if end<=0: end=target
        pieces.append(remaining[:end].strip()); remaining=remaining[end:].strip()
    if remaining:
        # For medium-length lines, start with a complete opening sentence if available.
        if progressive and not pieces and len(remaining)>100:
            for m in re.finditer(r'[!?;](?=\s)|(?<!\.)\.(?=\s)',remaining):
                if 35<=m.end()<=100 and len(remaining)-m.end()>=25:
                    return [remaining[:m.end()].strip(),remaining[m.end():].strip()]
        pieces.append(remaining)
    return pieces

class Engine:
    def __init__(self, model_path, refs_dir, threads=4, progressive=True, device='cpu', speaker_cache=0):
        import torch
        from chatterbox.tts_turbo import ChatterboxTurboTTS
        torch.set_num_threads(max(1,threads)); self.torch=torch; self.refs_dir=refs_dir
        try: torch.set_num_interop_threads(1)
        except RuntimeError: pass
        self.model=ChatterboxTurboTTS.from_local(str(model_path),device=device,nano=True)
        self.cache=ROOT/'cache'; self.cache.mkdir(exist_ok=True)
        self.prepared_digest=None
        self.progressive=progressive
        self.reuse_conditioning=True
        self.speaker_cache=collections.OrderedDict()
        self.speaker_cache_limit=max(0,min(64,speaker_cache)) if device=='cpu' else 0
        LOG.info('RAM speaker cache: up to %d prepared voices',self.speaker_cache_limit)
        LOG.info('CPU threads: %d; reference reuse enabled',torch.get_num_threads())
    def generate(self, text, voice, cancelled=lambda:False, emit=None):
        import soundfile as sf
        ref=self.refs_dir/(voice+'.wav')
        digest=hashlib.sha256(ref.read_bytes()).hexdigest()
        key=hashlib.sha256(('nano-v1|'+digest+'|'+text).encode()).hexdigest(); path=self.cache/(key+'.wav')
        if path.exists():
            os.utime(path,None); LOG.info("Audio cache hit"); return path
        pieces=dialogue_pieces(text,self.progressive and emit is not None)
        chunks=[]
        for piece in pieces:
            if cancelled(): raise Superseded()
            started=time.monotonic()
            with self.torch.inference_mode():
                # Cache prepared speaker data, not independent copies of the model.
                # Copies isolate mutable inference state across speakers.
                if self.reuse_conditioning and self.prepared_digest!=digest and digest in self.speaker_cache:
                    try:
                        self.model.conds=copy.deepcopy(self.speaker_cache[digest])
                        self.speaker_cache.move_to_end(digest)
                        self.prepared_digest=digest
                        LOG.info('Prepared speaker RAM cache hit: %s',voice)
                    except Exception:
                        self.speaker_cache.pop(digest,None)
                        self.prepared_digest=None
                if self.reuse_conditioning and self.prepared_digest==digest and getattr(self.model,'conds',None) is not None:
                    try:
                        audio=self.model.generate(piece)
                    except Exception:
                        LOG.warning('Reference reuse failed; reverting to original prompt path',exc_info=True)
                        self.reuse_conditioning=False
                        self.speaker_cache.clear()
                        self.prepared_digest=None
                        audio=self.model.generate(piece,audio_prompt_path=str(ref))
                else:
                    self.prepared_digest=None
                    audio=self.model.generate(piece,audio_prompt_path=str(ref))
                self.prepared_digest=digest
                if self.reuse_conditioning and self.speaker_cache_limit and digest not in self.speaker_cache:
                    try:
                        conds=getattr(self.model,'conds',None)
                        if conds is not None:
                            self.speaker_cache[digest]=copy.deepcopy(conds)
                            while len(self.speaker_cache)>self.speaker_cache_limit:
                                self.speaker_cache.popitem(last=False)
                            LOG.info('Prepared speakers retained in RAM: %d',len(self.speaker_cache))
                    except Exception:
                        LOG.warning('Speaker RAM cache unavailable; continuing normally',exc_info=True)
                        self.speaker_cache.clear()
                        self.speaker_cache_limit=0
            LOG.info('Generated %d characters in %.2fs',len(piece),time.monotonic()-started)
            chunks.append(audio.detach().cpu().reshape(-1))
            if emit is not None and self.progressive and len(pieces)>1 and not cancelled():
                emit(chunks[-1].numpy(),self.model.sr)
            # If more pieces remain, do not spend time on obsolete dialogue.
            # Finish caching a completed line even if it was superseded.
            if len(chunks)<len(pieces) and cancelled(): raise Superseded()
        if not chunks:raise ValueError('empty audio')
        output=self.torch.cat(chunks).numpy()
        tmp=path.with_suffix('.tmp.wav'); sf.write(str(tmp),output,self.model.sr,subtype='PCM_16');os.replace(tmp,path)
        return path


def parse_frame(data):
    try:
        header, raw=data.split(b'\n',1)
        magic,cmd,req=header.decode('ascii').split('\t')
        if magic!='XIV2' or cmd not in ('ping','speak','stop') or not req.isdigit() or len(raw)>7000:return None
        return cmd,req,raw
    except (ValueError,UnicodeError): return None

class Service:
    def __init__(self, engine, casting, play, stop, sock):
        self.engine=engine; self.casting=casting; self.play=play; self.stop=stop; self.sock=sock
        self.cv=threading.Condition(); self.pending=None; self.gen=0; self.running=True
        self.audio=collections.deque(); self.tempdir=tempfile.TemporaryDirectory(prefix='xiv-play-')
        self.seq=0
    def reply(self,addr,kind,req):
        try:self.sock.sendto(f'XIV2\t{kind}\t{req}'.encode(),addr)
        except OSError:pass
    def discard(self,path,temporary):
        if temporary:
            try:path.unlink()
            except OSError:pass
    def clear_audio(self):
        # Caller holds cv. Windows playback is stopped before deleting queued files.
        self.stop()
        while self.audio:
            _,path,_,temporary=self.audio.popleft(); self.discard(path,temporary)
        self.cv.notify_all()
    def handle(self,data,addr):
        msg=parse_frame(data)
        if not msg:return
        cmd,req,raw=msg
        if cmd=='ping':self.reply(addr,'READY',req);return
        with self.cv:
            if cmd=='stop':
                self.gen+=1; self.pending=None; self.clear_audio(); return
            name,words=split_dialogue(raw)
            if not words or len(words)>MAX_TEXT or re.match(r'^!hcicons(?:\s|$)',words,re.I):return
            self.gen+=1; self.clear_audio(); self.pending=None
            received=time.monotonic()
            try:
                voice=self.casting.choose(name,0)
                lookup=getattr(self.engine,'cached_path',None)
                path=lookup(words,voice) if lookup else None
                if path is not None:
                    with wave.open(str(path),'rb') as w: duration=w.getnframes()/w.getframerate()
                    if duration>0:
                        os.utime(path,None)
                        self.audio.append((self.gen,path,duration,False)); self.cv.notify_all()
                        LOG.info('Immediate cache hit: %.2fs',time.monotonic()-received); return
            except Exception:
                LOG.warning('Immediate cache lookup failed; using worker',exc_info=True)
                voice=None
            self.pending=(self.gen,name,words,received,voice); self.cv.notify_all()
    def queue_audio(self,gen,path,duration,temporary=False):
        with self.cv:
            if self.running and gen==self.gen:
                self.audio.append((gen,path,duration,temporary)); self.cv.notify_all(); return True
        self.discard(path,temporary); return False
    def playback(self):
        while True:
            with self.cv:
                self.cv.wait_for(lambda:self.audio or not self.running)
                if not self.running:return
                gen,path,duration,temporary=self.audio.popleft()
                try:
                    if gen==self.gen:
                        self.play(path); LOG.info('Playback started: %.2fs audio',duration)
                        # Wait for this WAV to finish, or a new dialogue to cancel it.
                        self.cv.wait_for(lambda:gen!=self.gen or not self.running,timeout=duration+0.12)
                        if gen==self.gen: self.stop()
                except Exception:LOG.exception('Playback failed; game unaffected')
                finally:self.discard(path,temporary)
    def worker(self):
        while True:
            with self.cv:
                self.cv.wait_for(lambda:self.pending is not None or not self.running)
                if not self.running:return
                gen,name,words,received,voice=self.pending;self.pending=None
            try:
                start=time.monotonic(); emitted=False
                if voice is None:
                    with self.cv: voice=self.casting.choose(name,0)
                def cancelled():
                    with self.cv: return not self.running or gen!=self.gen
                def emit(samples,sr):
                    nonlocal emitted
                    if cancelled():return
                    import soundfile as sf
                    self.seq+=1; part=pathlib.Path(self.tempdir.name)/f'{self.seq}.wav'
                    sf.write(str(part),samples,sr,subtype='PCM_16')
                    if self.queue_audio(gen,part,len(samples)/sr,True):
                        if not emitted: LOG.info('First audio ready in %.2fs',time.monotonic()-received)
                        emitted=True
                LOG.info('Request %s: %d characters, queued %.2fs; cast %s (%s, %s)',name,len(words),start-received,voice,self.casting.refs[voice]['gender'],self.casting.races.get(norm(name),'unknown race'))
                path=self.engine.generate(words,voice,cancelled,emit)
                if not emitted and not cancelled():
                    with wave.open(str(path),'rb') as w:duration=w.getnframes()/w.getframerate()
                    if self.queue_audio(gen,path,duration):LOG.info('First audio ready in %.2fs',time.monotonic()-received)
                LOG.info('%s -> %s (generation/cache %.2fs; total %.2fs)',name,voice,time.monotonic()-start,time.monotonic()-received)
                with self.cv:
                    # Cache pruning runs only after complete synthesis; don't delete other audio
                    # queued for playback (only current generation can queue a full cache file).
                    if gen==self.gen: prune_cache(self.engine.cache,512*1024*1024,path)
            except Superseded:LOG.info('Skipped obsolete unfinished dialogue')
            except Exception:LOG.exception('Speech failed; game unaffected')
    def run(self):
        worker=threading.Thread(target=self.worker,daemon=True); worker.start()
        player=threading.Thread(target=self.playback,daemon=True); player.start()
        try:
            while True:
                try:self.handle(*self.sock.recvfrom(8192))
                except socket.timeout:pass
        except KeyboardInterrupt:pass
        finally:
            with self.cv:
                self.running=False;self.pending=None;self.gen+=1;self.clear_audio()
            player.join(timeout=1)
            # Worker can still be in an uncancellable model call; no new playback is allowed.
            self.tempdir.cleanup()


def prune_cache(folder, limit, protect):
    files=sorted(((p.stat().st_mtime,p.stat().st_size,p) for p in folder.glob('*.wav') if p.is_file()),key=lambda x:x[0]);total=sum(x[1] for x in files)
    for _,size,p in files:
        if total<=limit:break
        if p==protect:continue
        try:p.unlink();total-=size
        except OSError:pass

def main():
    parser=argparse.ArgumentParser();parser.add_argument('--assets',type=pathlib.Path,required=True);parser.add_argument('--threads',type=int,default=4);parser.add_argument('--preview',action='store_true');parser.add_argument('--whole-line',action='store_true');parser.add_argument('--gpu',action='store_true');parser.add_argument('--speaker-cache',type=int,default=0);a=parser.parse_args()
    logging.basicConfig(level=logging.INFO,format='%(asctime)s %(message)s',handlers=[logging.StreamHandler(),logging.FileHandler(ROOT/'standalone.log',encoding='utf-8')])
    import winsound
    assets=a.assets.resolve(); cfg=read_json(assets/'runtime.json',{}); rows=read_json(assets/'available.json',[])
    refs=[r for r in rows if (assets/'references'/(r['id']+'.wav')).is_file()]
    if not cfg.get('model_path') or not pathlib.Path(cfg['model_path']).is_dir() or not refs:raise RuntimeError('Previous Nano model or reference clips missing. No download attempted.')
    # Reserve the port before loading any model; prevent two copies of this worker.
    with socket.socket(socket.AF_INET,socket.SOCK_DGRAM) as sock:
        sock.bind(('127.0.0.1',PORT));sock.settimeout(.5)
        device='cpu'
        if a.gpu:
            import torch
            if not torch.cuda.is_available():
                raise RuntimeError('CUDA is unavailable in the existing Python environment. Use START-VOICES-Q4-LATENCY.cmd. No downloads or changes made.')
            free,total=torch.cuda.mem_get_info()
            LOG.info('GPU: %s; free VRAM %.2f GiB of %.2f GiB',torch.cuda.get_device_name(),free/2**30,total/2**30)
            if free<2*2**30:
                raise RuntimeError('Less than 2 GiB free GPU memory. Use START-VOICES-Q4-LATENCY.cmd instead.')
            device='cuda'
        print('Loading existing Nano model on '+device.upper()+'. FFXI does not wait for this.',flush=True)
        engine=Engine(cfg['model_path'],assets/'references',max(1,min(os.cpu_count() or 6,12,a.threads)),not a.whole_line,device,a.speaker_cache)
        hints,races=load_cast_hints(assets)
        casting=Casting(refs,hints=hints,races=races)
        LOG.info('Casting: catalog gender matching active; manual overrides supported.')
        def play(p):winsound.PlaySound(str(p),winsound.SND_FILENAME|winsound.SND_ASYNC|winsound.SND_NODEFAULT)
        def stop():winsound.PlaySound(None,0)
        if a.preview:
            path=engine.generate('Welcome to Vana’diel. Our adventure begins here.',casting.choose('Narrator',0));winsound.PlaySound(str(path),winsound.SND_FILENAME);return
        print('READY - enter /xiv test in FFXI. Ctrl+C stops the worker.',flush=True)
        Service(engine,casting,play,stop,sock).run()

if __name__=='__main__':main()
