# Warp Drive

A Mac screen saver that sends blue and amber starlight streaming past a rippling white horizon. Metal draws each frame in real time, so the stars keep changing as you fly.

**[Download Warp Drive for macOS](https://github.com/ckorhonen/warp-drive/releases/latest/download/Warp-Drive-macOS.zip)** · [15-second preview](https://github.com/ckorhonen/warp-drive/releases/latest/download/Warp-Drive-1080p60.mp4) · [Release notes](https://github.com/ckorhonen/warp-drive/releases/latest)

![Blue and amber star trails radiating from a glowing horizon](Docs/preview.jpg)

## Install

Requires macOS 13 or later and a Metal-capable Mac. The download is signed with Developer ID and notarized by Apple. It includes both Apple silicon and Intel builds.

1. Unzip **Warp-Drive-macOS.zip** and double-click **Warp Drive.saver**.
2. Choose **Install for this user** if prompted.
3. Open **System Settings**, search for **Screen Saver**, and select **Warp Drive**.

The screen saver runs silently and works offline. To uninstall it, select another screen saver and remove `Warp Drive.saver` from `~/Library/Screen Savers/`.

## Build from source

With the Xcode command line tools installed, run `./build.sh`. The local build appears in `Output/Warp Drive.saver`.

See [Development](Docs/Development.md) for the rendering details, playback checks and video export instructions.

## Project information

Warp Drive is licensed under the [MIT License](LICENSE). Please follow the
[security policy](SECURITY.md) for private vulnerability reports.
