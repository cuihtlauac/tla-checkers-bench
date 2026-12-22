# warpspec 0.4.0, crates.io, on CPU (no NVIDIA GPU here). Sourced by
# bench/run.sh, in the checkers' container (bench/in-container.sh).
#
# Mode:
#   tlc   warpspec's TLC-compatible command line (warpspec tlc), with its
#         default CPU backend (auto: interpreter for small specs, Cranelift
#         JIT past 25,000 states or 25 ms)

MODES="tlc"

tool_version() { warpspec --version 2>&1 | head -1; }

tool_command() { # spec_dir config workers mode
  local c=$2 w=$3
  FLAGS="tlc -workers $w"
  CMD=(warpspec tlc -workers "$w" -config "$c.cfg" "$c.tla")
}
