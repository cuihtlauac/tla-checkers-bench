# exp-012: interference on the laptop, and its threshold

## What

exp-010 calibrated `others_cores` on the rig, the rest of the machine's
CPU beside a run, and set the mark of `bench/summary.py` at 0.1 cores.
This experiment does the same on the laptop, with Veil builds of
`m_epoch_reuse` (`bench/veil_build_time.sh`, about 50 s each). Builds with
nothing beside them alternated with builds that had a busy loop on N
threads for 30 s, started 15 s into the script.
- **The measure is exact on the laptop too.** A loop on N threads for 30 s
  adds N × 30 s to `others_cpu_s`, plus 6 to 9 s: 36 s for 1 thread, 66
  and 69 s for 2, 127 s for 4, 247 s for 8.
- **The laptop is much more sensitive than the rig.**
  - 0.66 cores beside a build made it 8% slower.
  - 1.1 to 1.2 cores made it 12 to 14% slower, 2.1 cores 18%, 3.7 cores
    30%.
  - On the rig, 2 cores cost TLC with 32 workers 4 to 5%.
- **The laptop's floor, with its desktop session, is 0.085 to 0.273
  cores.** That covers 4 builds here and the 14 of exp-011, all at their
  normal time.
- **Its threshold: 0.3 cores.** It sits just above the floor, since no
  load tried above the floor was harmless. `bench/summary.py` now has a threshold
  per host: 0.1 on the rig, 0.3 on the laptop, and the smaller for any
  other host. `bench/veil_build_time.sh` marks a build over it.

## Why

exp-011 ran on the laptop. Its builds had 0.10 to 0.27 cores beside them,
and 13 of the 14 were over the rig's 0.1. They looked shared when they were
not. The user asked for a laptop threshold, and exp-010's method sets one
from data: a floor, and known loads.

A dry run before exp-011 also left a doubt. It recorded only 0.35 cores
beside a build 31% longer than usual, while another session ran Méharée on
the laptop. That needed a check of the measure against a known load on the
laptop.

## Provenance

- **Date:** 2026-12-24, 08:05 to 08:16 UTC.
- **Host:** the laptop, as in exp-011 (12th Gen Intel Core i7-1260P, 16
  threads, 15.2 GiB, kernel 7.0.0-48-generic), on AC, power profile
  "balanced". A desktop session, a browser and Claude sessions were open.
- **Toolchain:** as in exp-011 (Quint 0.35.0, Node v22.22.1, Veil
  `57447722e7f2`, Lean v4.35.0).
- **Code:** commit `0d1a930`, clean. Every record's `harness.sha256` is
  `e375a5496d055845df90b21d269d2f8598032731f92b30e4dc824a43744c2090`.
  The threshold change came after the runs; it does not touch what they
  ran or recorded.
- **Command:** a driver outside the harness, run once, with N:D = 0:0,
  1:30, 0:0, 2:30, 0:0, 4:30, 0:0, 8:30, 1:30, 2:30. For each pair it ran:

  ```
  ( sleep 15; for i in 1..N: timeout D sh -c 'while :; do :; done' & ) &
  bench/veil_build_time.sh m_epoch_reuse
  ```

  It then added to the record the tags `busy_threads`, `busy_s`,
  `busy_start_s`, and the count of Méharée processes (`main.exe`) before
  and after the build. The loops were not pinned. Each run of the script
  waits for an idle machine (`bench/idle.sh`) before its build, so the
  loop starts at most 13 s into the build, 13 s when that wait takes 2 s.

## Raw data

`2026-12-24-exp-012-laptop-interference.jsonl`: 10 records, those of
`bench/veil_build_time.sh` plus the tags. Two of the 10 are not what was
planned:
- **#1** was to have nothing beside it. Another session's Méharée was
  running (`other_bench_before` and `_after` are 1), and the measure caught
  it.
- **#2** had its loop run before the build, not during it. The script's
  idle wait held the build 81 s, while Méharée finished and then while the
  loop ran, so the loop was over before the build started. It counts as a
  floor build.

| # | Beside the build | Build (s) | Scope CPU (s) | `others_cpu_s` | `others_cores` | vs floor |
| ---: | --- | ---: | ---: | ---: | ---: | ---: |
| 1 | Méharée (another session) | 58.0 | 73.97 + 6.60 | 147.42 | 2.502 | +16% |
| 2 | nothing (loop before it) | 51.2 | 65.43 + 6.78 | 7.38 | 0.142 | |
| 3 | nothing | 50.4 | 64.46 + 6.38 | 6.30 | 0.123 | |
| 4 | 2 threads × 30 s | 56.0 | 73.16 + 7.18 | 68.87 | 1.213 | +12% |
| 5 | nothing | 50.0 | 64.29 + 6.15 | 4.64 | 0.091 | |
| 6 | 4 threads × 30 s | 59.2 | 81.49 + 7.09 | 126.65 | 2.112 | +18% |
| 7 | nothing | 50.0 | 64.51 + 6.21 | 4.31 | 0.085 | |
| 8 | 8 threads × 30 s | 65.4 | 85.67 + 7.24 | 246.85 | 3.727 | +30% |
| 9 | 1 thread × 30 s | 54.3 | 70.17 + 6.58 | 36.22 | 0.657 | +8% |
| 10 | 2 threads × 30 s | 57.1 | 74.74 + 6.48 | 66.22 | 1.145 | +14% |

"vs floor" is against 50.2 s, the median of the four floor builds here
(50.0 to 51.2 s).

## Analysis

- **`others_cpu_s` finds the load on the laptop as on the rig.**
  - N × 30 s of loop shows as N × 30 s plus 6 to 9 s, against the floor
    builds' 4.3 to 7.4 s.
  - The dry run of exp-011 that recorded 0.35 cores beside a 68 s build is
    not explained by a fault of the measure. Its records were discarded,
    and Méharée's runs were short and came and went, so what overlapped
    that build is not known.
- **The laptop loses time to small loads.**
  - One busy thread costs a build that uses about 1.4 cores 8%. The build's
    own user time rises too: 70 to 86 s loaded, against 64 to 65 s idle. The work
    is the same, and it runs slower.
  - The likeliest cause is the shared power and turbo budget of a mobile
    CPU, which one more busy core lowers for all. This run does not show
    it: frequencies were not recorded.
  - The rig, with 32 cores and a server's power budget, lost 4 to 5% to 2
    cores.
- **The threshold: 0.3 cores.**
  - The floor reaches 0.273 cores (exp-011's `m_no_child_check`, at a
    normal 51.9 s). 0.3 is above every idle build of 18.
  - The smallest load tried, 0.66 cores, already cost 8%. The threshold
    therefore cannot be "more than twice the floor" (0.55) as on the rig,
    since that would let loads through that are known to cost time.
  - On this data it marks the 6 loaded builds and #1, and none of the 18
    idle ones (4 here, 14 in exp-011).
- **The idle wait cannot see a job that comes and goes.** Another
  session's Méharée runs, a few seconds to a minute each, started between
  the script's idle checks: in all three of exp-011's dry runs and once
  here (#1).
  The measure in each record catches it afterwards, and the mark now
  flags it. Nothing prevents it, since such a job does not take
  `$BENCH_LOCK`.

Open: loads between the floor and 0.66 cores were not tried, so how much a
build loses at 0.3 to 0.6 cores is not known. Each loaded build was run
once or twice. The cause of the laptop's sensitivity (power, turbo, or the
build sharing a core with a loop) was not measured.
