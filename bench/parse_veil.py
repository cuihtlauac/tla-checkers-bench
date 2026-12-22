#!/usr/bin/env python3
"""Read the output of a checker compiled by Quint's Veil backend on stdin;
print the JSON object bench/parse_tlc.py prints.

The checker writes JSON documents one after another: {"start": ...}, progress
reports ({"details": {"modelCheck": {"metrics": {...}}}}), then the result
({"result": "no_violation_found", "explored_states": N} or {"result":
"found_violation", "violation": {"violates": [...]}, "trace": {"states":
[...]}}), as Quint reads it (node_modules/@informalsystems/quint/dist/src/
veilItf.js, readOutcome).

  verdict, violated  from the result; violated is "q_inv", the name TLC
                     reports, when the result names the configuration's
                     invariant (argument 1), as the TLA+ corpus calls it
  distinct           explored_states of the result when no violation is
                     found, else distinctStates of the last progress report
  generated          statesFound of the last progress report
  depth              diameter of the last progress report plus one: Veil
                     counts transitions, TLC counts states (a 4-state
                     counterexample has diameter 3 and TLC depth 4)
  veil_diameter      the diameter as Veil reports it
  trace_length       the number of states of the counterexample
  trace_actions      their transitions' labels ("after_init" first)
"""
import json
import sys


def documents(text):
    dec, i, out = json.JSONDecoder(), 0, []
    while i < len(text):
        while i < len(text) and text[i].isspace():
            i += 1
        if i >= len(text):
            break
        try:
            doc, i = dec.raw_decode(text, i)
        except json.JSONDecodeError:
            # not JSON (a crash message): skip the line
            j = text.find("\n", i)
            i = len(text) if j < 0 else j + 1
            continue
        out.append(doc)
    return out


def parse(text, invariant):
    out = dict.fromkeys(
        ["verdict", "violated", "distinct", "generated", "left", "depth",
         "veil_diameter", "trace_length", "trace_actions", "error"])
    docs = [d for d in documents(text) if isinstance(d, dict)]
    metrics = [d["details"]["modelCheck"]["metrics"] for d in docs
               if isinstance(d.get("details"), dict)
               and isinstance(d["details"].get("modelCheck"), dict)
               and "metrics" in d["details"]["modelCheck"]]
    if metrics:
        last = metrics[-1]
        out["distinct"] = last.get("distinctStates")
        out["generated"] = last.get("statesFound")
        out["left"] = last.get("queue")
        if last.get("diameter") is not None:
            out["veil_diameter"] = last["diameter"]
            out["depth"] = last["diameter"] + 1
    result = next((d for d in docs if isinstance(d.get("result"), str)), None)
    if result is None:
        out["verdict"] = "error"
        out["error"] = "no result: " + text.strip()[-300:]
    elif result["result"] == "no_violation_found":
        out["verdict"] = "ok"
        out["distinct"] = result.get("explored_states", out["distinct"])
    elif result["result"] == "found_violation":
        out["verdict"] = "violation"
        violates = result.get("violation", {}).get("violates", [])
        names = [str(v).strip("«»") for v in violates]
        out["violated"] = "q_inv" if invariant in names else ",".join(names)
        states = result.get("trace", {}).get("states", [])
        out["trace_length"] = len(states)
        out["trace_actions"] = [
            s["transition"] if isinstance(s.get("transition"), str)
            else s.get("transition", {}).get("name") for s in states]
    else:
        out["verdict"] = "error"
        out["error"] = f"result {result['result']}"
    return out


if __name__ == "__main__":
    json.dump(parse(sys.stdin.read(), sys.argv[1]), sys.stdout)
    sys.stdout.write("\n")
