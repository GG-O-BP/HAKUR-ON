# SPDX-License-Identifier: MPL-2.0
"""Offline game master with a separate, deterministic hit track for the movie."""
import json, subprocess
from pathlib import Path
import numpy as np
import soundfile as sf
from scipy.signal import butter,sosfilt,fftconvolve
R=48000
N=128*R
np.random.seed(78)
rows=json.load(open('assets/stage/chart.json'))
src,sr=sf.read('analysis/opus/audio.flac',dtype='float32')
assert sr==R and len(src)>R*125
base=np.zeros((N,2),np.float32)
base[:len(src)]=src
t=np.arange(N,dtype=np.float32)/R
def fade(a,b):return np.clip((t-a)/(b-a),0,1)
# Short rests carve space for the wedge, the first recapture and the final cut.
for a,b,g,d in [(59.26,59.63,0,60),(71.,71.11,.58,71.24),(121.76,121.96,.13,122.23),(125.56,125.92,.28,126)]:
    base*=(1-(1-g)*fade(a,b)*(1-fade(d,d+.025)))[:,None]
for at in (62.25,62.375,62.5):
    i=int(at*R)
    z=base[int(62.13*R):int(62.13*R)+4800].copy()
    x=np.linspace(0,1,len(z))
    b=(np.sin(x*np.pi)*.73)[:,None]
    base[i:i+len(z)]=base[i:i+len(z)]*(1-b)+z*b
base*=.80
lead=np.zeros_like(base)
foley=np.zeros_like(base)
def put(dest,at,sig,amp=1,pan=0):
    p=int(round(at*R)); n=min(N-p,len(sig))
    if p<0 or n<=0:return
    v=np.asarray(sig[:n])*amp
    if v.ndim==1:v=v[:,None]
    dest[p:p+n]+=v*np.sqrt([1-pan,1+pan])
def chime(midi,d,white=True):
    u=np.arange(round(R*d))/R
    f=440*2**((midi-69)/12)
    a=2*np.pi*f*u
    h=(1,2.007,3.01,5.12,6.99) if white else (1,1.995,3.04,4.911,7.03)
    s=sum(np.sin(a*r+np.sin(a*2)*.39*np.exp(-u*13))*np.exp(-u*(2.6+r*1.5)/d)*g for r,g in zip(h,[1,.44,.2,.145,.07]))
    return s*(1-np.exp(-u*1450))*np.minimum(1,(d-u)*80)
def boom(at,amp=1.,f=47):
    u=np.arange(R*2)/R
    put(lead,at,np.sin(2*np.pi*(u*f+2.8*(1-np.exp(-u*31))))*np.exp(-u*3)*(1-np.exp(-u*320)),amp)
def air(at,d,power,rev=False):
    u=np.arange(round(R*d))/R
    a=sosfilt(butter(3,[500,8800],fs=R,btype='bandpass',output='sos'),np.random.randn(len(u)))
    a*=np.exp(-u/d*6)*(1-np.exp(-u*200))
    put(lead,at-d if rev else at,a[::-1] if rev else a,power)
stone=Path('score/stone.wav')
if not stone.exists():
    assert Path('.tools/stone.wav').exists()
    stone.write_bytes(Path('.tools/stone.wav').read_bytes())
fx,r=sf.read(stone)
assert r==R
for i,time in enumerate([.36227,2.42156,4.4618]):
    clip=fx[int((time-.008)*r):int((time+.312)*r)].copy()
    first=np.where(np.abs(clip).max(1)>.004)[0][0]
    clip=clip[max(first-10,0):]
    clip=clip/np.max(np.abs(clip))*np.clip(np.arange(len(clip))[::-1,None]/1500,0,1)
    sf.write('assets/stage/hit%d.wav'%i,clip,R)
for m in rows:
    n=m['n'];at=m['time'];pitch=m['midi'];w=m['side']=='W';pan=.58*(m['x']-9)/9
    accent=m['velocity']/106
    loud=(.063 if at<20 or 52<=at<60 or at>=124 else .10)*accent
    d=.35+.43*m['length']
    a=chime(pitch if w else pitch-12,d,w)
    put(lead,at,a,loud,pan)
    put(lead,at+.375,a,loud*.14,-pan)
    if m['kind'] in ('slide','hold'):
        t0=m['start'];u=np.arange(round((at-t0)*R))/R
        f=440*2**((pitch-69)/12)
        s=np.sin(2*np.pi*f*(u*(.75+.125*u/(at-t0)) if m['kind']=='slide' else u))
        put(lead,t0,s*np.sin(np.pi*u/(at-t0)),.024,pan)
        put(lead,t0,chime(pitch,.3),.038,pan)
    if m['kind']=='chord':
        put(lead,at,chime(pitch+12,.96),.028,pan)
    if n in (1,37,51,69,78,79,87,91,94,115,138,176,178,180):
        boom(at,.12 if n!=78 else .23,36.7 if n!=79 else 38.9)
        air(at,1.5,.048 if n!=78 else .105)
        if n in (37,51,69,87,115,138):air(at,.65,.044,True)
    if n==77:put(lead,at,chime(61,1.55),.09)
    if n==78:
        for j,p in enumerate([50,57,65,74,81,86,89,93]):
            put(lead,at+j*.043,chime(p,3.4),.098-j*.005,(-1)**j*.48)
    if n==79:
        for j in range(3):put(lead,at+j*.125,chime(51-j,1.3),.077,j*.5-.5)
    if m['captures']:
        for j in range(m['captures']):
            put(lead,at+.0625*(j+1),chime( [74,77,79,81,84,86,89,93][j],1.6),.073,.8*(-1)**j)
    if n==180:
        for j,p in enumerate((38,50,57,62,69,74,77,81)):put(lead,at+.016*j,chime(p,2.7),.072)
    i=2 if m['cue'] else int(w)
    clip,s=sf.read('assets/stage/hit%d.wav'%i)
    put(foley,at,clip,[.255,.23,.305][i])
from arrange import arrange
arrange(base,lead,put,rows)
from scenes import arrange as chapters
chapters(4,rows,base,lead,lead)
reverb=np.random.randn(R*2,2)*np.exp(-np.arange(R*2)[:,None]/(R*.43))
reverb[:1200]=0
reverb/=np.sqrt((reverb**2).sum(0))
lead+=fftconvolve(lead,reverb,axes=(0,))[:N]*.18
master=(base+lead)*fade(0,.16)[:,None]*(1-fade(126.52,127.98))[:,None]
# Control short peaks without bringing up the intentional rests.
from scipy.ndimage import maximum_filter1d,gaussian_filter1d
ceilings=maximum_filter1d(np.max(abs(master),axis=1),int(.079*R))
gain=gaussian_filter1d(np.minimum(1.,.76/np.maximum(.001,ceilings))[::48],9.)
master=np.tanh(master*np.repeat(gain,48)[:,None]*1.47)*.94
sf.write(".tools/instrumental.wav",master,R,subtype="PCM_24")
subprocess.run([".tools/ffmpeg","-loglevel","error","-y","-i",".tools/instrumental.wav","-c:a","libvorbis","-q:a","8","assets/stage/score.ogg"],check=True)
# Use the actual encoded stem and hit sample gains in the video.
decoded,_=sf.read('assets/stage/score.ogg',dtype='float32')
movie=np.clip(decoded+foley,-.995,.995)
sf.write('.tools/master.wav',movie,R)
print('peak/rms %.3f %.3f, clipped %.6f'%(abs(movie).max(),movie.std(),np.mean(abs(decoded+foley)>.995)))
