#!/bin/bash

# Build the conda environments for the Linux builds, from the .yml files.
# Rewritten as a parameterized loop (milestone J2d): it replaces the duplicated
# per-version blocks of the previous version.
# Each environment is fully recreated at each run (milestone J3c2): any previous
# environment is removed first, so the committed conda-list references always
# reflect a fresh environment built from the .yml file.
#
# Usage: ./genCondaEnvs_Ubuntu.sh [PYMINOR ...]     (default: all supported versions 11 12 13 14 15)

echo "# --- build conda environments ---"

cd $HOME/projets/CloudComPy/CloudComPy/building

if [ -d ${HOME}/anaconda3 ]; then
    export CONDA_ROOT=${HOME}/anaconda3                                                        # root directory of conda installation
else
    export CONDA_ROOT=${HOME}/miniconda3                                                       # root directory of conda installation
fi
. ${CONDA_ROOT}/etc/profile.d/conda.sh                                                        # required to have access to conda commands in a shell script

# J3a: conda-list reference label, auto-detected from the build host
# (/etc/os-release), overridable via the environment.
. /etc/os-release
export CONDA_LIST_LABEL="${CONDA_LIST_LABEL:-${ID^}${VERSION_ID}}"

conda install -y -n base mamba -c conda-forge
conda update -y -n base -c conda-forge mamba                                                         # upgrade when already installed (conda install is a no-op then; J3c2: solver 2.6.1 stalls)
conda update -y -n base -c defaults conda
conda config --set solver libmamba
conda config --set channel_priority strict

error_exit()
{
  echo "Error $1" 1>&2
  exit 1
}

PYMINORS="$@"
if [ -z "${PYMINORS}" ]; then
    PYMINORS="11 12 13 14 15"
fi

for PYMINVER in ${PYMINORS}; do
    export CONDA_ENV=CloudComPy3${PYMINVER}                                                # conda environment name
    echo "# --- conda environment ${CONDA_ENV} ---"
    conda activate && \
    conda env remove -y -n ${CONDA_ENV} 2>/dev/null || true && \
    mamba env create -y -n ${CONDA_ENV} -f CloudComPy3${PYMINVER}Qt6_Ubuntu.yml || \
    error_exit "conda environment ${CONDA_ENV} cannot be built"
    conda activate ${CONDA_ENV}
    conda list > conda-list_${CONDA_LIST_LABEL}_3${PYMINVER}
done
