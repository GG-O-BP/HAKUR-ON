# 제4국 제작과 재현

[1.1의 편곡과 카메라, 시야 검사](flight.md) · [초판 검토 기록](review.md)

## 처리 과정

1. `assets/stage/game4.sgf`의 본보를 sgfmill로 재생합니다. 본보는 19×19로, 첫 수는 흑 Q16, 마지막 수는 백 K4입니다.
2. `tools/logos.py`가 착수 직전의 판과 그때까지의 수순을 LoGos-7B에 전달합니다. 실전 좌표와 닫는 중괄호를 이어 붙였을 때 해당 토큰들의 조건부 음의 로그확률을 더합니다. 모델을 BF16으로 실행했고 [전체 수치](../analysis/logos.json)를 보관했습니다. 이 값은 해당 질문 형식에서 좌표가 얼마나 뜻밖인지 보여줍니다. 좌표 표기 길이에도 영향을 받으므로 승률이나 수의 우열로 해석할 수 없습니다.
3. `tools/compose.py --compose`가 수순별 순위와 판 위의 위치를 음역, 강세, 카메라 충격량으로 연결합니다. 아홉 구간의 길이, 화성, 악구 리듬과 주요 수의 음정은 따로 설계했습니다. 백 78수는 L11, 60.1056 nats, 이 기보에서 두 번째로 높은 값입니다. 흑백 두 트랙을 각각 편집할 수 있습니다.
4. 한 박은 0.5초입니다. 4/4박자 64마디를 120 BPM으로 연주합니다. YuE2 기악 입력은 단선율이라 동시타의 백 성부를 대표음으로 사용합니다. 159개 발음 시점과 화성은 ABC에, 흑백 **180개 음 전체**는 MIDI와 게임용 음원에 들어갑니다.
5. YuE2 공식 기악 도구로 입력 악보를 검증한 뒤 YuE2-3B와 YuE2-Vae로 새 연주를 합성했습니다. [프롬프트](../score/prepared/prompt.txt), [입력 악보](../score/prepared/score.abc), [생성 기록](../analysis/opus/result.json), [원 연주](../analysis/opus/audio.flac)를 확인할 수 있습니다. 원 연주는 127.7587초, 48kHz 스테레오입니다. 악보와 음원 생성 모두 잘림 없이 종료됐습니다.
6. `tools/arrange.py`의 국면별 악기와 `score/flight.wav`의 효과음을 사용합니다. `tools/mix.py`는 YuE2 연주에 흑백의 다른 음색, 동시타의 두 음, 슬라이드의 상승음, 홀드, 역재생 질감, 78수의 쉼, 79수의 반복과 포획별 잔향을 더합니다. 흑돌은 악보보다 한 옥타브 낮은 보강음을 사용합니다. Sound로 만든 한 번의 효과음 녹음에서 서로 다른 세 타격을 분리했습니다. 게임은 성공한 수에서만 착수 효과음을 재생합니다. 영상은 같은 타격 파일과 음량으로 자동 연주 소리를 믹스했습니다.
7. `tools/spectrum.py`가 20개 주파수 대역의 크기를 60Hz로 저장합니다. 카메라와 조명, 파형은 곡의 현재 시각을 이용합니다. `native/rhythm_kernel.cpp`가 기보, 좌표, 단수와 포획, 패, 동시타의 순서 및 판정을 검사합니다. 판은 실제 3D 메시로 만들고 정면에서는 직교 투영과 평면 음영으로 전환합니다. 카메라로 투영한 착점이 화면 표시와 터치 판정 양쪽에 쓰입니다.

## 악보 바꾸기

[score/moves.csv](../score/moves.csv)를 UTF-8로 편집합니다. `n`, `side`, `x`, `y`, `sgf`, `gtp`, `captures`는 기보에 묶여 있습니다. 예를 들어 78번째 행은 백 L11, 120번째 박, MIDI 86, 길이 3박입니다.

| 열 | 의미 |
|---|---|
| `beat` | 0부터 세는 4분음표 단위 착수 시각. 초 단위는 beat ÷ 2입니다. |
| `kind` | tap, hold, slide, chord. 한 쌍은 연속한 두 행을 같은 박의 chord로 설정합니다. |
| `lead` | 홀드·슬라이드를 몇 박 먼저 시작할지 정합니다. 단타와 동시타는 0입니다. |
| `midi`, `length`, `velocity` | 음높이, 박 단위 길이, 강세입니다. 다음 음과 겹치지 않게 편집하세요. |
| `act`, `weight`, `cue` | 장 번호, LoGos 수치의 기보 내 상대 순위, 연출 이름입니다. |

