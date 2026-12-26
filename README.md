# tla-checkers-bench

Does a TLA+ model checker other than TLC check Quint models correctly, and
faster? This benchmark runs ten checkers on a Quint model, Oubliette's (a
design for keeping secrets out of reach between calls, whose Quint sources
are in `corpus/quint/`): eight on the TLA+ Quint generates from it, two
(Veil, Méharée) on the Quint sources themselves. TLC is both the oracle and the
baseline. The results are the evidence behind a future TLA+ model-checking
skill.

## The question

Between October and December 2026 about ten new TLA+ model checkers
appeared, each claiming 3× to 4,600× TLC's speed. Every figure is its
author's, on hand-written tlaplus/Examples specs. TLA+ generated from Quint
is different: Apalache's `Variants` module makes a variant a function from
its one tag string, so a state variable holds functions of different
domains, and an `Apalache.tla` with recursive operators comes along. So the
first question is which checkers accept such a spec and give TLC's answer,
and only then which is faster.

## Checkers

| Checker | Version | Kind |
| --- | --- | --- |
| TLC (oracle, baseline) | tla2tools 1.8.0; and the TLC inside Apalache 0.62.4 that Quint runs | Java, explicit state, fingerprints and queue on disk |
| tlx (tlaplus-x/tlx) | 0.3.2 | Rust: interpreter, Cranelift JIT or generated C |
| tla-mc (ddalton/tla-mc) | 0.4.3 | Rust: interpreter, closures, or generated Rust |
| warpspec | 0.4.0 | Rust: interpreter, then Cranelift JIT (CPU only here) |
| Manyan | 0.31.1 (git `f12c2ae`) | C11 interpreter, optional JIT through cc |
| Diodor | 0.2.0 (git `9c6007a`) | Rust: AST and bytecode VM, exact state identity |
| TLA-ts | npm `tla` 0.0.23 | TLC reimplemented in TypeScript |
| everystate | 0.4.13 | Rust interpreter |
| Quint's Veil backend | Quint 0.35.1 (0.35.0 before exp-013), Veil `57447722e7f2` | compiled checker on Quint directly |
| Méharée (the author's own, unreleased) | commit `db8d869f0583`, sources `fd930e75955d6ab8`; front end on Quint 0.35.0 | OCaml checker compiled from Quint directly, TLC's search |

Left out, each for a reason: tlx for Elixir (a front end that runs TLC);
tlaplusplus (silent soundness bugs found as late as v1.2.34, October 2026);
tla-rs by bbcvc (3 stars, in memory only, checked only against recorded TLC
output); quint-check (archived 2026-12-09; it ran TLA-ts); Apalache's bounded
mode (already too slow on this encoding, and a different question); the
tla-mc forks; warpspec on GPU (no NVIDIA GPU here).

## Corpus

Oubliette's 14 short configurations (`corpus/oubliette/`), exported from
Quint 0.35.1 through Apalache 0.62.4 by `scripts/export-corpus.sh` (0.35.0
exported the same TLA+):

- `design_core`: the core holds (`safety`), exhaustively: 2,796,770
  distinct states, depth 41;
- `design_fork`, `design_secretmem`, `design_fallback`: break
  `childNoInheritedUse` (Oubliette's finding F1) at depth 16, after 5.2 to
  10 million distinct states. `design_secretmem` and `design_fallback`
  give TLC the same counts (9,992,420 distinct states, 93,248,144
  generated) and the same trace, and every checker counts them alike: as
  evidence of speed they are one configuration, not two;
- ten mutants `m_*`: each breaks its invariant, at depth 3 to 8.

Each configuration is a directory with the module, its `.cfg` (`INIT
q_init`, `NEXT q_step`, `INVARIANT q_inv`, `CHECK_DEADLOCK FALSE`, as Quint
runs TLC with `-deadlock`), and Apalache's `Apalache.tla` and `Variants.tla`
(Apache License 2.0, `corpus/LICENSE-apalache`). Each module is byte for byte
what `quint verify --backend tlc` hands to TLC. `corpus/SOURCE` records the
hashes of the Quint sources and the tool versions, `corpus/SHA256SUMS` the
exported files.

## Method

1. Oracle: TLC 1.8.0 on one worker (multi-worker TLC can miscount distinct
   states: tlc-020 in Konnov's "Who Checks the Model Checkers", arXiv
   2612.06013), into `oracle/oubliette.json`.
2. Admission, on the laptop (Intel i7-1260P, 15.2 GiB): the checkers on
   the 13 configurations but `design_core`, 4 workers, 30 min per run, in a
   container without network capped at 8 GiB; Veil on the host, uncapped
   then (`bench/admit.sh` caps it now); Méharée on the host, capped, on
   all 14. The cells the laptop did not run
   (`design_core`, Veil on `design_fallback`, tla-mc `-compile` on
   `m_double_release`) were admitted by their first matching run on the
   rig. Veil's checkers rebuilt with Quint 0.35.1 (exp-013): 12 on the
   laptop under the cap; `design_secretmem` and `design_fallback`, which
   need more than 8 GiB on 4 workers, by their warm-ups on the rig. A run
   matches when its verdict and violated invariant equal the oracle's and
   its counterexample is no shorter than the oracle's (a shortest one: TLC
   on one worker searches breadth-first); on
   `design_core`, when its distinct states and depth equal the oracle's.
3. Timing, on the rig (AMD EPYC 7502P, 32 cores, 64 threads, 503.5 GiB):
   `design_core` on 1, 8, 32 and 64 workers, `design_fork` on 1 and 32, the
   other violating configurations on 32, TLC as Quint runs it on 64; then
   TLC as Quint runs it on the cells of TLC tuned, and TLC tuned on the
   violating configurations on 64. Méharée as `bench/timing.sh` does by
   default: `design_core` on 1, 8, 32 and 64 workers, every other
   configuration on 1 and 32. N workers are pinned to N whole cores; a
   warm-up, then 5 timed runs (3 past 2 min, 1 past 20 min), 1 h per run (2
   h for TLC as Quint runs it on one worker), each started on an idle
   machine. Since exp-010, runs never overlap, from any campaign (a lock),
   and each record says what the rest of the machine did during the run
   (its CPU time and the CPU pressure stall time) and which harness ran it
   (the hash of `bench/`, `checkers/`, `scripts/` and the oracle,
   `bench/harness_hash.py`); `bench/summary.py` marks the cells where a
   run shared the machine: over 0.1 cores beside it on the rig (exp-010),
   0.3 on the laptop, whose desktop session alone uses up to 0.27
   (exp-012).

A run that does not match the oracle is a mismatch, never a timing. Times
are wall times of the whole process, start-up included; a checker's build
for a spec (tla-mc `-compile`, Veil, Méharée) is left out: it happens in
the warm-up and is cached. TLC keeps its other defaults, among them a
checkpoint every 30 min: only the 1-worker runs on `design_core` (51 min)
reach one, and it takes under a second (exp-008).

## Results

The records and their analysis are in the lab notebook (`lab/notebook.md`):
the oracle (exp-001), admission (exp-002), timing (exp-003, 1,184 runs),
TLC's slow runs on 64 workers (exp-004), the counterexample searches
(exp-005), what the oracle's count on `design_fork` counts (exp-006), TLC
as Quint runs it on every cell of TLC tuned (exp-007, 216 runs), and a
review's corrections: the oracle rerun on today's corpus, warpspec's other
backends, what a violation is compared on (exp-008), Méharée's timing
(exp-009), what interference during a run looks like on the rig
(exp-010) and on the laptop (exp-012), Veil's build times on an idle
laptop (exp-011), and Veil rebuilt with Quint 0.35.1, admitted and timed
again (exp-013).

**In short.** TLC is easy to beat by a little and hard to beat by a lot. On
the search of the whole state space, four of the eight checkers besides
TLC and Méharée are faster than TLC on every number of workers, by 1.2 to
8.8 times: nowhere
near the orders of magnitude some announced. On a deep counterexample with many
workers only tla-mc `-compile`, of the checkers a Quint user can run today,
is faster, and not because TLC is fast: its
parallel search stops after a third of the states the others explore, at
the price of a counterexample that can be longer than the shortest
(exp-005, exp-007). Méharée, the author's own checker compiled from Quint,
not released, goes further: 13 to 17 times TLC on the whole state space,
5.4 times on the deep counterexample with 32 workers (exp-009). At the
commit timed, its generator read only the constructs Oubliette uses (small
fixtures from TLC's tests came later; it still reads no Quint lists), so
it shows what a compiled checker can reach on this model, not what a Quint
user can run today.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="figures/speedup-dark.svg">
  <img src="figures/speedup-light.svg" alt="Speed-up over TLC (log scale) of each checker, on one worker and on many workers using all 64 threads. Whole state space: Méharée 17.2× and 13.0×, tla-mc -compile 4.6× and 6.2×, Veil 8.8× and 3.3×, Manyan, tla-mc and everystate 1.4× to 1.9×, tlx and warpspec slower than TLC, Diodor refuses. First counterexample: on one worker every checker but warpspec and Diodor beats TLC, by up to 15.2× (Méharée), 5.2× otherwise (tla-mc -compile); on 32 workers only Méharée, 5.4×, and tla-mc -compile, 2.6×, do.">
</picture>

Each row is a checker: a ring for one worker, a dot for many workers on
all 64 hardware threads (64 workers on `design_core`, 32 on
`design_fork`), on a log scale where TLC tuned is 1×. `bench/plot.py`
draws it from every timed run on the rig (exp-003, exp-004, exp-007,
exp-009, exp-013), pooled as in the tables below, which give every value;
for Veil, only the runs of its newest checkers (Quint 0.35.1, exp-013).

**Correctness.** No checker gave a wrong answer that the oracle can see:
every run that finished agrees with TLC. On `design_core` that means the
same distinct states and depth. On a violation it means less, since every
configuration has one invariant, `q_inv`: a violation of it, with a
counterexample no shorter than TLC's on one worker, a shortest one. Every
counterexample a checker other than TLC returned, in every run, has
exactly the shortest length. Manyan's, everystate's and warpspec's are
TLC's very trace, action for action; Diodor's has TLC's actions, but it
prints them without their parameters (exp-008). Méharée's, on one
worker, is TLC's very trace, found after exactly TLC's distinct states; on 32
workers, a shortest one, not always TLC's (exp-009). TLA-ts
refuses the whole corpus (it rejects `Apalache.tla`, a RECURSIVE operator
with an operator parameter); Diodor refuses the three configurations that
use Quint's `fold` (its level analysis hits a call-depth limit); warpspec's
`jit` and `rustc` backends, documented beside its default `auto`, refuse
all 14 (exp-008), so only `auto` is timed. TLC on several workers always
counted 2,796,770 states: no sign of tlc-020 here.

**`design_core`, the whole state space.** Median wall time in seconds, and
speed-up over TLC tuned (`-XX:+UseParallelGC`, 8 GiB heap):

| Checker | 1 worker | 8 workers | 32 workers | 64 workers | Peak RSS |
| --- | ---: | ---: | ---: | ---: | ---: |
| Méharée | **177** (17.2×) | **23.2** (16.8×) | **7.1** (16.3×) | **8.7** (13.0×) | 0.6–0.7 GiB |
| tla-mc `-compile` | 667 (4.6×) | 86 (4.6×) | 22.6 (5.1×) | 18.1 (6.2×) | 0.4–1.5 GiB |
| Veil (Quint) | 344 (8.8×) | 64 (6.1×) | 38 (3.0×) | 34 (3.3×) | 0.4–0.7 GiB |
| Manyan `-jit` | 1,651 (1.8×) | 225 (1.7×) | 69 (1.7×) | 66 (1.7×) | 0.7–3.5 GiB |
| Manyan | 1,715 (1.8×) | 227 (1.7×) | 68 (1.7×) | 67 (1.7×) | 0.7–3.4 GiB |
| tla-mc | 1,594 (1.9×) | 228 (1.7×) | 94 (1.2×) | 76 (1.5×) | 0.4–1.4 GiB |
| everystate | 2,205 (1.4×) | 290 (1.3×) | 81 (1.4×) | 76 (1.5×) | 1.5–2.7 GiB |
| TLC tuned | 3,045 | 391 | 116 | 113 | 7.9–8.2 GiB |
| TLC as Quint runs it | 3,096 (0.98×) | 418 (0.93×) | 137 (0.84×) | 115 (0.99×) | 2.6–3.8 GiB |
| tlx `-tlc` | > 1 h | 828 (0.47×) | 252 (0.46×) | 210 (0.54×) | 2.2–12.1 GiB |
| tlx | > 1 h | 889 (0.44×) | 276 (0.42×) | 228 (0.50×) | 11.2–12.2 GiB |
| warpspec | > 1 h | > 1 h | 1,629 (0.07×) | 1,448 (0.08×) | 2.7–2.9 GiB |
| warpspec `jit`, `rustc` | | | refused | | |
| Diodor | refused | refused | refused | refused | |

Each time is the median of the cell's timed runs on the rig, pooled across
experiments (exp-003, exp-004, exp-007, exp-009; Veil's from exp-013
alone, its Quint 0.35.1 checkers): 5, or 3 when the
warm-up took over 2 min, 1 over 20 min; TLC tuned has 4 on 8 workers and
10 on 32 and 64, TLC as Quint runs it 6 on 32. So the 1-worker column is
one run but for Méharée, Veil and tla-mc `-compile` (3); each is within 3%
of its warm-up. The ranges are in exp-003, exp-007, exp-009 and exp-013.
Veil's Quint 0.35.0 checkers took the same time within 5.3% on each
`design_*` cell both timed (exp-013).

**Finding F1's counterexample**, 32 workers (`design_fork`: TLC on one
worker stops after 5,183,425 states, the 5,162,914 up to depth 15 and the
first 20,511 it finds at depth 16; `design_secretmem` and `design_fallback`,
with twice the states, rank the checkers in much the same order, but for
TLC as Quint runs it, under a second behind Manyan there, and are one
search, not two (Corpus): exp-003, exp-005, exp-007, exp-009, exp-013).
Median seconds over 5 timed runs (3 for tlx, Diodor and warpspec) and
speed-up over TLC, the distinct states explored before stopping, and the
rate:

| Checker | `design_fork` | States explored | States/s | Peak RSS |
| --- | ---: | ---: | ---: | ---: |
| Méharée | **2.8** (5.4×) | 5.92 M | 2.09 M | 1.0 GiB |
| tla-mc `-compile` | 5.9 (2.6×) | 5.30 M | 0.90 M | 3.4 GiB |
| TLC tuned | 15.2 | **1.86 M** | 0.12 M | 3.6 GiB |
| TLC as Quint runs it | 16.5 (0.92×) | 1.96 M | 0.12 M | 3.0 GiB |
| Manyan | 19.1 (0.79×) | 5.18 M | 0.27 M | 5.2 GiB |
| Manyan `-jit` | 19.5 (0.78×) | 5.18 M | 0.27 M | 5.2 GiB |
| tla-mc | 23.0 (0.66×) | 5.34 M | 0.23 M | 3.3 GiB |
| everystate | 25.1 (0.60×) | 5.18 M | 0.21 M | 4.3 GiB |
| Veil (Quint) | 69.5 (0.22×) | 13.26 M | 0.19 M | 5.5 GiB |
| tlx | 141 (0.11×) | 5.66 M | 0.04 M | 10.4 GiB |
| tlx `-tlc` | 141 (0.11×) | 5.34 M | 0.04 M | 11.6 GiB |
| Diodor | 351 (0.04×) | 5.18 M | 0.01 M | 16.9 GiB |
| warpspec | 412 (0.04×) | 5.18 M | 0.01 M | 4.8 GiB |
| Diodor `--fingerprint` | 484 (0.03×) | 5.18 M | 0.01 M | 16.9 GiB |

TLC's parallel search does not finish a depth before it starts the next,
so it meets the depth-16 violation early. Manyan, everystate, Diodor and
warpspec explore exactly TLC's one-worker count on any number of workers,
and return a counterexample of the same length with the same actions:
their searches keep TLC's one-worker order at least that far. Manyan,
everystate and warpspec return TLC's very trace; Diodor prints its actions
without their parameters, so its trace cannot be compared beyond the action
names, which are TLC's (exp-006, exp-008). Méharée searches level by
level: on 32 workers it explores all of depth 15 and the part of depth 16
its workers had covered when one met the violation, 5.92 M states
(exp-009).
On one worker every checker explores the same 5,183,425 states but Veil
(8.76 M, more than all 8.71 M states up to depth 16), and six checkers
beat TLC, by up to 15.2× (Méharée; 5.2× for tla-mc `-compile`). On 64
workers, TLC returned
a counterexample of 17 or 18 states, where 16 is the shortest, in 6 of 36
runs as Quint runs it and 5 of 36 tuned; on 32 workers, always 16
(exp-007). Every other checker always returned a shortest one.

**Mutants.** Every checker finds each mutant's counterexample in 0.0 to 2.7
s, start-up included, except tlx's default mode (8 to 39 s, spent on its
reduction analysis). From a cold cache, tla-mc `-compile` adds about 19 s of
compilation per spec, and Méharée 5.6 s on the rig: 4.8 s for its front end
over the whole corpus, once, and 0.8 s for the configuration's checker.
Veil adds 48 to 55 s for any configuration, measured on an idle laptop
(exp-011 with Quint 0.35.0, exp-013 with 0.35.1).
TLC on 32 or 64 workers returned a counterexample 1 to 3 states longer than
the shortest in 168 of its 240 mutant runs, however it was run; every other
checker returned a shortest one (exp-007).

