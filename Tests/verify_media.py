"""Decode the two exports and test motion, framing and agreement with PNGs."""
import hashlib
import json
import subprocess
from pathlib import Path

import numpy as np
from PIL import Image

out = Path(__file__).resolve().parents[1] / "Output"
for version, width, height in [('1080p60',1920,1080), ('4K60',3840,2160)]:
    path = out / f"Warp-Drive-{version}.mp4"
    info = json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-of','json',str(path)]))
    stream, = info['streams']
    assert (stream['width'],stream['height'],stream['avg_frame_rate']) == (width,height,"60/1")
    assert stream['color_space'] == stream['color_primaries'] == 'bt709'
    assert stream['color_transfer'] == 'iec61966-2-1' and stream['color_range'] == 'tv'
    cmd = ['ffmpeg','-v','error','-xerror','-i',str(path),'-vf','scale=480:270:in_color_matrix=bt709:out_range=pc',
           '-fps_mode','passthrough','-pix_fmt','rgb24','-f','rawvideo','-']
    decoded = subprocess.check_output(cmd)
    frames = np.frombuffer(decoded,'uint8').reshape(900,270,480,3)
    assert len({hashlib.sha256(frame).digest() for frame in frames}) == 900
    y = frames[:,70:145,:,0].mean(axis=2).argmax(1)+70
    assert y.min() > 92 and y.max() < 121
    changes = np.abs(np.diff(frames[:,::3,::3,:].astype('f'), axis=0)).mean((1,2,3))
    assert changes.min() > .5 and changes.max() < changes.mean()*2.1
    errors = []
    for shot in sorted((out/'Screenshots').glob('Warp-Drive-*.png')):
        image = Image.open(shot)
        assert image.size == (3840,2160)
        stamp = float(shot.stem.split('-')[-1])
        error = np.abs(np.asarray(image.resize((480,270)),dtype='f')-frames[round(stamp*60)]).mean()
        errors.append(round(float(error),2))
    assert len(errors) == 3 and max(errors) < 5
    print(f"{version} {stream['codec_tag_string']} | 900 unique frames | horizon y {y.min()}..{y.max()} / 270 | frame changes {changes.min():.2f}..{changes.max():.2f} | PNG errors {errors} / 255",flush=True)
