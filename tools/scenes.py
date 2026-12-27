# SPDX-License-Identifier: MPL-2.0
"""Perform nine contrasting arrangements and the five signature sound cues.
Buses contain the original YuE2 take, the local rhythm section and attack voices.
All automation is sample-locked to chart positions, including changes of texture."""
import numpy as np
from scipy.signal import butter,sosfilt,fftconvolve
import json
from pathlib import Path
from functools import lru_cache
R=48000
TAU=2*np.pi
# Gain of recorded instruments and written rhythm section during each scene.
BALANCE={
    1:((1,.7),(.46,.36),(.95,1.2),(.08,.12),(.70,.7),(1,.75),(.36,1.05),(.9,.72),(.42,.28)),
    2:((1,.9),(.8,.78),(1.06,1),(.5,1.26),(.035,.08),(.82,.92),(.32,1.05),(1.06,1.17),(.59,.45)),
    3:((1,.52),(.2,.24),(.89,.64),(.46,.3),(1,.72),(.04,.12),(.76,1.05),(.48,.75),(.94,.53)),
    4:((1,.96),(.94,.96),(1.,1.),(.71,.75),(.96,.97),(.8,.98),(.99,.94),(.92,.96),(.89,.92)),
    5:((.95,.92),(.57,1.2),(1.08,1.),(.12,.14),(.71,.72),(1.05,1),(.92,1.04),(.25,.42),(.86,.94))}
