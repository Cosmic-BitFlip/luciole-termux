#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
PFX=/data/data/com.termux/files/usr
W=$HOME/work
cd "$W"
apt-get update
apt-get -y -o Dpkg::Options::=--force-confnew upgrade

apt-get -y install x11-repo && apt-get update
have() { apt-cache show "$1" >/dev/null 2>&1; }
INSTALLED=()
need() { for n in "$@"; do if have "$n"; then apt-get -y install "$n"; INSTALLED+=("$n"); return; fi; done; echo "FALTA no repo do Termux: $*"; MISSING=1; }
want() { for n in "$@"; do if have "$n"; then apt-get -y install "$n" && INSTALLED+=("$n"); fi; done; }
MISSING=0

need clang
need ninja
need pkg-config
need python
pip install meson || pip install --break-system-packages meson
need git
need make
need curl
need libwayland wayland
need libwayland-protocols wayland-protocols
want libwayland-utils wayland-scanner
want mesa libglvnd mesa-dev libglvnd-dev
need libxkbcommon xkbcommon
need freetype
need fontconfig
need libcairo cairo
need pango
need harfbuzz
need glib
need libcurl
need libxml2
need gdk-pixbuf
need librsvg
need libpng
need libarchive
need liblzma xz-utils
need nlohmann-json
want libacl acl
want tomlplusplus
want stb

RUNTIME=("${INSTALLED[@]}")
RT_OPT=()
for n in shared-mime-info adwaita-icon-theme noto-fonts ffmpeg poppler 7zip bat ffmpegthumbnailer dbus gvfs glib-networking; do
  if have "$n"; then apt-get -y install "$n" && RT_OPT+=("$n"); fi
done

[ "$MISSING" = 0 ] || { echo "dependencias obrigatorias ausentes"; exit 1; }

if [ ! -f $PFX/include/stb/stb_image_resize2.h ]; then
  if [ -f $PFX/include/stb_image_resize2.h ]; then
    mkdir -p $PFX/include/stb && ln -sf $PFX/include/stb_image_resize2.h $PFX/include/stb/stb_image_resize2.h
  else
    mkdir -p $PFX/include/stb
    curl -fL -o $PFX/include/stb/stb_image_resize2.h https://raw.githubusercontent.com/nothings/stb/f1c79c02822848a9bed4315b12c8c8f3761e1296/stb_image_resize2.h
  fi
fi

if ! pkg-config --exists 'tomlplusplus >= 3.4'; then
  git clone --depth 1 --branch v3.4.0 https://github.com/marzer/tomlplusplus /tmp/toml
  meson setup /tmp/toml/b /tmp/toml --prefix=$PFX -Dbuild_tests=false -Dbuild_examples=false
  ninja -C /tmp/toml/b install
fi

if ! pkg-config --atleast-version=1.49 wayland-protocols; then
  git clone --depth 1 --branch 1.49 https://gitlab.freedesktop.org/wayland/wayland-protocols.git /tmp/wlp
  meson setup /tmp/wlp/b /tmp/wlp --prefix=$PFX -Dtests=false
  ninja -C /tmp/wlp/b install
fi

echo "== modulos pkg-config"
for m in wayland-client wayland-egl wayland-cursor egl glesv2 gio-2.0 gio-unix-2.0 glib-2.0 libcurl libxml-2.0 freetype2 fontconfig cairo cairo-ft pango pangocairo pangoft2 harfbuzz xkbcommon gdk-pixbuf-2.0 librsvg-2.0 libpng libarchive liblzma tomlplusplus nlohmann_json; do
  if pkg-config --exists $m; then echo "ok   $m $(pkg-config --modversion $m)"; else echo "FALTA $m"; MISSING=1; fi
done
command -v wayland-scanner >/dev/null || { echo "FALTA wayland-scanner"; MISSING=1; }
pkg-config --exists libacl && echo "ok   libacl" || echo "aviso: sem libacl, usando stub de ACL"
[ "$MISSING" = 0 ] || exit 1

cd "$W/src"
for p in "$W"/*.patch; do patch -p1 < "$p"; done
sed -i 's/std::timespec_get(&ts, TIME_UTC);/clock_gettime(CLOCK_REALTIME, \&ts);/' lib/core/log.cpp
REV=$(cat "$W/REV" 2>/dev/null || echo unknown)
export CC=clang CXX=clang++
meson setup build --buildtype=release --prefix=$PFX -Dtests=disabled -Dnative_optimizations=false -Dbuild_revision="$REV"
ninja -C build -k 0 -j"$(nproc)" || { echo "=== ERROS ==="; ninja -C build -k 0 2>&1 | grep -E "error:" | sort -u | head -80; exit 1; }
./build/luciole --version
./build/luciole --help >/dev/null
rm -rf "$W/pkgroot"
DESTDIR="$W/pkgroot" meson install --no-rebuild -C build
ICO="$W/pkgroot$PFX/share/icons/hicolor"
mkdir -p "$ICO/scalable/apps" "$ICO/256x256/apps"
cp assets/icons/dev.noctalia.luciole.svg "$ICO/scalable/apps/"
rsvg-convert -w 256 -h 256 assets/icons/dev.noctalia.luciole.svg -o "$ICO/256x256/apps/dev.noctalia.luciole.png" || true
find "$W/pkgroot" -type f -perm -u+x -exec strip --strip-unneeded {} + 2>/dev/null || true

VER=$(tr -d '[:space:]' < VERSION)
DEPS=$(printf '%s\n' "${RUNTIME[@]}" | grep -vE '^(clang|meson|ninja|pkg-config|python|git|make|curl|libwayland-utils|wayland-scanner|mesa-dev|libglvnd-dev|stb|tomlplusplus)$' | sort -u | paste -sd, - | sed 's/,/, /g')
REC=$(printf '%s\n' "${RT_OPT[@]}" | sort -u | paste -sd, - | sed 's/,/, /g')
D="$W/deb"
rm -rf "$D"; mkdir -p "$D/DEBIAN"
cp -a "$W/pkgroot/." "$D/"
cat > "$D/DEBIAN/control" <<CTL
Package: luciole
Version: $VER
Architecture: aarch64
Maintainer: luciole-termux
Depends: $DEPS
Recommends: $REC
Description: Luciole, gerenciador de arquivos nativo Wayland (build Termux)
CTL
dpkg-deb --root-owner-group -b "$D" "$W/luciole_${VER}_aarch64.deb" || dpkg-deb -b "$D" "$W/luciole_${VER}_aarch64.deb"
cp "$W/luciole_${VER}_aarch64.deb" "$W/luciole-aarch64.deb"
echo "Depends: $DEPS"
echo "Recommends: $REC"
