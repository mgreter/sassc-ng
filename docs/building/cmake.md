# Building SassC with CMake

CMake builds SassC against either a LibSass source tree or an installed LibSass
CMake package. Ninja is a generator, not a separate build system. CMake does not
replace the existing Make, Autotools, or Visual Studio project workflows.

## Requirements

Install CMake 3.16 or newer, a C/C++ toolchain, and the chosen generator (such as
Ninja). Python 3 is required for the CTest stdout tests when `BUILD_TESTING` is
on, as it is by default. Configure with `-DBUILD_TESTING=OFF` to build without
those tests. SassC and LibSass NG are separate repositories.

The examples use CTest's `--test-dir` option, which requires CTest 3.20 or newer.
With CTest 3.16–3.19, run the same CTest command without `--test-dir` from inside
the specified build directory.

## Build with LibSass sources

From the SassC checkout, with LibSass in the parent directory:

```sh
cmake -S . -B build/cmake -G Ninja -DSASSC_LIBSASS_SOURCE_DIR=.. -DCMAKE_BUILD_TYPE=Release
cmake --build build/cmake
ctest --test-dir build/cmake --output-on-failure
cmake --install build/cmake --prefix /absolute/install/prefix
```

Set `SASSC_LIBSASS_SOURCE_DIR` to the LibSass checkout if it is elsewhere. The
library is static by default; `-DBUILD_SHARED_LIBS=ON` selects a shared build.
The install includes LibSass and SassC. A shared library must be available to the
runtime loader: on Windows, for example, put the DLL directory on `PATH` when
running from the build tree. CTest supplies the LibSass DLL directory itself.

## Build against an installed package

First install LibSass using its [CMake build guide](https://github.com/mgreter/libsass-ng/blob/libsass-ng-dez-26/docs/build.md#cmake-and-ninja).
Then configure SassC in a separate build directory, omitting the source option:

```sh
cmake -S . -B build/installed -G Ninja -DCMAKE_PREFIX_PATH=/absolute/libsass/prefix -DCMAKE_BUILD_TYPE=Release
cmake --build build/installed
ctest --test-dir build/installed --output-on-failure
cmake --install build/installed --prefix /absolute/sassc/prefix
```

The installed library's static/shared choice is fixed by that package. This
SassC install does not copy the installed LibSass library or its DLL. Ensure a
shared library is discoverable by the runtime loader, especially if SassC and
LibSass are installed to different prefixes.

For an MSVC static library, configure SassC with the same
`CMAKE_MSVC_RUNTIME_LIBRARY` as the library: for example, `MultiThreaded` for
Release `/MT`, or `MultiThreadedDLL` for `/MD`. For Debug, use the matching
`MultiThreadedDebug` or `MultiThreadedDebugDLL`. The installed CMake target
does not record the static library's runtime choice.

## Visual Studio generator

From a Windows checkout with a compatible Visual Studio C++ toolchain installed:

```powershell
cmake -S . -B build\cmake-vs -G 'Visual Studio 17 2022' -A x64 -DSASSC_LIBSASS_SOURCE_DIR=..
cmake --build build\cmake-vs --config Release
ctest --test-dir build\cmake-vs -C Release --output-on-failure
cmake --install build\cmake-vs --config Release --prefix C:\path\to\install
```

Use the generator corresponding to the installed Visual Studio version. The
`--config` and `-C` options select a configuration for this multi-config generator;
`CMAKE_BUILD_TYPE` is for single-config generators such as Ninja.

`SASSC_VERSION` can be set at configure time to override the version reported by
`sassc --version`. Otherwise the build uses Git describe or a `VERSION` file when
available. The executable's own fallback is used if neither exists.
