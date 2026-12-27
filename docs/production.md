# HAKUR:ON 제작과 재현

[3.0.0 장면과 검증](encore.md) · [2.0.0 검증 기록](cycle.md) · [4국 편곡과 카메라](flight.md) · [첫 일곱 차례의 검토](review.md)

## 기보에서 두 성부로

1. [원 기보](../assets/stage)를 sgfmill로 재생합니다. 매 수의 색, 좌표와 잡힌 돌의 수를 기록합니다. [C++ 판정기](../native/rhythm_kernel.cpp)는 게임을 열 때 다시 기보와 차트를 대조합니다.
2. [LoGos 분석](../tools/logos.py)에는 착수 직전의 판과 그때까지의 수순을 넣습니다. 기보에 있는 다음 수의 음의 로그 확률을 기록합니다. 이 값은 모델이 그 수를 얼마나 예상했는지 나타냅니다. 기보 안에서 순위를 매겨 강세와 음역에 반영합니다.
3. [1·2·3·5국](../tools/matches.py)과 [4국](../tools/compose.py)의 작곡 도구가 악절별 동기와 화성, 기보, 분석 결과를 결합합니다. 각 CSV 행은 차트 한 수와 MIDI 음 하나에 대응합니다. 동시타는 흑과 백 트랙에 같은 시작 시각으로 씁니다.
4. YuE2의 기악 입력에는 한 줄의 주선율과 마디별 화성을 넣습니다. 동시타에서는 한 음을 택합니다. 게임의 두 성부와 착수별 악센트에는 양쪽 음을 유지합니다. 생성 전 ABC와 생성 결과의 ABC를 비교합니다.
5. [네 곡의 믹스](../tools/cycle_mix.py)는 포지션별 악기, 잔향, 드럼, 홀드와 플릭, 따낸 돌마다 울리는 음을 겹칩니다. 4국은 [별도 편곡](../tools/arrange.py)을 씁니다. 모델의 연주 타이밍은 자유롭게 흐를 수 있어 착수음은 차트의 샘플 위치에 별도로 배치합니다. 게임에서는 돌 소리를 실제 판정 시 재생합니다. 영상은 같은 소리를 포함한 48kHz 마스터를 씁니다.
6. [아홉 국면의 편곡](../tools/scenes.py)은 국면마다 YuE2 연주와 리듬 섹션의 비율, 음역, 리듬을 바꿉니다. [결정적 수](../tools/climaxes.py)의 악기별 MIDI는 48kHz로 따로 렌더링합니다. 소리를 비우는 시점, 첫 합주, 이어지는 응답은 착수 시각을 기준으로 맞춥니다.
7. [스펙트럼](../tools/spectrum.py)은 매초 60번씩 20개 대역의 에너지를 저장합니다. [카메라 설계](../tools/cycle_camera.py)는 다음 수와 손가락 위치를 화면에 두도록 이동 경로와 시야각을 조절합니다. 게임에서는 Camera3D가 표본 사이를 보간합니다.

## 빌드 환경

개발 환경은 Linux x86-64, Godot 4.6.1, godot-cpp 4.5입니다. uv, Git, curl, unzip, C++ 컴파일러를 준비하세요. Android 빌드에 JDK 21, SDK Build Tools 35·36과 NDK 27.3.13750724를 사용했습니다. ANDROID_HOME의 기본값은 `$HOME/Android/Sdk`입니다.

```bash
tools/bootstrap.sh --templates
native/build.sh
native/android.sh
tools/check.sh
tools/export.sh
```

편집기와 테스트는 호스트용 GDExtension을 사용합니다. 내보내기 프리셋은 Android ARM64 하나입니다. 출력 파일은 `dist/HAKUR-ON-arm64.apk`입니다. 디버그 서명용 키는 로컬에서 만들며 프로젝트와 소스 ZIP에는 들어가지 않습니다. 새 키로 서명한 APK는 기존 앱에 덮어쓸 수 없을 수 있습니다. 실행에는 네트워크나 모델이 필요 없습니다.

## 편곡 도구 준비

배포판에는 게임에 필요한 음원이 이미 들어 있습니다. 믹스를 다시 만들 때는 Linux의 `libfluidsynth.so.3`와 TimGM6mb가 필요합니다. Ubuntu에서는 `sudo apt install libfluidsynth3 timgm6mb-soundfont`로 설치할 수 있습니다. 음원 파일의 기본 위치는 `/usr/share/sounds/sf2/TimGM6mb.sf2`입니다. 다른 GM 음원을 쓸 경우 환경 변수 `HAKUR_SF2`에 파일 경로를 지정하세요. 음색과 음량이 달라질 수 있습니다.

