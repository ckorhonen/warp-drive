# Warp Drive

A Mac screen saver that sends blue and amber starlight streaming past a rippling white horizon. Metal draws each frame in real time, so the stars keep changing as you fly.

**[Download for Mac](https://github.com/ckorhonen/warp-drive/releases/download/v1.1.0/Warp-Drive-macOS.zip)** · [Cinematic · 24 fps](https://github.com/ckorhonen/warp-drive/releases/download/v1.1.0/Warp-Drive-1080p24.mp4) · [Smooth · 60 fps](https://github.com/ckorhonen/warp-drive/releases/download/v1.1.0/Warp-Drive-1080p60.mp4) · [Checksums](https://github.com/ckorhonen/warp-drive/releases/tag/v1.1.0)

![Blue and amber star trails radiating from a glowing horizon](Docs/preview.jpg)

## Install

Requires macOS 13 or later and a Metal-capable Mac. The download is signed with Developer ID and notarized by Apple. It includes both Apple silicon and Intel builds.

1. Unzip **Warp-Drive-macOS.zip** and double-click **Warp Drive.saver**.
2. Choose **Install for this user** if prompted.
3. Open **System Settings**, search for **Screen Saver**, and select **Warp Drive**.

The screen saver runs silently and works offline. To uninstall it, select another screen saver and remove `Warp Drive.saver` from `~/Library/Screen Savers/`.

## Choose a frame rate

In **System Settings → Screen Saver**, select Warp Drive and open **Options**. Choose **Cinematic (24 fps)** and save. **Smooth (60 fps)** is the default. Both modes cover the same distance in the same time. The small settings preview normally runs at up to 30 fps.

On Apple TV, press **Select**, move to **Frame rate** and press **Left** or **Right**. The app remembers your choice. This setting applies to the screen saver and the Apple TV app. The standalone Mac viewer keeps its original frame rate.

![Frame rate selected in the Apple TV controls](Docs/controls.jpg)

## Build from source

With the Xcode command line tools installed, run `./build.sh`. The local build appears in `Output/Warp Drive.saver`.

See [Development](Docs/Development.md) for the rendering details, playback checks and video export instructions.

## Apple TV and Mac app

The universal tvOS + macOS app project lives in [Apps/WarpDrive](Apps/WarpDrive/).
Both apps share the Metal flight field. Generate or
open the Xcode project, then build the `WarpDriveMac` or `WarpDrive` scheme:

```sh
cd Apps/WarpDrive
xcodegen generate
xcodebuild -project WarpDrive.xcodeproj -scheme WarpDriveMac \
  -configuration Release -destination 'platform=macOS,arch=arm64' build
```

[Explore the flights](https://warp.v1be.codes/) · [Website source](Site/) · [Screenshots, previews and press kits](Marketing/README.md)

## Project information

Warp Drive is licensed under the [MIT License](LICENSE). Please follow the
[security policy](SECURITY.md) for private vulnerability reports.

<!-- BEGIN FLIGHT GALLERY -->
## The other flights

<div align="center">
<table>
<tr>
<td align="center" valign="top" width="33%">
<a href="https://github.com/ckorhonen/warp-farpoint">
<img src="Docs/Flights/farpoint.jpg" width="240" alt="Farpoint preview — A distant sun through blue and copper clouds">
<br><strong>Farpoint</strong></a>
</td>
<td align="center" valign="top" width="33%">
<a href="https://github.com/ckorhonen/warp-blueshift">
<img src="Docs/Flights/blueshift.jpg" width="240" alt="Blueshift preview — Blue clouds curling around a white opening">
<br><strong>Blueshift</strong></a>
</td>
<td align="center" valign="top" width="33%">
<a href="https://github.com/ckorhonen/warp-crimson-drift">
<img src="Docs/Flights/crimson-drift.jpg" width="240" alt="Crimson Drift preview — Scarlet clouds with dark pockets and distant lightning">
<br><strong>Crimson Drift</strong></a>
</td>
</tr>
<tr>
<td align="center" valign="top" width="33%">
<a href="https://github.com/ckorhonen/warp-emberfall">
<img src="Docs/Flights/emberfall.jpg" width="240" alt="Emberfall preview — A rolling storm of glowing fragments and hot cinders">
<br><strong>Emberfall</strong></a>
</td>
<td align="center" valign="top" width="33%">
<a href="https://github.com/ckorhonen/warp-slipstream">
<img src="Docs/Flights/slipstream.jpg" width="240" alt="Slipstream preview — Blue shafts of light bending through a turning current">
<br><strong>Slipstream</strong></a>
</td>
<td align="center" valign="top" width="33%">
<a href="https://github.com/ckorhonen/warp-prism-run">
<img src="Docs/Flights/prism-run.jpg" width="240" alt="Prism Run preview — Fine white stars with restrained spectral edges on long trails">
<br><strong>Prism Run</strong></a>
</td>
</tr>
</table>
</div>
<!-- END FLIGHT GALLERY -->
