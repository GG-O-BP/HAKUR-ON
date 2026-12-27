# SPDX-License-Identifier: MPL-2.0
"""Verify the mobile capture against the chart, the touch trace and the complete audio master."""
import csv,sys,json,math
from pathlib import Path
from collections import defaultdict
import av,numpy as np,soundfile as sf
from scipy.signal import correlate
k=int(sys.argv[1]) if len(sys.argv)>1 else 4
assert 1<=k<=5
suffix='' if k==4 else str(k)
p=Path(sys.argv[2] if len(sys.argv)>2 else ('dist/HAKUR-ON-Mobile.mp4' if k==4 else f'dist/HAKUR-ON-Game{k}-Mobile.mp4'))
meta=json.load(open(f'assets/stage/match{k}.json'))
chart=json.load(open(f'assets/stage/chart{suffix}.json'))
length=meta['duration']+3
contacts=defaultdict(list); spans=defaultdict(list)
with Path(f'checks/phone-{k}.csv').open() as trace:
    for row in csv.DictReader(trace):
        i,num=int(row['frame']),int(row['move'])
        contacts[i].append((num,round(float(row['x'])),round(float(row['y']))))
        spans[num].append(i)
assert set(spans)==set(range(1,len(chart)+1))
for m in chart:
    f=spans[m['n']]
    assert abs(f[0]-60*m['start'])<=1.00001,(m['n'],f[0])
    if m['kind']=='flick':
        assert len(f)==7 and f[-1]==f[0]+6
    elif m['kind'] in ('hold','slide'):
        assert abs(f[-1]-60*m['time'])<=1.00001
    else:assert len(f)==1
    assert f==list(range(f[0],f[-1]+1))
checked=0
with av.open(p) as c:
    v=c.streams.video[0];a=c.streams.audio[0]
    assert v.frames==round(length*60) and (v.codec_context.width,v.codec_context.height)==(2400,1080)
    assert v.average_rate==60 and a.codec_context.sample_rate==48000
    assert abs(float(a.duration*a.time_base)-length)<.03
    print('Game',k,v.codec_context.name,a.codec_context.name,v.frames,v.average_rate, float(a.duration*a.time_base))
    v.codec_context.thread_type="AUTO"
    v.codec_context.thread_count=5
    unchanged=0;max_same=0;prev=None;seen=0
    for i,frame in enumerate(c.decode(v)):
        assert abs(frame.time-i/60)<.001
        plane=np.frombuffer(frame.planes[0],dtype=np.uint8).reshape(-1,frame.planes[0].line_size)
        for move,x,y in contacts.get(i,()):
            assert plane[y-3:y+3,x-3:x+3].mean()>200,(i,move,x,y)
            assert np.percentile(plane[y-9:y+9,x-9:x+9],10)<125,(i,move,x,y)
            checked+=1
        y=plane[:frame.height:16,:frame.width:16]
        assert y.max()>45 and y.std()>4
        unchanged=(unchanged+1 if prev is not None and np.array_equal(y,prev) else 0)
        max_same=max(max_same,unchanged)
        prev=y.copy();seen+=1
    print('decoded video',seen,'maximum identical frame run',max_same)
    assert seen==v.frames and max_same<=3 and checked==sum(map(len,spans.values()))
    print('Verified',checked,'contact markers across',len(chart),'moves')
with av.open(p) as c:
    sound=np.concatenate([frame.to_ndarray().mean(axis=0) for frame in c.decode(audio=0)])
master,sr=sf.read(f'.tools/master{suffix}.wav',dtype='float32')
master=master.mean(axis=1)
assert len(master)==round(sr*meta['duration'])
offsets=[]
for start in range(0,len(master),2*sr):
    wnd=slice(start,min(len(master),start+sr*2))
    x=sound[wnd]; y=master[wnd]
    cr=correlate(x,y,mode='same',method='fft')
    dt=int(np.argmax(cr)-len(cr)//2)
    offsets.append(dt)
    assert abs(dt)<100 and np.isfinite(x).all() and np.std(x)>.0005
print('AAC alignment (samples) min',min(offsets),'max',max(offsets))
print('Verified',length,'seconds,',len(offsets),'audio windows')