## 한 수의 소리를 바꾸려면

예를 들어 2국의 [moves.csv](../score/g2/moves.csv)에서 `n=37`을 찾으세요. 기보에서 정한 순번, 색, 좌표, 포획 수는 유지하세요. 한 박은 4분음표 하나입니다. 착수 시각은 `beat × 60 / BPM`초입니다.

| 열 | 편집 방법 |
|---|---|
| beat | 착수 박자. 순서를 유지하고 초당 60프레임 격자 위에 놓습니다. |
| kind | tap, hold, slide, chord, flick. 연속 두 수의 동시타는 두 행 모두 chord로 지정하고 박자를 맞춥니다. |
| lead | 홀드·슬라이드·플릭의 시작부터 착수까지의 박 수입니다. 탭과 동시타는 0입니다. |
| midi, length, velocity | 음높이, 박 단위 길이, 세기입니다. 같은 성부의 다음 음을 침범하지 않도록 합니다. |
| act, weight, cue | 국면 번호, 기보 내 상대 강세, 특별한 수의 이름입니다. |

```bash
py=.tools/venv/bin/python
"$py" tools/matches.py 1 2 3 5
"$py" tools/cycle_camera.py 1 2 3 5
"$py" tools/cycle_mix.py 1 2 3 5
.tools/godot --headless --editor --import
```

바꾸는 국의 번호만 인자로 전달해도 됩니다. 4국은 `tools/remix.sh`를 사용합니다. 4국의 파일은 `score/`와 `analysis/` 바로 아래에, 나머지는 각각 `g1/`, `g2/`, `g3/`, `g5/`에 있습니다.

`--compose`를 추가하면 수동으로 고친 CSV와 화성을 최초 설계로 덮어씁니다. 기본 명령은 편집한 CSV와 기존 YuE2 연주를 유지하며 차트와 MIDI, 모델 요청, 카메라, 착수별 편곡과 주파수 데이터를 다시 만듭니다. 선율을 바꾸고 YuE2 반주까지 다시 연주하려면 다음 절의 새 요청을 사용하세요. 원본과 대조하는 회귀 검사는 의도적으로 바꾼 결과를 차이로 보고합니다.

## 특수 장면만 다시 연주하려면

일반 노트의 두 성부는 `moves.csv`에서 고칩니다. 특수 장면에 덧입힌 파트는 각 곡의 `spotlight.mid`를 시퀀서에 열어 편집합니다. MIDI의 0박은 곡 시작입니다. 템포는 차트의 BPM을 따릅니다. 4국의 120박이 백 78수가 놓이는 60초입니다. 도입부의 무음을 잘라내면 타이밍이 달라집니다.

- 분리된 MIDI 트랙과 단일 트랙 모두 읽습니다. 음표, 프로그램 변경, 컨트롤 변경을 사용하세요. 합주 앞뒤의 음량 곡선과 공간계는 `tools/climaxes.py`에서 조절합니다. 렌더러는 중심 수 12초 전부터 16초 후까지 읽습니다.
- 예를 들어 4국의 `score/spotlight.mid`를 편집했다면 `tools/remix.sh`로 들을 수 있는 믹스를 다시 만드세요. 2국은 `.tools/venv/bin/python tools/cycle_mix.py 2`를 실행하고 Godot에서 다시 가져옵니다.
- **초기화**가 필요할 때만 `.tools/venv/bin/python tools/climaxes.py --compose 4`를 실행하세요. 선택한 국의 편곡 MIDI를 원래 설계로 덮어씁니다. 다른 국은 번호를 바꾸면 됩니다.
- 슬라이드는 [경로 생성기](../tools/phrasing.py)가 활로와 인접한 돌의 연결 상태를 보고 종류와 휘는 방향을 고릅니다. 모양을 고치면 [경로 검사](../tests/routes.gd)에서 실시간 추적, 처음 본 경로, 지름길 판정을 확인하세요.

## GPU에서 연주를 다시 만드는 경우

각 곡의 원본 연주, 요청, 시드, 분석 결과는 [analysis](../analysis)에 보존했습니다. 모델 가중치는 배포하지 않습니다. Runpod의 A40 48GB 한 장에 55GB 임시 디스크와 PyTorch 2.8.0 이미지 `runpod/pytorch:1.0.2-cu1281-torch280-ubuntu2404`를 사용했습니다. GPU 환경은 결과 회수 후 삭제했습니다.

