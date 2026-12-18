"""XI Voices Q4 companion; independent ONNX CPU backend, no game patches.
Uses Masterx/chatterbox-nano-ONNX Q4 graph contract, based on Resemble AI Nano.
"""
import argparse, collections, hashlib, logging, os, pathlib, re, shutil, socket, subprocess, sys, tempfile, time, urllib.request, wave
ROOT=pathlib.Path(__file__).resolve().parent
BASE=ROOT/'q4-runtime'; MODEL=BASE/'model'; DEPS=BASE/'packages'
REPO='https://huggingface.co/Masterx/chatterbox-nano-ONNX/resolve/dd54e272a5706eebebcd781d69cfb47463441218/'
FILES={'LICENSE':1068,'NOTICE.md':396,'config.json':1234,'tokenizer.json':3562272,'tokenizer_config.json':414,
       'onnx/conditional_decoder_q4.onnx':2179022,'onnx/conditional_decoder_q4.onnx_data':246397384,
       'onnx/embed_tokens_q4.onnx':3197,'onnx/embed_tokens_q4.onnx_data':27964788,
       'onnx/language_model_q4.onnx':108402,'onnx/language_model_q4.onnx_data':83330000,
       'onnx/speech_encoder_q4.onnx':1105930,'onnx/speech_encoder_q4.onnx_data':130857924}
LOG=logging.getLogger('XI-Voices-Q4')

def install():
    BASE.mkdir(exist_ok=True)
    pending=[(name,size) for name,size in FILES.items() if not (MODEL/name).is_file() or (MODEL/name).stat().st_size!=size]
    marker=BASE/'packages-ready-v1'
    if not pending and marker.is_file():return
    print('One-time Q4 setup. Downloads about 500 MB of model data plus CPU runtime. No driver changes.')
    print('Destination:',BASE)
    if shutil.disk_usage(BASE).free<2*1024**3:raise RuntimeError('Need at least 2 GB free on addon drive for setup.')
    if input('Download missing files now? [y/N] ').strip().lower() not in ('y','yes'):raise SystemExit(0)
    if not marker.is_file():
        DEPS.mkdir(exist_ok=True)
        # Only new dependencies in a dedicated directory; never pip-install into the existing venv.
        env=os.environ.copy();env['PIP_CACHE_DIR']=str(BASE/'pip-cache');env['TEMP']=env['TMP']=str(BASE/'temp');(BASE/'temp').mkdir(exist_ok=True)
        subprocess.run([sys.executable,'-m','pip','install','--disable-pip-version-check','--target',str(DEPS),'--no-deps','--upgrade','onnxruntime==1.24.4','flatbuffers','protobuf','coloredlogs','humanfriendly'],env=env,check=True)
        testenv=env.copy();testenv['PYTHONPATH']=str(DEPS)
        subprocess.run([sys.executable,'-c','import onnxruntime as o; print(o.__version__,o.get_available_providers()); assert "CPUExecutionProvider" in o.get_available_providers()'],env=testenv,check=True)
        marker.write_text('ok',encoding='ascii')
    for name,size in pending:
        dest=MODEL/name;dest.parent.mkdir(parents=True,exist_ok=True);tmp=dest.with_suffix(dest.suffix+'.part')
        print(f'Downloading {name} ({size/1e6:.1f} MB)',flush=True)
        for attempt in range(3):
            try:
                req=urllib.request.Request(REPO+name,headers={'User-Agent':'XI-Voices-Q4/0.6'})
                with urllib.request.urlopen(req,timeout=90) as src,tmp.open('wb') as out:
                    count=0;next_log=20_000_000
                    while True:
                        data=src.read(1024*1024)
                        if not data:break
                        out.write(data);count+=len(data)
                        if count>=next_log:print(f'  {count/1e6:.0f}/{size/1e6:.0f} MB',flush=True);next_log+=20_000_000
                        if count>size:raise RuntimeError('Unexpected model size')
                if count!=size:raise RuntimeError(f'Expected {size} bytes, received {count}')
                os.replace(tmp,dest);break
            except Exception:
                if attempt==2:raise
                time.sleep(2)
    print('Q4 files ready.')

