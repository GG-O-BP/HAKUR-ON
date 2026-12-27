# SPDX-License-Identifier: MPL-2.0
"""The four independent musical settings. Bar numbers are zero-based, moves are one-based."""
from pathlib import Path
from fractions import Fraction
from sgfmill import sgf,boards
import json,math,csv,mido,subprocess,sys,random,shutil
from collections import Counter
def opus(name,genre,bpm,meter,bars,key,hero,style,first,starts,chapters,cues,changes,motif,programs,colors,seed):
    return locals()
CAT={
1:opus('청람의 밤','BRASS SWING',90,4,48,'Bb',102,
 'Instrumental intimate late night smoky acoustic swing jazz club, lazy swung eighths, 90 bpm, walking upright bass, brushed snare and ride cymbal, muted trumpet trades solos with husky tenor saxophone, playful syncopated comping jazz piano, growling big band horn stabs then hushed stop time, warm analogue tape',
 [1,22,44,65,84,102,126,146,172],[2,7,12,17,22,26,33,38,44],
 '개장 문답 뒷골목 조율 숨바꼭질 침입 추격 두점 새벽',
 {1:'첫 대면',7:'낯선 별',41:'당김음',77:'외줄',102:'우변 침입',139:'첫 따냄',146:'두 점',175:'막간',183:'한 점',186:'마지막 잔'},
 ['Bb6 G7 Cm7 F7 Bbmaj7','Dm7 G7 Cm7 F7 Bb6','Ebmaj7 Ebdim7 Bb6 G7 Cm7','Fm7 Bb7 Ebmaj7 Ebm7 Bb6','Dm7 Db7 Cm7 F7','Ab7 G7 Cm7 F7 Bbmaj7 D7 Gm7','Gm7 C7 Cm7 F7 Bb6','Eb6 Edim7 Dm7 G7 Cm7 F7','Bb6 G7 Cm7 Bb6'],
 [1,3,4,3,2,0,1,2,4,2,3,1,0,1,0,2],(66,59),'09243d e99452 104466 eeb946 493457 e58138 2d4374 b23844 1b6372',20160309),
2:opus('다섯 번째 선','ACID TRANCE',150,4,80,'F#m',37,
 'Psytrance, high energy acid techno rave dance track, relentless 150 bpm, loud pounding four-on-the-floor kick drum throughout, rolling offbeat sub-bass, metallic open hi hats, gated sawtooth synth arpeggios, sharp acid filter twists, machine rhythm, euphoric build and massive dancefloor drop. Instrumental, no singing, no vocals, no spoken words.',
 [1,18,37,59,84,108,140,170,196],[3,9,15,25,34,42,53,64,73],
 '궤도 위성 오선 가속 교차 중력 극광 광속 잔광',
 {1:'점화',18:'교신',37:'오선 어깨짚기',59:'첫 포획',72:'회신',107:'인력',156:'궤도 이탈',176:'점멸',205:'교환',206:'두 점',211:'귀환'},
 ['F#m F#m D E','Bm D E C#7','F#m A E D F#m E D C#7','F#m E Bm D','A E F#m D','D E C#m F#m','Bm F#m D E','F#m A Bm C#7','D E C#m F#m F#m E F#m'],
 [0,3,1,4,0,2,3,1,0,3,2,5,1,4,2,3],(81,98),'10125c 1759a0 522398 1154b6 093d6a 5939c7 147dae 8b238b 16347c',3715037),
3:opus('패의 회랑','CHAMBER WALTZ',100,3,72,'Gm',151,
 'Instrumental gothic acoustic chamber waltz in three four, G harmonic minor, elegant Viennese ballroom, poignant oboe against solo bowed cello, delicate harpsichord flourishes, pizzicato string quartet on beats two and three, haunting vibrato violin and portamento, contrapuntal development from fragile to tempestuous, natural concert hall reverb, strictly orchestral',
 [1,21,44,64,76,101,123,151,167],[2,10,19,27,32,42,50,60,66],
 '촛불 거울 미로 속삭임 갈림길 역광 추격 패싸움 종소리',
 {1:'서곡',28:'그림자',52:'거울상',76:'첫 따냄',120:'엇갈림',151:'끝없는 패',154:'되잡기',160:'교차',166:'패의 고리',172:'반향',175:'마지막 패',176:'종지'},
 ['Gm D7 Gm Cm F Bb Adim D7','Gm Cm D7 Gm Bb F Gm D7 Gm','Eb Bb Cm Gm Adim D7 Gm G7','Cm F Bb Eb D7','Gm Gm Eb F Bb D7 Gm Cm Adim D7','Bb F Cm Gm Eb Cm D7 Gm','Cm Gm D7 Gm G7 Cm D7 Eb Adim D7','Gm D7 Gm D7 Eb F','Gm Cm Gm D7 Gm Gm'],
 [4,3,2,1,2,0,3,2,1,2,3,4,5,3,2,0,1,3],(42,68),'3a183e 63334e 462458 341554 6d243a 775531 5b2847 741531 4a2049',20160312),
5:opus('최후의 화산','PROGRESSIVE METAL',180,4,108,'Em',180,
 'Instrumental progressive speed metal, 180 bpm, gritty palm muted low distorted dual electric guitars, galloping thrash riffs with jagged odd accents, tight real double kick drums, snare and screaming cymbals, fretless bass, twin lead guitar harmony, sudden half time breakdown, virtuosic high gain guitar solo, colossal last power chord, raw live rock energy',
 [1,26,50,78,112,146,180,217,256],[3,12,21,32,44,56,69,82,96],
 '마찰 불씨 균열 분출 질주 단층 폭발 잿더미 여명',
 {1:'결전',26:'마찰',50:'균열',67:'첫 따냄',116:'용암',146:'두 점',159:'충돌',160:'재점화',180:'다섯 점',217:'분화구',240:'두 갈래',271:'네 점',280:'긴 작별'},
 ['Em Em C D Em Em F Em','Em G F Em D C B7 Em','C D Em Em F Em B7 Em','Em F G Em C D B7 Em','Am Em C G D Em F Em','Em Em D Em C B7 Em F','Em F Em Bb Em D C B7','G D Em C Am C B7 Em','Em D C Em F G C D Em B7 Em Em'],
 [0,0,2,1,0,3,0,0,4,0,1,0,2,0,5,4,1,0,3],(30,29),'471515 643420 6a1e0e 87200f 41253a 6a340f 9a1d0b 532914 37273a',20160315)
}
def moves(k):
    game=sgf.Sgf_game.from_bytes(Path(f'assets/stage/game{k}.sgf').read_bytes())
    b=boards.Board(19)
    for i,node in enumerate(game.get_main_sequence()[1:],1):
        c,(y,x)=node.get_move()
        before=len(b.list_occupied_points())
        assert b.get(y,x)==None and c=='bw'[(i-1)%2]
        b.play(y,x,c)
        yield dict(n=i,side=c.upper(),x=x,y=18-y,gtp='ABCDEFGHJKLMNOPQRST'[x]+str(y+1),sgf=chr(97+x)+chr(115-y),captures=before+1-len(b.list_occupied_points()))
