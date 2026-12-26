# Lab notebook

One entry per recorded experiment, oldest first. Each links to its file in
`results/`; an experiment that ran something has its raw records beside it
(JSON lines, one per run, as `bench/run.sh` wrote them, or the checker's
own output for a run outside the harness). exp-005 is a reading of
exp-003's records, with none of its own. Results files are append-only: a
correction is a new entry that links to the one it supersedes.

- 2026-12-20, exp-001: the oracle, TLC 1.8.0 on one worker over the 14
  configurations (rig). [results/2026-12-20-exp-001-oracle.md](results/2026-12-20-exp-001-oracle.md)
- 2026-12-20, exp-002: admission, seven third-party checkers and Veil on 13
  configurations (laptop): no wrong answer; TLA-ts refuses all, Diodor three.
  [results/2026-12-20-exp-002-admission.md](results/2026-12-20-exp-002-admission.md)
- 2026-12-20 to 22, exp-003: timing, 13 modes, 1,184 runs (rig): tla-mc
  `-compile` fastest from 32 workers on, Veil on 1 and 8, warpspec over ten
  times slower than TLC.
  [results/2026-12-20-exp-003-timing.md](results/2026-12-20-exp-003-timing.md)
- 2026-12-22, exp-004: TLC on `design_core` with 64 workers, rerun beside a
  process sampler (rig): its slow runs are TLC's own work, not another
  user's. [results/2026-12-22-exp-004-tlc-64-workers.md](results/2026-12-22-exp-004-tlc-64-workers.md)
- 2026-12-22, exp-005: exp-003's counterexample runs, by states explored:
  TLC on many workers stops after a third of the states the others explore,
  slower per state than five of them.
  [results/2026-12-22-exp-005-counterexample-search.md](results/2026-12-22-exp-005-counterexample-search.md)
- 2026-12-22, exp-006: TLC to a fixed depth on `design_fork` (rig): 5,162,914
  states up to depth 15, 8,706,328 up to 16; the oracle's 5,183,425 is where
  TLC stops, 20,511 states into depth 16, which supersedes exp-005's reading.
  [results/2026-12-22-exp-006-design-fork-levels.md](results/2026-12-22-exp-006-design-fork-levels.md)
- 2026-12-22, exp-007: TLC as Quint runs it on every cell of TLC tuned, and
  TLC tuned on the counterexamples with 64 workers (rig): 2 to 18% slower on
  `design_core`, with a third to a half of the memory; slower on the
  counterexamples with 32 workers, faster with 64. On several workers TLC,
  however run, often returns a counterexample longer than the shortest.
  [results/2026-12-22-exp-007-tlc-as-quint-runs-it.md](results/2026-12-22-exp-007-tlc-as-quint-runs-it.md)
- 2026-12-23, exp-008: a review's corrections (rig): the oracle rerun on
  today's corpus reproduces exp-001; a violation is now also compared on
  the counterexample's length, and every non-TLC one is a shortest one;
  warpspec's `jit` and `rustc` backends refuse all 14 configurations;
  Veil's checkers are generic x86-64; one pooling rule (TLC tuned on 64
  workers: 113 s). Supersedes exp-001, exp-006 and exp-007 on those points.
  [results/2026-12-23-exp-008-review-corrections.md](results/2026-12-23-exp-008-review-corrections.md)
- 2026-12-23, exp-009: Méharée, the author's own checker compiled from
  Quint, admitted on all 14 configurations (laptop) and timed on the
  default matrix, 178 runs (rig): the fastest on every `design_*` cell, 13
  to 17 times TLC on `design_core` and 5.4 to 5.6 on the counterexamples
  with 32 workers, 3rd to 8th on the mutants with 32; its generator reads
  only the constructs Oubliette uses.
  [results/2026-12-23-exp-009-meharee.md](results/2026-12-23-exp-009-meharee.md)
- 2026-12-24, exp-010: interference during a run, now in every record
  (rig): on an idle machine the rest of it uses at most 0.045 cores; a
  busy loop shows as N threads × D s almost exactly, 2 cores of it slow
  TLC on 32 workers by 4 to 5%, 7 by 16 to 19%; the CPU pressure stall
  time does not react. `bench/summary.py` marks runs over 0.1 cores.
  [results/2026-12-24-exp-010-interference.md](results/2026-12-24-exp-010-interference.md)
- 2026-12-24, exp-011: Veil's build times on an idle laptop: 50.4 to 54.2 s
  for every configuration, against 111 to 206 s for the `design_*` ones
  under load in exp-002; exp-002's 5.2 s for `m_wipe_on_destroy` was Quint
  reusing a kept checker, which `checkers/veil.sh` now detects.
  [results/2026-12-24-exp-011-veil-build.md](results/2026-12-24-exp-011-veil-build.md)
- 2026-12-24, exp-012: interference on the laptop (Veil builds with busy
  loops): the measure is exact there too, but 0.66 cores beside a build
  cost 8%, 3.7 cores 30%; the idle floor is 0.085 to 0.273 cores, so the
  laptop's threshold is 0.3 (the rig keeps 0.1).
  [results/2026-12-24-exp-012-laptop-interference.md](results/2026-12-24-exp-012-laptop-interference.md)
- 2026-12-25 to 26, exp-013: Veil's checkers rebuilt with Quint 0.35.1,
  admitted (laptop) and timed on the default matrix, 168 runs (rig): all
  match the oracle, with the same states as 0.35.0's in every cell both
  ran, the same speed (medians within -5.2 to +5.3%) and the same build
  time (48.1 to 55.2 s); one worker on `design_secretmem` and
  `design_fallback`: 565 and 571 s.
  [results/2026-12-25-exp-013-veil-quint-0.35.1.md](results/2026-12-25-exp-013-veil-quint-0.35.1.md)
