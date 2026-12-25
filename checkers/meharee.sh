# Méharée (the author's own, not yet published): Quint compiled to OCaml and
# searched with TLC's algorithms, from the Quint spec (corpus/quint), not
# from the TLA+ corpus. Sourced by bench/run.sh, on the host.
#
# Mode:
#   generated   Méharée's front end and generator write one OCaml checker
#               per configuration, built with dune's release profile and run
#               with --workers N, and --no-deadlock where the checker has it:
#               Méharée checks deadlock by default, as TLC does, and the
#               bench runs TLC with -deadlock (a commit before the flag has
#               no deadlock check).
#
# Environment:
#   MEHAREE_ROOT    a git checkout of Méharée, with no uncommitted change:
#                   it has no release yet, so its version is the commit, and
#                   the hash of the commit's sources (what its
#                   scripts/source-hash.sh gives on a fresh checkout of the
#                   commit, before gen/ exists).
#   MEHAREE_SWITCH  the opam switch to build with (default: opam's current
#                   one; the rig: meharee, OCaml 5.5.2).
#
# Built once per commit into _runs/cache/meharee/<commit>, under a lock
# (_runs/cache/meharee/.lock):
# - installing Méharée, not timed: git archive of the commit, npm ci of its
#   front end (Quint's npm package), dune build of its runtime and
#   generator;
# - the front end over corpus/quint, once for all configurations (front_s);
# - each configuration's checker when a run first needs it: the generator,
#   then ocamlopt (dune build of gen/<config>/main.exe).
# A configuration's build time, in the record of the run that built it, is
# front_s plus its own dune build: what a Quint user waits for, from cold,
# before checking that configuration.

MODES="generated"
CORPUS_FILES=./quint/

meharee_opam() { opam exec ${MEHAREE_SWITCH:+--switch="$MEHAREE_SWITCH"} -- "$@"; }
meharee_now() { date +%s.%N; }
meharee_since() { awk -v a="$(meharee_now)" -v b="$1" 'BEGIN { printf "%.2f", a - b }'; }

meharee_install_locked() { # commit cache: install, then run the front end
  local commit=$1 cache=$2 t0 hash
  rm -rf "$cache" && mkdir -p "$cache"
  git -C "$MEHAREE_ROOT" archive "$commit" | tar -xf - -C "$cache" || return 1
  # scripts/source-hash.sh on a checkout of the commit, before gen/ exists;
  # sorted bytewise, whatever the locale, as source-hash.sh does
  hash=$(cd "$cache" && git -C "$MEHAREE_ROOT" ls-tree -r -z --name-only "$commit" |
    LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum | cut -c1-16)
  (cd "$cache/front" && npm ci --no-audit --no-fund --silent) >&2 || return 1
  (cd "$cache" && meharee_opam dune build --profile release \
    ./src/runtime/meharee_runtime.cmxa ./src/gen/main.exe) >&2 || return 1
  t0=$(meharee_now)
  (cd "$cache" && TLA_CHECKERS_BENCH=$ROOT scripts/front.sh) >&2 || return 1
  meharee_since "$t0" >"$cache/front_s"
  echo "meharee $commit (source $hash), OCaml $(meharee_opam ocamlopt -version)," \
    "dune $(meharee_opam dune --version)" >"$cache/version"
  touch "$cache/.installed"
}

meharee_build() { # config: the checker, built by this run or an earlier one
  local c=$1 dir=$ROOT/_runs/cache/meharee mark
  mark=$dir/.built-by-$$
  mkdir -p "$dir"
  rm -f "$mark"
  (
    flock 9
    [ -f "$MEHAREE_CACHE/.installed" ] ||
      meharee_install_locked "$MEHAREE_COMMIT" "$MEHAREE_CACHE" ||
      { rm -rf "$MEHAREE_CACHE"; exit 1; }
    # another run may have built it while this one waited
    if [ ! -f "$MEHAREE_CACHE/gen/$c/build_s" ]; then
      t0=$(meharee_now)
      (cd "$MEHAREE_CACHE" && meharee_opam dune build --profile release "./gen/$c/main.exe") >&2 ||
        exit 1
      meharee_since "$t0" >"$MEHAREE_CACHE/gen/$c/build_s"
      touch "$mark"
    fi
  ) 9>"$dir/.lock" || { echo "meharee.sh: no checker built for $c" >&2; return 1; }
  # the build time belongs to the run that built it, not one that waited
  if [ -f "$mark" ]; then
    BUILD_S=$(awk -v f="$(cat "$MEHAREE_CACHE/front_s")" -v b="$(cat "$MEHAREE_CACHE/gen/$c/build_s")" \
      'BEGIN { printf "%.2f", f + b }')
    rm -f "$mark"
  fi
}

tool_version() { cat "$MEHAREE_CACHE/version"; }

tool_command() { # spec_dir config workers mode
  local c=$2 w=$3
  : "${MEHAREE_ROOT:?set MEHAREE_ROOT to a checkout of Méharée}"
  if [ -n "$(git -C "$MEHAREE_ROOT" status --porcelain)" ]; then
    echo "meharee.sh: $MEHAREE_ROOT has uncommitted changes: commit them first" >&2
    return 1
  fi
  MEHAREE_COMMIT=$(git -C "$MEHAREE_ROOT" rev-parse --short=12 HEAD) || return 1
  MEHAREE_CACHE=$ROOT/_runs/cache/meharee/$MEHAREE_COMMIT
  BUILD_S=""
  meharee_build "$c" || return 1
  FLAGS="--workers $w"
  CMD=("$MEHAREE_CACHE/_build/default/gen/$c/main.exe" --workers "$w")
  local help
  help=$("${CMD[0]}" --help 2>/dev/null) || true
  if grep -q -- '^ *--no-deadlock ' <<<"$help"; then
    FLAGS="$FLAGS --no-deadlock"
    CMD+=(--no-deadlock)
  fi
}
