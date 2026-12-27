# SPDX-License-Identifier: MPL-2.0
"""Precompute 20 music-dependent frequency envelopes at 60 Hz, including for seeking."""
import sys
from pathlib import Path
k=sys.argv[1] if len(sys.argv)>1 else ""
import numpy as np, soundfile as sf
from scipy.ndimage import gaussian_filter1d
x,r=sf.read(f'assets/stage/score{k}.ogg',dtype='float32')
assert r==48000 and len(x)%800==0
y=np.pad(x.mean(1),2048)
frames=np.lib.stride_tricks.sliding_window_view(y,4096)[::800][:-1]
edges=np.unique(np.rint(np.geomspace(3,1180,21)).astype(int))
def summarize(samples):
    powers=abs(np.fft.rfft(samples*np.hanning(4096)))**2
    return np.stack([np.sqrt(powers[:,i:j].mean(1)) for i,j in zip(edges,edges[1:])],axis=1)
q=np.concatenate([summarize(seq) for seq in np.array_split(frames,32)])
q=gaussian_filter1d(q,1.8,axis=0)
q=np.clip((q/np.percentile(q,99,axis=0))**.65,0,1)
assert q.shape==(len(x)//800,20)
np.rint(q*255).astype('uint8').tofile(f'assets/stage/bands{k}.dat')
