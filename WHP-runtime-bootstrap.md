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
