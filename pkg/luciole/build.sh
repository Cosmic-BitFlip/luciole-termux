TERMUX_PKG_HOMEPAGE=https://github.com/noctalia-dev/luciole
TERMUX_PKG_DESCRIPTION="Native Wayland file manager"
TERMUX_PKG_LICENSE="MIT"
TERMUX_PKG_MAINTAINER="@termux"
TERMUX_PKG_VERSION=1.0.0
TERMUX_PKG_SRCURL=git+https://github.com/noctalia-dev/luciole
TERMUX_PKG_GIT_BRANCH=v${TERMUX_PKG_VERSION}
TERMUX_PKG_DEPENDS="libwayland, libxkbcommon, libglvnd, glib, freetype, fontconfig, libcairo, pango, harfbuzz, gdk-pixbuf, librsvg, libpng, libarchive, liblzma, libc++"
TERMUX_PKG_BUILD_DEPENDS="libwayland-protocols, libwayland-cross-scanner, tomlplusplus, nlohmann-json, stb"
TERMUX_PKG_BUILD_SYSTEM=meson
TERMUX_PKG_EXTRA_CONFIGURE_ARGS="-Dwerror=false"

termux_step_pre_configure() {
	CXXFLAGS+=" -include $TERMUX_PKG_BUILDER_DIR/move_only_function_shim.h"
	local f
	for f in $(grep -rlE 'timespec_get' "$TERMUX_PKG_SRCDIR" --include='*.cpp' --include='*.h' --include='*.hpp' || true); do
		echo "patching $f"
		sed -i -E 's/(std::)?timespec_get\(([^,]+), *TIME_UTC\)/clock_gettime(CLOCK_REALTIME, \2)/' "$f"
	done
}
