# HAKUR:ON

**Five games of Go. Five scores. Play all 1,033 moves on a touchscreen.**

[Android APK][apk] · [30-second preview][cut] · [Release and source][release] · [한국어](README.md)

[![Select one of the five games on a phone](docs/shots/select.jpg)][cut]

On the first night, brass voices stack up as White invades on the right. A day later the bass drops away and five synth notes mark Black 37. In the final game, five guitar attacks answer the five stones captured by White 180.

Every note belongs to an intersection in the Lee Sedol–AlphaGo match. Even when the camera dives between stones, the target stays on that point. Two consecutive moves can share a beat. Hit both with separate fingers and the engine will resolve them in record order. A missed beat affects the score, while the board follows the historical game.

## Choose a game

Click a title for a full mobile replay with visible touches. Times indicate the featured move.

| Game | Full video | Pulse | Moves | Listen for | Score |
|---|---|---|---:|---|---|
| 1 | [Blue Night][v1] · brass swing | 4/4 · 90 BPM | 186 | White 102, R10 · 1:09.33 | [CSV](score/g1/moves.csv) · [MIDI](score/g1/moves.mid) |
| 2 | [The Fifth Line][v2] · acid trance | 4/4 · 150 BPM | 211 | Black 37, P10 · 0:24 | [CSV](score/g2/moves.csv) · [MIDI](score/g2/moves.mid) |
| 3 | [Corridor of Ko][v3] · chamber waltz | 3/4 · 100 BPM | 176 | Black 151, D3 · 1:48 | [CSV](score/g3/moves.csv) · [MIDI](score/g3/moves.mid) |
| 4 | [The Divine Move][v4] · gayageum and breaks | 4/4 · 120 BPM | 180 | White 78, L11 · 1:00 | [CSV](score/moves.csv) · [MIDI](score/moves.mid) |
| 5 | [The Last Volcano][v5] · progressive metal | 4/4 · 180 BPM | 280 | White 180, F2 · 1:32 | [CSV](score/g5/moves.csv) · [MIDI](score/g5/moves.mid) |

| [Game 1 · Invasion][v1] | [Game 2 · Shoulder hit][v2] |
|---|---|
| [![Brass swing](docs/shots/mobile1.jpg)][v1] | [![Acid trance](docs/shots/mobile2.jpg)][v2] |
| **[Game 3 · Ko fight][v3]** | **[Game 5 · Five stones][v5]** |
| [![Chamber waltz](docs/shots/mobile3.jpg)][v3] | [![Progressive metal](docs/shots/mobile5.jpg)][v5] |

<details>
<summary>Game 4 touch preview with motion</summary>

[![Game 4 touch replay](docs/shots/touch.gif)][v4]

[Watch the 28-second cut][short4]
</details>

## Playing on Android

Install the [debug-signed APK][apk] on an ARM64 Android 7.0+ device with multi-touch. Hold it horizontally. The game works offline. The in-game interface is in Korean. The show includes quick camera rotations and bright flashes. For gentler movement, select 설정 (settings) and reduce motion before playing.

Pick a numbered game, then 연주 시작 (play), 자동 연주 (watch), 조작법 (controls), or 구간 연습 (practice). Each game has nine practice points. Only full manual runs set records.

- **Tap** the intersection when the ring closes. Orange marks Black and mint marks White.
- **Pair** two fingers on points joined by a gold line. Either finger can land first.
- **Hold** until the gold edge fills.
- **Slide** along the arrow to the star. You can follow the path you first saw or track the moving star.
- **Flick** from the launch ring along the gold arrow and release within 180 ms. The stone skims the board, takes off, and strikes the recorded point on the beat. There are 96 flicks across Games 1, 2, 3 and 5. Game 4 keeps its original chart.

<details>
<summary>Watch the first flick in Game 1 at half speed</summary>

![White 8 takes off and lands](docs/shots/flick.gif)
</details>

The direction locks when you touch down. Normal angle thresholds for PERFECT, GREAT and GOOD are 6°, 12° and 22°. Expert uses 4°, 8° and approximately 14.67°. The lower of the timing and angle grades wins. Swipes that are too slow, too short or too long miss.

## Production and credits

[LoGos-7B](https://huggingface.co/YichuanMa/LoGos-7B) evaluated the actual next move from each position. Those scores and the locations inform the two MIDI voices. [YuE2](https://github.com/multimodal-art-projection/YuE) rendered each original composition. Additional instrumental lines, impacts and motion cues follow the playable chart. A C++ GDExtension runs the board and timing logic in Godot 4.6.1.

[Build and score editing guide](docs/production.md) · [Verification notes](docs/cycle.md) · [Judgment code](native/rhythm_kernel.cpp) · [Checksums][sums]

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
