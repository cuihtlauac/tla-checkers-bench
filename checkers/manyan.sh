# Manyan (soasme/manyan) 0.31.1, the C11 command line built from tag
# v0.31.1. Sourced by bench/run.sh, in the checkers' container
# (bench/in-container.sh).
#
# Modes:
#   default   the interpreter
#   jit       -jit: checks and actions compiled with the system C compiler
#             (documented in Manyan's README, not in its usage line)

MODES="default jit"

tool_version() { manyan -version 2>&1 | head -1; }

tool_command() { # spec_dir config workers mode
  local c=$2 w=$3 jit=()
  [ "$4" = jit ] && jit=(-jit)
  FLAGS="${jit[*]} -workers $w"
  CMD=(manyan "${jit[@]}" -workers "$w" -config "$c.cfg" "$c.tla")
}
