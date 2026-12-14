#!/bin/bash
##########################################################################
#                                                                        #
#                              CloudComPy                                #
#                                                                        #
#  This program is free software; you can redistribute it and/or modify  #
#  it under the terms of the GNU General Public License as published by  #
#  the Free Software Foundation; either version 3 of the License, or     #
#  any later version.                                                    #
#                                                                        #
#  This program is distributed in the hope that it will be useful,       #
#  but WITHOUT ANY WARRANTY; without even the implied warranty of        #
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the         #
#  GNU General Public License for more details.                          #
#                                                                        #
#  You should have received a copy of the GNU General Public License     #
#  along with this program. If not, see <https://www.gnu.org/licenses/>. #
#                                                                        #
#          Copyright 2020-2026 Paul RASCLE www.openfields.fr             #
#                                                                        #
##########################################################################

# J1a - build "leger" CloudComPy pour CI GitHub Actions (Linux, Conda 3.12)
#
# Differences avec le build de production (genCloudComPy_Conda3xx_Ubuntu2004.sh):
#  - pas de dependances externes non-Conda (cork, FBX SDK, libigl, RDB SDK):
#    les plugins qui les exigent sont desactives
#  - PYTHONAPI_TRACES=ON obligatoire: le main.cpp de CloudCompare patche appelle
#    ccLogTrace::settrace() sans garde #ifdef (declared seulement si _PYTHONAPI_DEBUG_)
#  - pas de generation de documentation
#  - smoke test etendu (j4c-01) puis suite ctest sur l arbre installe (j4c-03)
#
# Variables d'environnement (optionnelles):
#  CLOUDCOMPARE_VERSION : version CloudCompare pour la doc, defaut "2.14.0"
#  CONDA_ENV_NAME       : nom de l'environnement Conda, defaut "CloudComPy312"
#  CLOUDCOMPY_CI_ASAN   : "1" = build et run sous AddressSanitizer (diagnostic
#                        j4c-05, segfault test035 Windows : le heap glibc
#                        tolere un debordement que le heap MSVC sanctionne ;
#                        ASan doit nommer la ligne fautive meme sous Linux).
#                        Off par defaut. Inert si != "1".
#  CLOUDCOMPY_CI_CTEST_FILTER : filtre ctest -R (ex. PYCC_test035) pour la
#                        suite ; vide = suite complete.
#  CLOUDCOMPY_CI_UBSAN  : "1" = ajoute -fsanitize=undefined au build (complement
#                        du diagnostic test035 : UB invisible d ASan, casts
#                        float hors bornes, overflow signe... ; rapports non
#                        fatals, piles via UBSAN_OPTIONS). Combinable avec
#                        CLOUDCOMPY_CI_ASAN. Off par defaut. Inert si != "1".
#
# Usage (j4c-04) :
#  ci_linux_lean.sh [build|smoke|tests|all]   (defaut : all)
#  Les workflows appellent chaque etage dans une step separee ; chaque etage
#  est autonome (shell frais par step : l activation conda est faite par le
#  workflow, l activation envCloudComPy est refaite par smoke et tests).

set -e

CLOUDCOMPARE_VERSION="${CLOUDCOMPARE_VERSION:-2.14.0}"
CONDA_ENV_NAME="${CONDA_ENV_NAME:-CloudComPy312}"
PYMINOR="${PYMINOR:-12}"
CLOUDCOMPY_CI_ASAN="${CLOUDCOMPY_CI_ASAN:-0}"
CLOUDCOMPY_CI_UBSAN="${CLOUDCOMPY_CI_UBSAN:-0}"
CLOUDCOMPY_CI_CTEST_FILTER="${CLOUDCOMPY_CI_CTEST_FILTER:-}"
STAGE="${1:-all}"
case "${STAGE}" in
    build|smoke|tests|all) ;;
    *) echo "usage : $0 [build|smoke|tests|all]" ; exit 2 ;;
esac

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="${ROOT}/build-ci"
INSTALL="${ROOT}/install-ci"
CONDA_PATH="${CONDA_PREFIX}"

# J3a: conda-list reference label, auto-detected from the runner
# (/etc/os-release), overridable via the environment.
. /etc/os-release
CONDA_LIST_LABEL="${CONDA_LIST_LABEL:-${ID^}${VERSION_ID}}"

echo "# --- J1a build leger CloudComPy (CI Linux, etage : ${STAGE}) ---"
echo "sources : ${ROOT}"
echo "build   : ${BUILD}"
echo "install : ${INSTALL}"
echo "conda   : ${CONDA_PATH} (${CONDA_ENV_NAME})"

run_build() { [ "${STAGE}" = "build" ] || [ "${STAGE}" = "all" ]; }
run_smoke() { [ "${STAGE}" = "smoke" ] || [ "${STAGE}" = "all" ]; }
run_tests() { [ "${STAGE}" = "tests" ] || [ "${STAGE}" = "all" ]; }

