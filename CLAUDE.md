# CLAUDE.md

A benchmark of TLA+ model checkers on TLA+ generated from Quint, with
Oubliette's model as the corpus (its checkout beside this one,
`../oubliette`, for `scripts/export-corpus.sh`). `README.md` holds the
question, the checkers, the method and the results; `backlog.md` the next
steps (first item first); `changelog.md` what was done; `lab/` the recorded
runs.

## Rules

- **TLC on one worker is the oracle.** Every other run is compared with
  `oracle/oubliette.json`: verdict, violated invariant and, for a
  violation, a counterexample no shorter than the oracle's (a shortest
  one); for a configuration that holds, distinct states and depth. A run
  that differs is recorded as a mismatch and investigated, never timed.
- **The corpus is frozen.** Never edit `corpus/`; regenerate it with
  `scripts/export-corpus.sh` and check `corpus/SHA256SUMS`. A change of
  Oubliette's spec is a new corpus, with its own hashes in `corpus/SOURCE`.
- **Every checker is pinned** to an exact version (crates.io, npm or a git
  tag), recorded with its flags in each result. No `curl | sh` installers;
  read a package's top-level build script or postinstall before building it.
  Third-party checkers are built and admitted in rootless podman on the
  laptop. Méharée, the author's own, has no release yet: it is pinned by
  its commit and the hash of its sources, and its adapter refuses a
  checkout with uncommitted changes; it runs on the host, as Veil does.
- **Only documented flags.** Each checker runs with its defaults and with its
  documented fast mode, as separate columns; nothing undocumented is tuned.
- **Quint runs one Apalache server at a time,** on port 8833 here (Oubliette
  uses 8831). Always `npx --no-install quint`.
- **Hosts are "laptop" and "rig"** in everything written: never a hostname,
  an IP address or a home path in results (redact-publish). Hardware
  (CPU model, cores, RAM) and kernel versions are recorded.
- **Results go through the lab-notebook skill:** append-only
  `lab/results/`, indexed by `lab/notebook.md`; the user decides what is
  kept. Timing repetitions are data; a deterministic re-run is not.
- **Timed campaigns on the rig run through `bench/campaign.sh`** (a systemd
  user unit each, which outlives the session), never `bench/timing.sh` in a
  shell; another job on the rig that must not run beside a timed run takes
  the lock: `flock "$BENCH_LOCK" <command>` (default
  `~/.local/state/bench/rig.lock`).
- `/tmp` is a small tmpfs on the laptop: checkers' temporary files and
  queues go under `_runs/` (ignored by git).
