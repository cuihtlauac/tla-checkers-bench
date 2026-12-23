# Changelog

Newest first.

## 2026-12-23: Apache License 2.0

- `LICENSE`: the Apache License 2.0, for the whole repository; the README's
  "License" section says so. It is the license of the Apalache modules the
  corpus already carries.

## 2026-12-22: TLC as Quint runs it, on every cell

- exp-007: the TLC cells exp-003's matrix left out, 170 runs: TLC as Quint
  runs it on `design_core` with 1, 8 and 32 workers, on `design_fork` with
  1 and on the violating configurations with 32; tuned TLC on those with
  64. Then a check of the two doubtful cells, both ways back to back beside
  a process sampler, 46 runs. All match the oracle.
- As Quint runs it (Apalache's TLC, Java's default collector), TLC takes 2
  to 18% longer than tuned on `design_core`, with a third to a half of the
  memory. On the `design_*` counterexamples it takes 9 to 16% longer with
  32 workers and 10 to 24% less with 64. The README's "within 4% of the
  tuned TLC" rested on one cell; corrected, and its tables filled in.
- Counterexample length: on 64 workers both ways of running TLC return one
  longer than the shortest on the `design_*` configurations (6 and 5 of 36
  runs), not only Quint's, as exp-005 read it. On the mutants TLC on 32
  and 64 workers does so in 168 of 240 runs. The README says so.

## 2026-12-22: what `design_fork`'s count counts

- exp-006: TLC on one worker, with a depth constraint and no invariant,
  counts 5,162,914 states of `design_fork` up to depth 15 and 8,706,328
  up to 16. The oracle's 5,183,425 is every state up to depth 15 plus the
  20,511 TLC found at depth 16 before it stopped at the violation, not
  "the states up to the violating depth". The four checkers that report it
  exactly on 32 workers stop at TLC's own stopping state. The README's
  counterexample section is corrected; exp-005's reading is superseded on
  that point; Veil's 8.76 M is all of depth 16 and some more.

## 2026-12-22: the README's figure, and TLC's counterexample search

