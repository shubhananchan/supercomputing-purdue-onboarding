#!/bin/bash
#SBATCH --job-name=pi_scaling
#SBATCH --output=scaling.out
#SBATCH --error=scaling.err
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=64
#SBATCH --time=00:20:00
#SBATCH --account=YOUR_RCAC_ACCOUNT
#SBATCH --partition=YOUR_RCAC_PARTITION

export OMP_PROC_BIND=close
export OMP_PLACES=cores

module load gcc
module load python

g++ -std=c++17 -O2 -fopenmp main.cpp -o pi

python3 sweep.py 1 2 4 8 16 32 64
