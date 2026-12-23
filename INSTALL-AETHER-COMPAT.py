"""Compatibility companion for XI: Reimagined's existing INSTALL-AETHER.py.
Place alongside the original installer in the extracted release. Check-only by default.
"""
import argparse
import copy
import hashlib
import importlib.util
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parent
ORIGINAL = 'df44e6c084723258fd8dc952f6289b39b6b6a39285f2ac1ad4f6d968569e523b'
ALTERNATE = '2bfefb950832b786c00a2a1cae94d478ba0a0fe049949a6f1cca8f991a3203ee'
DAT = dict(path='ROM/119/51.DAT', sha256=ALTERNATE, fnv1a64='abc9ca48ad06c063', bytes=4283184)
BASE_SOURCES = {
    '494eb3ac700ffbe5550ec8857373f7a6864b1f931a064a24d2dc4258b848d209',
    '0a76f899a7c2b3416aa98d5070d31e8dec67d2bcf6218568fea05f329bddab17',
    '9a3a4546ed48e99e65e5755df50694c2c2d47d994ca3bdd9aa46a77a343318b4',
}
DOCS = {'menuwind': 'aether-main.rml', 'playermo': 'aether-action.rml', 'socialme': 'aether-main.rml'}
ABSENT = {'fp_info', 'fp_cat', 'fp_cat2'}

def digest(d):
    return hashlib.sha256(json.dumps(d, sort_keys=True, separators=(',', ':'), ensure_ascii=False).encode()).hexdigest()

# Computed independently against the recovered stock contract.
TARGET = '577c16c8c7bc40bb8c382c68373dfdc456a1770dc82d08aea67638ee185b3af9'

def alternate_contract(d):
    if digest(d) == TARGET:
        return copy.deepcopy(d)
    if digest(d) not in BASE_SOURCES:
        raise ValueError('Unrecognized XIRML contract revision. No files changed.')
    d = copy.deepcopy(d)
    d['provenance']['dat'] = DAT.copy()
    screens = {s['id']: s for s in d['screens']}
    s = screens['statcom2']
    assert [c['button'] for c in s['controls']] == list(range(15))
    assert s['controls'][0]['shapes'][0] == {'library': 'menu    comwin  ', 'index': 12}
    s['controls'][0]['shapes'][0]['index'] = 11
    s['controls'].pop(13)
    s['controls'][-1]['button'] = 13
    s['slots'] = [c for c in s['slots'] if c['button'] != 13]
    d['screens'] = [s for s in d['screens'] if s['id'] not in ABSENT]
    for name, doc in DOCS.items():
        screens[name]['document'] = doc
    if digest(d) != TARGET:
        raise ValueError('Generated contract does not match the independently calculated target. No files changed.')
    return d

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--ashita', type=Path, required=True)
    ap.add_argument('--dat', type=Path)
    ap.add_argument('--apply', action='store_true')
    a = ap.parse_args()
    root = a.ashita.resolve()
    dat = (a.dat or root.parent / 'Game/SquareEnix/FINAL FANTASY XI/ROM/119/51.DAT').resolve()
    raw = dat.read_bytes()
    actual = hashlib.sha256(raw).hexdigest()
    if (actual, len(raw)) not in {('3c3f0503e5e5b3b43c111514052b8975822c292108f5e928afc3db6c68d2bcae', 4315296), ('c823ebd2ff1cb0278a65041be9053f326ed45ff6d5d4be11c5c11a744e1ae6e4', 4316656), (ORIGINAL, 4315296), (ALTERNATE, 4283184)}:
        raise ValueError(f'Unknown DAT fingerprint {actual} ({len(raw)} bytes). No files changed.')
    path = ROOT / 'INSTALL-AETHER.py'
    if not path.is_file():
        raise ValueError('Place this companion next to INSTALL-AETHER.py in the extracted XI-Reimagined release.')
    spec = importlib.util.spec_from_file_location('xi_original_installer', path)
    installer = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(installer)
    if (installer.PATCH.get('dat', {}).get('sha256') != ORIGINAL or
        set(installer.PATCH.get('source_hashes', {})) != BASE_SOURCES or
        installer.PATCH.get('screen_documents') != DOCS):
        raise ValueError('Original installer is not the expected compatible contract patch. No files changed.')
    if actual == ALTERNATE:
        installer.PATCH = dict(installer.PATCH, dat=DAT.copy())
        installer.patched_contract = alternate_contract
        print('Selected alternate 4,283,184-byte native menu profile (experimental).')
    else:
        print('Selected supported Forever profile.')
    # Use the original installer for preflight, backup, configuration merging, and installation.
    # Passing the same resolved DAT path makes its independent fingerprint check deterministic.
    sys.argv = [str(path), '--ashita', str(root), '--dat', str(dat)] + (['--apply'] if a.apply else [])
    installer.main()

if __name__ == '__main__':
    try:
        main()
    except Exception as e:
        print('ERROR:', e, file=sys.stderr)
        sys.exit(1)
