# Milestone J2d: unified Linux build scripts (legacy + docker)

Branch `ci/j2d-unif-scripts` (from master `9d102a0`), 29-30/11/2026.
Workflow jalons-incrementaux: one branch per milestone, decisions acted
before coding, fixes in separate commits, milestone doc in a separate
commit, PR merged by Paul.

## Scope

- One unified legacy script `building/genCloudComPy_Conda_Ubuntu.sh`
  (parameters: Python minor version, Ubuntu reference), replacing the 5
  per-version scripts.
- One unified docker script `building/genCloudComPy_Conda_docker.sh`
  (parameter: Python minor version), replacing the 2 per-version scripts.
- `building/genCondaEnvs_Ubuntu.sh` rewritten as a parameterized loop.
- New environment file `building/CloudComPy315Qt6_Ubuntu.yml` (Python 3.15).
- One unified `building/Dockerfile_CloudComPy3xx_build`, replacing
  `Dockerfile_CloudComPy310_build` and `Dockerfile_CloudComPy311_build`.
  Operations reordered: the repository is cloned INSIDE the image (default:
  HEAD of master, or the branch/tag given by `CLOUDCOMPY_TAG`) BEFORE the
  conda environment creation, so that the environment is created from the
  yml of that clone. The noplugin/sed machinery of the old Dockerfiles is
  gone; the unified script runs the tests itself (no execTests.sh).
- Close DJc4 (left open by J2c): the docker flow is validated in a
  container, with an environment created from scratch from the yml
  (from-scratch rule below).

## Decisions

- DJd1: Python minor versions covered: 3.11 to 3.15 (3.10 is EOL since
  october 2026, abandoned on Linux). The yml 315 was created in the
  milestone. AMENDMENT v2: the yml 315 diverges from the 314 on 6 lines
  (name, python, libboost=1.90, gdal>=3.12, matplotlib-base=3.11, mysql
  line removed): the 314 pins have no compatible cp315 builds. The exact
  pins of the 311-314 ymls are fragile against conda-forge rebuilds: the
  geos 3.15 migration (30/11/2026) broke `gdal=3.12 + pdal` in live probes
  while the same solve passed 35 minutes earlier.
- DJd2: the legacy script takes PYMINOR (11..15) and UBUNTU (2004|2604);
  UBUNTU only changes the generated conda-list reference file name.
  Compilers unified on /usr/bin, LASZIP -D generalized (were 2604-only),
  conda_buildenv made create-if-missing in the final chain (existing
  environments are reused).
- DJd3: the local LAStools/LASlib paths of the 310 script are abandoned
  (the yml covers laszip).
- DJd4: the 7 old scripts are deleted; `genCondaEnvs_Ubuntu.sh` is
  rewritten as a loop over the Python minor versions, writing the
  conda-list references itself.
- Docker minimal (decision Paul, 30/11): the docker plugin overrides
  (QFBX/QSTEP/QCORK/QMESH_BOOLEAN=0) are KEPT; the dead external paths of
  the old 311 panel are removed (the J2a guard checks every -D path,
  independently of the plugin flags). The docker binaries have no FBX,
  Cork, MeshBoolean, Step; QRDB, Photoscan, Examples, Animation, PCL,
  PCV, Colorimetric, JsonRPC, 3DMASC remain active (prod-plugin-panel).
  Full docker/legacy plugin parity is deferred to J3 (cork builds by
  Makefile, libigl is compilable in-image, the FBX SDK requires a COPY).
- CLONE_REFRESH: pass `--build-arg CLONE_REFRESH=$(git rev-parse --short
  HEAD)`; the cache key of the clone layer changes automatically with
  every push (rule hardened during J2d, initially planned for J3).
- From-scratch rule (Paul, 30/11): users recreate their environment from
  the yml, so any published binary must be validated by a from-scratch
  environment recreation at publication time. The docker flow applies
  this natively (mamba env create inside the container); integrate it in
  the pre-publication process.

## Validation

- Legacy, Python 3.13 then 3.15, on Ubuntu 26.04 (machine Paul): build,
  install, documentation and tests green. 315 figures: 61/61 tests
  passed (168.92 s), Sphinx doc generated AND installed, and for the
  first time the installed documentation (conda-list_Ubuntu20.04_315)
  describes the environment actually used at build time.
- Docker, Python 3.15, image `cloudcompy315` (30/11/2026): apt 30.7 s,
  clone 415.2 s (with submodules), build+install+bundle+tests 441.8 s,
  image export OK. ctest in the container: 57 passed, 4 skipped, 0
  failed. The 4 skips are understood and expected: 34 (MeshBoolean) and
  56 (Cork) are absent from the docker flow by decision; 50 needs an
  external e57 data file not present in the container; 58 needs the
  python `quaternion` package (in the doc venv, not in the yml). The
  binary tarfile is generated in the image and extracted with
  `docker run ... cp`.
- The Sphinx documentation is NOT generated in the docker flow (no doc
  venv in the image; genSphinxDoc silently skips). Known limitation, to
  revisit with the doc toolchain.
