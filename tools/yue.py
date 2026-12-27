# SPDX-License-Identifier: MPL-2.0
"""Render our fixed, validated ABC through the official YuE2 Python API."""
from pathlib import Path
import json, sys
from yue2 import YuE2Pipeline
import numpy as np
req = json.loads(Path(sys.argv[1]).read_text())
with YuE2Pipeline.from_pretrained(revision='14fc6c6f146441b1dd6363fcb2e01e82a6914cb7',
        vae_revision='9a94e1d0ea9f8087e98f77fa88df4a4068104d2a',device='cuda') as pipe:
    song = pipe(**req)
    song.save_artifacts(sys.argv[2])
    assert song.abc == req['abc']
    assert np.isfinite(song.audio).all() and np.abs(song.audio).max()>0
    print('SAVED',len(song.audio)/song.sample_rate,song.truncated)
