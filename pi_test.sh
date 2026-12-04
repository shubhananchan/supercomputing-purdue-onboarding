#!/bin/bash
#SBATCH --job-name=pi_test
#SBATCH --output=pi_test.out
#SBATCH --error=pi_test.err
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --time=00:10:00
#SBATCH --account=YOUR_RCAC_ACCOUNT
#SBATCH --partition=YOUR_RCAC_PARTITION

# Pin OpenMP threads one-per-core for consistent timing (README step 5).
export OMP_PROC_BIND=close
export OMP_PLACES=cores
export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK

module load gcc

g++ -std=c++17 -O2 -fopenmp main.cpp -o pi

./pi 50000000 42
