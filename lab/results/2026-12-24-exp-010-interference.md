# exp-010: interference during a run, measured and calibrated

## What

Since this change, each record says what the rest of the machine did while
the run went on (`bench/run.sh` and `bench/record.py`):
- **`others_cpu_s`:** the machine's busy CPU time over the run, from
  `/proc/stat`, minus the run's own user and system time.
- **`others_cores`:** the same, divided by the wall time.
- **`cpu_some_s`:** the growth of the CPU pressure stall time
  (`/proc/pressure/cpu`, `some total`).

This experiment measures the noise floor on an idle rig and what known
interference looks like. From that it chooses the threshold above which
`bench/summary.py` marks a cell: **0.1 cores**.

- **Floor,** with campaign `exp010-floor` (`bench/campaign.sh`): TLC tuned
  on `design_fork` with 1 and 32 workers, `design_core` with 32 and
  `m_double_release` with 32. That is 22 runs from 2 s to 14 min, all
  matching the oracle. The rest of the machine used −0.048 to 0.045 cores.
- **Injected,** with 6 runs of TLC tuned on `design_core` with 32 workers.
  Each had a busy loop on CPUs 0 to N−1, started 20 s into the run.
  - On 1 thread for 30 s, it measured 0.27 to 0.31 cores, and the run's
    time did not change.
  - On 4 threads for 60 s, it measured 2.0 cores, and the run was 4 to 5%
    slower.
  - On 16 threads for 60 s, it measured 7.0 to 7.3 cores, and the run was
    16 to 19% slower.
- **The CPU pressure stall time did not react** to any of these loads.

## Why

The rig is shared. Before this change, a record said only that the machine
was idle when the run started: `busy_cores_before`, and the load average.
It did not say whether another job came during the run, and exp-004 needed
a process sampler every 5 s to rule that out. With a measurement in every
record, `bench/summary.py` can mark the cells where a run shared the
machine. The backlog asked for the threshold to come from data, and this is
that data.

The same campaign was the first on the rig under the other changes of this
item:
- a systemd user unit (`bench/campaign.sh`) that outlives the session;
- the lock between campaigns;
- the harness hash in each record.

The injected runs took the same lock, run by run. The two jobs alternated:
the campaign waited for the lock before 6 of its 22 runs, 117 to 139 s each
time, while an injected run held it.

## Provenance

- **Date:** 2026-12-24.
  - Floor: 04:42 to 06:05 UTC.
  - Injected: 04:56 to 05:51 UTC, alternating with the floor's runs.
- **Host:** the rig, as in exp-003 (AMD EPYC 7502P, 32 cores, 64 threads,
  503.5 GiB, Ubuntu 24.04, kernel 6.8.0-100-generic). Linger is on for the
  user (`loginctl enable-linger`, set on 2026-12-24).
- **Checker:** TLC tuned, `tla2tools.jar 1.8.0 (b6cd3c359d6b), openjdk
  version 25.0.5.1`, flags `-XX:+UseParallelGC -Xmx8G -Xss515m -workers N`.
- **Code:** this change before commit.
  - Every record's `harness.sha256` is
    `ede8b27d06c604e14afd11c6bb6526feed8c7ef4cf813e74ab2c1f37aae96dcc`.
  - Its manifest differs from the committed harness in two files only:
    `bench/campaign.sh` (how its `command` file quotes arguments) and
    `bench/summary.py` (the threshold and the mark). Neither is used by the
    runs or their records.
  - `bench/run.sh`, `bench/record.py`, `bench/timing.sh` and
    `bench/harness_hash.py` are the committed ones.
- **Commands:**
  - Floor:

    ```
    bench/campaign.sh start exp010-floor -t 3600 tlc:tuned -- design_fork:1,32 design_core:32 m_double_release:32
    ```

  - Injected: a script outside the harness ran in its own user unit, six
    times, with N:D = 1:30, 4:60, 16:60, 4:60, 1:30, 16:60. Each time it
    took the lock, waited until under one core was busy over 2 s, and ran:

    ```
    ( sleep 20; for i in 0..N-1: timeout D taskset -c i sh -c 'while :; do :; done' & ) &
    bench/run.sh --host rig --timeout 3600 --cpus 0-63 --mode tuned \
      --tag injected=yes --tag busy_threads=N --tag busy_s=D tlc design_core 32
    ```