# activation de l arbre installe pour smoke et tests (idempotente : garde
# CLOUDCOMPY_ENV_ACTIVATED dans envCloudComPy.sh)
activate_install() {
    cd "${INSTALL}"
    chmod +x cloudComPy/envCloudComPy.sh
    . cloudComPy/envCloudComPy.sh activate
    export QT_QPA_PLATFORM=offscreen
    export CLOUDCOMPY_TEST_HEADLESS=1
    # j4c-05 : ASan seulement si demande. Le runtime libasan du paquet conda
    # libsanitizer est precharge : python n est pas instrumente, les
    # intercepteurs process-wide attrapent les acces hors bornes du code
    # instrumente. detect_leaks=0 : on cherche les debordements, pas les
    # fuites (du bruit ici).
    # detect_odr_violation=0 : les globales dupliquees entre libQCC_IO_LIB et
    # libQCC_DB_LIB (ex. _isTrace de ccLog.cpp) sont fusionnees par l editeur
    # dynamique en mode normal ; ASan les instrumente par DSO et signale un
    # faux positif d odr-violation qui fait avorter le smoke test.
    if [ "${CLOUDCOMPY_CI_ASAN}" = "1" ]; then
        export LD_PRELOAD="${CONDA_PREFIX}/lib/libasan.so"
        export ASAN_OPTIONS="detect_leaks=0:detect_odr_violation=0:symbolize=1"
    fi
    # j4c-06 : UBSan (CLOUDCOMPY_CI_UBSAN=1), runtime lie automatiquement par
    # gcc aux bibliotheques instrumentees (pas de LD_PRELOAD) ; les rapports
    # sont non fatals (defaut gcc), la pile les rend exploitables.
    if [ "${CLOUDCOMPY_CI_UBSAN}" = "1" ]; then
        export UBSAN_OPTIONS="print_stacktrace=1"
    fi
}

if run_build; then

# maj de la liste conda-list depuis l'environnement reellement utilise au build,
# pour les diagnostics cote utilisateur (comportement de la procedure de production)
micromamba list > "${ROOT}/building/conda-list_${CONDA_LIST_LABEL}_3${PYMINOR}"

rm -rf "${BUILD}" "${INSTALL}"
mkdir -p "${BUILD}"

# EXPERIENCE CLASSE C (audit J2a 8.4), TERMINEE le 27/11/2026 : les pre-allocations
# classe A (GDAL, GMP, LASZIP, MPFR, XercesC, ZLIB) ont ete retirees apres
# comparaison des chemins resolus entre runs reference et classe C (identiques).
# CORRECTION J4C (08/12, echec test020 du premier run CI) : DRACO revient en
# classe B. L hypothese initiale (le paquet conda linux draco resout meme la
# lib) etait fausse : le draco-config.cmake de conda-forge, meme contenu sur
# les 3 OS, n expose que des cibles importees (draco::draco), jamais la
# variable DRACO_LIBRARIES attendue par qDracoIO/CMakeLists.txt. Sans elle, le
# plugin compile mais ne lie rien : le chargement dlopen echoue (undefined
# symbol _ZTVN5draco10PointCloudE), meme famille de cause que le LNK2019
# Windows du run #65. Liaison statique libdraco.a, comme ci_macos_lean.zsh et
# la procedure wheels genCloudComPyWheels_U2004.sh : plugin autonome, pas de
# rpath runtime.
# Restent en classe B : EIGEN_ROOT_DIR (custom), OPENCASCADE_INC/LIB_DIR (qStepCAD),
# CONDA_ENV/CONDA_PATH (templates fork), PYTHONVENV_DIR, DRACO_LIBRARIES.
# CMAKE_PREFIX_PATH est fourni par l activation de l environnement conda,
# find_package resout le reste.

echo "# --- configuration CMake ---"
# j4c-05 : drapeaux sanitizers optionnels (CLOUDCOMPY_CI_ASAN,
# CLOUDCOMPY_CI_UBSAN, combinables). Le preset ci-common ne definit pas
# CMAKE_C_FLAGS/CMAKE_CXX_FLAGS : pas de risque d ecrasement,
# CMAKE_BUILD_TYPE=Release reste porte par le preset.
# UBSan (-fsanitize=undefined) : complement du diagnostic test035, il attrape
# l UB amont (cast float hors bornes, overflow signe...) qu ASan ne voit pas ;
# les rapports gcc sont non fatals, UBSAN_OPTIONS les accompagne d une pile.
SANITIZERS=""
if [ "${CLOUDCOMPY_CI_ASAN}" = "1" ]; then
    SANITIZERS="${SANITIZERS:+${SANITIZERS},}address"
fi
if [ "${CLOUDCOMPY_CI_UBSAN}" = "1" ]; then
    SANITIZERS="${SANITIZERS:+${SANITIZERS},}undefined"
fi
ASAN_CONFIG_FLAGS=()
if [ -n "${SANITIZERS}" ]; then
    ASAN_CONFIG_FLAGS=(
        -DCMAKE_C_FLAGS:STRING="-fsanitize=${SANITIZERS} -fno-omit-frame-pointer -g"
        -DCMAKE_CXX_FLAGS:STRING="-fsanitize=${SANITIZERS} -fno-omit-frame-pointer -g"
    )
