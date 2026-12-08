# Building on Windows

This guide describes the checked-in Visual Studio projects. For generated Visual
Studio projects or Ninja builds, see the separate [CMake guide](cmake.md).

Use Visual Studio 2026 with the C++ desktop workload and Windows SDK. The
current x86 and x64 projects select the v145 toolset. Git is recommended for
version information; if version discovery fails, the build emits a warning.

## Development checkout

Place the separate SassC checkout at `libsass\sassc` and open
`win\sassc.sln`. The solution builds LibSass in its own project and links
SassC to its static library; SassC no longer compiles LibSass sources. The
additional native runner and test projects remain opt-in. The equivalent
command from a Visual Studio Developer PowerShell is:

```powershell
msbuild .\win\sassc.sln /p:Configuration=Release /p:Platform=x64
```

The executable is `bin\sassc.exe`. Direct builds of `win\sassc.vcxproj` also
build the referenced library. `Debug` and `Release` use the static C runtime;
`Debug without static runtime` and `Release without static runtime` use the DLL
runtime. Both Debug variants use a debug library. On x86 and x64, the default
Debug development build enables AddressSanitizer in both SassC and LibSass;
its runtime must be available on `PATH` to run outside Visual Studio. Builds
of different configurations overwrite the same executable, so copy it
elsewhere if it must be retained.

## Installed library consumer

`win\sassc-installed.sln` does not reference the LibSass source tree. Build and
stage the required configurations using the `StagePackage` target described in
LibSass's `docs\build.md`, then set the `LibSassPackageRoot` environment
variable before opening Visual Studio, or pass it as an MSBuild property. The
package uses these paths, with `x86` or `x64` and `Debug` or `Release`
substituted as needed:

```text
include\sass.h and include\sass\...
lib\x64\Release\StaticMT\libsass.lib
lib\x64\Release\StaticMD\libsass.lib
lib\x64\Release\Shared\libsass.lib
bin\x64\Release\libsass.dll
```

The static libraries must use the matching MSVC toolset and runtime: `StaticMT`
uses `/MT` (or `/MTd` in Debug), and `StaticMD` uses `/MD` (or `/MDd`). The
`Shared` library is the DLL import library, not the static library. Only the
selected variant is required. The DLL is copied beside `sassc.exe` for shared
linking, and the matching Visual C++ runtime must also be installed. For
example:

```powershell
msbuild .\win\sassc-installed.sln /p:Configuration=Release /p:Platform=x64 `
  /p:LibSassPackageRoot=C:\path\to\libsass-package
msbuild .\win\sassc-installed.sln '/p:Configuration=Release without static runtime' `
  /p:Platform=x64 /p:LibSassPackageRoot=C:\path\to\libsass-package /p:LibSassLinkage=Shared
```

The installed solution defaults to static linkage. Missing headers, library,
or DLL are reported as build errors. `LibSassLinkage=Shared` selects the DLL
and import library; the runtime configuration is still chosen separately. Its
Debug configuration instruments SassC with AddressSanitizer, but the staged
library itself is not instrumented.

## Benchmark-trained MSVC PGO

The ordinary Release build is not profile-guided. To produce a separate PGO
build, install the framework benchmark dependencies as described in
`libsass\bench\README.md`, and run the following from a Visual Studio Developer
PowerShell with MSBuild and Node.js on `PATH`:

```powershell
.\win\pgo-benchmark.ps1 -Platform x64 -Runs 1
```

The script builds an instrumented SassC, runs the framework benchmark, then
links an optimized executable using the collected profiles. It reports the
executable and logs under a unique `sassc\bin\pgo` directory; it does not
replace the normal Release binary. Use `-Platform Win32` for a 32-bit build,
`-Runs` to change training repetitions, or `-MSBuild` and `-Node` to select
specific executables. The training and optimized builds share their profile
output directory but use separate intermediate directories; do not clean the
profile output between those phases.