def chord(s):
    root=s[0]+(s[1] if len(s)>1 and s[1] in 'b#' else '')
    q=s[len(root):]
    r={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}[s[0]]+('#' in root)-('b' in root)
    return r,[0,3 if q in ('m','dim','m7') else 4,6 if q=='dim' else 7,11 if q=='maj7' else 10 if '7' in q else 9 if q=='6' else 12]
def compose(k):
    cfg=CAT[k]; b=cfg['meter']; bpm=cfg['bpm']; rng=random.Random(cfg['seed'])
    path=Path(f'score/g{k}');path.mkdir(exist_ok=True)
    rows=list(moves(k));feats=json.loads(Path(f'analysis/g{k}/logos.json').read_text())['moves'];ranks=sorted(p['nats'] for p in feats)
    assert len(feats)==len(rows)
    bars=cfg['starts']+[cfg['bars']];idx=cfg['first']+[len(rows)+1];ch=[cfg['changes'][0].split()[0]]*bars[0]
    gs=[]
    for act in range(9):
        seq=cfg['changes'][act].split()
        ch.extend(seq[j%len(seq)] for j in range(bars[act+1]-bars[act]))
        a,z=idx[act:act+2]
        pairs=set()
        cand=[]
        for n in range(a+1,z-1):
            if n in cfg['cues'] or n+1 in cfg['cues']:continue
            m,l=rows[n-1:n+1]
            d=math.dist((m['x'],m['y']),(l['x'],l['y']))
            if d>=3.5:cand.append((rng.random()+min(d,10)*.065,n))
        for _,n in sorted(cand,reverse=True):
            if len(pairs)>=(z-a)*(.15 if k==1 else .125 if k!=3 else .09):break
            if not any(abs(n-other)<3 for other in pairs):pairs.add(n)
        group=[(i,i in pairs) for i in range(a,z) if i-1 not in pairs]
        # Weights shape phrasing and leave a rest on each side of the chosen move.
        patterns={1:[1.25,.75,1,1,.5,1.5,1.75,.75],2:[2,1,1,2,1,1,1,1,2,2,2,1],3:[1,1,1,1.5,.5,1,2,1,1],5:[2,1,1,1,2,1,2,1,2,2,1,1,1]}
        pat=patterns[k]
        w=[pat[(j+act*3)%len(pat)]*(1.3 if pair else 1) for j,(i,pair) in enumerate(group)]
        start=bars[act]*b;end=bars[act+1]*b
        if a==cfg['hero']:w[0]=0;start+=b*.75
        if z==cfg['hero']:end-=b*.65
        if act==8:end-=b
        total=(end-start);prev=-100
        for j,(i,pair) in enumerate(group):
            at=start+total*sum(w[:j])/sum(w)
            if i==cfg['hero']:at=bars[act]*b
            step=.25 if k==1 else .5
            spacing={1:.5,2:1,3:.5,5:1}[k]
            q=max(prev+spacing,min(round(at/step)*step,math.floor((end-(len(group)-j)*spacing)/step)*step))
            if act==8 and j==len(group)-1:q=(bars[-1]-1)*b
            assert not gs or q-gs[-1][0]>=spacing,(k,i,q)
            gs.append((q,i,pair,act));prev=q
    for j,(q,i,pair,a) in enumerate(gs):
        gap=q-(gs[j-1][0] if j else 0)
        ahead=(gs[j+1][0] if j+1<len(gs) else cfg['bars']*b)-q
        kind='tap';span=0
        if pair:kind='chord'
        elif i>3 and i!=cfg['hero'] and not (k in (2,5) and i==cfg['hero']+1) and gap*60/bpm>=.59:
            kind=['flick','hold','slide','flick','slide','hold','hold'][(j+2*a+k)%7]
            if i==len(rows):kind='hold'
            if i in cfg['cues'] and i!=len(rows):kind='flick'
            span=min(gap-({1:.5,2:1,3:.5,5:1}[k]),round((.40 if kind=='flick' else .8)*bpm/60*4)/4)
            if kind=='flick':span=round(.4*bpm/60*4)/4
            if span*60/bpm<.28 or (gap-span)*60/bpm<.18:kind,span='tap',0
        root,tones=chord(ch[int(q//b)])
        for n in range(i,i+1+pair):
            m=rows[n-1];p=feats[n-1]
            assert m['gtp']==p['coord'] and p['n']==n
            w=ranks.index(p['nats'])/(len(rows)-1)
            mot=cfg['motif'];d=mot[(j+a*(k+1))%len(mot)]
            if a in (3,7):d=5-d
            if pair:d=0 if n%2 else 4
            if n==cfg['hero']:d=6
            pitch={1:55,2:58,3:55,5:45}[k]+((root-{1:7,2:10,3:7,5:9}[k])%12)
            arp=sorted(set(tones+[12,12+tones[1],12+tones[2],24]))
            pitch+=arp[min(d,len(arp)-1)]
            if w>.86 and not pair and pitch<72:pitch+=12
            if k==1 and j%6==5:pitch-=1
            vel=min(125,int(66+25*w+9*(q%b==0)+16*(n in cfg['cues'])+7*bool(m['captures'])+5*(k==5)))
            from phrasing import GESTURES
            kind,span=GESTURES[k].get(n,(kind,span))
            m.update(act=a+1,beat=q,kind=kind,lead=span,midi=pitch,length=min(ahead,(b*.75 if n==cfg['hero'] or n==len(rows) else (1.5 if kind=='hold' else {1:.75,2:.5,3:1,5:.75}[k]))),velocity=vel,weight=round(w,4),cue=cfg['cues'].get(n,''))
    with (path/'moves.csv').open('w',newline='') as f:
        wr=csv.DictWriter(f,fieldnames=rows[0]);wr.writeheader();wr.writerows(rows)
    (path/'harmony.json').write_text(json.dumps(ch))
def emit(k):
    cfg=CAT[k];path=Path(f'score/g{k}');bpm=cfg['bpm'];b=cfg['meter'];duration=cfg['bars']*b*60/bpm
    chart=list(csv.DictReader((path/'moves.csv').open()))
    def rat(x):return str(Fraction(x))
    for j,(m,orig) in enumerate(zip(chart,moves(k),strict=True)):
        for key in orig:assert m[key]==str(orig[key])
        for key in ('n','act','midi','velocity','x','y','captures'):m[key]=int(m[key])
        for key in ('beat','length','lead','weight'):m[key]=float(m[key])
        m['time']=m['beat']*60/bpm;m['start']=(m['beat']-m['lead'])*60/bpm
        assert j==0 or chart[j-1]['time']<=m['start']
        assert (m['lead']>0)==(m['kind'] in ('hold','slide','flick'))
    for m in chart:assert sum(r['time']==m['time'] for r in chart)==1+(m['kind']=='chord')
    mid=mido.MidiFile(ticks_per_beat=480)
    for c in range(2):
        tr=mid.add_track(['Black','White'][c])
        tr.append(mido.MetaMessage('set_tempo',tempo=mido.bpm2tempo(bpm)))
        tr.append(mido.MetaMessage('time_signature',numerator=b,denominator=4))
        tr.append(mido.Message('program_change',channel=c,program=cfg['programs'][c]))
        last=0
        for m in chart[c::2]:
            tick=round(m['beat']*480);dur=round(m['length']*480)
            for ty,dt in [('note_on',tick-last),('note_off',dur)]:
                tr.append(mido.Message(ty,channel=c,note=m['midi'],velocity=m['velocity'],time=dt))
            last=tick+dur
    mid.save(path/'moves.mid')
    marks=dict(zip([0]+cfg['starts'],'intro verse pre-chorus chorus verse interlude chorus bridge chorus outro'.split()))
    notes=[[rat(m['beat']),rat(m['length']),m['midi']] for m in chart if m['kind']!='chord' or m['side']=='W']
    ch=json.loads((path/'harmony.json').read_text())
    events=dict(bpm=bpm,key=cfg['key'],bars=[dict(meter=f'{b}/4',section=marks[i]) if i in marks else {} for i in range(cfg['bars'])],notes=notes,chords=[[i*b,c] for i,c in enumerate(ch)])
    (path/'events.json').write_text(json.dumps(events))
    entry='.tools/YuE/skills/yue2-music/instrumental/scripts/instrumental.py'
    dest=path/'prepared'
    if dest.exists():shutil.rmtree(dest)
    subprocess.run([sys.executable,entry,'prepare','--events',str(path/'events.json'),'--id',f'hakuron-0{k}','--style',cfg['style']+('' if k==2 else ', no vocals'),'--seed',str(cfg['seed']),'--output',str(dest)],check=True,stdout=subprocess.DEVNULL)
    from phrasing import decorate
    decorate(k,chart)
    starts=[0.]+[chart[n-1]['time' if n==cfg['hero'] else 'start'] for n in cfg['first'][1:]]
    meta={key:cfg[key] for key in ('name','genre','bpm','meter','hero','colors')}
    meta.update(duration=duration,starts=starts,names=cfg['chapters'].split(),total=len(chart),winner='흑' if k==2 else '백')
    for name,thing in [('match',meta),('chart',chart)]:
        Path(f'assets/stage/{name}{k}.json').write_text(json.dumps(thing,ensure_ascii=False,indent=1))
    if k==2:
        req=dest/'request.json'
        prepared=json.loads(req.read_text())
        prepared['style']=cfg['style']
        req.write_text(json.dumps(prepared,ensure_ascii=False,indent=2))
        (dest/'prompt.txt').write_text(cfg['style']+'\n')
    print(k,len(chart),Counter(m['kind'] for m in chart),duration,chart[cfg['hero']-1]['gtp'],chart[cfg['hero']-1]['time'])
if __name__=='__main__':
    for arg in sys.argv[1:]:
        if not arg.isnumeric():continue
        if '--compose' in sys.argv:compose(int(arg))
        emit(int(arg))
