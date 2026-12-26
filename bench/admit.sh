#!/usr/bin/env bash
# Admission on the laptop: every checker and mode on every configuration,
# once, into _runs/admission.jsonl; bench/rescore.py then compares them with
# the oracle.
#
#   bench/admit.sh [-w WORKERS] [-t TIMEOUT] [checker[:mode]...] [-- config...]
#
# Defaults: 4 workers (the laptop's performance cores), 1800 s, every
# checker and mode below, every configuration, the violating ones first. The
# container's checkers run through bench/in-container.sh (no network, MEM
# cap); Veil and Méharée run on the host, in a systemd scope with the same
# memory cap (uncapped, Veil took 9.2 GB on design_secretmem and ran the
# laptop out of memory on design_fallback). The scope holds bench/run.sh
# too: OOMPolicy=continue keeps systemd from stopping the whole scope when
# the kernel kills the checker at the cap, so that run.sh survives to record
# the run as killed (with systemd's default, stop, no record was written).
set -uo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
workers=4 timeout=1800
while [ $# -gt 0 ]; do
  case $1 in
    -w) workers=$2; shift 2 ;;
    -t) timeout=$2; shift 2 ;;
    --) shift; break ;;
    *) break ;;
  esac
done
checkers=()
while [ $# -gt 0 ] && [ "$1" != -- ]; do checkers+=("$1"); shift; done
[ "${1:-}" = -- ] && shift
# tlx:default is left out here: its state projection analysis takes over 11 GB
# on this corpus (findings/tlx-default-projection), past the 8 GB cap; the
# rig, where every timed run is compared with the oracle, admits it.
[ ${#checkers[@]} -gt 0 ] || checkers=(tlx:tlc tla-mc:default
  tla-mc:compile warpspec:tlc everystate:default diodor:exact
  diodor:fingerprint manyan:default manyan:jit tla-ts:default veil:checker
  meharee:generated)
configs=("$@")
[ ${#configs[@]} -gt 0 ] || configs=($(ls corpus/oubliette | grep -v '^design_') \
  design_fork design_secretmem design_fallback design_core)

export SUPPRESS_BOLTDB_WARNING=1
for cfg in "${configs[@]}"; do
  for cm in "${checkers[@]}"; do
    checker=${cm%%:*} mode=${cm#*:}
    [ "$mode" = "$cm" ] && mode=""
    mem=${MEM:-8g}
    # podman takes 8g, systemd only 8G
    run=(systemd-run --user --scope -q -p "MemoryMax=${mem^^}" -p MemorySwapMax=0
      -p OOMPolicy=continue bench/run.sh)
    case $checker in veil|meharee) ;; *) run=(bench/in-container.sh) ;; esac
    "${run[@]}" --timeout "$timeout" --out _runs/admission.jsonl \
      ${mode:+--mode "$mode"} "$checker" "$cfg" "$workers" 2>&1 | grep -v BoltDB
  done
done
