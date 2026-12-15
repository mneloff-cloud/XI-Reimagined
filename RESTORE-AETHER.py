"""Restore files recorded by INSTALL-AETHER.py. Close the game first."""
import argparse,json,pathlib,shutil
p=argparse.ArgumentParser(description=__doc__);p.add_argument('--ashita',required=True,type=pathlib.Path);p.add_argument('--backup',required=True,type=pathlib.Path);p.add_argument('--apply',action='store_true');a=p.parse_args();root=a.ashita.resolve();backup=a.backup.resolve()
manifest=json.loads((backup/'manifest.json').read_text(encoding='utf-8'))
for row in manifest:
    rel=pathlib.Path(row['path']); dest=(root/rel).resolve()
    if rel.is_absolute() or not dest.is_relative_to(root):raise ValueError('Invalid backup path')
    if row['existed'] and not (backup/rel).is_file():raise ValueError('Missing backup: '+str(rel))
for row in manifest:
    rel=pathlib.Path(row['path']);dest=root/rel;print(('Restore ' if row['existed'] else 'Remove new file ')+str(dest))
    if a.apply:
        if row['existed']:dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(backup/rel,dest)
        elif dest.is_file():dest.unlink()
print('Restored.' if a.apply else 'Check only; rerun with --apply after closing FFXI.')
