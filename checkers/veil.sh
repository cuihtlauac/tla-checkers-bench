# Quint's Veil backend (the Quint of package.json; each cached checker's
# version file names the Quint that built it, 0.35.0 for every Veil run that
# lab/ records so far): an explicit-state checker that Veil compiles from the
# Quint spec (corpus/quint), not from the TLA+ corpus.
# Sourced by bench/run.sh, on the host (it is Quint, which Oubliette uses).
#
# Mode:
#   checker   the checker compiled for the configuration, run directly as
#             Quint runs it (node_modules/@informalsystems/quint/dist/src/
#             veil.js, check and checkerArgs): no argument for one thread and
#             "N 20 1" for N threads (Quint passes every core: "cores 20 1"),
#             and a stdin that stays open. It needs nothing but glibc, so the
#             rig runs the laptop's copies, without Quint or Lean.
#
# The checker is built once per configuration, by quint verify --backend veil
# (Lean compiles it; bench/veil_build_time.sh times it, exp-011), stopped as
# soon as Quint starts the check, and copied to $VEIL_CACHE/<config> (default
# _runs/cache/veil), since the workspace keeps only the 4 checkers used last.
# The compilation's wall time goes into the record of the run that built it
# (build_s); a Quint user's cold wait is build_s plus a run. Builds hold a
# lock ($VEIL_CACHE/.lock): the checker is found as the one Quint touched last,
# which two builds at once would confuse. A configuration whose checker the
# workspace still keeps is not built again: Quint runs the kept one (and
# touches it), which is copied with no build_s, since the time to its start
# is Quint's start-up, not a build (the 5.2 s that exp-002 recorded for
# m_wipe_on_destroy, exp-011).

MODES="checker"
CORPUS_FILES=./quint/
VEIL_WORKSPACE=${VEIL_WORKSPACE:-$(ls -d "$HOME"/.quint/veil/workspace-* 2>/dev/null | head -1)}
VEIL_CACHE=${VEIL_CACHE:-$ROOT/_runs/cache/veil}

veil_invariant() { awk -v c="$1" '$1 == c { print $2 }' "$ROOT/corpus/quint/INVARIANTS"; }

tool_version() { echo "$VEIL_VERSION"; }

tool_parse() { python3 -I "$ROOT/bench/parse_veil.py" "$VEIL_INV" <"$1"; }

veil_build() { # config: build the checker into $VEIL_CACHE/<config>
  mkdir -p "$VEIL_CACHE"
  local mark=$VEIL_CACHE/.built-by-$$
  rm -f "$mark"
  (
    flock 9
    # another run may have built it while this one waited
    [ -x "$VEIL_CACHE/$1/checker" ] ||
      { veil_build_locked "$1" && touch "$mark"; }
  ) 9>"$VEIL_CACHE/.lock"
  [ -x "$VEIL_CACHE/$1/checker" ] || return 1
  # the build time belongs to the run that built it, not one that waited
  if [ -f "$mark" ]; then BUILD_S=$(cat "$VEIL_CACHE/$1/build_s" 2>/dev/null); rm -f "$mark"; fi
}

veil_build_locked() {
  local c=$1 cache=$VEIL_CACHE/$1 src t0 dir="" pid kept
  src=$(mktemp -d "$ROOT/_runs/veil-build.XXXXXX")
  cp "$ROOT"/corpus/quint/*.qnt "$src/"
  kept=$(ls -d "$VEIL_WORKSPACE"/.lake/quint_checkers/*/ 2>/dev/null)
  t0=$(date +%s.%N)
  (cd "$src" && exec npx --no-install quint verify --backend veil \
    --main="$c" --invariant="$VEIL_INV" oubliette_mc.qnt >"$src/build.log" 2>&1) &
  pid=$!
  # The build ends when Quint starts the checker it built: stop that first
  # check, which the timed runs measure (and which can take minutes and GBs).
  while kill -0 "$pid" 2>/dev/null; do
    dir=$(ls -td "$VEIL_WORKSPACE"/.lake/quint_checkers/*/ 2>/dev/null | head -1)
    if [ -n "$dir" ] && [ "$dir" -nt "$src" ] && pgrep -f -- "${dir}checker" >/dev/null; then
      break
    fi
    sleep 0.2
  done
  BUILD_S=$(awk -v a="$(date +%s.%N)" -v b="$t0" 'BEGIN { printf "%.1f", a - b }')
  [ -n "$dir" ] && pkill -f -- "${dir}checker"
  wait "$pid" 2>/dev/null
  dir=$(ls -td "$VEIL_WORKSPACE"/.lake/quint_checkers/*/ | head -1)
  [ -x "$dir/checker" ] && [ "$dir" -nt "$src" ] || {
    echo "veil.sh: no checker built for $c ($src/build.log)" >&2; return 1; }
  mkdir -p "$cache"
  cp "$dir/checker" "$dir/variables.json" "$cache/"
  if grep -qxF -- "$dir" <<<"$kept"; then
    echo "veil.sh: Quint reused the workspace's checker for $c: no build time" >&2
    BUILD_S=""
  else
    echo "$BUILD_S" >"$cache/build_s"
  fi
  echo "Quint $(cd "$ROOT" && npx --no-install quint --version), Veil $(
    sed -n 's|.*verse-lab/veil" @ "\([0-9a-f]\{12\}\).*|\1|p' \
      "$VEIL_WORKSPACE/lakefile.lean")" >"$cache/version"
  rm -rf "$src"
}

tool_command() { # spec_dir config workers mode
  local c=$2 w=$3 cache=$VEIL_CACHE/$2
  VEIL_INV=$(veil_invariant "$c")
  BUILD_S=""
  [ -x "$cache/checker" ] || veil_build "$c" || return 1
  VEIL_VERSION=$(cat "$cache/version")
  # The checker stops when its stdin closes (Quint keeps a pipe open): give it
  # a FIFO opened read-write, which never reaches end of file.
  local fifo=$1/../stdin
  mkfifo "$fifo"
  if [ "$w" -eq 1 ]; then
    FLAGS="(one thread)"
    CMD=(sh -c 'exec "$1" <>"$2"' veil "$cache/checker" "$fifo")
  else
    FLAGS="$w 20 1"
    CMD=(sh -c 'exec "$1" "$3" 20 1 <>"$2"' veil "$cache/checker" "$fifo" "$w")
  fi
}
