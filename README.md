# Shubhan_Anchan_pi

My solution to the [Supercomputing@Purdue onboarding exercise](https://github.com/krishsharma0716/Supercomputing-Purdue): approximating π with Monte Carlo simulation, parallelized with OpenMP, benchmarked for speedup/efficiency, and packaged for submission to a Slurm cluster.

## Files

- `main.cpp` — Monte Carlo π estimator. Each OpenMP thread gets its own seeded `mt19937` generator (`seed + tid`) and results are combined with `reduction(+:inCircle)`, avoiding the race conditions a shared counter/generator would hit.
- `sweep.py` — runs the compiled binary across a sweep of thread counts (default 1/2/4/8, median of 3 runs each), computes speedup (`T1/Tp`) and efficiency, and plots `speedup.png`.
- `pi_test.sh` — Slurm job script for a single timed run on the cluster.
- `scaling.sh` — Slurm job script for the full scaling study (1 → 64 threads).

## Build & run locally

```bash
g++ -std=c++17 -O2 -fopenmp main.cpp -o pi
./pi 50000000 42 4        # numPoints seed numThreads -> CSV: threads,n,hits,pi,error,seconds
python3 sweep.py          # produces speedup.png
```

## Results (local, 22-core machine)

| Threads | Time (s) | Speedup | Efficiency |
|---|---|---|---|
| 1 | 0.662 | 1.00 | 1.00 |
| 2 | 0.355 | 1.87 | 0.93 |
| 4 | 0.218 | 3.04 | 0.76 |
| 8 | 0.157 | 4.23 | 0.53 |

![speedup](speedup.png)

## Results (Purdue Anvil, one 128-core node)

`anvil/scaling.sh` (job 22557459, 64 cores, 50 million darts, median of 3 runs):

| Threads | Time (s) | Speedup | Efficiency |
|---|---|---|---|
| 1 | 1.6847 | 1.00 | 1.00 |
| 2 | 0.8432 | 2.00 | 1.00 |
| 4 | 0.4217 | 4.00 | 1.00 |
| 8 | 0.2117 | 7.96 | 0.99 |
| 16 | 0.1063 | 15.84 | 0.99 |
| 32 | 0.0541 | 31.12 | 0.97 |
| 64 | 0.0284 | 59.34 | 0.93 |

`anvil/pi_test.sh` (job 22557629, 16 threads): π ≈ 3.1414459200, error 0.0001467336.

Each Anvil core is slower than a laptop core (1.68 s vs 0.66 s on one thread), but Anvil keeps every thread on its own physical core, so it scales almost perfectly and finishes 5.5× faster than the laptop's best.

![laptop vs Anvil speedup](speedup_comparison.png)

## Cluster (Slurm)

`pi_test.sh` and `scaling.sh` have placeholder `--account`/`--partition` values — fill those in with your Purdue RCAC allocation once cluster access is approved, then:

```bash
sbatch pi_test.sh
sbatch scaling.sh
```

### Purdue Anvil

`anvil/pi_test.sh` and `anvil/scaling.sh` use Anvil's `shared` partition. They load `gcc` and `anaconda`, both available on Anvil. They charge the `cis220051` allocation shown by `mybalance`. Then, from the project folder on Anvil:

```bash
sbatch anvil/pi_test.sh
sbatch anvil/scaling.sh
```

## Practicing Slurm locally (no cluster account needed)

`local-slurm/` builds a one-node Slurm cluster in Docker: `ubuntu:26.04` with Ubuntu's own Slurm 25.11, plus `slurmdbd` + MariaDB so `sacct` works, and stub `gcc`/`python` modules so the job scripts' `module load` lines run unmodified.

```bash
# build once, then start (mounts this folder at /work)
docker build -t slurm-local local-slurm
docker run -d --name slurmlocal --hostname slurmlocal -v "$PWD":/work slurm-local

# open a shell on the "login node"
docker exec -it -w /work slurmlocal bash -l

# inside it: the same commands as on the cluster. Command-line flags override
# the scripts' placeholder #SBATCH --account/--partition lines.
sinfo
sbatch --account=local --partition=debug pi_test.sh
sbatch --account=local --partition=debug --cpus-per-task=16 scaling.sh
squeue
scancel <jobid>
sacct --format=JobID,JobName,AllocCPUS,State,Elapsed,ExitCode

# stop / start again later
docker stop slurmlocal
docker start slurmlocal
```

The local node has as many CPUs as your machine (22 here), so `scaling.sh`'s `--cpus-per-task=64` is overridden to 16 above. Its 32- and 64-thread runs are oversubscribed, so their timings aren't meaningful locally.
