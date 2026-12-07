# SassC NG

[![GitHub CI](https://github.com/mgreter/sassc-ng/actions/workflows/ci.yml/badge.svg?branch=libsass-ng-dez-26)](https://github.com/mgreter/sassc-ng/actions/workflows/ci.yml)
[![Unix CI](https://app.travis-ci.com/mgreter/sassc-ng.svg?branch=libsass-ng-dez-26)](https://app.travis-ci.com/github/mgreter/sassc-ng)
[![Windows CI](https://ci.appveyor.com/api/projects/status/github/mgreter/sassc-ng?branch=libsass-ng-dez-26&svg=true)](https://ci.appveyor.com/project/mgreter/sassc-ng/branch/libsass-ng-dez-26)

The inherited Travis and AppVeyor configurations reference upstream sources
and may report an unknown status until those services are configured.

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
