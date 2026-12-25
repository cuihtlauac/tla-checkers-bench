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
machine used more than its host's OTHERS_CORES_MAX cores on average
(others_cores, from bench/record.py); those runs are listed under the
tables. Records made before bench/record.py measured it are never marked.

Runs of different versions of a checker and mode are never pooled: when the
records hold several, each version is a row of its own,
"checker:mode@version" (and the speed-up needs a single tlc:tuned).
"""
import argparse
import json
import os
import statistics
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from record import status  # noqa: E402
from rescore import compare_of, depth_of  # noqa: E402

# Per host, from data:
# - rig, exp-010: on an idle machine, the rest of it used at most 0.045
#   cores during a run (22 runs, 2 s to 14 min); a busy loop on one thread
#   for a quarter of a run showed as 0.27 to 0.31 cores and did not change
#   its time; on 4 threads (2.0 cores), 4 to 5% slower; on 16 threads (7.0
#   to 7.3 cores), 16 to 19% slower.
# - laptop, exp-012: idle, with its desktop session, the rest of it used
#   0.085 to 0.273 cores beside a Veil build (18 builds, exp-011 and
#   exp-012), with no change in the build's time; 0.66 cores (one busy
#   thread for 30 s of a 55 s build) made it 8% slower, 1.1 to 1.2 cores 12
#   to 14%, 2.1 cores 18%, 3.7 cores 30%. No load tried above the floor was
#   harmless there, so its threshold is just above the floor.
# A host with no threshold of its own gets the smallest.
OTHERS_CORES_MAX = {"rig": 0.1, "laptop": 0.3}


def others_max(record):
    """The threshold for the record's host."""
    return OTHERS_CORES_MAX.get(record.get("host"), min(OTHERS_CORES_MAX.values()))


def cells(paths, oracle, config=None, newest=False):
    """{(config, workers): {"checker:mode": cell}}, where a cell is a tuple
    (median wall s, n, min, max, median RSS GiB, only the warm-up, the runs
    over their host's OTHERS_CORES_MAX) for the matching runs, else the last
    run's status: ">TIMEOUT" for a timeout, "killed", "refused" for an
    error.

    Runs of different versions of a checker:mode are different checkers,
    never pooled. When the records hold several versions of one, its rows
    are "checker:mode@version", one per version; with newest, only the
    version of its most recent run is kept, under "checker:mode", and the
    versions left out are named on stderr."""
    records = []
    for path in paths:
        with open(path) as f:
            for line in f:
                r = json.loads(line)
                if not config or r["config"] == config:
                    records.append(r)
    last = {}  # checker:mode -> {version: its most recent start}
    for r in records:
        v = last.setdefault(f"{r['checker']}:{r['mode']}", {})
        v[r["version"]] = max(v.get(r["version"], ""), r["started"])
    keep = {cm: max(v, key=v.get) for cm, v in last.items() if len(v) > 1}
    if newest:
        for cm, k in sorted(keep.items()):
            print(f"{cm}: {k} only; left out: {'; '.join(sorted(set(last[cm]) - {k}))}",
                  file=sys.stderr)
    runs_of = {}
    for r in records:
        cm = f"{r['checker']}:{r['mode']}"
        if cm in keep:
            if not newest:
                cm += f"@{r['version']}"
            elif r["version"] != keep[cm]:
                continue
        r = {**r, "depth": depth_of(r)}
        st, _ = status(r, oracle.get(r["config"]), r["exit_code"], compare_of(r),
                       r.get("wall_s"), r.get("timeout_s"))
        runs_of.setdefault((r["config"], r["workers"]), {}).setdefault(cm, []).append((st, r))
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
                busy = [r for r in timed if (r.get("others_cores") or 0) > others_max(r)]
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
        wd = max([20, *map(len, out)])
        print(f"  {'checker:mode':{wd}} {'median s':>9} {'n':>2} {'min-max s':>17} {'RSS GiB':>8} {'vs TLC':>7}")

        def key(item):
            v = item[1]
            return (0, v[0]) if isinstance(v, tuple) else (1, 0)
        for cm, v in sorted(out.items(), key=key):
            if isinstance(v, tuple):
                med, n, lo, hi, rss, w, b = v
                busy += [(cm, r) for r in b]
                x = f"{base / med:6.2f}x" if base else ""
                print(f"  {cm:{wd}} {med:9.1f} {n:>2}{'w' if w else ' '}"
                      f"{lo:8.1f}-{hi:<8.1f} {rss:8.2f} {x:>7}" + (" !" if b else ""))
            else:
                print(f"  {cm:{wd}} {v:>9}")
    if busy:
        print("\n! the rest of the machine used over its host's threshold"
              f" ({', '.join(f'{h} {v}' for h, v in OTHERS_CORES_MAX.items())} cores) during:")
        for cm, r in busy:
            print(f"  {r['config']} w={r['workers']} {cm} on the {r.get('host')} started {r['started']}:"
                  f" {r['others_cores']} cores beside a {r['wall_s']} s run")


if __name__ == "__main__":
    main()
