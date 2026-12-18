# Legacy QEMU-GUI release overlay

This overlay is for the GNU gettext 0.22.5 release tarball (SHA-256
`ec1705b1e969b83a9f073144ec806151db88127f5e40fe5a94cb6c8fa48996a0`),
not a Git checkout of this repository. The tarball ships generated
`gettext-tools/configure` and bundled gnulib sources.

It carries the original QEMU-GUI libproc availability and spawn fallback
changes while that project remains on 0.22.5. Modern development uses
the gnulib sources and `gnulib-local/`; do not apply this patch there.

```sh
tar -xf gettext-0.22.5.tar.gz
patch -d gettext-0.22.5 -p1 < gettext-0.22.5-utm.patch
```

[Original QEMU-GUI patch](https://github.com/retrochristian5000/QEMU-GUI/blob/7756dd079087f1dc171127f996a308d5d018c5bf/patches/gettext-0.22.5.patch)