**What this means for a Quint user.** Of the checkers a Quint user can run
today, tla-mc with `-compile` is the fastest on many cores, by 1.8 to 6.2
times TLC in time and 6.5 to 7.3
times per state. On the whole state space it needs a sixth to two fifths of
the memory TLC as Quint runs it uses (tuned TLC fills its 8 GiB heap); on
the counterexamples, more than either (6.1 to 6.7 GiB on `design_secretmem`
and `design_fallback`, against 3.1 to 4.1). Veil, which Quint already ships,
is the fastest on few cores for an exhaustive search, but slow to find a
deep counterexample. Manyan, everystate and tla-mc's interpreter are
steadily 1.2 to 1.9 times TLC on the search of the whole space, and faster
per state on the counterexamples too, where TLC's search order still puts it
ahead of them on many workers. tlx, Diodor and warpspec are slower than TLC
on many workers (tlx is 1.1 to 1.2 times TLC on `design_fork` with one),
and TLA-ts cannot read the corpus. How TLC is run matters little: as Quint
runs it, TLC takes 1 to 18% longer than the tuned TLC on `design_core` and
9 to 16% longer on the counterexamples on 32 workers, but 10 to 24% less on
64, with less than half the memory on the whole state space (exp-007).
Méharée shows how much is left: 13 to 17 times TLC on the whole state
space in 0.6 to 0.7 GiB, 5.4 to 5.6 times on the counterexamples with 32
workers, from a 5.6 s build (exp-009); it is not released, and the commit
timed read only the constructs Oubliette uses.

