# Waiting for an idle machine, sourced by bench/timing.sh and
# bench/veil_build_time.sh.
#
#   busy_cores   prints the cores busy over 2 s, from the "cpu" line of
#                /proc/stat (all but idle and iowait), since the load average
#                stays high for minutes after a run on every thread
#   wait_idle    returns once under one core is busy over 2 s, or after 30 min
#                of waiting (saying so); sets WAITED (seconds) and BUSY (the
#                last busy_cores)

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
