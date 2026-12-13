#!/bin/bash

# Unified legacy Linux build script (CloudComPy Conda binaries),
# for all supported Python minor versions and target Ubuntu versions.
# It replaces genCloudComPy_Conda31x_Ubuntu20xx.sh (milestone J2d).
# Since J3c3 (DJ3c3-1), the script builds with BUILD_PYPI=1: the install tree
# and the tarfile follow the wheel layout (the cloudComPy module, CloudCompare
# and the documentation are installed under cloudComPy/, the same content as
# the PyPI wheel), see doc/BuildLinuxConda.md.
#
# Usage: ./genCloudComPy_Conda_Ubuntu.sh PYMINOR
#   PYMINOR : 11 | 12 | 13 | 14 | 15     Python minor version (mandatory)
#
# The conda environment is always built from building/CloudComPy3xxQt6_Ubuntu.yml
# (created if missing, reused otherwise).
# PYBASE (python used to create the doc/tests venv) defaults to the conda environment python;
# override it via an environment variable, e.g.:
#   PYBASE=${HOME}/projets/CloudComPy/install/3.12.13 ./genCloudComPy_Conda_Ubuntu.sh 12
#
# The conda-list traceability reference (building/conda-list_<label>_3xx) is
# named from the build host, auto-detected from /etc/os-release (e.g.
# conda-list_Ubuntu26.04_315); override the label via CONDA_LIST_LABEL.

if [ $# -lt 1 ]; then
  echo "Usage: $0 PYMINOR(11..15)"
  exit 1
fi
export PYMINVER="$1"                                                                            # Python minor version
case ${PYMINVER} in
  11|12|13|14|15) ;;
  *) echo "Error: PYMINOR must be one of 11 12 13 14 15" ; exit 1 ;;
esac
# J3a: conda-list reference label, auto-detected from the build host
# (/etc/os-release), overridable via the environment; feeds the unified
# naming conda-list_${CONDA_LIST_LABEL}_3${PYMINOR} and -DCONDA_LIST_PREFIX.
. /etc/os-release
export CONDA_LIST_LABEL="${CONDA_LIST_LABEL:-${ID^}${VERSION_ID}}"

export CLOUDCOMPY_SRC=${HOME}/projets/CloudComPy/CloudComPy                                    # CloudComPy source directory
export CLOUDCOMPY_BUILD=${HOME}/projets/CloudComPy/buildConda3${PYMINVER}                      # CloudComPy build directory
export CLOUDCOMPY_INSTDIR=${HOME}/projets/CloudComPy/installConda                              # directory for CloudComPy installs
export CLOUDCOMPY_INSTNAME=CloudComPy3${PYMINVER}                                              # CloudComPy install directory name
export CLOUDCOMPY_INSTALL=${CLOUDCOMPY_INSTDIR}/${CLOUDCOMPY_INSTNAME}                         # CloudComPy install directory
export CLOUDCOMPY_TARFILE=CloudComPy_Conda3${PYMINVER}_Linux64_"$(date +"%Y%m%d-%H%M")".tar.xz # CloudComPy Binary tarfile (will be in ${CLOUDCOMPY_INSTDIR}

if [ -d ${HOME}/anaconda3 ]; then
    export CONDA_ROOT=${HOME}/anaconda3                                                         # root directory of conda installation
else
    export CONDA_ROOT=${HOME}/miniconda3                                                        # root directory of conda installation
fi
export CONDA_ENV=CloudComPy3${PYMINVER}                                                        # conda environment name
export CONDA_PATH=${CONDA_ROOT}/envs/${CONDA_ENV}                                              # conda environment directory
export QT_PREFIX=${CONDA_PATH}/lib/qt6                                                         # prefix for qt (if qt plugins are needed, otherwise set to empty or remove from cmake options)
export PYBASE=${PYBASE:-${CONDA_PATH}}                                                         # Python used to build venv for doc and tests (overridable via environment)
export PYTHONVENV=${HOME}/projets/CloudComPy/.venv3${PYMINVER}doc                              # Python venv for documentation and tests

