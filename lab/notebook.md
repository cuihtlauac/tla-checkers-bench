# Lab notebook

One entry per recorded experiment, oldest first. Each links to its file in
`results/`, which holds the raw records (JSON lines, one per run, as
`bench/run.sh` wrote them) beside it. Results files are append-only: a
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
