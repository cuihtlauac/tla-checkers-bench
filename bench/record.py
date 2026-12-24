#!/usr/bin/env python3
"""Assemble one run's record, compare it with the oracle, append it as one
JSON line to the results file, and print a one-line summary.

Called by bench/run.sh; every value comes from the command line. The parsed
outcome (bench/parse_tlc.py or an adapter's own parser) is read on stdin.

Status:
  match      verdict as the oracle's; for a violation, the same invariant
             and a counterexample no shorter than the oracle's (a shortest
             one); for a configuration that holds, the same distinct states
             and depth, as far as the adapter says they compare (--compare):
             "all" (both), "distinct" (TLC on several workers, whose depth
             "might differ across runs"), "verdict" (tlx's default mode,
             whose reductions change the counts)
  mismatch   anything that differs from the oracle
  unchecked  the verdict matches but the checker does not print the counts
             or the counterexample's length
  timeout    the run was stopped by the timeout
  killed     killed (SIGKILL) before the timeout: the memory cap or the OOM
             killer
  error      no verdict (crash, refusal, unsupported construct)
  no-oracle  no oracle entry for this configuration yet
"""
import argparse
import json
import os
import platform
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness_hash import harness  # noqa: E402


def hardware():
    model = None
    with open("/proc/cpuinfo") as f:
        for line in f:
            if line.startswith("model name"):
                model = line.split(":", 1)[1].strip()
                break
    with open("/proc/meminfo") as f:
        mem_kb = int(f.readline().split()[1])
    return {"cpu": model, "threads": os.cpu_count(),
            "ram_gib": round(mem_kb / 2**20, 1), "kernel": platform.release()}


def read_time(path):
    # GNU time -f '%e %U %S %M'; a non-zero exit adds a line before it
    try:
        with open(path) as f:
            last = [l for l in f.read().splitlines() if l.strip()][-1]
        wall, user, sys_, rss = last.split()
        return {"wall_s": float(wall), "user_s": float(user),
                "sys_s": float(sys_), "max_rss_kib": int(rss)}
    except (OSError, IndexError, ValueError):
        return {"wall_s": None, "user_s": None, "sys_s": None, "max_rss_kib": None}


def others(stat_before, stat_after, psi_before, psi_after, user_s, sys_s, wall_s):
    """What the rest of the machine did during the run. From the "cpu" line
    of /proc/stat before and after: the machine's busy time (user, nice,
    system, irq, softirq, steal; guest is already in user) less the run's
    user and system time, in seconds and in cores over the run's wall time.
    From /proc/pressure/cpu: the growth of "some total", the time some task
    was waiting for a CPU, the run's own threads included."""
    out = {"others_cpu_s": None, "others_cores": None, "cpu_some_s": None}
    try:
        a = [int(x) for x in stat_before.split()[1:9]]
        b = [int(x) for x in stat_after.split()[1:9]]
        busy = sum(b[i] - a[i] for i in (0, 1, 2, 5, 6, 7)) / os.sysconf("SC_CLK_TCK")
        if user_s is not None and sys_s is not None:
            out["others_cpu_s"] = round(busy - user_s - sys_s, 2)
            if wall_s:
                out["others_cores"] = round(out["others_cpu_s"] / wall_s, 3)
    except (ValueError, IndexError):
        pass
    try:
        out["cpu_some_s"] = round((int(psi_after) - int(psi_before)) / 1e6, 3)
    except ValueError:
        pass
    return out


