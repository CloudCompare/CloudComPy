#!/bin/zsh
# accept_macos.zsh - Acceptance d un livrable CloudComPy sous macOS (wheel ou legacy)
# Sequence encodee (lecon j4d-17) : venv vierge, deps Python, environnement legacy,
# import cloudComPy + rapport des plugins, suite ctest, verdict PASS/FAIL et log date.
#
# Usage :
#   zsh building/acceptance/accept_macos.zsh wheel  /chemin/du/cloudcompy-*.whl [mineur] [noviewer]
#   zsh building/acceptance/accept_macos.zsh legacy /dossier/du/legacy             [mineur] [noviewer]
#
#   - legacy  : dossier qui contient envCloudComPyMacOS.zsh (ou envCloudComPy.sh)
#   - mineur  : version mineure de Python, 12 par defaut
#   - noviewer: exclut PYCC_test051|PYCC_test057 (mode sans ecran, comme la CI)
#
# Prerequis : python3.<mineur> sur le PATH, sinon repli sur ~/projets/CloudComPy/install
# (Pythons python.org ranges par 3.<mineur>.<patch>) ; ctest sur le PATH.
# Verifications manuelles hors script : GUI, doc (cc.launchDoc), dialogues parasites.

set -eu
set -o pipefail

MODE="${1:?usage : accept_macos.zsh wheel|legacy chemin [mineur] [noviewer]}"
ARTIFACT="${2:?chemin du livrable manquant}"
PYMINOR="${3:-12}"
EXTRA="${4:-}"

# resolution de l interpreteur : PATH d abord, sinon installs python.org
# rangees dans ~/projets/CloudComPy/install/3.<mineur>.<patch> (hors PATH) ;
# glob (Nn) = vide si aucune, tri numerique des patchs → le dernier gagne
PY="$(command -v "python3.${PYMINOR}" || true)"
if [ -z "$PY" ]; then
    for _d in "$HOME"/projets/CloudComPy/install/3."${PYMINOR}".*(Nn); do
        if [ -x "$_d/bin/python3.${PYMINOR}" ]; then PY="$_d/bin/python3.${PYMINOR}"; fi
    done
fi
[ -n "$PY" ] || { echo "python3.${PYMINOR} introuvable (PATH ni ~/projets/CloudComPy/install)" >&2; exit 1; }
command -v ctest >/dev/null 2>&1 || { echo "ctest introuvable sur le PATH (CMake requis)" >&2; exit 1; }

WORK="$(pwd)/accept_work"
LOGDIR="$WORK/logs"
mkdir -p "$LOGDIR"
STAMP="$(date +%Y%m%d_%H%M%S)"
VENV_DIR="$WORK/venv3${PYMINOR}${MODE}"
# log PENDING pendant le run, renomme au verdict (date en prefix pour le tri par nom)
LOG="$LOGDIR/${STAMP}_PENDING_accept_macos_${MODE}_${PYMINOR}.log"

log() { printf '%s %s\n' "$(date +%H:%M:%S)" "$*" | tee -a "$LOG"; }

log "interpreteur : $PY"
log "creation du venv vierge : $VENV_DIR"
rm -rf "$VENV_DIR"
"$PY" -m venv "$VENV_DIR"
VENV_PY="$VENV_DIR/bin/python"

if [ "$MODE" = "wheel" ]; then
    [ -f "$ARTIFACT" ] || { log "wheel introuvable : $ARTIFACT"; exit 1; }
    log "pip install du wheel (+ dependances automatiques) : $ARTIFACT"
    "$VENV_PY" -m pip install --quiet "$ARTIFACT" 2>&1 | tee -a "$LOG"
    # matplotlib : dependance de test022, pas forcement declaree par le wheel
    "$VENV_PY" -m pip install --quiet matplotlib 2>&1 | tee -a "$LOG"
