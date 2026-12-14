"""XI Voices Precache 0.1.0 - shared Q4 model, compressed permanent audio.
Additive companion; original scripts and WAV files remain untouched.
"""
import argparse, collections, hashlib, logging, os, pathlib, shutil, socket, sqlite3, sys, tempfile, threading, time, traceback
ROOT=pathlib.Path(__file__).resolve().parent
LOG=logging.getLogger('XI-Precache')

class Vault:
    def __init__(self,root,sf,limit_gb,reserve_gb):
        self.root=root;self.sf=sf;self.limit=int(limit_gb*10**9);self.reserve=int(reserve_gb*10**9)
        self.audio=root/'audio';self.audio.mkdir(parents=True,exist_ok=True)
        self.temp=root/'temp';self.temp.mkdir(exist_ok=True)
        self.size=sum(p.stat().st_size for p in self.audio.glob('*/*.ogg') if p.is_file())
        if not sf.check_format('OGG','VORBIS'):raise RuntimeError('This soundfile installation lacks Ogg Vorbis support; original launcher remains available.')
    def path(self,key):return self.audio/key[:2]/(key+'.ogg')
    def lookup(self,key):
        p=self.path(key)
        if p.is_file():
            try:
                i=self.sf.info(str(p))
                if i.frames>0 and i.samplerate==24000 and i.channels==1:return p
            except Exception:LOG.warning('Invalid compressed cache entry: %s',p)
        return None
    def room(self,extra=0):return self.size+extra<self.limit and shutil.disk_usage(self.root).free-extra>self.reserve
    def put(self,key,audio,sr):
        if sr!=24000 or not len(audio):raise ValueError('Invalid sample rate or empty audio')
        existing=self.lookup(key)
        if existing:return existing
        if not self.room(1_000_000):return None
        p=self.path(key);p.parent.mkdir(exist_ok=True)
        fd,fn=tempfile.mkstemp(prefix=key+'.',suffix='.part',dir=p.parent);os.close(fd);tmp=pathlib.Path(fn)
        try:
            self.sf.write(str(tmp),audio,sr,format='OGG',subtype='VORBIS')
            i=self.sf.info(str(tmp))
            if i.frames!=len(audio) or i.samplerate!=sr or i.channels!=1:raise RuntimeError('Compressed audio validation failed')
            size=tmp.stat().st_size
            if not self.room(size):return None
            old=p.stat().st_size if p.exists() else 0
            os.replace(tmp,p);self.size+=size-old;return p
        finally:tmp.unlink(missing_ok=True)
    def migrate(self,p):
        if not self.room(1_000_000):return False
        if self.lookup(p.stem):return True
        a,sr=self.sf.read(str(p),dtype='float32')
        return self.put(p.stem,a,sr) is not None

def keys(digest,text):
    return tuple(hashlib.sha256((prefix+'|'+digest+'|'+text).encode()).hexdigest() for prefix in ('nano-v1','nano-q4-v1'))