def boost_audio(samples, gain):
    """Playback-only gain with a continuous soft-knee peak limiter."""
    import numpy as np
    x=np.nan_to_num(np.asarray(samples,dtype=np.float32))*gain
    magnitude=np.abs(x)
    knee=.72; ceiling=.98
    limited=np.where(magnitude<=knee,magnitude,knee+(ceiling-knee)*np.tanh(np.maximum(magnitude-knee,0)/(ceiling-knee)))
    return np.copysign(limited,x).astype(np.float32)

class LoudPlayback:
    def __init__(self,gain):
        import winsound
        self.sound=winsound; self.gain=gain
        self.temp=tempfile.TemporaryDirectory(prefix='xiv-loud-')
        self.path=pathlib.Path(self.temp.name)/'play.wav'
    def play(self,path,synchronous=False):
        import soundfile as sf
        self.stop()
        samples,sr=sf.read(str(path),dtype='float32')
        sf.write(str(self.path),boost_audio(samples,self.gain),sr,subtype='PCM_16')
        flags=self.sound.SND_FILENAME|self.sound.SND_NODEFAULT
        if not synchronous:flags|=self.sound.SND_ASYNC
        self.sound.PlaySound(str(self.path),flags)
    def stop(self):self.sound.PlaySound(None,0)
    def close(self):self.stop();self.temp.cleanup()

def early_pieces(text,progressive):
    from voice_engine import dialogue_pieces
    text=text.strip()
    if not progressive or len(text)<38:return dialogue_pieces(text,progressive)
    # Prefer complete sentences, then natural clause breaks. Never cut a word,
    # force a token stop, or use a short maximum speech-token limit.
    options=[]
    for m in re.finditer(r'[.!?;,:]+(?=\s)',text):
        end=m.end()
        if end>78:break
        if end<16 or len(text)-end<16:continue
        fragment=text[:end]
        if fragment.endswith('.') and re.search(r'(?i:\b(?:Mr|Mrs|Ms|Dr|St|Jr|Sr|vs|etc|R\.K))\.$|\b[A-Z]\.$',fragment):continue
        # Do not separate a tiny greeting/name or decimal abbreviation.
        if len(fragment.split())<3:continue
        score=abs(end-34)+(0 if fragment[-1] in '.!?' else 8)
        options.append((score,end))
    if options:
        _,end=min(options)
        return [text[:end].strip()]+dialogue_pieces(text[end:].strip(),True)
    return dialogue_pieces(text,progressive)