def arrange(k,chart,base,lead,accent):
    meta=json.load(open(f'assets/stage/match{k}.json'))
    beat=60/meta['bpm'];meter=meta['meter'];dur=meta['duration']
    hero=chart[meta['hero']-1]['time']
    chapters=meta['starts']
    rng=np.random.default_rng(21991+k)
    count=len(base)
    new=np.zeros_like(base)
    def clock(d):return np.arange(round(d*R))/R
    def add(at,x,v,p=0):
        i=round(at*R);n=min(len(x),count-i)
        if i<0 or n<=0:return
        new[i:i+n]+=x[:n,None]*np.sqrt([1-p,1+p])*v
    def noise(d,lo,hi):
        b=sosfilt(butter(2,[lo,hi],'bandpass',fs=R,output='sos'),rng.standard_normal(round(R*d)))
        return b/(b.std()+.0001)
    @lru_cache(220)
    def voice(m,d,typ):
        t=clock(d);f=440*2**((m-69)/12);ph=TAU*f*t
        if typ=='felt':
            x=(np.sin(ph+.72*np.sin(2*ph)*np.exp(-5*t))+np.sin(ph*2.006)*.25+np.sin(ph*3.014)*.1)*np.exp(-2.76*t/d)
        elif typ=='vibes':
            x=(np.sin(ph)+.29*np.sin(ph*3.999)*np.exp(-9*t)+.12*np.sin(ph*9.88)*np.exp(-17*t))*np.exp(-2*t/d)*(.81+.19*np.cos(t*35))
        elif typ=='bass':
            x=np.tanh((1.4*np.sin(ph)+.5*np.sin(2*ph+.14)+np.sin(ph*3)*np.exp(-21*t)*.35))*np.exp(-2.*t/d)
        elif typ=='crystal':
            x=(np.sin(ph+np.sin(ph*2.01)*1.7*np.exp(-5*t))+np.sin(ph*2.5)*.31+np.sin(ph*.5)*.35)*np.exp(-3.7*t/d)
        elif typ=='saw':
            x=sum(np.sin(h*(ph+ph*.0018*i+.06*i))/h for i in (-1,1) for h in range(1,11))*.38
            x*=np.minimum(1.,(t+.008)*15)*np.exp(-.7*t/d)
        elif typ=='choir':
            x=sum(np.sin(ph*(1+q*.0024)+.12*np.sin(t*32+q)+q*1.67) for q in [-2,-1,0,1,2])*.39
            x+=.2*np.sin(ph*2)+.07*np.sin(ph*3)
            x*=np.sin(np.pi*t/d)**.74
        elif typ=='lute':
            x=(np.sin(ph+.45*np.sin(28*t))+np.sin(ph*2.001)*.6+np.sin(ph*3.004)*.39+np.sin(ph*4.02)*.22)*np.exp(-3.25*t/d)
        else:
            x=np.tanh((np.sin(ph+.32*np.sin(33*t))+.63*np.sin(ph*1.499)+.5*np.sin(ph*2.009))*4.3)
            x=sosfilt(butter(2,3700,fs=R,output='sos'),x)*np.exp(-1.31*t/d)
        return (x*np.minimum(1.,260*t)*np.minimum(1.,29*(d-t))).astype('f')
    def key(at,n,d,role,level,pan=0):
        add(at,voice(n,round(d,4),role),level,pan)
    def limit(bus,a,b,level,edge):
        left=max(0,round((a-edge)*R));right=min(count,round((b+edge)*R))
        t=np.arange(left,right)/R
        ratio=np.clip(np.minimum(1+(t-a)/edge,1+(b-t)/edge),0,1)
        bus[left:right]*=(1+(level-1)*(.5-.5*np.cos(ratio*np.pi)))[:,None]
    def thump(at,size,low,d=1.2):
        t=clock(d)
        add(at,np.sin(TAU*(low*t+1.39*(1-np.exp(-65*t))))*np.exp(-5*t/d),size)
    # Long passages move between the live take and newly played sections.
    for chan,bus in enumerate([base,lead]):
        timeline=[0.];gains=[BALANCE[k][0][chan]]
        for act,at in enumerate(chapters[1:],1):
            timeline.extend([at-.57,at+.04]);gains.extend([gains[-1],BALANCE[k][act][chan]])
        step=96
        bus*=np.repeat(np.interp(np.arange(0,count,step)/R,timeline,gains),step)[:count,None]
    if k!=4:
        from matches import chord
        harmony=json.load(open(f'score/g{k}/harmony.json'))
        for bar,name in enumerate(harmony):
            at=bar*meter*beat
            a=int(np.searchsorted(chapters,at+.001,side='right')-1)
            root,deg=chord(name);r=48+root
            if r>55:r-=12
            if at>=chart[-1]['time']:break
            if k==1:
                if a in (1,3,6,8):
                    # Piano trio, then a stop-time vibraphone solo with brushed responses.
                    for j in range(4):
                        bass=[0,7,deg[1],7][j]
                        key(at+j*beat,r-12+bass,beat*.92,'bass',.098,-.27)
                        if j in (0,2) or a==6:
                            for l,x in enumerate(deg[:4]):key(at+beat*(j+.665)+.018*l,r+12+x,1.23,'felt',.05,.23)
                    for l,q in enumerate((.02,.68,1.68,2.,3.67) if bar%2==0 else (.01,1.,1.67,2.69)):
                        key(at+q*beat,r+24+deg[([0,2,3,2,1] if bar%2 else [1,2,0,3,1])[l]%len(deg)],1.03,'vibes',.103,.45*(-1)**l)
                if a in (2,5,7) and bar%2==0:
                    for q in (.66,1.,2.66,3.67):
                        for x in deg[:3]:key(at+q*beat,r+12+x,.24,'lute',.044,.51)
            if k==2:
                if a in (3,5,6,7):
                    # The sequencer changes from three-on-four to a two-octave gate.
                    for j in range(16):
                        if a==6 and j%3!=0:continue
                        m=r+12+deg[(j+bar)%len(deg)]+12*((j//3)%2)
                        key(at+j*beat/4,m,.105 if a!=6 else .37,'saw',.062 if a!=6 else .105,.54*(-1)**j)
                if a in (4,8):
                    for j,x in enumerate(deg[:3]):key(at,r+12+x,beat*5.4,'choir',.093,(j-1)*.57)
                    for j in range(6):
                        key(at+j*beat*.75,r+24+deg[(5-j)%len(deg)],.67,'crystal',.093,.61*(-1)**j)
                    thump(at,.14,46)
                if a==6:
                    for j in (0,.75,1.5,2.5,3.25):thump(at+j*beat,.16,50,.295)
            if k==3:
                if a in (1,3,5,7):
                    key(at,r-12,1.82,'choir',.165,-.32)
                    for j in range(6):
                        x=deg[[0,1,2,1,0,2][j]]
                        key(at+j*beat/2,r+12+x+(12 if j in (3,5) else 0),.81,'felt',.096,.42*(-1)**j)
                    if a==5:
                        for j in range(3):
                            key(at+beat*j,r+24+deg[2-j],1.55,'vibes',.079,.24)
                            key(at,r+deg[j],2.3,'choir',.089,.54*(-1)**j)
                if a in (4,6):
                    for q in (1.,2.,2.5):
                        for x in deg[:3]:key(at+q*beat,r+12+x,.224,'lute',.044,-.38)
            if k==5:
                if a in (3,7):
                    # Drop into half-time with clean, panned guitar and floor toms.
                    for j in range(8):
                        key(at+j*beat*.5,r+deg[[0,2,1,2,1,2,0,1][j]]+(12 if j in (2,3,4) else 0),1.17,'lute',.099,.42*(-1)**j)
                    key(at,r-12,1.06,'bass',.142)
                    thump(at,.25,42,.56)
                    thump(at+beat*2,.168,103,.39)
                    if bar%2:
                        for x in deg[:3]:key(at+beat*2,r+12+x,.83,'amp',.035,.56)
                if a in (1,4,6):
                    for j in [0,1,2,5,8,9,10,14]:
                        key(at+j*beat/4,r-12+(j%5==0)*7,.088,'amp',.071,-.46)
                    if a==4:
                        for l,j in enumerate([0,1.5,2.5,3.]):key(at+j*beat,r+24+deg[(l+bar)%3],.32,'amp',.064,.48)
    # Score punctuation. Create a gap in the old take at the beat of a change.
    for i,at in enumerate(chapters[1:],1):
        if abs(at-hero)<1.5 or at>dur-3:continue
        if i%2:
            for bus in [base,lead]:limit(bus,at-.34,at-.03,.12,.11)
        d=(.77 if i%2 else .38)
        add(at-d,noise(d,430,8200)*np.linspace(0,1,round(R*d))**3,.052,(-1)**i*.32)
        thump(at,.142,34+i*3.,.93)
        if i in (2,4,6):add(at,noise(.92,1500,10400)*np.exp(-6*clock(.92)),.034,(-1)**k*.49)
    for n in chart:
        at=n['time']
        if n['kind']=='flick' and k==4:
            d=at-n['start']
            add(n['start'],noise(d,900,6100)*np.linspace(0,1,round(R*d))**1.7,.031)
            key(at,n['midi']+12,.67,'lute',.044,.28)
        if n['cue'] and n['n'] not in (1,meta['hero']) and abs(at-hero)>1.1:
            limit(base,at-.075,at+.075,.24,.122)
            thump(at,.138,41+n['n']%15,.52)
            key(at,n['midi']+12,.87,['felt','crystal','vibes','lute','amp'][k-1],.066,(n['x']-9)*.061)
    for bus in [lead,base,new]:limit(bus,hero-1.04,hero-.03,.019,.19)
    t=clock(1.15)
    add(hero-1.27,noise(1.15,200,7500)*(t/1.15)**3.4,[.013,.056,.012,.031,.019][k-1])
    # Each signature gesture has a different attack, motion and decay.
    if k==1:
        for i,x in enumerate([48,51,55,58,60,63,65,67,70,72,75,77,79]):
            key(hero-1+i*.073,x,.39,'felt',.113,i/10-.65)
        for i,x in enumerate([46,50,53,57,60,62]):key(hero+.019*i,x,2.7,'vibes',.126,i*.18-.47)
    elif k==2:
        t=clock(.48)
        add(hero-.58,np.sin(TAU*(95*t+1240*t**3))*.5*np.sin(np.pi*t/.48),.15)
        for j in range(5):
            key(hero+j*.083,[78,73,69,66,61][j],.52,'saw',.129,(-1)**j*.76)
            thump(hero+j*.083,.167,50,.27)
    elif k==3:
        for j,x in enumerate([55,62,67,70,74,77,79]):
            key(hero-1.2+j*.148,x,.64,'crystal',.086,(-1)**j*.54)
        for j,x in enumerate([43,55,62,70,74,79]):
            key(hero+j*.008,x,3.23,'choir',.122,-.68+.25*j)
            key(hero+j*.008,x,2.34,'vibes',.1,.45*(-1)**j)
    elif k==4:
        for i in range(4):
            key(hero-1+i*.18,62+7*i,.57,'lute',.068,(-1)**i*.6)
        for j,x in enumerate([38,50,57,62,65,69,74]):
            key(hero+.16*j,x,2.9,'choir',.076,-.64+.21*j)
        add(hero,noise(2.,1300,9300)*np.exp(-3.*clock(2.)),.049)
    else:
        for i in range(8):
            thump(hero-.78+i*.078,.19,69+i*13,.22)
        for i in range(5):
            thump(hero+i*.0625,.22,106-i*11,.6)
            key(hero+i*.0625,40+i*5,.75,'amp',.099,(-1)**i*.62)
        add(hero,noise(1.01,390,3600)*np.exp(-4*clock(1.01)),.084)
    thump(hero,.32,35,1.95)
    t=clock(1.7)
    add(hero,noise(1.7,81,450)*np.exp(-4.4*t),.086)
    # Decay in the hall, without changing the length of any gesture.
    rt=[.5,.26,.88,.56,.21][k-1]
    impulse=rng.normal(size=int(R*rt)).astype('f')*np.exp(-clock(rt)*4.2)
    impulse[:911]=0;impulse/=np.linalg.norm(impulse)
    for c in range(2):new[:,c]+=fftconvolve(new[:,c],impulse.astype('f'))[:count]*.19
    new[-48000:]*=np.linspace(1,0,48000)[:,None]
    accent+=new
    from climaxes import orchestrate
    orchestrate(k,meta,hero,base,lead,accent)
