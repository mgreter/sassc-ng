# Copilot project instructions

## Project and repositories

This workspace is SassC, the command-line frontend for LibSass. Work often spans three separate Git repositories. In the Windows checkout used for this handoff they are:

- SassC: `D:\github-sass-4.0\perl-libsass-ng\libsass\sassc`, branch `feature/cxx11-text-performance`.
- LibSass: `D:\github-sass-4.0\perl-libsass-ng\libsass`, branch `feature/cxx11-text-performance`.
- Sass spec: `D:\github-sass-4.0\perl-libsass-ng\libsass\sass-spec`, branch `spec-hrx-style-conversion`.

Use the LibSass-owned `libsass\sass-spec` submodule for spec work. The previous
`t\sass-spec` checkout was retained as a non-authoritative backup because Windows
held a directory handle during migration; its local additions were copied intact.
Preserve it and the unrelated `libsass\old-sass-spec` directory; do not use them
as the active spec source. New recursive clones obtain the spec through LibSass.

Paths, branches, tools, and worktree state may differ in another Visual Studio installation or checkout. Locate the repositories and check `git status` and the current branch in each before acting. A change in one repository does not automatically belong to another. Preserve unrelated tracked and untracked work; in particular, `win\sassc.sln` was already modified in SassC at the time of this handoff. Do not clean generated or untracked files without establishing ownership.

## Working conventions

- Investigate the existing implementation and tests before editing. Make focused changes, preserve existing behavior and line endings, and validate the actual behavior affected.
- The user prefers separate, explanatory commits for distinct fixes or coverage tests when committing is requested. Preserve unrelated work and do not rewrite history unless explicitly requested. Git commit messages should include `Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>`.
- For warning cleanup, keep MSVC `/Wall` enabled and C4702 unsuppressed. Address warning classes structurally, one class or logical cleanup at a time; do not introduce blanket suppressions. Confirm the current configuration and build baseline before continuing earlier warning work.
- The long-term coverage goal is 100%, but do not delete reachable behavior merely to improve a percentage. Investigate uncovered code, add meaningful tests, and remove code only when it is demonstrably dead. Report the exact coverage scope, build, and measurement date; an older GCC-instrumented measurement was 80.75% of `.cpp` lines and 52.00% of compiler-reported branches, not a current or spec-only baseline.

## Investigation follow-ups

- Keep the detailed coverage-discovered investigation inventory in the parent LibSass repository's `docs\coverage-investigation-followups.md` (`..\docs\coverage-investigation-followups.md` from the SassC root). Consult it before resuming the recorded behavior investigations; recheck its dated evidence against the current tree rather than treating every lead as a confirmed public bug.
- Distinguish public API regressions, internal helper/AST contract failures, source-only suspicions, and test-precondition mistakes. A passing public control can narrow an internal finding; do not broaden the claim without a supported caller-visible reproducer.
- Preserve and compare complete diagnostics, including every suggested replacement. Verify suggested code parses and preserves behavior; matching a warning identifier or only its first recommendation is insufficient. Keep the volatile backlog out of these always-on instructions.
- Selector normalization changes must keep equality, hashing and ordering consistent. Preserve vendor identity and case-sensitive argument contents; case-insensitive dispatch alone does not establish normalized selector identity.
- For serializer fixes, test roundtrip value semantics and missing components at boundaries, not only successful reparsing or output substrings. Distinguish CSS parsing/clamping from Sass value construction/normalization.
- Before claiming native-test completeness, reconcile standalone sources with aggregate prerequisites and supported CI discovery. Report configuration-specific skips explicitly. Release-library validation must retain active test checks and select expectations from the library configuration, not assume the test translation unit has identical assertion settings.

## Sass spec tests

- Follow the spec repository's existing conventions and style guide. Prefer feature-oriented HRX archives and focused coverage or regression cases.
- Run relevant cases with both Dart Sass and LibSass. Keep canonical Dart Sass expectations intact. Where LibSass legitimately differs, record complete implementation-specific `output-libsass.css`, `warning-libsass`, or `error-libsass` expectations as appropriate. For errors, compare the primary error message exactly apart from line wrapping; implementation-specific spans and stack traces may differ. Include warnings emitted before errors in the LibSass error expectation.
- The runner trims LibSass errors and also compares deprecation warnings by identifier. A passing normal runner does not establish that the full warnings or traces match. Independently compare complete stderr for newly added or changed diagnostics, allowing only appropriate line-ending and trailing-newline normalization.
- HRX fixtures may be extracted during runs. Use separate isolated spec snapshots for concurrent runners to avoid collisions, and do not remove other processes' extracted files. Verify archive formatting with the repository's serialization tools when applicable.
- In this checkout, LibSass was run from `libsass\sassc\bin\sassc.exe` with `--no-term-unicode --style=expanded --precision=10` and the spec root as a load path. A local Dart Sass wrapper was `D:\cv-f10a063b\dart-wrapper.exe`; it is a machine-local artifact, not a repository dependency. Reconfirm compiler versions and available executables in a new environment.
- From the spec repository, the runner accepts `npm run sass-spec -- --root-path <spec-root> --command <compiler-executable> --impl <dart-sass-or-libsass> [spec paths]`; pass LibSass options with `--cmd-args`. Consult the runner help and existing repository documentation for current options. Prefer targeted runs, and state clearly if a full run did not finish.

## Handoff snapshot (2026-12-03)

- LibSass HEAD was `e870c9d3` (`Remove unused stylesheet parser helpers`); SassC HEAD was `806eb6c` (`Preserve redirected Windows stdin bytes`). A Visual Studio build succeeded after the last spec changes.
- Sass spec HEAD was `6f9d08322`. Three prior commits were rewritten to include LibSass-specific diagnostics without changing canonical expectations: `a357c25f5`, `c71de02e8`, and `c535880ad`. The pre-rewrite backup branch is `backup-spec-before-if-diagnostics-8b2a82b`. Check the current history and remote state before any further rewrite or push.
- The full LibSass spec run passed 15,173 cases on the pre-edit isolated snapshot. Afterward, the affected LibSass cases were rerun, and all 28 had matching complete diagnostics. A diagnostic audit of 129 recent coverage cases had no LibSass mismatches; all 129 passed with Dart Sass.
- A full Dart Sass run was started but stopped before completion. A targeted run of two older regression archives reported two canonical alpha-warning mismatches with the locally installed Dart Sass version; canonical fixtures were deliberately left unchanged. These results are historical, not a guarantee of current status.
- An expanded audit also found full-diagnostic differences in older existing cases. Normal LibSass runner success alone does not establish exact full-stderr agreement for those cases. Investigate scope, source history, and whether differences are reasonable before changing any fixtures.