def engine_class(q4,base):
    class CompressedEngine(q4.Q4Engine):
        def __init__(self,refs,threads,decoder,vault):
            super().__init__(refs,threads,decoder);self.vault=vault;self.digests={}
        def ref_digest(self,voice):
            ref=self.refs_dir/(voice+'.wav');st=ref.stat();tag=(st.st_size,st.st_mtime_ns)
            cached=self.digests.get(voice)
            if not cached or cached[0]!=tag:
                cached=(tag,hashlib.sha256(ref.read_bytes()).hexdigest());self.digests[voice]=cached
            return ref,cached[1]
        def find(self,digest,text):
            old,new=keys(digest,text)
            # Preserve the original engine's legacy-cache preference.
            for key,folder in ((old,self.old_cache),(new,self.cache)):
                p=self.vault.lookup(key)
                if p:return p
                p=folder/(key+'.wav')
                if p.is_file():
                    try:
                        info=self.sf.info(str(p))
                        if info.frames and info.samplerate==self.sr and info.channels==1:return p
                    except Exception:LOG.warning('Ignoring invalid WAV %s',p)
            return None
        def generate(self,text,voice,cancelled=lambda:False,emit=None,background=False):
            ref,digest=self.ref_digest(voice);old,key=keys(digest,text)
            if cancelled():raise base.Superseded()
            hit=self.find(digest,text)
            if hit:
                if background and hit.suffix.lower()=='.wav':self.vault.migrate(hit)
                LOG.info('Audio cache hit (%s)',hit.suffix);return hit
            if background and not self.vault.room(1_000_000):raise base.Superseded()
            chunks=[];pieces=q4.early_pieces(text,True)
            for piece in pieces:
                if cancelled():raise base.Superseded()
                part=self.find(digest,piece) if piece!=text else None
                if part:
                    a,sr=self.sf.read(str(part),dtype='float32');a=a.reshape(-1)
                else:
                    a=self.synth(piece,ref,digest,cancelled)
                    if piece!=text and not cancelled():
                        try:self.vault.put(keys(digest,piece)[1],a,self.sr)
                        except OSError:
                            if background:raise
                            LOG.warning("Could not cache segment; live playback continues")
                chunks.append(a)
                if emit and len(pieces)>1 and not cancelled():emit(a,self.sr)
            if cancelled():raise base.Superseded()
            audio=self.np.concatenate(chunks)
            try:p=self.vault.put(key,audio,self.sr)
            except OSError:
                LOG.exception('Compressed write failed');p=None
            if p:return p
            if background:raise base.Superseded()
            # At capacity live speech still works using an ephemeral WAV on E:.
            fd,fn=tempfile.mkstemp(prefix='live-',suffix='.wav',dir=self.vault.temp);os.close(fd);p=pathlib.Path(fn)
            try:self.sf.write(str(p),audio,self.sr,subtype='PCM_16');return p
            except Exception:p.unlink(missing_ok=True);raise
    return CompressedEngine