- [LoGos-7B](https://huggingface.co/YichuanMa/LoGos-7B) · `7e3f1e7919467fc278646d8803fa1d9ebbb32e9d`
- [YuE2 코드](https://github.com/multimodal-art-projection/YuE/tree/1116bea76032bee5668e5f097294d082fa0b84f0) · 1국부터 순서대로 시드 20160309, 3715037, 20160312, 20160313, 20160315
- [YuE2-3B](https://huggingface.co/m-a-p/YuE2-3B) · `14fc6c6f146441b1dd6363fcb2e01e82a6914cb7`
- [YuE2-Vae](https://huggingface.co/m-a-p/YuE2-Vae) · `9a94e1d0ea9f8087e98f77fa88df4a4068104d2a`

빈 GPU 작업 폴더 `/tmp/goban`에 `tools/gpu_setup.sh`, `tools/logos.py`, `tools/render_cycle.py`, `tools/yue.py`와 각 SGF를 복사합니다. 각 곡의 `score/gN/prepared/request.json`은 `requestN.json`으로, 4국의 `score/prepared/request.json`은 `request4.json`으로 복사합니다.

```bash
cd /tmp/goban
python -m venv --system-site-packages /tmp/music
source /tmp/music/bin/activate
bash gpu_setup.sh game1.sgf g1.json game2.sgf g2.json game3.sgf g3.json game4.sgf g4.json game5.sgf g5.json
export HF_HUB_ENABLE_HF_TRANSFER=0 PYTHONPATH=/tmp/goban/YuE/src
python -u render_cycle.py 1 2 3 5
python -u yue.py request4.json op4
```

국마다 `gN.json`과 `opN/`을 해당 분석 폴더의 `logos.json`과 `opus/`로 회수합니다. 새 연주를 쓰면 믹스와 검증을 다시 실행하세요. 생성 모델의 출력은 환경에 따라 달라질 수 있습니다.

<a id="mobile"></a>
## 세로로 자르지 않고 가로 화면 전체를 녹화하기

기기에서는 실제 창 크기를 읽어 가장자리 표시 영역을 늘립니다. 녹화에서는 `--phone`으로 20:9 화면을 고정합니다. 초당 60프레임으로 게임 시계를 전진시켜 2400×1080 뷰포트에서 직접 프레임을 읽습니다. 아래 명령은 X11과 OpenGL을 쓸 수 있는 빌드 환경에서 실행합니다. 변환된 뒤의 Ogg와 착수 효과음을 합한 `.tools/master*.wav`가 필요하므로 먼저 믹스를 실행합니다. [테스트](../tools/check.sh)로 각 수의 터치 좌표 기록도 생성합니다.

```bash
py=.tools/venv/bin/python
"$py" tools/mix.py
"$py" tools/cycle_mix.py 1 2 3 5
.tools/godot --headless --editor --import
tools/check.sh
"$py" tests/dynamics.py
for n in 1 2 3 4 5; do
  tools/movie.sh "$n"
  "$py" tests/verify_movie.py "$n"
done
tools/highlights.sh
tools/highlights.sh 4
tools/covers.sh 1 2 3 5
tools/flick_preview.sh
tools/slide_preview.sh
tools/mobile_preview.sh
```

[터치 재생기](../game/touch_replay.gd)는 움직이는 카메라에서 교차점을 투영해 터치와 드래그를 보냅니다. 이때 일반 플레이와 같은 입력 처리기와 판정기를 거칩니다. 자동 연주의 일괄 정답 기능은 사용하지 않습니다. 점수를 저장하지 않으며, 곡이 끝나면 결과 화면을 3초 더 담습니다. 3.0.0에서는 다섯 국을 모두 새로 녹화했습니다.

[영상 검사](../tests/verify_movie.py)는 프레임 시각과 디코딩 개수를 확인하고 터치 중심의 휘도와 테두리를 검사합니다. AAC를 복호화한 뒤 2초씩 마스터와 상호상관을 계산해 동기를 확인합니다. 실기기 터치 지연, 발열 또는 프레임 속도를 측정하는 테스트는 아닙니다.

APK와 동영상이 준비되면 `"$py" tools/package.py`가 소스 ZIP과 SHA256SUMS를 작성합니다. Git 체크아웃에서는 추적되는 파일만 소스 목록에 들어갑니다. 개인 키와 도구 캐시는 제외합니다.
