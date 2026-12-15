TERMUX_PKG_HOMEPAGE=https://github.com/noctalia-dev/luciole
TERMUX_PKG_DESCRIPTION="Native Wayland file manager"
TERMUX_PKG_LICENSE="MIT"
TERMUX_PKG_MAINTAINER="@termux"
TERMUX_PKG_VERSION=1.0.0
TERMUX_PKG_SRCURL=git+https://github.com/noctalia-dev/luciole
TERMUX_PKG_GIT_BRANCH=v${TERMUX_PKG_VERSION}
TERMUX_PKG_DEPENDS="wayland, libxkbcommon, libglvnd, glib, freetype, fontconfig, cairo, pango, harfbuzz, gdk-pixbuf, librsvg, libpng, libarchive, liblzma, libc++"
TERMUX_PKG_BUILD_DEPENDS="wayland-protocols, tomlplusplus, nlohmann-json, stb"
TERMUX_PKG_BUILD_SYSTEM=meson
TERMUX_PKG_EXTRA_CONFIGURE_ARGS="-Dbuildtype=release"