def service_class(base,dat):
    class PrecacheService(base.Service):
        def __init__(self,engine,casting,play,stop,sock,db,vault,idle_gap,live_only):
            super().__init__(engine,casting,play,stop,sock)
            self.db=db;self.vault=vault;self.idle_gap=idle_gap;self.live_only=live_only
            self.last_live=time.monotonic();self.playing_until=0;self.next_batch=0;self.last_report=0
            self.migrate_paths=iter(p for folder in (engine.old_cache,engine.cache) for p in folder.glob('*.wav') if len(p.stem)==64 and all(c in '0123456789abcdef' for c in p.stem))
            self.migration_done=False
        def handle(self,data,addr):
            msg=base.parse_frame(data)
            if msg and msg[0] in ('speak','stop'):
                with self.cv:self.last_live=time.monotonic()
            super().handle(data,addr)
        def playback(self):
            # Same playback semantics, but explicitly track the playing interval.
            while True:
                with self.cv:
                    self.cv.wait_for(lambda:self.audio or not self.running)
                    if not self.running:return
                    gen,p,duration,temporary=self.audio.popleft()
                    try:
                        if gen==self.gen:
                            self.play(p);self.playing_until=time.monotonic()+duration+.12
                            LOG.info('Playback started: %.2fs audio',duration)
                            self.cv.wait_for(lambda:gen!=self.gen or not self.running,timeout=duration+.12)
                            if gen==self.gen:self.stop()
                    except Exception:LOG.exception('Playback failed; game unaffected')
                    finally:self.playing_until=0;self.discard(p,temporary);self.cv.notify_all()
        def batch_allowed(self):
            return (self.running and not self.live_only and not self.pending and not self.audio and not self.playing_until
                    and time.monotonic()-self.last_live>=self.idle_gap and not (self.vault.root/'pause.flag').exists())
        def cancelled_batch(self,g):
            with self.cv:return not self.batch_allowed() or self.gen!=g
        def priority(self,low):
            if os.name=='nt':
                try:
                    import ctypes
                    k=ctypes.windll.kernel32;k.GetCurrentThread.restype=ctypes.c_void_p
                    k.SetThreadPriority.argtypes=[ctypes.c_void_p,ctypes.c_int];k.SetThreadPriority(k.GetCurrentThread(),-1 if low else 0)
                except Exception:pass
        def status(self,c):
            now=time.monotonic()
            if now-self.last_report<15:return
            self.last_report=now
            counts=dict(c.execute('SELECT state,count(*) FROM queue GROUP BY state'))
            state='paused' if (self.vault.root/'pause.flag').exists() or self.live_only else 'storage limit' if not self.vault.room(1_000_000) else 'ready / live priority'
            LOG.info('PRECACHE | %s | %d/%d complete | %d failed | %.3f GB compressed | %s',state,counts.get('done',0),sum(counts.values()),counts.get('failed',0),self.vault.size/1e9,self.vault.root)
        def live(self,c,task):
            gen,name,words,received=task;emitted=False;p=None
            def cancelled():
                with self.cv:return not self.running or gen!=self.gen
            def emit(samples,sr):
                nonlocal emitted
                if cancelled():return
                self.seq+=1;part=pathlib.Path(self.tempdir.name)/f'{self.seq}.wav'
                self.engine.sf.write(str(part),samples,sr,subtype='PCM_16')
                if self.queue_audio(gen,part,len(samples)/sr,True):
                    if not emitted:LOG.info('First audio ready %.2fs',time.monotonic()-received)
                    emitted=True
            try:
                voice=self.casting.choose(name,0);LOG.info('LIVE %s -> %s',name,voice)
                p=self.engine.generate(words,voice,cancelled,emit)
                temp=p.parent==self.vault.temp and p.name.startswith('live-')
                if not emitted and not cancelled():
                    info=self.engine.sf.info(str(p))
                    self.queue_audio(gen,p,info.duration,temp);p=None if temp else p
                    LOG.info('First audio ready %.2fs',time.monotonic()-received)
                if not temp:
                    c.execute('UPDATE queue SET state="done",error=NULL WHERE speaker=? AND words=?',(name,words));c.commit()
            except base.Superseded:LOG.info('Skipped obsolete dialogue')
            except Exception:LOG.exception('Live speech failed; game unaffected')
            finally:
                if p and p.parent==self.vault.temp and p.name.startswith('live-'):p.unlink(missing_ok=True)
                with self.cv:self.last_live=time.monotonic()
        def worker(self):
            c=dat.connect(self.db)
            try:
                while self.running:
                    with self.cv:
                        task=self.pending;self.pending=None
                        can=self.batch_allowed() and time.monotonic()>=self.next_batch
                        g=self.gen
                    if task is not None:
                        self.priority(False);self.live(c,task);continue
                    self.status(c)
                    if not can or not self.vault.room(1_000_000):
                        with self.cv:self.cv.wait(timeout=.2)
                        continue
                    self.priority(True)
                    if not self.migration_done:
                        p=next(self.migrate_paths,None)
                        if p is None:self.migration_done=True
                        else:
                            try:self.vault.migrate(p)
                            except Exception:LOG.warning('Could not copy old WAV %s',p.name,exc_info=True)
                            self.next_batch=time.monotonic()+.10;continue
                    row=c.execute('SELECT id,speaker,words FROM queue WHERE state="pending" ORDER BY id LIMIT 1').fetchone()
                    if not row:
                        with self.cv:self.cv.wait(timeout=1)
                        continue
                    ident,name,words=row
                    try:
                        voice=self.casting.choose(name,0)
                        self.engine.generate(words,voice,lambda:self.cancelled_batch(g),background=True)
                        c.execute('UPDATE queue SET state="done",error=NULL WHERE id=?',(ident,));c.commit()
                        LOG.info('Cached #%d (%s) | %.3f GB',ident,name,self.vault.size/1e9)
                    except base.Superseded:pass # Pending row is automatically retried.
                    except Exception as ex:
                        c.execute('UPDATE queue SET state="failed",error=? WHERE id=?',(str(ex)[:500],ident));c.commit();LOG.warning('Skipped #%d: %s',ident,ex)
                    self.next_batch=time.monotonic()+.75
            finally:c.close()
    return PrecacheService

