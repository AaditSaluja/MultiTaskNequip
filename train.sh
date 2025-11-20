#!/bin/bash
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=8
#SBATCH -t 1-00:00
#SBATCH -p seas_gpu,gpu
##SBATCH --constraint=a100|h100
#SBATCH --mem-per-cpu=7500
#SBATCH -o sweep_features_layers_decay_%j.out
#SBATCH -e sweep_features_layers_decay_%j.err
#SBATCH --mail-type=BEGIN,END
#SBATCH --mail-user=aaditsaluja@college.harvard.edu

set -euo pipefail

cd /n/home13/asaluja/MultiTask
mkdir -p slurm_logs

# 1) Modules: load only what you need (skip any python module)
module purge
module load cuda/12.0.1-fasrc01 cudnn cmake

# 2) Activate your venv AFTER modules
source /n/home13/asaluja/neq2025/bin/activate
# make sure shell doesn’t use a cached python path
hash -r
# avoid ~/.local site-packages leaking in
export PYTHONNOUSERSITE=1

# Sanity printouts: these should all be your VENV
which python
which pip
which nequip-train
python -c 'import torch,sys; print("PY:", sys.executable); print("TORCH:", torch.__version__)'


# 3) Sweep ID
SWEEP_ID="aaditsaluja-harvard-university/uncategorized/xpikss7a"

# 4) Start the agent from the venv explicitly
COUNT="${COUNT:-0}"
if [[ "${COUNT}" != "0" ]]; then
  echo "Starting W&B agent for sweep ${SWEEP_ID} with count=${COUNT}"
  exec /n/home13/asaluja/neq2025/bin/wandb agent --count "${COUNT}" "${SWEEP_ID}"
else
  echo "Starting W&B agent for sweep ${SWEEP_ID} with unlimited runs"
  exec /n/home13/asaluja/neq2025/bin/wandb agent "${SWEEP_ID}"
fi
