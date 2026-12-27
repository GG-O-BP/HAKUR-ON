# SPDX-License-Identifier: MPL-2.0
"""Compose the stage from move order, Go locality and LoGos surprisal.
Run with Python after logos.py. The generated score/moves.csv is then editable.
All positions use SGF's origin. All beats count from the start of the recording.
"""
import csv,json,sys,re,math,subprocess,shutil
from fractions import Fraction
from pathlib import Path
from sgfmill import sgf,boards
import mido

S = Path("score")
# First bar, first move, last move, one pattern per measure. a,b,c are offbeats.
SECTIONS=[
 (2,1,20,     "02 02 013 02 02 01c 02 02"),
 (10,21,45,   "023 012 02 02c 013 02 0b3 023"),
 (18,46,69,   "013 02 012 02 0b3 02 023 012"),
 (26,70,77,   "01c 02 0b3 -"),
 (30,78,100,  "0 0b3 012 02 013 02 012 023"),
 (38,101,126, "023 012 02 0b3 013 012 023 013"),
 (46,127,152, "012 02 0b3 013 012 02 013 023"),
 (54,153,178, "012 013 0b3 012 02 023 012 013"),
 (62,179,180, "0 0")]
PAIRS={11,19,25,34,43,58,63,67,93,95,99,102,105,113,130,135,144,149,153,166,172}
SPECIAL={1:'첫 점',37:'파문',51:'포위',69:'압박',77:'숨',78:'신의 한 수',79:'균열',87:'전환',91:'첫 따냄',94:'응수',115:'절단',138:'반격',176:'여덟 점',178:'되따냄',180:'백 불계승'}
# D minor opening, oscillating pedal, Neapolitan, release in F, final open D.
CHORDS=('Dm Dm / Dm Bb F C Gm Dm Bb A / Dm C Bb A Gm F Em7b5 A / '
 'Dm Bb Gm A Dm C Bb A / Gm Eb A A / Dm Eb Bb C F C Dm A / '
 'Bb C Am Dm Gm Am Bb A / Dm C Bb F Gm Dm Eb A / '
 'Bb C Dm F Gm Bb A Dm / Bb Dm').replace('/','').split()
assert len(CHORDS)==64
SCALE={'Dm':[62,65,69,72,74,77,81],'Bb':[58,62,65,69,70,74,77],
 'C':[60,64,67,69,72,76,79],'F':[60,65,69,72,76,77,81],
 'Gm':[58,62,67,69,70,74,79],'A':[57,64,67,69,73,76,81],
 'Eb':[58,63,67,70,74,75,79],'Am':[60,64,67,69,72,76,81],
 'Em7b5':[58,62,64,67,70,74,76]}
STYLE=('Instrumental, cinematic Korean electronic breakbeat, precise 120 BPM, D minor, '
 'bright resonant plucked gayageum zither lead, lyrical felt piano, huge deep orchestral drums, '
 'pulsing analog sequencer, string ostinato, dark sub bass, intimate sparse opening, '
 'mounting tension, breathless quiet breakdown, explosive heroic drop and soaring euphoric finale, '
 'wide immersive polished studio mix, no vocals')
def source_moves():
    g=sgf.Sgf_game.from_bytes(Path('assets/stage/game4.sgf').read_bytes())
    board=boards.Board(19)
    for i,n in enumerate(g.get_main_sequence()[1:],1):
        c,(y,x)=n.get_move()
        before={(a,b) for _,(a,b) in board.list_occupied_points()}
        board.play(y,x,c)
        taken=before-{(a,b) for _,(a,b) in board.list_occupied_points()}
        assert (i%2==1)==(c=='b')
        yield dict(n=i,side=c.upper(),x=x,y=18-y,gtp='ABCDEFGHJKLMNOPQRST'[x]+str(y+1),
                   sgf=chr(97+x)+chr(115-y),captures=len(taken))
def groups():
    for act,(bar,first,last,pattern) in enumerate(SECTIONS):
        n=first
        for j,part in enumerate(pattern.split()):
            for k in part.strip('-'):
                q=(bar+j)*4+('0123'.find(k) if k.isdigit() else 'abc'.index(k)+.5)
                if n==79:q+=.5
                yield act,n,q
                n+=2 if n in PAIRS else 1
        assert n==last+1,(act,n-1,last)
