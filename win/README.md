# SassC on Windows

This directory contains two Visual Studio solutions:

- **`sassc.sln`** is for a development checkout at `libsass\sassc`. It builds
  LibSass as a separate project and links SassC against its static library. The
  native runner and test projects are optional.
- **`sassc-installed.sln`** builds SassC against a staged LibSass package,
  without a LibSass source checkout. Set `LibSassPackageRoot` to the package
  directory; static linkage is the default, and `LibSassLinkage=Shared` selects
  the DLL import library.

Use Visual Studio 2026 with the C++ desktop workload and Windows SDK. The
`Debug` and `Release` configurations use the static C runtime; their
`without static runtime` counterparts use the DLL runtime. Select a matching
LibSass package variant when building the installed solution. Builds normally
write `sassc\bin\sassc.exe` and overwrite the executable from other
configurations.

Ordinary Release is not profile-guided. `pgo-benchmark.ps1` provides an opt-in
benchmark-trained PGO build in a separate output directory.

Windows GitHub CI opts into ccache for the v143 Release x64 build (256 MB
per-cache limit). MSBuild compiles individual sources in parallel and embeds
debug information in objects (`/Z7`), retaining the linker PDB. Ordinary builds
are unchanged. GitHub cache snapshots are repository-scoped; the limit is not
an aggregate quota across snapshots.

See the [Windows build instructions](../docs/building/windows-instructions.md)
for configuration, runtime, and PGO details, and the LibSass
[MSVC package staging guide](https://github.com/mgreter/libsass-ng/blob/libsass-ng-dez-26/docs/build.md#staging-an-msvc-package)
for preparing headers and libraries.
