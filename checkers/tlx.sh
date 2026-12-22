# tlx (tlaplus-x/tlx) 0.3.2, crates.io. Sourced by bench/run.sh, in the
# checkers' container (bench/in-container.sh).
#
# Modes:
#   tlc       -tlc: "TLC-identical verdicts and state-space statistics"
#   default   tlx's default: the compiled tier with its reductions (automatic
#             symmetry, projection); verdicts as TLC's, but counts, depth and
#             counterexamples may differ, so only the verdict is compared

MODES="tlc default"

tool_version() { echo "tlx 0.3.2"; }
tool_compare() { if [ "$1" = tlc ]; then echo all; else echo verdict; fi; }

tool_command() { # spec_dir config workers mode
  local c=$2 w=$3 tlc=()
  [ "$4" = tlc ] && tlc=(-tlc)
  FLAGS="${tlc[*]} -workers $w"
  CMD=(tlx check "$c.tla" -config "$c.cfg" "${tlc[@]}" -workers "$w")
}
