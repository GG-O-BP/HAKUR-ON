# SPDX-License-Identifier: MPL-2.0
"""Different choreography for each score. The frustum solver protects projected gestures."""
from pathlib import Path
import sys,json
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import gaussian_filter1d,maximum_filter1d
from scipy.spatial.transform import Rotation
# Motion themes: brass swing, orbital accel, measured waltz, metal whip pans.
RIG={
 1:([0,24,-12,-30,10,27,-14,28,8,0],[0,44,61,29,72,46,23,62,53,39],[1,1.7,2.5,1.23,3.8,1.78,1.2,2.92,2,1.52],4),
 2:([0,34,87,144,180,207,271,304,360],[0,54,28,71,0,66,59,17,39],[1.02,1.73,2.4,3.6,1.13,2.87,3.76,2.7,1.32],6),
 3:([0,-14,-44,-74,-103,-116,-91,-50,-19,0],[0,48,58,30,63,54,38,68,34,7],[.99,1.72,2.87,1.16,2.4,3.1,1.55,3.75,1.96,1.12],6),
 5:([0,-35,-56,15,30,78,122,177,209,252,306,360],[0,69,75,14,48,62,12,71,77,51,33,21],[1,2.85,4.1,1.21,1.61,2.61,1.11,3.6,3.95,2.37,1.86,1.26],6)}
def solve(k):
    def file(kind,ext='json'):return Path(f'assets/stage/{kind}{k}.{ext}')
    meta=json.loads(file('match').read_text());chart=json.loads(file('chart').read_text())
    dur=meta['duration'];turn,pitch,mag,beats=RIG[k];spb=60/meta['bpm']
    top=chart[meta['hero']-1];peak=top['time'];end=chart[-1]['time']
    def aim(t,zoom):
        active=[m for m in chart if t-1.1<m['time'] and t+1.48>m['start']]
        if not active:return 9,9
        weights=[(1+m['weight'])*np.exp(-.85*abs(m['time']-t-.24)) for m in active]
        center=np.average([[m['x'],m['y']] for m in active],axis=0,weights=weights)
        return 9+(center-9)*np.clip((zoom-1)*1.13,0,1)
    rig=[[0,9,9,-32,73,-9,3.77,67],[1.23,8,7,18,66,4,2,67],[2.84,9,9,0,0,0,1,27]]
    for j,t in enumerate(np.arange(chart[0]['time']+.55,end-.92,spb*beats)):
        if abs(t-peak)<2.13:continue
        i=j%len(turn);turns=j//len(turn)
        z=mag[i];degrees=turn[i]+(360*turns if k in [2,5] else 0)
        tilt=pitch[i];bank=(1 if i%2 else -1)*tilt*(.11 if k==3 else .19)
        if i==0:degrees=round(degrees/360)*360
        x,y=aim(t,z)
        rig.append([t,x,y,degrees,tilt,bank,z,27+tilt*.49])
    near=min(rig,key=lambda r:abs(r[0]-peak))[3]
    yaw=round(near/90)*90
    for dt,z,yw,tilt,bank,fov in [(-1.87,1.65,-50,52,-7,49),(-1.02,3.36,-21,73,9,64),(-.23,6.3,0,21,0,33),(0,6.3,0,21,0,33),(.64,2.1,37,63,-16,59),(1.75,1.12,59,20,4,35)]:
        rig.append([peak+dt,9+(top['x']-9)*min(1,z/2),9+(top['y']-9)*min(1,z/2),yaw+yw,tilt,bank,z,fov])
    last=round(max(rig,key=lambda r:r[0])[3]/360)*360
    rig.extend([[end-.7,chart[-1]['x'],chart[-1]['y'],last-23,64,8,3.5,58],[end,chart[-1]['x'],chart[-1]['y'],last-18,41,2,2.8,49],[end+.89,9,9,last,0,0,.99,27],[dur,9,9,last,0,0,.99,27]])
    keys=np.array(sorted(rig))
    ts=np.arange(round(dur*60)+1)/60
    x,y,yaw,tilt,bank,z,fov=PchipInterpolator(keys[:,0],keys[:,1:])(ts).T
    origins=np.stack((x-9,9-y,np.zeros_like(y)),1)
    rot=Rotation.from_euler('zxz',np.stack([yaw,-tilt,bank],1),degrees=True).as_matrix()
    focal=450/np.tan(np.deg2rad(fov/2))
    dist=focal/(37.5*z)
    protected=np.zeros_like(ts)
    for i,m in enumerate(chart):
        p=np.array([m['x']-9,9-m['y'],.08])
        targets=[p]
        if m['kind']=='slide' and m['n']!=meta['hero']:
            d=np.array([1. if p[0]<0 else -1.,.72 if p[1]<0 else -.72,0.])
            if i%3==0:d[0]*=.2
            if i%3==1:d[1]=0
            targets.append(p+d*3.25/np.linalg.norm(d))
        for pt in targets:
            a,b,c=np.einsum('ijk,ik->ij',rot,pt-origins).T
            need=c+focal*np.maximum(abs(a)/430,np.maximum(b/328,-b/288))
            lead=.79 if i==meta["hero"] else 1.27
            on=np.clip((ts-m['start']+lead)/.44,0,1)*np.clip((m['time']+.48-ts)/.33,0,1)
            protected=np.maximum(protected,need*on)
    extra=np.maximum(protected-dist,0.)
    dist+=np.maximum(extra,gaussian_filter1d(maximum_filter1d(extra,21),6.3))
    if k==5:
        for move in (231,243):
            t=chart[move-1]['time']-.14
            dist*=1+.13*np.exp(-((ts-t)/.48)**2)
    out=np.column_stack([origins[:,:2],yaw,tilt,bank,dist,fov])
    assert np.isfinite(out).all()
    out.astype('<f4').tofile(file('camera','dat'))
    real=focal/dist/37.5
    print(k,'max %.2f  hero %.2f  close %.2fs  flight %.2fs'%(max(real),real[round(peak*60)],sum(real>2)/60,sum(tilt>55)/60))
if __name__=='__main__':
    for k in (sys.argv[1:] or [1,2,3,5]):solve(int(k))
