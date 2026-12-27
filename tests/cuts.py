# SPDX-License-Identifier: MPL-2.0
"""Verify that both mobile edits keep the musical cues from the uncut masters."""
import sys
from pathlib import Path

import av
import numpy as np
import soundfile as sf
from scipy.signal import correlate

path = Path(sys.argv[1])
cuts = [tuple(map(int, x.split(':'))) for x in sys.argv[2:]]
sr = 48000
with av.open(str(path)) as clip:
    stream = clip.streams.audio[0]
    assert stream.codec_context.sample_rate == sr
    audio = np.concatenate([f.to_ndarray().mean(axis=0) for f in clip.decode(audio=0)])
pos = 0
for game, start, seconds in cuts:
    suffix = '' if game == 4 else game
    # Ignore the short fades at each edit. Compare one second at a time.
    src, rate = sf.read(f'.tools/master{suffix}.wav', start=start*sr, frames=seconds*sr, dtype='float32')
    assert rate == sr and len(src) == seconds*sr
    offsets = []
    for t in range(seconds):
        l = sr*t + (sr//8 if t == 0 else 0)
        r = sr*(t+1) - (sr//8 if t == seconds-1 else 0)
        ref = src[l:r].mean(axis=1)
        part = audio[pos+l:pos+r]
        corr = correlate(part, ref, mode='same', method='fft')
        offset = int(np.argmax(corr)) - len(corr)//2
        assert abs(offset) < 100 and np.corrcoef(ref, part)[0, 1] > .94, (game, t, offset)
        offsets.append(offset)
    pos += seconds*sr
    print(f'{path.name} Game {game} {start}-{start+seconds}s AAC offset {min(offsets)}..{max(offsets)} samples')
assert 0 <= len(audio) - pos < 2*1024
