"""Apply only the XI controller edits to a matching local copy of XIFEdit."""
import argparse
import datetime
import hashlib
import json
import pathlib
import shutil
import sys

def hash_text(s):
    return hashlib.sha256(s.encode()).hexdigest()

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('ashita', nargs='?')
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    root = pathlib.Path(args.ashita or input('Ashita folder containing addons: ').strip().strip('"')).resolve()
    p = root / 'addons/xifedit/xifedit.lua'
    if p.resolve() != p or not p.is_file():
        raise ValueError('Expected original XIFEdit 2.0.10 at ' + str(p))
    if not (root/'addons/aether/xi_focus.lua').is_file():
        raise ValueError('Install the current Aether package first')
    before, after, edits = json.loads(pathlib.Path(__file__).with_name('changes.json').read_text())
    source = p.read_text(encoding='utf-8-sig')
    if hash_text(source) == after:
        print('Already installed.')
        return
    if hash_text(source) != before:
        raise ValueError('Unrecognized editor. Keep your existing files.')
    lines = source.splitlines(True)
    for start, end, replacement in reversed(edits):
        lines[start:end] = [replacement]
    output = ''.join(lines)
    if hash_text(output) != after:
        raise ValueError('Patch verification failed.')
    if args.check:
        print('Files match. No changes made.')
        return
    backup = root/'xi-progression-backups'/datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
    backup.mkdir(parents=True)
    shutil.copy2(p, backup/p.name)
    print('Original saved in', backup)
    temp = backup/'patched.tmp'
    temp.write_bytes(output.encode())
    temp.replace(p)
    print('Installed. Load xifedit in your own local Forever world.')

if __name__ == '__main__':
    try:
        main()
    except Exception as exc:
        print('Stopped:', exc)
        sys.exit(1)
