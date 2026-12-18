# Milestone J4c: the test suite in CI on the three OS

Third sub-milestone of J4 (tests and coverage, opened 05/12/2026 after the
J3 closure). J4a (reliability of the existing tests, `J4a.md`) and J4b
(coverage: tests 062/063/064, the apiCoverage table, `J4b.md`) preceded it;
this file closes J4c (run of the suite in CI) and records the J4 state for
the repo. The canvas "j4-tests-couverture" remains the working document
(decisions DJ4-1 to DJ4c-8, decisions and run history), and the Vibe
Knowledge topic "cloudcompy" (entries j4a-*, j4b-*, j4c-*) the long-term
memory.

## Scope

- **Extended smoke in the 3 CI scripts** (DJ4c-1): a single script,
  `building/smoke_cloud_test.py`, called by `ci_linux_lean.sh`,
  `ci_macos_lean.zsh` and `ci_windows_lean.ps1`. Autonomous synthesis of
  about 100k points (z = sin(5r)/r grid, ASCII .xyz), `cc.loadPointCloud`,
  size and bbox checks, `cc.computeNormals`, save/reload as .bin with a
  bbox identity check. A 60 s faulthandler is embedded (it replaces the
  inline Windows smoke of the previous sessions).
- **Viewer skips** (DJ4c-3): test051 and test057 skip cleanly through a
  dedicated variable `CLOUDCOMPY_TEST_HEADLESS=1` set by the 3 CI scripts
  (pattern of test050/058: print "Test skipped" + exit 0, guarded by
  SKIP_REGULAR_EXPRESSION since j4a-02). Same guard later added to
  test032 (Windows only: PCV shade VIS needs a real OpenGL context,
  unavailable with qoffscreen).
- **The test suite in CI** (DJ4c-2): ctest with exclusions, run on the
  installed tree / the wheel, not on the build tree. Linux:
  `$INSTALL/cloudComPy/doc/PythonAPI_test`; Windows: same layout under the
  install; macOS: the wheel installed in venv-test. The scripts, gendata
  and the DartTestfile installed by j4a-02 are the single source: the CI
  consumes exactly what the local validation consumes. The pytest
  orchestrator (option B of DJ4-5) was examined and ruled out.
- **Stages and workflows** (DJ4c-7/8): the 3 CI scripts accept a stage
  argument `build|smoke|tests|all` (default `all`, unchanged behavior);
  `build-binaries.yml` calls each stage in a separate step (readable
  durations and failures); `build-check.yml` (PRs) runs build + smoke
  only, the suite is reserved to build-binaries (pushes on master/tags).
- **Trigger** (DJ4c-4): every push on master for Linux and Windows; the
  macOS job keeps its workflow_dispatch-only trigger (its suite runs on
  manual dispatches). Diagnostic inputs of build-binaries (windows, asan,
  ctest_filter) already existed from J1b and were reused throughout.

## Decisions (cadrage and run-time)

- **DJ4c-1** smoke content: autonomous synthesis, .bin round trip,
  normals, bbox/size checks.
- **DJ4c-2** mechanism: ctest with exclusions; the j4a-02 machinery is
  the single source of test configuration.
- **DJ4c-3** viewer skips: dedicated variable `CLOUDCOMPY_TEST_HEADLESS`.
- **DJ4c-4** trigger: push on master (macOS keeps workflow_dispatch).
- **DJ4c-5** scope: the 3 OS from the start.
- **DJ4c-6** (08/12) draco: real Linux installation defect caught by the
  CI. The conda-forge draco-config.cmake exposes only imported targets,
  never the DRACO_LIBRARIES variable expected by qDracoIO: the plugin
  compiled against the headers without linking anything, and crashed on
  load (undefined vtable symbol). Fix: `-DDRACO_LIBRARIES:PATH=
  $CONDA_PREFIX/lib/libdraco.a` in ci_linux_lean.sh (static link, as the
  macOS and production scripts already did). test020 unchanged, it went
  back green once the plugin was actually linked.
- **DJ4c-7** (08/12) PR checks: build + smoke only.
- **DJ4c-8** (08/12) stage restructure: done immediately (j4c-04).

