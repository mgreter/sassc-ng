# SassC NG

[![GitHub CI](https://github.com/mgreter/sassc-ng/actions/workflows/ci.yml/badge.svg?branch=libsass-ng-dez-26)](https://github.com/mgreter/sassc-ng/actions/workflows/ci.yml)

GitHub Actions tests SassC against LibSass NG's `libsass-ng-dez-26` branch on
Linux, macOS and Windows, with x64 and ARM64 builds. The Linux x64 and Windows
x64 jobs also exercise CMake package consumers; Windows tests shared and static
`/MT` and `/MD` builds. Successful jobs upload the tested SassC executables for
seven days; Windows linker symbols are separate artifacts. These are CI builds,
not signed or packaged releases. Unix artifacts are tar archives to preserve
executable permissions. Weekly schedules run only after the workflow is present
on the default branch.

The Linux x64 CMake/Ninja check uses ccache compiler launchers with GCC and
reports its own hit/miss statistics, separately from GNU Make. The Windows x64
Release CMake checks use the existing MSVC cache wrapper and report shared and
static CRT build statistics separately; Debug CMake builds are not cached by
this workflow. Each job's build systems share its 256 MB cache, so capacity and
differing compiler flags can limit reuse. Hits may come from earlier steps in
the same job, not just previous runs. GitHub caches are repository-scoped and
cannot be shared with LibSass CI.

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

For installed LibSass packages, shared libraries, Visual Studio generators, and
test prerequisites, see the [CMake guide](docs/building/cmake.md).

```text
sassc [options] input.scss [output.css]
sassc --help
```

- [Building with CMake](docs/building/cmake.md)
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
