# HAKUR:ON

**Five games of Go. Five scores. Play all 1,033 moves on a touchscreen.**

[Android APK][apk] · [70-second preview][cut] · [Release and source][release] · [한국어](README.md)

[![Cranes rise over the board as White 78 lands](docs/shots/touch.jpg)][cut]

**Game 4, 59 seconds in.** Hold the crane seal as the strings and choir rise. A breath of silence, then the brass enters as White 78 cuts between two black stones. Cranes scatter over the red board. Flick Black 79 into the gap.

Every note belongs to an intersection in the Lee Sedol–AlphaGo match. Even when the camera dives between stones, the target stays on that point. Two consecutive moves can share a beat. Hit both with separate fingers and the engine will resolve them in record order. A missed beat affects the score, while the board follows the historical game.

## Choose a game

**Full replays**　[Game 1][v1] · [Game 2][v2] · [Game 3][v3] · [Game 4][v4] · [Game 5][v5]

[![Select one of the five games on a phone](docs/shots/select.jpg)][release]

Click a title for a full mobile replay with visible touches. Times indicate the featured move. Each “Parts” link opens a separate MIDI arrangement for that scene.

| Game | Full video | Pulse | Moves | Listen for | Score |
|---|---|---|---:|---|---|
| 1 | [Blue Night][v1] · brass swing | 4/4 · 90 BPM | 186 | White 102, R10 · 1:09.33 | [CSV](score/g1/moves.csv) · [MIDI](score/g1/moves.mid) · [Parts](score/g1/spotlight.mid) |
| 2 | [The Fifth Line][v2] · acid trance | 4/4 · 150 BPM | 211 | Black 37, P10 · 0:24 | [CSV](score/g2/moves.csv) · [MIDI](score/g2/moves.mid) · [Parts](score/g2/spotlight.mid) |
| 3 | [Corridor of Ko][v3] · chamber waltz | 3/4 · 100 BPM | 176 | Black 151, D3 · 1:48 | [CSV](score/g3/moves.csv) · [MIDI](score/g3/moves.mid) · [Parts](score/g3/spotlight.mid) |
| 4 | [The Divine Move][v4] · gayageum and breaks | 4/4 · 120 BPM | 180 | White 78, L11 · 1:00 | [CSV](score/moves.csv) · [MIDI](score/moves.mid) · [Parts](score/spotlight.mid) |
| 5 | [The Last Volcano][v5] · progressive metal | 4/4 · 180 BPM | 280 | White 180, F2 · 1:32 | [CSV](score/g5/moves.csv) · [MIDI](score/g5/moves.mid) · [Parts](score/g5/spotlight.mid) |

| [Game 1 · Invasion][v1] | [Game 2 · Shoulder hit][v2] |
|---|---|
| [![Brass swing](docs/shots/mobile1.jpg)][v1] | [![Acid trance](docs/shots/mobile2.jpg)][v2] |
| **[Game 3 · Ko fight][v3]** | **[Game 5 · Five stones][v5]** |
| [![Chamber waltz](docs/shots/mobile3.jpg)][v3] | [![Progressive metal](docs/shots/mobile5.jpg)][v5] |

<details>
<summary>Game 4 touch preview with motion</summary>

[![Game 4 touch replay](docs/shots/touch.gif)][v4]

[Watch the 36-second cut][short4]
</details>

## Follow the seals

Sweep across the keys at White 102 in Game 1. Launch Black 37 into five opening orbits in Game 2. Trace the spiral of a ko fight at Black 151 in Game 3. Hold White 180 in Game 5 and listen for the five tom strokes that answer the loss of five black stones.

Each game changes its instrumentation and scenery across nine chapters. The impact ripples through the stones and their shadows. Even when a stone comes to rest slightly off center, the next target stays on its recorded intersection.

## Playing on Android

Install the [debug-signed APK][apk] on an ARM64 Android 7.0+ device with multi-touch. Hold it horizontally. The game works offline. The in-game interface is in Korean. The show includes quick camera rotations and bright flashes. For gentler movement, select 설정 (settings) and reduce motion before playing.

Pick a numbered game, then 연주 시작 (play), 자동 연주 (watch), 조작법 (controls), or 구간 연습 (practice). Each game has nine practice points. Only full manual runs set records.

- **Tap** the intersection when the ring closes. Orange marks Black and mint marks White.
- **Pair** two fingers on points joined by a gold line. Either finger can land first.
- **Hold** until the gold edge fills.
- **Slide** along the path to its intersection. Of 137 slides, 85 curve. Trace the shape you saw at first contact or follow its movement. Skipping a bend will cost you the note.
- **Flick** from the launch ring along the gold arrow and release within 180 ms. The stone skims the board, takes off, and strikes the recorded point on the beat. There are 120 flicks across all five games, including 23 in Game 4.

<details>
<summary>Watch Game 1’s glissando and Game 3’s ko spiral at full speed</summary>

[![Follow White 102 and Black 151](docs/shots/slide.gif)][cut]
</details>

<details>
<summary>Watch the first flick in Game 1 at half speed</summary>

![White 8 takes off and lands](docs/shots/flick.gif)
</details>

The direction locks when you touch down. Normal angle thresholds for PERFECT, GREAT and GOOD are 6°, 12° and 22°. Expert uses 4°, 8° and approximately 14.67°. The lower of the timing and angle grades wins. Swipes that are too slow, too short or too long miss.

## Production and credits

[LoGos-7B](https://huggingface.co/YichuanMa/LoGos-7B) evaluated the actual next move from each position. Those scores and the locations inform the two MIDI voices. [YuE2](https://github.com/multimodal-art-projection/YuE) rendered each original composition. New MIDI arrangements for the five featured moves layer over those takes. Instrumental lines, impacts and motion cues follow the playable chart. A C++ GDExtension runs the board and timing logic in Godot 4.6.1.

[Build and score editing guide](docs/production.md) · [Scene design and verification](docs/encore.md) · [Judgment code](native/rhythm_kernel.cpp) · [Checksums][sums]

The full replays were rendered in-engine at 2400×1080, 20:9, 60 fps. Scripted touches pass through the game input handlers. Performance and input latency on physical phones remain unmeasured.

[Baduk.com.br](https://baduk.com.br/leesedol-alphago/) hosts the records credited to Go Game Guru and Go4Go.net. Six moves in Game 1 appear in a different order in [another collection](https://www.alphago-games.com/#leesedol). The main line used here agrees with [An Younggil 8p’s commentary](https://github.com/gogameguru/commented-go-games/blob/master/2016/05/20160309-Lee-Sedol-vs-AlphaGo-Commentary-An-Younggil.sgf).

This is an independent project. Code and original material are available under [MPL 2.0](LICENSE) to the extent of the contributors’ rights. See [NOTICE](NOTICE.txt) and [third-party notices](docs/licenses).

[apk]: https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-arm64.apk
[cut]: https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Five-Mobile.mp4
[release]: https://github.com/GG-O-BP/HAKUR-ON/releases/latest
[sums]: https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/SHA256SUMS
[v1]: https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Game1-Mobile.mp4
[v2]: https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Game2-Mobile.mp4
[v3]: https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Game3-Mobile.mp4
[v4]: https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile.mp4
[v5]: https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Game5-Mobile.mp4
[short4]: https://github.com/GG-O-BP/HAKUR-ON/releases/latest/download/HAKUR-ON-Mobile-Highlights.mp4
