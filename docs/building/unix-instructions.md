# Building on Unix

SassC needs a compatible LibSass NG source checkout or installed library. The
[LibSass build guide](https://github.com/mgreter/libsass-ng/blob/libsass-ng-dez-26/docs/build.md)
describes its requirements and build options. SassC can use GNU Make, CMake, or
Autotools; the existing workflows remain available.

## GNU Make with a source checkout

Place the separate SassC checkout inside the LibSass checkout as `libsass/sassc`.
From the LibSass root, use GNU Make 4.0 or newer (called `gmake` on some systems):

```sh
make -j32 sassc
sassc/bin/sassc --version
sassc/bin/sassc input.scss output.css
```

Alternatively, run `make -j32` in the SassC checkout. Its default LibSass
source path is the parent directory; set `SASS_LIBSASS_PATH` when the checkout
is elsewhere. See [testing on Unix](../testing/unix-instructions.md) for tests.

## CMake and Ninja

See the [CMake guide](cmake.md) for source-tree and installed-package builds,
static/shared selection, testing, and installation.

## Autotools

Install LibSass NG first using the [current LibSass build guide](https://github.com/mgreter/libsass-ng/blob/libsass-ng-dez-26/docs/build.md).
Then generate the SassC build files and configure an out-of-tree build against
that installation (Autoconf, Automake, Libtool, and C/C++ compilers are needed):

```bash
cd /path/to/sassc
autoreconf --force --install
mkdir -p build/autotools
cd build/autotools
../../configure --with-libsass=/absolute/libsass/prefix --prefix=/absolute/sassc/prefix
make -j32
make -j32 install
```

`--with-libsass` expects `include` and `lib` under the prefix. For other
layouts, pass the appropriate `CPPFLAGS` and `LDFLAGS` instead. SassC links
using the C++ driver, so either a static or a shared LibSass install can be
used. For a shared install in a nonstandard location, configure the platform
loader to find the library during configuration and at runtime (for example
via `LD_LIBRARY_PATH` on Linux).
