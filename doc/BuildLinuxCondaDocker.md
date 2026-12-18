## Build on Linux64, with Docker and Conda

The unified image build is defined by
[Dockerfile_CloudComPy3xx_build](../building/Dockerfile_CloudComPy3xx_build):
the repository is cloned INSIDE the image (default: HEAD of master, or the
branch/tag given by `CLOUDCOMPY_TAG`), then the conda environment is created
from the yml of that clone, and the unified script
[genCloudComPy_Conda_docker.sh](../building/genCloudComPy_Conda_docker.sh)
builds, installs, runs the tests (ctest) and generates the binary tarfile.
The conda-list traceability reference embedded in the install is named from
the container host, auto-detected from `/etc/os-release` (e.g.
`conda-list_Debian13_315`).
No build context files are needed (the build does not read the context);
run from the repository root:

```
docker build -f building/Dockerfile_CloudComPy3xx_build -t cloudcompy315 \
    --build-arg PYMINOR=15 --build-arg CLOUDCOMPY_TAG=master \
    --build-arg CLONE_REFRESH=$(git rev-parse --short HEAD) .
```

`CLONE_REFRESH` invalidates the cached clone layer when the branch has moved
on the remote: passing the short SHA of the pushed commit keeps the clone
always fresh (docker only looks at the command text, never at the remote).
To test an unmerged branch, pass it in `CLOUDCOMPY_TAG` (the clone inside the
image is taken from the remote, so the branch must be pushed), e.g.
`--build-arg CLOUDCOMPY_TAG=ci/j3a-scripts` with the short SHA of its pushed
commit in `CLONE_REFRESH`.
Use `--progress=plain` to see the full build, test and ctest logs (otherwise
the ctest summary is only available inside the image, in
`/opt/installConda/CloudComPy3xx/cloudComPy/doc/PythonAPI_test/Testing/Temporary/LastTest.log`).

The FBX plugin is the only optional plugin not available in this flow: the
FBX SDK is under a proprietary licence and cannot be shipped in the image, so
the plugin stays disabled in the unified script. Since J3b, the other plugins
with external dependencies are active like in the legacy flow: cork and
libigl (MeshBoolean) are built inside the image from pinned upstream sources,
and Step uses the OpenCascade of the conda environment. The remaining prod
plugins (RDB, Photoscan, Examples, Animation, PCL, PCV, Colorimetric,
JsonRPC, 3DMASC) are active as before.

The tests run under xvfb with a software OpenGL context (GLX + swrast), which
is required by the PCV/ShaderVis test. The Sphinx documentation is generated
at install time from a doc venv created in the image (same package list as
the legacy flow, `sphinx-rtd-theme` included), with a headless `offscreen`
Qt platform for the autodoc import.

The build fails if a test fails (ctest non-zero exit). To extract the binary
tarfile from the image:

```
docker run --rm -v $(pwd):/out cloudcompy315 bash -c \
    "cp /opt/installConda/CloudComPy_Conda315_Linux64_*.tgz /out/"
```

(adjust the tarfile name to the Python minor version). This binary can be
used in the same way as the linux binary available on the site
[simulation.openfields.fr](https://www.simulation.openfields.fr/index.php/cloudcompy-downloads).

**Remark**: files copied out of the container belong to root; change the
ownership on your host:

```
sudo chown -R `id -nu`:`id -ng` .
```

Validated with Python 3.15 on 30/11/2026: environment created from scratch
from the yml inside the container, 57 tests passed, 4 skipped (MeshBoolean,
Cork and two environment-dependent tests), 0 failed, image and tarfile OK.
