# Backlog

First item first. Done items move to `changelog.md`.

## Make the rig's runs safer to trust

Before the next timed runs. The rig is shared (other users' processes run
there), and two sessions timed on it on 2026-12-23. A cluster scheduler
(Nomad) and a metrics stack (Prometheus, Grafana) were considered and set
aside: one timing machine that must be idle wants exclusive use, not job
packing; their agents would run on the timed cores; and 15 s samples in an
external store would neither resolve sub-second runs nor stay in the
append-only records. Four smaller changes instead:

- **A lock between campaigns.** `bench/timing.sh`'s idle wait only sees
  load already running: two campaigns can both find the machine idle and
  start together. Take an exclusive `flock` on a lock file outside the
  checkout (so that another checkout or Méharée's own scripts can take it
  too), held from the idle wait through the end of each run, and record the
  time spent waiting for it as a tag.
- **Interference during a run, in the record.** A record says the machine
  was idle when the run started (`busy_cores_before`, the load), not
  whether another job arrived in the middle; exp-004 needed `top` every
  5 s to rule that out. In `bench/run.sh`, read `/proc/stat` and
  `/proc/pressure/cpu` before and after the run; `bench/record.py` records
  the CPU time the rest of the machine used meanwhile (the machine's busy
  time minus the run's user and system time) and the CPU-pressure stall
  time (`some total`). Then decide, from the data, the threshold at which
  `bench/summary.py` flags a run.
- **Which harness ran, in the record.** The rig's copy is rsync'd, not a
  git clone, and exp-009 had to prove by sha256 which harness it ran.
  Record a hash of the harness (`bench/`, `checkers/`, `scripts/`,
  `oracle/oubliette.json`, computed from the files, since the rig has no
  git history), or make the rig's copy a git clone and record its commit
  and whether it is clean.
- **Campaigns that outlive the ssh session.** Run them as transient user
  units (`systemd-run --user --unit=bench-<name>`, logs through
  `journalctl --user -u bench-<name>`), which needs linger for the user on
  the rig (`loginctl enable-linger`; off now, and it may need the rig's
  admin). The README's "Running" says how.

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

## Report the findings upstream

Draft, with the upstream-contrib skill, an issue for each finding in
`findings/` (TLA-ts, Diodor, tlx), and any later one; the user files them.

## Write-up

The README has the results (correctness, `design_core` against workers,
F1's counterexample, the mutants, what they mean for a Quint user). Left:
per checker, what a Quint user needs (install, flags, constructs accepted,
caveats): the evidence for the skill. Veil's compile times
(`_runs/cache/veil/*/build_s`: 111 to 206 s for the `design_*`
configurations, 49 to 64 s for the mutants but 5 s for `m_wipe_on_destroy`)
were measured on the laptop while admission ran, and the rig's Veil checkers
are those builds copied over: time one build on an idle laptop, and replace
the README's figures, which say they were measured under load.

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
