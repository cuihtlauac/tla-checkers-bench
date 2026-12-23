# Backlog

First item first. Done items move to `changelog.md`.

## Why warpspec is slow on this corpus

On the rig warpspec took 1,629 s on `design_core` with 32 workers, where TLC
takes 116 s, and over an hour with 1 and 8 workers; 412 s on `design_fork`
and 784 to 787 s on `design_secretmem` and `design_fallback` with 32, where
TLC takes 15 and 27 s; on the laptop, 1,337 s
on `design_fork` (others 75 to 430 s). Its log says only "interpreter
promoted: longer than 25 ms". On the laptop, time `warpspec check` on a
mid-size configuration with each documented `--cpu-backend` (`interp`, `jit`,
`rustc`) to find which engine runs and whether one is fast; if the slowness
is warpspec's, write it up in `findings/` for an upstream report.

## Report the findings upstream

Draft, with the upstream-contrib skill, an issue for each finding in
`findings/` (TLA-ts, Diodor, tlx), and any later one; the user files them.

## Write-up

The README has the results (correctness, `design_core` against workers,
F1's counterexample, the mutants, what they mean for a Quint user). Left:
per checker, what a Quint user needs (install, flags, constructs accepted,
caveats): the evidence for the skill. Veil's compile times
(`_runs/cache/veil/*/build_s`: 111 to 205 s for the `design_*`
configurations, 49 to 64 s for the mutants but 5 s for `m_wipe_on_destroy`)
were measured on the laptop while admission ran, and the rig's Veil checkers
are those builds copied over: time one build on an idle laptop before
quoting a figure (the README says only "about a minute" for a mutant).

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
