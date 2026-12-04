#!/bin/bash
# Purdue Anvil version of scaling.sh. Submit from the project folder:
#   sbatch anvil/scaling.sh
#SBATCH --job-name=pi_scaling
#SBATCH --output=scaling_%j.out
#SBATCH --error=scaling_%j.err
#SBATCH --partition=shared
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=64
#SBATCH --time=00:20:00
# Replace with the allocation name `mybalance` shows on Anvil.
#SBATCH --account=YOUR_ANVIL_ALLOCATION

export OMP_PROC_BIND=close
export OMP_PLACES=cores

module load gcc
# Anaconda (default 2024.02-py311) ships matplotlib; Anvil's python/3.9.5 may not.
module load anaconda

g++ -std=c++17 -O2 -fopenmp main.cpp -o pi

python3 sweep.py 1 2 4 8 16 32 64
