#!/usr/bin/env python3
"""Speedup/efficiency sweep for the Monte Carlo pi estimator (README step 6).

Runs ./pi with 1, 2, 4, 8 threads, takes the median of 3 runs per thread
count, computes speedup (T1/Tp) and efficiency (speedup/P), and plots
speedup.png.
"""

import statistics
import subprocess
import sys

NUM_POINTS = 50_000_000
SEED = 42
DEFAULT_THREAD_COUNTS = [1, 2, 4, 8]
RUNS_PER_COUNT = 3
BINARY = "./pi"


def run_once(threads: int) -> float:
    result = subprocess.run(
        [BINARY, str(NUM_POINTS), str(SEED), str(threads)],
        capture_output=True, text=True, check=True,
    )
    # CSV: threads,n,hits,pi,error,seconds
    seconds = float(result.stdout.strip().split(",")[-1])
    return seconds


def main() -> None:
    thread_counts = (
        [int(t) for t in sys.argv[1:]] if len(sys.argv) > 1 else DEFAULT_THREAD_COUNTS
    )

    times = {}
    for threads in thread_counts:
        samples = [run_once(threads) for _ in range(RUNS_PER_COUNT)]
        median_time = statistics.median(samples)
        times[threads] = median_time
        print(f"threads={threads:<2d} median={median_time:.4f}s samples={samples}")

    t1 = times[thread_counts[0]]
    speedup = {p: t1 / times[p] for p in thread_counts}
    efficiency = {p: speedup[p] / p for p in thread_counts}

    print("\nthreads,time_s,speedup,efficiency")
    for p in thread_counts:
        print(f"{p},{times[p]:.4f},{speedup[p]:.4f},{efficiency[p]:.4f}")

    try:
        import matplotlib.pyplot as plt
    except ImportError:
        print("matplotlib not installed; skipping speedup.png", file=sys.stderr)
        return

    fig, ax1 = plt.subplots()
    ax1.plot(thread_counts, [speedup[p] for p in thread_counts], "o-", label="measured speedup")
    ax1.plot(thread_counts, thread_counts, "k--", label="ideal speedup")
    ax1.set_xlabel("threads (P)")
    ax1.set_ylabel("speedup (T1/Tp)")
    ax1.set_title("Monte Carlo pi: speedup vs. threads")
    ax1.legend()
    ax1.grid(True)
    fig.savefig("speedup.png", dpi=150)
    print("wrote speedup.png")


if __name__ == "__main__":
    main()
