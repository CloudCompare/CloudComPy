# Milestone J3a: conda-list naming, docker doc venv, build.ps1 hardening

Branch `ci/j3a-scripts` (from master `2e2cfe0`, merge of PR #11), 01/12/2026.
Workflow jalons-incrementaux: one branch per milestone, decisions acted
before coding, fixes in separate commits, milestone doc in a separate
commit, PR merged by Paul.

First sub-milestone of J3 (DJ3-1: J3a / J3b / J3c): traceability and
cleanup, on the scripts/CI side, validable offline then by real builds.
J3b (docker plugin parity: QSTEP, cork, libigl; frozen mac scripts) and
J3c (upstream PRs, macOS delocation, GLIBC wheel tag, wheel matrix, layout
unification) follow.

## Scope

- **C2, conda-list chore**: one unified reference naming
  `conda-list_<label>_3xx` on every platform, consumed and written by the
  same flows.
  - `building/CMakeLists.txt`: `BUILDING_DOCS` is built from a single
    `CONDA_LIST_PREFIX` (defaults Windows11 / macOS / Ubuntu20.04);
    the Windows `conda3` infix is removed.
  - The Linux build scripts (legacy, docker, genCondaEnvs) and the Linux
    CI auto-detect the host label from `/etc/os-release` and pass it via
    `-DCONDA_LIST_PREFIX` (overridable with `CONDA_LIST_LABEL`); the
    docker flow now writes its own conda-list from the container
    environment; `build.ps1` and `ci_windows_lean.ps1` write
    `conda-list_Windows11_3xx`.
  - 13 dead reference files deleted (zero consumers): the three obsolete
    Windows conventions, the unsuffixed Linux and macOS references, the
    EOL 3.10 files; the committed `conda-list_Ubuntu26.04_315` and
    `conda-list_Windows11_312` were refreshed from the real builds of
    this milestone.
  - Docs updated (`BuildLinuxConda.md`, `BuildLinuxCondaDocker.md`,
    root `README.md`).
- **C3, Sphinx doc in the docker flow**: the docker script creates a doc
  venv (same pip package list as the legacy flow), passed to CMake via
  `-DPYTHONVENV_DIR` and consumed at install time by
  `genSphinxDocConda.sh`; the venv is never activated (build and tests
  stay on the conda environment); `QT_QPA_PLATFORM=offscreen` is
  exported for the autodoc import (the ctest phase keeps its inline xcb
  override for the PCV software OpenGL context).
- **C7, build.ps1 hardening**: `Invoke-Package` removes the ghost
  `build\` directory at the repository root (setuptools artefact; the
  namespace package shadows pypa/build for `python -m build`,
  incident of 29/11/2026), together with `dist`.
- Milestone index: J2d row closed (done, merged, PR #11), status date
  01/12/2026.

## Decisions

- **DJ3-7 (naming)**: single scheme `conda-list_${CONDA_LIST_LABEL}_3${PYMINOR}`;
  on Linux the label is auto-detected from `/etc/os-release`
  (Ubuntu26.04 on the dev machine, Ubuntu24.04 on the CI runner,
  Debian13 in the docker container), overridable through the environment
  and passed to CMake as `-DCONDA_LIST_PREFIX`; Windows and macOS keep
  their historical fixed labels; the macOS committed family
  (`_310..314`) is unchanged; the `UBUNTU` argument of the legacy script
  is removed (amendment of DJd2: single argument CLI).
- **DJ3-8 (wheel matrix, Paul, 01/12)**: the Linux wheel matrix is
  corrected to 3.11 to 3.14 (script pyminvers, pyproject requires-python
  and classifiers) in J3c/C8; 3.9 and 3.10 are dropped. Consequence
  here: `conda-list_Ubuntu20.04_310` is deleted with the other dead
  references. Context: the wheel flow embeds the COMMITTED reference
  through `BUILDING_DOCS` at install and writes none itself, so the 310
  deletion was first held back while a 3.10 wheel looked alive, then
  actuated together with DJ3-8; after the matrix fix only the
  `_311..314` references remain consumed by the wheels.

## Validation

- Legacy 315 (Ubuntu 26.04, machine Paul): build, install, doc, tests
  green; writes and embeds `conda-list_Ubuntu26.04_315` (committed). The
  embedded reference now describes the actual build host.
- CI Linux lean: green on the branch push; the runner writes and
  installs `cloudComPy/doc/conda-list_Ubuntu24.04_312`.
- Docker 315 (image `cloudcompy315`, `CLOUDCOMPY_TAG=ci/j3a-scripts`):
  build, install, tests green; the Sphinx documentation is generated
  from the doc venv (C3 validated in the container) and
  `conda-list_Debian13_315` is embedded (C2 validated in the container).
- Windows: local `build.ps1 -All -PyMinor 12` green (after the fix
  below); writes and embeds `conda-list_Windows11_312` (committed); the
  ghost `build\` cleanup of Invoke-Package is exercised by the packaging.
- CI Windows cannot run on a branch with the current triggers
  (`build-check` is linux-only on `ci/**` and PRs; `build-binaries`
  linux+windows only on push master/tags): it validates at merge, fix in
  a separate commit if red.

## Problems found and fixed during the milestone

1. The removed `conda3` infix was also carrying the major `3` of the
   Python version (`conda312` = `conda3` + `12`): `build.ps1` and
   `ci_windows_lean.ps1` wrote `conda-list_Windows11_12` and the install
   failed with "file INSTALL cannot find ...conda-list_Windows11_312".
   Fixed in a separate commit (`conda-list_Windows11_3$PyMinor`). This
   is the inverse trap of the J1b `ebbd785` fix. Lesson: when renaming,
   decompose the meaning of every segment of the old name before
   replacing it.
2. The docker documentation told to run `docker build` from the
   `building` directory while the actual usage runs from the repository
   root: the page and the Dockerfile header now show the root command,
   plus a note to test an unmerged branch (`CLOUDCOMPY_TAG=ci/...` with
   the pushed short SHA in `CLONE_REFRESH`; the clone inside the image
   is taken from the remote, so the branch must be pushed).
3. `genCloudComPy_Conda_docker.sh` set executable on the branch (mode
   change, separate commit).

## Backlog (deferred)

- The CloudCompare version shown in the generated Sphinx documentation
  is stale: `sphinxDoc/conf.py.in` fills it from `@CLOUDCOMPARE_VERSION@`,
  passed only by the legacy script (hardcoded `2.14.beta`) and the Linux
  CI; the docker flow passes no value and the fork CMake sets no default.
  The source of truth should be the `cmVersion.h` of the pinned
  submodule. Candidate for J3c.

## Commits (all on `ci/j3a-scripts`)

| # | Subject |
|---|---------|
| 1 | conda-list : nommage unifie auto-detecte et menage des references mortes |
| 2 | docker : venv doc pour la generation Sphinx |
| 3 | build.ps1 : menage du dossier build fantome |
| 4 | genCloudComPy_Conda_Ubuntu.sh 15 OK, conda-list_Ubuntu26.04_315 |
| 5 | genCloudComPy_Conda_docker.sh executable |
| 6 | doc : commande docker depuis la racine du depot et branche de test |
| 7 | fix : prefixe 3 manquant dans conda-list_Windows11_3xx |
| 8 | .\build.ps1 -All -PyMinor 12 oK, building/conda-list_Windows11_312 |
| 9 | j3a milestone documentation (this document + README index row) |

(Exact commit hashes: see the PR.)

## Lessons and open items

- The conda-list references follow one scheme everywhere; the committed
  references were refreshed from the real builds of the milestone
  (`Ubuntu26.04_315`, `Windows11_312`).
- Open: CI Windows post-merge check; CloudCompare version in the doc
  (backlog above); J3b next (QSTEP activation in docker, cork and libigl
  in-image, frozen mac scripts deletion DJ3-6); J3c (upstream PRs, macOS
  delocation, manylinux tag, wheel matrix 3.11-3.14 DJ3-8, layout
  unification DJ3-5).
- Long-term memory: Vibe Knowledge topic "cloudcompy" (update at merge).
- Cahier des charges: canvas "j3-consolidation"; roadmap: canvas
  "cloudcompy-roadmap".
