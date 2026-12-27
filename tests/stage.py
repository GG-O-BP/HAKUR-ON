# SPDX-License-Identifier: MPL-2.0
"""Independent SGF replay and round trip checks for the score and 60 fps frame markers."""
from pathlib import Path
from collections import Counter
from zipfile import ZipFile
from hashlib import sha256
import mido
from sgfmill import sgf,boards
import csv,json,math,sys
def sequence(b):
    return [n.get_move() for n in sgf.Sgf_game.from_bytes(b).get_main_sequence()[1:]]
m=sequence(Path('assets/stage/game4.sgf').read_bytes())
if Path('.tools/second.zip').exists():
    z=ZipFile('.tools/second.zip')
    assert m==sequence(z.read(next(f for f in z.namelist() if '03.13' in f)))
    print('Two independent records agree on every move')
chart=json.loads(Path('assets/stage/chart.json').read_text())
features=json.loads(Path('analysis/logos.json').read_text())['moves']
mid=mido.MidiFile('score/moves.mid')
tracks=[[],[]]
for c,tr in enumerate(mid.tracks):
    t=0
    for msg in tr:
        t+=msg.time
        if msg.type=='note_on':tracks[c].append((t/960,msg.note,msg.velocity))
assert len(m)==len(chart)==len(features)==180
b=boards.Board(19)
caps={}
for i,(row,(side,point),weight) in enumerate(zip(chart,m,features)):
    assert (row['x'],18-row['y'])==point[::-1]
    assert side==row['side'].lower() and row['n']==i+1
    assert weight['coord']==row['gtp'] and math.isfinite(weight['nats'])
    assert (row['time'],row['midi'],row['velocity'])==tracks[i%2][i//2]
    assert float(row['time']*60).is_integer()
    before=len(b.list_occupied_points())
    b.play(*point,side)
    captured=before+1-len(b.list_occupied_points())
    assert captured==row['captures']
    if captured:caps[i+1]=captured
assert caps=={91:1,94:1,115:1,138:1,176:8,178:1}
assert chart[77]['time']==60. and chart[77]['gtp']=='L11'
assert len(b.list_occupied_points())==167
assert json.load(open('analysis/opus/request.json'))==dict(cfg_scale=None,**json.load(open('score/prepared/request.json')))
assert Path('analysis/opus/score.abc').read_bytes()==Path('score/prepared/score.abc').read_bytes()
assert sha256(Path('analysis/opus/audio.flac').read_bytes()).hexdigest()=='9985a0acaa12038c025069f36a8aa90b9250a0bb3a8197c8993db397f970c3b3'
assert Path('assets/stage/bands.dat').stat().st_size==128*60*20
print('SGF, chart, LoGos features and MIDI match 180/180')
print('captures:',caps,'final:',Counter(x[0] for x in b.list_occupied_points()))
print(Counter(row['kind'] for row in chart))
print('YuE2 request/ABC and source FLAC verified')
