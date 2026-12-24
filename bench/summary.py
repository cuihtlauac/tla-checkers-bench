#!/usr/bin/env python3
"""Summarize timed runs: per configuration and worker count, each checker
and mode's median wall time over its timed runs, their number, the median
peak RSS, and the speed-up over TLC (tlc:tuned) in the same cell.

  bench/summary.py [--oracle oracle/oubliette.json] [--config C] RECORDS.jsonl...

Only runs that match the oracle are timed (bench/rescore.py's rules); a
warm-up (tags.warmup = yes) counts only when it is the cell's only matching
run, a long run whose warm-up is its one sample besides one repetition,
marked "w". A cell without a matching run shows its status instead:
">3600" for a timeout (the run's limit), "killed", "refused" for an error.

A cell ends with "!" when, during one of its timed runs, the rest of the
machine used more than OTHERS_CORES_MAX cores on average (others_cores,
from bench/record.py); those runs are listed under the tables. Records made
before bench/record.py measured it are never marked.
"""
import argparse
import json
import os
import statistics
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from record import status  # noqa: E402
from rescore import compare_of, depth_of  # noqa: E402

# Chosen from exp-010, on the rig: on an idle machine, the rest of it used
# at most 0.045 cores during a run (22 runs, 2 s to 14 min); a busy loop on
# one thread for a quarter of a run showed as 0.27 to 0.31 cores and did not
# change its time; on 4 threads (2.0 cores), 4 to 5% slower; on 16 threads
# (7.0 to 7.3 cores), 16 to 19% slower.
OTHERS_CORES_MAX = 0.1


def cells(paths, oracle, config=None):
    """{(config, workers): {"checker:mode": cell}}, where a cell is a tuple
    (median wall s, n, min, max, median RSS GiB, only the warm-up, the runs
    over OTHERS_CORES_MAX) for the matching runs, else the last run's status: ">TIMEOUT" for a timeout,
    "killed", "refused" for an error."""
    runs_of = {}
    for path in paths:
        with open(path) as f:
            for line in f:
                r = json.loads(line)
                if config and r["config"] != config:
                    continue
                r = {**r, "depth": depth_of(r)}
                st, _ = status(r, oracle.get(r["config"]), r["exit_code"], compare_of(r),
                               r.get("wall_s"), r.get("timeout_s"))
                key = (r["config"], r["workers"])
                runs_of.setdefault(key, {}).setdefault(f"{r['checker']}:{r['mode']}", []).append((st, r))
    result = {}
    for key, rows in runs_of.items():
        out = result[key] = {}
        for cm, runs in rows.items():
            ok = [r for st, r in runs if st == "match"]
            timed = [r for r in ok if r.get("tags", {}).get("warmup") != "yes"] or ok
            if timed:
                walls = [r["wall_s"] for r in timed]
                rss = statistics.median(r["max_rss_kib"] for r in timed) / 2**20
                only_warm = all(r.get("tags", {}).get("warmup") == "yes" for r in timed)
                busy = [r for r in timed if (r.get("others_cores") or 0) > OTHERS_CORES_MAX]
                out[cm] = (statistics.median(walls), len(walls), min(walls), max(walls), rss,
                           only_warm, busy)
            else:
                st, r = runs[-1]
                out[cm] = {"timeout": f">{r['timeout_s']}", "killed": "killed",
                           "error": "refused"}.get(st, st)
    return result


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--oracle", default="oracle/oubliette.json")
    p.add_argument("--config")
    p.add_argument("records", nargs="+")
    a = p.parse_args()
    with open(a.oracle) as f:
        oracle = json.load(f)
    table = cells(a.records, oracle, a.config)
    busy = []
    for (config, workers) in sorted(table):
        out = table[(config, workers)]
        tlc = out.get("tlc:tuned")
        base = tlc[0] if isinstance(tlc, tuple) else None
        print(f"\n{config}, {workers} worker{'s' if workers > 1 else ''}")
        print(f"  {'checker:mode':20} {'median s':>9} {'n':>2} {'min-max s':>17} {'RSS GiB':>8} {'vs TLC':>7}")

        def key(item):
            v = item[1]
            return (0, v[0]) if isinstance(v, tuple) else (1, 0)
        for cm, v in sorted(out.items(), key=key):
            if isinstance(v, tuple):
                med, n, lo, hi, rss, w, b = v
                busy += [(cm, r) for r in b]
                x = f"{base / med:6.2f}x" if base else ""
                print(f"  {cm:20} {med:9.1f} {n:>2}{'w' if w else ' '}"
                      f"{lo:8.1f}-{hi:<8.1f} {rss:8.2f} {x:>7}" + (" !" if b else ""))
            else:
                print(f"  {cm:20} {v:>9}")
    if busy:
        print(f"\n! the rest of the machine used over {OTHERS_CORES_MAX} cores during:")
        for cm, r in busy:
            print(f"  {r['config']} w={r['workers']} {cm} started {r['started']}:"
                  f" {r['others_cores']} cores beside a {r['wall_s']} s run")


if __name__ == "__main__":
    main()
