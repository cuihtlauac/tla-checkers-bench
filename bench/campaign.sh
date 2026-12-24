#!/usr/bin/env bash
# Timed campaigns that outlive the session that started them: each one runs
# bench/timing.sh in a transient systemd user unit, bench-NAME, and keeps
# everything under _runs/campaigns/NAME/, where any later session reads it.
#
#   bench/campaign.sh start NAME [timing.sh args...]   start it; returns at once
#   bench/campaign.sh status [NAME]                    one campaign, or all
#   bench/campaign.sh log NAME [-f]                    its log: the end, or follow it
#   bench/campaign.sh stop NAME                        stop it (the run under way is lost)
#
# _runs/campaigns/NAME/ holds records.jsonl (the runs), progress.json
# (bench/timing.sh -p), log (timing.sh's and the runs' output), command (the
# arguments, and the names of the variables passed on) and harness.sha256
# (bench/harness_hash.py --manifest when it started). A name is used once.
# The unit gets the caller's PATH, BENCH_HOST, BENCH_LOCK, MEHAREE_ROOT and
# MEHAREE_SWITCH, when set, and sources scripts/rig-env.sh when it exists.
#
# On the rig, units outlive the last ssh session only if the user lingers,
# set once: loginctl enable-linger.
set -uo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
C=$ROOT/_runs/campaigns
FORWARD=(PATH BENCH_HOST BENCH_LOCK MEHAREE_ROOT MEHAREE_SWITCH)

die() { echo "campaign.sh: $*" >&2; exit 2; }
usage() { sed -n '2,9p' "$0" >&2; exit 2; }
named() {
  [ -n "${1:-}" ] || usage
  [[ $1 =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die "a name is letters, digits, '.', '_' and '-': $1"
  name=$1 dir=$C/$1 unit=bench-$1
}

status_of() { # name
  local name=$1 dir=$C/$1 state
  state=$(systemctl --user is-active "bench-$1" 2>/dev/null)
  python3 -I - "$name" "$state" "$dir/progress.json" "$dir/log" <<'EOF'
import datetime, json, re, sys
name, state, progress, log = sys.argv[1:]
now = datetime.datetime.now(datetime.timezone.utc)


def ago(t):
    s = int((now - datetime.datetime.fromisoformat(t.replace("Z", "+00:00"))).total_seconds())
    return f"{s // 3600}h{s % 3600 // 60:02}m" if s >= 3600 else f"{s // 60}m{s % 60:02}s"


try:
    with open(progress) as f:
        p = json.load(f)
except (OSError, ValueError):
    p = None
active = state in ("active", "activating", "reloading")
if p is None:
    print(f"{name}: {'starting' if active else 'no progress file, unit ' + (state or 'unknown')}")
    sys.exit(0)
counts = (f"{p['done']}/{p['planned']} items done, {p['runs']} runs,"
          f" {p['not_matching']} not matching")
if active:
    head = f"running for {ago(p['started'])}"
elif p["finished"]:
    head = f"{'finished' if p['exit'] == '0' else p['exit']} at {p['finished']}"
else:
    head = "ended without finishing (killed, crashed, or the machine restarted): see its log"
print(f"{name}: {head}; {counts}")
c = p["current"]
if c:
    rep = "warm-up" if c["rep"] == 0 else f"rep {c['rep']}/{c['reps']}"
    what = (f"[{p['done'] + 1}/{p['planned']}] {c['checker']}:{c['mode']}"
            f" {c['config']} w={c['workers']} {rep}")
    if active:
        print(f"  now: {what}, {c['phase']} for {ago(c['since'])}")
    else:
        print(f"  last: {what}, in phase {c['phase']} since {c['since']}")
try:
    with open(log, errors="replace") as f:
        recs = [l.rstrip() for l in f if re.match(
            r"(MATCH|MISMATCH|UNCHECKED|TIMEOUT|KILLED|ERROR|NO-ORACLE) ", l)]
except OSError:
    recs = []
for l in recs[-3:]:
    print(f"  {l}")
EOF
}

cmd=${1:-}; [ $# -gt 0 ] && shift
case $cmd in
  start)
    named "${1:-}"; shift
    [ -e "$dir" ] && die "_runs/campaigns/$name exists: a campaign name is used once"
    systemctl --user is-active --quiet "$unit" && die "$unit is already running"
    mkdir -p "$dir"
    env=() names=()
    for v in "${FORWARD[@]}"; do
      [ -n "${!v+x}" ] && { env+=(-E "$v"); names+=("$v"); }
    done
    { printf 'bench/timing.sh -o records.jsonl -p progress.json'
      for a in "$@"; do # quoted only where the shell needs it
        if [[ $a =~ ^[A-Za-z0-9_.,:=/+-]+$ ]]; then printf ' %s' "$a"; else printf ' %q' "$a"; fi
      done; echo
      echo "passed on: ${names[*]}"; } >"$dir/command"
    python3 -I "$ROOT/bench/harness_hash.py" --manifest "$ROOT" >"$dir/harness.sha256"
    if ! systemd-run --user --quiet --unit="$unit" --collect --working-directory="$ROOT" \
        -p StandardOutput="append:$dir/log" -p StandardError="append:$dir/log" \
        "${env[@]}" -- "$ROOT/bench/campaign.sh" _exec "$name" "$@"; then
      rm -rf "$dir"
      die "systemd-run failed: nothing started"
    fi
    echo "started $unit; bench/campaign.sh status $name"
    ;;
  _exec) # inside the unit
    named "${1:-}"; shift
    cd "$ROOT" || exit 2
    # shellcheck source=/dev/null
    [ -f scripts/rig-env.sh ] && . scripts/rig-env.sh
    exec bench/timing.sh -o "$dir/records.jsonl" -p "$dir/progress.json" "$@"
    ;;
  status)
    if [ $# -gt 0 ]; then
      named "$1"; [ -d "$dir" ] || die "no campaign $name"
      status_of "$name"
    else
      [ -d "$C" ] || { echo "no campaign"; exit 0; }
      for d in "$C"/*/; do [ -d "$d" ] && status_of "$(basename "$d")"; done
    fi
    ;;
  log)
    named "${1:-}"; [ -d "$dir" ] || die "no campaign $name"
    if [ "${2:-}" = -f ]; then exec tail -n 20 -F "$dir/log"; else tail -n 40 "$dir/log"; fi
    ;;
  stop)
    named "${1:-}"
    systemctl --user stop "$unit"
    ;;
  *) usage ;;
esac
