#!/bin/bash
# Builds mpv for iPhones with the patches beside this script and puts it in
# place of the one in the libraries the app used before, which stay as they
# are: FFmpeg 6.0, libass and the others, built by libmpv-darwin-build. Same
# source, same options and the same first patch as theirs; their second makes
# mpv mix with other apps' sound, ours leaves the audio session to the app.
#
#   tool/libmpv/build.sh DIR    (macOS with Xcode, meson, ninja, pkg-config)
#
# leaves DIR/libmpv-ios.tar.gz.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"
cd "$1"

fetch() { # file sha256 url
  [ -f "$1" ] || curl -fsSL --retry 3 -o "$1" "$3"
  echo "$2  $1" | shasum -a 256 -c -
  rm -rf "${1%%.tar*}" && mkdir "${1%%.tar*}"
  tar -xf "$1" -C "${1%%.tar*}" --strip-components 1
}
fetch frameworks.tar.gz 54a3430972367f88cf2efdf53621ee11d7d663f4e2b1d0860950278fc7d136eb \
  https://github.com/Schnitzel5/libmpv-darwin-build/releases/download/develop/libmpv-xcframeworks_develop_ios-universal-video-default.tar.gz
fetch mpv.tar.gz 29abc44f8ebee013bb2f9fe14d80b30db19b534c679056e4851ceadf5a5e8bf6 \
  https://github.com/mpv-player/mpv/archive/refs/tags/v0.36.0.tar.gz
# For their headers
fetch ffmpeg.tar.xz 57be87c22d9b49c112b6d24bc67d42508660e6b718b3db89c44e47e289137082 \
  https://ffmpeg.org/releases/ffmpeg-6.0.tar.xz
fetch libass.tar.xz f0da0bbfba476c16ae3e1cfd862256d30915911f7abaa1b16ce62ee653192784 \
  https://github.com/libass/libass/releases/download/0.17.1/libass-0.17.1.tar.xz
fetch uchardet.tar.xz e97a60cfc00a1c147a674b097bb1422abd9fa78a2d9ce3f3fdcc2e78a34ac5f0 \
  https://www.freedesktop.org/software/uchardet/releases/uchardet-0.0.8.tar.xz
fetch lua.tar.gz cabe379465aa8e388988073d59b69e76ba0025429d2c1da80821a252cdf6be0d \
  https://www.lua.org/ftp/lua-5.2.0.tar.gz

for patch in "$here"/*.patch; do
  patch -d mpv -p1 < "$patch"
done

# What pkg-config tells mpv's build about the libraries it links.
rm -rf deps && mkdir -p deps/lib/pkgconfig deps/include/ass deps/include/lua
cp -R ffmpeg/libav* ffmpeg/libsw* deps/include/
printf '#define AV_HAVE_BIGENDIAN 0\n#define AV_HAVE_FAST_UNALIGNED 1\n' > deps/include/libavutil/avconfig.h
cp libass/libass/ass.h libass/libass/ass_types.h deps/include/ass/
cp uchardet/src/uchardet.h deps/include/
cp lua/src/{lua,luaconf,lualib,lauxlib}.h deps/include/lua/
library() { # pkg-config name, framework, version, include directory
  local lib="${1#lib}"
  cp "frameworks/$2.xcframework/ios-arm64/$2.framework/$2" "deps/lib/lib$lib.dylib"
  cat > "deps/lib/pkgconfig/$1.pc" <<PC
Name: $1
Description: $2
Version: $3
Libs: -L$PWD/deps/lib -l$lib
Cflags: -I$PWD/deps/include$4
PC
}
version() { # the version FFmpeg's headers give a library
  awk -v n="$(echo "$1" | tr a-z A-Z)_VERSION_" '
    $2 == n "MAJOR" { a = $3 } $2 == n "MINOR" { b = $3 } $2 == n "MICRO" { c = $3 }
    END { print a "." b "." c }' "ffmpeg/$1"/version*.h
}
for name in avcodec avfilter avformat avutil swresample swscale; do
  library "lib$name" "$(echo "${name:0:1}" | tr a-z A-Z)${name:1}" "$(version "lib$name")" ""
done
library libass Ass 0.17.1 ""
library uchardet Uchardet 0.0.8 ""
library lua Lua 5.2.0 /lua

sdk=$(xcrun --sdk iphoneos --show-sdk-path)
args="['-arch', 'arm64', '-isysroot', '$sdk', '-miphoneos-version-min=12.0']"
cat > ios.ini <<INI
[host_machine]
system = 'darwin'
cpu_family = 'aarch64'
cpu = 'arm64'
endian = 'little'
[binaries]
c = '$(xcrun -f clang)'
objc = '$(xcrun -f clang)'
ar = '$(xcrun -f ar)'
strip = '$(xcrun -f strip)'
pkg-config = 'pkg-config'
[built-in options]
c_args = $args
objc_args = $args
c_link_args = $args
objc_link_args = $args
[properties]
pkg_config_libdir = '$PWD/deps/lib/pkgconfig'
INI
rm -rf build
meson setup build mpv --cross-file ios.ini -Dauto_features=disabled \
  -Dgpl=false -Dcplayer=false -Dlibmpv=true \
  -Diconv=enabled -Dlua=enabled -Duchardet=enabled -Dzlib=enabled \
  -Dgl=enabled -Dplain-gl=enabled -Dios-gl=enabled -Daudiounit=enabled
meson compile -C build

framework=frameworks/Mpv.xcframework/ios-arm64/Mpv.framework
features() { strings - "$1" | grep '^audiounit av-channel-layout'; }
needs() { nm -arch arm64 -u "$1" | sort; }
old=$PWD/old-mpv; cp "$framework/Mpv" "$old"
new=build/libmpv.2.dylib
# A build with other features, or one that calls what the old one did not,
# is not the same library with a patch.
diff <(features "$old") <(features "$new")
diff <(needs "$old") <(needs "$new") || echo "(the old library's calls are marked <, the new one's >)"
diff <(nm -arch arm64 -gU "$old" | awk '{ print $3 }' | sort) <(nm -arch arm64 -gU "$new" | awk '{ print $3 }' | sort)

strip -S "$new"
install_name_tool -id @rpath/Mpv.framework/Mpv "$new"
codesign --remove-signature "$new" || true
cp "$new" "$framework/Mpv"
diff <(otool -L "$old" | sed 1d) <(otool -L "$framework/Mpv" | sed 1d) || true
otool -l "$framework/Mpv" | grep -A4 -E 'LC_BUILD_VERSION|LC_VERSION_MIN'
rm -rf libmpv-ios && mv frameworks libmpv-ios
tar -czf libmpv-ios.tar.gz libmpv-ios
shasum -a 256 libmpv-ios.tar.gz
