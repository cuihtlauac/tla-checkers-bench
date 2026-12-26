# Changelog

Newest first.

## 2026-12-26: Veil with Quint 0.35.1 (exp-013)

- Veil's 14 checkers were rebuilt with Quint 0.35.1 (Veil `57447722e7f2`,
  the same workspace; Quint's Lean library rebuilt once, 101 s with the
  first build). The cache holds, for each configuration, a cold build from
  `bench/veil_build_time.sh`, so the checkers timed are the builds timed:
  48.1 to 55.2 s, as under 0.35.0. Two of the 14 kept builds are slightly
  over the laptop's 0.3-core threshold (`m_epoch_reuse` 0.304,
  `m_wipe_on_destroy` 0.725) and no slower than the others; two of the four
  build runs were spoiled (another session's TLC; an unexplained slowdown).
  The 0.35.0 checkers are kept in `_runs/cache/veil-quint-0.35.0/`, on the
  laptop and on the rig.
- Admission on the laptop: 12 of 14 match. `design_secretmem` and
  `design_fallback` need more than 8 GiB; the user chose to let the rig's
  warm-ups check them, and all four matched.
- Campaign `veil-0.35.1` on the rig, the default matrix: 168 runs, all
  matching. Same states as 0.35.0 in every cell both ran, same speed
  (medians within -5.2 to +5.3%). New: one worker on `design_secretmem` and
  `design_fallback`, 565 and 571 s.
- exp-013 records it (lab notebook). The README's Veil rows, build time
  and figure are now 0.35.1's; `summary.py` (`5aff2c6`) keeps the versions
  apart, and `plot.py` draws the newest.
- `bench/admit.sh` passes `OOMPolicy=continue` to the capped scope, so a
  run killed at the cap is recorded as killed instead of leaving no record
  (`664a982`); `bench/veil_build_time.sh` no longer errors on an absent
  cache.
- "Méharée's generator reads only the constructs Oubliette uses" was true
  of db8d869, the commit exp-009 timed; its fixtures came at b6f707c. The
  README ties the claim to the commit timed; exp-009 stands.
- `checkers/veil.sh`'s header changed, so the harness hash is now
  `0c518eb2…`: the rig's copy (`bc4e30de…`, which the Veil and Méharée
  campaigns of the day ran) needs an rsync before its next campaign.

## 2026-12-25: Quint 0.35.1

- The `getOnlyElement` refusal was already fixed upstream:
  quint-co/quint#2131 (closing #1568), released in Quint 0.35.1, replaces
  `getOnlyElement`, `q::debug`, `foldr` and `allListsUpTo`, which Apalache
  does not implement, with Quint definitions before Apalache reads the
  spec. Nothing to report. Neutron DEX had failed on `q::debug`, not
  `getOnlyElement`.
- Quint is pinned at 0.35.1. The corpus, exported again from its own Quint
  sources (`OUBLIETTE=` a copy of `corpus/quint/`, since `../oubliette` has
  moved on), is byte for byte the same but for `SOURCE`'s Quint line, and
  `--check` matches all 14 configurations; `scripts/oracle.sh --rebuild`
  passes on the new `SHA256SUMS`.
- Veil's cached checkers stay those that Quint 0.35.0 built, and their runs
  still record it. 0.35.1 escapes `st`, which Oubliette's spec uses, in
  another way: a checker built now is another checker.
- The four specs re-surveyed under TLC (laptop, 8 workers, 180 s, not
  recorded): `backlog.md` has the counts. ConsensusAlg's `properValues`
  holds in 31 s; the others are too large as published.
- The harness hash changes: rsync the rig's copy before its next campaign.

## 2026-12-24: the oracle keeps `left` (PR 4)

