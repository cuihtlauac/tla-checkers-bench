# exp-011: Veil's compile times, on an idle laptop

## What

Each of the 14 configurations' Veil checkers was built once more from a
cold workspace, on the laptop with nothing else running, by
`bench/veil_build_time.sh`. Every build took **50.4 to 54.2 s**: 51.3 to
54.2 s for a `design_*` configuration and 50.4 to 52.8 s for a mutant. Veil's
build time does not depend on the configuration.

The figures in the README were from the laptop's builds at the time of
exp-002's admission. They were 111 to 206 s for a `design_*` configuration,
49 to 64 s for a mutant, and 5.2 s for `m_wipe_on_destroy`. Two of them were wrong:
- **The `design_*` builds were 2.2 to 3.8 times too long.** The laptop was
  not idle during admission.
- **The 5.2 s was not a build.** Quint keeps the last 4 checkers in its
  workspace and, for a spec it kept, runs the kept checker instead of
  building one. It touches that checker's directory when it does
  (`usedChecker`, `node_modules/@informalsystems/quint/dist/src/veil.js`).
  The adapter, which takes the newest directory, newer than its build
  directory, for the checker just built, took that reuse for a build. It
  recorded Quint's start-up as `build_s`. The cached checker of
  `m_wipe_on_destroy` was written at 11:44 UTC on 2026-12-20, ten minutes
  before admission's first Veil run, by an invocation whose log is gone. A
  reuse is the explanation consistent with the code and the time. A reuse
  reproduced after this run took 3.5 s.
  `checkers/veil.sh` now detects a reuse: it copies the checker and records
  no `build_s`.

## Why

The backlog asked for it: the README's figures said they were measured
under load, and the rig cannot rebuild, since it has neither Quint nor Lean
and runs the laptop's checkers. A Quint user's cold wait for Veil is the
build plus a run, so the build time is part of the comparison with the
other checkers (tla-mc `-compile`: about 19 s; Méharée: 5.6 s on the rig).

## Provenance

- **Date:** 2026-12-24, 06:40:07 to 06:53 UTC.
- **Host:** the laptop (12th Gen Intel Core i7-1260P, 16 threads,
  15.2 GiB, kernel 7.0.0-48-generic), on AC, power profile "balanced"
  (power-profiles-daemon); what profile exp-002 ran under was not recorded.
