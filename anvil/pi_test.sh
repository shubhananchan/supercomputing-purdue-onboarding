#!/bin/bash
# Purdue Anvil version of pi_test.sh. Submit from the project folder:
#   sbatch anvil/pi_test.sh
#SBATCH --job-name=pi_test
#SBATCH --output=pi_test_%j.out
#SBATCH --error=pi_test_%j.err
#SBATCH --partition=shared
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --time=00:10:00
# Replace with the allocation name `mybalance` shows on Anvil.
#SBATCH --account=YOUR_ANVIL_ALLOCATION

export OMP_PROC_BIND=close
export OMP_PLACES=cores
export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK

module load gcc

g++ -std=c++17 -O2 -fopenmp main.cpp -o pi

./pi 50000000 42
