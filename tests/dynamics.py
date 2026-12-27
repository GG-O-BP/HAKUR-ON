# SPDX-License-Identifier: MPL-2.0
"""Measure the delivered stereo master, including move sounds, under a mono fold-down."""
from pathlib import Path
import json

import numpy as np
import soundfile as sf
from scipy.signal import butter, sosfilt


def db(signal):
    return 10 * np.log10(max(1e-16, np.mean(np.square(signal), dtype=np.float64)))


for game in range(1, 6):
    suffix = '' if game == 4 else str(game)
    match = json.loads(Path(f'assets/stage/match{game}.json').read_text())
    chart = json.loads(Path(f'assets/stage/chart{suffix}.json').read_text())
    move = chart[match['hero'] - 1]
    audio, sr = sf.read(f'.tools/master{suffix}.wav', dtype='float32')
    assert sr == 48000 and audio.shape == (round(match['duration'] * sr), 2)
    peak = np.max(np.abs(audio))
    assert np.isfinite(audio).all() and peak < 1.
    t = round(move['time'] * sr)
    breath = audio[t - round(.180*sr):t - round(.015*sr)]
    attack = audio[t:t + sr//2]
    jump = db(attack) - db(breath)
    # A narrow mono band is a reproducible check for midrange presence.
    # It is not a simulation of a particular model of phone.
    mono = sosfilt(butter(2, (220, 6000), btype='band', fs=sr, output='sos'),
                   attack.mean(axis=1))
    loss = db(attack.mean(axis=1)) - db(attack)
    print(f"Game {game} move {move['n']} {move['gtp']} | peak {20*np.log10(peak):.2f} dBFS "
          f"| attack RMS {db(attack):.1f} dBFS | rise {jump:.1f} dB "
          f"| mono change {loss:.1f} dB | mono midband {db(mono):.1f} dBFS")
    assert jump > 10 and loss > -4 and db(mono) > -26
