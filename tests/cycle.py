# SPDX-License-Identifier: MPL-2.0
"""Independent round trip of all five games, including the two-colour scores."""
from collections import Counter
from hashlib import sha256
from itertools import combinations
from pathlib import Path
from zipfile import ZipFile
import json
import math
import mido
import soundfile as sf
from sgfmill import boards, sgf

STAGE = Path('assets/stage')
EXPECTED = [
    # date, moves, pairs, flicks, stones captured, featured move, coordinate
    ('09', 186, 27, 20, 7, 102, 'R10'),
    ('10', 211, 27, 35, 8, 37, 'P10'),
    ('12', 176, 19, 14, 10, 151, 'D3'),
    ('13', 180, 21, 23, 13, 78, 'L11'),
    ('15', 280, 36, 28, 32, 180, 'F2'),
]

def read_json(f):
    return json.loads(f.read_text(encoding='utf-8'))

def moves(game):
    return [node.get_move() for node in game.get_main_sequence() if node.get_move()[0]]

def optional_reference(k, day, record):
    ref = Path('.tools/second.zip')
    if k == 1:
        reference = Path('.tools/an-1.sgf')
        if reference.exists():
            assert record == moves(sgf.Sgf_game.from_bytes(reference.read_bytes()))
    if ref.exists():
        with ZipFile(ref) as z:
            other = moves(sgf.Sgf_game.from_bytes(z.read(next(f for f in z.namelist() if '03.'+day in f))))
        assert len(other) == len(record)
        mismatches = [i for i, (a, b) in enumerate(zip(record, other), 1) if a != b]
        assert mismatches == ([2, 4, 180, 181, 182, 183] if k == 1 else [])

def sequence(chart):
    # Transposition- and tempo-independent: seven successive intervals and
    # onset gaps for each eight-move phrase, including simultaneous moves.
    steps = [(b['midi']-a['midi'], round((b['beat']-a['beat'])*480))
             for a, b in zip(chart, chart[1:])]
    return {tuple(steps[i:i+7]) for i in range(len(steps)-6)}

phrases, genres, tempos = {}, set(), set()
for k, (day, total, pairs, flicks, captured, hero, location) in enumerate(EXPECTED, 1):
    suffix = str(k) if k != 4 else ''
    subdir = 'g'+suffix if suffix else ''
    score = Path('score') / subdir
    analysis = Path('analysis') / subdir
    notes = read_json(STAGE / f'chart{suffix}.json')
    meta = read_json(STAGE / f'match{k}.json')
    features = read_json(analysis / 'logos.json')['moves']
    game = sgf.Sgf_game.from_bytes((STAGE / f'game{k}.sgf').read_bytes())
    assert game.get_root().get('DT') == '2016-03-'+day
    assert game.get_winner() == ('b' if meta['winner']=='흑' else 'w')
    record = moves(game)
    optional_reference(k, day, record)
    assert total == meta['total'] == len(notes) == len(record) == len(features)
    assert meta['hero'] == hero and notes[hero-1]['gtp'] == location
    assert len(meta['starts']) == len(meta['names']) == 9
    assert sorted(meta['starts']) == meta['starts']
    assert {x['act'] for x in notes} == set(range(1,10))
    tempo = meta['bpm']
    tempos.add(tempo)
    genres.add(meta['genre'])
    score_file = mido.MidiFile(score / 'moves.mid')
    assert len(score_file.tracks) == 2
    solo = mido.MidiFile(score / 'spotlight.mid')
    tick = 0
    accents = []
    for event in mido.merge_tracks(solo.tracks):
        tick += event.time
        if event.type == 'note_on' and event.velocity:
            accents.append(tick/solo.ticks_per_beat)
    assert notes[hero-1]['beat'] in accents
    assert min(accents) < notes[hero-1]['beat'] < max(accents)
    routes = Counter(n['route'] for n in notes if n['kind']=='slide')
    assert routes['line'] and len(routes) >= 4
    print(f'Game {k}: {len(accents)} special MIDI attacks, slide paths {dict(routes)}')
    tracks = [[], []]
    for c, track in enumerate(score_file.tracks):
        tick = 0
        for event in track:
            tick += event.time
            if event.type == 'note_on' and event.velocity:
                tracks[c].append((tick/score_file.ticks_per_beat, event.note, event.velocity))
    assert sum(map(len, tracks)) == total
    b = boards.Board(19)
    times = Counter(n['time'] for n in notes)
    assert max(times.values()) == 2 and list(times.values()).count(2) == pairs
    assert sum(n['kind']=='flick' for n in notes) == flicks
    for i, (n, (side, (row, col)), feature) in enumerate(zip(notes, record, features)):
        assert (col, 18-row) == (n['x'], n['y']) and side == n['side'].lower()
        assert n['n'] == i+1 and n['gtp'] == feature['coord'] and math.isfinite(feature['nats'])
        assert b.get(row, col) is None and side == 'bw'[i%2]
        before = len(b.list_occupied_points())
        b.play(row, col, side)
        assert n['captures'] == before+1-len(b.list_occupied_points())
        beat, pitch, velocity = tracks[i%2][i//2]
        assert (pitch, velocity) == (n['midi'], n['velocity'])
        assert abs(beat - n['beat']) < 1e-6 and abs(beat*60/tempo - n['time']) < 1e-6
        assert abs(round(n['time']*60) - n['time']*60) < 1e-6
        assert (times[n['time']]==2) == (n['kind']=='chord')
        assert 0 <= n['start'] <= n['time'] < meta['duration']
        if i: assert notes[i-1]['time'] <= n['start'] + 1e-6
    assert len(b.list_occupied_points()) == total-captured
    opus = analysis / 'opus'
    prepared = score / 'prepared'
    assert read_json(opus/'request.json') == dict(cfg_scale=None, **read_json(prepared/'request.json'))
    result = read_json(opus/'result.json')
    assert result['status'] == 'complete' and not any(result['truncated'].values())
    for name, artifact in result['artifacts'].items():
        path = opus / name
        assert path.stat().st_size == artifact['bytes']
        assert sha256(path.read_bytes()).hexdigest() == artifact['sha256'], path
    assert (opus/'score.abc').read_bytes() == (prepared/'score.abc').read_bytes()
    info = sf.info(STAGE/f'score{suffix}.ogg')
    frames = round(meta['duration']*60)
    assert info.channels == 2 and info.frames == round(meta['duration']*info.samplerate)
    assert (STAGE/f'bands{suffix}.dat').stat().st_size == frames*20
    assert (STAGE/f'camera{suffix}.dat').stat().st_size == (frames+1)*7*4
    phrases[k] = sequence(notes)
    print(f'Game {k}: {total} moves, {captured} captures, {pairs} chords, {flicks} flicks, {hero} {location} OK')
assert len(genres) == len(tempos) == 5
for a, b in combinations(phrases, 2):
    assert not phrases[a].intersection(phrases[b]), (a,b)
print('No shared eight-move interval and onset-gap sequence in ten pairwise comparisons.')