def main():
    p=argparse.ArgumentParser();p.add_argument('--assets',type=pathlib.Path,required=True);p.add_argument('--game-root',type=pathlib.Path,default=ROOT.parent.parent.parent);p.add_argument('--library',type=pathlib.Path,default=pathlib.Path(os.environ.get('LOCALAPPDATA',str(pathlib.Path.home())))/'XI-Reimagined'/'Voices');p.add_argument('--threads',type=int,default=6);p.add_argument('--decoder-threads',type=int,default=8);p.add_argument('--gain',type=float,default=4);p.add_argument('--limit-gb',type=float,default=10);p.add_argument('--reserve-gb',type=float,default=10);p.add_argument('--idle-gap',type=float,default=3);p.add_argument('--scan-only',action='store_true');p.add_argument('--live-only',action='store_true');p.add_argument('--retry-failed',action='store_true');a=p.parse_args()
    lib=a.library.resolve()
    if not lib.anchor or not pathlib.Path(lib.anchor).is_dir():raise RuntimeError('Library drive unavailable. Choose an existing drive.')
    lib.mkdir(parents=True,exist_ok=True);(lib/'temp').mkdir(exist_ok=True);folder=lib/'imports';folder.mkdir(exist_ok=True)
    os.environ['TEMP']=os.environ['TMP']=os.environ['TMPDIR']=str(lib/'temp');tempfile.tempdir=str(lib/'temp')
    from logging.handlers import RotatingFileHandler
    logging.basicConfig(level=logging.INFO,format='%(asctime)s %(message)s',handlers=[logging.StreamHandler(),RotatingFileHandler(lib/'precache.log',maxBytes=4*1024**2,backupCount=2,encoding='utf-8')])
    import xi_precache_dat as dat, voice_engine as base
    db=lib/'queue.sqlite3';c=dat.connect(db)
    if a.retry_failed:c.execute('UPDATE queue SET state="pending",error=NULL WHERE state="failed"');c.commit()
    c.close()
    game=dat.find_game(a.game_root)
    if a.scan_only:dat.scan(game,db,folder,base);return
    import nano_q4_latency as q4
    assets=a.assets.resolve()
    if not (q4.BASE/'preview-approved-v1').is_file() or not (assets/'available.json').is_file():raise RuntimeError('Existing approved Q4 setup missing; run your existing launcher first.')
    if not (q4.BASE/'packages-ready-v1').is_file() or any(not (q4.MODEL/n).is_file() or (q4.MODEL/n).stat().st_size!=s for n,s in q4.FILES.items()):raise RuntimeError('Q4 installation is incomplete. No downloads attempted.')
    # Reserve the original port before loading the model; no second companion.
    with socket.socket(socket.AF_INET,socket.SOCK_DGRAM) as sock:
        try:
            if hasattr(socket,'SO_EXCLUSIVEADDRUSE'):sock.setsockopt(socket.SOL_SOCKET,socket.SO_EXCLUSIVEADDRUSE,1)
            sock.bind(('127.0.0.1',49154))
        except OSError:raise RuntimeError('Close your old XI Voices window before starting Precache.')
        sock.settimeout(.5);sys.path.insert(0,str(q4.DEPS))
        import soundfile as sf
        vault=Vault(lib,sf,a.limit_gb,a.reserve_gb)
        refs=[r for r in base.read_json(assets/'available.json',[]) if (assets/'references'/(r['id']+'.wav')).is_file()]
        if not refs:raise RuntimeError('Reference voice catalog not found.')
        hints,races=base.load_cast_hints(assets);casting=base.Casting(refs,hints=hints,races=races)
        engine=engine_class(q4,base)(assets/'references',max(1,min(a.threads,12)),max(1,min(a.decoder_threads,8)),vault)
        player=q4.LoudPlayback(a.gain)
        service=service_class(base,dat)(engine,casting,player.play,player.stop,sock,db,vault,max(1,a.idle_gap),a.live_only)
        stop_scan=threading.Event()
        def scan():
            try:dat.scan(game,db,folder,base,stop_scan.is_set)
            except Exception:LOG.exception('DAT scan failed; live voices remain available')
        if not a.live_only:threading.Thread(target=scan,daemon=True).start()
        LOG.info('READY - Q4 compressed live voices + optional precache | /xiv backend nano | /xiv test')
        LOG.info('Library %s | pause/resume using included CMD files | Ctrl+C to close safely',lib)
        try:service.run()
        finally:stop_scan.set();player.close()

if __name__=='__main__':
    try:main()
    except KeyboardInterrupt:pass
    except Exception as exc:print('\nXI Precache could not start:',exc,flush=True);traceback.print_exc();sys.exit(1)
