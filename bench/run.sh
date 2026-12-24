#!/usr/bin/env bash
# Run one checker on one configuration of the corpus, once, and record it.
#
#   bench/run.sh [options] <checker> <config> <workers>
#
#   --mode M      the adapter's mode (default: the first of its MODES)
#   --host H      laptop or rig (default: $BENCH_HOST, else laptop); never a hostname
#   --timeout S   seconds before the run is stopped (default 1800)
#   --cpus LIST   run under taskset -c LIST
#   --out FILE    append the record to FILE (default _runs/results.jsonl)
#   --keep        keep the run directory even when the run matches
#   --tag K=V     add K: V to the record (repeatable), e.g. rep=2, warmup=yes
#
# <checker> names an adapter, checkers/<checker>.sh, which defines MODES and
# tool_version, tool_command, and optionally tool_parse (default: TLC's
# output format, bench/parse_tlc.py), tool_compare MODE WORKERS (what the
# counts are compared on: all, distinct or verdict; default all) and
# CORPUS_FILES (the prefix of the corpus/SHA256SUMS lines of what it reads;
# default ./oubliette/<config>/, the configuration's TLA+). tool_command may
# set BUILD_S, the seconds it spent building for this configuration first.
#
# Each run happens in a fresh copy of corpus/oubliette/<config> under _runs/,
# since some checkers write next to the spec (TLC's trace exploration spec).
# bench/record.py writes the record: the outcome and its comparison with
# oracle/oubliette.json, wall, user and system time, peak RSS (GNU time: the
# largest single process, not the sum over a multi-process checker), the load
# average before and after, what the rest of the machine did meanwhile (its
# CPU time besides the run's, from /proc/stat, and the CPU pressure stall
# time, from /proc/pressure/cpu), the hardware, the checker's version and
# flags, the hash of the corpus files the checker read (the sha256 of their
# lines in corpus/SHA256SUMS) and of the harness (bench/harness_hash.py).
# The exit status is 0 for a match.
set -uo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)

mode="" host=${BENCH_HOST:-laptop} timeout=1800 cpus="" out=$ROOT/_runs/results.jsonl keep=false
tags=()
while [ $# -gt 0 ]; do
  case $1 in
    --mode) mode=$2; shift 2 ;;
    --host) host=$2; shift 2 ;;
    --timeout) timeout=$2; shift 2 ;;
    --cpus) cpus=$2; shift 2 ;;
    --out) out=$2; shift 2 ;;
    --keep) keep=true; shift ;;
    --tag) tags+=(--tag "$2"); shift 2 ;;
    -*) echo "run.sh: unknown option $1" >&2; exit 2 ;;
    *) break ;;
  esac
done
[ $# -eq 3 ] || { sed -n '2,25p' "$0" >&2; exit 2; }
checker=$1 config=$2 workers=$3
case $host in laptop|rig) ;; *) echo "run.sh: --host is laptop or rig" >&2; exit 2 ;; esac
adapter=$ROOT/checkers/$checker.sh
[ -f "$adapter" ] || { echo "run.sh: no adapter $adapter" >&2; exit 2; }
[ -d "$ROOT/corpus/oubliette/$config" ] || { echo "run.sh: no configuration $config" >&2; exit 2; }

tool_parse() { python3 -I "$ROOT/bench/parse_tlc.py" <"$1"; }
tool_compare() { echo all; }
# shellcheck source=/dev/null
. "$adapter"
mode=${mode:-${MODES%% *}}
case " $MODES " in *" $mode "*) ;; *) echo "run.sh: $checker has no mode $mode ($MODES)" >&2; exit 2 ;; esac

mkdir -p "$ROOT/_runs" "$(dirname "$out")"
rundir=$(mktemp -d "$ROOT/_runs/$checker-$mode-$config-w$workers.XXXXXX")
cp -r "$ROOT/corpus/oubliette/$config" "$rundir/spec"
CMD=() FLAGS="" BUILD_S=""
tool_command "$rundir/spec" "$config" "$workers" "$mode"
[ ${#CMD[@]} -gt 0 ] || { echo "run.sh: $checker gave no command" >&2; exit 2; }
pin=()
[ -n "$cpus" ] && pin=(taskset -c "$cpus")

psi_some() { sed -n 's/^some .*total=//p' /proc/pressure/cpu 2>/dev/null; }
load_before=$(cut -d' ' -f1 /proc/loadavg)
started=$(date -u +%Y-%m-%dT%H:%M:%SZ)
psi_before=$(psi_some) stat_before=$(head -1 /proc/stat)
( cd "$rundir/spec" &&
  /usr/bin/time -f '%e %U %S %M' -o "$rundir/time.txt" \
    timeout --kill-after=30 "$timeout" "${pin[@]}" "${CMD[@]}" >"$rundir/out.log" 2>&1 )
rc=$?
stat_after=$(head -1 /proc/stat) psi_after=$(psi_some)
load_after=$(cut -d' ' -f1 /proc/loadavg)

corpus=$(grep -F " ${CORPUS_FILES:-./oubliette/$config/}" "$ROOT/corpus/SHA256SUMS" |
  sha256sum | cut -d' ' -f1)
tool_parse "$rundir/out.log" |
  python3 -I "$ROOT/bench/record.py" \
    --checker "$checker" --mode "$mode" --version "$(tool_version "$mode")" \
    --flags "$FLAGS" --config "$config" --workers "$workers" --host "$host" \
    --cpus "$cpus" --started "$started" --timeout "$timeout" --rc "$rc" \
    --time-file "$rundir/time.txt" --oracle "$ROOT/oracle/oubliette.json" \
    --corpus "$corpus" --out "$out" --load-before "$load_before" \
    --load-after "$load_after" --compare "$(tool_compare "$mode" "$workers")" \
    --build-s "${BUILD_S:-}" --root "$ROOT" \
    --stat-before "$stat_before" --stat-after "$stat_after" \
    --psi-before "$psi_before" --psi-after "$psi_after" "${tags[@]}" \
    --rundir "${rundir#"$ROOT"/}"
status=$?
if [ "$status" -eq 0 ] && ! $keep; then rm -rf "$rundir"; fi
exit "$status"
