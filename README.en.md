# HAKUR:ON 〈신의 한 수〉

**Play all 180 moves of Lee Sedol and AlphaGo’s fourth game as a rhythm game.**

[Full mobile playthrough ↓](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile.mp4) · [28-second preview ↓](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile-Highlights.mp4) · [Android APK](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-arm64.apk) · [Linux](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Linux.zip) · [한국어](README.md)

<a href="https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile.mp4">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="docs/shots/touch.jpg">
    <img width="100%" src="docs/shots/touch.gif" alt="Two fingers tap N4 and Q5, a slide lands on E11, and White 78 hits L11 on a landscape phone screen">
  </picture>
</a>

After Black 77, the accompaniment falls silent. At exactly **01:00**, Lee wedges a white stone into L11. A high D rings out. Eleven seconds later, AlphaGo takes that stone. Watch the empty intersection.

Seoul, March 13, 2016. AlphaGo plays Black and Lee Sedol plays White. You play both sides. The notes appear on the exact intersections recorded in the game. No knowledge of Go is required.

## 1.2 · Play with two fingers

Hold your phone in landscape and tap **연주 시작**. Orange means Black and mint means White. At 00:13, tap N4 and Q5 together. At 00:25, follow the arrow to E11. In the [mobile playthrough](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile.mp4), white dots mark finger positions and gold rings show how long to hold. The video uses simulated touches in Godot’s 20:9 phone layout. [Recording and verification in Korean](docs/production.md#mobile)

## Flight over the board

Skim the left flank at 00:25, bank through the storm on the right at 00:40, then fly from F17 to L11 in the four beats before White 78. Watch the gold paths rise one by one as White 176 takes eight stones. The new arrangement layers a 3+3+2 drum pattern, broken beats, a half-time bass passage and a double-time sprint over the original YuE2 take.

| [![Left-side slide](docs/shots/flight-left.jpg)](docs/shots/flight-left.jpg) | [![Before the wedge](docs/shots/flight-78.jpg)](docs/shots/flight-78.jpg) | [![Eight captures](docs/shots/flight-176.jpg)](docs/shots/flight-176.jpg) |
| :---: | :---: | :---: |
| Low pass · 00:25 | L11 · 00:59 | Eight stones · 02:02 |

The mint outline on the miniature board tracks your field of view. During a slide you can trace the original arrow or follow the moving star. [Camera and arrangement notes in Korean](docs/flight.md)

## Play

[Download the latest release](https://github.com/GG-O-BP/HAKUR-ON/releases/latest). All nine sections of this single stage run offline. The interface is in Korean.

- **Linux x86-64** — Extract the ZIP and keep `librhythm.so` beside the executable.
- **Android ARM64** — Install the debug-signed APK and play in landscape. The signature and native library have been checked. Performance and touch feel on a physical Android device are untested.
- **[Mobile playthrough](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile.mp4)** — All 180 moves in 2:11 at 2400×1080, 60 fps. [28-second preview](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile-Highlights.mp4)
- **[Desktop playthrough](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON_Game4.mp4)** — A 2:11 in-engine autoplay recording at 1600×900, 60 fps. [28-second preview](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Highlights.mp4) · [File checksums](https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/SHA256SUMS)

```bash
unzip HAKUR-ON-Linux.zip
cd HAKUR-ON
chmod +x HAKUR-ON.x86_64
./HAKUR-ON.x86_64
```

Press `Enter` to start. To jump straight to the wedge, press `P`, select **05 신의 한 수**, and count four beats. The first note is White on `K`.

> The game contains camera shake and rapid changes in brightness. For a fixed front view and fewer particles, press `S` and set the third option, **화면 움직임**, to **최소화**.

## Read the rings

Hit the note when the outer ring meets the inner circle. A faint ring previews the next move. On a keyboard, **D plays Black** (orange) and **K plays White** (mint). Aiming is automatic.

| Gesture | Touch or mouse | Keyboard |
| --- | --- | --- |
| 68 taps | Press the marked intersection. | `D` or `K` |
| 21 pairs | Press both ends of the gold line. With a mouse, hold the right button and left-click either end. | `D` + `K` |
| 34 holds | Hold until the gold rim fills. | Hold the matching key. |
| 36 slides | Drag from the tail of the arrow to the star. Stay there until the beat. | Hold the matching key and press `Space` on arrival. |

`A` autoplay · `P` practice · `H` [controls](docs/shots/controls.png) · `S` settings · `Esc` pause · `R` restart · `F11` fullscreen

The normal timing window is ±160 ms. Precision mode allows ±105 ms. PERFECT, GREAT and GOOD earn 100%, 75% and 40% of the note value. A miss breaks your combo while the game record plays on. The maximum is 1,000,000. Practice and autoplay leave high scores untouched.

Change the second setting in 5 ms increments for audio latency. Positive values bring the rings and judgment earlier. Start a new run to apply timing and difficulty changes.

## Listen for the turns

| [![Ink](docs/shots/flight-ink.jpg)](docs/shots/flight-ink.jpg) | [![Blue enamel grid](docs/shots/flight-blue.jpg)](docs/shots/flight-blue.jpg) | [![Final move](docs/shots/flight-end.jpg)](docs/shots/flight-end.jpg) |
| :---: | :---: | :---: |
| Ink · 01:34 | Enamel · 01:42 | Finale · 02:07 |

| Time | Move | Musical cue |
| --- | --- | --- |
| 00:04 | Black 1 · Q16 | The piano starts a conversation between the corners. |
| 01:00 | White 78 · L11 | The wedge interrupts the silence with a high D and a gold ring. |
| 01:02.25 | Black 79 · K10 | The beat stutters and the grid cracks. |
| 01:11 | Black 91 · L10 | The wedge disappears, leaving a trace of light. |
| 02:02 | White 176 · T10 | Eight captured stones rise to eight notes, 62.5 ms apart. |
| 02:06 | White 180 · K4 | Release the final hold. White wins by resignation with 167 stones on the board. |

## From a game record to a score

The piece spans 64 bars of 4/4 at 120 BPM. Twenty-one pairs share a beat, giving 180 moves across 159 onsets. The engine applies each pair in the recorded order.

1. [LoGos-7B](https://huggingface.co/YichuanMa/LoGos-7B) scores how surprising each recorded coordinate is given the position. Its [scores](analysis/logos.json) and the position inform register, accents and camera motion. They do not measure win probability.
2. Each row of [moves.csv](score/moves.csv) maps a move to a note and gesture. For White 78, beat 120 lands at 60 seconds and MIDI note 86 lasts three beats. See the [two-track MIDI](score/moves.mid) and the [ABC score](score/prepared/score.abc).
3. [YuE2-3B](https://huggingface.co/m-a-p/YuE2-3B) and [YuE2-Vae](https://huggingface.co/m-a-p/YuE2-Vae) rendered the [instrumental performance](analysis/opus/audio.flac). The game mix layers separate parts for Black and White. Successful inputs trigger the stone sounds.

## Run from source

Open `project.godot` in Godot **4.6.1** on Linux x86-64 and press `F5`. The project ships with [C++ GDExtension](native/rhythm_kernel.cpp) builds for Linux x86-64 and Android ARM64. To install the development tools on Linux, start with Git, curl, unzip and uv.

```bash
git clone https://github.com/GG-O-BP/HAKUR-ON.git
cd HAKUR-ON
tools/bootstrap.sh
tools/check.sh
.tools/godot --path .
```

After editing the CSV, run `tools/remix.sh` to rebuild the chart, score and mix over the existing backing track. Model weights are unnecessary for play and local remixing. The [production guide](docs/production.md) and [seven rounds of visual review and testing](docs/review.md) are in Korean.

## Credits and license

Project code and original materials are provided under the [Mozilla Public License 2.0](LICENSE) to the extent of the contributors’ rights. Third-party materials retain their respective terms. See the [notices](NOTICE.txt) and [third-party licenses](docs/licenses/).

- The [SGF from Baduk.com.br](https://baduk.com.br/sgfs/20160313_ag_ls_4.sgf) credits Go4Go.net. We checked all 180 coordinates and colors against [AlphaGo Games](https://www.alphago-games.com/#leesedol). The chapter titles and musical interpretation are original to this game.
- [InternGo-LoGos](https://github.com/Entarochuan/InternGo-LoGos), [YuE2](https://github.com/multimodal-art-projection/YuE), OpenAI ImageGen backgrounds and OpenAI Sound stone and flight effects. Model weights are excluded.
- Godot 4.6.1, godot-cpp 4.5, Barlow Condensed, IBM Plex Sans KR, Nanum Brush Script, Nanum Myeongjo and Black Han Sans.