- DJc4 is closed: the docker flow runs the unified script on a
  from-scratch environment, in a container.

## Docker hardening (problems found and fixed during the milestone)

1. `FROM continuumio/miniconda3:master` was frozen since 07/2023 (apt
   broken, exit 100): use maintained tags (`miniconda3:latest`) or pin by
   digest. Lesson: the base image tags must be maintained.
2. The J2a guard (audit 8.4) checks the existence of ALL -D paths,
   independently of the plugin flags: the 8 dead -D and 4 dead exports
   were removed from the docker panel.
3. BuildKit caches the clone layer while the branch moves on the remote:
   CLONE_REFRESH prefix on the clone RUN; pass the pushed commit SHA.
   Note: a failed RUN is never cached, so a stale clone layer survives a
   failed build (a 16:53 build replayed a pre-push clone while its build
   step reran).
4. `@CONDA_PATH@` substitutions: the docker panel did not pass
   `-DCONDA_PATH`, so genLinuxBundle/getDependency were generated with
   empty conda paths: the dependency bundle failed on `/lib/qt6` and all
   the tests failed on import. The docker panel now passes CONDA_PATH,
   like the legacy panel.
5. `patchelf` was missing from the image (getDependency sets the
   `$ORIGIN` rpath of the bundled libraries with it).
6. getDependency.py.in launched patchelf with `subprocess.Popen` without
   wait (fire-and-forget): hundreds of concurrent patchelf processes
   rewrote their target files while the next ones loaded libstdc++/libgcc_s
   from the install directory (first in LD_LIBRARY_PATH), producing
   "file too short" errors and leaving some rpaths unpatched. Now
   `subprocess.run` (sequential, waited).
7. test032 (PCV) needs a software OpenGL context: the tests now run under
   `xvfb-run` with the xcb platform (packages xvfb xauth libgl1-mesa-dri
   libglx-mesa0, screen 24 bits), GLX + swrast via llvmpipe. The offscreen
   platform cannot provide a GL context in the container.
8. `ctest --output-on-failure` in the docker test phase, so that the
   build log shows the failing test output (it identified the PCV
   failure as a KeyError on a missing scalar field).

## Commits (all on `ci/j2d-unif-scripts`)

| # | Subject |
|---|---------|
| 1 | unification des scripts de build Linux legacy et docker |
| 2 | sphinx-rtd-theme dans le venv doc (script legacy) |
| 3 | matplotlib=3.11 (yml 315) |
| 4 | pins yml 315 : libboost 1.90, gdal >=3.12, matplotlib-base, mysql retire |
| 5 | conda-list_Ubuntu20.04_315 pour la doc installee |
| 6 | Dockerfile unifie pour le build docker, clone avant creation de l env |
| 7 | Dockerfile : image de base latest, le tag master est fige depuis 2023 |
| 8 | script docker : chemins de plugins externes retires, surcharges a 0 documentees |
| 9 | Dockerfile : arg CLONE_REFRESH pour forcer un clone frais apres un push |
| 10 | script docker : commentaire deplace hors de la chaine de continuation cmake |
| 11 | ajout conda path dans le script docker |
| 12 | Dockerfile : ajout de patchelf pour le bundle de dependances |
| 13 | Dockerfile : CLONE_REFRESH par SHA du commit pousse |
| 14 | getDependency : patchelf execute en sequence et attendu |
| 15 | script docker : ctest avec output-on-failure pour les logs d echec |
| 16 | script docker : tests sous xvfb avec OpenGL logiciel pour PCV |
| 17 | doc de jalon (this document + README index + preset description + user doc pages) |

(Exact commit hashes: see the PR.)

## Lessons and open items

- Exact pins in the ymls are fragile against conda-forge rebuilds (geos
  3.15 migration observed live on 30/11/2026). J3 candidate: freeze the
  repodata (conda-lock or dated channel snapshot) for the environment
  creations.
- conda-list conventions are incoherent (audit 30/11/2026): two naming
  schemes on Linux, committed Windows references that CMake does not
  consume, the docker flow writes no conda-list at all. J3 chore: align
  every flow on the consumed name (conda-list_Ubuntu20.04_3xx), refresh
  the reference from the environment actually used, delete the dead files.
- Upstream PR candidates: `computeShadeVIS` returns false silently (the
  python tests do not check the boolean; the docker failure surfaced as a
  confusing KeyError); the getDependency patchelf race (fixed here).
- The docker tarfile is tgz, the legacy tarfile is xz (kept as-is in this
  milestone).
- Next validations (Paul): update tests of the 3.11/3.13/3.14
  environments (recreation or env update), to measure the conda-forge
  drift on the existing ymls.
- J3: plugin parity docker/legacy (cork Makefile, libigl in-image, FBX
  SDK by COPY), delocation, upstream PRs, conda-list chore, doc venv in
  the docker flow.
- Long-term memory: Vibe Knowledge topic "cloudcompy" (update at merge).
- Living checklist + acted decisions: canvas "J2d - Unification des
  scripts de build Linux (legacy + docker)".