TLC on 64 workers is bimodal: a third of its runs take a quarter to a
third longer, from TLC's own work, not another process (exp-004); the table
gives the median of its 10 runs (109 to 151 s). Open (`backlog.md`): why
warpspec's default backend is slow here; reports to
the checkers' authors (`findings/`); what TLC does in its slow runs.

## Layout

- `corpus/`: the frozen inputs (above).
- `oracle/`: the oracle's records and `oubliette.json`.
- `checkers/`: one adapter per checker (version, command, output parser,
  what is compared), and the checkers' container (`Containerfile`).
- `bench/`: one run (`run.sh`, `record.py`, the parsers, the harness's
  hash `harness_hash.py`), admission (`admit.sh`, `in-container.sh`),
  timing (`timing.sh`, run as a campaign by `campaign.sh`; the idle wait
  `idle.sh`), Veil's build times (`veil_build_time.sh`), scoring
  (`rescore.py`), tables (`summary.py`) and the figure (`plot.py`).
- `scripts/`: the export, the oracle, the rig's toolchains.
- `findings/`: what the checkers do wrong on this corpus, each with a
  reproduction.
- `lab/`: the recorded runs and their analysis.
- `figures/`: the README's figure, light and dark.

## Running

On the laptop, with Quint's Apalache in `~/.quint` (`quint verify` installs
it) and Oubliette checked out beside this repository:

    npm ci                                   # Quint 0.35.1, pinned
    scripts/export-corpus.sh --check         # corpus/; same TLA+ as quint verify --backend tlc
    podman build -t tla-checkers-bench-checkers -f checkers/Containerfile checkers
    bench/admit.sh                           # _runs/admission.jsonl
    bench/veil_build_time.sh                 # _runs/veil-rebuild/: Veil's cold builds, on an idle laptop