else
    # legacy macOS : envCloudComPyMacOS.zsh (CMakeLists APPLE) ; tolerate envCloudComPy.sh
    if [ -f "$ARTIFACT/envCloudComPyMacOS.zsh" ]; then
        ENVSCRIPT="$ARTIFACT/envCloudComPyMacOS.zsh"
    elif [ -f "$ARTIFACT/envCloudComPy.sh" ]; then
        ENVSCRIPT="$ARTIFACT/envCloudComPy.sh"
    else
        log "envCloudComPyMacOS.zsh (ou envCloudComPy.sh) absent dans : $ARTIFACT"
        exit 1
    fi
    log "pip install des dependances (le legacy n embarque rien)"
    "$VENV_PY" -m pip install --quiet numpy numpy-quaternion psutil requests matplotlib 2>&1 | tee -a "$LOG"
    # l argument activate est requis (sans argument le script affiche juste l usage) ;
    # le script env reference des variables non posees (CLOUDCOMPY_ENV_ACTIVATED,
    # PYTHONPATH...) : relacher set -u autour du source sinon activate() avorte
    set +u
    # shellcheck disable=SC1091
    source "$ENVSCRIPT" activate
    set -u
    log "environnement legacy source depuis : $ENVSCRIPT"
fi

export PATH="$VENV_DIR/bin:$PATH"

PLUGIN_CODE='
import cloudComPy as cc
print("import cloudComPy OK :", cc.__file__)
for name in ("isPluginPCL", "isPluginDraco", "isPluginFbx", "isPluginHoughNormals",
             "isPluginRANSAC_SD", "isPluginCanupo", "isPluginCSF", "isPluginHPR",
             "isPluginPCV", "isPluginPoissonRecon", "isPluginSRA", "isPluginM3C2",
             "isPluginMeshBoolean", "isPluginCork"):
    f = getattr(cc, name, None)
    if f is not None:
        print("  {0} : {1}".format(name, f()))
'

# set +e : avec set -e + pipefail, un python tue par signal (abort macOS,
# kill CODESIGNING...) tue le script en silence, sans verdict ni message
# (un shell non interactif ne rapporte pas les morts par signal) ;
# capturer pipestatus et consigner l echec dans un log FAIL :
# code > 128 = tue par signal, voir ~/Library/Logs/DiagnosticReports
set +e
"$VENV_PY" -c "$PLUGIN_CODE" 2>&1 | tee -a "$LOG"
CODE_IMPORT="${pipestatus[1]}"
set -e
if [ "$CODE_IMPORT" -ne 0 ]; then
    log "import cloudComPy en echec (code $CODE_IMPORT)"
    mv "$LOG" "$LOGDIR/${STAMP}_FAIL_accept_macos_${MODE}_${PYMINOR}.log"
    exit 1
fi

# NB : l import de cloudComPy peut imprimer des diagnostics sur stdout ;
# la derniere ligne de stdout est notre chemin.
TESTDIR="$("$VENV_PY" -c 'import os, cloudComPy; print(os.path.join(os.path.dirname(cloudComPy.__file__), "doc", "PythonAPI_test"))' | tail -n 1)"
[ -d "$TESTDIR" ] || { log "repertoire de tests introuvable : $TESTDIR"; exit 1; }
log "suite de tests dans : $TESTDIR"

cd "$TESTDIR"
# set +e autour de ctest : un echec de la suite (ou un python tue par signal)
# ne doit pas tuer le script avant l ecriture du verdict FAIL
set +e
if [ "$EXTRA" = "noviewer" ]; then
    log "ctest (viewer exclu)"
    ctest -E "PYCC_test051|PYCC_test057" --output-on-failure 2>&1 | tee -a "$LOG"
else
    log "ctest (suite complete)"
    ctest --output-on-failure 2>&1 | tee -a "$LOG"
fi
CODE="${pipestatus[1]}"
set -e

# verdict (log renomme : date_OK_accept_<os>_<mode>_<mineur>.log)
STATUS="FAIL"
if [ "$CODE" -eq 0 ]; then STATUS="OK"; fi
FINAL="$LOGDIR/${STAMP}_${STATUS}_accept_macos_${MODE}_${PYMINOR}.log"
mv "$LOG" "$FINAL"
# la fonction log ecrit via $LOG : reassigner AVANT la derniere ecriture,
# sinon tee -a recree le fichier PENDING avec la ligne de verdict
LOG="$FINAL"
log "ACCEPTANCE $STATUS ($MODE) - log : $LOG"
exit "$CODE"