class Q4Engine:
    def __init__(self,refs,threads=6,decoder_threads=None):
        import numpy as np, onnxruntime as ort, soundfile as sf
        from transformers import AutoTokenizer
        from scipy.signal import resample_poly
        import math
        self.np=np;self.sf=sf;self.resample=resample_poly;self.gcd=math.gcd;self.refs_dir=refs
        self.cache=ROOT/'cache-q4';self.cache.mkdir(exist_ok=True)
        self.old_cache=ROOT/'cache';self.speakers=collections.OrderedDict();self.sr=24000
        self.prepared_dir=BASE/'prepared-v1';self.prepared_dir.mkdir(exist_ok=True)
        # Limit PyTorch/Perth CPU parallelism separately from ONNX sessions.
        import torch
        torch.set_num_threads(threads)
        try:torch.set_num_interop_threads(1)
        except RuntimeError:pass
        self.tokenizer=AutoTokenizer.from_pretrained(str(MODEL),local_files_only=True,trust_remote_code=False)
        def session(name):
            opts=ort.SessionOptions();opts.intra_op_num_threads=(decoder_threads or threads) if name=='conditional_decoder' else threads;opts.inter_op_num_threads=1
            opts.execution_mode=ort.ExecutionMode.ORT_SEQUENTIAL
            # Bounded spinning reduces thread wake-up overhead during inference.
            # Keep the other two sessions parked to avoid idle CPU contention.
            active=name in ('language_model','conditional_decoder')
            opts.add_session_config_entry('session.intra_op.allow_spinning','1' if active else '0')
            if active:
                opts.add_session_config_entry('session.intra_op.spin_duration_us','1000')
                opts.add_session_config_entry('session.intra_op.spin_backoff_max','8')
            providers=['CPUExecutionProvider']
            if name=='conditional_decoder' and os.environ.get('XI_Q4_GPU')=='1' and 'CUDAExecutionProvider' in ort.get_available_providers():
                try:
                    sess=ort.InferenceSession(str(MODEL/'onnx'/(name+'_q4.onnx')),sess_options=opts,providers=['CUDAExecutionProvider','CPUExecutionProvider'])
                    LOG.info('Decoder providers: %s',sess.get_providers()); return sess
                except Exception: LOG.warning('GPU decoder unavailable; falling back to CPU',exc_info=True)
            return ort.InferenceSession(str(MODEL/'onnx'/(name+'_q4.onnx')),sess_options=opts,providers=providers)
        self.encoder=session('speech_encoder');self.embed=session('embed_tokens');self.lm=session('language_model');self.decoder=session('conditional_decoder')
        self.past_names=[f'past_key_values.{i}.{k}' for i in range(12) for k in ('key','value')]
        self.present_names=[f'present.{i}.{k}' for i in range(12) for k in ('key','value')]
        if not set(self.past_names).issubset({x.name for x in self.lm.get_inputs()}):raise RuntimeError('Unexpected Nano Q4 cache inputs')
        if not set(['logits']+self.present_names).issubset({x.name for x in self.lm.get_outputs()}):raise RuntimeError('Unexpected Nano Q4 cache outputs')
        self.rng=np.random.default_rng()
        self.token_embeddings=None
        # embed_tokens takes token IDs only. Precompute single-token lookups in
        # batches, validate equivalence against the original single-token path.
        # No precision or sampling changes. Fall back if graph shape differs.
        try:
            batches=[]
            for lo in range(0,6563,256):
                ids=np.arange(lo,min(lo+256,6563),dtype=np.int64)[None,:]
                out=self.embed.run(['inputs_embeds'],{'input_ids':ids})[0]
                if out.ndim!=3 or out.shape[:2]!=ids.shape:raise ValueError('Unexpected embedding shape')
                batches.append(out[0])
            table=np.ascontiguousarray(np.concatenate(batches,axis=0))
            for token in (0,1,129,4299,6561,6562):
                single=self.embed.run(['inputs_embeds'],{'input_ids':np.array([[token]],dtype=np.int64)})[0]
                if not np.array_equal(single,table[token][None,None,:]):raise ValueError('Embedding mismatch')
            self.token_embeddings=table
            LOG.info('Precomputed speech token embeddings: %.1f MiB',table.nbytes/1048576)
        except Exception:
            LOG.warning('Token lookup optimization unavailable; using original embedding path',exc_info=True)
        import perth
        self.watermark=perth.PerthImplicitWatermarker()
    def prepare(self,ref,digest):
        np=self.np
        if digest in self.speakers:self.speakers.move_to_end(digest);return self.speakers[digest]
        start=time.monotonic();file=self.prepared_dir/(digest+'.npz')
        if file.is_file():
            try:
                with np.load(file,allow_pickle=False) as data:
                    result=[data['a'+str(i)] for i in range(4)]
                if any(not x.size or not np.isfinite(x).all() for x in result):raise ValueError('Invalid cached features')
                self.remember(digest,result);os.utime(file,None)
                LOG.info('Prepared voice disk cache %.2fs',time.monotonic()-start);return result
            except Exception:
                LOG.warning('Unable to reuse prepared voice; rebuilding',exc_info=True)
        audio,sr=self.sf.read(str(ref),dtype='float32',always_2d=True)
        audio=audio.mean(axis=1)[:sr*10]
        if sr!=24000:
            div=self.gcd(sr,24000);audio=self.resample(audio,24000//div,sr//div)
        audio=np.ascontiguousarray(audio[None,:],dtype=np.float32)
        if not audio.size:raise ValueError('Empty reference audio')
        result=self.encoder.run(['audio_features','audio_tokens','speaker_embeddings','speaker_features'],{'audio_values':audio})
        self.remember(digest,result)
        try:
            tmp=file.with_suffix('.tmp.npz');np.savez(tmp,**{'a'+str(i):a for i,a in enumerate(result)});os.replace(tmp,file)
            # Keep bounded disk cache, with enough space for prepared voice features.
            entries=sorted(self.prepared_dir.glob('*.npz'),key=lambda p:p.stat().st_mtime,reverse=True)
            total=0
            for i,item in enumerate(entries):
                total+=item.stat().st_size
                if i>=256 or total>512*1024*1024:
                    if item!=file:item.unlink(missing_ok=True)
        except OSError:LOG.warning('Prepared voice disk cache unavailable',exc_info=True)
        LOG.info('Prepared new voice %.2fs',time.monotonic()-start)
        return result
    def remember(self,digest,result):
        self.speakers[digest]=result
        if len(self.speakers)>64:self.speakers.popitem(last=False)
    def synth(self,text,ref,digest,cancelled):
        from voice_engine import Superseded
        np=self.np
        if cancelled():raise Superseded()
        cond,prompt,speaker,features=self.prepare(ref,digest)
        # Nano export expects two GPT-2 end-of-text IDs as speech-start placeholders.
        ids=self.tokenizer.encode(text,add_special_tokens=False)+[50256,50256]
        emb=self.embed.run(['inputs_embeds'],{'input_ids':np.array([ids],dtype=np.int64)})[0]
        emb=np.concatenate([cond,emb],axis=1)
        past={name:np.zeros((1,12,0,64),dtype=np.float32) for name in self.past_names}
        length=emb.shape[1];position=np.arange(length,dtype=np.int64)[None,:];mask=np.ones((1,length),dtype=np.int64)
        tokens=[];ended=False
        start=time.monotonic()
        for _ in range(min(1024,1024-length)):
            if cancelled():raise Superseded()
            logits,*present=self.lm.run(['logits']+self.present_names,dict(inputs_embeds=emb,attention_mask=mask,position_ids=position,**past))
            scores=logits[0,-1].astype(np.float64).copy()
            # Repetition penalty; retain the original Nano sampling style.
            for t in set([6561]+tokens):scores[t]=scores[t]*1.2 if scores[t]<0 else scores[t]/1.2
            scores[6561]=-np.inf
            scores=scores/0.8
            # Partial sort gives the same top-k set (apart from exact ties).
            k=min(1000,scores.size)
            top=np.argpartition(scores,-k)[-k:]
            top=top[np.argsort(scores[top])[::-1]]
            p=np.exp(scores[top]-scores[top[0]]);p/=p.sum()
            keep=np.searchsorted(np.cumsum(p),.95)+1;top=top[:keep];p=p[:keep];p/=p.sum()
            token=int(self.rng.choice(top,p=p))
            if token==6562:ended=True;break
            tokens.append(token)
            past=dict(zip(self.past_names,present));length+=1
            mask=np.ones((1,length),dtype=np.int64);position=np.array([[length-1]],dtype=np.int64)
            if self.token_embeddings is not None and 0<=token<len(self.token_embeddings):
                emb=self.token_embeddings[token][None,None,:]
            else:
                emb=self.embed.run(['inputs_embeds'],{'input_ids':np.array([[token]],dtype=np.int64)})[0]
        if not ended or not tokens:raise RuntimeError('Incomplete Q4 token generation; not caching truncated speech')
        LOG.info('Q4 tokens: %d in %.2fs',len(tokens),time.monotonic()-start)
        if cancelled():raise Superseded()
        seq=np.concatenate([prompt.astype(np.int64),np.array([tokens+[4299]*3],dtype=np.int64)],axis=1)
        started=time.monotonic()
        # ORT termination is cooperative; a kernel may finish before cancellation.
        import threading, onnxruntime as ort
        options=ort.RunOptions(); done=threading.Event()
        def watch():
            while not done.wait(.025):
                if cancelled():
                    options.terminate=True
                    return
        watcher=threading.Thread(target=watch,daemon=True); watcher.start()
        try:
            wav=self.decoder.run(['waveform'],dict(speech_tokens=seq,speaker_embeddings=speaker,speaker_features=features),run_options=options)[0].reshape(-1)
        except Exception:
            if cancelled(): raise Superseded()
            raise
        finally:
            done.set(); watcher.join()
        LOG.info('Q4 waveform decoder %.2fs',time.monotonic()-started)
        if cancelled():raise Superseded()
        if not wav.size or not np.isfinite(wav).all():raise RuntimeError('Invalid Q4 waveform')
        started=time.monotonic()
        wav=np.asarray(self.watermark.apply_watermark(wav,sample_rate=self.sr),dtype=np.float32).reshape(-1)
        LOG.info('Q4 watermark %.2fs',time.monotonic()-started)
        if not wav.size or not np.isfinite(wav).all():raise RuntimeError('Invalid watermarked waveform')
        return wav
    def library_audio(self,keys):
        # Only accept exact voice + text matches from the existing local precache.
        library=pathlib.Path(os.environ.get('XI_VOICE_LIBRARY') or pathlib.Path.home()/'XI-Reimagined'/'Voices')/'audio'
        for key in keys:
            source=library/key[:2]/(key+'.ogg')
            try:
                if not source.is_file():continue
                audio,sr=self.sf.read(str(source),dtype='float32')
                if sr==self.sr and audio.ndim==1 and audio.size and self.np.isfinite(audio).all():
                    return audio
            except Exception:
                LOG.warning('Voice library read failed; using Q4 synthesis',exc_info=True)
        return None

    def cached_path(self,text,voice):
        ref=self.refs_dir/(voice+'.wav'); digest=hashlib.sha256(ref.read_bytes()).hexdigest()
        for folder,prefix in ((self.old_cache,'nano-v1'),(self.cache,'nano-q4-v1')):
            path=folder/(hashlib.sha256((prefix+'|'+digest+'|'+text).encode()).hexdigest()+'.wav')
            if path.is_file(): return path
        return None

    def generate(self,text,voice,cancelled=lambda:False,emit=None,force=False):
        from voice_engine import dialogue_pieces,Superseded
        ref=self.refs_dir/(voice+'.wav');digest=hashlib.sha256(ref.read_bytes()).hexdigest()
        key=lambda prefix:hashlib.sha256((prefix+'|'+digest+'|'+text).encode()).hexdigest()+'.wav'
        path=self.cache/key('nano-q4-v1');old=self.old_cache/key('nano-v1')
        if not force:
            for candidate in (old,path):
                if candidate.is_file():
                    os.utime(candidate,None);LOG.info('Audio cache hit');return candidate
            audio=self.library_audio((path.stem,old.stem))
            if audio is not None:
                if cancelled():raise Superseded()
                tmp=path.with_suffix('.library.tmp')
                try:
                    self.sf.write(str(tmp),audio,self.sr,format='WAV',subtype='PCM_16')
                    os.replace(tmp,path)
                    LOG.info('Precache library hit')
                    return path
                except OSError:
                    LOG.warning('Library WAV could not be saved',exc_info=True)
                finally:
                    try:tmp.unlink(missing_ok=True)
                    except OSError:pass
        chunks=[];pieces=early_pieces(text,emit is not None)
        for piece in pieces:
            if cancelled():raise Superseded()
            start=time.monotonic();partkey=hashlib.sha256(('nano-q4-v1|'+digest+'|'+piece).encode()).hexdigest()+'.wav'
            part=self.cache/partkey
            if not force and part!=path and part.is_file():
                wav,sr=self.sf.read(str(part),dtype='float32');wav=wav.reshape(-1)
                if sr!=self.sr:raise RuntimeError('Unexpected cached segment sample rate')
                os.utime(part,None)
            else:
                wav=self.library_audio((part.stem,)) if not force and part!=path else None
                if wav is None:wav=self.synth(piece,ref,digest,cancelled)
                else:LOG.info('Precache segment hit')
                if part!=path and not cancelled():
                    tmp=part.with_suffix('.tmp.wav');self.sf.write(str(tmp),wav,self.sr,subtype='PCM_16');os.replace(tmp,part)
            chunks.append(wav)
            LOG.info('Q4 generated %d chars in %.2fs (%.2fs audio)',len(piece),time.monotonic()-start,len(wav)/self.sr)
            if emit and len(pieces)>1 and not cancelled():emit(wav,self.sr)
        if cancelled():raise Superseded()
        tmp=path.with_suffix('.tmp.wav');self.sf.write(str(tmp),self.np.concatenate(chunks),self.sr,subtype='PCM_16');os.replace(tmp,path)
        return path

def main():
    p=argparse.ArgumentParser();p.add_argument('--assets',type=pathlib.Path,required=True);p.add_argument('--threads',type=int,default=6);p.add_argument('--preview',action='store_true');p.add_argument('--gain',type=float,default=4.0);p.add_argument('--decoder-threads',type=int,default=6);a=p.parse_args()
    if not 0.25<=a.gain<=4: p.error('--gain must be between 0.25 and 4')
    assets=a.assets.resolve()
    if not (assets/'available.json').is_file():raise RuntimeError('Original Nano reference catalog missing. No setup performed.')
    if not (ROOT/'voice_engine.py').is_file():raise RuntimeError('Existing XI Voices engine missing. Install over your current xivoices folder.')
    import winsound
    with socket.socket(socket.AF_INET,socket.SOCK_DGRAM) as sock:
        sock.bind(('127.0.0.1',49154));sock.settimeout(.5)
        install();sys.path.insert(0,str(DEPS))
        gpu_deps=BASE/'packages-gpu'
        if os.environ.get('XI_Q4_GPU')=='1' and gpu_deps.is_dir(): sys.path.insert(0,str(gpu_deps))
        import voice_engine as base
        logging.basicConfig(level=logging.INFO,format='%(asctime)s %(message)s',handlers=[logging.StreamHandler(),logging.FileHandler(ROOT/'q4.log',encoding='utf-8')])
        refs=[r for r in base.read_json(assets/'available.json',[]) if (assets/'references'/(r['id']+'.wav')).is_file()]
        if not refs:raise RuntimeError('No existing reference voices found.')
        engine=Q4Engine(assets/'references',max(1,min(a.threads,12)),max(1,min(a.decoder_threads,8)))
        player=LoudPlayback(a.gain)
        LOG.info('Playback gain %.2fx (soft peak limiting); decoder threads %d',a.gain,a.decoder_threads)
        hints,races=base.load_cast_hints(assets);casting=base.Casting(refs,hints=hints,races=races)
        approved=BASE/'preview-approved-v1'
        if a.preview or not approved.is_file():
            texts=['Welcome, adventurer! It is good to see you again.','Wait! You cannot go out there alone. Take this with you, and come back safely.']
            voices=[casting.choose('Narrator',0),next((r['id'] for r in refs if r['gender']=='female'),refs[0]['id'])]
            for text,voice in zip(texts,voices):
                print('Preview:',text,flush=True);start=time.monotonic();path=engine.generate(text,voice,force=True)
                with wave.open(str(path),'rb') as w:duration=w.getnframes()/w.getframerate()
                print(f'Generation {time.monotonic()-start:.2f}s; audio {duration:.2f}s',flush=True)
                player.play(path,synchronous=True)
            if input('Both lines complete and natural enough? [y/N] ').strip().lower() not in ('y','yes'):
                print('Q4 not enabled. Existing FAST launcher remains available.');player.close();return
            approved.write_text('ok',encoding='ascii')
            if a.preview:player.close();return
        print('READY - Q4 Nano CPU LATENCY MODE. In game, type /xiv backend nano then /xiv test.',flush=True)
        try:base.Service(engine,casting,player.play,player.stop,sock).run()
        finally:player.close()
if __name__=='__main__':main()
