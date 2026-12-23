# exp-008: a review's corrections; the oracle on today's corpus

## What

A review of the method and the results (Fable, read-only) found that
several checks and statements claimed more than the records show. This
entry records the runs that settle them and the corrections they bring. It
supersedes:
- exp-001 on the oracle's `corpus` field and on what a violation is
  compared on;
- exp-006 on "at the same state";
- exp-007 on how runs are pooled.

Runs:
- **The oracle, rerun** on all 14 configurations on today's corpus, with
  the fixed TLC parser. It reproduces exp-001's counts exactly.
- **warpspec's `jit` and `rustc` backends** on all 14 configurations: both
  refuse every one.
- **warpspec's default backend, once more** on the 13 violating
  configurations, untimed, with the fixed parser: its counterexample is
  TLC's own trace on every one.

Checks on records already kept, and one on a binary:
- every counterexample from a checker other than TLC has exactly the
  shortest length;
- Veil's checkers are plain x86-64 code;
- TLC's default checkpoint takes under a second.

## Why

The benchmark's claims rest on the oracle and on what a "match" means:
- **What a violation was compared on.** Every configuration has a single
  invariant, `q_inv`, so a match on a violation meant only "reported a
  violation". A checker that stopped at a false early violation would
  have scored a match with a better time.
- **What the oracle was tied to.** Its records' `corpus` field could not
  be traced to today's `corpus/SHA256SUMS`.
- **warpspec.** It was timed with its default backend only, while
  `warpspec check --help` documents two others, `jit` and `rustc`, as
  fast ones. CLAUDE.md asks for a checker's documented fast mode too.
- **Veil.** Its checkers were built on the laptop (i7-1260P) and run on
  the rig (EPYC 7502P). A `-march=native` build would have handicapped
  them there.
- **Pooling.** exp-007 used two rules for pooling repeated runs, and the
  README and the figure a third.

## Provenance

- **Host:** the rig, AMD EPYC 7502P (32 cores, 64 threads), 503.5 GiB,
  kernel 6.8.0-100-generic; the laptop for the Veil check (Intel Core
  i7-1260P).
- **Code:** commit `962e877` with this entry's changes:
  - `bench/parse_tlc.py`: the trace regex;
  - `bench/record.py`: the counterexample length;
  - `scripts/oracle.sh`: the corpus hash;
  - `checkers/warpspec.sh`: the `jit` and `rustc` modes.
- **Oracle:**
  - Command: `scripts/oracle.sh -j 14`, 2026-12-23 from 10:12 UTC. The 14
    runs were in parallel and unpinned, beside the warpspec runs, so their
    wall times are not timings.
  - TLC: `tla2tools.jar` 1.8.0 (`b6cd3c359d6b`) on Temurin 25.0.5.1 (exp-001
    used OpenJDK 17.0.21.1), `-XX:+UseParallelGC -Xmx8G -Xss515m -workers
    1`.
  - The records are appended to `oracle/runs.jsonl`, and
    `oracle/oubliette.json` is rebuilt from them.
- **warpspec 0.4.0:**
  - The backends: `WARPSPEC_CPU_BACKEND=jit` and `=rustc` (`warpspec tlc`
    reads the variable `warpspec check --help` documents beside
    `--cpu-backend`). `bench/run.sh --host rig --mode jit|rustc warpspec
    <config> 32`, 2 min per run, then 30 min for `m_epoch_reuse`, which
    used the 2 min. The two 4-worker runs on `m_no_atfork` came first, to
    try the adapter.
  - The traces: `bench/run.sh --host rig --tag purpose=trace-check
    warpspec <config> 32`, from 10:19 UTC.
  - None of these runs is pinned or waits for an idle machine: none is a
    timing.

## Raw data

- `oracle/runs.jsonl`: the 14 new records, after exp-001's.
- `2026-12-23-exp-008-warpspec-backends.jsonl`: the 32 runs of `jit` and
  `rustc`.
- `2026-12-23-exp-008-warpspec-traces.jsonl`: the 13 runs of the default
  backend.
