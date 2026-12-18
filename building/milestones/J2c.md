# Milestone J2c: production preset families and consumption by all build scripts

Branch: `ci/j2c-presets` (from master `07b1ece`, i.e. post-PR #9), 28 Nov 2026.

## Scope

Resolve DJ4 as proposed at the end of J2b: implement the 6 `legacy-*`/`wheel-*`
preset families FROM the presets (single source of truth with the 3 `ci-*`
families), and wire the consumption of `cmake --preset` by every build entry
point: the 3 CI scripts (done in the first commits, validated by the green
runs of `ade65ef`/`477c2eb`), then all production entry points.

Milestone decisions (canvas "j2c-presets-consommation"):

- **DJc1**: single milestone J2c, one branch, one PR.
- **DJc2**: the 3 CI scripts consume the `ci-*` presets.
- **DJc3**: FULL scope prepared in J2c: 5 Ubuntu legacy scripts + 2 docker
  (`legacy-linux`), gen3xx macos (`wheel-macos`), `build.ps1`
  (`wheel-windows`), `genCloudComPyWheels_U2004.sh` + `Linux/pyproject.toml`
  (`wheel-linux` through scikit-build-core); targeted cleanup if a problem
  shows up.
- **DJc4**: offline zero-divergence validation of the prod families (harness
  comparing each preset against the exact -D panel of each script), then
  execution validation at Paul's next production builds.

## Preset structure (CMakePresets.json, commit 3)

- `prod-common` (hidden): `BUILD_REFERENCE_DOC=1`, `CMAKE_BUILD_TYPE=Release`
  (overridable: build.ps1 passes `$Configuration` on its command line, which
  wins over the preset by design).
- `prod-plugin-panel` (hidden): external-dependency plugins ON (QFBX, QCORK,
  QMESH_BOOLEAN, QRDB + FETCH/INSTALL_DEPENDENCY), same 3D mouse options as
  the CI panel (CCVIEWER/HID_DEBUG/3DxWARE=0, HIDAPI=1).
- `legacy-linux`: inherits both; `OPTION_BUILD_CCVIEWER=1` (upstream default,
  never passed by the Ubuntu/docker scripts: keeps the current behaviour of
  the family) and `OPTION_SUPPORT_3DMOUSE_WITH_HIDAPI=1` (Paul's trial,
  28/11/2026, to be confirmed at the next prod build; revert to false in the
  preset if the vendored hidapi fallback misbehaves). No generator, no
  binaryDir: the scripts keep `-S/-B/-G`.
- `wheel-linux`: `legacy-linux` + `BUILD_PYPI=1`, `BUILD_TESTING=false`
  (tests go through cibuildwheel), `PLUGIN_STANDARD_QVOXFALL=false` and
  `OPTION_BUILD_CCVIEWER=false` overrides (the pyproject passes it
  explicitly, unlike family P).
- `legacy-macos`: `CMAKE_OSX_DEPLOYMENT_TARGET=13.0`, `CMAKE_MACOSX_RPATH=ON`,
  `PLUGIN_IO_QRDB=false` (no RDB SDK on mac; gen3xx passes QRDB=0 with
  FETCH/INSTALL at 1, hence the override). INSTALL_PREREQUISITE_LIBRARIES
  left to the Apple default.
- `wheel-macos`: `legacy-macos` + `BUILD_PYPI=1`; the absolute
  `CMAKE_INSTALL_RPATH` stays script-side (machine path).
- `legacy-windows`: `/machine:x64 /FORCE:MULTIPLE` (historical LNK2005, never
  remove without an experiment), `INSTALL_PREREQUISITE_LIBRARIES=false` (D13).
- `wheel-windows`: `legacy-windows` + `BUILD_PYPI=1`.

`PLUGIN_PYTHON=false` stays in the base although it is declared nowhere in
the submodule (audit J2a 5.8): it belongs to a private CloudCompare plugin
that would conflict with CloudComPy; inert as a CMake cache variable.

## Consumption wiring

- `ci_linux_lean.sh` -> `cmake --preset ci-linux-lean`, `ci_windows_lean.ps1`
  -> `& cmake --preset ci-windows-lean @cmakeArgs`,
  `ci_macos_lean.zsh` -> `cmake --preset ci-macos-wheel`.
- 5 Ubuntu legacy scripts + 2 docker: `cmake --preset legacy-linux` with
  `-S/-B/-G` and the class B paths kept script-side; the 2 docker scripts
  keep 4 intentional command-line overrides (QFBX/QSTEP/QCORK/QMESH_BOOLEAN=0,
  no SDK in the docker image), command line wins over the preset.
- `genCloudComPy_Conda3xx_macos.zsh` -> `cmake --preset wheel-macos`
  (113 -> 49 -D; delocate/notarization chain untouched).
- `build.ps1` -> `cmake --preset wheel-windows @cmakeArgs`
  (96 -> 30 -D; `$Configuration` kept as a command-line override).
- `Linux/pyproject.toml`: `cmake.args = ["--preset=wheel-linux"]` in
  `[tool.scikit-build]`; 62 constants removed from `cmake.define`, the 41
  `{env=...}` machine-path defines stay; skbuild keeps managing the build
  dir (`build/{wheel_tag}`), compatible because `wheel-linux` has no
  binaryDir/generator. `genCloudComPyWheels_U2004.sh` is unchanged (it only
  exports the environment variables).

## Validation

- Offline harness, zero divergence: for each (family, script), every merged
  preset key must match the script panel value; preset additions beyond the
  panel must be the documented list. Results: wheel-macos 0 conflict,
  legacy-linux 0 conflict on the 5 Ubuntu scripts, wheel-windows 0 real
  conflict (linker flags identical, `$Configuration` override documented),
  wheel-linux 0 conflict.
- CI: first real `cmake --preset` executions in CI, runs of commits
  `ade65ef` and `477c2eb` (linux/windows by push, macos by dispatch) all
  GREEN.
- Production families P/B/G/K are NOT covered by CI (DJc4): validation at
  Paul's next production builds. Watch items: HIDAPI=1 trial on family P,
  docker overrides, scikit-build-core `--preset` handling on U2004
  (pip-installed cmake is recent, presets v6 need >= 3.25).
- Doc check: CMake >= 3.21 allows `-B` on the command line with `--preset`
  when the preset has no binaryDir.

## Commits (all on `ci/j2c-presets`)

| # | Subject | Content |
|---|---------|---------|
| 1 | temporary push trigger + ci-linux/ci-windows consumption | `ci/j2c-presets` in `on.push.branches` (removed in the final cleanup); `ci_linux_lean.sh` 8 -D left, `ci_windows_lean.ps1` 15 args left |
| 2 | ci-macos-wheel consumption | `ci_macos_lean.zsh` 423->361 lines, 38 -D left; guard message updated |
| 3 | the 6 prod families | `CMakePresets.json`: prod-common, prod-plugin-panel, legacy-linux, wheel-linux, legacy-macos, wheel-macos, legacy-windows, wheel-windows (audit 4.2/4.3/4.5) |
| 4 | legacy-linux consumption | 5 Ubuntu legacy + 2 docker scripts (56-57 -D removed each, 4 docker overrides kept) |
| 5 | wheel-macos consumption | `genCloudComPy_Conda3xx_macos.zsh` 291->227 lines, 64 -D removed |
| 6 | wheel-windows consumption | `build.ps1` 402->339 lines, 63 -D removed, `$Configuration` override |
| 7 | wheel-linux consumption | `Linux/pyproject.toml` via scikit-build-core, 62 constants removed |
| 8 | final cleanup | temporary push trigger removed, dispatch guard message made branch-agnostic |
| 9 | milestone doc | this document + `README.md` index update (separate commit, working method) |

(Exact commit hashes: see the PR.)

## Lessons and open items

- The offline harness caught two real design issues before any commit:
  upstream defaults of `OPTION_BUILD_CCVIEWER` (ON) and
  `OPTION_SUPPORT_3DMOUSE_WITH_HIDAPI` (OFF) differ from the plugin panels;
  the Ubuntu family never passed them, so the panel values would have
  silently changed the prod behaviour. Resolution: CCVIEWER=1 in
  legacy-linux (current behaviour), HIDAPI=1 as an explicit trial.
- scikit-build-core consumes presets through `cmake.args`; its own
  `-S/-B` on the command line is compatible with a preset without
  binaryDir (CMake >= 3.21). The docs warning about `cmake.args` only
  concerns defines, not presets.
- Long-term memory: Vibe Knowledge topic "cloudcompy" (update at merge).
- Living checklist: canvas "j2c-presets-consommation".
