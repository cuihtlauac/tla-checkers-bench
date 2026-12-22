# exp-005: how TLC finds a counterexample sooner on many workers

## What

A second reading of exp-003's records, with no new run: on the three
configurations that break `childNoInheritedUse` at depth 16, how many
distinct states each checker explored before it stopped, and how many
states per second that makes. TLC on 32 workers is second to tla-mc
`-compile` in time to the counterexample, but it explores about a third of
the states every other checker explores, at a lower rate than five of them.

## Why

exp-003 found TLC second only to tla-mc `-compile` on these three
configurations with 32 workers, and its speed-up from 1 to 32 workers on
`design_fork` (852 s to 15.2 s, 56×) is more than 32 cores give. That
called for a look at the work done, not only the time: a search that stops
at the first counterexample does as much work as its search order makes it
do before meeting one.

## Provenance

- Data: `2026-12-20-exp-003-timing.jsonl` (exp-003), the timed runs that
  match the oracle, warm-ups left out; `distinct` is the distinct states
  each checker reported when it stopped.
- Computed on 2026-12-22 with a short script over those records (the
  numbers below are its output); no run, no change to the records.

## Data

Median distinct states explored, median wall time, and their ratio, with
32 workers (TLC as Quint runs it: 64):

| Checker | `design_fork` states | s | M states/s | `design_secretmem` states | s | M states/s |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| tla-mc `-compile` | 5.30 M | 5.9 | 0.90 | 9.99 M | 11.0 | 0.91 |
| TLC tuned | **1.86 M** | 15.2 | 0.12 | **3.81 M** | 27.2 | 0.14 |
| TLC as Quint runs it (64) | **1.86 M** | 14.4 | 0.13 | **3.62 M** | 27.3 | 0.13 |
| Manyan | 5.18 M | 19.1 | 0.27 | 9.99 M | 30.7 | 0.33 |
| Manyan `-jit` | 5.18 M | 19.5 | 0.27 | 9.99 M | 31.0 | 0.32 |
| tla-mc | 5.34 M | 23.0 | 0.23 | 12.91 M | 53.9 | 0.24 |
| everystate | 5.18 M | 25.1 | 0.21 | 9.99 M | 47.5 | 0.21 |
| Veil (Quint) | 13.26 M | 73.3 | 0.18 | 27.14 M | 142.3 | 0.19 |
| tlx `-tlc` | 5.34 M | 141.4 | 0.04 | 10.61 M | 291.2 | 0.04 |
| tlx | 5.66 M | 140.9 | 0.04 | 10.61 M | 246.2 | 0.04 |
| Diodor | 5.18 M | 351.4 | 0.01 | 9.99 M | 362.1 | 0.03 |
| warpspec | 5.18 M | 412.2 | 0.01 | 9.99 M | 784.0 | 0.01 |

`design_fallback` gives the same picture as `design_secretmem` (TLC tuned
3.76 M states in 26.9 s; tla-mc `-compile` 13.23 M in 14.7 s; Manyan, every
state and Diodor 9.99 M). With one worker every checker but Veil explores
exactly the oracle's 5,183,425 states on `design_fork`, TLC included
(0.006 M states/s; tla-mc `-compile` 0.032, Manyan 0.016, everystate
0.009).

Counterexample length (states): 16 in every run but two of TLC as Quint
runs it, on 64 workers: 18 once on `design_fork`, 17 once on
`design_fallback`. TLC's reported depth on several workers was 16 to 18.

## Analysis

- TLC's parallel search does not finish a depth before it starts the
  next, so on several workers it meets the depth-16 violation after
  exploring 36 to 38% of the states up to that depth, where Manyan,
  everystate, Diodor and warpspec explore all of them (exactly TLC's
  one-worker count: their parallel searches keep breadth-first order to the
  end of the level) and tla-mc and tlx a little more.
- That, not speed, is why TLC is second here: per state it is slower than
  tla-mc `-compile` (6.5 to 7.3×), Manyan (2.2 to 2.3×), tla-mc (1.7 to 1.9×),
  everystate (1.5 to 1.7×) and Veil (1.4 to 1.5×). It is also the reason
  for its 56× from 1 to 32 workers.
- The price: on 64 workers TLC as Quint runs it twice returned a
  counterexample longer than the shortest (18 and 17 states for 16).
  TLC on one worker, and every other checker on any number of workers,
  always returned a shortest one.
- Veil explores more states than the breadth-first search to depth 16 holds
  (8.76 M with one worker, 13.26 M with 32, for 5.18 M): either its search
  is not breadth-first, or it counts states differently on a violation.
  Not settled: its search order is not documented in what Quint prints.
- For a Quint user: on one worker, five checkers find these counterexamples
  sooner than TLC (exp-003); on many, TLC's search order makes it second,
  and a different order (TLC's, or a depth-first one) could make any of
  them faster still. Time to a counterexample measures search order as much
  as the engine.

Supersedes nothing: it explains exp-003's result on the violations; the
README's reading of it changes with this entry.
