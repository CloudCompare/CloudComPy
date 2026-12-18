echo "# --- build conda environment ---"

. "$HOME/miniconda3/etc/profile.d/conda.sh"

error_exit()
{
  echo "Error $1" 1>&2
  exit 1
}

cd $HOME/projets/CloudComPy/CloudComPy/building

conda install -y -n base mamba -c conda-forge
conda update -y -n base -c conda-forge mamba                                                         # upgrade when already installed (conda install is a no-op then; J3c2: solver 2.6.1 stalls)
conda update -y -n base -c defaults conda
conda config --set solver libmamba
conda config --set channel_priority strict

export PYMINVER="11"                                                                           # Python minor version
export CONDA_ENV=CloudComPy3${PYMINVER}                                                # conda environment name
conda activate && \
conda env remove -y -n ${CONDA_ENV} 2>/dev/null || true && \
mamba env create -y -n ${CONDA_ENV} -f CloudComPy3${PYMINVER}Qt6_MacOS.yml || \
error_exit "conda environment ${CONDA_ENV} cannot be built"
conda activate ${CONDA_ENV} || error_exit "conda environment ${CONDA_ENV} cannot be activated"
conda list > conda-list_macOS_3${PYMINVER}

export PYMINVER="12"                                                                           # Python minor version
export CONDA_ENV=CloudComPy3${PYMINVER}                                                # conda environment name
conda activate && \
conda env remove -y -n ${CONDA_ENV} 2>/dev/null || true && \
mamba env create -y -n ${CONDA_ENV} -f CloudComPy3${PYMINVER}Qt6_MacOS.yml || \
error_exit "conda environment ${CONDA_ENV} cannot be built"
conda activate ${CONDA_ENV} || error_exit "conda environment ${CONDA_ENV} cannot be activated"
conda list > conda-list_macOS_3${PYMINVER}

export PYMINVER="13"                                                                           # Python minor version
export CONDA_ENV=CloudComPy3${PYMINVER}                                                # conda environment name
conda activate && \
conda env remove -y -n ${CONDA_ENV} 2>/dev/null || true && \
mamba env create -y -n ${CONDA_ENV} -f CloudComPy3${PYMINVER}Qt6_MacOS.yml || \
error_exit "conda environment ${CONDA_ENV} cannot be built"
conda activate ${CONDA_ENV} || error_exit "conda environment ${CONDA_ENV} cannot be activated"
conda list > conda-list_macOS_3${PYMINVER}

export PYMINVER="14"                                                                           # Python minor version
export CONDA_ENV=CloudComPy3${PYMINVER}                                                # conda environment name
conda activate && \
conda env remove -y -n ${CONDA_ENV} 2>/dev/null || true && \
mamba env create -y -n ${CONDA_ENV} -f CloudComPy3${PYMINVER}Qt6_MacOS.yml || \
error_exit "conda environment ${CONDA_ENV} cannot be built"
conda activate ${CONDA_ENV} || error_exit "conda environment ${CONDA_ENV} cannot be activated"
conda list > conda-list_macOS_3${PYMINVER}

export PYMINVER="15"                                                                           # Python minor version
export CONDA_ENV=CloudComPy3${PYMINVER}                                                # conda environment name
conda activate && \
conda env remove -y -n ${CONDA_ENV} 2>/dev/null || true && \
mamba env create -y -n ${CONDA_ENV} -f CloudComPy3${PYMINVER}Qt6_MacOS.yml || \
error_exit "conda environment ${CONDA_ENV} cannot be built"
conda activate ${CONDA_ENV} || error_exit "conda environment ${CONDA_ENV} cannot be activated"
conda list > conda-list_macOS_3${PYMINVER}


