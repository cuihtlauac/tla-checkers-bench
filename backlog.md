# Backlog

First item first. Done items move to `changelog.md`.

## Re-measure Veil's compile times

Veil's compile times (`_runs/cache/veil/*/build_s`: 111 to 206 s for the
`design_*` configurations, 49 to 64 s for the mutants but 5 s for
`m_wipe_on_destroy`) were measured on the laptop while admission ran, and
the rig's Veil checkers are those builds copied over: time one build on an
idle laptop, and replace the README's figures, which say they were measured
under load.

## What TLC does in its slow runs on 64 workers

exp-004: on `design_core` with 64 workers, a third of TLC's runs do about
30% more user-mode work, with nothing else running. Rerun the cell with
`-Xlog:gc` (logging only) to see whether the slow runs spend the difference
in garbage collection (the parallel collector's threads against 64 workers
on 64 hardware threads) or in the workers themselves.

exp-007 adds a second question for the same log. On the `design_*`
counterexamples with 64 workers, tuned TLC spends about 20% more CPU time
per state than TLC as Quint runs it. On `design_core` with 32 workers, it is
the other way round. The two differ by collector (parallel against G1) and
by TLC build (1.8.0 against Apalache 0.62.4's). The same GC log, in both
modes, would show whether the collector makes the difference.

## Why warpspec is slow on this corpus

On the rig warpspec took 1,629 s on `design_core` with 32 workers, where TLC
takes 116 s, and over an hour with 1 and 8 workers; 412 s on `design_fork`
and 784 to 787 s on `design_secretmem` and `design_fallback` with 32, where
TLC takes 15 and 27 s; on the laptop, 1,337 s
on `design_fork` (others 75 to 430 s). Its log says only "interpreter
promoted: longer than 25 ms". Its `jit` and `rustc` backends refuse all 14
configurations (exp-008), on an `\E` that "forks inside" over interned
values or on a variant's value ("expected a value of [Rec(...)], got
Fun(...)"); so `auto` presumably interprets throughout. Check that with
`interp` on `design_fork` (the same time as `auto` would settle it), and
write the refusals and the slowness up in `findings/` for an upstream
report, with the smallest configuration that shows each refusal.

## Write-up

The README has the results (correctness, `design_core` against workers,
F1's counterexample, the mutants, what they mean for a Quint user). Left:
per checker, what a Quint user needs (install, flags, constructs accepted,
caveats): the evidence for the skill.

## Report the findings upstream

Draft, with the upstream-contrib skill, an issue for each finding in
`findings/` (TLA-ts, Diodor, tlx), and any later one; the user files them.
