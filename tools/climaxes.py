# SPDX-License-Identifier: MPL-2.0
"""Original orchestral parts for the lead-in, landing and answer to each key move.
The MIDI files use song time. Only the short solo sections are rendered here.
Use the system FluidSynth runtime. No recorded song or SoundFont is distributed."""
import os,ctypes as C,json
from pathlib import Path
import numpy as np, mido
from scipy.signal import butter,sosfilt,fftconvolve
from scipy.ndimage import maximum_filter1d,gaussian_filter1d
R=48000
TAU=np.pi*2
FONT=os.getenv('HAKUR_SF2','/usr/share/sounds/sf2/TimGM6mb.sf2')
def performance(k,meta,hero):
    from matches import chord
    meter=meta['meter']; bpm=meta['bpm']
    folder=Path('score')/('' if k==4 else f'g{k}')
    chords=json.loads((folder/'harmony.json').read_text())
    focus=round(hero*bpm/60)
    pivot=focus//meter
    events=[]
    def ev(t,chan,typ,**kw):
        events.append((round((focus+t)*480),mido.Message(typ,channel=chan,**kw)))
    def note(ch,t,n,l,v):
        ev(t,ch,'note_on',note=n,velocity=min(127,round(v)))
        ev(t+l,ch,'note_off',note=n,velocity=0)
    def cc(ch,t,i,v):
        ev(t,ch,'control_change',control=i,value=round(v))
    def layer(ch,program,pan,vol):
        ev(-focus,ch,'program_change',program=program)
        cc(ch,-focus,10,pan);cc(ch,-focus,7,vol)
        cc(ch,-focus,91,36)
    def swell(ch,t,len_beats,v1,v2):
        for j in range(33):
            cc(ch,t+len_beats*j/32,11,v1+(v2-v1)*j/32)
    def stack(ch,t,ns,l,v,strum=.006):
        for j,n in enumerate(ns):note(ch,t+j*strum,n,l-j*strum,v-j)
    def run(ch,t,ns,step,v,w):
        for j,n in enumerate(ns):
            note(ch,t+step*j,n,step*.94,v+(w-v)*j/max(1,len(ns)-1))
    layer(9,0,64,110)
    if k==1:
        # An anacrusis across the section, answering brass, and a spread Ab9.
        for c,program,pan,v in [(0,65,32,99),(1,57,80,101),(2,56,52,103),(3,61,74,94),(4,0,93,103),(5,32,48,106)]:
            layer(c,program,pan,v)
        for j in range(-4,5):
            q=j*4;root,tones=chord(chords[pivot+j]);r=48+root
            if r>=56:r-=12
            if j<0:
                run(0,q,[r+12,r+tones[1]+12,r+tones[2]+12],2/3,59+7*(j+4),80+7*(j+4))
                for b in (2,2.67,3.33):
                    if q+b>-.8:continue
                    stack(4,q+b,[r+t+12 for t in tones[:4]],.32,78)
                    note(1,q+b,r+7,.31,83)
            else:
                for b in (0,1.66,2.66,3.66):
                    if j==0 and b==0:continue
                    stack(4,q+b,[r+12+t for t in tones[:4]],.255,84)
                    if b==2.66:note(9,q+b,38,.23,97)
                for b in range(4):note(5,q+b,r+[0,4,7,6][b]-12,.96,96)
        for c in (1,2,3):swell(c,-4,3.63,36,127)
        run(2,-3.3,[65,67,69,72,75,79,81,84],.33,68,119)
        stack(3,0,[44,51,60,66,70,75],1.56,115,.021)
        for c,pitches in [(0,[63,66,68,70,71,74,72,70,67,63,65,68,72]),(1,[51,54,56,58,59,62,60,58,55,51,53,56,60]),(2,[75,78,80,82,83,86,84,82,79,75,77,80,84])]:
            for i,t in enumerate([0,1.66,2.,2.67,4,5.,7.67,8.,9.67,10.,12.,13.67,15.]):
                note(c,t,pitches[i],1.46 if i in (0,5,7,10) else .29 if i in (1,3,6,8) else .61,111 if i in (0,4,7,10) else 89)
        note(9,0,49,2,122);note(9,7.67,57,2,91)
    elif k==2:
        # A rising snare subdivision against five apertures, then half-bar answers.
        layer(0,81,27,110);layer(1,88,98,103);layer(2,38,72,113);layer(3,98,41,92)
        for j in range(-5,7):
            q=j*4;root,tones=chord(chords[pivot+j]);r=48+root
            if r>57:r-=12
            if j<0:
                stack(1,q,[r+12+x for x in tones[:3]],3.36,91)
                for l in range(8 if j<-1 else 6):
                    note(3,q+l*.5,r+24+tones[(l+2)%3],.38,82)
            else:
                for b in range(4):
                    note(9,q+b,36,.38,121)
                    note(9,q+b+.5,46,.18,79)
                    note(2,q+b+.18,r-12,.69,108)
                    stack(0,q+b+.18,[r+12+t for t in tones[:3]],.74,100)
                stack(1,q,[r+t for t in tones[:3]],3.89,112)
                run(3,q,[r+24+tones[p] for p in (2,1,0,2,1,2,0,1)],.5,91,89)
        for i in range(40):
            p=i/40
            note(9,-11.8+11.08*(2*p-p*p),38,.13,42+73*p)
        note(9,0,57,1.8,124)
    elif k==3:
        # A violin suspended above the counter-rotating bass and a harp glissando.
        for c,pr,pan,v in [(0,48,34,111),(1,42,86,96),(2,46,64,110),(3,68,75,108),(4,45,96,94),(5,40,42,91)]:
            layer(c,pr,pan,v)
        for j in range(-5,7):
            q=j*3;root,tones=chord(chords[pivot+j]);r=48+root
            if r>57:r-=12
            if j<-1 or j>=0:
                note(1,q,r-12,2.86,99)
                stack(0,q,[r,r+7,r+12+tones[1]],2.94,99)
                for l in (1,2):stack(4,q+l,[r+12+t for t in tones[:3]],.49,72)
                run(2,q,[r+12+tones[i] for i in [0,1,2,1,2,0]],.5,84,70)
        swell(0,-15,12,17,101);swell(0,-2,2,31,127);swell(0,13,5,127,12)
        for c in (1,5):swell(c,-6,5.7,54,122)
        run(2,-2.82,[50,54,57,60,62,66,69,72,74,78,81,84],.19,58,120)
        note(5,-3,78,2.43,89)
        for i,(t,n,l) in enumerate([(0,79,2.35),(2.5,82,.46),(3,81,1.54),(4.5,78,1.43),(6,74,2.55),(8.5,79,.4),(9,81,1.35),(10.5,78,1.41),(12,79,1.94),(14,82,.87),(15,81,2.72)]):
            note(5,t,n,l,119-i*2);note(3,t,n-12,l,92)
        note(9,0,49,1.8,85)
    elif k==4:
        # D minor opens into Eb then resolves via Bb and C. Paired bowed lines
        # answer the high D of White 78. The low choir sustains across the cut.
        for c,pr,pan,v in [(0,48,39,108),(1,49,90,97),(2,52,68,110),(3,60,49,106),(4,107,99,116),(5,47,63,108),(6,40,30,86),(7,53,87,98)]:
            layer(c,pr,pan,v)
        for j in range(-4,6):
            q=j*4;root,tones=chord(chords[pivot+j]);r=48+root
            if r>57:r-=12
            if j<0:
                for c in (0,1,2):
                    stack(c,q,[r-12,r+tones[1],r+7],3.45 if j==-1 else 3.97,92)
                if j<-1:note(5,q,r-12,1.8,68)
            else:
                stack(0,q,[r,r+7,r+12+tones[1],r+19],3.93,110)
                stack(1,q,[r-12,r+tones[1],r+12],3.99,105)
                stack(2,q,[r-12,r,r+7,r+12+tones[1]],3.93,105)
                stack(7,q,[r+7,r+12],3.94,103)
                for b in ([0,3.5] if j==0 else [0,1.5,2.75,3.5]):
                    note(5,q+b,r-12,.81,122 if b==0 else 86)
                    note(9,q+b,41,.62,111 if b==0 else 83)
                for b in [0.,.75,1.5,2.,2.75,3.5]:
                    note(4,q+b,r+12+tones[int(b*4)%3],.71,97)
        for ch in (0,1,2):
            swell(ch,-16,10.3,12,68);swell(ch,-5.7,5.2,25,124);swell(ch,16,6,127,21)
        run(4,-4.25,[45,52,57,61,64,69,73,76,81,85],.36,71,119)
        for t,n,length in [(0,86,3.45),(3.5,81,.46),(4,79,1.92),(6,75,1.95),(8,77,2.87),(11,74,.93),(12,76,1.4),(13.5,79,2.39),(16,81,3.64)]:
            note(6,t,n,length,102)
            note(3,t,n-12,length,113 if t==0 else 93)
        for t,p in [(0,49),(4.5,52),(8,57),(16,49)]:note(9,t,p,2,111 if not t else 83)
    else:
        # Muted unison launches five rising attacks. The low strings answer in 3+3+2.
        for c,pr,pan,v in [(0,30,16,104),(1,29,109,105),(2,34,65,112),(3,61,69,101),(4,48,36,101),(5,30,85,102)]:
            layer(c,pr,pan,v)
        for j in range(-6,8):
            q=j*4;root,tones=chord(chords[pivot+j]);r=48+root
            if r>56:r-=12
            if j<0:
                stack(4,q,[r-12,r+7,r+12],3.48 if j==-1 else 3.96,102)
                continue
            for b in (0,1.5,3.):
                note(2,q+b,r-12,.8,122)
                for ch in [0,1]:stack(ch,q+b+.018*ch,[r-12,r-5,r],1.16 if b==0 else .59,106)
            for b in range(8):
                note(9,q+b*.5,36,.26,121 if b%3==0 else 88)
            note(9,q+2,38,.58,121)
            if j%2==0:note(9,q,57,2.4,116)
            if j in (0,2,4):stack(3,q,[r,r+7,r+12],2.89,108)
            note(5,q,[76,77,79,82,83,81,79,78][j],3.54,109)
        swell(4,-24,22,19,119)
        for j in range(16):note(9,-8+j*.45,[41,43,45,47][j//4],.35,45+j*5)
        for j in range(5):note(9,j*.1875,41+j*2,.34,126)
    events.sort(key=lambda e:e[0])
    midi=mido.MidiFile(ticks_per_beat=480)
    track=midi.add_track(f'HAKUR:ON {k} - move {meta["hero"]}')
    track.append(mido.MetaMessage('set_tempo',tempo=mido.bpm2tempo(bpm)))
    track.append(mido.MetaMessage('time_signature',numerator=meter,denominator=4))
    last=0
    for t,msg in events:
        track.append(msg.copy(time=t-last));last=t
    return midi

def read_part(k,meta,hero):
    path=Path('score')/('' if k==4 else f'g{k}')/'spotlight.mid'
    midi=mido.MidiFile(path)
    bpm=meta["bpm"]
    # The chart clock owns tempo. Exported type 0 or type 1 files share this grid.
    tick=0
    focus=hero*bpm/60
    events=[]
    for msg in mido.merge_tracks(midi.tracks):
        tick+=msg.time
        if msg.is_meta:continue
        if msg.type not in ('note_on','note_off','control_change','program_change'):
            raise ValueError(f'{path}: unsupported MIDI event {msg.type}')
        if msg.type=='note_on' and not msg.velocity:
            msg=mido.Message('note_off',channel=msg.channel,note=msg.note,velocity=0)
        events.append(((tick/midi.ticks_per_beat-focus)*60/bpm,msg))
    return events

def render(events,seconds):
    dll=C.CDLL('libfluidsynth.so.3')
    ptr=C.c_void_p;B=C.c_char_p;I=C.c_int;F=C.c_double
    def fn(name,result,*args):
        func=getattr(dll,name);func.argtypes=args;func.restype=result
        return func
    settings=fn('new_fluid_settings',ptr)()
    fn('fluid_settings_setnum',I,ptr,B,F)(settings,b'synth.sample-rate',R)
    fn('fluid_settings_setnum',I,ptr,B,F)(settings,b'synth.gain',.68)
    fn('fluid_settings_setint',I,ptr,B,I)(settings,b'synth.threadsafe-api',0)
    synth=fn('new_fluid_synth',ptr,ptr)(settings)
    assert fn('fluid_synth_sfload',I,ptr,B,I)(synth,FONT.encode(),1)>=0
    process=fn('fluid_synth_write_float',I,ptr,I,ptr,I,I,ptr,I,I)
    on=fn('fluid_synth_noteon',I,ptr,I,I,I)
    off=fn('fluid_synth_noteoff',I,ptr,I,I)
    cc=fn('fluid_synth_cc',I,ptr,I,I,I)
    prog=fn('fluid_synth_program_change',I,ptr,I,I)
    x=np.zeros((seconds*R,2),'f');a=0
    for t,m in events+[(seconds,None)]:
        b=min(len(x),max(0,round((12+t)*R)))
        if b>a:
            block=x[a:b].ctypes.data
            process(synth,b-a,block,0,2,block,1,2)
            a=b
        if not m:break
        if m.type=='note_on':on(synth,m.channel,m.note,m.velocity)
        elif m.type=='note_off':off(synth,m.channel,m.note)
        elif m.type=='control_change':cc(synth,m.channel,m.control,m.value)
        else:prog(synth,m.channel,m.program)
    fn('delete_fluid_synth',None,ptr)(synth)
    fn('delete_fluid_settings',None,ptr)(settings)
    return x

def score(k,meta,hero):
    rng=np.random.default_rng(78+k)
    events=read_part(k,meta,hero)
    x=render(events,28)
    t=np.arange(len(x))/R-12
    # Aerated string/brass tails, band-limit the extra bass for room on mobile speakers.
    x=sosfilt(butter(2,54,fs=R,btype='highpass',output='sos'),x,axis=0)
    x*=.122/max(.0001,x[12*R:15*R].std())
    def shape(*points):
        at,g=zip(*points);return np.interp(t,at,g)
    # The last breath before the stone amplifies the difference at the attack.
    x*=shape((-12,0),(-9,.31),(-4,.58),(-.77,1.05),(-.36,.74),(-.18,0),(0,0),(.012,1.),(2,.96),(4,.84),(7.3,.68),(10,.4),(12,0))[:,None]
    tail=[.76,1.2,2.4,2.8,1.23][k-1]
    for c in [0,1]:
        ts=np.arange(round(R*tail))/R
        ir=rng.standard_normal(len(ts))*np.exp(-ts*5/tail)
        ir[:int(R*(.024+.017*c))]=0
        ir=sosfilt(butter(2,5860,fs=R,output='sos'),ir)
        ir/=np.linalg.norm(ir)
        x[:,c]+=fftconvolve(x[:,c],ir)[:len(t)]*[.19,.18,.31,.38,.21][k-1]
    if k==2:
        # Spatial supersaw answering the five falling tones of P10.
        from matches import chord
        chords=json.loads(Path('score/g2/harmony.json').read_text())
        for i in range(6):
            root,tones=chord(chords[15+i]);r=48+root
            start=round(R*(12+1.6*i))
            s=np.arange(round(R*1.60))/R
            amp=(1-.86*np.exp(-np.mod(s,.4)*19))*np.minimum(1.,(1.6-s)*19)
            for pan in [0,1]:
                buf=np.zeros_like(s)
                for detune in [-.007,-.002,0,.004,.009]:
                    for n in [r,r+tones[1],r+7,r+12,r+19]:
                        osc=440*2**((n-69)/12)*(1+detune*(1 if pan else -1))
                        buf+=np.mod(s*osc+rng.uniform(),1.)-.5
                x[start:start+len(s),pan]+=sosfilt(butter(2,5360,fs=R,output='sos'),buf)*amp*.057
    # Different acoustic signatures at the attack. Floor drum, reverse cymbal,
    # bow noise, subharmonic bloom and metallic tail.
    def sfx(a,d,low,hi,level,decay,reverse=False):
        i=round(R*(12+a));s=np.arange(round(d*R))/R
        h=sosfilt(butter(3,[low,hi],btype='bandpass',fs=R,output='sos'),rng.standard_normal((len(s),2)),axis=0)
        h*=level/h.std()
        h*=np.exp(-s*decay/d)[:,None]
        x[i:i+len(h)]+=h[::-1] if reverse else h
    rolls=[(.79,3000,9800,.022),(2.18,1900,9600,.038),(2.95,900,3100,.013),(1.6,450,3900,.028),(.54,350,2500,.064)]
    d,lo,hi,amp=rolls[k-1]
    sfx(-d-.21,d,lo,hi,amp,4,True)
    sfx(.012,2.75,1400,9750,.056 if k in (2,4,5) else .031,6)
    sfx(.01,1.17,43,165,.062 if k in [4,5] else .033,5)
    if k==4:
        sfx(.36,2.1,345,2100,.024,3.9)
        sfx(2.27,.66,95,210,.07,5)
    x*=shape((-12,0),(-10,1.),(-.345,1.),(-.207,0),(0,0),(.012,1.),(13,1.),(15,0))[:,None]
    # Let one signature decay survive the stop. No two rests have the same envelope.
    if k==3:
        v=np.maximum(0.,t+.62)
        ring=np.sin(v*TAU*880)+.42*np.sin(v*TAU*1760.45)
        x+=.047*(np.exp(-v*3.7)*np.minimum(1,v*90)*ring)[:,None]
    if k==5:
        v=np.maximum(0.,t+.55)
        x+=.059*(np.sin(v*TAU*(102-77*v))*np.clip((.52-v)*14,0,1)*np.minimum(1,v*49))[:,None]
        sfx(.003,1.6,60,150,.088,6)
    if k==1:sfx(-.25,.34,1900,7250,.027,4.6)
    if k==4:
        # The lowest drum blooms just after the initial high D attack.
        v=np.maximum(0.,t-.09)
        x+=.159*(np.sin(TAU*(42*v+.68*(1-np.exp(-26*v))))*np.minimum(1,v*76)*np.exp(-v*2.83))[:,None]
    return x.astype('f')

def orchestrate(k,meta,hero,base,lead,accent):
    x=score(k,meta,hero)
    l=round(R*(hero-12));r=l+len(x)
    t=np.arange(len(x))/R-12
    def level(arr,points):
        pos,g=zip(*points)
        arr[l:r]*=np.interp(t,pos,g)[:,None]
    floor=[.52,.69,.34,.28,.72][k-1]
    level(base,[(-11,1),(-7,.83),(-2,.57),(-.44,.0),(0,0),(.43,floor),(4.2,floor),(8,.72),(11,1)])
    if k==3:level(base,[(-6,1),(-5,.20),(-4.38,.055),(-1,.06),(0,1)])
    for bus in ([lead] if lead is accent else [lead,accent]):
        level(bus,[(-8,1),(-1,.85),(-[.25,.515,.45,.47,.17][k-1],.66),(-[.12,.28,.31,.24,.06][k-1],.016),(-.025,.015),(0,.92),(2,.68),(6,.82),(9,1)])
    accent[l:r]+=x*[.94,1.,1.16,1.14,1.04][k-1]

if __name__=='__main__':
    import argparse
    parser=argparse.ArgumentParser(description='Regenerate the selected spotlight MIDI parts from the original arrangement.')
    parser.add_argument('--compose',type=int,nargs='+',choices=range(1,6),required=True,help='overwrite spotlight.mid for these games')
    for k in parser.parse_args().compose:
        suf=str(k) if k!=4 else ''
        meta=json.loads(Path(f'assets/stage/match{k}.json').read_text())
        chart=json.loads(Path(f'assets/stage/chart{suf}.json').read_text())
        out=Path('score')/('' if k==4 else f'g{k}')/'spotlight.mid'
        performance(k,meta,chart[meta['hero']-1]['time']).save(out)
        print(out)
