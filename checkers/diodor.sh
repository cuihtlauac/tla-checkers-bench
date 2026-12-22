# Diodor (enode/diodor) 0.2.0: main at 9c6007a ("Prepare 0.2.0 for
# crates.io"), neither tagged nor on crates.io. Sourced by bench/run.sh, in
# the checkers' container (bench/in-container.sh).
#
# Modes:
#   exact         Diodor's default: canonical states, full structural
#                 equality, no fingerprint collision
#   fingerprint   --fingerprint: a 128-bit fingerprint visited set

MODES="exact fingerprint"

tool_version() { echo "$(diodor --version 2>&1 | head -1) (9c6007a)"; }

tool_command() { # spec_dir config workers mode
  local c=$2 w=$3 fp=()
  [ "$4" = fingerprint ] && fp=(--fingerprint)
  FLAGS="${fp[*]} -workers $w"
  CMD=(diodor check -workers "$w" -config "$c.cfg" "${fp[@]}" "$c.tla")
}
