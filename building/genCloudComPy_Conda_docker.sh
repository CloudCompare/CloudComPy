#!/bin/bash

# Unified docker Linux64 build script (CloudComPy Conda binaries, non-PyPI),
# to be run INSIDE the docker container (/root, /opt/conda).
# It replaces genCloudComPy_Conda31x_docker.sh (milestone J2d).
#
# Usage: ./genCloudComPy_Conda_docker.sh PYMINOR
#   PYMINOR : 11 | 12 | 13 | 14 | 15     Python minor version (mandatory)
#
# The conda environment is always built from building/CloudComPy3xxQt6_Ubuntu.yml
# (created if missing, reused otherwise).

if [ $# -lt 1 ]; then
  echo "Usage: $0 PYMINOR(11..15)"
  exit 1
fi
export PYMINVER="$1"                                                                            # Python minor version
case ${PYMINVER} in
  11|12|13|14|15) ;;
  *) echo "Error: PYMINOR must be one of 11 12 13 14 15" ; exit 1 ;;
esac

export CLOUDCOMPY_SRC=/root/CloudComPy                                             # CloudComPy source directory
export CLOUDCOMPY_BUILD=/root/buildConda3${PYMINVER}                               # CloudComPy build directory
export CLOUDCOMPY_INSTDIR=/opt/installConda                                        # directory for CloudComPy installs
export CLOUDCOMPY_INSTNAME=CloudComPy3${PYMINVER}                                  # CloudComPy install directory name
export CLOUDCOMPY_INSTALL=${CLOUDCOMPY_INSTDIR}/${CLOUDCOMPY_INSTNAME}             # CloudComPy install directory
export CLOUDCOMPY_TARFILE=CloudComPy_Conda3${PYMINVER}_Linux64_"$(date +"%Y%m%d-%H%M")".tgz # CloudComPy Binary tarfile (will be in ${CLOUDCOMPY_INSTDIR}
export CONDA_ROOT=/opt/conda                                                       # root directory of conda installation
export CONDA_ENV=CloudComPy3${PYMINVER}                                           # conda environment name
export CONDA_PATH=${CONDA_ROOT}/envs/${CONDA_ENV}                                  # conda environment directory

# J3a: conda-list reference label, auto-detected from the container host
# (/etc/os-release), overridable via the environment; feeds the unified
# naming conda-list_${CONDA_LIST_LABEL}_3${PYMINOR} and -DCONDA_LIST_PREFIX.
. /etc/os-release
export CONDA_LIST_LABEL="${CONDA_LIST_LABEL:-${ID^}${VERSION_ID}}"
export NBTHREADS="$(grep -c processor /proc/cpuinfo)"                              # number of threads for parallel make
export PYBASE=${CONDA_PATH}                                                                         # python used to create the doc venv
export PYTHONVENV=/root/venv3${PYMINVER}doc                                                         # doc venv (used at install time by genSphinxDocConda.sh)
export CORK_REP=/root/cork                                                                           # cork sources, built inside the image (J3b)
export CORK_PIN=03d9b9ca9c3c                                                                          # pinned fork commit (prascle/cork, 4 fixes over upstream)
export LIBIGL_REP=/root/libigl                                                                       # libigl clone/build/install parent, in image (J3b)
export LIBIGL_TAG=v2.6.4                                                                             # pinned libigl release

. ${CONDA_ROOT}/etc/profile.d/conda.sh                                             # required to have access to conda commands in a shell script

error_exit()
{
  echo "*** Error $1"
  exit 1
}

# --- conda environment

conda_buildenv()
{
    echo "# --- build conda environment ---"
    conda install -y -n base mamba -c conda-forge
    conda activate ${CONDA_ENV}
    ret=$?
    if [ $ret != "0" ]; then
        conda activate && \
        mamba env create -y -n ${CONDA_ENV} -f ${CLOUDCOMPY_SRC}/building/CloudComPy3${PYMINVER}Qt6_Ubuntu.yml && \
        conda activate ${CONDA_ENV} || error_exit "conda environment ${CONDA_ENV} cannot be built"
    fi
}

