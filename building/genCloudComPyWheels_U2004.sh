#!/bin/bash

action=$1
ifirst=$2
ilast=$3
pyversions=("3.11"    "3.12"    "3.13"    "3.14"    "3.15"  )
pyvers=(    "311"     "312"     "313"     "314"     "315"   )
pyminvers=( "11"      "12"      "13"      "14"      "15"    )
pyfullvers=("3.11.15" "3.12.13" "3.13.14" "3.14.6"  "3.15.2")
export genbase="${HOME}/projets/CloudComPy"
export CONDA_ROOT=${HOME}/miniconda3                                    # root directory of conda installation
export REPO_DIR=${genbase}/CloudComPy
export CLOUDCOMPY_VERSION="2.13.90"

# J4e: fail fast with an explicit message instead of continuing (the loop used
# to ignore failures and exit 0): any failing command aborts the script and
# prints its line number and the Python index being built.
set -eE
trap 'rc=$?; echo "Error: ${0##*/} failed at line $LINENO (python ${pyvers[$i]:-?}, rc=$rc)" 1>&2' ERR

genWheel() {

    #conda activate ${CONDA_ENV}
    export pyindex=$1
    export PYPATH="${genbase}/install/${pyfullvers[$pyindex]}"
    export PYTHON_VERSION=${pyversions[$pyindex]}
    export PYTVER=${pyvers[$pyindex]}
    export PYMINOR=${pyminvers[$pyindex]}
    export VENV_PYTHON="${genbase}/.venv${PYTVER}"

    export CONDA_ENV=CloudComPy3${PYMINOR}                              # conda environment name
    export CONDA_PATH=${CONDA_ROOT}/envs/${CONDA_ENV}                   # conda environment directory
    #export QT_PREFIX=${CONDA_PATH}/lib/qt6                              # prefix for qt (if qt plugins are needed, otherwise set to empty or remove from cmake options)
    export Qt6_DIR=${CONDA_PATH}/lib/cmake/Qt6                          # path to Qt6Config.cmake (if qt plugins are needed, otherwise set to empty or remove from cmake options)

    # creation environnement virtuel Python

    # -------------------------------------

    cd "${genbase}"
    rm -rf ${VENV_PYTHON}
    ${PYPATH}/bin/python${PYTHON_VERSION} -m venv ${VENV_PYTHON}

    # activation environnement virtuel Python
    # ---------------------------------------

    cd "${genbase}"
    source ${VENV_PYTHON}/bin/activate
    pip install --upgrade pip
    pip install numpy scipy requests psutil matplotlib numpy-quaternion pybind11 sphinx-rtd-theme patchelf
    
    export Boost_DIR=${CONDA_PATH}/lib/cmake/Boost-1.88.0
    export CGAL_DIR=${CONDA_PATH}/lib/cmake/CGAL
    export CMAKE_C_COMPILER=${CONDA_PATH}/bin/gcc
    export CMAKE_CXX_COMPILER=${CONDA_PATH}/bin/g++
    export CMAKE_PREFIX_PATH=${CONDA_PATH}
    export cork_rep=${genbase}/cork
    export CORK_INCLUDE_DIR=${cork_rep}/src
    export CORK_RELEASE_LIBRARY_FILE=${cork_rep}/lib/libcork.a
    export draco_rep=${CONDA_PATH}
    #export DRACO_INCLUDE_DIR=${draco_rep}/include
    export DRACO_LIBRARIES=${draco_rep}/lib/libdraco.a
    #export DRACO_LIB_DIR=${draco_rep}/lib
    #export EIGEN_INCLUDE_DIR=${CONDA_PATH}/include/eigen3
    export EIGEN_ROOT_DIR=${CONDA_PATH}/include/eigen3
    export fbxsdk_rep=${genbase}/fbxSdk
    export FBX_SDK_INCLUDE_DIR="${fbxsdk_rep}/include"
    export FBX_SDK_LIBRARY_FILE="${fbxsdk_rep}/lib/release/libfbxsdk.a"
    export FBX_XML2_LIBRARY_FILE=""
    export GDAL_INCLUDE_DIR="${CONDA_PATH}/include"
    export GDAL_LIBRARY="${CONDA_PATH}/lib/libgdal.so"
    export GMP_INCLUDE_DIR="${CONDA_PATH}/include"
    export GMP_LIBRARIES="${CONDA_PATH}/lib/libgmp.so"
    #export GMP_LIBRARIES_DIR="${CONDA_PATH}"
    export libigl_rep=${genbase}/libigl
    export LIBIGL_INCLUDE_DIR=${libigl_rep}/libigl/include
    export LIBIGL_RELEASE_LIBRARY_FILE=${libigl_rep}/install/lib/libigl.a
    export MPFR_INCLUDE_DIR="${CONDA_PATH}/include"
    export MPFR_LIBRARIES="${CONDA_PATH}/lib/libmpfr.so"
    #export MPFR_LIBRARIES_DIR="${CONDA_PATH}"
    export MPIR_INCLUDE_DIR="${CONDA_PATH}/include"
    export MPIR_RELEASE_LIBRARY_FILE="${CONDA_PATH}/lib/libgmp.so"
    export opencascade_rep=${CONDA_PATH}
    #export OPENCASCADE_DLL_DIR="${opencascade_rep}/lib"
    export OPENCASCADE_INC_DIR="${opencascade_rep}/include/opencascade"
    export OPENCASCADE_LIB_DIR="${opencascade_rep}/lib"
    export OPENCASCADE_TBB_DLL_DIR="${opencascade_rep}/lib"
    #export OpenMP_omp_LIBRARY="${CONDA_PATH}/lib/libomp.so"
    #export PYTHONAPI_TEST_DIRECTORY="CloudComPy/Data"
    #export PYTHONAPI_EXTDATA_DIRECTORY="CloudComPy/ExternalData"
    export PYMINOR=${PYMINOR}
    export PYTHON_PREFERED_VERSION=${PYTHON_VERSION}
    export PYTHONVENV_DIR=${VENV_PYTHON}
    export pybind11_DIR=${VENV_PYTHON}/lib/python${PYTHON_VERSION}/site-packages/pybind11/share/cmake/pybind11
    export TBB_DIR="${CONDA_PATH}/lib/cmake/TBB"
    export XercesC_INCLUDE_DIR=${CONDA_PATH}/include
    export XercesC_LIBRARY_DEBUG=${CONDA_PATH}/lib/libxerces-c.so
    export XercesC_LIBRARY_RELEASE=${CONDA_PATH}/lib/libxerces-c-3.3.so
    export XercesC_VERSION=3.3
    export ZLIB_INCLUDE_DIR="${CONDA_PATH}/include"
    export ZLIB_LIBRARY_RELEASE="${CONDA_PATH}/lib/libz.so"

    # construction SDist et wheel (dans l'environnement virtuel)
    # ----------------------------------------------------------

    cd "${HOME}/projets/CloudComPy/CloudComPy"
    cp -f Linux/pyproject.toml pyproject.toml
    pip install build scikit_build_core
    export SKBUILD_WHEEL_TAG=$(python -m scikit_build_core.builder.wheel_tag)
    python -m build
    #conda deactivate
}

