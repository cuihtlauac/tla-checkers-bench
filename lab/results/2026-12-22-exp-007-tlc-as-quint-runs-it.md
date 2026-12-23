# exp-007: TLC as Quint runs it, on every cell of tuned TLC

## What

exp-003 timed TLC as Quint runs it only on 64 workers, and tuned TLC on
the violating configurations only on 32 (and `design_fork` on 1). This
experiment fills both gaps:
- TLC as Quint runs it on `design_core` with 1, 8 and 32 workers, on
  `design_fork` with 1, and on the 13 violating configurations with 32;
- tuned TLC on the 13 violating configurations with 64.

A second batch reran the two cells left in doubt, both ways back to back,
beside a process sampler. All 216 runs match the oracle.

Against tuned TLC, TLC as Quint runs it:
- **On `design_core`:** it takes 2 to 18% longer (1.02×, 1.07×, 1.18× and
  1.04× on 1, 8, 32 and 64 workers), with a third to a half of the memory
  (2.6 to 3.8 GiB, against 7.9 to 8.2).
- **On the three `design_*` counterexamples:** it takes 9 to 16% longer on
  32 workers, but 10 to 24% less on 64.
- **Counterexample length:** on 64 workers both ways return one longer
  than the shortest, in 6 and 5 of 36 runs on the `design_*`
  configurations. On the mutants, TLC on 32 and 64 workers does so in
  168 of 240 runs, either way. Every other checker's run in exp-003
  returned a shortest one.

## Why

The README said "How TLC is run hardly matters: as Quint runs it, it is
within 4% of the tuned TLC". That rested on one cell, `design_core` on 64
workers (115 s against 111 s). The other cells were left out by the plan's
matrix: Quint runs TLC on all threads by default, but its user can choose
the number of workers. The user asked for the missing cells.

The first batch left two doubts, both above the plan's 10% spread:
- **`design_core`, 32 workers:** TLC as Quint runs it took 127, 161 and
  145 s, where tuned TLC stays within 3%.
- **The `design_*` counterexamples, 64 workers:** tuned TLC was slower
  than TLC as Quint runs it, and slower than itself on 32 workers. But the
  two had run 15 hours apart on a shared machine: TLC as Quint runs it on
  exp-003's night, tuned TLC this afternoon.

The check reran both cells, both ways, in one window.

## Provenance

- **Date:** 2026-12-22.
  - First batch: 16:37 to 20:24 UTC.
  - Check: 20:26 to 21:04 UTC.
- **Host:** the rig, as in exp-003: AMD EPYC 7502P (32 cores, 64 threads),
  503.5 GiB, Ubuntu 24.04, kernel 6.8.0-100-generic.
  - Before each run `bench/timing.sh` waited until under one core was busy:
    368 s of waits in the first batch and 95 s in the check, at most 8 s
    each.
  - At most 0.53 cores were busy when a run started.