# --- python venv for the Sphinx documentation (J3a): same package list as the
# legacy flow; used only by genSphinxDocConda.sh at install time (make install),
# NOT activated here (build and tests keep running on the conda environment).

python_buildenv()
{
    echo "# --- build doc venv ---"
    rm -rf ${PYTHONVENV}
    ${PYBASE}/bin/python3.${PYMINVER} -m venv ${PYTHONVENV}
    ${PYTHONVENV}/bin/python3 -m pip install --upgrade pip
    ${PYTHONVENV}/bin/pip install numpy scipy requests psutil matplotlib numpy-quaternion pybind11 sphinx-rtd-theme
}

# --- cork (J3b): built inside the image from Paul's fork of cork (qCork),
# pinned by commit: the fork carries 4 fixes on top of the upstream
# cloudcompare/cork a09d474b8fba (Windows VS2022/VS2026 builds, the Ubuntu
# 25.09 fix of the TopoCache debug print -- exactly the line that GCC 15's
# eager template-body checking rejects -- and a Makefile -march=x86-64 for
# manylinux-compatible code). The upstream Makefile hardcodes the clang
# toolchain, overridden on the make command line with the SYSTEM toolchain,
# by absolute path: the conda environment is active at this point, so a
# plain "cc"/"c++" would resolve to the conda gcc 15, while the system g++
# is the toolchain of the CloudComPy build itself (-DCMAKE_CXX_COMPILER=
# /usr/bin/c++), keeping the archive consistent. GMP comes from the conda
# environment (header gmpxx.h provided by the conda gmp package), injected
# through makeConstants, the include file expected by the Makefile. Only the
# static library target is built: the CLI tools would link gmpxx, which the
# image does not need.

cork_buildenv()
{
    echo "# --- build cork ---"
    conda activate ${CONDA_ENV} || error_exit "${CONDA_ENV} is not a conda environment"
    rm -rf ${CORK_REP}
    git clone --depth 1 https://github.com/prascle/cork.git ${CORK_REP} || error_exit "cork sources cannot be cloned"
    cd ${CORK_REP} || error_exit "access problem to ${CORK_REP}"
    case "$(git rev-parse HEAD)" in
        ${CORK_PIN}*) ;;
        *) error_exit "cork HEAD is not the pinned commit ${CORK_PIN}" ;;
    esac
    printf 'GMP_INC_DIR = %s/include\nGMP_LIB_DIR = %s/lib\n' "${CONDA_PATH}" "${CONDA_PATH}" > makeConstants
    make -j${NBTHREADS} CC=/usr/bin/cc CXX=/usr/bin/c++ lib/libcork.a || error_exit "cork static library cannot be built"
}

# --- libigl (J3b): the pinned release is built inside the image (qMeshBoolean).
# The plugin compiles mesh_boolean in header-only mode from the source headers
# (LIBIGL_INCLUDE_DIR), against the CGAL of the conda environment; the static
# core archive only satisfies its CMake panel (LIBIGL_RELEASE_LIBRARY_FILE).
# All optional modules are disabled to keep the image build light and the
# network footprint low (Eigen is fetched by the libigl recipe itself).
# The conda environment is active only to provide cmake; the compilation
# uses the system cc/c++ (explicit paths), same toolchain as CloudComPy.

