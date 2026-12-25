# Backlog

First item first. Done items move to `changelog.md`.

## Rebuild Veil's checkers with Quint 0.35.1

Quint is pinned at 0.35.1, but Veil's checkers in `_runs/cache/veil` (and
the rig's copies) are those that 0.35.0 built, as every Veil record in
`lab/` says. 0.35.1 escapes `st`, which Oubliette's spec uses throughout,
in another way, so a checker built now is another checker: Veil's column
needs it built, admitted and timed again. Move `_runs/cache/veil` aside,
rebuild (`bench/admit.sh`; `bench/veil_build_time.sh` for the cold build
times of exp-011), check that each new `version` file names 0.35.1, then
copy the checkers to the rig and rerun Veil's timing campaign there.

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

## A second model: Malachite and Choreo's Tendermint

The user's decision (2026-12-24): the corpus may hold instance modules
written here, beside upstream Quint sources pinned by commit. Once the
first one lands, `CLAUDE.md`'s corpus rule says so.

A survey on the laptop (TLC 1.8.0, 8 workers, caps of 90 to 900 s; not
recorded) found no Quint spec that can be used as published. The industrial
ones are sized for Apalache or for random simulation:

- Malachite's consensus (`circlefin/malachite`,
  `specs/consensus/quint/statemachineAsync.qnt`, Apache-2.0) needs an
  instance module. Its `tests/state-machine/parameterizedTest.qnt` imports it
  `as N4F0`, which `quint compile --main` cannot name. With 4 validators, 2
  values, 2 rounds and 1 height: 1.5 M distinct states at depth 11 after
  180 s without faults; 5.9 M at depth 7 with one faulty validator.
- Choreo's Tendermint (`quint-co/choreo`,
  `examples/tendermint/tendermintMicro.qnt`, Apache-2.0), `valid` and
  `no_agreement` (`MAX_ROUND = 3`): 5.2 M at depth 8 after 180 s, with no
  violation yet in `no_agreement`.

Size an instance of each (validators, values, rounds) so that TLC on 32
workers on the rig finishes in a few minutes, with one configuration that
holds and one that breaks agreement. Then export them (`export-corpus.sh`,
a directory and `SOURCE` hashes per model), run the oracle, then the
checkers.

Add, for which constructs each checker accepts, the small specs that TLC
finishes in seconds: Quint 0.35.1's `examples/classic/distributed`
`ewd840` (`ewd840_3`, `Inv`), `ewd426_4` (`tokenInv`), `two_phase_commit`
(`two_phase_commit_3` and `_7`, 296 k states), `puzzles/prisoners`
(`prisoners3`, `safetyInv`), and Choreo's `two_phase_commit`
(`consistency`).

Ruled out: ChonkyBFT (2.4 M distinct states at depth 3 after 180 s), Bakery
(8.5 M at depth 34 after 900 s), Paxos (quint-co/quint#1284: the `Voting`
instance's variables are unassigned in the initial state), bank and gradual
Ponzi (integers beyond TLC's range), ZKsync's upgrade state machine (out of
memory), secret santa (one action is both init and step), Neutron DEX's
`dexEvolution` (`allInvariants`: 540 k at depth 4 after 180 s) and
Alpenglow's `some_byz` (`agreement`: 263 k at depth 7 after 180 s), both
quint-llm-kit's copies.

ConsensusAlg (Quint's `examples/classic/distributed/ConsensusAlgorithm`,
`agreement`), which Quint 0.35.0 could not compile (`getOnlyElement`, fixed
in 0.35.1 by quint-co/quint#2131), is half a candidate: `properValues`
holds with 6,061,132 distinct states, depth 9, in 31 s; `badValues`
(`ACTUAL_FAULTS = 2`, one more than `MAX_FAULTS`) reaches 34 M at depth 4
after 180 s with no violation yet, where its comment expects one within 8
steps. A smaller instance may break agreement sooner.
