# SPDX-License-Identifier: MPL-2.0
"""Verify the decoded distributed file including sample alignment to the original master."""
from pathlib import Path
import csv,sys
from collections import defaultdict
import av,numpy as np,soundfile as sf
from scipy.signal import correlate
p=Path(sys.argv[1] if len(sys.argv)>1 else 'dist/HAKUR-ON_Game4.mp4')
contacts=defaultdict(list)
mobile='Mobile' in p.name
if mobile:
    # tests/phone.gd independently projects every press and drag through the game camera.
    with Path('checks/phone-contacts.csv').open() as trace:
        for row in csv.DictReader(trace):
            contacts[int(row['frame'])].append((int(row['move']),round(float(row['x'])),round(float(row['y']))))
    assert {item[0] for events in contacts.values() for item in events}==set(range(1,181))
    assert sum(len(events) for events in contacts.values())==3105
    checked=0
with av.open(p) as c:
    v=c.streams.video[0]
    a=c.streams.audio[0]
    assert v.frames==7860 and (v.codec_context.width,v.codec_context.height) == ((2400,1080) if mobile else (1600,900))
    assert v.average_rate==60 and a.codec_context.sample_rate==48000
    assert abs(float(a.duration*a.time_base)-131)<.03
    print(v.codec_context.name,a.codec_context.name,v.frames,v.average_rate, float(a.duration*a.time_base))
    v.codec_context.thread_type="AUTO"
    unchanged=0
    max_same=0
    prev=None
    seen=0
    for i,frame in enumerate(c.decode(v)):
        assert abs(frame.time-i/60)<.001
        plane=np.frombuffer(frame.planes[0],dtype=np.uint8).reshape(-1,frame.planes[0].line_size)
        for move,x,y in contacts.get(i,()):
            # The contact has a white center with a dark rim, independent of the board below.
            assert plane[y-3:y+3,x-3:x+3].mean()>200, (i,move,x,y)
            assert np.percentile(plane[y-9:y+9,x-9:x+9],10)<125, (i,move,x,y)
            checked+=1
        y=plane[:frame.height:16,:frame.width:16]
        assert y.max()>45 and y.std()>4
        unchanged=(unchanged+1 if prev is not None and np.array_equal(y,prev) else 0)
        max_same=max(max_same,unchanged)
        prev=y.copy()
        seen+=1
    print('decoded video',seen,'maximum identical frame run',max_same)
    assert seen==v.frames and max_same<=3
    if mobile:
        assert checked==3105
        print('Verified',checked,'contact markers across 180 moves')
with av.open(p) as c:
    sound=np.concatenate([frame.to_ndarray().mean(axis=0) for frame in c.decode(audio=0)])
master,sr=sf.read('.tools/master.wav',dtype='float32')
master=master.mean(axis=1)
offsets=[]
for start in range(0,128,2):
    slice_=slice(start*sr,(start+2)*sr)
    x=sound[slice_]; y=master[slice_]
    cr=correlate(x,y,mode='same',method='fft')
    dt=int(np.argmax(cr)-len(cr)//2)
    offsets.append(dt)
    assert abs(dt)<100 and np.isfinite(x).all() and np.std(x)>.001
print('AAC alignment (samples) min',min(offsets),'max',max(offsets))
print('Video file passed, 131 seconds with full 128-second score')
