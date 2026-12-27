# SPDX-License-Identifier: MPL-2.0
"""The choreography is keyed by historical move number, never by a screen pixel."""
from pathlib import Path
from sgfmill import boards
import json

# Special hand movements consume the rest BEFORE the original landing beat.
GESTURES = {
    1: {102:('slide',1.5)},
    2: {37:('flick',1.5)},
    3: {151:('slide',2.0)},
    4: {**{j:('flick',1 if j in (3,13,29,55,79,98,133,157,170,178) else 2/3)
           for j in (3,8,13,24,29,38,46,55,62,72,79,86,92,98,109,118,126,133,147,157,163,170,178)},
        78:('hold',2.)},
    5: {180:('hold',2.25)}
}

def decorate(k, chart):
    board=boards.Board(19)
    for m in chart:
        pos=(18-m['y'],m['x'])
        side=m['side'].lower()
        if m['kind']=='slide':
            # Approach along an open lane. At close range count the friendly
            # chains that this point unites and the enemy liberties it removes.
            y,x=pos
            enemy=[]; ally=[]; near=[]; danger=0
            for dy in range(-3,4):
                for dx in range(-3,4):
                    a,b=y+dy,x+dx
                    if not(0<=a<=18 and 0<=b<=18): continue
                    color=board.get(a,b)
                    if not color:continue
                    near.append((dx,dy,color))
                    if abs(dx)+abs(dy)!=1:continue
                    chains=ally if color==side else enemy
                    if any((a,b) in group for group in chains):continue
                    remaining=[(a,b)]; group=set(); liberties=set()
                    while remaining:
                        point=remaining.pop()
                        if point in group:continue
                        group.add(point)
                        row,col=point
                        for r,c in ((row+1,col),(row-1,col),(row,col-1),(row,col+1)):
                            if not (0<=r<=18 and 0<=c<=18):continue
                            adj=board.get(r,c)
                            if adj==color:remaining.append((r,c))
                            if not adj:liberties.add((r,c))
                    chains.append(group)
                    if color!=side and len(liberties)==2:danger+=1
            if (k,m['n'])==(1,102):shape='glissando'
            elif (k,m['n'])==(3,151):shape='coil'
            elif m['captures']:shape='hook'
            elif danger or len(enemy)>1:shape='cut'
            elif len(ally)>1:shape='bridge'
            elif (m['time']-m['start']<=.43 or m['weight']<.29) and len(ally)<2:shape='line'
            elif enemy:shape='dodge'
            elif len(near)>=5:shape='weave'
            elif len(near)>1 and any(t[2]!=side for t in near):shape='arc'
            else:shape='line'
            force=sum((dx*(9-y)-dy*(9-x))*(1 if color==side else -1)/(dx*dx+dy*dy) for dx,dy,color in near)
            m['route']=shape
            m['bend']=1 if force>=0 else -1
        board.play(*pos,side)
    Path(f"assets/stage/chart{'' if k==4 else k}.json").write_text(json.dumps(chart,ensure_ascii=False,indent=1))

if __name__=='__main__':
    import csv
    from collections import Counter
    for k in range(1,6):
        suffix=str(k) if k!=4 else ''
        path=Path('score')/('g'+suffix if suffix else '')/'moves.csv'
        rows=list(csv.DictReader(path.open()))
        chart=json.loads(Path(f'assets/stage/chart{suffix}.json').read_text())
        bpm=json.loads(Path(f'assets/stage/match{k}.json').read_text())['bpm']
        for i,(kind,lead) in GESTURES[k].items():
            n=chart[i-1]
            assert n['kind']!='chord'
            n.update(kind=kind,lead=lead,start=(float(n['beat'])-lead)*60/bpm)
            assert n['start']-chart[i-2]['time']>=.14,(i,n['start'],chart[i-2]['time'])
            rows[i-1].update(kind=kind,lead=lead)
        with path.open('w',newline='') as f:
            wr=csv.DictWriter(f,fieldnames=rows[0]);wr.writeheader();wr.writerows(rows)
        decorate(k,chart)
        print(k,Counter(n['route'] for n in chart if 'route' in n))
