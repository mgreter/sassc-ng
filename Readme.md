# SassC NG

[![GitHub CI](https://github.com/mgreter/sassc-ng/actions/workflows/ci.yml/badge.svg?branch=libsass-ng-dez-26)](https://github.com/mgreter/sassc-ng/actions/workflows/ci.yml)

GitHub Actions tests SassC against LibSass NG's `libsass-ng-dez-26` branch on
Linux, macOS and Windows, with x64 and ARM64 builds. Successful jobs upload the
tested SassC executables for seven days; Windows linker symbols are separate
artifacts. These are CI builds, not signed or packaged releases. Unix artifacts
are tar archives to preserve executable permissions. Weekly schedules run only
after the workflow is present on the default branch.

SassC NG is the command-line frontend for [LibSass NG](https://github.com/mgreter/libsass-ng),
an independent C++ Sass compiler fork that aims to support current
[Dart Sass](https://sass-lang.com/dart-sass), the canonical Sass implementation.
Compatibility is a work in progress; this project does not claim complete
Dart Sass equivalence.

This repository is a fork of the original [SassC](https://github.com/sass/sassc).
The original Sass project's [LibSass deprecation announcement](https://sass-lang.com/blog/libsass-is-deprecated)
applies to upstream, not the development plans of this fork. Marcel Greter
([@mgreter]) is the sole current developer of these forks. He formerly served
as a main maintainer of LibSass and SassC, but is no longer affiliated with the
original Sass project.

## Building and using SassC

SassC uses LibSass to compile stylesheets. The repositories remain separate so
SassC also exercises LibSass as a downstream consumer. On Windows, the
development solution builds and links the LibSass project; the installed
solution links a staged static or shared library without the LibSass source
tree. Other build workflows are described in the platform guides below.

CMake is an additional build option; it does not replace the Make, Autotools,
or Visual Studio builds. With an adjacent LibSass source checkout, for example:

```sh
cmake -S . -B build -G Ninja -DSASSC_LIBSASS_SOURCE_DIR=..
cmake --build build
ctest --test-dir build --output-on-failure
cmake --install build --prefix /path/to/install
```

Alternatively, omit `SASSC_LIBSASS_SOURCE_DIR` and set `CMAKE_PREFIX_PATH` to
an installed LibSass CMake package. Use `BUILD_SHARED_LIBS=ON` for a shared
library when building from source. Shared-library consumers must also make the
library available to the system runtime loader (for example via `PATH` on
Windows). Python 3 is required for the CTest stdout tests when `BUILD_TESTING`
is enabled; set `BUILD_TESTING=OFF` to build without those tests. A Visual Studio
generator can be used instead of Ninja; pass `--config Release` to build and
install, and `-C Release` to CTest, for multi-configuration generators.

```text
sassc [options] input.scss [output.css]
sassc --help
```

- [Building on Unix](docs/building/unix-instructions.md)
- [Building on Windows](docs/building/windows-instructions.md)
- [Windows solution overview](win/README.md)
- [Testing on Unix](docs/testing/unix-instructions.md)
- [Testing on Windows](docs/testing/windows-instructions.md)
- [LibSass documentation](https://github.com/mgreter/libsass-ng/tree/libsass-ng-dez-26/docs)

## History and credits

The original SassC was developed by [Aaron Leung](https://github.com/akhleung),
[Hampton Catlin](https://github.com/hcatlin), Marcel Greter,
[Michael Mifsud](https://github.com/xzyfer), and other contributors. Initial
development by Aaron Leung and Hampton Catlin was supported by
[Moovweb](https://www.moovweb.com). See [sass-lang.com](https://sass-lang.com)
for more about the Sass language.

## License

[MIT](LICENSE).

[@mgreter]: https://github.com/mgreter