def compose():
    g=list(groups())
    base=list(source_moves())
    probs=json.loads(Path('analysis/logos.json').read_text())['moves']
    ranks=sorted(p['nats'] for p in probs)
    rows=[]
    for j,(act,n,q) in enumerate(g):
        gap=q-(g[j-1][2] if j else 0)
        ahead=(g[j+1][2] if j+1<len(g) else 256)-q
        for i in range(n,n+1+(n in PAIRS)):
            m=base[i-1].copy()
            p=probs[i-1]
            assert m['gtp']==p['coord'] and i==p['n']
            tension=ranks.index(p['nats'])/179
            kind='tap'
            if n in PAIRS:kind='chord'
            elif gap>=1.5 and n not in (1,78,79,176,178):
                kind=('hold' if j%2==1 else 'slide') if n not in (2,3,4) else 'tap'
            if n in (77,180):kind='hold'
            span=0 if kind in ('tap','chord') else min(1.5, gap-.5)
            if n==77 and gap<1.5:kind,span='tap',0
            from phrasing import GESTURES
            kind,span=GESTURES[4].get(i,(kind,span))
            chord=CHORDS[int(q//4)]
            # Each colour has a register. Phrase contour is moved by locality and surprise.
            motif=[1,2,4,3,2,0,1,2, 1,3,2,4,2,1,3,2]
            index=motif[(j+act*2)%16]+int(m['y']<6)-int(m['y']>13)+int(tension>.8)
            if kind=='chord':index=1 if m['side']=='B' else 4
            pitch=SCALE[chord][min(6,max(0,index))]
            pitch={1:62,2:69,3:65,4:74,77:73,78:86,79:63,87:81,91:73,94:77,176:86,178:81,179:77,180:74}.get(i,pitch)
            velocity=int(min(126,71+29*tension+10*(q%4==0)+14*(i in SPECIAL)+7*bool(m['captures'])))
            m.update(act=act+1,beat=q,kind=kind,lead=span,midi=pitch,length=min(ahead,3 if i in (78,180) else 1.5 if i!=77 else .5),
                     velocity=velocity,weight=round(tension,4),cue=SPECIAL.get(i,''))
            rows.append(m)
    with (S/'moves.csv').open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=rows[0].keys());w.writeheader();w.writerows(rows)
    (S/'harmony.json').write_text(json.dumps(CHORDS))
def emit():
    rows=list(csv.DictReader((S/'moves.csv').open()))
    ch=json.loads((S/'harmony.json').read_text())
    notes=[];chart=[]
    mid=mido.MidiFile(ticks_per_beat=480)
    for side,name,program in [('B','Black',11),('W','White',107)]:
        tr=mid.add_track(name)
        tr.append(mido.MetaMessage('set_tempo',tempo=500000))
        tr.append(mido.Message('program_change',channel=int(side=='W'), program=program))
        last=0
        for m in rows:
            if m['side']!=side:continue
            tick=int(float(m['beat'])*480);dur=int(float(m['length'])*480)
            for ty,dt in [('note_on',tick-last),('note_off',dur)]:
                tr.append(mido.Message(ty,channel=int(side=='W'),note=int(m['midi']),velocity=int(m['velocity']),time=dt))
            last=tick+dur
    mid.save(S/'moves.mid')
    for i,(m,expected) in enumerate(zip(rows,source_moves(),strict=True)):
        for k,v in expected.items():assert str(v)==m[k],(k,v,m[k])
        for k in ['n','x','y','act','midi','velocity','captures']:m[k]=int(m[k])
        for k in ['beat','lead','length','weight']:m[k]=float(m[k])
        assert i==0 or m['beat']>=chart[-1]['beat']
        assert m['lead']>=0 and (m['lead']>0)==(m['kind'] in ('slide','hold','flick'))
        m['time']=m['beat']/2;m['start']=m['time']-m['lead']/2
        chart.append(m)
        # Monophonic Ins carries the top line. Both attacks survive in MIDI and game audio.
        if m['kind']!='chord' or m['side']=='W':
            notes.append([str(Fraction(m['beat'])),str(Fraction(m['length'])),m['midi']])
    for i,m in enumerate(chart):
        simultaneous=[r for r in chart if r['time']==m['time']]
        assert len(simultaneous)==(2 if m['kind']=='chord' else 1)
        if i:assert chart[i-1]['time']<=m['start']
    assert len(chart)==180
    from phrasing import decorate
    decorate(4,chart)
    marks={0:'intro',2:'verse',10:'pre-chorus',18:'chorus',26:'interlude',30:'chorus',38:'bridge',46:'pre-chorus',54:'chorus',62:'outro'}
    events=dict(bpm=120,key='Dm',bars=[dict(section=marks[b]) if b in marks else {} for b in range(64)],
                notes=notes,chords=[[i*4,c] for i,c in enumerate(ch)])
    (S/'events.json').write_text(json.dumps(events))
    entry='.tools/YuE/skills/yue2-music/instrumental/scripts/instrumental.py'
    if (S/'prepared').exists(): shutil.rmtree(S/'prepared')
    subprocess.run([sys.executable,entry,'prepare','--events','score/events.json','--id','hakuron-04',
       '--style',STYLE,'--seed','20160313','--output','score/prepared'],check=True)
    from collections import Counter
    print(Counter(x['kind'] for x in chart),[(x['n'],x['time'],x['kind']) for x in chart if x['cue']])
if __name__=='__main__':
    if '--compose' in sys.argv:compose()
    emit()
