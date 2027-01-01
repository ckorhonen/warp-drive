# Development

## Rendering

`WarpDriveView` uses the macOS ScreenSaver framework to drive a Metal layer. Smooth targets 60 frames per second at full size and 30 in the settings preview. Cinematic samples elapsed time at 24 frames per second. Animation follows elapsed time, so a missed frame doesn't slow the flight.

`Resources/Flight.metal` projects 2,400 particles at two points in time. Each pair of projected positions defines a light trail. The upper and lower trails converge at slightly different points behind the horizon.

The horizon uses a 384 × 97 × 60 lookup table of light profiles. RGB describes the glow and alpha stores the vertical displacement of its center. Sampling these separately keeps the band sharp as it moves. The profiles repeat over roughly 2⅓ seconds. The camera, clouds and particle paths evolve independently.

The lookup table is included. `Tools/measure.py` documents how it was calibrated from a specific 1120 × 646 recording. It requires that recording, FFmpeg, NumPy and SciPy. Neither the recording nor the calibration tools are required to build or run the saver.

## Check a local build

Use a Mac with the Xcode command line tools. The build creates an ad hoc signed bundle, verifies its signature and lists its architectures.

```sh
./build.sh
./build/HostCheck "$PWD/Output/Warp Drive.saver"
```

Run `./Tests/CheckFrameRate.sh` after building to verify Save, Cancel, restoration and GPU frame counts in a temporary copy with isolated preferences.

The test host loads the bundle, checks preview and full-size views, resizes them, counts completed GPU frames and tests pause and resume. For an additional presentation check, run the following command on an awake, unlocked Mac. It briefly shows two windows.

```sh
./build/HostCheck "$PWD/Output/Warp Drive.saver" --visible
```

To check idle activation, install the saver and select it in System Settings. The host tests run independently of that installation.

## Export previews

`./capture.sh` uses the built bundle to render three 4K PNGs and 15-second videos at 1080p and 4K, both at 60 fps. It writes to `Output/` and replaces prior previews there. Use FFmpeg with libx264 and HEVC Main 10 VideoToolbox support.

To check the exports, install FFmpeg with ffprobe and use Python 3 with NumPy and Pillow.

```sh
./capture.sh
python3 -m venv .venv
.venv/bin/python3 -m pip install numpy Pillow
.venv/bin/python3 Tests/verify_media.py
```