## The suite in CI: mechanics and results

Mechanics common to the 3 scripts (inserted after the smoke): the global
ctest TimeOut of DartConfiguration.tcl is raised from 40 s to 900 s on
runners (the individual 80 s timeout of test061, j4a-02, stays
priority); on Unix the installed DartTestfile.txt is copied to
CTestTestfile.cmake (ctest only reads that name; the RENAME at install
is WIN32-only in tests/CMakeLists.txt); the test directory is prepended
to PATH (execTest.sh/.bat are relative); the suite runs
`ctest -E <exclusions> --output-on-failure`, environment inherited from
the smoke (PYTHONPATH, offscreen on Linux/Windows, headless variable).

First runs (08/12 morning): macOS 62 tests, 398.76 s, 100% (skips
034/050/056); Linux 204 s with test020 failing (draco, see DJ4c-6);
Windows 356 s with test032 (OpenGL headless) and test035 (segfault)
failing. After the draco fix, the test032 skip and the test035
exclusion (below), the Windows suite went green on 08/12 with test032
and test035 out of the executed set. Expected skip set on runners:
test034/056 (Cork/MeshBoolean off in the lean panel), test050 (no
external e57), test058 on Linux (no quaternion in the conda env),
test051/057 (viewer), test032 on Windows (GL), test035 on Windows (see
below).

The macOS job did not re-run after the 08/12 green run (no runner
available despite several attempts, decision not to wait). The changes
since its last run are Windows/Linux specific (draco in the Linux
script, ASan and skips in the Windows script) except the stage
restructure of ci_macos_lean.zsh (j4c-04) and the Bitmap.cpp fix in the
vendored RANSAC_SD (no-op on healthy data); both ride along with the
next macOS dispatch or the 2.14 resync.

## test035: a runner-only crash, and how it was fenced

The Windows segfault in test035 (RANSAC_SD) reproduced on the runner
only (green locally on the 3 OS and in macOS/Linux CI), family of
CloudComPy issue #39. The investigation produced durable devices and
two real fixes, then a fence:

- **ASan harness**: the build-binaries dispatch inputs (asan,
  ctest_filter) run the Windows build under `/fsanitize=address /Zi`.
  Verdict 08/12 night (Linux first): an `aligned_alloc(8, 28)` call in
  the vendored RANSAC_SD, non-conformant to C11 (size not a multiple of
  alignment); replaced by posix_memalign in the fork, pushed, ASan
  Linux green (0.89 s).
- **Dead guard fix**: under ASan Windows the report pointed at
  ComponentLoops (Bitmap.cpp): the inner contour walk can exit its
  3-edge loop with checkEdge == 3, making the `if (checkEdge > 3)`
  guard dead and continuing with stale x/y. Fixed by
  `if (checkEdge >= 3) return;` in the fork (bcac4017, gitlink fdbd77c
  on CloudComPy master): a real latent bug, but the fix did NOT cure
  the runner crash (run #141 reproduced the identical heap-buffer-
  overflow on the fixed code, run #140 failed the same way without
  ASan). Static analysis then bounded every candidate read (BuildBitmap
  clamps, label condensation, sphere/cone/cylinder wrappers): no
  in-scope culprit; the Linux ASan run passes, so the path is
  MSVC-specific (heap garbage / float conversions).
- **Symbolization device** (08/12): without a locatable llvm-symbolizer
  the MSVC ASan runtime falls back to the nearest exported symbol
  (every frame read "registerCommands"). The Windows CI script now
  deposits llvm-symbolizer.exe into the package at the ASan build stage
  and sets ASAN_SYMBOLIZER_PATH in the test environment: any future
  ASan dispatch yields a file:line stack in a single run.