- `2026-12-23-exp-008-exp-006-tlc-logs.txt`: exp-006's two TLC outputs,
  which that entry quoted only in a table. The checkout's path is
  redacted.

**The oracle, rerun.**

| Configuration | Distinct | Generated | Depth | Trace | Wall (s) | Corpus |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| `design_core` | 2,796,770 | 171,718,041 | 41 | — | 2,997 | `cc8711bc1883` |
| `design_fallback` | 9,992,420 | 93,248,144 | 16 | 16 | 1,617 | `21b816b485d6` |
| `design_fork` | 5,183,425 | 49,150,567 | 16 | 16 | 861 | `6b9a035b4502` |
| `design_secretmem` | 9,992,420 | 93,248,144 | 16 | 16 | 1,581 | `788e7a5d1e30` |
| `m_blocking_exit_lock` | 213 | 864 | 5 | 5 | 1.9 | `2770a845cb65` |
| `m_bytes_generator` | 39 | 608 | 4 | 4 | 1.8 | `3bd33d700c6c` |
| `m_double_release` | 759 | 18,690 | 7 | 7 | 2.7 | `ff7789957f1e` |
| `m_epoch_reuse` | 749 | 18,256 | 7 | 7 | 2.4 | `572dbbe0abea` |
| `m_export_after_destroy` | 1,359 | 36,134 | 8 | 8 | 2.9 | `cd28dca69054` |
| `m_no_atfork` | 22 | 44 | 3 | 3 | 1.7 | `726060e69b03` |
| `m_no_child_check` | 293 | 798 | 4 | 4 | 1.9 | `068770f42914` |
| `m_plain_fresh_release` | 36 | 514 | 4 | 4 | 2.0 | `7a10400068b6` |
| `m_unlocked_headers` | 6,352 | 32,147 | 8 | 8 | 3.0 | `ce7191053493` |
| `m_wipe_on_destroy` | 31 | 502 | 4 | 4 | 1.7 | `8dd71db33bf7` |

The corpus column is each configuration's hash as `bench/run.sh` computes
it (the sha256 of its lines in `corpus/SHA256SUMS`). The violations all
break `q_inv`.

**warpspec's other backends**, 32 workers:

| Backend | Refusal | Configurations |
| --- | --- | --- |
| `jit`, `rustc` | "an action's `\E` over a set of interned values forks inside: each fork's loop would walk every member before the next fork's, where TLC tries every fork at a member before the next member, and the set cannot unroll" | `design_core`, `m_bytes_generator`, `m_double_release`, `m_epoch_reuse` (after 149 s), `m_export_after_destroy`, `m_plain_fresh_release`, `m_wipe_on_destroy` |
| `jit`, `rustc` | "expected a value of [Rec([("Idle", …)]), Rec([("Done", …)])], got Fun([(Str("InCore"), …)])" | `design_fallback`, `design_fork`, `design_secretmem`, `m_blocking_exit_lock`, `m_no_atfork`, `m_no_child_check`, `m_unlocked_headers` |

The refusals come within 0.5 to 11 s, except `m_epoch_reuse`'s, which come
after 149 s; that configuration's 2-min runs were stopped by the timeout
before it.

## Analysis

- **What a violation is compared on, now** (`status` in
  `bench/record.py`):
  - the verdict, the violated invariant, and a counterexample no shorter
    than the oracle's;
  - the oracle's is a shortest one, since TLC on one worker searches
    breadth-first;
  - a checker that prints no counterexample length is "unchecked".

  Rescored with this rule, no record in `lab/results/` changes status.
  The records also show more than the rule asks:
  - every counterexample from a checker other than TLC, in every run of
    exp-002, exp-003 and exp-007, has exactly the shortest length;
  - only TLC on several workers returns longer ones (exp-007);
  - Manyan's and everystate's are TLC's very trace, action for action and
    with the same parameters, in all 85 of their runs on a violation;
  - warpspec's are TLC's in all 13 runs here;
  - Diodor's have TLC's action names in all 122, but Diodor prints them
    without their parameters;
  - tla-mc prints its states without the action, and Veil names actions
    in its own terms (`startOp_enter_3`), so neither compares;
  - tlx's are TLC's in 43 of its 154 runs, and have TLC's action names in
    138: a shortest counterexample, but often another one.

  This supersedes exp-001's "a run that finds a violation is compared on
  verdict and violated invariant only".
