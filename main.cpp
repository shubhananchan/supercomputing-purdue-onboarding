// Supercomputing@Purdue onboarding: approximating pi with Monte Carlo + OpenMP
//
// Usage: ./pi <numPoints> <seed> [numThreads]
//   numPoints  : long long, total random points to sample
//   seed       : base RNG seed (per-thread generators use seed + tid)
//   numThreads : optional, sets OMP_NUM_THREADS for this run (default: current OMP setting)
//
// Prints one CSV line to stdout: threads,n,hits,pi,error,seconds

#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <omp.h>
#include <random>
#include <string>

int main(int argc, char** argv) {
    if (argc < 3) {
        std::fprintf(stderr, "usage: %s <numPoints> <seed> [numThreads]\n", argv[0]);
        return 1;
    }

    long long numPoints = std::atoll(argv[1]);
    unsigned int seed = static_cast<unsigned int>(std::atoll(argv[2]));

    if (argc >= 4) {
        omp_set_num_threads(std::atoi(argv[3]));
    }

    long long inCircle = 0;
    int threadsUsed = 1;

    auto start = std::chrono::high_resolution_clock::now();

    #pragma omp parallel reduction(+:inCircle)
    {
        int tid = omp_get_thread_num();
        #pragma omp single
        threadsUsed = omp_get_num_threads();

        // Each thread gets its own generator, seeded distinctly, so there is
        // no shared mutable RNG state to race on (see README step 4).
        std::mt19937 gen(seed + static_cast<unsigned int>(tid));
        std::uniform_real_distribution<double> dist(-1.0, 1.0);

        #pragma omp for
        for (long long i = 0; i < numPoints; ++i) {
            double x = dist(gen);
            double y = dist(gen);
            if (x * x + y * y <= 1.0) {
                inCircle++;
            }
        }
    }

    auto end = std::chrono::high_resolution_clock::now();
    double seconds = std::chrono::duration<double>(end - start).count();

    double piEstimate = 4.0 * static_cast<double>(inCircle) / static_cast<double>(numPoints);
    double error = std::fabs(piEstimate - M_PI);

    std::printf("%d,%lld,%lld,%.10f,%.10f,%.6f\n",
                threadsUsed, numPoints, inCircle, piEstimate, error, seconds);

    return 0;
}