- **Toolchain:** Quint 0.35.0 on Node v22.22.1; Veil `57447722e7f2`; Lean
  `leanprover/lean4:v4.35.0` (the workspace's `lean-toolchain`).
- **Code:** this change before commit.
  - Every record's `harness.sha256` is
    `724a1bbe93ef14fa3d1c26b92489a48c33bbde37081accdfe295a2d8a7ad30d2`
    (`git`: `ae4d257088e1-dirty`).
  - The committed harness differs from it in `checkers/veil.sh` only: the
    reuse detection above, added after this run. A build that is not a
    reuse runs the same code, and none of the 14 was one. Checked: the
    committed tree with that change taken out hashes to `724a1bbe…`; with
    it, to
    `e375a5496d055845df90b21d269d2f8598032731f92b30e4dc824a43744c2090`.
- **Command:** `bench/veil_build_time.sh` (all 14 configurations, in the
  order of `corpus/quint/INVARIANTS`), exit status 0.
  - It holds `$BENCH_LOCK` throughout.
  - It first moved the workspace's kept checkers away, so that every build
    was cold.
  - It waits, before each build, until under one core is busy over 2 s
    (`bench/idle.sh`, as for a timed run).
  - It runs each build in a transient systemd user scope. Its cgroup counts
    every process of the build; GNU time, tried first, missed part of
    them.
  - Each build went into `_runs/veil-rebuild/<stamp>/`. `_runs/cache/veil`
    (the rig's checkers) was unchanged: same sha256 of every checker and
    `build_s` before and after.

## Raw data

`2026-12-24-exp-011-veil-build.jsonl`, one record per build; the fields are
described in the header of `bench/veil_build_time.sh`. In the table:
- *Build* is `build_s`: from `quint verify`'s start until the checker it
  built starts, what a Quint user waits.
- *Scope* is the scope's wall time, to Quint's exit, and its CPU time, user
  plus system.
- *Others* is `others_cores`, the rest of the machine over the scope's wall
  time.
- *exp-002* is the cached `build_s` this run replaces.

| Configuration | Build (s) | Scope wall (s) | Scope CPU (s) | Peak (MiB) | Others (cores) | exp-002 (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `design_core` | 54.2 | 55.02 | 68.68 + 8.20 | 2,762 | 0.227 | 205.5 |
| `design_fork` | 52.7 | 53.49 | 66.89 + 7.47 | 2,412 | 0.173 | 159.8 |
| `design_secretmem` | 51.6 | 52.47 | 67.02 + 6.99 | 2,434 | 0.104 | 190.2 |
| `design_fallback` | 51.3 | 52.14 | 66.47 + 7.03 | 2,519 | 0.128 | 110.8 |
| `m_wipe_on_destroy` | 51.5 | 52.29 | 64.84 + 7.18 | 2,493 | 0.102 | 5.2 |
| `m_epoch_reuse` | 50.4 | 51.24 | 64.79 + 6.53 | 2,457 | 0.138 | 49.2 |
| `m_plain_fresh_release` | 50.8 | 51.64 | 64.63 + 7.24 | 2,405 | 0.098 | 63.4 |
| `m_no_atfork` | 51.3 | 52.08 | 64.83 + 7.40 | 2,520 | 0.110 | 63.6 |
| `m_blocking_exit_lock` | 51.0 | 51.86 | 65.13 + 6.52 | 2,465 | 0.142 | 55.3 |
| `m_no_child_check` | 51.9 | 52.70 | 65.84 + 7.80 | 2,510 | 0.273 | 60.6 |
| `m_export_after_destroy` | 51.5 | 52.31 | 65.12 + 7.31 | 2,523 | 0.126 | 61.4 |
| `m_bytes_generator` | 51.7 | 52.48 | 64.81 + 7.62 | 2,534 | 0.142 | 49.7 |
| `m_unlocked_headers` | 52.8 | 53.57 | 66.66 + 8.12 | 2,411 | 0.199 | 63.6 |
| `m_double_release` | 51.3 | 52.04 | 65.25 + 6.85 | 2,324 | 0.130 | 49.4 |

Before each build the machine had 0.24 to 0.78 cores busy, and the idle
wait was 2 s (4 and 10 s for the last two).

## Analysis

- **One build costs about 51 s, whatever the configuration.**
  - The spread is 50.4 to 54.2 s. The longest is `design_core`, the first
    build of the run, so this run cannot tell its 2 to 3 s more from a
    first-build effect.
  - A build uses about 1.4 cores on average (72 to 77 s of CPU over 51 to
    55 s), and up to 2.7 GiB in its cgroup, page cache included.
- **The laptop was as idle as it gets.**
  - Its floor is higher than the rig's: a desktop session, a browser and
    this Claude session. The rest of the machine used 0.10 to 0.27 cores
    during the builds, so all but one exceed `bench/summary.py`'s 0.1
    (calibrated on the rig).
  - exp-010 found that 0.27 cores beside a run did not change its time.
- **The old `design_*` figures were inflated by load; the mutants' old
  figures were close.**
  - exp-002's mutant builds (49.2 to 63.6 s) were within 13 s of these,
    either way: 3 of them were 1.2 to 2.0 s shorter.
  - Its `design_*` builds were 59 to 151 s longer.
  - Admission ran its checkers one at a time, but exp-002 records the laptop
    as not idle: the oracle's export and a container build ran at times.
    `design_core`'s and `design_fallback`'s checkers were built outside
    admission's records. What ran beside each build was not recorded.
- **Three dry runs before this one were discarded, not recorded.** Another
  session was running Méharée with 8 workers on the laptop between its
  short runs, which the idle wait does not see. They took 61.1 to 68.0 s,
  with 0.35 to 2.1 cores beside them, against 50.4 and 51.7 s for the same
  two configurations here.
- **A fresh build is not byte for byte the cached checker.** None of the
  14 has the sha256 of the checker in `_runs/cache/veil` that the rig ran.
  The rig's checkers therefore cannot be checked against a rebuild by hash.
  They were admitted on their own outputs (exp-002, and their first runs
  on the rig).

Open: the builds' variance. Each configuration was built once; the 14 builds
together vary by 3.8 s, which bounds the per-configuration noise only if
the configurations cost the same.