- **The parser.** `bench/parse_tlc.py` read an action name up to the first
  space: warpspec's `startOp(0, 0)` became `startOp(0,`, and TLC's
  `<Initial predicate>` became `Initial`. It now reads the whole name,
  without TLC's " line L, col C to … of module M". The records written
  before keep the cut names. That is why warpspec's traces are compared on
  this entry's runs.
- **The oracle's corpus.**
  - exp-001's records hold, in `corpus`, the sha256 of the whole
    `corpus/SHA256SUMS`. That came from a harness before the first commit,
    not the per-configuration hash exp-001 describes.
  - `7b998bd5…`, on `design_core`, `design_secretmem` and
    `design_fallback`, is the hash of the rig's copy of the file, which
    differs from today's only in the `SOURCE` and `LICENSE-apalache`
    lines. `967b2d0e…`, on the other 11, is an earlier copy, no longer
    on disk.
  - `scripts/oracle.sh --rebuild` wrote today's hashes into
    `oubliette.json` whatever the runs had read.
  - Now `oracle.sh` copies the run's hash and refuses a run whose hash is
    not today's. The rerun reproduces every count of exp-001 (distinct,
    generated, depth and trace length), so exp-001's verdicts stand, on
    today's corpus.
- **warpspec.**
  - Its two compiled backends refuse the whole corpus, for two reasons:
    - Quint's variants: a function of one tag where a record is expected;
    - an `\E` whose body forks over a set warpspec cannot unroll.
  - `auto`, the default, is the only backend that runs here, and the one
    timed.
  - Whether `auto` interprets throughout, which would explain its
    slowness, is the backlog's warpspec item, now with this lead. The
    refusals belong in `findings/` for an upstream report.
- **Veil's checkers are generic.**
  - Lake builds them with `relWithDebInfo`, and neither Veil's lakefile
    nor the Quint workspace's adds `-march`.
  - A checker binary has no AVX instruction (no `ymm` or `zmm` register)
    and about 27,000 SSE ones: x86-64 baseline code.
  - Building on the laptop gives the rig no handicap.
- **TLC's checkpoint.** TLC checkpoints every 30 min by default. The
  oracle's run on `design_core` wrote its checkpoint at 10:42:27 and
  completed it in the same second; only the 1-worker runs on
  `design_core` last long enough to write one. Its cost is within the
  noise, and the timed TLC flags stay as they are.
- **Pooling.**
  - The rule from now on is one: a cell's time is the median of every
    matching timed run of that cell on the rig, from exp-003, exp-004 and
    exp-007 (`bench/summary.py` over the four files). Under
    CLAUDE.md's rule, timing repetitions are data.
  - exp-007 left exp-004's six runs out of tuned TLC on `design_core` with
    64 workers. Pooled, the median is 113.0 s over 10 runs (109 to 151 s),
    not 110.7, and that column's speed-ups move by about 2%: tla-mc
    `-compile` 6.2×, TLC as Quint runs it 0.99×.
  - As Quint runs it, TLC is then 1 to 18% slower than tuned on
    `design_core`, not 2 to 18%. No other cell changes.
  - `bench/plot.py` draws the README's figure from the same records.
- **Same state (exp-006).** exp-006 said Manyan, everystate, Diodor and
  warpspec stop "at the same state" as TLC on one worker.
  - Manyan's, everystate's and warpspec's traces are TLC's, which shows
    it.
  - Diodor's count and trace length agree, and its action names, but its
    trace cannot show the state.
- **`design_secretmem` and `design_fallback`.** They give TLC the same
  counts and the same trace, and every checker counts them alike. As
  evidence of speed they are one configuration. Whether their state graphs
  are the same is not checked.
