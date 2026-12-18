# Milestone J3b: docker plugin parity (Cork, MeshBoolean, Step), frozen mac scripts

Branch `ci/j3b-plugins` (from master `a17d895`, merge of PR #12), 01/12/2026.
Workflow jalons-incrementaux: one branch per milestone, decisions acted
before coding, fixes in separate commits, milestone doc in a separate
commit, PR merged by Paul.

Second sub-milestone of J3 (DJ3-1): the docker image reaches the legacy
plugin set for the clonable dependencies (chantier C1). After J2d
(deliberately minimal docker) the image now builds Cork and libigl
in-image and reactivates Step; FBX stays out (proprietary SDK, DJ3-3).
The frozen macOS scripts 310/311 are deleted (DJ3-6).

## Scope

- **QSTEP reactivated in docker**: the fossil override
  `-DPLUGIN_IO_QSTEP=0` (inherited from the old inline docker envs that
  shipped no OCCT) is removed; the OCCT paths are passed from the conda
  environment (`occt 7.9` in the yml: `-DOPENCASCADE_INC_DIR` /
  `-DOPENCASCADE_LIB_DIR` towards `${CONDA_PATH}`), verified by the J2a
  guard on `-D` paths. Step was already active everywhere else (legacy
  Linux through `cloudcompy-base`, CI 3 OS, wheels, build.ps1); the
  docker was the only flow cutting it.
- **Cork built in-image** (`cork_buildenv` function in the unified docker
  script, after `python_buildenv`): clone of the pinned repository
  (`--depth 1`, fail-safe `case` guard on `git rev-parse HEAD`), GMP
  injected through the `makeConstants` file expected by the Makefile
  (`GMP_INC_DIR`/`GMP_LIB_DIR` towards the conda env; `gmpxx.h` required
  on Linux is provided by the conda `gmp` package, dependency of the
  environment - the `mpir` package only ships `mpirxx.h`), build of the
  sole target `lib/libcork.a` with the system toolchain (absolute
  paths, see fix below; the CLI tools would link gmpxx and are not
  needed).
- **libigl built in-image** (`libigl_buildenv` function): upstream tag
  `v2.6.4`, core static library only (every optional module of v2.6.4
  disabled - cycodebase, embree, opengl, glfw, imgui, predicates,
  spectra, stb, xml, copyleft\*, restricted\* - to avoid the FetchContent
  CGAL/boost of the `copyleft cgal` recipe), `LIBIGL_USE_STATIC_LIBRARY=1`
  + `LIBIGL_INSTALL=1` with explicit system compilers; the only extra
  download is the configure-time FetchContent of Eigen (5.0.1 from
  GitLab). Headers are taken from the source tree
  (`${LIBIGL_REP}/libigl/include`, legacy convention).
- The plugin overrides of the docker script are now reduced to
  `QFBX=0` alone (DJ3-3); the preset description (`CMakePresets.json`,
  `legacy-linux`) and the docker documentation
  (`BuildLinuxCondaDocker.md`, Dockerfile header) are updated.
- **DJ3-6**: deletion of the frozen macOS scripts
  `genCloudComPy_Conda310_macos.zsh` and
  `genCloudComPy_Conda311_macos.zsh` (no cross-reference anywhere in the
  repository; the macOS wheels serve the minors through pip, or as
  standalone legacy in a minimal Python env).
- Milestone index: J3a row closed (done, merged, PR #12).

## Decisions

- **DJ3b-1**: cork and libigl are built in the unified docker script
  (functions after `python_buildenv`, tooling from the conda env except
  compilers, rebuild at each image), not in the Dockerfile (no extra
  apt package needed).
- **DJ3b-2**: libigl pinned to **upstream v2.6.4**. The 2.5 to 2.6.4
  risk was demonstrated near zero at the code: `mesh_boolean.h` (the
  only header consumed by qMeshBoolean) is identical byte for byte,
  `mesh_boolean.cpp` only differs by a typographic refactor; key
  finding: the plugin compiles `mesh_boolean` in header-only mode
  (`IGL_STATIC_LIBRARY` never defined by CloudCompare), so `libigl.a`
  is never consumed for symbols and the linked CGAL comes from the
  conda environment - the libigl version has no direct functional
  impact on the plugin.
- **DJ3b-3 (amendment after the first build failure)**: cork pinned to
  the fork **prascle/cork @ `03d9b9c`** (4 commits over
  cloudcompare/cork `a09d474b`: VS2022 project, Ubuntu 25.09 fix - the
  very `mesh.topoCache.tpp` line 507 that broke the first build under
  a modern gcc, VS2026 fix inside `#ifdef _WIN32`, Makefile
  `-march=x86-64` for distributable binaries). The legacy builds of
  Paul compile this exact fork: strict docker/legacy parity, and the
  fail-safe rev-parse guard stops the build if the fork moves.
- **DJ3b-4**: Paul's libigl fork (prascle/libigl, branch `cloudComPy`)
  was analyzed before deciding: single commit over upstream main
  (03/04/2026, pre-v2.6.0), an MSVC 2026 workaround for the windows.h
  `max` macro (`extract_cells_single_component.cpp` +
  `parallel_for.h`), absent from upstream v2.6.4. These patches have
  no effect under GCC/Linux (`max` is never a macro there), and v2.6.4
  is more recent than the fork branch: the docker keeps upstream
  v2.6.4, the Windows legacy keeps the fork, the two flows are
  equivalent in consumed code. Note: the fork branch is based on the
  upstream development main, not on a release tag.
- **DJ3-3**: FBX SDK stays out of the docker image (license question
  to be settled first); documented limitation.

## Validation

- Docker 315 from scratch (image `cloudcompy315`,
  `CLOUDCOMPY_TAG=ci/j3b-plugins`, `CLONE_REFRESH` set to the pushed
  SHA): cork (prascle/cork @ `03d9b9c`) compiled with the system gcc,
  libigl v2.6.4 core static built and installed (FetchContent Eigen
  5.0.1), CloudComPy configured with the Cork / MeshBoolean / Step
  panels, installed and tarred; ctest under xvfb: **59 passed /
  2 skipped / 0 failed**.
- The two plugin skips of the J2d minimal docker disappeared:
  test034 (MeshBoolean) and test056 (Cork) now run and pass. Remaining
  skips: test050 (external `testIssue100.e57` data, not downloaded in
  the container) and test058 (python `quaternion` package not in the
  yml).
- No legacy rebuild: J3b touches no legacy code path (docker script,
  documentation, preset description, deleted mac scripts); the
  `legacy-linux` preset description change is documentation only.
  CI validates automatically at merge (fix in a separate commit if
  red, as in J3a).

## Problems found and fixed during the milestone

1. **First build failure, cork compilation** (`mesh.topoCache.tpp:507`
   no match for `operator<<` in `Mesh::TopoCache::print()`). Root
   cause: with the conda environment active, the short names
   `CC=cc` / `CXX=c++` of the recipe resolved to the **conda gcc
   15.2**, whose eager template-body checking (new in GCC 15)
   diagnoses at definition the errors of never-instantiated debug
   code (gcc <= 14 only checked at instantiation). Fixed in a
   separate commit: cork built with `make CC=/usr/bin/cc
   CXX=/usr/bin/c++`, libigl configured with
   `-DCMAKE_C_COMPILER=/-DCMAKE_CXX_COMPILER=/usr/bin/...`. Lesson:
   in in-image recipes, never invoke the toolchain by short name when
   a conda env is active (the env ships its own gcc, make, patchelf,
   cmake); always absolute system paths. The system gcc is also the
   CloudComPy toolchain: the archived `libcork.a` stays coherent with
   the binaries that link it.
2. **Cork pin amendment**: the legacy `libcork.a` of Paul comes from
   his fork, not the upstream repository; the docker pin was moved to
   the same fork in a separate commit. The toolchain fix above is
   kept anyway (archive/toolchain coherence; the conda gcc 15 would
   stay stricter than the system gcc on other parts of the 2021
   code).

## Backlog (deferred)

- The CloudCompare version is missing from the Sphinx documentation
  generated in the docker flow (J3a backlog, confirmed at J3b
  validation): `sphinxDoc/conf.py.in` fills it from
  `@CLOUDCOMPARE_VERSION@`, passed only by the legacy script
  (hardcoded `2.14.beta`) and the Linux CI; the docker flow passes no
  value and the fork CMake sets no default, so the container doc shows
  an empty version. Cosmetic only (the doc builds green). Candidate
  for J3c: derive the version from the `cmVersion.h` of the pinned
  submodule instead of the hardcode.
- FBX SDK in the docker image (DJ3-3, license question first).

## Commits (all on `ci/j3b-plugins`)

| # | Hash | Subject |
|---|------|---------|
| 1 | `daea5ca` | doc : index des jalons, J3a fusionnee (PR #12) |
| 2 | `edbe10a` | docker : activation des plugins Cork, MeshBoolean et Step |
| 3 | `896b2b1` | menage : suppression des scripts macos figes 310 et 311 |
| 4 | `0f63bef` | fix docker : cork et libigl compiles avec le gcc systeme |
| 5 | `e1040c1` | docker : cork epingle sur le fork prascle (fix Ubuntu 25.09, march x86-64) |
| 6 | (this commit) | j3b milestone documentation |

## Lessons and open items

- In-image recipes: absolute system paths for the toolchain whenever a
  conda environment is active (conda gcc 15 checks template bodies
  eagerly and rejects old debug code gcc <= 14 tolerated).
- The docker image now depends on a personal repository
  (prascle/cork), like the CloudCompare submodule already does; the
  fail-safe rev-parse guard makes any unexpected move of the pinned
  HEAD a build stop, not a silent drift.
- libigl is consumed by qMeshBoolean in header-only mode: the static
  library satisfies the CMake panel only, the version pin is about
  build hygiene more than runtime behaviour.
- Open: J3c (upstream PR candidates, macOS delocation hardening,
  manylinux GLIBC tag, wheel matrix 3.11-3.14 DJ3-8, layout
  unification DJ3-5, CloudCompare version in the doc).
- Long-term memory: Vibe Knowledge topic "cloudcompy" (update at
  merge).
- Cahier des charges: canvas "j3-consolidation"; roadmap: canvas
  "cloudcompy-roadmap".
