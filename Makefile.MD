# SassC Makefile build guide

Run these commands from `plugins/sassc/`.

## Primary builds

```sh
make -j16 SASS_LIBSASS_PATH="$PWD/../../libsass"
make -j16 SASS_LIBSASS_PATH="$PWD/../../libsass" build-static
make -j16 SASS_LIBSASS_PATH="$PWD/../../libsass" BUILD=shared build-shared
```

`all` builds the SassC executable against the static LibSass library. SassC
uses O2 unless `COVERAGE=yes` is selected.

The generated binary is:

```text
bin/sassc
```

## Build behavior

SassC generates `.d` dependency files, so changes to SassC or LibSass headers
rebuild `sassc.o` automatically. `.build-config` invalidates the object when
the compiler, flags, build mode, or `SASS_LIBSASS_PATH` changes.

Prefer extension flags:

```sh
make -j16 SASS_LIBSASS_PATH="$PWD/../../libsass" \
  EXTRA_CFLAGS='...' EXTRA_CXXFLAGS='...' EXTRA_LDFLAGS='...'
```

Direct `CFLAGS`, `CXXFLAGS`, and `LDFLAGS` overrides are supported; required
include paths, language standard, version macro, PIC, and platform link flags
are appended automatically.

Useful variables:

| Variable | Purpose |
| --- | --- |
| `SASS_LIBSASS_PATH` | LibSass checkout to build/link |
| `BUILD` | `static` (default) or `shared` |
| `PREFIX` / `DESTDIR` | Install and packaging roots |
| `LIBSASS_GPO` | `generate` or `use` PGO phase |
| `WASM` | Select `bin/sassc.wasm` output mode |
| `STATIC_ALL` / `STATIC_LIBGCC` / `STATIC_LIBSTDCPP` | Static-linking controls |

PGO passes instrumentation flags through the compiler driver and is compatible
with GCC and Clang.

## Install, test, and specs

```sh
make SASS_LIBSASS_PATH="$PWD/../../libsass" install
make SASS_LIBSASS_PATH="$PWD/../../libsass" test
make SASS_LIBSASS_PATH="$PWD/../../libsass" specs
```

`install` installs SassC and invokes the corresponding LibSass install target.
`make -j4 test` delegates to LibSass's native C/C++ test aggregate. Make builds
its binaries first; a separate bounded runner then executes suites directly with
concise progress. Use `NATIVE_TEST_ARGS="--verbose"` for detailed output. It neither
builds the CLI nor runs Sass specs, Python/Go tests, or package installers. The native
tests build LibSass as needed and accept `LIBSASS_TEST_LIB` for an external static
archive (use an absolute path). `specs` remains a separate opt-in delegation to
LibSass's `test_build`. To install the optional HRX utility alongside SassC, run
`make -C <libsass-path> install-hrx-util` with the same `PREFIX` and `DESTDIR`.
See LibSass's `docs/build-with-makefiles.md` for test discovery, framework,
release assertions, configuration, isolated outputs and explicit platform skips.

## Cleanup

```sh
make clean SASS_LIBSASS_PATH=
```

Clearing `SASS_LIBSASS_PATH` limits cleanup to SassC. With a path set, the
SassC `clean` target also delegates to LibSass's `clean`.

## WebAssembly Makefile

`wasm/Makefile` builds SassC's WebAssembly artifacts with Emscripten-specific
settings. Treat it as a separate toolchain build and do not mix its objects
with the native `Makefile`.

## Notes

- Pass `SASS_LIBSASS_PATH` explicitly in the outer repository.
- Build LibSass and link SassC against the same checkout.
- Do not run multiple build configurations concurrently in one directory;
  switch modes sequentially.
- `-MMD -MP` dependency files and `.build-config` are generated artifacts.
