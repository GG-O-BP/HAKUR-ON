# SPDX-License-Identifier: MPL-2.0
"""Author the Game 4 flight path and dolly out to protect the playable area.

Times are seconds, aim uses SGF intersections (0..18), yaw rotates the board
under the viewing direction, tilt is measured from the surface normal, and
magnification is relative to the 24-unit vertical span of the overhead view.
"""
from pathlib import Path
import json
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import maximum_filter1d, gaussian_filter1d
from scipy.spatial.transform import Rotation

# time    x     y    yaw    tilt  bank   zoom   vertical FOV
KEYS = [
# Cross the empty grid at eye level, climb to show the four corners.
 (0,    1, 16,  35,  83, -13, 3.8, 72),
 (1.6,  8, 10,  19,  77,   6, 3.1, 66),
 (2.65,14,  4, -11,  56,   9, 2.3, 55),
 (3.7,  9,  9,   0,   0,   0, 1.0, 27),
 (6.4,  9,  9,   0,   0,   0, 1.0, 27),
 (7.4, 12, 13,  14,  36,  -6, 1.85,43),
 (8.4, 14, 15, -11,  61, -10, 3.25,55),
 (9.3, 10, 14, -42,  48,   6, 2.0, 46),
 (10.7, 4, 13, -22,  36,   8, 2.3, 44),
 (12.2,10, 15,  31,  62, -11, 2.5, 54),
 (13.1,10, 14,  24,  46,   4, 1.78, 43),
 (14.4, 7,  8,   2,  37,   7, 1.24,36),
 (16.6, 4,  4, -32,  48,   2, 2.2, 47),
 (18.3, 5,  8, -13, -28,  -7, 1.3, 37),
 (19.6, 9,  8,   4,   6,  -3, 1.0, 32),
 (21.5, 9, 10,  13,  32,  -8, 1.15,42),
# Left side ladder. From the lower left, travel north through the stones.
 (22.65,3,12,   13,  47, -10, 2.45,52),
 (24.35,3, 9,  -15,  62,   8, 3.7, 61),
 (25.5, 4, 8.6,-29,  65,   6, 4.7, 62),
 (27.4, 4, 7,   24,  61, -11, 4.2, 60),
 (28.5, 3, 9,   42,  26, -14, 3.25,43),
 (30.2, 5, 6,  -15,  62,  13, 4.4, 50),
 (31.5, 6, 5,  -48,  48,   7, 2.9, 56),
 (32.8,11, 3,   -8,  20, -10, 2.15,39),
 (34,  12, 2,   17,  52,   6, 2.75,39),
 (35.9, 9, 7,    0,   0,   0, 1.09,28),
# Storm. Skate sideways along the front, then cross it on a high arc.
 (36.6,13, 8,   19,  27, -12, 2.2, 41),
 (38.1,15, 9,   63,  70,  -7, 4.05,64),
 (40.1,13, 8,   23,  61,  11, 4.8, 60),
 (41.8,12, 6,  -32,  55,  13, 4.4, 53),
 (43,  12, 6,  -54,  46,  -4, 3.9, 49),
 (44.6,13, 8,  -16,   0,  -3, 3.28,30),
 (46.5,13, 5,   31, -51, -13, 2.82,49),
 (48.2,12, 7,   41, -62,   8, 2.44,57),
 (50.4,13, 8,   -5, -21,  10, 2.85,41),
 (51.3,11, 9,  -20,  39,  -6, 2.11,41),
# Pull the plug. Shallow push, then fly from F17 to the wedge.
 (52.5, 9, 9,    0,   0,   0, 1.01,27),
 (53.6, 9, 9,    0,   0,   0, 1.01,27),
 (55.6, 6, 5,   -6,  23,   2, 1.86,40),
 (57.5, 5, 2,  -22,  40,   3, 3.45,47),
 (58.02,5.5,3,   77,  44,  -9, 3.6, 61),
 (58.3, 6, 4,  136,  78, -15, 3.7, 68),
 (59.1, 9, 7,  176,  62,   6, 5.4, 57),
 (59.8,10, 8,  178,  27,   2, 6.35,35),
 (60,  10, 8,  178,  27,   2, 6.35,35),
 (60.48,10,8,  270,  77, -12, 1.83,54),
 (61.05,10,8,  338,  46,   7, 1.06,44),
 (61.48,10,8,  368,  26,  10, 1.4, 37),
 (62.24, 9,9,  360,   0,   0, 3.38,35),
 (62.62,10,9,  351, -24,  -8, 2.62,50),
 (64.1,11, 8,  333, -47,  10, 3.2, 43),
 (65.6,13,10,  370,  41, -12, 3.6, 52),
 (67.8,15,10,  427,  63,   6, 4.6, 65),
 (69.2,16,11,  387,  64,  -8, 3.86,54),
 (70.4,11,10,  337,  45,  11, 2.4, 43),
 (71.1,10, 9,  349,  54,   3, 4.6, 42),
 (71.95,13,9,  374,  33,  -3, 2.16,50),
 (73.45,10,10, 372,  13,  -9, 1.29,32),
 (75.5, 9, 9,  354, -19,   0, 1.07,32),
# Paper interlude and a hard cut of the left group.
 (76.4, 9, 9,  360,   0,   0, 1.,  27),
 (78.2, 9, 9,  360,   0,   0, 1.18,27),
 (80.5, 7,11,  378,  39,  -8, 2.45,46),
 (82.2, 5,11,  332,  46,   0, 2.63,48),
 (83.9, 3, 4,  346,  55,  11, 3.45,60),
 (85.2, 3, 6,  356,  57, -11, 3.65,57),
 (86.8, 4,11,  388, -43,  -6, 2.2, 51),
 (88.45,3, 7,  382, -41,   3, 2.8, 47),
 (90.2, 5,11,  345,  26,   4, 1.81,41),
 (91.6, 8, 8,  360,   0,   0, .95, 28),
# Widely separated notes in this passage need a full-board view.
 (93.4, 5, 5,  379,  57, -14, 2.12,57),
 (95.35,4,10,  338, -29,   2, 1.94,43),
 (97.2, 9,10,  351,  19,  11, 1.02,35),
 (98.5, 8,13,  376, -24,  -6, 1.37,41),
 (100.5,14,10, 395,  36, -12, 1.47,38),
 (101.3,15, 6, 372,  41,   2, 2.42,49),
 (102.08,10, 9, 360,  1,   0, 1.06,28),
 (103.,10, 9,  359, -14,   1, 1.,  27),
 (104.39,15, 5, 342, -47,  12, 2.47,44),
 (105.26,10, 9,360,0,0,1.,27),
 (106.25,8, 9, 360,   0,   0, 1.,  27),
# Follow the southern rim then race to the eight-stone capture.
 (107.5, 3,11, 343,  36,  10, 1.96,50),
 (109.6, 5,15, 389,  54,  -6, 2.16,55),
 (110.85,4,17, 423,  68,  -9, 3.83,59),
 (111.87,2,13, 363,  51,  -8, 2.31,40),
 (112.78, 3,10, 360,  35,   6, 1.75,40),
 (114.0, 7, 5, 354,   0,  -7, 1.42,34),
 (115.6, 9, 3, 327, -42,  12, 2.14,46),
 (117.2,12, 5, 369,  32, -11, 1.61,43),
 (119.2,15,12, 397,  47,   5, 1.54,49),
 (120.45,16,11,357,  24, -10, 1.83,47),
 (121.5,16, 8, 305,  66,  10, 3.27,58),
 (122., 16, 9, 314,  58,   6, 3.55,48),
 (122.7,14, 9, 379,  31, -11, 2.98,45),
 (123.6,13,10, 388, -21,   5, 2.24,46),
 (124.6,10,14, 356,  54,   8, 2.21,52),
 (125.7, 9,15, 342,  67,  -6, 3.71,55),
 (126.,  9,15, 342,  67,  -6, 3.71,55),
 (127.2, 9, 9, 360,   0,   0, 1.,  27),
 (128.,  9, 9, 360,   0,   0, .97, 27)]
