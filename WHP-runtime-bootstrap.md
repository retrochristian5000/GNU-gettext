# WHP runtime-only bootstrap

The normal maintainer bootstrap is unchanged. For consumers that only
need the gettext runtime (libintl), initialize the pinned gnulib gitlink
in a private checkout and run:

    ./autogen.sh --runtime-only

This generates the gettext-runtime configure files without fetching or
generating gettext-tools, libtextstyle, or their tree-sitter parsers.
Use the runtime configure with --with-included-gettext and build/install
its intl subdirectory after configuring the runtime parent. A modern
Bison (3.0 or newer), Autoconf, Automake, GNU Libtool and native compiler
are required for this maintainer-source path. No host gettext tools are
installed by the intl-only make target.

Use an isolated checkout: autogen.sh imports and may modify gnulib files.
The gnulib gitlink is unchanged; its transport is HTTPS.


On Darwin, configure checks the compiler's actual arm64e target and
authenticated indirect-call support. For an arm64e runtime use a compiler
supporting that ABI with `CFLAGS="-arch arm64e"` (and the matching SDK and
deployment target). The canonical GNU host can remain aarch64-apple-darwin.
The libasprintf C++ wrapper uses the same ABI as its C implementation;
an explicit conflicting C++ selection is rejected. Normal arm64, x86_64
and non-Darwin builds retain their existing behavior.
