# Building On Unix

> **Historical upstream instructions:** The examples below refer to the original
> `sass/libsass` and `sass/sassc` repositories and older releases, not these NG
> forks. For the current LibSass fork and its build options, see the
> [LibSass NG build guide](https://github.com/mgreter/libsass-ng/blob/libsass-ng-dez-26/docs/build.md).

To build SassC, you must either have a local copy of the LibSass sources or
LibSass must already be installed in your system as a (shared) library with
development headers available (See [LibSass build instruction][1] for further
reference). LibSass and SassC can be built either via provided [Makefiles][3]
(preferred for local development) or via [autotools][2] (preferred for system
installs).

# Using the CI bootstrap script

This will need a git client available to fetch the dependencies.

1. Clone the SassC repo
    ```bash
    git clone https://github.com/sass/sassc.git
    ```

2. Run CI bootstrap script and import env-variables
    ```bash
    . sassc/script/bootstrap
    ```

3. Execute `make` to compile all sources
    ```bash
    make -C sassc -j4
    ```

    Make sure you are using GNU make, on some
    systems it may be called `gmake`.

4. The binary should be created in the `bin` folder
    ```bash
    ./sassc/bin/sassc [input file] > output.css
    ```

5. Optionally install the resulting binary
    ```bash
    PREFIX="/usr" make -C sassc install
    ```

# Environment variables for custom source locations

In case you have already cloned LibSass or the spec tests
in any other location, you can set the following environment
variables. To make these locations permanent add them to
your `.profile` or `.bash_profile` in your home directory:

```bash
SASS_LIBSASS_PATH=/Users/you/path/libsass
export SASS_LIBSASS_PATH
SASS_SPEC_SASS=/Users/you/favourite/sass-spec
export SASS_SPEC_SASS
```

# Manually building from git sources via github

```bash
SASS_LIBSASS_PATH=`pwd`/libsass
git clone https://github.com/sass/sassc.git
git clone https://github.com/sass/libsass.git
make -C sassc -j4
sassc/bin/sassc --version
```

# Manually building from tar sources via github

Note: it is not really recommended to use archive
downloads from github, as the build will show "na"
as the compiled version, since the info will be
directly derived from the git version (until you
pass the information manually to the build call)!

```bash
# select tagged versions
SASSC_VERSION="3.4.5"
LIBSASS_VERSION="3.4.5"
# download from github and unpack in one go
curl -L https://github.com/sass/sassc/archive/${SASSC_VERSION}.tar.gz | tar -xz;
curl -L https://github.com/sass/libsass/archive/${LIBSASS_VERSION}.tar.gz | tar -xz;
# set environment variable for sassc makefile
SASS_LIBSASS_PATH=`pwd`/libsass-${LIBSASS_VERSION}
# create version files for standalone build
echo $SASSC_VERSION > sassc-${SASSC_VERSION}/VERSION
echo $LIBSASS_VERSION > libsass-${LIBSASS_VERSION}/VERSION
# compile libsass and sassc binary
make -C sassc-${SASSC_VERSION} -j4
# check version of resulting binary
sassc-${SASSC_VERSION}/bin/sassc --version
```

# Build via Autotools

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

[1]: https://github.com/sass/libsass/blob/master/docs/build.md
[2]: https://github.com/sass/libsass/blob/master/docs/build-with-autotools.md
[3]: https://github.com/sass/libsass/blob/master/docs/build-with-makefiles.md
