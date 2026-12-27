# SPDX-License-Identifier: MPL-2.0
"""Mix the four original YuE2 performances with separate gesture and composition layers."""
import json,subprocess,sys
from pathlib import Path
import numpy as np
import soundfile as sf
from scipy.signal import butter, sosfilt, fftconvolve
from scipy.ndimage import maximum_filter1d,gaussian_filter1d
from matches import chord,CAT
R=48000; tau=2*np.pi
def render(k):
    cfg=CAT[k]; spb=60/cfg['bpm'];beats=cfg['bars']*cfg['meter']
    length=spb*beats;N=round(length*R)
    chart=json.load(open(f'assets/stage/chart{k}.json'));harm=json.load(open(f'score/g{k}/harmony.json'))
    hero=chart[cfg['hero']-1]['time'];last=chart[-1]['time']
    raw,sr=sf.read(f'analysis/g{k}/opus/audio.flac',dtype='float32')
    assert sr==R and abs(len(raw)/R-length)<3
    # Preserve recorded pitch. An ending reverb and our written cadence span any encoder tail.
    base=np.zeros((N,2),'f');base[:min(len(raw),N)]=raw[:N]
    base*=.116/max(.01,base.std())
    del raw
    lead=np.zeros_like(base);accent=np.zeros_like(base);foley=np.zeros_like(base)
    rng=np.random.default_rng(cfg['seed'])
    def put(bus,at,x,level,pan=0):
        j=round(at*R);n=min(len(x),N-j)
        if j<0 or n<=0:return
        sig=x[:n]
        bus[j:j+n]+=(sig[:,None] if sig.ndim==1 else sig)*np.array([1-pan,1+pan])**.5*level
    def tvec(d):return np.arange(round(R*d))/R
    def note(p,d,role):
        t=tvec(d);f=440*2**((p-69)/12)
        ph=tau*f*t
        if role=='horn':
            ph+=.91*np.sin(32.*t)*np.minimum(.32,t*1.1)+1.8*np.exp(-t*37)
            x=sum(np.sin(h*ph)*a for h,a in enumerate([0,1,.6,.32,.21,.11,.07]))
            x=np.tanh(x*1.25)*(1-np.exp(-t*101))*np.exp(-2*t/d)
        elif role=='upright':
            x=(np.sin(ph)+.52*np.sin(2.002*ph)+.29*np.sin(3*ph)*np.exp(-16*t)+rng.normal(0,.12,len(t))*np.exp(-86*t))*np.exp(-4*t/d)
        elif role=='acid':
            x=np.sin(ph+np.sin(ph*2)*np.exp(-14*t)*3.4+np.sin(ph*3)*.2)*np.exp(-4.3*t/d)
            x+=.51*np.sin(ph*2.01)*np.exp(-20*t)
        elif role=='sub':
            x=np.tanh(np.sin(ph)*1.5+.22*np.sin(2*ph))*np.minimum(1,(d-t)*70)
        elif role=='bow':
            ph+=.24*np.sin(t*33.)*np.minimum(1.,t*6.)
            x=sum(.86**h*np.sin(ph*h+.31*h)/np.sqrt(h) for h in range(1,10))
            x=x*(1-np.exp(-40.*t))*np.exp(-1.5*t/d)
        elif role=='harp':
            x=(np.sin(ph)+.39*np.sin(ph*2.001)+.25*np.sin(ph*3.004)*np.exp(-t*5))*np.exp(-4.9*t/d)
        else:
            ph+=.27*np.sin(28.*t)+.66*np.exp(-85*t)
            x=np.tanh(3.5*(np.sin(ph)+.72*np.sin(1.499*ph)+.46*np.sin(2.006*ph)))
            x=sosfilt(butter(2,4900,fs=R,output='sos'),x)*np.exp(-2.8*t/d)
        return x*np.minimum(1,t*640)*np.minimum(1,(d-t)*70)
    def wash(d,lo,hi):
        t=tvec(d)
        x=sosfilt(butter(2,[lo,hi],fs=R,output='sos',btype='bandpass'),rng.standard_normal(len(t)))
        return x*np.exp(-5*t/d)*np.minimum(1.,t*550)
    hat=wash(.12,6800,14500);brush=wash(.41,1500,12300)
    t=tvec(.29);kick=(np.sin(tau*(51*t+.742*(1-np.exp(-90*t))))+.12*rng.normal(0,1,len(t))*np.exp(-240*t))*np.exp(-15*t)
    t=tvec(.168);snare=wash(.168,1400,8600)+.45*np.sin(tau*184*t)*np.exp(-35*t)
    # The chart and the audio use the same musical clock, including the compound gestures.
    roles={1:['upright','horn'],2:['acid','acid'],3:['bow','harp'],5:['amp','amp']}
    for j in range(beats):
        pos=j*spb;bar=j//cfg['meter'];pulse=j%cfg['meter']
        if pos>last:continue
        root,ints=chord(harm[bar]);bass=36+root
        if bass>44:bass-=12
        if k==1:
            # Walking bass and a late skip beat on the ride.
            walking=bass+([0,ints[1],7,ints[3]] if bar%2==0 else [0,7,ints[1],-1])[pulse]
            if bar>1:put(lead,pos,note(walking,.63,'upright'),.067,-.15)
            if pulse%2:
                put(lead,pos,brush,.046,.32);put(lead,pos+spb*.68,hat,.045,.36)
            if bar in (6,15,25,34,40,44) and pulse in (0,3):
                for degree in ints:put(lead,pos,note(root+55+degree-7,.26,'horn'),.028,.15)
        if k==2:
            full=bar in range(6,36) or bar in range(44,78)
            if full or bar in range(2,5):
                put(lead,pos,kick,.253)
                put(lead,pos+spb*.5,hat,.09,.16)
                if pulse%2:put(lead,pos,snare,.101,-.19)
                for q in [1,2,3]:
                    pitch=bass+(12 if q==3 and bar%4==3 else 0)
                    put(lead,pos+q*spb*.25,note(pitch,.094,'sub'),.097)
            if bar in range(14,35) or bar in range(52,75):
                for q in (0,1,2,3):
                    put(lead,pos+q*spb*.25,note(60+root+ints[(q+pulse)%4],.109,'acid'),.022,(-1)**q*.63)
        if k==3:
            # Viennese lift. A sustained bass on one, two very short plucked chords.
            if pulse==0:put(lead,pos,note(bass+12,1.2,'bow'),.064,-.45)
            else:
                for degree in ints[:3]:put(lead,pos+(.016 if pulse==1 else -.012),note(bass+24+degree,.35,'harp'),.037,.38)
            if 35<bar<44 or 59<bar<70:
                put(lead,pos+spb*.5,note(bass+36+ints[(j+1)%3],.5,'harp'),.039,(-1)**bar*.46)
        if k==5:
            # Three, three, two. Gallop before the capture and half-time just after.
            if bar in range(4,105):
                put(lead,pos,hat,.043,.34)
                if pulse%2 and not (69<=bar<77 and pulse==3):put(lead,pos,snare,.128,-.14)
                for q in ([0,.5,.75] if 34<=bar<=68 or 87<=bar<=101 else [0,.5] if pulse%2==0 else []):
                    put(lead,pos+q*spb,kick,.143)
                for q in [0,.5]:
                    if (pulse*2+int(q*2)) in [0,3,6] or bar in range(69,76) and pulse==0:
                        put(lead,pos+q*spb,note(bass,.206,'amp'),.081,-.46)
                        put(lead,pos+q*spb+.01,note(bass+12,.22,'amp'),.043,.62)
    hits=[sf.read(f'assets/stage/hit{i}.wav',dtype='float32')[0] for i in range(3)]
    for m in chart:
        at=m['time'];white=int(m['side']=='W');kind=m['kind'];pan=.56*(m['x']-9)/9
        pitch=m['midi'];strong=bool(m['cue']);n=m['n']
        h=2 if strong else white
        put(foley,at,hits[h],[.255,.23,.305][h])
        d=max(.19,m['length']*spb+.11)
        role=roles[k][white]
        tune=pitch-(12 if not white and pitch>=57 else 0)
        sig=note(tune,d,role)
        put(accent,at,sig,(.062+.024*m['weight']+.031*strong)*m['velocity']/100,pan)
        if kind=='hold':put(accent,m['start'],note(tune,m['time']-m['start'],role),.034,pan)
        if kind in ('flick','slide'):
            dur=at-m['start']
            x=wash(dur,450 if k==5 else 1300,6900)[::-1]
            put(accent,m['start'],x,.063 if kind=='flick' else .031,pan)
            if kind=='flick':put(accent,at,kick,.083)
        if m['captures']:
            for z in range(m['captures']):
                put(accent,at+.061*(z+1),note(pitch+[0,7,12,16,19][z],.41,role),.058,(-1)**z*.6)
        if n==cfg['hero']:
            if k==1:
                for j,interval in enumerate([-12,-5,0,3,7,10]):put(accent,at+.028*j,note(pitch+interval-12,1.4,'horn'),.086,.16*(j-3))
            if k==2:
                for j in range(5):put(accent,at+spb*j*.25,note(pitch+[0,-5,-9,-12,-17][j],.65,'acid'),.098,(-1)**j*.7)
                put(accent,at,kick,.31)
            if k==3:
                for j,degree in enumerate([0,7,12,7,3,0]):put(accent,at+.15*j,note(55+degree,1.57,'harp'),.148,(-1)**j*.75)
            if k==5:
                put(accent,at,wash(1.8,1800,16000),.14)
                for j in range(5):put(accent,at+j/16,note(40+j*5,1.08,'amp'),.102,(-1)**j*.57)
        if n==len(chart):
            root,ints=chord(harm[-1])
            for j,degree in enumerate(ints[:3]+[12]):
                put(accent,at+j*.018,note(48+root+degree,length-at-.07,roles[k][1]),.069,.28*(j-1))
    # Distinct acoustic spaces. Keep the attack audible over the room.
    room={1:.31,2:.18,3:.59,5:.12}[k]
    t=tvec(1.6)
    ir=rng.standard_normal((len(t),2))*np.exp(-t[:,None]/room)
    ir[:1200]=0;ir=(ir/np.sqrt((ir**2).sum(axis=0))).astype('f')
    accent+=fftconvolve(accent,ir,axes=0)[:N]*.17
    def dip(buf,a,b,c,d,amount):
        i0,i1,i2,i3=[round(x*R) for x in (a,b,c,d)]
        buf[i0:i1]*=np.linspace(1,amount,i1-i0)[:,None];buf[i1:i2]*=amount
        buf[i2:i3]*=np.linspace(amount,1,i3-i2)[:,None]
    dip(base,hero-1.72,hero-.86,hero+.09,hero+.62,.06)
    dip(lead,hero-1.07,hero-.53,hero,hero+.15,0.)
    if k==2:
        # Clear the generated vocal fragments from the build, then open the filter at P10.
        dip(base,4.48,5.12,23.98,24.38,0.)
        for j in range(12,56):
            root,ints=chord(harm[j//4])
            for i in (0,1,2,3):
                q=j+i*.25
                p=48+root+ints[(j+i*3)%4]+12*int(j%4==3)
                x=note(p,.195,'acid')
                level=.033+(j-12)*.00097
                put(lead,q*spb,x,level,(-1)**i*.52)
                put(lead,(q+.75)*spb,x,level*.42,-(-1)**i*.52)
            if j>=36:
                put(lead,j*spb,wash(.18,2700,9600),.03)
        put(lead,18.5,wash(4.37,640,7200)[::-1],.063)
        put(lead,22.8,note(66,.82,'acid'),.114)
    if k==3:dip(base,104.95,105.25,109.38,109.84,.02)
    if k==5:
        for x in [43.,115.8,139.75]:dip(base,x-.3,x-.16,x+1.95,x+2.1,.17)
    dip(base,last-.74,last-.31,last+.06,last+.48,.18)
    dip(base,last+.2,last+.85,length-.03,length,0.)
    from scenes import arrange
    arrange(k,chart,base,lead,accent)
    master=.91*base+lead+accent
    master[:3200]*=np.linspace(0,1,3200)[:,None]
    master[-28800:]*=np.linspace(1,0,28800)[:,None]
    peak=maximum_filter1d(np.max(abs(master),axis=1),int(.07*R))
    gain=gaussian_filter1d(np.minimum(1.,.71/np.maximum(.001,peak))[::48],9.)
    master=np.tanh(master*np.repeat(gain,48)[:,None]*1.37)*.955
    path=f'assets/stage/score{k}.ogg'
    sf.write(f'.tools/score{k}.wav',master,R,subtype='PCM_24')
    subprocess.run(['.tools/ffmpeg','-y','-loglevel','error','-i',f'.tools/score{k}.wav','-c:a','libvorbis','-q:a','8',path],check=True)
    x,r=sf.read(path,dtype='float32')
    assert len(x)==N
    movie=np.clip(x+foley,-.995,.995)
    sf.write(f'.tools/master{k}.wav',movie,R)
    print('Game',k,'duration',len(x)/r,'rms',movie.std(),'clipped',np.mean(abs(x+foley)>.995),flush=True)
    subprocess.run([sys.executable,'tools/spectrum.py',str(k)],check=True)
if __name__=='__main__':
    for k in (sys.argv[1:] or [1,2,3,5]):render(int(k))
