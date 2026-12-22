#!/usr/bin/env bash
# The timed runs, on the rig: each checker and mode on each configuration and
# worker count, one at a time, into _runs/timing.jsonl.
#
#   . scripts/rig-env.sh
#   bench/timing.sh [-o FILE] [-t TIMEOUT] checker:mode... [-- config:workers,workers...]
#
# Default configurations: design_core on 1, 8, 32 and 64 workers; the other
# thirteen on 1 and 32. N workers run on N whole physical cores, both SMT
# threads of each (the rig numbers its 32 cores 0-31 and their siblings
# 32-63: taskset -c 0-(N-1),32-(31+N)), so that a runtime's own threads
# (garbage collector, JIT) have a second thread; from 32 workers on, every
# hardware thread (0-63), so 32 and 64 workers differ only in worker count.
#
# Each cell starts with a warm-up run (recorded, tagged warmup=yes); then 5
# timed runs if the warm-up took under 2 min, 3 under 20 min, 1 beyond. A run
# that is not a match ends the cell: it is recorded, never repeated. Before
# each run the script waits until the machine is idle (under one core busy
# over 2 s, from /proc/stat), since the load average stays high for minutes
# after a run on every thread; the wait is in the record's tags.
set -uo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
out=_runs/timing.jsonl timeout=7200
while [ $# -gt 0 ]; do
  case $1 in
    -o) out=$2; shift 2 ;;
    -t) timeout=$2; shift 2 ;;
    *) break ;;
  esac
done
checkers=()
while [ $# -gt 0 ] && [ "$1" != -- ]; do checkers+=("$1"); shift; done
[ "${1:-}" = -- ] && shift
cells=("$@")
if [ ${#cells[@]} -eq 0 ]; then
  cells=(design_core:1,8,32,64)
  for c in $(ls corpus/oubliette | grep -v '^design_core$'); do cells+=("$c:1,32"); done
fi
[ ${#checkers[@]} -gt 0 ] || { sed -n '2,18p' "$0" >&2; exit 2; }

busy_cores() { # cores busy over 2 s
  local a b
  a=($(head -1 /proc/stat)); sleep 2; b=($(head -1 /proc/stat))
  python3 -I -c '
import os, sys
a = list(map(int, sys.argv[1].split())); b = list(map(int, sys.argv[2].split()))
d = [y - x for x, y in zip(a, b)]
total, idle = sum(d), d[3] + d[4]
print(f"{(total - idle) / total * os.cpu_count():.2f}")' "${a[*]:1}" "${b[*]:1}"
}

wait_idle() {
  local t0=$SECONDS b
  while b=$(busy_cores); python3 -I -c "import sys; sys.exit(float('$b') < 1)"; do
    [ $((SECONDS - t0)) -gt 1800 ] && { echo "still busy ($b cores) after 30 min: running anyway" >&2; break; }
  done
  WAITED=$((SECONDS - t0)) BUSY=$b
}

cpus_for() { if [ "$1" -ge 32 ]; then echo 0-63; else echo "0-$(($1 - 1)),32-$((31 + $1))"; fi; }

for cell in "${cells[@]}"; do
  config=${cell%%:*}
  for w in ${cell#*:}; do w=${w//,/ }; for workers in $w; do
    for cm in "${checkers[@]}"; do
      checker=${cm%%:*} mode=${cm#*:}
      run=0 reps=1 rep=0
      while [ $run -le $reps ]; do
        wait_idle
        warm=no; [ $run -eq 0 ] && warm=yes
        t0=$(date +%s.%N)
        bench/run.sh --host rig --timeout "$timeout" --out "$out" --cpus "$(cpus_for "$workers")" \
          --mode "$mode" --tag "rep=$run" --tag "warmup=$warm" --tag "idle_wait_s=$WAITED" \
          --tag "busy_cores_before=$BUSY" "$checker" "$config" "$workers"
        st=$?
        took=$(python3 -I -c "import time; print(int(time.time() - $t0))")
        [ $st -eq 0 ] || break
        if [ $run -eq 0 ]; then
          if [ "$took" -lt 120 ]; then reps=5; elif [ "$took" -lt 1200 ]; then reps=3; else reps=1; fi
        fi
        run=$((run + 1))
      done
    done
  done; done
done
