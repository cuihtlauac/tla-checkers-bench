#!/usr/bin/env bash
# The time Veil takes to build each configuration's checker from a cold
# workspace, on the laptop (the rig has neither Quint nor Lean):
#
#   bench/veil_build_time.sh [config...]      # default: the 14 configurations
#
# Into _runs/veil-rebuild/<UTC stamp>/: each configuration is built by
# checkers/veil.sh's veil_build_locked into a directory of its own there,
# leaving the checkers that _runs/cache/veil holds (and the rig runs)
# untouched, and builds.jsonl gets a line per build.
#
# A build is cold when the workspace does not keep its configuration's
# checker (Quint then runs the kept one instead of building it), so first the
# workspace's kept checkers move to kept/; they are deleted only if each is
# byte for byte one in _runs/cache/veil, of which they are then copies.
#
# The script holds $BENCH_LOCK throughout, as bench/timing.sh does for a run,
# and before each build waits until the machine is idle (bench/idle.sh). Each
# build runs in a transient systemd user scope, whose cgroup counts the CPU
# time of every process of the build (GNU time misses part of it: Quint does
# not wait for all its descendants). Each line says:
#   build_s           seconds from quint verify's start to the start of the
#                     checker it built (checkers/veil.sh: a Quint user's wait)
#   scope_wall_s, scope_user_s, scope_sys_s, scope_peak_mib
#                     the scope, to Quint's exit: its wall time, the CPU time
#                     and peak memory of its cgroup (this script's polling for
#                     the checker included)
#   others_cpu_s, others_cores
#                     the machine's CPU time besides the scope's over
#                     scope_wall_s (bench/record.py's others); over
#                     bench/summary.py's threshold, the line printed ends
#                     with "! (over the threshold)"
#   idle_wait_s, busy_cores_before
#                     bench/idle.sh's wait before the build
#   power             on AC or not, and the power profile (power-profiles-daemon)
#   checker_sha256, same_as_cached, cached_build_s
#                     the new checker, and whether it is byte for byte the one
#                     _runs/cache/veil holds, whose build time is given
set -uo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
stamp=$(date -u +%Y%m%dT%H%M%SZ)
out=_runs/veil-rebuild/$stamp
VEIL_CACHE=$ROOT/$out
. checkers/veil.sh
. bench/idle.sh