- `scripts/oracle.sh` keeps `left` (TLC's states left on the queue) in
  `oracle/oubliette.json`, rebuilt with `--rebuild` from the same records,
  with no TLC rerun. The bench compares it nowhere (`bench/record.py`);
  Méharée's `scripts/compare.py` does. A review (Fable) found no defect:
  the rebuild reproduces the file byte for byte, and both oracle records of
  each configuration agree on `left`.
- The harness hash changes (`25ae74b1…`). The rig's copy was rsync'd the
  same day, with exp-011's and exp-012's changes: its hash matches the
  laptop's.
- A survey of Quint specs under TLC (laptop, not recorded) found no second
  model usable as published; `backlog.md` has what it found, and the
  user's decision that the corpus may hold instance modules written here.

## 2026-12-24: a threshold for the laptop (exp-012)

- exp-012 repeats exp-010's calibration on the laptop, with Veil builds
  beside busy loops: the measure is exact there too, but the laptop loses
  8% to 0.66 cores beside a build and 30% to 3.7, while its desktop
  session alone uses 0.085 to 0.273 cores.
- `bench/summary.py`: the mark's threshold is per host, 0.1 cores on the
  rig and 0.3 on the laptop (the smaller for any other host).
  `bench/veil_build_time.sh` marks a build over it.
- The harness hash changes again: rsync the rig's copy before its next
  campaign.

## 2026-12-24: Veil's compile times, on an idle laptop (exp-011)

- `bench/veil_build_time.sh` builds each configuration's Veil checker from
  a cold workspace, on the laptop: it moves Quint's kept checkers away,
  waits for an idle machine before each build, and runs the build in a
  transient systemd user scope whose cgroup counts all its CPU time (GNU
  time misses part of it). Its records go to `_runs/veil-rebuild/`, and
  `_runs/cache/veil` (the rig's checkers) stays untouched.
- `checkers/veil.sh`: the cache is `$VEIL_CACHE` (default unchanged). A
  configuration whose checker Quint's workspace still keeps is not built:
  Quint runs and touches the kept one, which the adapter took for a fresh
  build, recording Quint's start-up as `build_s` (exp-002's 5.2 s for
  `m_wipe_on_destroy`). It now copies a reused checker with no `build_s`.
- `bench/idle.sh`: the idle wait, out of `bench/timing.sh`, which sources
  it.
- exp-011: every build takes 50.4 to 54.2 s, whatever the configuration,
  against 111 to 206 s for the `design_*` configurations in exp-002, when
  the laptop was not idle. A fresh build is not byte for byte the cached
  checker. The README says 50 to 54 s for any configuration.
- The harness hash changes (`e375a549…`): rsync the rig's copy before its
  next campaign.

## 2026-12-24: the rig's runs, safer to trust (exp-010)

- `bench/campaign.sh`: a timed campaign runs `bench/timing.sh` in a
  transient systemd user unit (`bench-NAME`), so it outlives the session
  that started it. Any later session follows it with `status`,
  `log NAME -f` or `stop`, and finds its records, progress, log, command
  and harness manifest under `_runs/campaigns/NAME/`. Linger is on for the
  user on the rig (`loginctl enable-linger`, no admin needed).
- `bench/timing.sh`: from the idle wait to the end of each run it holds an
  exclusive `flock` on `$BENCH_LOCK` (default
  `~/.local/state/bench/rig.lock`, outside the checkout), so runs never
  overlap across campaigns; the wait is the tag `lock_wait_s`. It keeps a
  progress file (items planned and done, the current run and its phase)
  and prints a line per step; a stop says which run it lost.
- Every record now says what the rest of the machine did during the run
  (`others_cpu_s`, `others_cores` from `/proc/stat`; `cpu_some_s` from
  `/proc/pressure/cpu`) and which harness ran it (`harness.sha256`, from
  `bench/harness_hash.py`, reproducible with coreutils, and the git commit
  in a checkout). The rig's copy stays rsync'd: its hash is checked against
  the laptop's.
- exp-010 (rig) sets the threshold from data: idle, the rest of the
  machine uses at most 0.045 cores; injected busy loops show as N threads
  × D s almost exactly, and slow TLC by 4 to 5% at 2 cores, 16 to 19% at
  7; the CPU pressure stall time does not react. `bench/summary.py` ends a
  cell with `!` when a timed run had over 0.1 cores beside it, and lists
  those runs. Older records print as before.
- README ("Method", "Layout", "Running") and CLAUDE.md say how.

## 2026-12-23: Méharée, a tenth checker (exp-009)

- `checkers/meharee.sh`: Méharée, the author's own checker, compiles
  Oubliette's Quint sources to one OCaml checker per configuration and
  searches with TLC's algorithms. It is not released, so the adapter pins
  it by git commit and source hash (`MEHAREE_ROOT`, a checkout with no
  uncommitted change), builds it once per commit and configuration under
  `_runs/cache/meharee/`, and records the front end's and the
  configuration's build in the run that built it. It runs on the host;
  `bench/admit.sh` admits it there, under the container's memory cap. On
  the rig its opam switch and checkout are named to each run, as
  `scripts/rig-setup.sh` and the README say.
- Admitted on all 14 configurations (laptop) and timed on the default
  matrix (rig), 178 runs, all matching the oracle: the fastest on every
  `design_*` cell, 13 to 17 times TLC on `design_core`, 5.4 to 5.6 times
  on the counterexamples with 32 workers; on the mutants with 32 workers,
  3rd to 8th, its 0.1 s start-up most of its time. Its generator reads only the
  constructs Oubliette uses, which the README says wherever the numbers
  appear.
- The README's tables and figure have a Méharée row; `bench/plot.py`'s
  scale goes to 24× for it. The README says which checkers read the Quint
  sources rather than the TLA+ (Veil, Méharée), and that Méharée is not
  published, so its rows cannot be reproduced from outside yet.
- A review (Fable) of this change: the claims above narrowed to what the
  records show; exp-009 says why Méharée generates fewer states than TLC
  (TLC counts a successor once per true disjunct of an action's `\/`),
  and no longer cites laptop runs it has no records of.

## 2026-12-23: a review of the method and the results (exp-008)

- A review (Fable) found the checks claimed more than they checked. Every
  configuration has one invariant, `q_inv`, so on a violation "agrees with
  TLC" meant "found a violation". `bench/record.py` now also requires a
  counterexample no shorter than the oracle's, a shortest one; no recorded
  run changes status. Every non-TLC counterexample has exactly the shortest
  length; Manyan's, everystate's and warpspec's (rerun on the 13
  violations with the fixed parser) are TLC's very trace. The README and
  CLAUDE.md say what a violation is compared on.
- `bench/parse_tlc.py` cut action names at the first space (warpspec's
  `startOp(0, 0)` became `startOp(0,`, TLC's `<Initial predicate>`
  `Initial`); it reads the whole name now, without TLC's source location.
- The oracle's `corpus` field was the hash of the whole `SHA256SUMS`
  (from a harness before the first commit), and `scripts/oracle.sh`
  overwrote it with today's per-configuration hash, so it attested
  nothing. The oracle is rerun on all 14 configurations on today's corpus;
  `oracle.sh` keeps the run's hash and refuses one that is not today's.
- warpspec's documented `jit` and `rustc` backends (modes of
  `checkers/warpspec.sh` now) refuse all 14 configurations; only `auto` is
  timed, as before.
- Veil's checkers, built on the laptop and run on the rig, are plain x86-64
  (Lake's `relWithDebInfo`, no `-march`, no AVX instruction): no handicap.
- One pooling rule: every matching timed run of a cell, from exp-003,
  exp-004 and exp-007. Tuned TLC on `design_core` with 64 workers becomes
  113 s (10 runs), which moves that column's speed-ups by about 2%
  (tla-mc `-compile` 6.2×); `bench/plot.py` draws the figure from the same
  records.
- README: admission as it happened (Veil on the host, uncapped; three
  cells admitted on the rig); every mode in the `design_fork` table
  (Manyan `-jit`, both tlx modes, Diodor `--fingerprint`); the number of
  runs behind each median; `design_secretmem` and `design_fallback` as one
  search; tla-mc `-compile`'s memory, more than TLC's on the
  counterexamples; Veil's compile times; GiB; the figure's 32 workers on
  `design_fork`; TLC's default checkpoint.
- exp-006's two TLC outputs are in `lab/results/`, and the notebook's
  header says which entries have raw records.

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
