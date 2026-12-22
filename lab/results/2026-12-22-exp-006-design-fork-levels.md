# exp-006: what the oracle's 5,183,425 states on `design_fork` count

## What

TLC on one worker, run to a fixed depth with a state constraint and no
invariant, counted `design_fork`'s states up to each depth:

| States | Count |
| --- | ---: |
| up to depth 15 | 5,162,914 |
| up to depth 16 | 8,706,328 |

The oracle's 5,183,425 (exp-001) is therefore not "the states up to the
violating depth", as exp-005 and the README read it. It is every state up
to depth 15, plus the first 20,511 that TLC found at depth 16 before it met
the violation and stopped.

This supersedes exp-005's reading on that point: Manyan, everystate,
Diodor and warpspec, which report exactly 5,183,425 on 32 workers, do not
"keep breadth-first order to the end of the level". They stop where TLC on
one worker stops, at the same state, so they keep TLC's one-worker order.

## Why

The count came into question from an independent breadth-first checker in
development:
- a version that finished the violating level counted 8,706,328;
- a version that stops at the first violating state, enumerating
  successors in TLC's order, counted 5,183,425 and returned TLC's very
  trace.

TLC itself should settle what its count is.

## Provenance

- **Date:** 2026-12-22, 13:20 to 14:19 UTC.
- **Host:** the rig, AMD EPYC 7502P (32 cores, 64 threads), kernel
  6.8.0-100-generic, idle.
- **TLC:** `tla2tools.jar` 1.8.0 (sha256 `b6cd3c359d6b…`, the oracle's;
  it prints "TLC2 Version 2026.12.16.022133 (rev: 7c00e6c)"), OpenJDK
  17.0.21.1. Flags as tuned mode: `-XX:+UseParallelGC -Xmx8G -Xss515m
  -workers 1`.
- **Spec:** a copy of `corpus/oubliette/design_fork` under `_runs/` (the
  corpus untouched), with a wrapper module `MC.tla`:

  ```
  ---- MODULE MC ----
  EXTENDS design_fork, TLC
  Depth == TLCGet("level") <= 15
  ====
  ```

  (`<= 16` for the second run) and `MC.cfg`:

  ```
  INIT q_init
  NEXT q_step
  CONSTRAINT Depth
  CHECK_DEADLOCK FALSE
  ```

  This is `design_fork.cfg` without `INVARIANT q_inv` and with the
  constraint.
- **Runs:** one per depth, exit status 0.

## Raw data

TLC's summary lines:

| Constraint | Generated | Distinct | Left on queue | Depth | Time |
| --- | ---: | ---: | ---: | ---: | --- |
| `level <= 15` | 82,559,901 | 5,162,914 | 0 | 15 | 21 min 30 s |
| `level <= 16` | 135,055,069 | 8,706,328 | 0 | 16 | 35 min 37 s |

## Analysis

- **What the oracle counts.** 5,183,425 = 5,162,914 + 20,511.
  - TLC on one worker checks each new state's invariant as it finds it, and
    stops at the first violation.
  - By then it has found 20,511 of the 3,543,414 states at depth 16 (0.6%).
  - The count depends on the order in which TLC enumerates successors, as
    exp-001 says of every violation.
- **What the four checkers that match it do.** Manyan, everystate, Diodor
  and warpspec report 5,183,425 on 32 workers too (exp-003, exp-005). So
  their parallel searches stop at the very state where TLC on one worker
  stops, which takes TLC's one-worker order to the state.
  - tla-mc and tlx explore a little more (5.30 to 5.66 M): they stop later
    within depth 16.
  - None finishes the level, which would mean 8.71 M.
- **Veil.** On one worker Veil explores 8,762,262 states (exp-003): all
  8,706,328 up to depth 16, and 55,934 more. A search that checks
  invariants when it expands a state, rather than when it finds it, would
  explain that. It would finish depth 16, then expand depth-16 states, and
  find depth-17 ones, until it reached the violating state. Not checked:
  exp-005's open question about Veil narrows, it is not settled.
- **What changes.**
  - The README's counterexample section now says what 5,183,425 counts and
    why four checkers match it.
  - exp-005's tables and its main finding stand: TLC on many workers stops
    after a third of the states the others explore.
