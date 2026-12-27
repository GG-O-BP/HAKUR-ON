# SPDX-License-Identifier: MPL-2.0
"""Render the supplied, original game scores in a single YuE2 session."""
import json,sys,time
from pathlib import Path
import numpy as np
from yue2 import YuE2Pipeline
with YuE2Pipeline.from_pretrained(revision='14fc6c6f146441b1dd6363fcb2e01e82a6914cb7',
        vae_revision='9a94e1d0ea9f8087e98f77fa88df4a4068104d2a',device='cuda') as pipe:
    for i in sys.argv[1:]:
        source=Path(f'request{i}.json')
        for attempt in range(300):
            if source.exists():break
            time.sleep(2)
        request=json.loads(source.read_text())
        print('Begin',i,flush=True)
        song=pipe(**request)
        assert song.abc==request['abc'] and np.isfinite(song.audio).all() and np.abs(song.audio).max()>0
        song.save_artifacts(f'op{i}')
        print('SAVED',i,len(song.audio)/song.sample_rate,song.truncated,flush=True)
