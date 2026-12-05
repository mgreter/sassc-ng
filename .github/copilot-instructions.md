# Copilot project instructions

## Project and repositories

This workspace is SassC, the command-line frontend for LibSass. Work often spans three separate Git repositories. In the Windows checkout used for this handoff they are:

- SassC: `D:\github-sass-4.0\perl-libsass-ng\libsass\sassc`.
- LibSass: `D:\github-sass-4.0\perl-libsass-ng\libsass`.
- Sass spec: `D:\github-sass-4.0\perl-libsass-ng\libsass\sass-spec`.
- Perl parent: `D:\github-sass-4.0\perl-libsass-ng`.

At the 2026-12-05 handoff, all four used branch `libsass-ng-dez-26`.

Use the LibSass-owned `libsass\sass-spec` submodule for spec work. The previous
`t\sass-spec` checkout was retained as a non-authoritative backup because Windows
held a directory handle during migration; its local additions were copied intact.
Preserve it and the unrelated `libsass\old-sass-spec` directory; do not use them
as the active spec source. New recursive clones obtain the spec through LibSass.
The SassC checkout at `libsass\sassc` is separate from the Perl parent's
`plugins\sassc` submodule, which has its own pinned revision. For this SassC
branch on a new host, clone it separately at `libsass\sassc`.

Paths, branches, tools, and worktree state may differ in another Visual Studio installation or checkout. Locate the repositories and check `git status` and the current branch in each before acting. A change in one repository does not automatically belong to another. Preserve unrelated tracked and untracked work; at the 2026-12-05 handoff `win\sassc.vcxproj` and `win\sassc.vcxproj.filters` had pre-existing edits. Do not clean generated or untracked files without establishing ownership.

## Working conventions

- Investigate the existing implementation and tests before editing. Make focused changes, preserve existing behavior and line endings, and validate the actual behavior affected.
- The user prefers separate, explanatory commits for distinct fixes or coverage tests when committing is requested. Preserve unrelated work and do not rewrite history unless explicitly requested. Git commit messages should include `Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>`.
- Always pass `-j32` when invoking make, gmake or mingw32-make. For performance work prioritize non-PGO builds; compare PGO secondarily.
- For warning cleanup, keep MSVC `/Wall` enabled and C4702 unsuppressed. Address warning classes structurally, one class or logical cleanup at a time; do not introduce blanket suppressions. Confirm the current configuration and build baseline before continuing earlier warning work.
- The long-term coverage goal is 100%, but do not delete reachable behavior merely to improve a percentage. Investigate uncovered code, add meaningful tests, and remove code only when it is demonstrably dead. Report the exact coverage scope, build, and measurement date; an older GCC-instrumented measurement was 80.75% of `.cpp` lines and 52.00% of compiler-reported branches, not a current or spec-only baseline.

## Investigation follow-ups

- Consult the historical coverage-discovered inventory in LibSass `docs-old\coverage-investigation-followups.md` before resuming those investigations; recheck dated evidence against the current tree rather than treating every lead as a confirmed public bug.
- Distinguish public API regressions, internal helper/AST contract failures, source-only suspicions, and test-precondition mistakes. A passing public control can narrow an internal finding; do not broaden the claim without a supported caller-visible reproducer.
- Preserve and compare complete diagnostics, including every suggested replacement. Verify suggested code parses and preserves behavior; matching a warning identifier or only its first recommendation is insufficient. Keep the volatile backlog out of these always-on instructions.
- Selector normalization changes must keep equality, hashing and ordering consistent. Preserve vendor identity and case-sensitive argument contents; case-insensitive dispatch alone does not establish normalized selector identity.
- For serializer fixes, test roundtrip value semantics and missing components at boundaries, not only successful reparsing or output substrings. Distinguish CSS parsing/clamping from Sass value construction/normalization.
- Before claiming native-test completeness, reconcile standalone sources with aggregate prerequisites and supported CI discovery. Report configuration-specific skips explicitly. Release-library validation must retain active test checks and select expectations from the library configuration, not assume the test translation unit has identical assertion settings.

## Sass spec tests

