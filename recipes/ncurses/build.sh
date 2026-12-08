PKG_CODE="SSTncurs"
VERSION="6.6"
URL="https://ftpmirror.gnu.org/gnu/ncurses/ncurses-6.6.tar.gz"
SHA256=""

build_ncurses() {
    banner "Building: ncurses ${VERSION}"
    local dest="${STAGING}/ncurses"
    rm -rf "$dest" "${WORK}/ncurses-${VERSION}"

    download "${URL}" "${SOURCES}/ncurses-${VERSION}.tar.gz"
    cd "$WORK" && tar xf "${SOURCES}/ncurses-${VERSION}.tar.gz"

    std_cross_build ncurses "${WORK}/ncurses-${VERSION}" "$dest" \
        --with-shared \
        --without-debug \
        --without-ada \
        --enable-widec \
        --enable-pc-files \
        --with-pkg-config-libdir="${PREFIX}/lib/pkgconfig" \
        --without-manpages \
        --without-tests \
        --disable-stripping

    # Create non-wide symlinks (many packages expect -lncurses not -lncursesw)
    if [ -f "${dest}${PREFIX}/lib/libncursesw.so" ]; then
        cd "${dest}${PREFIX}/lib"
        for lib in ncurses form panel menu; do
            ln -sf lib${lib}w.so lib${lib}.so 2>/dev/null || true
            ln -sf lib${lib}w.a  lib${lib}.a  2>/dev/null || true
        done
        cd "${dest}${PREFIX}/include"
        ln -sf ncursesw ncurses 2>/dev/null || true
    fi

    # Stage for downstream
    cp -r "${dest}${PREFIX}/lib"/libncurses* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r "${dest}${PREFIX}/lib"/libform* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r "${dest}${PREFIX}/lib"/libpanel* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r "${dest}${PREFIX}/lib"/libmenu* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r "${dest}${PREFIX}/include"/ncursesw "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    cp -r "${dest}${PREFIX}/include"/ncurses "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/ncurses"
}
