# Testing on Unix

## SassC command-line tests

After [building SassC](../building/unix-instructions.md), run the standard-stream
regressions from its checkout with Python 3:

```sh
python3 tests/test_stdout.py bin/sassc
```

They check redirected output against output files, stdin, UTF-8/UTF-16 input,
and malformed UTF-16 errors. For a CMake build, use `ctest --test-dir build/cmake
--output-on-failure` instead; see the [CMake guide](../building/cmake.md).

## LibSass native and Sass spec tests

The LibSass-owned `sass-spec` submodule supplies the native spec runner's tests.
From the LibSass root, initialize it and run both aggregates:

```sh
git submodule update --init sass-spec
make -j32 test
```

`make -j32 test-native` runs the C/C++ suites and `make -j32 test-specs` runs
Sass spec. The native runner requires neither Ruby nor npm. These targets are
also delegated by SassC's Makefile; set `SASS_LIBSASS_PATH` if LibSass is not
in the default parent directory. For selection, prerequisites and limitations,
see the [LibSass testing guide](https://github.com/mgreter/libsass-ng/blob/libsass-ng-dez-26/docs/developing.md).
