# SPDX-License-Identifier: MPL-2.0
"""Check runtime-only assets, including resources loaded by name at stage change."""
from pathlib import Path
from zipfile import ZipFile
import json

with ZipFile('dist/HAKUR-ON-arm64.apk') as apk:
    assert apk.testzip() is None
    files = set(apk.namelist())
    assert apk.read('assets/assets/credits/NOTICE.txt') == Path('NOTICE.txt').read_bytes()
    assert apk.read('assets/assets/credits/MPL-2.0.txt') == Path('LICENSE').read_bytes()
    assert 'lib/arm64-v8a/librhythm.android.so' in files
    assert not any(p.startswith(('assets/analysis/', 'assets/score/', 'assets/tests/', 'assets/docs/'))
                   or p.endswith(('.keystore', '.flac', '.mp4')) for p in files)
    for image in ["world1", "world2", "world3", "talisman"]:
        atlas, = [p for p in files if f"/{image}.png-" in p and p.endswith(".ctex")]
        assert apk.read(atlas) == Path(atlas[7:]).read_bytes()
    for k in range(1, 6):
        s = '' if k == 4 else str(k)
        for name in [f'game{k}.sgf', f'match{k}.json', f'chart{s}.json', f'bands{s}.dat', f'camera{s}.dat']:
            path = Path('assets/stage', name)
            assert apk.read('assets/'+str(path)) == path.read_bytes(), path
        assert f'assets/assets/stage/score{s}.ogg.import' in files
        audio, = [p for p in files if p.startswith(f'assets/.godot/imported/score{s}.ogg-')]
        assert apk.read(audio) == Path(audio[7:]).read_bytes()
        for image in (['pine','storm','cranes','moon'] if k==4 else [f'act{k}']):
            assert any(f'/{image}.png-' in path and path.endswith('.ctex') for path in files)
        print('APK verified', k, json.loads(apk.read(f'assets/assets/stage/match{k}.json'))['name'])
