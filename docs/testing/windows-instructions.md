# Testing on Windows

## SassC command-line tests

After [building SassC](../building/windows-instructions.md), run the standard-stream
regressions from the SassC directory with Python 3:

```cmd
python tests\test_stdout.py bin\sassc.exe
```

The tests compare redirected CSS with output files and check stdin, UTF-8/UTF-16
input, and malformed UTF-16 errors. For a CMake Visual Studio build, use
`ctest --test-dir build\cmake-vs -C Release --output-on-failure`; see the
[CMake guide](../building/cmake.md).

## LibSass native and Sass spec tests

Initialize the LibSass-owned spec submodule from the LibSass checkout:

```cmd
git submodule update --init sass-spec
```

The Make-based native and spec runners need neither Ruby nor npm. The MSVC
projects can build selected native tests and the spec runner, but do not build
the full native suite inventory or its manifest. For commands, prerequisites,
and limitations see the [LibSass testing guide](https://github.com/mgreter/libsass-ng/blob/libsass-ng-dez-26/docs/developing.md).
