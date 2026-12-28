"""Measure the horizon's light profiles. The saver only needs the baked LUT."""
import subprocess
import sys
from pathlib import Path

import numpy as np
from scipy.ndimage import gaussian_filter, gaussian_filter1d, map_coordinates

# The first 140 presentation frames contain 70 distinct poses, with a hard cut at 66.
cmd = ["ffmpeg", "-v", "error", "-i", sys.argv[1], "-frames:v", "140", "-vf",
       "scale=in_range=pc:in_color_matrix=bt709:out_range=pc,format=rgb24,crop=1120:240:0:126",
       "-fps_mode", "passthrough", "-f", "rawvideo", "-"]
src = np.frombuffer(subprocess.check_output(cmd), np.uint8).reshape(140, 240, 1120, 3)
ordered = np.roll(src, -66, axis=0)
delta = np.abs(np.diff(ordered[:, ::2, ::2].astype('f'), axis=0)).mean(axis=(1, 2, 3))
poses = ordered[np.r_[True, delta > 2]].astype('f')
assert len(poses) == 70
# Estimate center in each column with the clipped white emission as weights.
white = np.maximum(poses[:, 75:175].min(axis=3) - 114, 0)**2
center = (white * np.arange(75, 175)[None, :, None]).sum(1) / white.sum(1)
center = gaussian_filter(center, (.42, 2.6))
height = center - center[:, 420:700].mean(1, keepdims=True)
# More samples near the peak, fewer at large offsets. The alpha channel
# holds the center's displacement separately from the RGB radiance profile.
x = np.linspace(2, 1117, 384)
y = np.linspace(-1, 1, 97)
dy = 34*y + 55*y**3
offset = np.stack([np.interp(x, np.arange(1120), h) for h in height])
lut = np.empty((70, 97, 384, 4), np.float32)
for i, pose in enumerate(poses):
    axis = np.interp(x, np.arange(1120), center[i])
    coords = np.broadcast_arrays(axis[None, :] + dy[:, None], x[None, :])
    smooth = gaussian_filter1d(pose, 1.16, axis=1)
    for j in range(3):
        lut[i, :, :, j] = map_coordinates(smooth[:, :, j], coords, order=3, mode='nearest')
    lut[i, :, :, 3] = 110 + 6 * offset[i]
# Blend the first and last ten poses at matched emission centers.
u = np.arange(10)[:, None, None, None] / 10
blend = u*u*(3-2*u)
lut[:10] = lut[60:] * (1-blend) + lut[:10] * blend
lut = gaussian_filter1d(lut[:60], .42, axis=0, mode='wrap')
dest = Path(__file__).resolve().parents[1] / 'Resources' / 'Horizon.lut'
np.clip(np.rint(lut), 0, 255).astype('uint8').tofile(dest)
print(f'Baked {dest.name}, {dest.stat().st_size} bytes')
