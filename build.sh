#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
bundle="Output/Warp Drive.saver"
contents="$bundle/Contents"
mkdir -p build "$contents/MacOS" "$contents/Resources"
base=(-mmacosx-version-min=13.0 -fobjc-arc -O2 -Wall -Wextra -Werror -I Sources -framework Foundation -framework Metal -framework QuartzCore)
native=(-framework ScreenSaver -framework AppKit)
clang "${base[@]}" "${native[@]}" Tools/Render.m -o build/render
clang "${base[@]}" "${native[@]}" Tests/HostCheck.m -o build/HostCheck
clang "${base[@]}" "${native[@]}" -arch arm64 -arch x86_64 -bundle Sources/WDRenderer.m Sources/CinematicSettings.m Sources/WarpDriveView.m -o "$contents/MacOS/WarpDrive"
cp -X Sources/Info.plist "$contents/"
cp -X Resources/Flight.metal Resources/Horizon.lut Resources/thumbnail.png Resources/thumbnail@2x.png "$contents/Resources/"
plutil -lint "$contents/Info.plist"
# A synced Documents folder may set FinderInfo on a new bundle directory.
if xattr -p com.apple.FinderInfo "$bundle" >/dev/null 2>&1; then
    xattr -d com.apple.FinderInfo "$bundle"
fi
codesign --force --sign - --timestamp=none "$bundle"
codesign --verify --strict --verbose=2 "$bundle"
lipo -archs "$contents/MacOS/WarpDrive"
