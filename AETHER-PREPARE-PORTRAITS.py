"""Read the local Forever face art and make an RGB cache for Aether. No game files are changed."""
from pathlib import Path
from collections import Counter
import traceback

ROOT = Path(__file__).resolve().parent
ADDON = ROOT / 'addons' / 'aether'
CACHE = ADDON / 'portrait-cache'
REPORT = ROOT / 'AETHER-PORTRAIT-PREPARE.log'
WIDTH, HEIGHT = 40, 48
PREFIXES = ('Hm', 'Hf', 'Em', 'Ef', 'Tm', 'Tf', 'M', 'G')

def main():
    lines = ['Aether portrait preparation', f'Ashita: {ROOT}', f'Cache: {CACHE}']
    try:
        from PIL import Image, ImageOps
        cache_count = 0
        CACHE.mkdir(parents=True, exist_ok=True)
        source = ROOT.parent / 'assets' / 'faces'
        lines.append(f'Source: {source}')
        formats = Counter()
        for prefix in PREFIXES:
            for num in range(1, 9):
                for variant in 'ab':
                    stem = f'{prefix}{num}{variant}'
                    paths = [source / (stem + ext) for ext in ('.jpg', '.png', '.jpeg')]
                    path = next((p for p in paths if p.is_file()), None)
                    if path is None:
                        lines.append(f'MISSING {stem}'); continue
                    try:
                        with Image.open(path) as image:
                            fmt = image.format
                            image = ImageOps.exif_transpose(image).convert('RGB')
                            resample = getattr(Image, 'Resampling', Image).LANCZOS
                            data = ImageOps.fit(image, (WIDTH, HEIGHT), method=resample).tobytes()
                        if len(data) != WIDTH * HEIGHT * 3:
                            raise ValueError('unexpected RGB length')
                        target = CACHE / (stem + '.rgb')
                        temp = CACHE / (stem + '.tmp')
                        temp.write_bytes(data); temp.replace(target)
                        cache_count += 1; formats[fmt] += 1
                    except Exception as e:
                        lines.append(f'FAILED {stem}: {e}; bytes={path.stat().st_size}; magic={path.read_bytes()[:12].hex()}')
        lines += [f'Image formats: {dict(formats)}', f'Converted {cache_count}/128 portraits.']
        return cache_count == 128
    except Exception:
        lines.append(traceback.format_exc()); return False
    finally:
        REPORT.write_text('\n'.join(lines) + '\n', encoding='utf-8')

if __name__ == '__main__':
    main()