def status(parsed, oracle, rc, compare, wall=None, timeout=None):
    # timeout exits 124 when its TERM ends the run, 137 when its KILL does
    # (--kill-after); a 137 well before the timeout is another SIGKILL
    if rc == 124 or (rc == 137 and (wall is None or timeout is None
                                    or wall >= timeout)):
        return "timeout", "stopped by the timeout"
    if rc == 137:
        return "killed", f"SIGKILL after {wall} s (memory cap or OOM killer)"
    if parsed["verdict"] in (None, "error"):
        return "error", parsed.get("error") or f"exit code {rc}, no verdict"
    if oracle is None:
        return "no-oracle", None
    if parsed["verdict"] != oracle["verdict"]:
        return "mismatch", f"verdict {parsed['verdict']}, oracle {oracle['verdict']}"
    if parsed["verdict"] == "violation":
        if parsed["violated"] != oracle["violated"]:
            return "mismatch", f"violated {parsed['violated']}, oracle {oracle['violated']}"
        # Every configuration has one invariant, q_inv, so the name says
        # little. The oracle's counterexample is a shortest one (TLC on one
        # worker searches breadth-first): a shorter one is wrong.
        if parsed.get("trace_length") is None:
            return "unchecked", "counterexample length not printed"
        if parsed["trace_length"] < oracle["trace_length"]:
            return "mismatch", (f"counterexample of {parsed['trace_length']} states,"
                                f" the shortest has {oracle['trace_length']}")
        return "match", None
    if compare == "verdict":
        return "match", "counts not comparable in this mode"
    diffs = []
    for k in ("distinct",) if compare == "distinct" else ("distinct", "depth"):
        if parsed.get(k) is None:
            return "unchecked", f"{k} not printed"
        if parsed[k] != oracle[k]:
            diffs.append(f"{k} {parsed[k]}, oracle {oracle[k]}")
    return ("mismatch", "; ".join(diffs)) if diffs else ("match", None)


def main():
    p = argparse.ArgumentParser()
    for a in ("checker", "mode", "version", "flags", "config", "host", "cpus",
              "started", "time_file", "oracle", "corpus", "out", "load_before",
              "load_after", "rundir", "build_s", "root", "stat_before",
              "stat_after", "psi_before", "psi_after"):
        p.add_argument("--" + a.replace("_", "-"), dest=a, default="")
    p.add_argument("--workers", type=int, required=True)
    p.add_argument("--timeout", type=int, required=True)
    p.add_argument("--rc", type=int, required=True)
    p.add_argument("--compare", choices=("all", "distinct", "verdict"), default="all")
    # what bench/run.sh passed before --compare (runs started then end with it)
    p.add_argument("--comparable", choices=("yes", "no"))
    p.add_argument("--tag", action="append", default=[])
    a = p.parse_args()

    parsed = json.load(sys.stdin)
    try:
        with open(a.oracle) as f:
            oracle = json.load(f).get(a.config)
    except OSError:
        oracle = None
    times = read_time(a.time_file)
    if a.comparable is not None:
        a.compare = "all" if a.comparable == "yes" else "verdict"
    st, why = status(parsed, oracle, a.rc, a.compare, times["wall_s"], a.timeout)
    rec = {
        "status": st, "why": why,
        "checker": a.checker, "mode": a.mode, "version": a.version,
        "flags": a.flags, "config": a.config, "workers": a.workers,
        "cpus": a.cpus or None, "host": a.host, "hardware": hardware(),
        "started": a.started, "timeout_s": a.timeout, "exit_code": a.rc,
        "load_before": float(a.load_before), "load_after": float(a.load_after),
        **times,
        **others(a.stat_before, a.stat_after, a.psi_before, a.psi_after,
                 times["user_s"], times["sys_s"], times["wall_s"]), **parsed, "corpus": a.corpus,
        "build_s": float(a.build_s) if a.build_s else None,
        "compare": a.compare,
        "harness": harness(a.root) if a.root else None,
        "tags": dict(t.split("=", 1) for t in a.tag),
    }
    with open(a.out, "a") as f:
        f.write(json.dumps(rec) + "\n")
    wall = rec["wall_s"]
    rss = rec["max_rss_kib"]
    print(f"{st.upper():9} {a.checker}:{a.mode} {a.config} w={a.workers}"
          f" wall={wall}s rss={rss and round(rss / 1024)}MiB"
          f" distinct={parsed.get('distinct')} depth={parsed.get('depth')}"
          f" trace={parsed.get('trace_length')}" + (f"  ({why})" if why else "")
          + ("" if st in ("match", "no-oracle") else f"  [{a.rundir}]"))
    return 0 if st in ("match", "no-oracle", "unchecked") else 1


if __name__ == "__main__":
    sys.exit(main())
