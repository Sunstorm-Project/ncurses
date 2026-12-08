#!/bin/sh
# ncurses/test.sh — runs on the Solaris 7 VM after pkgadd of SSTncurw.
# Exit 0 = pass; non-zero = fail.
#
# ncurses is shipped with wide-char support (--enable-widec), so the
# real library name is libncursesw.so.  The narrow libncurses.so is a
# symlink to it.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"

LIB_W=${SST_PREFIX}/lib/libncursesw.so
LIB_N=${SST_PREFIX}/lib/libncurses.so

[ -f "$LIB_W" ] || { echo "FAIL: $LIB_W not found"; exit 1; }
file "$LIB_W" | grep -qi sparc \
    || { echo "FAIL: $LIB_W is not SPARC ELF"; exit 1; }

# Narrow compat symlink or physical library should exist too.
[ -e "$LIB_N" ] || { echo "FAIL: $LIB_N symlink/library missing"; exit 1; }

# Terminfo database must be installed for any ncurses-using app to
# work — tput relies on it to look up escape sequences.
TINFO_DIR=${SST_PREFIX}/share/terminfo
[ -d "$TINFO_DIR" ] || { echo "FAIL: terminfo db at $TINFO_DIR missing"; exit 1; }

# Look for a handful of common terminal descriptors — xterm/vt100/ansi
# are sufficient; a real terminfo install should have hundreds.
for term in xterm vt100 ansi dumb; do
    if ! find "$TINFO_DIR" -name "$term" -type f | head -1 | grep -q .; then
        echo "FAIL: terminfo entry for '$term' missing"
        exit 1
    fi
done

# tput is a useful smoke-check binary if present.
if [ -x ${SST_PREFIX}/bin/tput ]; then
    TERMINFO="$TINFO_DIR" TERM=xterm ${SST_PREFIX}/bin/tput cols >/dev/null 2>&1 \
        || { echo "FAIL: tput cols returned non-zero"; exit 1; }
fi

echo "PASS: ncurses library + terminfo smoke test"
