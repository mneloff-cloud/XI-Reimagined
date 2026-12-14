"""Edit the existing XI Voices manual override file; no engine changes."""
import json
import os
from pathlib import Path
import shutil
import tempfile
import unicodedata
from datetime import datetime


def normalized(name):
    return ' '.join(unicodedata.normalize('NFKC', name).casefold().split())


def correct(path, name, gender):
    name = name.strip()
    if not name or len(name) > 100 or not normalized(name):
        raise ValueError('Enter the exact character name.')
    if gender not in ('male', 'female'):
        raise ValueError('Choose male or female.')
    data = json.loads(path.read_text(encoding='utf-8-sig')) if path.exists() else {}
    if not isinstance(data, dict):
        raise ValueError('Existing override file is not a JSON object. No changes made.')
    for key in list(data):
        if normalized(key) == normalized(name):
            del data[key]
    data[name] = gender
    if path.exists():
        backup = path.with_name(path.name + '.' + datetime.now().strftime('%Y%m%d-%H%M%S-%f') + '.bak')
        shutil.copy2(path, backup)
    fd, temp = tempfile.mkstemp(prefix='casting-overrides-', suffix='.tmp', dir=path.parent)
    try:
        with os.fdopen(fd, 'w', encoding='utf-8') as out:
            json.dump(data, out, ensure_ascii=False, indent=2)
            out.write('\n')
        os.replace(temp, path)
    finally:
        if os.path.exists(temp):
            os.unlink(temp)


def main():
    path = Path(__file__).resolve().with_name('casting-overrides.json')
    print('XI Voices - Correct NPC casting (no engine changes)')
    print('Enter the NPC name as shown in dialogue, or press Enter to exit.')
    while True:
        name = input('\nNPC name: ').strip()
        if not name:
            return
        gender = input('Correct voice (M = male, F = female): ').strip().lower()
        gender = {'m':'male', 'f':'female'}.get(gender, gender)
        if gender not in ('male', 'female'):
            print('Not saved: please choose M or F.'); continue
        if input(f'Set {name} to {gender}? [y/N] ').strip().lower() not in ('y', 'yes'):
            print('Cancelled.'); continue
        try:
            correct(path, name, gender)
        except (OSError, ValueError) as error:
            print(f'Could not save: {error}'); continue
        print('Saved. Speak to that NPC again; new voice may need to generate.')

if __name__ == '__main__':
    main()