configs=("$@")
[ ${#configs[@]} -gt 0 ] || configs=($(awk '{ print $1 }' corpus/quint/INVARIANTS))
[ -n "$VEIL_WORKSPACE" ] && [ -d "$VEIL_WORKSPACE/.lake/quint_checkers" ] ||
  { echo "veil_build_time.sh: no Veil workspace (VEIL_WORKSPACE)" >&2; exit 2; }
mkdir -p "$out/kept"

lock=${BENCH_LOCK:-${XDG_STATE_HOME:-$HOME/.local/state}/bench/rig.lock}
mkdir -p "$(dirname "$lock")"
exec 8>>"$lock" || { echo "veil_build_time.sh: cannot open the lock $lock" >&2; exit 2; }
flock 8

# The workspace's kept checkers: moved away, so that every build is cold
for d in "$VEIL_WORKSPACE"/.lake/quint_checkers/*/; do
  [ -d "$d" ] && mv "$d" "$out/kept/"
done
unmatched=0
for k in "$out"/kept/*/checker; do
  [ -f "$k" ] || continue
  h=$(sha256sum <"$k" | cut -d' ' -f1)
  m=$(for c in _runs/cache/veil/*/checker; do
        [ -f "$c" ] && [ "$(sha256sum <"$c" | cut -d' ' -f1)" = "$h" ] &&
          basename "$(dirname "$c")"
      done | head -1)
  if [ -n "$m" ]; then echo "kept $(basename "$(dirname "$k")") is $m's cached checker"
  else echo "kept $(basename "$(dirname "$k")") matches no cached checker: left in $out/kept"; unmatched=1; fi
done
[ $unmatched -eq 0 ] && rm -rf "$out/kept"

export ROOT VEIL_CACHE VEIL_WORKSPACE
failed=0
for c in "${configs[@]}"; do
  [ -n "$(veil_invariant "$c")" ] ||
    { echo "veil_build_time.sh: unknown configuration $c" >&2; failed=1; continue; }
  wait_idle
  started=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  stat_before=$(head -1 /proc/stat) t0=$(date +%s.%N)
  # In the scope: the build, then its cgroup's CPU time and peak memory
  if systemd-run --user --scope --quiet --collect -- bash -c '
      . "$ROOT/checkers/veil.sh"
      VEIL_INV=$(veil_invariant "$1")
      veil_build_locked "$1"; rc=$?
      g=/sys/fs/cgroup$(cut -d: -f3 /proc/self/cgroup)
      { grep -E "^(user|system)_usec" "$g/cpu.stat"; echo "peak $(cat "$g/memory.peak")"; } \
        >"$VEIL_CACHE/$1.cgroup"
      exit $rc' bash "$c"
  then ok=yes; else ok=no; failed=1; fi
  t1=$(date +%s.%N) stat_after=$(head -1 /proc/stat)
  python3 -I - "$ROOT" "$out" "$c" "$ok" "$started" "$t0" "$t1" \
    "$stat_before" "$stat_after" "$WAITED" "$BUSY" <<'EOF'
import hashlib, json, os, subprocess, sys
(root, out, config, ok, started, t0, t1, stat_before, stat_after,
 waited, busy) = sys.argv[1:]
sys.path.insert(0, os.path.join(root, "bench"))
from record import hardware, others  # noqa: E402
from harness_hash import harness  # noqa: E402
from summary import others_max  # noqa: E402

def sha(path):
    try:
        with open(path, "rb") as f:
            return hashlib.file_digest(f, "sha256").hexdigest()
    except OSError:
        return None

def text(path):
    try:
        with open(path) as f:
            return f.read().strip()
    except OSError:
        return None

def power():
    ac = text("/sys/class/power_supply/AC/online")
    try:
        profile = subprocess.run(["powerprofilesctl", "get"], capture_output=True,
                                 text=True, check=True).stdout.strip() or None
    except (OSError, subprocess.CalledProcessError):
        profile = None
    return {"ac": None if ac is None else ac == "1", "profile": profile}

new = os.path.join(root, out, config)
cached = os.path.join(root, "_runs", "cache", "veil", config)
cg = dict(l.split() for l in (text(new + ".cgroup") or "").splitlines() if l.strip())
wall = round(float(t1) - float(t0), 2)
user = int(cg["user_usec"]) / 1e6 if "user_usec" in cg else None
sys_ = int(cg["system_usec"]) / 1e6 if "system_usec" in cg else None
o = others(stat_before, stat_after, "", "", user, sys_, wall)
build_s = text(os.path.join(new, "build_s"))
new_sha, old_sha = sha(os.path.join(new, "checker")), sha(os.path.join(cached, "checker"))
old_build = text(os.path.join(cached, "build_s"))
rec = {
    "config": config, "built": ok == "yes", "version": text(os.path.join(new, "version")),
    "host": "laptop", "hardware": hardware(), "power": power(), "started": started,
    "build_s": float(build_s) if build_s else None,
    "scope_wall_s": wall,
    "scope_user_s": None if user is None else round(user, 2),
    "scope_sys_s": None if sys_ is None else round(sys_, 2),
    "scope_peak_mib": round(int(cg["peak"]) / 2**20) if "peak" in cg else None,
    "others_cpu_s": o["others_cpu_s"], "others_cores": o["others_cores"],
    "idle_wait_s": int(waited), "busy_cores_before": float(busy),
    "checker_sha256": new_sha,
    "same_as_cached": None if not (new_sha and old_sha) else new_sha == old_sha,
    "cached_build_s": float(old_build) if old_build else None,
    "harness": harness(root),
}
with open(os.path.join(root, out, "builds.jsonl"), "a") as f:
    f.write(json.dumps(rec) + "\n")
print(f"{config}: build_s={rec['build_s']} (cached {rec['cached_build_s']})"
      f" cpu={rec['scope_user_s']}+{rec['scope_sys_s']}s peak={rec['scope_peak_mib']}MiB"
      f" others={o['others_cores']} cores same_as_cached={rec['same_as_cached']}"
      + (" ! (over the threshold)" if (o["others_cores"] or 0) > others_max(rec) else ""))
EOF
done
echo "records: $out/builds.jsonl"
exit $failed