fi
# J2c : le panneau constant des drapeaux est consomme via le preset
# ci-linux-lean (CMakePresets.json, source unique, resolution DJ4) ; le
# script ne passe plus que les chemins machine et la classe B.
cmake --preset ci-linux-lean \
    "${ASAN_CONFIG_FLAGS[@]}" \
    -DCLOUDCOMPARE_VERSION:STRING="${CLOUDCOMPARE_VERSION}" \
    -DCMAKE_INSTALL_PREFIX:PATH="${INSTALL}" \
    -DCONDA_ENV:STRING="${CONDA_ENV_NAME}" \
    -DCONDA_PATH:PATH="${CONDA_PATH}" \
    -DCONDA_LIST_PREFIX:STRING="${CONDA_LIST_LABEL}" \
    -DDRACO_LIBRARIES:PATH="${CONDA_PATH}/lib/libdraco.a" \
    -DEIGEN_ROOT_DIR:PATH="${CONDA_PATH}/include/eigen3" \
    -DOPENCASCADE_INC_DIR:PATH="${CONDA_PATH}/include/opencascade" \
    -DOPENCASCADE_LIB_DIR:PATH="${CONDA_PATH}/lib" \
    -DPYTHONVENV_DIR:PATH="${CONDA_PATH}"

echo "# --- compilation (make parallele) ---"
NBTHREADS="$(nproc)"
make -C "${BUILD}" -j"${NBTHREADS}"

echo "# --- installation ---"
make -C "${BUILD}" install

fi # run_build

if run_smoke; then

echo "# --- smoke test: cloudComPy etendu (import + nuage ~100k points) ---"
activate_install
# J4c-01 : smoke etendu, script UNIQUE building/smoke_cloud_test.py partage
# avec Windows et macOS (acte DJ4c-1) : import + synthese autonome d un
# nuage ~100000 points, import, normales, export/re-import .bin.
# CLOUDCOMPY_TEST_HEADLESS=1 : variable dediee aux skips viewer test051/057
# (DJ4c-3) ; sans effet sur le smoke, prepare le run ctest de j4c-03.
python3 "${ROOT}/building/smoke_cloud_test.py" "${BUILD}"

fi # run_smoke

if run_tests; then

echo "# --- j4c-03 : suite de tests ctest sur l arbre installe ---"
# Scripts, gendata et DartTestfile installes par j4a-02 dans
# cloudComPy/doc/PythonAPI_test : le ctest CI consomme la meme source que
# la validation locale (DJ4c-2 : ctest avec exclusions, pas d orchestrateur
# parallele, DJ4-5 ecarte). Environnement reactive : envCloudComPy actif
# (PYTHONPATH=$INSTALL), QT_QPA_PLATFORM=offscreen,
# CLOUDCOMPY_TEST_HEADLESS=1 : test051/test057 skippent proprement (viewer
# hors CI, DJ4c-3), Cork/MeshBoolean absents du panel lean -> test034/056
# skippent par le meme mecanisme (voulu, matrice j4b-01).
activate_install
TESTDIR="${INSTALL}/cloudComPy/doc/PythonAPI_test"
# DartConfiguration.tcl : TimeOut global 40 s, correct localement, trop
# serre pour des runners charges -> 900 s. Le TIMEOUT individuel pose par
# j4a-02 (test061 : 80 s) reste prioritaire sur le TimeOut global.
sed -i 's/^TimeOut: 40/TimeOut: 900/' "${TESTDIR}/DartConfiguration.tcl"
# ctest ne lit que CTestTestfile.cmake : sur Unix le testfile installe
# s appelle DartTestfile.txt (compat Dart historique ; le renommage
# CTestTestfile.cmake est reserve a WIN32 dans tests/CMakeLists.txt).
cp "${TESTDIR}/DartTestfile.txt" "${TESTDIR}/CTestTestfile.cmake"
# les commandes du testfile sont relatives ("execTest.sh") : ctest les
# resout par PATH, pas par le repertoire de travail.
cd "${TESTDIR}"
export PATH="${TESTDIR}:${PATH}"
# j4c-05 : filtre optionnel (CLOUDCOMPY_CI_CTEST_FILTER) pour cibler un test
# dans les runs de diagnostic (ex. PYCC_test035) ; les exclusions restent
# appliquees (intersection -R puis -E).
CTEST_EXTRA_FLAGS=()
if [ -n "${CLOUDCOMPY_CI_CTEST_FILTER}" ]; then
    CTEST_EXTRA_FLAGS=(-R "${CLOUDCOMPY_CI_CTEST_FILTER}")
fi
ctest "${CTEST_EXTRA_FLAGS[@]}" -E "PYCC_test051|PYCC_test057" --output-on-failure

fi # run_tests

echo "# --- J1a: build leger termine avec succes (etage : ${STAGE}) ---"
