# exp-002: admission on the laptop

## What

Each third-party checker, in each of its modes, ran once on 13 of the 14
configurations, on 4 workers, in a container capped at 8 GB, and was scored
against the oracle (exp-001). A checker is admitted to the timing (exp-003)
on the configurations where it gives TLC's answer.

## Why

TLA+ generated from Quint is unlike the hand-written specs every checker is
tested on: Apalache's `Variants` module makes a variant a function from its
one tag string, so one state variable holds functions of different domains,
and `Apalache.tla` brings recursive operators with operator parameters. The
first question was which checkers accept such a spec at all and give TLC's
verdict; speed only matters for those.

## Provenance

- Date: 2026-12-20, 11:53 to 16:47 UTC (`bench/admit.sh`).
- Host: the laptop, Intel Core i7-1260P (12 cores, 16 threads), 15.2 GiB,
  Ubuntu 26.04, kernel 7.0.0-48-generic. Not idle: the oracle's export and
  a container build ran at times, so the wall times here are not timings.
- Third-party checkers in rootless podman (`checkers/Containerfile`: Ubuntu
  24.04, Rust 1.100.1, GCC 13.3.0, Node v22.22.1), run by
  `bench/in-container.sh` with `--network=none` and `--memory=8g`; Veil on
  the host, uncapped at the time.
- Versions and flags, also in every record:

  | Checker | Version | Modes (flags) |
  | --- | --- | --- |
  | tlx | 0.3.2 (crates.io) | `-tlc` |
  | tla-mc | 0.4.3 (crates.io) | default, `-compile` |
  | warpspec | 0.4.0 (crates.io) | `warpspec tlc` |
  | everystate | 0.4.13 (crates.io) | default |
  | Diodor | 0.2.0, git `9c6007a` | `check` (exact), `--fingerprint` |
  | Manyan | 0.31.1, git `f12c2ae` | default, `-jit` |
  | TLA-ts | npm `tla` 0.0.23 | default |
  | Veil | Quint 0.35.0, Veil `57447722e7f2`, Lean 4.35.0 | the compiled checker, `N 20 1` |

  tlx's default mode was left out of admission (see "Analysis") and timed
  on the rig.
- Timeout 30 min per run.
- Code: the project had no commit yet; the harness is the first commit's,
  but for the changes the changelog lists (the "killed" status, Veil's
  memory cap in `admit.sh`, Veil's version label).

## Raw data

- `2026-12-20-exp-002-admission.jsonl`: the 141 records, as written. Their
  `status` is what was known then: 96 say "no-oracle", because the oracle was
  still running on the rig. One Veil record (`m_blocking_exit_lock`) carries
  a wrong version label, `Veil 722e7f25f06c`, cut from the wrong columns of
  the same commit's hash, `57447722e7f2…`. `bench/rescore.py` scores the
  records against `oracle/oubliette.json` with the current rules: 116
  matches, 17 errors (refusals), 5 killed (the memory cap; one was recorded
  as a timeout before exit 137 before the limit got its own status), 3
  timeouts.
- `2026-12-20-exp-002-veil-depth-check.jsonl`: one later run, Veil on
  `design_core` with 8 workers on the laptop (2,796,770 states, depth 41,
  58 s), that settled Veil's depth convention.

`python3 bench/rescore.py lab/results/2026-12-20-exp-002-admission.jsonl`:

```
                     1  2  3  4  5  6  7  8  9 10 11 12 13
diodor:exact         K  T  K  =  =  E  =  =  =  =  =  E  =
diodor:fingerprint   K  K  K  =  =  E  =  =  =  =  =  E  =
everystate:default   =  =  =  =  =  =  =  =  =  =  =  =  =
manyan:default       =  =  =  =  =  =  =  =  =  =  =  =  =
manyan:jit           =  =  =  =  =  =  =  =  =  =  =  =  =
tla-mc:compile       =  =  =  =  =  .  =  =  =  =  =  =  =
tla-mc:default       =  =  =  =  =  =  =  =  =  =  =  =  =
tla-ts:default       E  E  E  E  E  E  E  E  E  E  E  E  E
tlx:tlc              =  =  =  =  =  =  =  =  =  =  =  =  =
veil:checker         .  =  =  =  =  =  =  =  =  =  =  =  =
warpspec:tlc         T  =  T  =  =  =  =  =  =  =  =  =  =

 1 design_fallback
 2 design_fork
 3 design_secretmem
 4 m_blocking_exit_lock
 5 m_bytes_generator
 6 m_double_release
 7 m_epoch_reuse
 8 m_export_after_destroy
 9 m_no_atfork
10 m_no_child_check
11 m_plain_fresh_release
12 m_unlocked_headers
13 m_wipe_on_destroy
```

`=` match, `E` error (refused), `K` killed, `T` timeout, `.` not run. The
errors: Diodor, "unsupported: Apalache:142:21: computational level analysis
exceeded the operator call depth limit"; TLA-ts, "Parsing or semantic
analysis failed."

## Analysis

- No checker gave a wrong answer. Every run that finished agrees with
  TLC; the others refused the spec, ran out of memory or out of time.
- TLA-ts refuses every configuration: it rejects `Apalache.tla`, whose
  `ApaFoldSet` is a RECURSIVE operator with an operator parameter
  (`findings/tla-ts-recursive-operator-parameter/`, with a 14-line
  reproduction). Out of the timing.
- Diodor refuses the configurations that use Quint's `fold` (`ApaFoldSet`):
  its level analysis hits a call-depth limit
  (`findings/diodor-recursive-level-analysis/`). On the three `design_*`
  violations it needs more than 8 GB (it keeps every state in memory).
- tlx's default mode analyses the spec for reductions (projection,
  symmetry) before searching; on this corpus it finds none to apply, and the
  analysis costs 81 to 112 s and 11.4 GB on the smallest configuration with
  one worker (`-noproject`: 1.6 s; `findings/tlx-default-projection/`).
  With its reductions its counts and depth may differ from TLC's, so it is
  compared on verdict only.
- warpspec is slow here: 1,337 s on `design_fork`, over 30 min on
  `design_secretmem` and `design_fallback` (backlog: "Why warpspec is slow").
- Not settled here, left to the rig's runs (exp-003), by decision:
  `design_core` for every checker (none ran it here), Veil on
  `design_fallback` and tla-mc `-compile` on `m_double_release` (not run:
  admission was stopped when Veil, uncapped on the host, took 9.2 GB on
  `design_secretmem` and the laptop ran out of memory; `admit.sh` now caps
  Veil too).
