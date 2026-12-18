## Build on Linux64, with Anaconda3 or miniconda3

The unified script [genCloudComPy_Conda_Ubuntu.sh](../building/genCloudComPy_Conda_Ubuntu.sh)
executes the following:

 - create the conda environment `CloudComPy3xx` if missing (create-if-missing,
   from [building/CloudComPy3xxQt6_Ubuntu.yml](../building/CloudComPy3xxQt6_Ubuntu.yml))
 - activate the environment
 - build and install CloudComPy (sources must be cloned from the
   [GitHub repository](https://github.com/prascle/CloudComPy) and up to date)
 - generate the binary tarfile
 - execute ctest
 - generate the Sphinx documentation (from the doc/tests venv created by the
   script; `sphinx-rtd-theme` is installed in the venv)

Usage (from the `building` directory):

```
./genCloudComPy_Conda_Ubuntu.sh PYMINOR
```

with `PYMINOR` in 11..15 (mandatory). The conda
environment is always built from the yml; `PYBASE` (python used to create the
doc/tests venv) defaults to the conda environment python and can be overridden
through the environment (see the script header).
The conda-list traceability reference is named from the build host,
auto-detected from `/etc/os-release` (e.g. `conda-list_Ubuntu26.04_315`),
overridable via `CONDA_LIST_LABEL`.

The install directory and the tarfile follow the previous conventions
(`installConda/CloudComPy3xx`, `CloudComPy_Conda3xx_Linux64_<date>.tar.xz`).

Since J3c3, the script builds with `BUILD_PYPI=1`: the install tree follows the
wheel layout (the `cloudComPy` Python module, CloudCompare and the documentation
are installed under `cloudComPy/`, the same content as the PyPI wheel, see
[UseLinuxCondaBinary.md](UseLinuxCondaBinary.md)); the environment helper is
`cloudComPy/envCloudComPy.sh`.

Validated on Ubuntu 26.04 (30/11/2026): Python 3.13 and 3.15, 61/61 tests
passed, documentation generated and installed. The installed documentation
carries the conda-list of the environment really used at build time.