def solve():
    keys=np.array(KEYS)
    ts=np.arange(128*60+1)/60
    x,y,yaw,tilt,bank,zoom,fov=PchipInterpolator(keys[:,0],keys[:,1:])(ts).T
    origins=np.stack((x-9,9-y,np.zeros_like(y)),1)
    rot=Rotation.from_euler('zxz',np.stack([yaw,-tilt,bank],1),degrees=True).as_matrix()
    focal=450/np.tan(np.deg2rad(fov/2))
    dist=focal/(37.5*zoom)
    # Compute the minimum boom length over the full note window including both
    # ends of slides and the eight captured stones. Ease out before the constraint.
    protected=np.zeros_like(ts)
    chart=json.loads(Path('assets/stage/chart.json').read_text())
    for i,m in enumerate(chart):
        p=np.array([m['x']-9,9-m['y'],.08])
        targets=[p]
        if m['kind']=='slide':
            d=np.array([1. if p[0]<0 else -1.,.72 if p[1]<0 else -.72,0.])
            if i%3==0:d[0]*=.2
            if i%3==1:d[1]=0
            targets.append(p+d*3.25/np.linalg.norm(d))
        for pt in targets:
            a,b,c=np.einsum('ijk,ik->ij',rot,pt-origins).T
            need=c+focal*np.maximum(abs(a)/438,np.maximum(b/342,-b/293))
            on=np.clip((ts-m['start']+1.32)/.39,0,1)*np.clip((m['time']+.56-ts)/.35,0,1)
            protected=np.maximum(protected,need*on)
    extra=np.maximum(protected-dist,0.)
    extra=np.maximum(extra,gaussian_filter1d(maximum_filter1d(extra,21),7.1))
    dist+=extra
    angles=np.stack((yaw,tilt,bank),1)
    out=np.column_stack([origins[:,:2],angles,dist,fov])
    out.astype('<f4').tofile('assets/stage/camera.dat')
    actual=focal/dist/37.5
    height=dist*rot[:,2,2]
    print('Peak zoom %.2f, minimum height %.2f, above 2x %.2fs, above 3x %.2fs'%(max(actual),min(height),sum(actual>2)/60,sum(actual>3)/60))
    for k in np.arange(0,128,16):
        print('%3d'%k,' '.join('%3.1f'%z for z in actual[k*60:(k+16)*60:60]))
if __name__=='__main__':solve()
