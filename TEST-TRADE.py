"""Optional experimental XIRML trade counts. Run only after the regular Aether setup."""
import argparse
import copy
import datetime
import hashlib
import json
from pathlib import Path
import runpy
import tempfile

ROOT = Path(__file__).resolve().parent
installer = runpy.run_path(str(ROOT / 'INSTALL-AETHER.py'))
digest = installer['digest']
PATCH = installer['PATCH']
SOURCE = '9a3a4546ed48e99e65e5755df50694c2c2d47d994ca3bdd9aa46a77a343318b4'
TARGET = '5ae3a2f2d19f6998a91683b6b9ab63073c91e222f184f28843afdab6567152b5'


def correct_counts(contract):
    if digest(contract) != SOURCE:
        raise ValueError('Expected the standard Aether contract. Unknown or alternate contract left alone.')
    ref = json.loads((ROOT / 'compatibility/xirml/experimental-handover-count-fields.json').read_text(encoding='utf-8'))
    if ref['dat'] != PATCH['dat'] or ref['screen'] != 'handover':
        raise ValueError('Unexpected trade reference.')
    result = copy.deepcopy(contract)
    screen = next(s for s in result['screens'] if s['id'] == 'handover')
    slots = {s['button']: s for s in screen['slots']}
    for item in ref['fields']:
        fields = slots[item['button']]['fields']
        index = next(i for i, field in enumerate(fields) if field['role'] == 'count')
        fields[index] = item['count_field']
    if digest(result) != TARGET:
        raise ValueError('Unexpected trade result. No changes made.')
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--ashita', required=True, type=Path)
    parser.add_argument('--dat', type=Path)
    parser.add_argument('--apply', action='store_true')
    args = parser.parse_args()
    root = args.ashita.resolve()
    dat = args.dat or root.parent / 'Game/SquareEnix/FINAL FANTASY XI/ROM/119/51.DAT'
    raw = dat.read_bytes()
    if len(raw) != PATCH['dat']['bytes'] or hashlib.sha256(raw).hexdigest() != PATCH['dat']['sha256']:
        raise ValueError('This experiment only supports the original Forever DAT.')
    rel = 'config/xirml/data/contracts/en-US.json'
    path = root / rel
    if path.resolve() != path:
        raise ValueError('Expected a local contract inside Ashita.')
    original = path.read_bytes()
    contract = json.loads(original.decode('utf-8-sig'))
    if digest(contract) == TARGET:
        print('Trade experiment already applied. No changes made.')
        return
    result = correct_counts(contract)
    if not args.apply:
        print('Check passed. No changes made. Close FFXI and Ashita before using --apply.')
        return
    backup = root.parent / ('XI-Trade-backup-' + datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f'))
    backup.mkdir()
    saved = backup / rel
    saved.parent.mkdir(parents=True)
    saved.write_bytes(original)
    (backup / 'manifest.json').write_text(json.dumps([{'path': rel, 'existed': True}]), encoding='utf-8')
    print('Backup:', backup)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        pending = Path(tmp.name)
        tmp.write((json.dumps(result, ensure_ascii=False, indent=2) + '\n').encode('utf-8'))
    try:
        if saved.read_bytes() != original or path.read_bytes() != original:
            raise ValueError('Backup mismatch or contract changed. Stopping.')
        pending.replace(path)
    finally:
        pending.unlink(missing_ok=True)
    print('Experimental trade counts applied. Keep the backup for RESTORE-AETHER.py.')


if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError, KeyError, StopIteration) as error:
        raise SystemExit(f'ERROR: {error}')
