# TLA-ts (aidenybai/tla-ts), npm tla 0.0.23: TLC reimplemented in
# TypeScript, on Node 22. Sourced by bench/run.sh, in the checkers' container
# (bench/in-container.sh).
#
# Mode:
#   default   TLC's command line, as tla-ts takes it

MODES="default"

tool_version() { echo "tla 0.0.23 (npm), node $(node --version)"; }

tool_command() { # spec_dir config workers mode
  local c=$2 w=$3
  FLAGS="-workers $w"
  CMD=(tla -workers "$w" -config "$c.cfg" "$c.tla")
}
