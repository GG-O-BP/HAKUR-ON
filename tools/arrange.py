# SPDX-License-Identifier: MPL-2.0
"""Performance layer for the Game 4 YuE2 recording. Times are absolute seconds."""
import json
import numpy as np
import soundfile as sf
from scipy.signal import butter, sosfilt

R=48000
TAU=np.pi*2
CHORDS={'Dm':(38,3,7),'C':(36,4,7),'A':(33,4,7),'Gm':(31,3,7),
        'F':(41,4,7),'Bb':(34,4,7),'Am':(33,3,7),'Eb':(39,4,7),'Em7b5':(40,3,6)}
def hz(n):
    return 440*2**((n-69)/12)
def clock(d):
    return np.arange(round(R*d))/R
def filt(x,hz,kind='lowpass'):
    return sosfilt(butter(3,hz,fs=R,btype=kind,output='sos'),x,axis=0)
def form(u,attack,release):
    return np.minimum(1,u/attack)**.75*np.minimum(1,(u[-1]-u)/release)**1.5

def arrange(base,lead,put,rows):
    rand=np.random.default_rng(20160313)
    t=clock(128)
    kit=np.zeros_like(base)
    lines=np.zeros_like(base)
    harmony=json.load(open('score/harmony.json'))
    def gain(points):
        return np.interp(t,*zip(*points))
    # Change the acoustic space. Leave the original piano exposed at the start.
    # The right-side fight has a gated high-pass, the 77th an underwater fade.
    broad=base-filt(base,118)
    filtered=filt(base,890)
    thin=gain([(0,0),(19,0),(20,.55),(29,.8),(34.6,.9),(36,.68),(50,.55),(52,0),
               (60,0),(62.25,.75),(74,.63),(76,0),(84,.85),(90,.7),(92,0),(99.5,0),
               (100,.92),(107,.82),(108,.28),(116,.42),(121,.87),(122,0)])
    low=gain([(0,0),(34,0),(35.85,.75),(36,0),(51.15,0),(52,.83),(55,.55),(57.55,.95),
              (60,0),(70.8,0),(71,.95),(71.9,.88),(72,0),(75,0),(75.9,1),(76,.2),
              (81,0),(82,.9),(84,0),(98,0),(99.96,.96),(100,0),(119.8,0),(121.7,1),(122,0)])
    base[:]=((1-thin[:,None])*base+thin[:,None]*broad)*(1-low[:,None])+filtered*low[:,None]
    del filtered,broad
    shape=gain([(0,1.1),(19.5,1.12),(20,.79),(28,.74),(34,.56),(36,.69),(39,.53),
                (46,.63),(51,.54),(52,.92),(55,.82),(57.6,.38),(59.52,0),(60,.98),
                (61.84,.91),(62.25,.3),(63,.53),(69,.71),(71,.36),(72,.78),(74.75,.6),
                (76,1.15),(80,1.),(83.9,.57),(84,.64),(90,.48),(92,1.13),(98,.9),
                (100,.51),(106,.55),(108,.89),(115,.78),(118,.69),(121.9,.09),(122,1.15)])
    # Micro-cuts and pauses are written across the instrumental bus only.
    for pos,step,count,depth in [(35,.125,7,.88),(62.25,.125,4,1.),(66.75,.125,2,.65),
                                 (74.5,.25,4,.64),(90.5,.125,7,.78),(102.5,.125,4,.9),
                                 (105.75,.0625,4,.95),(120,.25,6,.72)]:
        for j in range(count):
            k=round((pos+j*step)*R)
            n=round(step*R)
            shape[k:k+n]*=1-depth*(1-form(clock(step),.008,step*.7))
    for at,end in [(19.76,19.98),(35.80,36),(51.65,52),(59.55,60),(61.98,62.24),
                   (71,71.32),(83.74,84),(91.69,92),(99.7,100),(121.75,122)]:
        shape*=np.interp(t,[at-.02,at,end-.012,end],[1,.03,.03,1])
    # Pull the YuE2 kick out of the broken-beat passages. Open up for the return.
    shape*=gain([(0,1),(35.88,1),(36,.76),(43,.51),(47,.84),(50,.49),(51.9,1),
                 (62.2,1),(62.28,.24),(65,.48),(67.2,.87),(70,.57),(71,1),(83.9,1),
                 (84,.7),(87,.52),(91,1),(99,1),(100,.36),(105,.47),(108,1),(128,1)])
    base*=shape[:,None]

    # Synthesize a drum from modes of a struck membrane and a short beater.
    def drum(at,power,root=61,pan=0.,tight=False):
        u=clock(.38 if tight else 1.16)
        pitch=TAU*(root*u+1.85*(1-np.exp(-u*59))+.64*(1-np.exp(-u*197)))
        body=np.sin(pitch)*np.exp(-u*(12 if tight else 5.6))
        body+=.41*np.sin(pitch*1.51)*np.exp(-u*9)+.24*np.sin(pitch*2.17)*np.exp(-u*12)
        hit=filt(rand.normal(size=len(u)),[480,4150],'bandpass')*np.exp(-u*92)
        put(kit,at,np.tanh(1.65*body+hit*1.7)*form(u,.001,.065),power*1.15,pan)
    def noise(at,power,style='hat',pan=0.):
        u=clock(.41)
        x=rand.normal(size=len(u))
        if style=='snare':
            sig=filt(x,[980,12200],'bandpass')*.52*np.exp(-u*19)
            sig+=np.sin(TAU*(190*u+.52*(1-np.exp(-70*u))))*np.exp(-u*27)
            sig+=.4*np.sin(TAU*349*u)*np.exp(-u*54)
        elif style=='rim':
            sig=sum(np.sin(TAU*f*u)*g for f,g in [(543,1),(1823,.55),(2776,.28)])*np.exp(-u*49)
            sig+=filt(x,[1700,7400],'bandpass')*.49*np.exp(-u*60)
        else:
            sig=filt(x,8100,'highpass')*np.exp(-u*(15 if style=='open' else 68))
        put(kit,at,sig*form(u,.0007,.035),power,pan)
    def note(at,midi,d,amp,kind,pan):
        u=clock(d)
        f=hz(midi)
        if kind=='bass':
            v=TAU*f*u
            s=np.sin(v)+.44*np.sin(2*v+.46*np.sin(4*v))+.2*np.sin(3*v)
            sig=np.tanh(s*1.74)*np.exp(-1.25*u/d)*form(u,.009,min(.065,d*.3))
        elif kind=='drive':
            # Overdriven low fifths with a pick attack and damped cab response.
            v=TAU*f*(u+.00058*(1-np.exp(-u*36)))
            pair=np.sin(v)+.74*np.sin(v*1.499)+.34*np.sin(v*2.01)
            sig=filt(np.tanh(pair*4.5+rand.normal(size=len(u))*.6*np.exp(-u*110)),[95,3700],'bandpass')
            sig*=form(u,.0015,.052)*np.exp(-u*.84/d)
        elif kind=='reed':
            v=TAU*f*u+.074*np.sin(33*u)
            sig=sum(np.sin(k*v+.28*np.sin(u*21.3))*g for k,g in
                    [(1,.76),(2,.4),(3,.31),(4,.23),(5,.18),(6,.12),(7,.13),(8,.06)])
            sig*=form(u,.032,.11)*(.7+.3*np.exp(-u*5))
        elif kind=='reese':
            v=f*TAU*u
            phase=.5+.5*np.cos(u*TAU*(3 if midi%2 else 2.))
            osc=np.sin(v)+.52*np.sin(v*2.01+phase*3*np.sin(v*2))+.27*np.sin(v*3.98)
            sig=np.tanh(osc*(1.7+phase))*form(u,.013,.082)*(.35+.65*phase)
        elif kind=='bow':
            # Two bowed reeds with a gradual attack and asymmetric beating.
            v=TAU*f*u+.14*np.sin(30*u)+.32*np.exp(-30*u)
            sig=sum((np.sin(k*v)+np.sin(k*v*1.003+.08))*g
                    for k,g in [(1,.47),(2,.28),(3,.15),(4,.074),(5,.08),(7,.04)])
            sig*=form(u,min(.18,d*.24),d*.41)*(.89+.11*np.sin(u*16))
        elif kind=='wind':
            v=TAU*f*(u-.0024*(1-np.exp(-u*22)))+.38*np.sin(32*u)*np.minimum(1,u*2)
            sig=np.sin(v)+.36*np.sin(2*v)+.12*np.sin(3*v+.6)+.063*np.sin(4*v)
            sig+=.34*filt(rand.normal(size=len(u)),[850,4700],'bandpass')
            sig*=form(u,.054,min(.26,d*.45))*(1+.12*np.sin(32*u))
        else:
            v=TAU*f*u+.33*np.sin(2*TAU*f*u)*np.exp(-u*11)
            sig=sum(np.sin(k*v)*np.exp(-(4+k*1.6)*u)*g for k,g in [(1,1),(2,.55),(3,.35),(4,.21),(6,.16)])
            sig*=form(u,.002,.09)
        put(lines,at,sig,amp,pan)
        if kind in ['wind','pluck','bow']:
            put(lines,at+.375,sig,amp*.20,-pan)
            put(lines,at+.75,sig,amp*.086,pan)
    # These accents move with the player-visible notes after a score edit.
    for m in rows:
        at=m['time']; p=(m['x']-9)/12
        if m['kind']=='chord' and m['side']=='B':
            drum(at,.097,83,p)
            noise(at,.068,'rim',-p)
        if m['kind']=='slide':
            dur=at-m['start']
            u=clock(dur)
            s=filt(rand.normal(size=len(u)),[1100,7100],'bandpass')
            put(lines,m['start'],s*(u/dur)**2*form(u,.02,.033),.016,p)
        if m['act'] in [2,3,5,7,8] and m['side']=='B':
            note(at,m['midi']-12,.41,.026 if m['act']!=7 else .039,'pluck',p)
    # The left fight breathes in 3+3+2, the storm in broken sixteenths.
    # After the wedge the drums fall to half time, then accelerate at 100s.
    for bar,chord in enumerate(harmony):
        at=bar*2
        r,third,fifth=CHORDS[chord]
        stack=[r+24,r+24+third,r+24+fifth,r+36,r+36+third,r+36+fifth]
        def play_drum(seq,level,f=52):
            for k,j in enumerate(seq):
                drum(at+j*.125,level*(1 if k==0 else .76+.13*(k%2)),f+(j%3)*3,.14*(-1)**k,True)
        if 8<=at<20:
            for j in ([0,6,10,12] if at<16 else [0,3,6,8,10,12,14]):
                noise(at+j*.125,.056 if j%4==0 else .033,'rim',(-1)**(j//2)*.55)
            drum(at,.097,49)
            if at>=16:drum(at+.75,.068,83,.4)
        if 20<=at<36:
            play_drum([0,6,12] if bar%2==0 else [0,3,6,10,12],.136,57)
            for j in [3,7,10,14]:
                noise(at+j*.125,.061,'rim',.55 if j%2 else -.55)
            for j in range(8):
                note(at+j*.25,stack[[0,2,1,3,2,4,3,1][(j+bar)%8]],.46,
                     .039 if j%3==0 else .027,'pluck',-.58 if j%2==0 else .58)
            for j in (0,6,12):note(at+j*.125,r,.46,.067,'bass',0)
        if 36<=at<52 or 84<=at<92 or 100<=at<108:
            fast=at>=100
            back=at>=84 and at<92
            parts=[[0,3,7,10,14],[0,2,6,9,11,14],[0,5,7,10,13],[0,3,6,8,11,15]][bar%4]
            play_drum(parts if not back else [0,4,7,10,13],.14 if fast else .122)
            for j in ([2,6,10,14] if fast else [4,12]):
                noise(at+j*.125,.123,'snare',.1*(-1)**(j//4))
            for j in range(16):
                if j%2 and (back or (j+bar)%3==1):continue
                noise(at+j*.125+.009*(j%2),.041 if j%2 else .061,'open' if j%8==6 else 'hat',.37*(-1)**(j//2))
            for k,j in enumerate(parts[:4]):
                note(at+j*.125,r+(12 if k==2 else 0),.23 if fast else .31,.085,'bass',0.)
            if not back:
                for j in [0,3,6,8,11,14]:
                    idx=[2,3,1,4,3,5][(j+bar)%6]
                    note(at+j*.125,stack[idx],.29,.038,'bow',.45*(-1)**j)
        if 52<=at<58 or 76<=at<84:
            # Spare high-register answers over the wooden board.
            if at in [52,54,76,78,80,82]:
                for j,idx,d in [(0,2,1.02),(1.09,3,.44),(1.48,1,.71)]:
                    note(at+j,stack[idx]+(12 if at==76 else 0),d,.035,'wind',-.43 if at<58 else .37)
            if at in [76,78,80,82]:
                for j in [0,3,6,8,10,13]:
                    note(at+j*.125,stack[(j+bar)%4],.52,.026,'pluck',-.43)
        if 60<=at<76:
            play_drum([0,7,11,14] if bar%2 else [0,3,6,13],.147,48)
            noise(at+1.,.126,'snare')
            drum(at+1.,.106,92,-.33)
            for j in [0,6,11]:
                note(at+j*.125,r,.57,.087,'bass',0.)
            for j in range(8):
                noise(at+.25*j,.045,'open' if j%4==0 else 'hat',.45*(-1)**j)
            if at>=64:
                for j in [0,1,2]:
                    note(at,stack[j],1.74,.032,'bow',j*.54-.54)
        if 92<=at<100:
            # The long jump across the board is counted by alternating low drums.
            for j in range(3 if at<96 else 6):
                drum(at+j*(.625 if at<96 else .3125),.119 if j%2==0 else .081,56+j*8,(-1)**j*.49)
            for j in range(2):
                note(at,stack[2*j]-12,1.91,.051,'bow',.4*(-1)**j)
        if 108<=at<122:
            play_drum([0,6,8,13],.116,52)
            for j in [4,12]:noise(at+j*.125,.092,'snare',.18)
            for j,idx in enumerate(([3,1,2,4] if bar%2 else [2,3,4,3])):
                note(at+j*.5,stack[idx],.61,.049,'bow',.51*(-1)**j)
                note(at+j*.5+.25,stack[5-idx]+12,.42,.028,'pluck',-.52*(-1)**j)
            note(at,r,1.48,.068,'bass',0.)
        if 20<=at<36:
            seq=[(0,0),(6,2),(12,1)] if bar%2 else [(0,2),(3,4),(6,3),(12,2)]
            for j,idx in seq:
                note(at+j*.125,stack[idx]-12,.5,.069,'pluck',.32)
            if bar%2:
                for k in range(4):note(at+1.66+k*.077,stack[3+k%2],.35,.026,'pluck',-.64)
        if 36<=at<52:
            # A different answer on each side of the stereo field.
            riff=[(0,0,2),(3,0,1),(6,fifth,3),(10,third,1),(12,0,3)] if bar%2 else [(0,0,3),(4,12,2),(7,0,1),(9,0,2),(13,fifth,2)]
            for j,d,l in riff:
                for side in [-1,1]:
                    note(at+j*.125+.009*(side+1),r+d,.119*l,.075,'drive',.76*side)
            if bar in (19,20,21,23,24):
                for j,k in enumerate(([2,4,3,1,2] if bar%2 else [1,2,3,4,3])):
                    note(at+[0,.36,.75,1.22,1.42][j],stack[k],[.4,.38,.49,.16,.56][j],.064,'reed',.17)
        if 62<=at<76:
            for j,k,d in [(0,0,.63),(.77,12,.22),(1,0,.91)]:
                note(at+j,r+k,d,.138,'reese',-.1)
            for j in [0,1,3,5,9,11,14,15]:
                noise(at+j*.125,.06,'hat',-.45 if j<8 else .45)
            for j in range(3):
                note(at+1.01+j*.012,stack[j+1],.36,.054,'reed',.42*j-.42)
            if bar%2:noise(at+1.75,.08,'snare',.55)
        if 84<=at<92:
            for j,k in [(0,3),(.75,2),(1.25,4)]:
                note(at+j,stack[k],.43,.071,'reed',.3)
                note(at+j,stack[k]-12,.46,.064,'drive',-.32)
        if 100<=at<108:
            for j in (0,.375,.875,1.5):
                note(at+j,r,.36,.118,'reese',.19)
            for j in range(16):
                note(at+j*.125,stack[[0,1,3,2,4,1,3,5][(j+bar)%8]],.17,.047,'pluck',np.sin(j*.8)*.74)
                if j in (3,7,12,13):
                    noise(at+j*.125+.0625,.059,'snare',.39*(-1)**j)
        if 108<=at<122:
            for j in range(2):
                note(at+.008*j,stack[1+j],1.99,.051,'bow',.66*(-1)**j)
            phrase=[[3,4,5,2],[4,3,1,2],[5,4,3,2],[4,5,4,3],[3,5,3,2],[2,4,3,4],[3,2,1,0]][bar-54]
            for j,idx in enumerate(phrase):
                note(at+[0,.74,1.,1.5][j],stack[idx],[.78,.28,.58,.51][j],.058,'reed',-.16)
    # Rolls contract into the cut, leaving an unoccupied beat for White 78.
    for at,count,level in [(18,10,.081),(34,14,.094),(50.5,9,.093),(56,9,.064),
                           (82.25,10,.106),(90,13,.084),(98,14,.119),(120,11,.106)]:
        for i in range(count):
            k=i/count
            drum(at+(1.49 if at!=50.5 else 1.03)*(1-(1-k)**1.3),level*(.25+.75*k),78+69*k,.6*(-1)**i,True)
    for at in [1.,4.,20.,30.,36.,40.,52.,57.5,60.,62.25,71.,84.,92.,98.5,100.,108.,122.,126.]:
        drum(at,.131 if at not in [60,122] else .197,48)
    # Foley timing is aligned to the transient, not the head of each recording.
    flight,sr=sf.read('score/flight.wav')
    assert sr==R
    def sample(start,end):
        x=flight[round(start*R):round(end*R)]
        return x*form(np.arange(len(x))/R,.015,.044)[:,None]
    dive=sample(.04,1.39)
    impact=sample(3.08,5.32)
    stop=sample(6.05,8.76)
    for j,at in enumerate([1.4,7.55,12.2,15.8,22.42,26.4,31.82,36.98,41.3,46.2,58.27,60.41,
                           65.28,68.6,70.12,73.8,83.43,86.63,94.94,101.63,104.26,110.2,113.53,121.2,126.47]):
        if j%3==2:continue
        rate=[.49,.76,.6,.42,.82][j%5]
        fly=filt(dive,[50,380],'bandpass')
        sampling=np.arange(0,len(fly)-1,rate)
        flown=np.stack([np.interp(sampling,np.arange(len(fly)),x) for x in fly.T],1)
        put(lines,at-.19/rate,flown,.4 if j%3 else .53,(-1)**j*.76)
    for at in [19.93,35.89,51.84,59.48,71.,83.89,99.88,107.92,121.8]:
        put(lines,at-2.41,stop,.57)
    for at in [4.,20.,36.,51.,57.5,60.,62.25,71.,84.,98.5,100.,108.,122.,126.]:
        put(kit,at-.27,impact,.78 if at in (60.,122.) else .50)
    for j in range(8):
        noise(122+.0625*(j+1),.067,'rim',-.78+j*.22)
    # Preserve open headroom at dense attacks and an actual silence before L11.
    duck=1.-.28*np.minimum(1,np.max(np.abs(kit),axis=1)*4)
    base*=duck[:,None]
    tail=gain([(0,1),(57.6,1),(59.12,.77),(59.58,0),(59.82,0),(60,1),(128,1)])
    for at in [61.96,70.96,83.77,91.77,99.76,121.78]:
        end=np.ceil(at) if at!=61.96 else 62.25
        tail*=np.interp(t,[at-.03,at,end-.012,end],[1,.06,.06,1])
    lead+=lines*tail[:,None]
    base+=kit*tail[:,None]
