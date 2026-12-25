#!/bin/bash
# Tries the library that build.sh left in DIR in the iOS simulator: check.m,
# on clips made here (needs ffmpeg).
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
cd "$1"

# The iPhone's libraries, marked as the simulator's (ios/Podfile does the same).
sdk=$(xcrun --sdk iphonesimulator --show-sdk-version)
rm -rf sim clips && mkdir sim clips
for framework in libmpv-ios/*.xcframework/ios-arm64/*.framework; do
  name=$(basename "$framework" .framework)
  cp -R "$framework" sim/
  xcrun vtool -set-build-version iossim 16.0 "$sdk" -replace -output "sim/$name" "$framework/$name" 2>/dev/null
  mv "sim/$name" "sim/$name.framework/$name"
  codesign --force --sign - "sim/$name.framework/$name" 2>/dev/null
done
rm -rf include && mkdir include && cp -R mpv/libmpv include/mpv
compile() { xcrun --sdk iphonesimulator clang -arch arm64 -mios-simulator-version-min=16.0 -O2 -g "$@"; }
compile -fobjc-arc -DGLES_SILENCE_DEPRECATION -Iinclude -Fsim -framework Mpv \
  -framework Foundation -framework AVFoundation -framework OpenGLES -Wl,-rpath,@executable_path/sim -o check "$here/check.m"
compile -dynamiclib -framework CoreFoundation -framework CoreMedia -framework VideoToolbox \
  -o lose_decoder.dylib "$here/lose_decoder.c"
export SIMCTL_CHILD_DYLD_INSERT_LIBRARIES=$PWD/lose_decoder.dylib

clip() { # file size seconds encoder options
  local file=$1 size=$2 seconds=$3; shift 3
  ffmpeg -v error -y -f lavfi -i "testsrc2=s=$size:r=25:d=$seconds" \
    -f lavfi -i "color=s=16x2:r=25:d=$seconds,format=gray,geq=lum='255*mod(floor(N/pow(2,X)),2)'" \
    -f lavfi -i "sine=440:d=$seconds" -filter_complex \
    "[1]scale=${size%x*}:trunc(${size#*x}*64/1080/2)*2:flags=neighbor,format=yuv420p[n];[0][n]overlay" \
    -c:a aac "$@" "clips/$file"
}
clip a.mp4 320x180 40 -c:v libx264 -pix_fmt yuv420p -g 125
clip b.mkv 854x480 10 -c:v libx265 -pix_fmt yuv420p10le -x265-params log-level=error

device=$(xcrun simctl list devices available -j |
  python3 -c 'import json, sys; print([d["udid"] for k, v in json.load(sys.stdin)["devices"].items() if "iOS" in k for d in v if "iPhone" in d["name"]][-1])')
xcrun simctl boot "$device" || true
xcrun simctl bootstatus "$device" > /dev/null
trap 'xcrun simctl shutdown "$device"' EXIT
status=0
for decoder in no videotoolbox; do
  echo "decoder: $decoder"
  xcrun simctl spawn "$device" "$PWD/check" "$PWD/clips" $decoder || status=1
done
[ $status = 0 ] && exit

# Where it crashed, if it did: macOS takes a moment to write that down.
for i in 1 2 3 4 5 6; do
  report=$(ls -t ~/Library/Logs/DiagnosticReports/check-*.ips 2>/dev/null | head -1 || true)
  [ -z "$report" ] || break
  sleep 5
done
[ -z "$report" ] || python3 - "$report" <<'PY'
import json, sys
report = json.loads(open(sys.argv[1]).read().split('\n', 1)[1])
print(report.get('exception'), report.get('termination'))
for thread in report['threads']:
    if thread.get('triggered'):
        for f in thread['frames']:
            print(' ', report['usedImages'][f['imageIndex']].get('name'), f.get('symbol'), f.get('symbolLocation'), f.get('imageOffset'))
PY
exit 1
