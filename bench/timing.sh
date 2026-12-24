#!/usr/bin/env bash
# The timed runs, on the rig: each checker and mode on each configuration and
# worker count, one at a time, into _runs/timing.jsonl.
#
#   . scripts/rig-env.sh
#   bench/timing.sh [-o FILE] [-p FILE] [-t TIMEOUT] checker:mode... [-- config:workers,workers...]
#
# On the rig, run it through bench/campaign.sh, so that it outlives the
# session that started it.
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
#
# Runs never overlap, across campaigns either: from the idle wait to the end
# of each run, the script holds an exclusive flock on $BENCH_LOCK (default
# ~/.local/state/bench/rig.lock, outside the checkout, so that another
# checkout, or any job that must not run beside a timed run, can take it:
# flock "$BENCH_LOCK" CMD). The wait for it is the tag lock_wait_s.
#
# The progress goes to -p FILE (default: FILE of -o, .progress.json for
# .jsonl), rewritten at each step: the items (checker, mode, configuration,
# worker count) planned and done, the runs and those not matching, the
# current item and its phase (lock, idle, run), and, at the end, finished
# and exit ("stopped" on SIGTERM or SIGINT). A line per step goes to stdout.
set -uo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
out=_runs/timing.jsonl timeout=7200 progress=""
while [ $# -gt 0 ]; do
  case $1 in
    -o) out=$2; shift 2 ;;
    -p) progress=$2; shift 2 ;;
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
[ ${#checkers[@]} -gt 0 ] || { sed -n '2,8p' "$0" >&2; exit 2; }
progress=${progress:-${out%.jsonl}.progress.json}
mkdir -p "$(dirname "$out")" "$(dirname "$progress")"

lock=${BENCH_LOCK:-${XDG_STATE_HOME:-$HOME/.local/state}/bench/rig.lock}
mkdir -p "$(dirname "$lock")"
exec 9>>"$lock" || { echo "timing.sh: cannot open the lock $lock" >&2; exit 2; }

planned=0
for cell in "${cells[@]}"; do
  for w in ${cell#*:}; do w=${w//,/ }; for _ in $w; do planned=$((planned + ${#checkers[@]})); done; done
done
started=$(date -u +%Y-%m-%dT%H:%M:%SZ)
item=0 done_items=0 runs=0 nonmatch=0 checker="" mode="" config="" workers="" run=0 reps=0
phase=start since=$started

progress() { # phase, or finished|stopped and the exit; rewrites $progress, prints the step
  local now finished=""
  now=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  if [ $# -gt 1 ]; then finished=$now; else phase=$1 since=$now; fi
  python3 -I -c '
import json, os, sys
(path, started, planned, done, runs, nonmatch, checker, mode, config, workers,
 run, reps, phase, since, finished, exit_) = sys.argv[1:]
cur = None if not checker or exit_ == "0" else {
    "checker": checker, "mode": mode, "config": config, "workers": int(workers),
    "rep": int(run), "reps": int(reps), "phase": phase, "since": since}
d = {"started": started, "planned": int(planned), "done": int(done),
     "runs": int(runs), "not_matching": int(nonmatch), "current": cur,
     "finished": finished or None, "exit": exit_ or None}
tmp = path + ".tmp"
with open(tmp, "w") as f:
    json.dump(d, f)
    f.write("\n")
os.replace(tmp, path)' "$progress" "$started" "$planned" "$done_items" "$runs" "$nonmatch" \
    "$checker" "$mode" "$config" "$workers" "$run" "$reps" "$phase" "$since" "$finished" "${2:-}"
  local what
  if [ -n "$finished" ]; then what="$1: $done_items/$planned items done, $runs runs, $nonmatch not matching"
  else
    local r="warm-up"; [ "$run" -gt 0 ] && r="rep $run/$reps"
    what="[$item/$planned] $checker:$mode $config w=$workers $r: $1"
  fi
  echo "$now $what"
}
# On a stop the run under way is not recorded: say which it was
trap 'echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) [$item/$planned] $checker:$mode $config w=$workers: stopped in phase $phase"
  progress stopped stopped; exit 143' TERM INT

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
      item=$((item + 1)) run=0 reps=1
      while [ $run -le $reps ]; do
        progress lock
        l0=$SECONDS
        flock 9
        lock_wait=$((SECONDS - l0))
        progress idle
        wait_idle
        warm=no; [ $run -eq 0 ] && warm=yes
        progress run
        t0=$(date +%s.%N)
        bench/run.sh --host rig --timeout "$timeout" --out "$out" --cpus "$(cpus_for "$workers")" \
          --mode "$mode" --tag "rep=$run" --tag "warmup=$warm" --tag "lock_wait_s=$lock_wait" \
          --tag "idle_wait_s=$WAITED" --tag "busy_cores_before=$BUSY" \
          "$checker" "$config" "$workers" 9>&-
        st=$?
        flock -u 9
        took=$(python3 -I -c "import time; print(int(time.time() - $t0))")
        runs=$((runs + 1))
        [ $st -eq 0 ] || { nonmatch=$((nonmatch + 1)); break; }
        if [ $run -eq 0 ]; then
          if [ "$took" -lt 120 ]; then reps=5; elif [ "$took" -lt 1200 ]; then reps=3; else reps=1; fi
        fi
        run=$((run + 1))
      done
      done_items=$((done_items + 1))
    done
  done; done
done
progress finished 0
