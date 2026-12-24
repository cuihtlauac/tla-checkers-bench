#!/usr/bin/env bash
# The oracle: TLC 1.8.0 (checkers/tlc.sh, mode tuned) on one worker over the
# corpus, written to oracle/oubliette.json.
#
#   scripts/oracle.sh [-j N] [config...]   (default: every configuration)
#   scripts/oracle.sh --rebuild            oracle/oubliette.json from oracle/runs.jsonl
#
# -j N runs N configurations at once (each on one worker; 8 GB of heap each,
# TLC_HEAP); each writes its own records file, merged after.
#
# One worker, since multi-worker TLC can miscount distinct states (tlc-020 in
# Konnov's "Who Checks the Model Checkers", arXiv 2612.06013) and its
# counterexamples depend on scheduling. Each run must give what Oubliette's
# README reports: design_core holds with 2,796,770 distinct states; the
# design_* configurations with fork, and every mutant, break their
# invariant, and design_core's depth is 41 (the README said 42, from TLC on
# 16 workers, whose "reported diameter might differ across runs", TLC's
# current-tools.md; corrected there on 2026-12-21). The run records stay in
# oracle/runs.jsonl.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
jobs=1 rebuild=false
if [ "${1:-}" = --rebuild ]; then rebuild=true; shift; fi
if [ "${1:-}" = -j ]; then jobs=$2; shift 2; fi
if ! $rebuild; then
  configs=${*:-$(ls corpus/oubliette)}
  mkdir -p oracle _runs/oracle
  rm -f _runs/oracle/*.jsonl
  # shellcheck disable=SC2086
  printf '%s\n' $configs | xargs -P "$jobs" -I{} \
    sh -c 'bench/run.sh --timeout 14400 --out _runs/oracle/{}.jsonl tlc {} 1 || true'
  cat _runs/oracle/*.jsonl >>oracle/runs.jsonl
fi
python3 -I - oracle/runs.jsonl oracle/oubliette.json <<'EOF'
import hashlib, json, sys
runs_file, out_file = sys.argv[1], sys.argv[2]
latest = {}
with open(runs_file) as f:
    for line in f:
        r = json.loads(line)
        if r["checker"] == "tlc" and r["mode"] == "tuned" and r["workers"] == 1:
            latest[r["config"]] = r
expected = {"design_core": ("ok", 2796770, 41)}
oracle, bad = {}, []
for c, r in sorted(latest.items()):
    if c in expected:
        v, d, dep = expected[c]
        if (r["verdict"], r["distinct"], r["depth"]) != (v, d, dep):
            bad.append(f"{c}: {r['verdict']} {r['distinct']} {r['depth']}, README {v} {d} {dep}")
    elif r["verdict"] != "violation" or r["violated"] != "q_inv":
        bad.append(f"{c}: {r['verdict']} {r['violated']}, expected a violation of q_inv")
    # left (states left on TLC's queue) is kept for the checkers that compare
    # it themselves (Méharée's scripts/compare.py); the bench compares it
    # nowhere (bench/record.py)
    oracle[c] = {k: r[k] for k in ("verdict", "violated", "distinct", "generated",
                                   "left", "depth", "trace_length", "trace_actions")}
    oracle[c]["tlc"] = r["version"]
    # the hash of the corpus the run read (bench/run.sh: the configuration's
    # lines of corpus/SHA256SUMS), which must be today's
    with open("corpus/SHA256SUMS") as f:
        lines = [l for l in f if f" ./oubliette/{c}/" in l]
    now = hashlib.sha256("".join(lines).encode()).hexdigest()
    oracle[c]["corpus"] = r["corpus"]
    if r["corpus"] != now:
        bad.append(f"{c}: run on corpus {r['corpus'][:12]}, corpus/SHA256SUMS gives {now[:12]}")
with open(out_file, "w") as f:
    json.dump(oracle, f, indent=1, sort_keys=True)
    f.write("\n")
for c, o in sorted(oracle.items()):
    print(f"{c:24} {o['verdict']:9} distinct={o['distinct']} depth={o['depth']} trace={o['trace_length']}")
if bad:
    print("NOT AS IN OUBLIETTE'S README, OR NOT ON TODAY'S CORPUS:\n  " + "\n  ".join(bad))
    sys.exit(1)
print(f"oracle: {len(oracle)} configurations, as in Oubliette's README")
EOF
