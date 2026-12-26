#!/bin/bash
# Packs what `flutter build linux --release` built as dist/NAME.zip,
# dist/NAME.AppImage, dist/NAME.deb and dist/NAME.rpm:
#   linux/packaging/package.sh NAME
# Needs zip, dpkg-deb, rpmbuild and linuxdeploy.
set -euo pipefail

name=$1
cd "$(dirname "$0")/../.."
bundle=$PWD/build/linux/x64/release/bundle
dist=$PWD/dist
version=$(sed -n 's/^version: *\([0-9.]*\).*/\1/p' pubspec.yaml)
url=https://github.com/jeffx13/tabiyomi
summary='Read manga and novels and watch anime'
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$dist"

(cd "$bundle" && zip -qry "$dist/$name.zip" .)

# The deb and the rpm install the same files.
root=$work/root
mkdir -p "$root/opt" "$root/usr/bin" "$root/usr/share/applications" "$root/usr/share/icons"
cp -r "$bundle" "$root/opt/tabiyomi"
ln -s /opt/tabiyomi/tabiyomi "$root/usr/bin/tabiyomi"
cp linux/app.tabiyomi.desktop "$root/usr/share/applications/"
cp -rL linux/packaging/icons/hicolor "$root/usr/share/icons/"

mkdir "$root/DEBIAN"
cat > "$root/DEBIAN/control" <<EOF
Package: tabiyomi
Version: $version
Architecture: amd64
Maintainer: jeffx13 <jeffx13@users.noreply.github.com>
Section: x11
Priority: optional
Installed-Size: $(du -sk "$root" | cut -f1)
Depends: libgtk-3-0, libmpv2, libsecret-1-0, libwebkit2gtk-4.1-0
Recommends: libavif16, libjpeg-turbo8 | libjpeg62-turbo, libpng16-16
Homepage: $url
Description: $summary
EOF
dpkg-deb --root-owner-group --build "$root" "$dist/$name.deb"
rm -r "$root/DEBIAN"

# rpm would ask the system for the libraries the app brings along, so what it
# needs is listed here.
cat > "$work/tabiyomi.spec" <<EOF
%global debug_package %{nil}
%global __os_install_post %{nil}
Name: tabiyomi
Version: $version
Release: 1
Summary: $summary
License: AGPL-3.0-only
URL: $url
BuildArch: x86_64
AutoReqProv: no
Requires: gtk3, libsecret, mpv-libs, webkit2gtk4.1
Recommends: libavif, libjpeg-turbo, libpng

%description
$summary.

%install
mkdir -p %{buildroot}
cp -a $root/. %{buildroot}/

%files
/opt/tabiyomi
/usr/bin/tabiyomi
/usr/share/applications/app.tabiyomi.desktop
/usr/share/icons/hicolor/*/apps/tabiyomi.png
EOF
rpmbuild -bb --quiet --define "_topdir $work/rpm" "$work/tabiyomi.spec"
cp "$work"/rpm/RPMS/x86_64/*.rpm "$dist/$name.rpm"

app=$work/AppDir
mkdir -p "$app/usr/share"
cp -r "$bundle" "$app/usr/bin"
cp -r "$root/usr/share/icons" "$app/usr/share/"

# The app opens these by name, which linuxdeploy can't see: without them it
# would play no video and show no AVIF where they are not installed.
bring() {
  local lib=$1 base dep
  base=$(basename "$lib")
  case $base in
    libc.so*|libm.so*|libdl.so*|libpthread.so*|librt.so*|libresolv.so*|libgcc_s.so*|libstdc++.so*|ld-linux*) return ;;
    # The system's own, by the AppImage project's list: next to its graphics
    # driver, window server and fonts another copy keeps the window from
    # opening.
    libGL.so*|libEGL.so*|libGLdispatch.so*|libGLX.so*|libOpenGL.so*|libdrm.so*|libglapi.so*|libgbm.so*|\
    libxcb.so*|libxcb-dri[23].so*|libX11.so*|libX11-xcb.so*|libICE.so*|libSM.so*|libwayland-client.so*|\
    libasound.so*|libjack.so*|libpipewire-0.3.so*|libfontconfig.so*|libfreetype.so*|libharfbuzz.so*|\
    libfribidi.so*|libcom_err.so*|libexpat.so*|libgpg-error.so*|libusb-1.0.so*|libuuid.so*|libz.so*|libgmp.so*) return ;;
  esac
  [ ! -e "$app/usr/bin/lib/$base" ] || return 0
  cp -L "$lib" "$app/usr/bin/lib/$base"
  while read -r dep; do bring "$dep"; done < <(ldd "$lib" | awk '/=> \//{print $3}')
}
for soname in libmpv.so.2 libavif.so.16; do
  bring "$(ldconfig -p | awk -v n="$soname" '$1 == n {print $NF; exit}')"
done
ln -sf libmpv.so.2 "$app/usr/bin/lib/libmpv.so"

cat > "$work/AppRun" <<'EOF'
#!/bin/sh
here=$(dirname "$(readlink -f "$0")")
export LD_LIBRARY_PATH="$here/usr/bin/lib:$here/usr/lib:$LD_LIBRARY_PATH"
exec "$here/usr/bin/tabiyomi" "$@"
EOF
chmod +x "$work/AppRun"

# What the app already brings is not put in a second time.
brought=()
for lib in "$app"/usr/bin/lib/*.so*; do
  brought+=(--exclude-library "$(basename "$lib")")
done
cd "$work"
# No FUSE is needed this way, and its old strip fails on newer libraries.
APPIMAGE_EXTRACT_AND_RUN=1 NO_STRIP=1 linuxdeploy --appdir "$app" \
  --custom-apprun "$work/AppRun" \
  --desktop-file "$root/usr/share/applications/app.tabiyomi.desktop" \
  --icon-file "$app/usr/share/icons/hicolor/512x512/apps/tabiyomi.png" \
  --executable "$app/usr/bin/tabiyomi" "${brought[@]}" --output appimage
mv ./*.AppImage "$dist/$name.AppImage"