`score/harmony.json`에는 한 마디에 화음 하나씩 들어 있습니다. 개인 작업용 사본에서 아래 명령을 실행하세요. 최초 설치 때 uv, Git, unzip, curl이 필요합니다. 빌드한 게임은 모델이나 네트워크 없이 실행됩니다.

```bash
tools/bootstrap.sh
tools/remix.sh
.tools/godot --path .
```

`remix.sh`는 CSV에서 게임 차트, 새 카메라 경로, 두 성부 MIDI, YuE2 입력 파일, 음표별 보강음, Ogg와 파형을 다시 만듭니다. 기존 YuE2 반주는 유지됩니다. 화성·선율 편집을 모델 연주에도 반영하려면 아래 GPU 단계에서 새로 생성한 FLAC을 사용합니다. 78수 등의 연출 시각을 옮길 때에는 `tools/flight.py`, `tools/arrange.py`, `game/board.gd`, `game/effects.gd`, `game/ink.gd`, `game/main.gd`, `tools/mix.py`의 해당 시각도 맞추세요.

`tools/compose.py --compose`는 최초 설계에서 CSV와 화성을 다시 만드는 명령이므로 편집한 악보를 덮어씁니다. 기존 CSV를 반영하는 기본 명령에는 이 옵션이 없습니다.

## 추론 환경

Runpod Secure Cloud에서 NVIDIA A40 48GB 한 장으로 LoGos와 YuE2를 차례로 실행했습니다. PyTorch 2.8.0 이미지 `runpod/pytorch:1.0.2-cu1281-torch280-ubuntu2404`와 55GB 임시 디스크를 사용했습니다. 아래에 실행한 리비전과 시드를 기록했습니다.