export CORK_REP=${HOME}/projets/CloudComPy/cork                                                # directory of cork (remove the plugin in cmake options if not needed)
export FBXSDK_REP=${HOME}/projets/CloudComPy/fbxSdk                                            # directory of fbx sdk (remove the plugin in cmake options if not needed)
export LIBIGL_REP=${HOME}/projets/CloudComPy/libigl                                            # directory of libigl (remove the plugin in cmake options if not needed)
export OPENCASCADE_REP=${CONDA_PATH}                                                          # directory of OpenCascade (remove the plugin Step in cmake options if not needed)
export CLOUDCOMPARE_VERSION="2.14.beta"                                                       # CloudCompare version for documentation sed for doc)
export NBTHREADS="$(grep -c processor /proc/cpuinfo)"                                          # number of threads for parallel make

. ${CONDA_ROOT}/etc/profile.d/conda.sh                                                        # required to have access to conda commands in a shell script

error_exit()
{
  echo "Error $1" 1>&2
  exit 1
}

# --- conda environment

conda_buildenv()
{
    echo "# --- build conda environment ---"
    conda install -y -n base mamba -c conda-forge
    conda update -y -n base -c defaults conda
    conda activate ${CONDA_ENV}
    ret=$?
    if [ $ret != "0" ]; then
        conda activate && \
        mamba env create -y -n CloudComPy3${PYMINVER} -f CloudComPy3${PYMINVER}Qt6_Ubuntu.yml && \
        conda activate ${CONDA_ENV} || error_exit "conda environment ${CONDA_ENV} cannot be built"
    fi
}

# --- python venv for documentation and tests

python_buildenv()
{
    rm -rf ${PYTHONVENV}
    ${PYBASE}/bin/python3.${PYMINVER} -m venv ${PYTHONVENV}
    source ${PYTHONVENV}/bin/activate
    python3 -m pip install --upgrade pip
    pip install numpy scipy requests psutil matplotlib numpy-quaternion pybind11 cmake sphinx-rtd-theme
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
    # J3c3 (DJ3c3-1): the legacy deliverable is the BUILD_PYPI tree (wheel
    # layout). Note: BUILD_PYPI=1 applies -march=x86-64 to the CloudComPy
    # sources (manylinux compatibility, same as the wheel builds).
    cmake --preset legacy-linux \
    -DBUILD_PYPI=1 \
    -DCMAKE_PREFIX_PATH:PATH="${CONDA_PATH}" \
    -DCMAKE_EXE_LINKER_FLAGS="-L${CONDA_PATH}/lib -l:libstdc++.so.6 -l:libgcc_s.so.1" \
    -DCMAKE_MODULE_LINKER_FLAGS="-L${CONDA_PATH}/lib" \
    -DCMAKE_SHARED_LINKER_FLAGS="-L${CONDA_PATH}/lib" \
    -S"${CLOUDCOMPY_SRC}" \
    -B"${CLOUDCOMPY_BUILD}" \
    -G"Unix Makefiles" \
    -DCLOUDCOMPARE_VERSION:STRING="${CLOUDCOMPARE_VERSION}" \
    -DCMAKE_CXX_COMPILER:FILEPATH=/usr/bin/c++ \
    -DCMAKE_C_COMPILER:FILEPATH=/usr/bin/cc \
    -DCMAKE_Fortran_COMPILER:FILEPATH=/usr/bin/gfortran \
    -DCMAKE_INSTALL_PREFIX:PATH="${CLOUDCOMPY_INSTALL}" \
    -DCONDA_ENV=${CONDA_ENV} \
    -DCONDA_PATH:PATH="${CONDA_PATH}" \
    -DCONDA_LIST_PREFIX:STRING="${CONDA_LIST_LABEL}" \
    -DCORK_INCLUDE_DIR:PATH="${CORK_REP}/src" \
    -DCORK_RELEASE_LIBRARY_FILE:FILEPATH="${CORK_REP}/lib/libcork.a" \
    -DDRACO_LIBRARIES:PATH="${CONDA_PATH}/lib/libdraco.a" \
    -DEIGEN_ROOT_DIR:PATH="${CONDA_PATH}/include/eigen3" \
    -DFBX_SDK_INCLUDE_DIR:PATH="${FBXSDK_REP}/include" \
    -DFBX_SDK_LIBRARY_FILE:FILEPATH="${FBXSDK_REP}/lib/release/libfbxsdk.a" \
    -DGDAL_INCLUDE_DIR:PATH="${CONDA_PATH}/include" \
    -DGDAL_LIBRARY:FILEPATH="${CONDA_PATH}/lib/libgdal.so" \
    -DGMP_INCLUDE_DIR:PATH="${CONDA_PATH}/include" \
    -DGMP_LIBRARIES:FILEPATH="${CONDA_PATH}/lib/libgmp.so" \
    -DLASZIP_INCLUDE_DIR:PATH="${CONDA_PATH}/include" \
    -DLASZIP_LIBRARY:FILEPATH="${CONDA_PATH}/lib/liblaszip.so" \
    -DLIBIGL_INCLUDE_DIR:PATH="${LIBIGL_REP}/libigl/include" \
    -DLIBIGL_RELEASE_LIBRARY_FILE:FILEPATH="${LIBIGL_REP}/install/lib/libigl.a" \
    -DMPFR_INCLUDE_DIR:PATH="${CONDA_PATH}/include" \
    -DMPFR_LIBRARIES:FILEPATH="${CONDA_PATH}/lib/libmpfr.so" \
    -DMPIR_INCLUDE_DIR:PATH="${CONDA_PATH}/include" \
    -DMPIR_RELEASE_LIBRARY_FILE:FILEPATH="${CONDA_PATH}/lib/libgmp.so" \
    -DOPENCASCADE_INC_DIR:PATH="${OPENCASCADE_REP}/include/opencascade" \
    -DOPENCASCADE_LIB_DIR:PATH="${OPENCASCADE_REP}/lib" \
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
    cd ${CLOUDCOMPY_BUILD} && make -j${NBTHREADS} && make install
}

