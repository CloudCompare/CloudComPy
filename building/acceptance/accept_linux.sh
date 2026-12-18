#!/bin/bash
# accept_linux.sh - Acceptance d un livrable CloudComPy sous Linux (wheel ou legacy)
# Sequence encodee (lecon j4d-17) : venv vierge, deps Python, environnement legacy,
# import cloudComPy + rapport des plugins, suite ctest, verdict PASS/FAIL et log date.
#
# Usage :
#   bash building/acceptance/accept_linux.sh wheel  /chemin/du/cloudcompy-*.whl [mineur] [noviewer]
#   bash building/acceptance/accept_linux.sh legacy /dossier/du/legacy             [mineur] [noviewer]
#
#   - legacy  : dossier qui contient envCloudComPy.sh (et cloudComPy a cote)
#   - mineur  : version mineure de Python, 12 par defaut
#   - noviewer: exclut PYCC_test051|PYCC_test057 (mode sans ecran, comme la CI)
#
# Prerequis : python3.<mineur> et ctest sur le PATH.
# Verifications manuelles hors script : GUI, doc (cc.launchDoc), dialogues parasites.

set -euo pipefail

MODE="${1:?usage : accept_linux.sh wheel|legacy chemin [mineur] [noviewer]}"
ARTIFACT="${2:?chemin du livrable manquant}"
PYMINOR="${3:-12}"
EXTRA="${4:-}"

# resolution de l interpreteur : PATH d abord, sinon installs locales
# ~/projets/CloudComPy/install/3.<mineur>.* (rangement de la VM U2004)
PY="$(command -v "python3.${PYMINOR}" || true)"
if [ -z "$PY" ]; then
    for _d in "$HOME"/projets/CloudComPy/install/3."${PYMINOR}".*/bin; do
        if [ -x "$_d/python3.${PYMINOR}" ]; then PY="$_d/python3.${PYMINOR}"; break; fi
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
LOG="$LOGDIR/${STAMP}_PENDING_accept_linux_${MODE}_${PYMINOR}.log"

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
    [ -f "$ARTIFACT/envCloudComPy.sh" ] || { log "envCloudComPy.sh absent dans : $ARTIFACT"; exit 1; }
    log "pip install des dependances (le legacy n embarque rien)"
    "$VENV_PY" -m pip install --quiet numpy numpy-quaternion psutil requests matplotlib 2>&1 | tee -a "$LOG"
    # l argument activate est requis (sans argument le script affiche juste l usage) ;
    # le script env reference des variables non posees (CLOUDCOMPY_ENV_ACTIVATED,
    # PYTHONPATH...) : relacher set -u autour du source sinon activate() avorte
    set +u
    # shellcheck disable=SC1091
    . "$ARTIFACT/envCloudComPy.sh" activate
    set -u
    log "environnement legacy source depuis : $ARTIFACT"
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

"$VENV_PY" -c "$PLUGIN_CODE" 2>&1 | tee -a "$LOG"
if [ "${PIPESTATUS[0]}" -ne 0 ]; then log "import cloudComPy en echec"; exit 1; fi

# NB : l import de cloudComPy peut imprimer des diagnostics sur stdout ;
# la derniere ligne de stdout est notre chemin.
TESTDIR="$("$VENV_PY" -c 'import os, cloudComPy; print(os.path.join(os.path.dirname(cloudComPy.__file__), "doc", "PythonAPI_test"))' | tail -n 1)"
[ -d "$TESTDIR" ] || { log "repertoire de tests introuvable : $TESTDIR"; exit 1; }
log "suite de tests dans : $TESTDIR"

cd "$TESTDIR"
if [ "$EXTRA" = "noviewer" ]; then
    log "ctest (viewer exclu)"
    ctest -E "PYCC_test051|PYCC_test057" --output-on-failure 2>&1 | tee -a "$LOG"
else
    log "ctest (suite complete)"
    ctest --output-on-failure 2>&1 | tee -a "$LOG"
fi
CODE="${PIPESTATUS[0]}"

# verdict (log renomme : date_OK_accept_<os>_<mode>_<mineur>.log)
STATUS="FAIL"
if [ "$CODE" -eq 0 ]; then STATUS="OK"; fi
FINAL="$LOGDIR/${STAMP}_${STATUS}_accept_linux_${MODE}_${PYMINOR}.log"
mv "$LOG" "$FINAL"
# la fonction log ecrit via $LOG : reassigner AVANT la derniere ecriture,
# sinon tee -a recree le fichier PENDING avec la ligne de verdict
LOG="$FINAL"
log "ACCEPTANCE $STATUS ($MODE) - log : $LOG"
exit "$CODE"