- `bench/plot.py` draws the README's figure from exp-003's records
  (`figures/speedup-light.svg`, `-dark.svg`, a `<picture>` that follows the
  reader's colour scheme): each checker's speed-up over TLC, on one worker
  and on all 64 threads, for `design_core` and for `design_fork`'s
  counterexample. Colours from the dataviz reference palette, validated as
  an ordinal pair in each mode. `bench/summary.py`'s medians are now a
  function (`cells`) both scripts use; its output is unchanged.
- exp-005, a second reading of exp-003's records: on 32 workers TLC stops
  after 36 to 38% of the states the other checkers explore before the
  depth-16 counterexample, and is slower per state than five of them; that
  is why it is second there. TLC as Quint runs it twice returned a
  counterexample longer than the shortest. The README says so (a headline,
  states explored and rate in the counterexample table).

## 2026-12-22: timing done, results recorded, ready to publish

- Timing on the rig (exp-003): 1,184 runs, 2026-12-20 14:49 to 2026-12-22
  04:31 UTC, reruns included; 1,166 match the oracle, the rest are
  Diodor's 12 refusals and six runs stopped at 1 h; no wrong answer. The
  rig's runs stand as admission for what the laptop did not admit (the
  user's decision).
- Lab notebook (`lab/`): the oracle (exp-001), admission (exp-002),
  timing (exp-003) and TLC's slow runs on 64 workers (exp-004), each with
  its raw records; the user chose to keep every record.
- TLC's slow runs on 64 workers (exp-004): rerun with `top` every 5 s, 2 of
  6 slow again (138 and 141 s against 108 to 114 s) with no other process
  above 5% of a core: TLC itself does about 30% more user-mode work in
  those runs. Correction to the 2026-12-20 entry: on several workers TLC's
  reported depth for `design_core` is 41, 42 or 43 from run to run (8, 32
  and 64 workers), not "42, once 41".
- README: results (correctness, `design_core` against workers, F1's
  counterexample, the mutants, what they mean for a Quint user), method as
  run, layout, and how to run each step on which machine.
- For publication as `tla-checkers-bench` (the user's choice of name; the
  old one named one of the checkers under test): no home path or hostname
  in the files (`scripts/export-corpus.sh` finds Oubliette beside this
  checkout by default), `corpus/LICENSE-apalache` for Apalache's two
  modules (written by the export; no configuration's hash changes), the npm
  package and the container image renamed.

## 2026-12-20: the project

- Candidate checkers surveyed and chosen (README, "Checkers"); Quint 0.35.0
  pinned (`package.json`).
- How Quint runs TLC, read from its source (`dist/src/tlc.js`): the `.cfg`
  is `INIT q_init`, `NEXT q_step`, `INVARIANT q_inv`; TLC runs with
  `-deadlock` (no deadlock check), `-workers auto`, `-Xmx8G -Xss515m`, from
  Apalache's jar.
- Corpus exported (`scripts/export-corpus.sh --check`): each of the 14
  modules and `.cfg` is byte for byte what `quint verify --backend tlc` hands
  to TLC; the Quint sources and invariants in `corpus/quint/` for Veil. A
  second export (`CORPUS=_runs/corpus-again`) gives the same `SHA256SUMS`.
- Harness: `bench/run.sh` (one run, one record), adapters for TLC, tlx,
  tla-mc, warpspec, everystate, Diodor, Manyan, TLA-ts and Veil
  (`checkers/`), the checkers' container (`checkers/Containerfile`, no
  network, memory cap), `bench/admit.sh`, `bench/rescore.py`,
  `bench/timing.sh`, `scripts/rig-setup.sh`.
- How Quint runs Veil, read from its source (`dist/src/veil.js`): the
  compiled checker takes "cores 20 1" and stops when its stdin closes; it
  reports `distinctStates`, `diameter` (transitions: TLC's depth minus one)
  and `explored_states`.
- Findings so far (`findings/`): TLA-ts rejects `Apalache.tla` (a RECURSIVE
  operator with an operator parameter), so every configuration; Diodor
  rejects `ApaFoldSet` (Quint's `fold`), so `design_core` among three; tlx's
  default mode spends 80 s and 11 GB on state projection that applies
  nothing (`-noproject`: 1.6 s).
- Oracle (`oracle/oubliette.json`), TLC 1.8.0 on one worker, on the rig
  (TLC's 8 GB heap beside the container build pushed the laptop into swap;
  counts do not depend on the machine): `design_core` holds, 2,796,770
  distinct states, depth 41 (Oubliette's README says 42, from TLC on 16
  workers, whose reported diameter "might differ across runs");
  `design_fork` 5,183,425 states, `design_secretmem` and `design_fallback`
  9,992,420, all F1 at depth 16; each mutant breaks its invariant (depth 3
  to 8). 50, 14 and 26 min on one worker.
- Admission on the laptop (`_runs/admission.jsonl`, `bench/rescore.py`), 4
  workers, 8 GB cap, 13 of 14 configurations: everystate, Manyan (both
  modes), tla-mc (both), tlx `-tlc` and Veil match the oracle on every one
  they ran; warpspec timed out (30 min) on `design_secretmem` and
  `design_fallback` and took 1,337 s on `design_fork` (others 75 to 430 s);
  Diodor was killed at the cap or timed out on the three `design_*`
  violations; TLA-ts rejected all. Claude Code stopped admission when the
  laptop ran out of memory (Veil, uncapped on the host, took 9.2 GB on
  `design_secretmem`); the rest is left to the rig's runs, by decision, and
  `bench/admit.sh` now caps Veil too.
- Depth conventions, checked on a counterexample (the smallest mutant) and
  on a completed search (`design_core`): Veil's diameter is TLC's depth
  minus one in both cases (3 for 4; 40 for 41), tla-mc's "Depth" only on a
  counterexample (3 for 4; 41 for 41). The tla-mc adapter added one to both
  and so reported a false mismatch on `design_core` on the rig; fixed.
- `design_core`'s depth is 41: TLC on 8, 32 and 64 workers printed 42 (once
  41), always with 2,796,770 states, as TLC documents ("the reported
  diameter might differ across runs"); TLC on one worker and every other
  checker give 41. Oubliette's README and changelog said 42 (TLC on 16
  workers): corrected there. TLC on several workers is now compared on
  distinct states only (`tool_compare` in `checkers/tlc.sh`); no
  multi-worker miscount of states (tlc-020) on this corpus.
- Rig: toolchains and pinned checkers in user space (`scripts/rig-setup.sh`),
  every mode matching the oracle on a mutant there. Timed runs pin N
  workers to N whole cores with their SMT siblings.
