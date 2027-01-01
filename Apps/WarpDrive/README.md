# Warp Drive

Warp Drive is a real-time light-field flight for Apple TV and Mac. The Mac
viewer uses the same `FlightRenderer`, `Flight.msl`, horizon profile, and
scene controls as the tvOS app. It adds a native SwiftUI presentation layer
for previewing, tuning, replaying, and exporting the scene.

The Apple TV app also offers Cinematic 24 fps in Flight controls.

## Targets

- `WarpDrive`: original tvOS app, bundle identifier `codes.v1be.warpdrive`
- `WarpDriveMac`: Mac App Store viewer, the same bundle identifier for a
  universal purchase

Both targets are generated from `project.yml`. The Mac target uses App Sandbox,
Hardened Runtime, the original MIT license, and the bundled privacy manifest.
It has no network service, analytics, account, or external runtime dependency.

## Build

```sh
xcodegen generate
xcodebuild -project WarpDrive.xcodeproj -scheme WarpDriveMac \
  -configuration Release -destination 'platform=macOS,arch=arm64' archive
```

Use an Apple Developer team identity for the archive intended for App Store
Connect. The local QA build can disable signing; it is not a distribution
artifact.

For a local, borderless Metal render at the App Store capture size, run
`Tools/CheckViewer.sh`. It writes five 2880 × 1800 frames to the ignored
`build/ViewerCheck/frames/` directory. Set `OUTPUT_DIR` to choose another
local destination.

## License and security

Source is available under the [MIT License](LICENSE). See [SECURITY.md](SECURITY.md)
for release verification and private vulnerability-reporting guidance.