libigl_buildenv()
{
    echo "# --- build libigl ---"
    conda activate ${CONDA_ENV} || error_exit "${CONDA_ENV} is not a conda environment"
    rm -rf ${LIBIGL_REP}
    mkdir -p ${LIBIGL_REP} || error_exit "access problem to ${LIBIGL_REP}"
    git clone --depth 1 --branch ${LIBIGL_TAG} https://github.com/libigl/libigl.git ${LIBIGL_REP}/libigl || error_exit "libigl sources cannot be cloned"
    cmake -S ${LIBIGL_REP}/libigl -B ${LIBIGL_REP}/build \
        -DCMAKE_BUILD_TYPE:STRING="Release" \
        -DCMAKE_C_COMPILER:FILEPATH=/usr/bin/cc \
        -DCMAKE_CXX_COMPILER:FILEPATH=/usr/bin/c++ \
        -DCMAKE_INSTALL_PREFIX:PATH="${LIBIGL_REP}/install" \
        -DLIBIGL_BUILD_TESTS:BOOL="0" \
        -DLIBIGL_BUILD_TUTORIALS:BOOL="0" \
        -DLIBIGL_USE_STATIC_LIBRARY:BOOL="1" \
        -DLIBIGL_INSTALL:BOOL="1" \
        -DLIBIGL_CYCODEBASE:BOOL="0" \
        -DLIBIGL_EMBREE:BOOL="0" \
        -DLIBIGL_GLFW:BOOL="0" \
        -DLIBIGL_IMGUI:BOOL="0" \
        -DLIBIGL_OPENGL:BOOL="0" \
        -DLIBIGL_PREDICATES:BOOL="0" \
        -DLIBIGL_SPECTRA:BOOL="0" \
        -DLIBIGL_STB:BOOL="0" \
        -DLIBIGL_XML:BOOL="0" \
        -DLIBIGL_COPYLEFT_CORE:BOOL="0" \
        -DLIBIGL_COPYLEFT_CGAL:BOOL="0" \
        -DLIBIGL_COPYLEFT_TETGEN:BOOL="0" \
        -DLIBIGL_RESTRICTED_MATLAB:BOOL="0" \
        -DLIBIGL_RESTRICTED_MOSEK:BOOL="0" \
        -DLIBIGL_RESTRICTED_TRIANGLE:BOOL="0" \
        || error_exit "libigl cannot be configured"
    cmake --build ${LIBIGL_REP}/build --parallel ${NBTHREADS} || error_exit "libigl cannot be built"
    cmake --install ${LIBIGL_REP}/build || error_exit "libigl cannot be installed"
}

# --- CloudComPy build

cloudcompy_setenv()
{
    echo "# --- set CloudComPy build environment ---"
    conda activate ${CONDA_ENV} || error_exit "${CONDA_ENV} is not a conda environment"
    conda list > ${CLOUDCOMPY_SRC}/building/conda-list_${CONDA_LIST_LABEL}_3${PYMINVER} || error_exit "access problem to ${CLOUDCOMPY_SRC}"
    echo ${CLOUDCOMPY_BUILD}
    echo ${CLOUDCOMPY_INSTALL}
    rm -rf ${CLOUDCOMPY_BUILD}
    rm -rf ${CLOUDCOMPY_INSTALL}
    mkdir -p ${CLOUDCOMPY_BUILD} && cd ${CLOUDCOMPY_BUILD} || error_exit "access problem to ${CLOUDCOMPY_BUILD}"
}