repairWheel() {
    # construction du wheel manylinux (toujours dans l'environnement virtuel)
    # -----------------------------------------------------------------------
    #conda activate ${CONDA_ENV}
    export pyindex=$1
    export PYTVER=${pyvers[$pyindex]}
    export PYMINOR=${pyminvers[$pyindex]}
    export CONDA_ENV=CloudComPy3${PYMINOR}                              # conda environment name
    export CONDA_PATH=${CONDA_ROOT}/envs/${CONDA_ENV}                   # conda environment directory
    export VENV_PYTHON="${genbase}/.venv${PYTVER}"

    cd ${genbase}
    source ${VENV_PYTHON}/bin/activate
    cd "${HOME}/projets/CloudComPy"
    pip install auditwheel wheel

    # J4e: strip the unneeded symbols from our binaries before the repair.
    # The wheel is unpacked, stripped ("--strip-unneeded" keeps the dynamic
    # symbols) then repacked: "wheel pack" recomputes the RECORD hashes, and
    # auditwheel rewrites RECORD again after grafting the conda libraries.
    # At this stage the wheel contains only our build products (the conda
    # dependencies are grafted by the repair step afterwards).
    rm -rf work_strip
    mkdir -p work_strip
    python -m wheel unpack CloudComPy/dist/cloudcompy-${CLOUDCOMPY_VERSION}-cp${PYTVER}-cp${PYTVER}-linux_x86_64.whl -d work_strip
    find work_strip -type f \( -name "*.so" -o -name "CloudCompare" -o -name "ccViewer" \) -exec strip --strip-unneeded {} +
    python -m wheel pack work_strip/cloudcompy-${CLOUDCOMPY_VERSION} -d CloudComPy/dist
    rm -rf work_strip

    # J3c2, chantier C8 : construit avec le gcc conda, le wheel requiert des symboles
    # GLIBCXX_3.4.32/CXXABI_1.3.15 (libstdc++ GCC 13) et GCC_12.0.0 (libgcc_s) que les
    # policies manylinux inferieures ne couvrent pas : auditwheel le taggue manylinux_2_39,
    # refuse par pip sur les distributions glibc < 2.39, alors que le besoin glibc reel
    # est 2.28 (sysroot conda 2.28). Adaptation de la policy d auditwheel : libstdc++
    # et libgcc_s quittent la whitelist (elles sont donc embarquees dans le wheel,
    # comme les autres bibliotheques), et les versions de symboles GLIBCXX/CXXABI/GCC
    # sont etendues par union de toutes les policies. Le repair produit un wheel
    # autonome, taggue manylinux_2_28, installable et utilisable sur toute
    # distribution glibc >= 2.28.
    python - <<'PYEOF'
import json, pathlib, auditwheel.policy
pf = pathlib.Path(auditwheel.policy.__file__).parent / "manylinux-policy.json"
policies = json.loads(pf.read_text())
prefixes = ("GLIBCXX", "CXXABI", "GCC")
union = {}
for p in policies:
    for arch, nss in p.get("symbol_versions", {}).items():
        for ns in prefixes:
            union.setdefault(arch, {}).setdefault(ns, set()).update(nss.get(ns, []))
for p in policies:
    lw = p.get("lib_whitelist", [])
    for soname in ("libstdc++.so.6", "libgcc_s.so.1"):
        if soname in lw:
            lw.remove(soname)
    for arch, nss in p.get("symbol_versions", {}).items():
        for ns in prefixes:
            nss[ns] = sorted(union[arch][ns])
pf.write_text(json.dumps(policies, indent=2))
print("auditwheel policy: libstdc++/libgcc_s bundled, GLIBCXX/CXXABI/GCC extended")
PYEOF

    # AUDITWHEEL_LD_LIBRARY_PATH est consulte APRES le RUNPATH du wheel : les
    # bibliotheques deja embarquees dans le wheel restent prioritaires ; libstdc++
    # et libgcc_s sont resolvees dans l env conda (recentes, avec les symboles requis).
    AUDITWHEEL_LD_LIBRARY_PATH="${CONDA_PATH}/lib" \
    auditwheel repair CloudComPy/dist/cloudcompy-${CLOUDCOMPY_VERSION}-cp${PYTVER}-cp${PYTVER}-linux_x86_64.whl \
    --plat manylinux_2_28_x86_64 \
    --disable-isa-ext-check \
    --exclude 'libX*' \
    --exclude 'libxcb*' \
    --exclude 'libwayland*' \
    --exclude 'libEGL*' \
    --exclude 'libGL.so*' \
    --exclude 'libGLdispatch.so*' \
    --exclude 'libGLU.so*' \
    --exclude 'libGLX.so*' \
    --exclude 'libGLES.so*'

    # J4e: renommer les libstdc++/libgcc_s embarquees en SONAMEs prives.
    # Un SONAME deja charge par un autre paquet (ex: numpy importe avant
    # cloudComPy mappe le libstdc++ systeme, le premier charge gagne) casse
    # l import sur Ubuntu 20.04 (GLIBCXX_3.4.29 / GCC_12.0.0 non trouves).
    # Un SONAME prive resout toujours vers la copie embarquee. Valide le
    # 13/12/2026 sur cp311 (acceptance 64/64 apres fix).
    command -v patchelf >/dev/null 2>&1 || { echo "Error: patchelf not found"; exit 1; }
    WHEEL_OUT="wheelhouse/cloudcompy-${CLOUDCOMPY_VERSION}-cp${PYTVER}-cp${PYTVER}-manylinux_2_28_x86_64.whl"
    [ -f "$WHEEL_OUT" ] || { echo "Error: repaired wheel not found: $WHEEL_OUT"; exit 1; }
    rm -rf work_fixlibs && mkdir -p work_fixlibs work_fixlibs_out
    python -m wheel unpack "$WHEEL_OUT" -d work_fixlibs
    PKG="work_fixlibs/cloudcompy-${CLOUDCOMPY_VERSION}/cloudComPy"
    for lib in libstdc++.so.6 libgcc_s.so.1; do
        [ -f "$PKG/$lib" ] || continue
        mv "$PKG/$lib" "$PKG/$lib.ccp"
        patchelf --set-soname "$lib.ccp" "$PKG/$lib.ccp"
        find "$PKG" -type f \( -name "*.so*" -o -name CloudCompare -o -name ccViewer \) \
            -exec sh -c '
                lib="$1"; shift
                for f in "$@"; do
                    readelf -d "$f" 2>/dev/null | grep -q "$lib" || continue
                    patchelf --replace-needed "$lib" "$lib.ccp" "$f" || exit 1
                    echo "    patched: $f"
                done
            ' sh "$lib" {} +
    done
    python -m wheel pack "work_fixlibs/cloudcompy-${CLOUDCOMPY_VERSION}" -d work_fixlibs_out
    mv "work_fixlibs_out/cloudcompy-${CLOUDCOMPY_VERSION}-cp${PYTVER}-cp${PYTVER}-manylinux_2_28_x86_64.whl" "$WHEEL_OUT"
    rm -rf work_fixlibs work_fixlibs_out
    #conda deactivate
}

#. ${CONDA_ROOT}/etc/profile.d/conda.sh                                                 # required to have access to conda commands in a shell script
i=$ifirst
while [ $i -le $ilast ]; do
  echo "********************************************************************************"
  echo "*** $i ${pyvers[$i]} python${pyversions[$i]} "
  echo "********************************************************************************"
  if [ "$action" = "gen" ] ; then
    genWheel $i
  fi
  if [ "$action" = "repair" ] ; then
    repairWheel $i
  fi
  i=$((i+1))
done
