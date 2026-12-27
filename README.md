# HAKUR:ON 〈신의 한 수〉

**이세돌과 알파고의 제4국, 180수를 한 곡으로 연주하세요.**

[모바일 전곡 영상 ↓](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile.mp4) · [28초 미리보기 ↓](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile-Highlights.mp4) · [Android APK](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-arm64.apk) · [Linux 다운로드](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Linux.zip) · [English](README.en.md)

<a href="https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile.mp4">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="docs/shots/touch.jpg">
    <img width="100%" src="docs/shots/touch.gif" alt="가로형 스마트폰 화면에서 두 점을 동시에 누르고 E11까지 끈 뒤 백 78수를 두는 모습">
  </picture>
</a>

흑 77수 뒤에 반주가 멎습니다. **1분 정각, 백 78수.** 가운데를 가르는 한 점에 높은 레가 울리고, 붉은 해를 등진 바둑판 위로 금빛 원이 퍼집니다. 11초 뒤 그 백돌은 잡힙니다. 돌이 사라진 자리에 무엇이 남는지 눈여겨보세요.

2016년 3월 13일 서울에서 알파고가 흑, 이세돌 9단이 백으로 둔 제4국입니다. 19×19 바둑판에서 **실제로 돌을 둔 교차점이 노트**가 됩니다. 바둑을 몰라도 고리가 닿는 순간에 맞춰 양쪽을 모두 연주할 수 있습니다.

## 1.2 〈두 손가락으로 두는 바둑〉

스마트폰을 가로로 들고 **연주 시작**을 누르세요. 주황 고리는 흑돌, 민트 고리는 백돌입니다. 13초에 N4와 Q5가 금색 선으로 이어지면 두 손가락으로 동시에 누르세요. 25초에는 화살표를 따라 E11까지 미끄러지듯 끌어 보세요.