- **The fence (08/12, decision with Paul)**: test035 is excluded from
  the standard Windows CI suite (`$skips`, skipped only when
  CLOUDCOMPY_CI_ASAN != 1, so any ASan dispatch re-includes it
  automatically). Rationale: the CloudCompare 2.14 release is imminent
  and a resync was planned anyway, each CI attempt costs 45 min or
  more and the distance to the root cause was unknown, for a zero
  real-world impact (the crash is runner-Windows-CI-only). The test
  keeps running and passing locally and in macOS/Linux CI.
  (Corrected 08/12: this section first claimed that upstream had
  rewritten ComponentLoops and that the resync would replace the
  vendored RANSAC_SD wholesale; a direct read of upstream master
  disproved that -- the checkEdge loop and the dead guard are still
  there. The two RANSAC_SD fixes have to be replayed at the resync and
  the crash will most likely survive it; removing the skip then
  becomes the decisive test. See J4d.md.)

## Commits (direct commits on master, per J3c3+ convention)

One commit per chantier, messages in French without accents, exact
wording in the history (branch j4c-tests-ci then master):

- j4c-01: the shared extended smoke in building/ (smoke_cloud_test.py +
  the 3 CI scripts + the headless variable), then the viewer skips in
  tests/ (test051/057).
- j4c-03: the ctest stage with exclusions in the 3 CI scripts (single
  building/ commit, merged into master).
- j4c-06: the draco fix in ci_linux_lean.sh (DRACO_LIBRARIES class B),
  the test032 Windows headless skip, j4c-04 stages/separate steps
  (3 scripts + the 2 workflows).
- RANSAC_SD: fork prascle/cloudcompare (branch cloudComPy-restructuration)
  posix_memalign fix, then the ComponentLoops dead-guard fix (bcac4017);
  CloudComPy side the gitlink bumps (fdbd77c) and the gendata
  SyntaxWarning fix (1bf1810).
- j4c-16: ASan Windows symbolization in ci_windows_lean.ps1; j4c-17:
  the test035 exclusion, skip reversible and documented in the script.
- This document, in a separate commit.

## Problems and lessons

- A CI suite catches real installation defects the local builds never
  see: the draco non-link (DJ4c-6) compiled silently for months.
- The DartTestfile/CTestTestfile rename is WIN32-only at install: on
  Unix the CI must copy the installed DartTestfile.txt itself.
- conda-forge *-config.cmake files may expose imported targets only:
  a plugin can compile against headers without linking anything.
  DRACO_LIBRARIES is now set explicitly (class B).
- An MSVC ASan report without llvm-symbolizer names the nearest
  exported symbol: the symbolizer must be shipped with the package
  (ASAN_SYMBOLIZER_PATH) for file:line stacks.
- A dead guard (checkEdge > 3 after a loop bounded by checkEdge < 3)
  is a real bug even when it is not the crasher; the fix stays
  valuable but the honest verdict ("did not cure the crash") is what
  allowed the right fence decision.
- When the vendored library is about to be replaced wholesale, fencing
  the test (reversible, documented, re-included by the diagnostic
  path) beats an open-ended chase on a runner-only MSVC-specific bug.

## Open items

- **Resync CloudCompare 2.14** (imminent): remove the test035 skip
  from `$skips` in ci_windows_lean.ps1 and validate test035 on the
  3 OS; re-evaluate the vendored-lib patches one by one
  (ComponentLoops guard bcac4017, posix_memalign); if test035 still
  crashes on the new library, one ASan dispatch (windows, asan,
  ctest_filter=PYCC_test035) gives the file:line stack thanks to the
  symbolization device.
- **macOS**: next dispatch should confirm the stage restructure of
  ci_macos_lean.zsh (j4c-04) and the Bitmap.cpp fix; HoughNormals
  performance on macOS (test061: 56 s against 13 s on Windows) remains
  the open perf item.
- **Long-term stability to watch on runners**: test042 (memory
  heuristics, healthy margin since j4a-03), test061 (80 s timeout on
  loaded runners), test064 (downloads its STEP files from
  openfields.fr at every run).
- **Local data rotation**: the CI data directories grow (about 2 Go);
  a rotation/cleanup policy is still to be defined.
- **Upstream PRs** (CloudComPy / CloudCompare candidates, cf. J3
  canvas): deferred until the resync on the 2.14.0 tag, per the
  decision of 05/12.
