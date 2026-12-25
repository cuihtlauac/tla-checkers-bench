#!/usr/bin/env python3
"""Read a model checker's output in TLC's format on stdin; print one JSON
object with what the benchmark compares:

  verdict       "ok" (no error found), "violation" (an invariant is
                violated), "deadlock" (a state with no successor, which
                TLC reports unless run with -deadlock), or "error"
                (anything else; see "error")
  violated      the name of the violated invariant
  distinct      distinct states found (last summary line)
  generated     states generated (last summary line)
  left          states left on the queue (last summary line)
  depth         "The depth of the complete state graph search is N"
  trace_length  the number of states of the counterexample
  trace_actions the action of each state of the counterexample, as the
                checker names it between "<" and ">", without TLC's
                " line L, col C to ... of module M" ("Initial predicate"
                for the first)
  error         the first "Error:" line when the verdict is "error"

Fields a checker does not print are null. Progress lines ("Progress(N)
... states generated (...)") are not summary lines and are ignored. The
summary may lack "states left on queue" and a state its "<action>" (tla-mc
prints "N states generated, M distinct states found. Depth D." and "State
N:"); an adapter's own parser reads the rest.
"""
import json
import re
import sys


def num(s):
    return int(s.replace(",", ""))


def parse(text):
    out = dict.fromkeys(
        ["verdict", "violated", "distinct", "generated", "left", "depth",
         "trace_length", "trace_actions", "error"])
    m = re.search(r"Error: Invariant (\S+) is violated", text)
    if m:
        out["verdict"], out["violated"] = "violation", m.group(1)
    elif re.search(r"^Error: Deadlock reached\.", text, re.M):
        out["verdict"] = "deadlock"
    elif re.search(r"No error has been found", text):
        out["verdict"] = "ok"
    else:
        out["verdict"] = "error"
        e = re.search(r"^.*Error:.*$", text, re.M)
        out["error"] = e.group(0).strip() if e else None
    summaries = re.findall(
        r"([\d,]+) states generated, ([\d,]+) distinct states found"
        r"(?:, ([\d,]+) states left on queue)?", text)
    if summaries:
        g, d, q = summaries[-1]
        out["generated"], out["distinct"] = num(g), num(d)
        out["left"] = num(q) if q else None
    depth = re.findall(r"depth of the complete state graph search is ([\d,]+)", text)
    if depth:
        out["depth"] = num(depth[-1])
    states = re.findall(r"^State (\d+):(?: <(.+?)(?: line \d+, col .*)?>)?\s*$",
                        text, re.M)
    if states:
        out["trace_length"] = int(states[-1][0])
        out["trace_actions"] = [a or None for _, a in states]
    return out


if __name__ == "__main__":
    json.dump(parse(sys.stdin.read()), sys.stdout)
    sys.stdout.write("\n")