- **TLC:** as in exp-003, on Temurin 25.0.5.1+2, workers set with
  `-workers N`:
  - tuned: `tla2tools.jar` 1.8.0, `-XX:+UseParallelGC -Xmx8G -Xss515m`;
  - as Quint runs it: the TLC in Apalache 0.62.4's jar, `-Xmx8G -Xss515m
    -deadlock`. Java's default collector is G1: `-XX:+PrintFlagsFinal`
    with these flags gives `UseG1GC = true {ergonomic}` on the rig, on 2
    and on 64 threads.
- **Code:** the harness of the first commit, unchanged. The rig's
  `bench/timing.sh`, `bench/run.sh`, `checkers/tlc.sh`,
  `bench/parse_tlc.py` and `oracle/oubliette.json` are the repository's,
  by sha256.
- **Commands,** `<mutants>` standing for the ten `m_*` configurations:
  - First batch, in this order, into one file:

    ```
    bench/timing.sh -o O -t 3600 tlc:tuned -- design_fork:64 design_secretmem:64 design_fallback:64 <mutants, each :64>
    bench/timing.sh -o O -t 3600 tlc:quint -- design_fork:32 design_secretmem:32 design_fallback:32 <mutants, each :32> design_core:32,8 design_fork:1
    bench/timing.sh -o O -t 7200 tlc:quint -- design_core:1
    ```

    The last one has a 2 h limit, not exp-003's 1 h: tuned TLC took 51
    min there, and TLC as Quint runs it was expected slower.
  - Check, into a second file:

    ```
    bench/timing.sh -o C -t 3600 tlc:quint tlc:tuned -- design_core:32
    bench/timing.sh -o C -t 3600 tlc:quint tlc:tuned -- design_fork:64 design_secretmem:64 design_fallback:64
    ```

    It ran beside `top -b -d 5`, which kept each snapshot's busiest
    processes.

## Raw data

- `2026-12-22-exp-007-tlc-as-quint-runs-it.jsonl`: the first batch, 170
  records, 30 of them warm-ups.
- `2026-12-22-exp-007-same-window-check.jsonl`: the check, 46 records, 8 of
  them warm-ups.

The `top` log is not published: it names another user's process. From
it: 448 snapshots, 419 of them while TLC ran. The busiest other process,
another user's server, used at most 70% of one core, and over 20% in 7
snapshots.

The tables pool exp-003's and exp-007's records with `bench/summary.py`'s
`cells()`:
- times are medians of the timed runs, with their number and range;
- the ratio is TLC as Quint runs it over tuned TLC;
- "CPU per state" is the median of user CPU time over distinct states;
- each pair reads tuned / as Quint runs it.

Tuned TLC on `design_core` with 64 workers is exp-003's alone (exp-004's
six runs would make its median 113.0 s).

**`design_core`**:

| Workers | Tuned TLC (s) | As Quint runs it (s) | Ratio | Peak RSS (GiB) | CPU per state (µs) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 3,045 (1) | 3,096 (1) | 1.02 | 7.85 / 2.58 | 1,105 / 1,151 |
| 8 | 391 (4, 384–394) | 418 (3, 413–422) | 1.07 | 8.02 / 2.93 | 1,126 / 1,230 |
| 32 | 116 (10, 113–119) | 137 (6, 127–161) | 1.18 | 8.10 / 3.57 | 1,308 / 1,567 |
| 64 | 111 (5, 109–151) | 115 (3, 114–118) | 1.04 | 8.16 / 3.75 | 2,411 / 2,459 |

**The `design_*` counterexamples**:

| Configuration | Workers | Tuned TLC (s) | As Quint runs it (s) | Ratio | States explored (M) | CPU per state (µs) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `design_fork` | 1 | 851.7 (3, 844.7–855.3) | 884.8 (3, 848.6–916.4) | 1.04 | 5.18 / 5.18 | 173 / 184 |
| `design_fork` | 32 | 15.2 (5, 14.1–16.1) | 16.5 (5, 15.5–17.8) | 1.09 | 1.86 / 1.96 | 234 / 250 |
| `design_secretmem` | 32 | 27.2 (5, 27.0–29.2) | 31.4 (5, 28.6–32.5) | 1.15 | 3.81 / 3.89 | 215 / 246 |
| `design_fallback` | 32 | 26.9 (5, 26.0–27.4) | 31.3 (5, 29.5–34.9) | 1.16 | 3.76 / 3.92 | 209 / 267 |
| `design_fork` | 64 | 19.3 (10, 15.7–25.3) | 14.6 (10, 12.9–18.0) | 0.76 | 2.20 / 1.86 | 438 / 358 |
| `design_secretmem` | 64 | 29.9 (10, 27.8–33.4) | 27.0 (10, 23.3–30.6) | 0.90 | 3.74 / 3.63 | 432 / 362 |
| `design_fallback` | 64 | 31.7 (10, 28.1–36.4) | 26.1 (10, 24.6–28.8) | 0.82 | 3.76 / 3.54 | 431 / 361 |

Peak RSS on these: 3.6 to 4.1 GiB tuned, 3.0 to 3.6 as Quint runs it.

**The mutants** are 1 to 3 s runs, mostly the JVM starting:
- on 32 workers, 1.01 to 1.95 s tuned, 0.97 to 2.06 s as Quint runs it,
  ratios 0.86 to 1.26;
- on 64, 1.10 to 2.63 s and 1.07 to 2.25 s, ratios 0.83 to 1.11.

**The check alone**, both ways in one window:

| Cell | Tuned TLC (s) | As Quint runs it (s) | Ratio |
| --- | ---: | ---: | ---: |
| `design_core`, 32 | 114.6 (5, 113.0–117.3) | 136.2 (3, 135.3–137.3) | 1.19 |
| `design_fork`, 64 | 18.9 (5, 15.7–25.3) | 15.7 (5, 13.4–18.0) | 0.83 |
| `design_secretmem`, 64 | 29.5 (5, 27.8–32.1) | 26.7 (5, 23.3–30.6) | 0.91 |
| `design_fallback`, 64 | 31.7 (5, 28.1–32.8) | 26.5 (5, 24.6–28.8) | 0.84 |

**Counterexample length.** These are TLC's runs longer than the oracle's
counterexample (TLC on one worker, a shortest one), from exp-003 and
exp-007, warm-ups included:

| Runs | 1 worker | 32 workers | 64 workers |
| --- | ---: | ---: | ---: |
| `design_*`, tuned | 0 of 4 | 0 of 18 | 5 of 36 |
| `design_*`, as Quint runs it | 0 of 4 | 0 of 18 | 6 of 36 |
| mutants, tuned | | 41 of 60 | 46 of 60 |
| mutants, as Quint runs it | | 42 of 60 | 39 of 60 |

- The longer ones have 1 to 3 states more: 17 or 18 for 16; on the
  mutants, for instance, 8 to 10 for `m_double_release`'s 7.
- `m_blocking_exit_lock` (5) and `m_no_atfork` (3) always got a shortest
  one.
- No run returned one shorter than the oracle's. No other checker's run
  in exp-003 returned a longer one.

## Analysis

- **`design_core`.**
  - TLC as Quint runs it is 2 to 18% slower than tuned TLC. The gap is
    widest on 32 workers.
  - Its CPU time per state is 4 to 20% higher on 1 to 32 workers, 2% on
    64.
  - Its peak memory is a third to a half of tuned TLC's.
  - The two ways differ in two things. One is the collector, G1 against
    the parallel one. The other is TLC's build: Apalache 0.62.4 bundles
    its own TLC, whose banner gives no revision ("TLC2 Version
    2026.12.22.220046", against 1.8.0's "2026.12.16.022133 (rev:
    7c00e6c)"). Not checked: which of the two makes the difference. A GC
    log would show the collector's share.
- **The 32-worker doubt, settled.**
  - In one window, TLC as Quint runs it took 135 to 137 s against 113 to
    117 s for tuned TLC.
  - The first batch's spread (127 to 161 s) did not recur. Its cause is
    unknown: nothing sampled the rig then.
  - The pooled median, 137 s, stands with its range.
- **The 64-worker flip, confirmed.**
  - In one window, tuned TLC again took longer on the three `design_*`
    counterexamples: 0.83, 0.91 and 0.84 times as fast.
  - Two things add up. Tuned TLC explores more states before it stops on
    `design_fork` (2.20 M against 1.86 M, median). It also spends about
    20% more CPU time per state on all three (431 to 438 µs, against 358
    to 362).
  - On `design_core` with 64 workers the two are level per state (2,411
    and 2,459 µs). Why tuned TLC costs more on the counterexamples, the
    collector or the build, is not measured. exp-004's open question, a GC
    log on 64 workers, would cover both.
- **No other process.** In the check, no other process used more than 70%
  of one core, against 32 or 64 busy hardware threads.
- **Counterexample length.** On several workers TLC often returns a
  counterexample longer than the shortest. On the mutants that is 70% of
  its runs on 32 and 64 workers; on the `design_*` configurations, one run
  in six or seven on 64 workers and none on 32.
  - It does so whichever way it is run.
  - Every other checker returned a shortest one in every run.
  - A Quint user who wants the shortest counterexample from TLC needs one
    worker.
- **What changes in the README.**
  - The "TLC as Quint runs it" row is filled in.
  - The counterexample table gains a row for TLC as Quint runs it.
  - "within 4% of the tuned TLC" becomes the measured range and memory.
  - The sentence on long counterexamples is corrected, and one is added
    for the mutants.

Supersedes, in part:
- exp-005 on counterexample length. Long counterexamples are TLC's on 64
  workers, not Quint's way of running it. exp-005 looked only at the
  `design_*` configurations, where it saw two; TLC on several workers
  also returns long ones on most mutants.
- exp-003's "TLC as Quint runs it is within 4% of TLC tuned (64 workers)".
  That holds for that cell only.
