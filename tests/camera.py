# SPDX-License-Identifier: MPL-2.0
"""Check the clear line of sight from the authored lens to each input.

Use the stationary ellipsoids for stones already on the board. The actual
engine projection and the attack/release windows are tested in projection.gd.
"""
from pathlib import Path
import json
import numpy as np
from scipy.spatial.transform import Rotation
from sgfmill import sgf, boards

path=np.fromfile('assets/stage/camera.dat','<f4').reshape(-1,7)
assert path.shape==(128*60+1,7) and np.all(np.isfinite(path))
times=np.arange(len(path))/60
rot=Rotation.from_euler('zxz',path[:,[2,3,4]]*[1,-1,1],degrees=True).as_matrix()
camera=rot[:,2]*path[:,5,None]
camera[:,:2]+=path[:,:2]
mag=12/(np.tan(np.deg2rad(path[:,6]/2))*path[:,5])
assert np.min(camera[:,2])>.43
assert mag[3600]>=6.3 and mag.min()>.68 and np.count_nonzero(mag>3)>=60*20
chart=json.loads(Path('assets/stage/chart.json').read_text())
board=boards.Board(19)
game=sgf.Sgf_game.from_bytes(Path('assets/stage/game4.sgf').read_bytes())
blocked=[]
samples=0
for m,n in zip(chart,game.get_main_sequence()[1:],strict=True):
    target=np.array([m['x']-9,9-m['y'],.08])
    stones=np.array([[x-9,y-9,.195] for col,(y,x) in board.list_occupied_points()])
    col,pt=n.get_move()
    board.play(*pt,col)
    if not len(stones):
        continue
    valid=(times>=m['start']-1.12)&(times<m['time'])
    samples+=np.count_nonzero(valid)
    # In scaled space the stones are unit spheres. Find the closest point of
    # the finite eye-to-target segment to each sphere centre.
    direction=(camera[valid]-target)/[.4825,.4825,.193]
    delta=(stones-target)/[.4825,.4825,.193]
    u=(direction@delta.T)/np.sum(direction**2,axis=1)[:,None]
    gap=u.clip(0,1)[:,:,None]*direction[:,None,:]-delta
    if (np.sum(gap*gap,axis=2)<1).any():
        blocked.append(m['n'])
print('Planned zoom %.2fx, above 2x %.2fs, above 3x %.2fs' %
      (mag.max(),(mag>2).sum()/60,(mag>3).sum()/60))
print('Clearance %.2f grid spacings, tested %d sight lines, blocked moves %s' %
      (min(camera[:,2]),samples,blocked))
assert not blocked