## Raw data

- `2026-12-24-exp-010-floor.jsonl`: the floor, 22 records, 4 of them
  warm-ups.
- `2026-12-24-exp-010-injected.jsonl`: the injected runs, 6 records,
  tagged `injected=yes`, `busy_threads`, `busy_s`.

**Floor:**

| Configuration | Workers | Runs | Wall (s) | `others_cpu_s` | `others_cores` | `cpu_some_s` |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `design_fork` | 1 | 4 | 835.1–844.0 | 24.42–37.86 | 0.029–0.045 | 1.323–1.545 |
| `design_fork` | 32 | 6 | 14.20–16.06 | −0.09–0.36 | −0.006–0.024 | 0.012–0.015 |
| `design_core` | 32 | 6 | 113.04–117.34 | 1.78–4.74 | 0.015–0.041 | 0.043–0.050 |
| `m_double_release` | 32 | 6 | 1.97–2.08 | −0.10–−0.05 | −0.048–−0.025 | 0.005–0.008 |

**Injected**, `design_core` with 32 workers. The floor's median is 115.1 s,
over its 6 runs:

| Busy loop | Wall (s) | User (s) | `others_cpu_s` | `others_cores` | `cpu_some_s` |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1 thread, 30 s | 115.51 | 3,666 | 31.21 | 0.270 | 0.048 |
| 1 thread, 30 s | 115.35 | 3,653 | 35.71 | 0.310 | 0.047 |
| 4 threads, 60 s | 119.20 | 3,776 | 242.84 | 2.037 | 0.043 |
| 4 threads, 60 s | 121.04 | 3,837 | 242.15 | 2.001 | 0.049 |
| 16 threads, 60 s | 133.76 | 4,236 | 977.14 | 7.305 | 0.067 |
| 16 threads, 60 s | 136.86 | 4,343 | 963.98 | 7.044 | 0.047 |

## Analysis

- **`others_cpu_s` finds the injected load almost exactly.**
  - A loop on N threads for D seconds adds N × D seconds: 30 against 31
    and 36, 240 against 242 twice, 960 against 977 and 964.
  - The rest is the floor, 2 to 5 s on `design_core` with 32 workers.
- **The floor is small, and negative on short runs.**
  - Over 14 min the rest of an idle rig uses 24 to 38 s of CPU, 0.03 to
    0.045 cores.
  - On 2 s runs, the run's own time (GNU time, from `getrusage`) exceeds
    the machine's busy time (`/proc/stat`, counted in ticks) by up to
    0.1 s. The two are counted differently, and on a short run the gap is
    larger than the floor.
- **What interference costs.**
  - One busy thread for a quarter of a run cost nothing measurable.
  - Two cores' worth cost 4 to 5% of wall time, and 16 threads cost 16 to
    19%.
  - TLC's own user time rises with the load: 3,776 to 4,343 s against
    3,585 to 3,721 idle. Its workers lose SMT siblings to the loops, and
    each one does the same work more slowly.
- **The threshold: 0.1 cores.**
  - It is more than twice the highest floor value (0.045), so idle noise
    does not mark a cell.
  - It is under the smallest injected load (0.27), which did not yet
    change a run's time. A mark therefore means "the machine was shared:
    look", not "the time is wrong". `bench/summary.py` still counts a
    marked run in the median, and lists it under the tables.
  - On this data the mark falls on exactly the 6 injected runs.
- **The CPU pressure stall time is no detector here.**
  - It stayed at 0.043 to 0.067 s with every injected load, against 0.043
    to 0.050 s idle.
  - TLC with 32 workers leaves hardware threads free, so the loops took
    those, and no task waited in a run queue.
  - On one worker it is 1.3 to 1.5 s, which is TLC's own threads (garbage
    collector, JIT) contending on two hardware threads.
  - It stays in the records, since it would show a saturated machine, but
    `bench/summary.py` does not use it.

Open: the floor was measured on one quiet morning. If the other users'
daemons ever cross 0.1 cores, marks will appear on idle runs, and the
threshold would need data from such a day. Interference on a run that uses
every hardware thread (64 workers) was not injected.