Méharée runs on the host: it needs opam with OCaml 5.5.2, dune 3.25.0 and
yojson, Node, and `MEHAREE_ROOT` set to a checkout of it with no
uncommitted change (`MEHAREE_SWITCH` names the opam switch, if not the
current one). Méharée is not published: its rows cannot be reproduced from
outside until it is, and exp-009's records are the evidence.

On the rig (Ubuntu 24.04, x86-64), with Veil's compiled checkers copied into
`_runs/cache/veil/` from the laptop's builds:

    loginctl enable-linger                   # once: user units outlive the ssh session
    scripts/rig-setup.sh && . scripts/rig-env.sh
    scripts/oracle.sh -j 14                  # oracle/: TLC on one worker, 8 GiB of heap each
    bench/harness_hash.py                    # the laptop's at the commit, if the copy is rsync'd

A timed campaign runs `bench/timing.sh` in a systemd user unit, so that it
outlives the session that started it; any later session follows it:

    bench/campaign.sh start core -t 3600 tlc:tuned tla-mc:compile -- design_core:1,8,32,64
    bench/campaign.sh status [core]          # items done, the run under way, the last records
    bench/campaign.sh log core -f            # its log; journalctl --user -u bench-core for the unit
    bench/campaign.sh stop core              # the run under way is not recorded

Its records, progress, log and the harness's manifest are in
`_runs/campaigns/core/`. For Méharée, with its opam switch and checkout on
the rig:

    MEHAREE_SWITCH=meharee MEHAREE_ROOT=<checkout> bench/campaign.sh start meharee meharee:generated

Runs take an exclusive lock, `$BENCH_LOCK` (default
`~/.local/state/bench/rig.lock`), from their idle wait to their end: any
other job that must not run beside a timed run takes it too, with
`flock "$BENCH_LOCK" <command>`.

Then, anywhere:

    bench/rescore.py RECORDS.jsonl           # match or not, per cell
    bench/summary.py RECORDS.jsonl           # median times, memory, speed-ups
    bench/plot.py RECORDS.jsonl...           # figures/speedup-{light,dark}.svg, from every timed run

## License

Apache License 2.0 (`LICENSE`), for everything here: scripts, adapters,
records, prose and figures. The corpus's `Apalache.tla` and `Variants.tla`
are Apalache's, under the same license (`corpus/LICENSE-apalache`).
