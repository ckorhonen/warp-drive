#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
bundle='Output/Warp Drive.saver'
out=Output
mkdir -p "$out/Screenshots"
for shot in 1.25 3.00 8.25; do
    ./build/render "$bundle" 3840 2160 "$shot" 1 60 |
        ffmpeg -nostdin -y -v error -f rawvideo -pixel_format bgra -video_size 3840x2160 -i - \
        -vf format=rgb24 -frames:v 1 -update 1 "$out/Screenshots/Warp-Drive-$shot.png"
done
# Convert RGB to limited-range Rec.709 YUV exactly once for each export.
flags=(-an -colorspace bt709 -color_primaries bt709 -color_trc iec61966-2-1 -color_range tv -movflags +faststart+write_colr)
./build/render "$bundle" 1920 1080 0 900 60 |
    ffmpeg -nostdin -y -v error -f rawvideo -pixel_format bgra -video_size 1920x1080 -framerate 60 -i - \
    -vf scale=in_range=pc:out_range=tv:out_color_matrix=bt709,format=yuv420p \
    -c:v libx264 -crf 15 -preset fast "${flags[@]}" -bsf:v h264_metadata=colour_primaries=1:transfer_characteristics=13:matrix_coefficients=1:video_full_range_flag=0 "$out/Warp-Drive-1080p60.mp4"
./build/render "$bundle" 3840 2160 0 900 60 |
    ffmpeg -nostdin -y -v error -f rawvideo -pixel_format bgra -video_size 3840x2160 -framerate 60 -i - \
    -vf scale=in_range=pc:out_range=tv:out_color_matrix=bt709,format=p010le \
    -c:v hevc_videotoolbox -profile:v main10 -tag:v hvc1 -b:v 44M "${flags[@]}" -bsf:v hevc_metadata=colour_primaries=1:transfer_characteristics=13:matrix_coefficients=1:video_full_range_flag=0 "$out/Warp-Drive-4K60.mp4"
