# everystate (mattzcarey/everystate) 0.4.13, crates.io. Sourced by
# bench/run.sh, in the checkers' container (bench/in-container.sh).
#
# Mode:
#   default   everystate's defaults: compiled plans and step cache, states in
#             memory, no memory limit

MODES="default"

tool_version() { everystate -version 2>&1 | head -1; }

tool_command() { # spec_dir config workers mode
  local c=$2 w=$3
  FLAGS="-workers $w"
  CMD=(everystate -workers "$w" -config "$c.cfg" "$c.tla")
}
