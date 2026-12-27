# SPDX-License-Identifier: MPL-2.0
"""Package only project assets and documented deliverables, never tooling caches or keys."""
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import shutil
import subprocess
dist=Path('dist')
linux=dist/'linux'
for name in ['LICENSE', 'NOTICE.txt']:
    shutil.copy2(name, linux/name)
shutil.copytree('docs/licenses',linux/'licenses',dirs_exist_ok=True)
(linux/'시작하기.txt').write_text("""HAKUR:ON  〈신의 한 수〉
========================

HAKUR-ON.x86_64와 librhythm.so를 한 폴더에 둔 채 HAKUR-ON.x86_64를 실행하세요.

실행 권한이 없는 경우 터미널에서 다음을 실행합니다.

chmod +x HAKUR-ON.x86_64
./HAKUR-ON.x86_64

Enter 연주 시작    A 자동 연주    H 조작법    P 구간 연습    S 설정
D 흑돌    K 백돌    D + K 동시    Esc 일시정지    R 재시작    F11 전체 화면
홀드는 고리가 닿을 때부터 금색 테두리가 찰 때까지 유지합니다.
슬라이드는 해당 색의 키를 누르고 끝 박자에 스페이스 바를 누릅니다.
터치는 처음 본 화살표나 움직이는 별을 따라 끌면 됩니다. 확대 중에는 오른쪽 위에 작은 바둑판이 나타납니다.
마우스는 화살표를 따라 드래그합니다. 동시타는 오른쪽 버튼을 누른 채 한 점을 클릭합니다.

움직임에 민감하면 설정에서 화면 움직임을 최소화하세요.
기록과 설정은 사용자 데이터 폴더에 저장됩니다.

HAKUR:ON 1.2.0 • Mozilla Public License 2.0
이 버전의 소스와 편집 가능한 악보는 다음 주소에서 받을 수 있습니다.
https://github.com/GG-O-BP/HAKUR-ON/tree/v1.2.0
자세한 이용 조건과 출처는 LICENSE 및 NOTICE.txt에 있습니다.

원 기보 Go4Go.net / https://baduk.com.br/leesedol-alphago/
분석 LoGos-7B / https://huggingface.co/YichuanMa/LoGos-7B
음악 YuE2-3B / https://huggingface.co/m-a-p/YuE2-3B
YuE2-Vae / https://huggingface.co/m-a-p/YuE2-Vae
배경 원화 OpenAI ImageGen / 착수와 비행 효과음 OpenAI Sound
엔진 Godot 4.6.1과 godot-cpp. 관련 고지와 글꼴 라이선스는 licenses 폴더에 있습니다.
""",encoding='utf-8')
def pack(dest, prefix, files, parent):
    with ZipFile(dist/dest,'w',ZIP_DEFLATED,compresslevel=5) as z:
        for f in sorted(files):
            if f.is_file() and not ('__pycache__' in f.parts or f.suffix in ['.pyc','.keystore','.idsig']):
                z.write(f,prefix+'/'+str(f.relative_to(parent)))
    with ZipFile(dist/dest) as z:
        assert z.testzip() is None
        print(dest,len(z.namelist()),(dist/dest).stat().st_size)
runtime=[linux/n for n in ('HAKUR-ON.x86_64','librhythm.so','시작하기.txt','LICENSE','NOTICE.txt')]
runtime.extend(linux/'licenses'/f.name for f in Path('docs/licenses').glob('*.txt'))
assert all(f.is_file() for f in runtime)
pack('HAKUR-ON-Linux.zip','HAKUR-ON',runtime,linux)
if Path('.git').exists():
    src=[Path(f) for f in subprocess.check_output(['git','ls-files','-z']).decode().split('\0') if f]
else:
    src=[Path(k) for k in ['.gitattributes','.gitignore','project.godot','README.md','README.en.md','LICENSE','NOTICE.txt','export_presets.cfg']]
    for folder in ('analysis','art','assets','bin','docs','game','native','score','tests','tools'):
        src.extend(Path(folder).rglob('*'))
assert Path('LICENSE') in src and Path('project.godot') in src
pack('HAKUR-ON-source.zip','HAKUR-ON',src,Path('.'))
with (dist/'SHA256SUMS').open('w') as out:
    for name in ('HAKUR-ON-Linux.zip','HAKUR-ON-arm64.apk','HAKUR-ON-source.zip','HAKUR-ON_Game4.mp4','HAKUR-ON-Highlights.mp4',
                 'HAKUR-ON-Mobile.mp4','HAKUR-ON-Mobile-Highlights.mp4'):
        path=dist/name
        if path.is_file():
            with path.open('rb') as f:
                digest=sha256()
                for chunk in iter(lambda:f.read(1024*1024),b''):digest.update(chunk)
                out.write(digest.hexdigest()+'  '+path.name+'\n')
