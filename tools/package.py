# SPDX-License-Identifier: MPL-2.0
"""Package only project assets and documented deliverables, never tooling caches or keys."""
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import subprocess
dist=Path('dist')
def pack(dest, prefix, files, parent):
    with ZipFile(dist/dest,'w',ZIP_DEFLATED,compresslevel=5) as z:
        for f in sorted(files):
            if f.is_file() and not ('__pycache__' in f.parts or f.suffix in ['.pyc','.keystore','.idsig']):
                z.write(f,prefix+'/'+str(f.relative_to(parent)))
    with ZipFile(dist/dest) as z:
        assert z.testzip() is None
        print(dest,len(z.namelist()),(dist/dest).stat().st_size)
if Path('.git').exists():
    src=[Path(f) for f in subprocess.check_output(['git','ls-files','-z']).decode().split('\0') if f]
else:
    src=[Path(k) for k in ['.gitattributes','.gitignore','project.godot','README.md','README.en.md','LICENSE','NOTICE.txt','export_presets.cfg']]
    for folder in ('analysis','art','assets','bin','docs','game','native','score','tests','tools'):
        src.extend(Path(folder).rglob('*'))
assert Path('LICENSE') in src and Path('project.godot') in src
pack('HAKUR-ON-source.zip','HAKUR-ON',src,Path('.'))
with (dist/'SHA256SUMS').open('w') as out:
    files=['HAKUR-ON-arm64.apk','HAKUR-ON-source.zip','HAKUR-ON-Five-Mobile.mp4',
           'HAKUR-ON-Mobile.mp4','HAKUR-ON-Mobile-Highlights.mp4']
    files.extend(f'HAKUR-ON-Game{k}-Mobile.mp4' for k in (1,2,3,5))
    for name in sorted(files):
        path=dist/name
        with path.open('rb') as f:
            digest=sha256()
            for chunk in iter(lambda:f.read(1024*1024),b''):digest.update(chunk)
            out.write(digest.hexdigest()+'  '+path.name+'\n')
