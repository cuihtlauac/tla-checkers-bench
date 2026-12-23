#!/usr/bin/env python3
"""Compare run records with the oracle again, and print the table.

  bench/rescore.py [--oracle oracle/oubliette.json] RECORDS.jsonl...

Each record's status is computed anew with bench/record.py's rules, against
the oracle as it is now (a run made before the oracle existed says
"no-oracle"). The table has one row per checker and mode, one column per
configuration, or per configuration and worker count when the records have
several. A cell is the worst status of its runs, warm-ups included: "="
match, "X" mismatch, "?" unchecked (counts or counterexample length not
printed), "T" timeout, "K" killed before the timeout (memory), "E" error,
"-" no oracle, "." no run.
Every run that is not a match is listed under the table with its reason.

Two rules apply to records made before the adapters carried them:
- TLC on several workers compares distinct states only (compare_of);
- tla-mc's depth on a completed search is its raw "Depth" (depth_of): its
  adapter added one there too, until 2026-12-20.
"""
import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from record import status  # noqa: E402

MARK = {"match": "=", "mismatch": "X", "unchecked": "?", "timeout": "T",
        "killed": "K", "error": "E", "no-oracle": "-"}
WORST = ["mismatch", "error", "killed", "timeout", "unchecked", "no-oracle", "match"]


def compare_of(r):
    """What a record's counts are compared on. TLC on several workers
    compares distinct states only, as its depth "might differ across runs"
    (TLC's current-tools.md), which design_core showed (41 and 42 on 8
    workers). Older records carry counts_comparable instead of compare."""
    if r["checker"] == "tlc" and r["workers"] > 1:
        return "distinct"
    if "compare" in r:
        return r["compare"]
    return "all" if r.get("counts_comparable", True) else "verdict"


def depth_of(r):
    """tla-mc's depth: its raw "Depth" on a completed search (as TLC's), one
    more on a counterexample; the adapter added one in both cases at first."""
    if r["checker"] == "tla-mc" and r.get("depth_raw") is not None and r["verdict"] == "ok":
        return r["depth_raw"]
    return r.get("depth")


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--oracle", default="oracle/oubliette.json")
    p.add_argument("records", nargs="+")
    a = p.parse_args()
    with open(a.oracle) as f:
        oracle = json.load(f)
    runs = {}
    for path in a.records:
        with open(path) as f:
            for line in f:
                r = json.loads(line)
                r = {**r, "depth": depth_of(r)}
                runs.setdefault((r["checker"], r["mode"], r["config"], r["workers"]), []).append(r)
    by_workers = len({w for _, _, _, w in runs}) > 1
    cols = sorted({(cfg, w if by_workers else None) for _, _, cfg, w in runs},
                  key=lambda c: (c[0], c[1] or 0))
    rows = sorted({(c, m) for c, m, _, _ in runs})
    notes = []
    width = max(len(f"{c}:{m}") for c, m in rows)
    print(" " * width + "  " + " ".join(f"{i + 1:>2}" for i in range(len(cols))))
    for c, m in rows:
        cells = []
        for cfg, w in cols:
            rs = [r for (c2, m2, cfg2, w2), v in runs.items()
                  if (c2, m2, cfg2) == (c, m, cfg) and (w is None or w2 == w) for r in v]
            if not rs:
                cells.append(" .")
                continue
            sts = []
            for r in rs:
                st, why = status(r, oracle.get(cfg), r["exit_code"], compare_of(r),
                                 r.get("wall_s"), r.get("timeout_s"))
                sts.append(st)
                if st != "match":
                    notes.append(f"{c}:{m} {cfg} w={r['workers']}: {st}" + (f" ({why})" if why else ""))
            cells.append(f"{MARK[min(sts, key=WORST.index)]:>2}")
        print(f"{c + ':' + m:{width}}  " + " ".join(cells))
    print()
    for i, (cfg, w) in enumerate(cols):
        print(f"{i + 1:>2} {cfg}" + (f" w={w}" if w is not None else ""))
    if notes:
        print("\nNot a match:\n  " + "\n  ".join(notes))


if __name__ == "__main__":
    main()