- [LoGos-7B](https://huggingface.co/YichuanMa/LoGos-7B) 리비전 `7e3f1e7919467fc278646d8803fa1d9ebbb32e9d`
- [YuE2 코드](https://github.com/multimodal-art-projection/YuE/tree/1116bea76032bee5668e5f097294d082fa0b84f0), 생성 시드 `20160313`
- [YuE2-3B](https://huggingface.co/m-a-p/YuE2-3B) 리비전 `14fc6c6f146441b1dd6363fcb2e01e82a6914cb7`
- [YuE2-Vae](https://huggingface.co/m-a-p/YuE2-Vae) 리비전 `9a94e1d0ea9f8087e98f77fa88df4a4068104d2a`

동일한 PyTorch GPU 환경의 빈 `/tmp/goban`에 `tools/gpu_setup.sh`, `tools/logos.py`, `tools/yue.py`, `assets/stage/game4.sgf`, `score/prepared/request.json`을 복사한 경우 아래 명령으로 두 모델을 차례로 실행할 수 있습니다. 이 스크립트들은 클라우드 리소스를 만들지 않습니다.

```bash
cd /tmp/goban
bash gpu_setup.sh
export HF_HUB_ENABLE_HF_TRANSFER=0 PYTHONPATH=/tmp/goban/YuE/src
python -u yue.py request.json opus
```

분석 결과는 `logos.json`, 음악과 생성 기록은 `opus/`에 저장됩니다. 새 연주는 원본을 별도 보관한 후 작업용 사본의 `analysis/opus/`에 두고 다시 믹싱하세요. 재생 속도나 길이는 결과마다 확인해야 합니다.

## 빌드와 검사

Linux x86-64에서 테스트했습니다. Godot 4.6.1과 godot-cpp 4.5의 호환 API를 사용합니다. `tools/bootstrap.sh --templates`는 엔진, 내보내기 템플릿, 악보 도구와 Python 환경을 프로젝트 아래 `.tools/`에 준비합니다. GDExtension 바이너리가 이미 포함되어 있어 일반적인 실행에는 재컴파일이 필요 없습니다.

```bash
tools/bootstrap.sh --templates
native/build.sh
native/android.sh
tools/check.sh
tools/export.sh
```

Android 빌드는 JDK 21, Android SDK Build Tools 35·36, NDK 27.3.13750724에서 확인했습니다. `ANDROID_HOME` 기본값은 `$HOME/Android/Sdk`입니다. 서명용 테스트 키는 로컬에서 생성하며 소스 배포본에 들어 있지 않습니다. 프로젝트를 다른 컴퓨터에서 새로 빌드하면 APK 서명 키가 달라질 수 있습니다.

`tools/check.sh`는 기보와 음원, 카메라와 터치 판정을 확인하는 회귀 검사입니다. 원본 FLAC의 해시와 입력 악보를 확인합니다. `tests/camera.py`는 렌즈와 착점 사이의 정지한 돌을 검사합니다. `tests/play.gd`는 실제 게임 입력 경로에 합성 이벤트를 보냅니다. `tests/projection.gd`는 60fps로 노트의 화면 위치를 검사합니다. 전체 영상 녹화에는 Linux X11, OpenGL과 로컬 FFmpeg를 사용합니다.

```bash
.tools/venv/bin/python tools/mix.py
tools/movie.sh
.tools/venv/bin/python tests/verify_movie.py
tools/highlights.sh
.tools/venv/bin/python tools/package.py
tools/shots.sh review 3.8,12.7,40.2,60.83,62.4,122.17,127.2,result
```

<a id="mobile"></a>
## 모바일 전곡 영상

[전곡](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile.mp4)은 20:9 가로 화면에서 제4국 180수를 처음부터 끝까지 연주합니다. 2분 8초의 음악이 끝나면 3초 동안 결과가 나옵니다. [28초 미리보기](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile-Highlights.mp4)는 이 영상에서 일곱 구간을 골라 박자에 맞춰 이었습니다.

Android에서는 창의 가로세로 비율에 맞춰 보이는 영역을 늘리고, 바둑판과 터치 좌표에 같은 배율을 적용합니다. 영상은 Linux의 Godot에서 이 화면을 2400×1080으로 렌더링했습니다. 실기기 성능, 터치 지연이나 음향 지연은 측정하지 않았습니다.

[터치 시연 코드](../game/touch_replay.gd)가 매 프레임 카메라로 착점을 투영하고, 두 손가락에 서로 다른 번호를 부여합니다. 탭과 동시타에는 짧은 터치를, 홀드와 슬라이드에는 이동과 해제를 보냅니다. [일반 플레이와 같은 입력 처리](../game/main.gd)를 거쳐 [GDExtension](../native/rhythm_kernel.cpp)이 판정합니다. 시연 점수는 저장되지 않습니다. 영상에만 보이는 하얀 원이 손가락 위치입니다.

| 전곡 시각 | 동작 |
| --- | --- |
| 00:13 | 흑 11수 N4와 백 12수 Q5에 두 접점이 동시에 생깁니다. |
| 00:25.25–00:26 | 카메라가 좌변을 날 때 백 30수 E11로 끕니다. |
| 00:39.25–00:40 | 흑 51수 O11의 금색 고리가 찰 때까지 누릅니다. |
| 01:00 | 네 박의 비행이 끝나면서 백 78수 L11을 한 번 누릅니다. |
| 02:02 | 백 176수 T10이 흑 여덟 점을 잡습니다. |

Linux X11에서 위의 개발 도구를 준비한 뒤 아래 순서로 실행합니다. 화면에 표시되는 미리보기 창 크기와 무관하게 Godot의 원본 프레임을 FFmpeg에 전달합니다. 기존 데스크톱 녹화와 파일명이 다릅니다.

```bash
.tools/venv/bin/python tools/mix.py
tools/check.sh
PHONE=1 tools/movie.sh
.tools/venv/bin/python tests/verify_movie.py dist/HAKUR-ON-Mobile.mp4
PHONE=1 tools/highlights.sh
tools/mobile_preview.sh
```

[입력 검사](../tests/phone.gd)는 180번의 누름과 해제, 동시타 21쌍, 2,925번의 이동을 재생해 위치를 `checks/phone-contacts.csv`에 기록합니다. [영상 검사](../tests/verify_movie.py)는 MP4의 7,860프레임을 디코딩하며 해당 3,105개 접점의 밝은 중심과 어두운 테두리를 확인합니다. 음악은 2초씩 나눠 원본과 비교합니다.

창 크기를 바꾸어 터치 배치를 확인하려면 다음과 같이 실행합니다.

```bash
.tools/godot --resolution 1560x720 -- --touch-window
```