cloudcompy_strip()
{
    echo "# --- strip local symbols from the installed binaries ---"
    # J4e: strip --strip-unneeded removes the symbols not needed for
    # relocation processing, the dynamic symbols are kept (no-op on the
    # conda libraries copied into the tree, already stripped). Applied to
    # the install tree before the tarfile: the delivered binaries are
    # smaller, the behavior is unchanged.
    cd ${CLOUDCOMPY_INSTALL} || error_exit "access problem to ${CLOUDCOMPY_INSTALL}"
    find . -type f \( -name "*.so*" -o -name "CloudCompare" -o -name "ccViewer" \) -exec strip --strip-unneeded {} + || error_exit "strip failed"
}

cloudcompy_tarfile()
{
    echo "# --- generate CloudComPy binaries tarfile ---"
    # J3c3: absolute cd (the CWD here is the build directory; the relative
    # ${CLOUDCOMPY_INSTNAME} failed since J2d and the __pycache__ cleanup
    # never ran before the tar).
    cd ${CLOUDCOMPY_INSTALL} && find . -type d -name __pycache__ -exec rm -rf {} \;
    cd ${CLOUDCOMPY_INSTDIR} && rm -f ${CLOUDCOMPY_TARFILE} &&\
    tar -I 'xz -9e' -cvf ${CLOUDCOMPY_TARFILE} ${CLOUDCOMPY_INSTNAME}
}

cloudcompy_test()
{
    echo "# --- test CloudComPy ---"
    source ${PYTHONVENV}/bin/activate
    cd ${CLOUDCOMPY_INSTALL} && \
    . cloudComPy/envCloudComPy.sh activate && \
    rm -rf ~/CloudComPy/Data && \
    cd cloudComPy/doc/PythonAPI_test && ctest
}

conda_buildenv || error_exit "conda_buildenv failed"
python_buildenv || error_exit "python_buildenv failed"
cloudcompy_setenv || error_exit "cloudcompy_setenv failed"
cloudcompy_configure || error_exit "cloudcompy_configure failed"
cloudcompy_build || error_exit "cloudcompy_build failed"
cloudcompy_strip || error_exit "cloudcompy_strip failed"
cloudcompy_tarfile || error_exit "cloudcompy_tarfile failed"
cloudcompy_test || error_exit "cloudcompy_test failed"
