# warpspec 0.4.0, crates.io, on CPU (no NVIDIA GPU here). Sourced by
# bench/run.sh, in the checkers' container (bench/in-container.sh).
#
# Modes: warpspec's TLC-compatible command line (warpspec tlc), with each of
# the CPU backends `warpspec check --help` documents (--cpu-backend, or
# WARPSPEC_CPU_BACKEND, which warpspec tlc reads):
#   tlc     the default, auto: the interpreter on cold checks, then Cranelift
#           (past 25,000 states or 25 ms)
#   jit     Cranelift only; refuses a model it cannot compile
#   rustc   a runner built by cargo and rustc, cached; the first run of a
#           configuration includes the build
# (interp, the interpreter alone, is no fast mode and is not run.)

MODES="tlc jit rustc"

tool_version() { warpspec --version 2>&1 | head -1; }

tool_command() { # spec_dir config workers mode
  local c=$2 w=$3 env=()
  [ "$4" != tlc ] && env=(env "WARPSPEC_CPU_BACKEND=$4")
  FLAGS="${env[*]:1} tlc -workers $w"
  FLAGS=${FLAGS# }
  CMD=("${env[@]}" warpspec tlc -workers "$w" -config "$c.cfg" "$c.tla")
}
