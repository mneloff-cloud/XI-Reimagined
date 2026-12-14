"""Download attributed reference audio only; no game patches or old model download."""
import pathlib, argparse, shutil
import reference_setup as source
p=argparse.ArgumentParser(); p.add_argument('--assets',required=True,type=pathlib.Path); a=p.parse_args()
a.assets.mkdir(parents=True,exist_ok=True)
source.ROOT=a.assets.resolve()
original=pathlib.Path(__file__).with_name('references.json'); target=source.ROOT/'references.json'
if not target.exists(): shutil.copy2(original,target)
if not source.prepare_references(): raise SystemExit('No usable references; check downloads and rerun.')