cloudcompy_configure()
{
    echo "# --- configure CloudComPy ---"
    # --- plugins with external dependencies: since J3b, cork and libigl are
    # built inside the image and Step uses the OpenCascade of the conda
    # environment, like the legacy flow; the only remaining disabled plugin is
    # FBX (SDK under a proprietary licence, not shippable in the image, DJ3-3).
    cmake --preset legacy-linux \
    -DCMAKE_PREFIX_PATH:PATH="${CONDA_PATH}" \
    -S"${CLOUDCOMPY_SRC}" \
    -B"${CLOUDCOMPY_BUILD}" \
    -G"Unix Makefiles" \
    -DCMAKE_CXX_COMPILER:FILEPATH=/usr/bin/c++ \
    -DCMAKE_C_COMPILER:FILEPATH=/usr/bin/cc \
    -DCMAKE_Fortran_COMPILER:FILEPATH=/usr/bin/gfortran \
    -DCMAKE_INSTALL_PREFIX:PATH="${CLOUDCOMPY_INSTALL}" \
    -DCONDA_PATH:PATH="${CONDA_PATH}" \
    -DCONDA_LIST_PREFIX:STRING="${CONDA_LIST_LABEL}" \
    -DCORK_INCLUDE_DIR:PATH="${CORK_REP}/src" \
    -DCORK_RELEASE_LIBRARY_FILE:FILEPATH="${CORK_REP}/lib/libcork.a" \
    -DDRACO_LIBRARIES:PATH="${CONDA_PATH}/lib/libdraco.a" \
    -DEIGEN_ROOT_DIR:PATH="${CONDA_PATH}/include/eigen3" \
    -DGDAL_INCLUDE_DIR:PATH="${CONDA_PATH}/include" \
    -DGDAL_LIBRARY:FILEPATH="${CONDA_PATH}/lib/libgdal.so" \
    -DGMP_INCLUDE_DIR:PATH="${CONDA_PATH}/include" \
    -DGMP_LIBRARIES:FILEPATH="${CONDA_PATH}/lib/libgmp.so" \
    -DLIBIGL_INCLUDE_DIR:PATH="${LIBIGL_REP}/libigl/include" \
    -DLIBIGL_RELEASE_LIBRARY_FILE:FILEPATH="${LIBIGL_REP}/install/lib/libigl.a" \
    -DMPFR_INCLUDE_DIR:PATH="${CONDA_PATH}/include" \
    -DMPFR_LIBRARIES:FILEPATH="${CONDA_PATH}/lib/libmpfr.so" \
    -DMPIR_INCLUDE_DIR:PATH="${CONDA_PATH}/include" \
    -DMPIR_RELEASE_LIBRARY_FILE:FILEPATH="${CONDA_PATH}/lib/libgmp.so" \
    -DOPENCASCADE_INC_DIR:PATH="${CONDA_PATH}/include/opencascade" \
    -DOPENCASCADE_LIB_DIR:PATH="${CONDA_PATH}/lib" \
    -DPLUGIN_IO_QFBX:BOOL="0" \
    -DPYTHON_PREFERED_VERSION:STRING="3.${PYMINVER}" \
    -DPYTHONVENV_DIR:PATH="${PYTHONVENV}" \
    -DXercesC_INCLUDE_DIR:PATH="${CONDA_PATH}/include" \
    -DXercesC_LIBRARY_DEBUG:FILEPATH="XercesC_LIBRARY_DEBUG-NOTFOUND" \
    -DXercesC_LIBRARY_RELEASE:FILEPATH="${CONDA_PATH}/lib/libxerces-c.so" \
    -DZLIB_INCLUDE_DIR:PATH="${CONDA_PATH}/include" \
    -DZLIB_LIBRARY_RELEASE:FILEPATH="${CONDA_PATH}/lib/libz.so"
}

cloudcompy_build()
{
    echo "# --- build and install CloudComPy ---"
    # headless Qt platform for the Sphinx autodoc at make install
    # (genSphinxDocConda.sh imports the installed module; offscreen is enough,
    # as proven by the CI smoke test; the ctest phase overrides with xcb).
    export QT_QPA_PLATFORM=offscreen
    cd ${CLOUDCOMPY_BUILD} && make -j${NBTHREADS} && make install
}

cloudcompy_tarfile()
{
    echo "# --- generate CloudComPy binaries tarfile ---"
    cd ${CLOUDCOMPY_INSTDIR} && rm -f ${CLOUDCOMPY_TARFILE} &&\
    tar cvzf ${CLOUDCOMPY_TARFILE} ${CLOUDCOMPY_INSTNAME}
}

cloudcompy_test()
{
    echo "# --- test CloudComPy ---"
    # tests under xvfb with the xcb platform: the PCV test needs a
    # software OpenGL context (GLX + swrast), which the offscreen
    # platform cannot provide in the container (milestone J2d).
    cd ${CLOUDCOMPY_INSTALL} && \
    . cloudComPy/envCloudComPy.sh activate && \
    rm -rf ~/CloudComPy/Data && \
    cd cloudComPy/doc/PythonAPI_test && \
    QT_QPA_PLATFORM=xcb xvfb-run -a -s "-screen 0 1280x1024x24" ctest --output-on-failure
}

conda_buildenv && \
python_buildenv && \
cork_buildenv && \
libigl_buildenv && \
cloudcompy_setenv && \
cloudcompy_configure && \
cloudcompy_build && \
cloudcompy_tarfile && \
cloudcompy_test
