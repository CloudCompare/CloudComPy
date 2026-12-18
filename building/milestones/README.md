# Milestone documents

Working documents of the incremental milestones (see jalons-incrementaux
workflow). Committed documents are versioned here; the in-progress audit
is not tracked by git until Paul commits it.

## Index

| File | Milestone | Status (01/12/2026) |
|------|-----------|---------------------|
| `J1b.md` | J1b - CI builds on 3 OS | done, merged (PR #7, merge commit `4a1d8f8`) |
| `J2a-audit.md` | J2a - audit of fork options + build flags | done, merged (PR #8, merge commit `638d587`) |
| `J2b.md` | J2b - guards, presets, dead flags, class C experiment | done, merged (PR #9, merge commit `07b1ece`) |
| `J2c.md` | J2c - prod preset families + consumption by all build scripts | done, merged |
| `J2d.md` | J2d - unified Linux build scripts (legacy + docker) | done, merged (PR #11) |
| `J3a.md` | J3a - conda-list naming, docker doc venv, build.ps1 hardening | done, merged (PR #12) |
| `J3b.md` | J3b - docker plugin parity (Cork, MeshBoolean, Step), frozen mac scripts removed | done, merged (PR #13) |
| `J3c1.md` | J3c1 - upstream candidates (PCV exceptions, extern template, OCCT 7.8+ DLLs, oneTBB) | done, merged (PR #14) |
| `J3c2.md` | J3c2 - wheels matrix 3.11-3.15, manylinux_2_28 (C8) | done, merged (PR #15) |
| `J3c3.md` | J3c3 - wheel layout everywhere, Windows import hang, bundle/doc decoupling, postInstall restructuration (C9) | done, PR #16 then direct pushes to master |
| `J3c4.md` | J3c4 - macOS delocation (C5): port attempted, historical flow restored, giflib + tarfile kept, silent steps fixed | done, direct commits on master |
| `J4a.md` | J4a - reliability of the existing tests (timeouts, memory, single-source test config, popups) | done, direct commits on master |
| `J4b.md` | J4b - coverage of the API and I/O formats (tests 062/063/064, fileFilter, apiCoverage table) | done, branch merged into master |
| `J4c.md` | J4c - test suite in CI on the 3 OS (extended smoke, ctest with exclusions, stages) | done, direct commits on master |

## J2b summary (as of 28/11/2026)

- Branch `ci/j2b-presets`: guards G1/G2/G4/G5/G6, PYMINOR derivation,
  dead flags removed from CI then production scripts, `CMakePresets.json`
  (3 ci-* families + 6 DJ5 placeholders), class C experiment concluded:
  class A pre-allocation removed from the CI scripts (13 linux,
  1 windows), DRACO_* kept as class B on windows/macos (LNK2019 lesson).
  macOS: experiment CANCELLED 28/11 (decision Paul): after the GMPXX
  breaks (dispatches #66/#70) the mpfr break (dispatch #71) confirmed
  that the delocate wheel chain is nondeterministic on basename
  collisions; an identical configure-time resolution does not prove a
  removal safe there. All 22 macos class A pre-allocations restored to
  the reference values (zero class A removals on macos).
- DJ4 resolution proposed in `J2b.md`: scripts do not consume the presets
  in J2b; J2c implements legacy-*/wheel-* FROM the presets and wires
  consumption (incl. scikit-build-core for the Linux wheel family).
- Production-script removals are NOT covered by CI: validation at Paul's
  next production builds (incl. FBX XML2/ZLIB verdict).
- Living checklist + acted decisions: canvas "j2-audit-presets".
- Long-term memory of the project: Vibe Knowledge topic "cloudcompy".
- Do NOT commit `J2a-fork-vs-base.diff` (raw working diff, repo root).

## J2c summary (as of 28/11/2026)

- Branch `ci/j2c-presets`: the 6 `legacy-*`/`wheel-*` preset families
  implemented in `CMakePresets.json` (prod-common, prod-plugin-panel + 6
  visible families), then consumed by ALL build entry points: the 3 CI
  scripts (`ci-*` presets, first real `cmake --preset` in CI, runs green),
  5 Ubuntu legacy + 2 docker scripts (`legacy-linux`), gen3xx macos
  (`wheel-macos`), `build.ps1` (`wheel-windows`),
  `Linux/pyproject.toml` (`wheel-linux` through scikit-build-core
  `cmake.args`).
- Offline zero-divergence harness before each wiring commit; two real
  upstream-default traps caught (CCVIEWER/HIDAPI, see `J2c.md`).
- Known intentional divergences, documented: docker plugin overrides
  (QFBX/QSTEP/QCORK/QMESH_BOOLEAN=0), `$Configuration` in build.ps1,
  HIDAPI=1 trial on family P.
- Production families are NOT covered by CI: validation at Paul's next
  production builds (DJc4).
- Living checklist + acted decisions: canvas "j2c-presets-consommation".
- Long-term memory of the project: Vibe Knowledge topic "cloudcompy".

## J2d summary (as of 30/11/2026)

- Branch `ci/j2d-unif-scripts`: the 7 per-version Linux scripts are replaced
  by two unified parameterized scripts (legacy:
  `genCloudComPy_Conda_Ubuntu.sh`, PYMINOR + UBUNTU; docker:
  `genCloudComPy_Conda_docker.sh`, PYMINOR), plus a rewritten
  `genCondaEnvs_Ubuntu.sh` loop and the yml 315 (amendment DJd1 v2: 6
  divergent lines from the 314, cp315 build availability).
- One unified Dockerfile: repository cloned INSIDE the image before the
  environment creation (from the yml of that clone), noplugin/sed machinery
  removed, tests run by the script itself, `ARG CLONE_REFRESH` invalidated by
  the pushed commit SHA.
- Validation: legacy 315 (61/61 tests, documentation generated and
  installed, first build whose installed conda-list documents the real
  environment) and docker 315 (from-scratch environment in the container,
  57 passed / 4 skipped / 0 failed, tarfile in the image) -> DJc4 closed.
- Docker minimal: QFBX/QSTEP/QCORK/QMESH_BOOLEAN=0 overrides kept, dead
  paths removed (J2a guard), full plugin parity deferred to J3.
- From-scratch rule: a published binary must be validated by a from-scratch
  environment recreation at publication time (the docker flow applies it
  natively).
- Known limitations (docker): no Sphinx documentation in the container
  (no doc venv), 4 environment-dependent test skips documented in `J2d.md`.
- Living checklist + acted decisions: canvas "J2d - Unification des scripts
  de build Linux".
- Long-term memory of the project: Vibe Knowledge topic "cloudcompy".