- Follow the spec repository's existing conventions and style guide. Prefer feature-oriented HRX archives and focused coverage or regression cases.
- Run relevant cases with both Dart Sass and LibSass. Keep canonical Dart Sass expectations intact. Where LibSass legitimately differs, record complete implementation-specific `output-libsass.css`, `warning-libsass`, or `error-libsass` expectations as appropriate. For errors, compare the primary error message exactly apart from line wrapping; implementation-specific spans and stack traces may differ. Include warnings emitted before errors in the LibSass error expectation.
- The npm Sass spec runner trims LibSass errors and compares deprecation warnings by identifier; the native and Perl runners have separate warning/error checks. A passing runner does not establish that every trace and diagnostic detail matches. Independently compare complete stderr for newly added or changed diagnostics, allowing only appropriate line-ending and trailing-newline normalization.
- HRX fixtures may be extracted during runs. Use separate isolated spec snapshots for concurrent runners to avoid collisions, and do not remove other processes' extracted files. Verify archive formatting with the repository's serialization tools when applicable.
- In this checkout, LibSass was run from `libsass\sassc\bin\sassc.exe` with `--no-term-unicode --style=expanded --precision=10` and the spec root as a load path. A local Dart Sass wrapper was `D:\cv-f10a063b\dart-wrapper.exe`; it is a machine-local artifact, not a repository dependency. Reconfirm compiler versions and available executables in a new environment.
- From the spec repository, the runner accepts `npm run sass-spec -- --root-path <spec-root> --command <compiler-executable> --impl <dart-sass-or-libsass> [spec paths]`; pass LibSass options with `--cmd-args`. Consult the runner help and existing repository documentation for current options. Prefer targeted runs, and state clearly if a full run did not finish.

## Handoff snapshot (2026-12-05)

- The user would like a future investigation into whether SassC can offer a filesystem watch option. LibSass `docs\watching.md` describes host-managed watching and dependency inventory; investigate platform support, dependency changes and failure handling before designing a CLI option.
- LibSass's refreshed `docs` provide practical API examples and build/test guidance. The user moved the earlier documentation to `docs-old`; retain it as historical reference, not current API guidance.
- The user plans to check POSIX on Linux. Runner timeout, recovery and descendant-cleanup behavior was exercised on Windows; POSIX process groups, worker pipes and SIGPIPE handling remain unvalidated. Run the runner regression suites and native/spec aggregates on Linux; also verify GCC/Clang and Autotools as applicable. Restored bounded timeout/recovery tests are committed; do not mistake the earlier removal for current behavior.
- A prior Windows `TEST_WRAP=no` run failed in `test_api_995` because a skipped output-write check was reported as assertion-free by the harness. Both the old individual target and the direct runner showed it; confirm whether it reproduces on Linux before treating it as a runner regression.
- MSVC Release x64 passed 15,344 native spec cases after fixing the warning bitset. Previously failing Debug cases passed, but a full Debug run was not established. The MSVC native runner and harness projects do not build the complete suite, plugin fixtures or manifest automatically; investigate integration and explicitly report unsupported tests.
- The standalone LibSass MSVC shared project previously failed to link due to color translation units missing from `win\libsass.targets`; SassC and the MSVC runner add them separately. Verify current state before changing shared source lists or claiming every configuration works.
- SassC `win\pgo-benchmark.ps1` provides opt-in MSVC benchmark-trained PGO. Training and Optimize use separate intermediates but share profile output; use Build, not Rebuild, for Optimize so collected profiles are not deleted. Ordinary Release remains non-PGO.
- A C++11-compatible Abseil B-tree prototype passed its tests and 15,344 specs, but added substantial dependencies/MSVC warnings and was 7.88% slower on one non-PGO synthetic heavy-extend benchmark. The user decided not to integrate it merely to address MinGW warnings. The existing B-tree's strict-aliasing warnings are credible; array-bounds warnings were inconclusive.
- The native and Perl spec runners compare warnings and errors separately and count failed cases appropriately; native timings use per-case durations, with timeout values estimated. Dart Sass is canonical. A local Dart 1.109.0-dev source build was needed to validate newer opacity deprecation warnings; do not assume installed Dart versions match fixtures.
- Full diagnostic audits have found differences in older cases; normal runner success alone does not establish exact full-stderr agreement. Check source history and reasonableness before changing fixtures. Earlier full Dart Sass runs were not completed.
- A prior Sass spec history rewrite has backup branch `backup-spec-before-if-diagnostics-8b2a82b`; check current history and remote state before any further rewrite or push.
- The Windows spec checkout has six pre-existing zero-byte untracked files: `scripts\update-spec-gitignore.js`, `spec\.gitignore`, `spec\core_functions\color\same\alpha_difference_coverage.hrx`, `spec\core_functions\meta\private_member_lookup_error.hrx`, `spec\selectors\parent_suffix_invalid.hrx` and `test\spec-gitignore.test.ts`. They are not in the pushed branch and their intended contents are unknown; preserve them locally rather than treating them as functional tests.
- Before this handoff, SassC `4b1e4f0`, LibSass `7feb4a6b`, Sass spec `883a46a63`, and Perl parent `b642df5` were pushed on `libsass-ng-dez-26`. Recheck current HEADs, upstreams and worktrees; these are historical reference points, not assumptions.