[전곡 영상](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile.mp4)의 흰 점은 손가락이 닿는 곳을, 금색 테두리는 누르고 있을 시간을 보여 줍니다. Godot에서 20:9 모바일 화면으로 모의 터치를 재생했습니다. [촬영 방식과 검증](docs/production.md#mobile)

## 판 위의 비행

25초에는 좌변의 흑돌 사이를 통과하고 40초에는 우변의 싸움을 낮은 각도로 훑습니다. 흑 77수의 홀드를 마치면 화면에서 점수와 콤보가 사라집니다. 네 박 동안 F17에서 L11로 날아가세요. 백 78수에 카메라가 크게 돌아 판 전체를 다시 보여 줍니다.

| [![좌변의 비행](docs/shots/flight-left.jpg)](docs/shots/flight-left.jpg) | [![백 78수 직전](docs/shots/flight-78.jpg)](docs/shots/flight-78.jpg) | [![여덟 갈래의 궤적](docs/shots/flight-176.jpg)](docs/shots/flight-176.jpg) |
| :---: | :---: | :---: |
| 좌변 저공 비행 · 00:25 | L11 · 00:59 | 여덟 점 · 02:02 |

확대 중에는 오른쪽 위 작은 판의 민트색 영역이 카메라 시야를 보여 줍니다. 슬라이드는 처음 표시된 화살표를 따라 끝까지 그어도 되고, 움직이는 별을 따라가도 됩니다. [새 편곡과 카메라 제작 기록](docs/flight.md)

## 바로 연주하기

[최신 릴리스](https://github.com/GG-O-BP/HAKUR-ON/releases/latest)에서 한 곡과 아홉 개 연습 구간을 모두 받습니다. 게임은 오프라인으로 실행됩니다. 모델 설치나 계정이 필요 없습니다.

| 파일 | 사용법 |
| --- | --- |
| [Linux x86-64 ZIP](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Linux.zip) | 압축을 풀고 `HAKUR-ON.x86_64`를 실행하세요. `librhythm.so`는 실행 파일과 같은 폴더에 두세요. |
| [Android ARM64 APK](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-arm64.apk) | 가로 화면용 디버그 서명 빌드입니다. 서명과 ARM64 라이브러리를 확인했습니다. 실기기에서의 성능과 터치 감도는 아직 검증하지 못했습니다. |
| [모바일 전곡 MP4](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile.mp4) | 2분 11초 · 2400×1080 · 60fps · 터치 시연. [28초 미리보기](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile-Highlights.mp4) |
| [데스크톱 전곡 MP4](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON_Game4.mp4) | 게임 엔진에서 자동 연주로 녹화했습니다. 2분 11초 · 1600×900 · 60fps. [28초 미리보기](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Highlights.mp4) |
| [소스와 악보 ZIP](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-source.zip) | Godot 프로젝트와 네이티브 코드, MIDI, 착수별 CSV, 생성 전후의 음원이 들어 있습니다. [SHA-256 체크섬](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/SHA256SUMS) |

Linux 터미널에서는 내려받은 ZIP이 있는 폴더에서 실행합니다.

```bash
unzip HAKUR-ON-Linux.zip
cd HAKUR-ON
chmod +x HAKUR-ON.x86_64
./HAKUR-ON.x86_64
```

**키보드로 연주할 때**는 `Enter`로 시작합니다. 흑은 주황색 고리에 `D`, 백은 민트색 고리에 `K`를 누르세요. **백 78수부터** 쳐 보고 싶다면 `P`를 누른 뒤 **05 신의 한 수**를 고르세요. 네 박을 세고 시작합니다.

> 화면이 크게 움직이고 밝기가 빠르게 변하는 구간이 있습니다. **설정** → **화면 움직임** → **최소화**를 선택하면 판이 정면에 고정되고 진동과 입자 효과가 줄어듭니다.

## 네 가지 노트

바깥 고리가 안쪽 원에 닿을 때 입력합니다. 반투명한 고리는 다음 수입니다. 키보드를 쓰면 해당 색의 착점을 자동으로 겨냥합니다.

| 노트 | 터치 · 마우스 | 키보드 |
| --- | --- | --- |
| 탭 · 68수 | 고리가 닿을 때 그 교차점을 누릅니다. | `D` 또는 `K` |
| 동시 · 21쌍 | 금선으로 이어진 두 점을 함께 누릅니다. 마우스는 오른쪽 버튼을 누른 채 한 점을 왼쪽 버튼으로 클릭합니다. | `D` + `K` |
| 홀드 · 34수 | 고리가 닿을 때부터 금빛 테두리가 찰 때까지 누릅니다. | 해당 키를 유지합니다. |
| 슬라이드 · 36수 | 꼬리의 원에서 별까지 화살표를 따라 끕니다. 일찍 닿았다면 박자까지 유지하세요. | 해당 키를 누른 채 도착 박자에 `Space`를 누릅니다. |

`A` 자동 연주 · `P` 구간 연습 · `H` [조작법](docs/shots/controls.png) · `S` 설정 · `Esc` 일시정지 · `R` 재시작 · `F11` 전체 화면

<details>
<summary>판정, 점수, 오디오 지연 보정</summary>

- 일반은 ±160ms, 정밀은 ±105ms까지 인정합니다. 허용 오차의 34%까지 PERFECT, 67%까지 GREAT, 나머지는 GOOD입니다.
- PERFECT는 배점의 100%, GREAT는 75%, GOOD은 40%를 받습니다. MISS는 콤보를 끊습니다. 한 수를 놓쳐도 대국은 원래 순서대로 이어집니다.
- 만점은 100만 점입니다. 일반과 정밀의 최고 기록을 따로 저장합니다. 자동 연주와 구간 연습은 기록에 반영하지 않습니다.
- 판정 보정은 5ms 단위로 조절합니다. 값을 올리면 표시와 판정이 더 일찍 옵니다. 난이도와 보정은 다음 연주부터 적용됩니다.

</details>

## 한 곡에 담긴 아홉 국면

| [![먹빛 판](docs/shots/flight-ink.jpg)](docs/shots/flight-ink.jpg) | [![푸른 격자](docs/shots/flight-blue.jpg)](docs/shots/flight-blue.jpg) | [![백 불계승](docs/shots/flight-end.jpg)](docs/shots/flight-end.jpg) |
| :---: | :---: | :---: |
| 먹빛 · 01:34 | 푸른 격자 · 01:42 | 종국 · 02:07 |

| 시작 | 국면 | 들어볼 대목 |
| --- | --- | --- |
| 00:00 | 포석 · 1–20수 | 4초에 흑 Q16이 첫 음을 냅니다. 네 귀를 오가며 피아노가 묻고 답합니다. |
| 00:20 | 접전 · 21–45수 | 좌변에 돌이 모입니다. 여덟 개의 세부 박을 3·3·2로 묶은 북과 발현음이 맞물립니다. |
| 00:36 | 포위 · 46–69수 | 우변의 돌 사이를 돌아 나갑니다. 잘게 쪼갠 드럼과 거칠게 왜곡한 저음 위로 금빛 선이 뻗습니다. |
| 00:52 | 숨 고르기 · 70–77수 | 나뭇결이 드러나고 흑 77수의 홀드 끝에서 반주가 사라집니다. |
| **01:00** | **신의 한 수 · 78–100수** | [백 78수 L11](docs/shots/flight-eclipse.jpg)에 높은 레가 울립니다. [흑 79수](docs/shots/flight-fracture.jpg)는 짧은 반복으로 박을 비틉니다. 흑 91수가 L11을 따내면 금빛 잔상이 흩어집니다. |
| 01:16 | 역전 · 101–126수 | 판이 정면으로 돌아오고 선율이 한결 간결해집니다. |
| 01:32 | 버티기 · 127–152수 | 먹빛 판 위에서 낮은 북이 서로 답합니다. 01:40에 푸른 격자가 켜지고 드럼이 두 배로 촘촘해집니다. |
| **01:48** | **끝내기 · 153–178수** | 달과 매화 아래, 02:02의 백 176수 T10이 흑 여덟 점을 잡습니다. 62.5ms 간격으로 여덟 음이 돌 하나씩을 들어 올립니다. |
| 02:04 | 종국 · 179–180수 | 백 180수 K4의 홀드가 풀리면 판 위에 167점과 [백 불계승 낙관](docs/shots/flight-end.jpg)이 남습니다. |

## 기보에서 악보까지

**120 BPM · 4/4박자 · 64마디 · 159번의 입력 시점 · 180개의 착수음**

1. [SGF](assets/stage/game4.sgf)를 한 수씩 재생해 [LoGos-7B](https://huggingface.co/YichuanMa/LoGos-7B)가 실전 착점을 얼마나 뜻밖으로 여겼는지 [계산했습니다](analysis/logos.json). 이 값과 판 위 위치를 강세, 음역, 카메라 움직임에 반영했습니다. 승률은 계산하지 않습니다.
2. 국면별 화성과 리듬을 정하고 [흑백 두 트랙 MIDI](score/moves.mid)와 [YuE2용 ABC 악보](score/prepared/score.abc)를 만들었습니다. 동시타 21쌍은 같은 박에 울리며 기보 순서대로 판에 반영됩니다.
3. [YuE2-3B](https://huggingface.co/m-a-p/YuE2-3B)와 [YuE2-Vae](https://huggingface.co/m-a-p/YuE2-Vae)로 [기악 연주](analysis/opus/audio.flac)를 생성했습니다. 그 위에 흑백의 개별 선율과 포획 효과를 얹었습니다. 착수 효과음은 게임에서 입력에 성공할 때 들립니다.

**한 수를 직접 바꿔 보려면** [moves.csv](score/moves.csv)에서 `n=78` 행을 찾아보세요. `beat=120`은 60초, `midi=86`은 높은 레, `length=3`은 세 박입니다. [악보 편집과 리믹스](docs/production.md)에서 음높이와 길이를 바꾸고 게임에 반영하는 과정을 확인할 수 있습니다.

## 소스에서 실행하기

Linux x86-64에서 Godot **4.6.1**로 `project.godot`을 가져온 뒤 `F5`를 누르세요. Linux와 Android ARM64용 [C++ GDExtension](native/rhythm_kernel.cpp)을 포함합니다. 아래는 Git과 curl, unzip, uv가 있는 Linux 환경에서 실행하는 명령입니다.

```bash
git clone https://github.com/GG-O-BP/HAKUR-ON.git
cd HAKUR-ON
tools/bootstrap.sh
tools/check.sh
.tools/godot --path .
```

[빌드와 모델 실행](docs/production.md) · [초판의 시각 개선과 검증](docs/review.md) · [생성 프롬프트](score/prepared/prompt.txt) · [생성 기록](analysis/opus/result.json) · [버그 제보](https://github.com/GG-O-BP/HAKUR-ON/issues)

## 출처와 라이선스

이 프로젝트의 코드와 직접 제작한 자료는 기여자가 권리를 가진 범위에서 [Mozilla Public License 2.0](LICENSE)으로 배포합니다. 외부 기보, 엔진, 글꼴 등에는 각각의 조건이 적용됩니다. [출처와 고지](NOTICE.txt) · [외부 라이선스 모음](docs/licenses/)

- **기보**　[Baduk.com.br](https://baduk.com.br/leesedol-alphago/)의 [제4국 SGF](https://baduk.com.br/sgfs/20160313_ag_ls_4.sgf)는 Go4Go.net을 출처로 표기합니다. [AlphaGo Games](https://www.alphago-games.com/#leesedol)와 180수의 색과 좌표를 대조했습니다. [동아사이언스의 제4국 해설](https://www.dongascience.com/en/news/10870)을 참고했습니다. 국면 이름과 음악, 시각 연출은 이 게임을 위한 창작 해석입니다.
- **제작 도구**　[InternGo-LoGos](https://github.com/Entarochuan/InternGo-LoGos) · [YuE2](https://github.com/multimodal-art-projection/YuE) · OpenAI ImageGen 배경 원화 · OpenAI Sound 착수·비행 효과음. 모델 가중치는 포함하지 않습니다.
- **엔진과 글꼴**　Godot 4.6.1 · godot-cpp 4.5 · Barlow Condensed · IBM Plex Sans KR · Nanum Brush Script · Nanum Myeongjo · Black Han Sans
