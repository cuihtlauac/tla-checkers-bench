# tla-mc (ddalton/tla-mc) 0.4.3, crates.io. Sourced by bench/run.sh, in the
# checkers' container (bench/in-container.sh).
#
# Modes:
#   default   the closure engine (tla-mc's default evaluator)
#   compile   -compile: the spec translated to Rust and built (cargo, offline,
#             cached in TLAMC_CACHE), then run natively; the first run of a
#             configuration includes the build

MODES="default compile"

tool_version() { tla-mc -version 2>&1 | head -1; }

tool_command() { # spec_dir config workers mode
  local c=$2 w=$3 compile=()
  [ "$4" = compile ] && compile=(-compile)
  FLAGS="${compile[*]} -workers $w"
  CMD=(tla-mc "${compile[@]}" -workers "$w" -config "$c.cfg" "$c.tla")
}

# tla-mc's "Depth D." and TLC's depth agree on a completed search
# (design_core: both 41) and differ by one on a counterexample, where TLC
# counts the violating state's level and tla-mc one less (the smallest
# mutant: tla-mc Depth 3, TLC depth 4, a 4-state counterexample). So the
# depth is D on a completed search and D+1 on a violation.
tool_parse() {
  python3 -I "$ROOT/bench/parse_tlc.py" <"$1" | python3 -I -c '
import json, re, sys
out = json.load(sys.stdin)
m = re.findall(r"distinct states found\. Depth (\d+)\.", open(sys.argv[1]).read())
if out["depth"] is None and m:
    d = int(m[-1])
    out["depth_raw"] = d
    out["depth"] = d + 1 if out["verdict"] == "violation" else d
json.dump(out, sys.stdout)' "$1"
}
