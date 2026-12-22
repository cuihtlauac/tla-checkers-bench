#!/usr/bin/env bash
# Export Oubliette's short configurations to TLA+, one directory each, for
# every checker of the benchmark.
#
#   scripts/export-corpus.sh [--check]
#   CORPUS=DIR scripts/export-corpus.sh    (another directory than corpus/)
#   OUBLIETTE=DIR scripts/export-corpus.sh (Oubliette's checkout; default
#                                           ../oubliette, beside this one)
#
# corpus/oubliette/<c>/ holds:
#   <c>.tla       quint compile --target tlaplus, with the invariant that
#                 Oubliette's spec/check.sh checks for <c> (q_inv);
#   <c>.cfg       the configuration Quint writes for TLC, plus
#                 CHECK_DEADLOCK FALSE, since Quint runs TLC with -deadlock;
#   Apalache.tla, Variants.tla
#                 Apalache's modules, which TLC otherwise finds in Apalache's
#                 jar and other checkers would not find at all.
# corpus/quint/ holds Oubliette's Quint sources and INVARIANTS (configuration,
# invariant), for the checkers that read Quint.
# corpus/LICENSE-apalache is Apalache's licence (Apache 2.0), which covers
# Apalache.tla and Variants.tla.
# corpus/SOURCE records the sources and tools; corpus/SHA256SUMS every file.
#
# --check: also run quint verify --backend tlc on each configuration with a
# java shim first on PATH, which keeps the module and .cfg that Quint hands to
# TLC and exits without running TLC; the module must equal the exported one,
# and the .cfg the exported one without its CHECK_DEADLOCK line.
set -euo pipefail
cd "$(dirname "$0")/.."

OUBLIETTE=${OUBLIETTE:-$PWD/../oubliette}
SPEC=$OUBLIETTE/spec/oubliette_mc.qnt
APALACHE_VERSION=0.62.4
APALACHE_HOME=$HOME/.quint/apalache-dist-$APALACHE_VERSION/apalache
APALACHE_JAR=$APALACHE_HOME/lib/apalache.jar
PORT=8833 # Oubliette's own scripts use 8831
QUINT=(npx --no-install quint)
CORPUS=${CORPUS:-corpus}
OUT=$CORPUS/oubliette

check=false
case "${1:-}" in
  --check) check=true ;;
  "") ;;
  *) echo "usage: $0 [--check]" >&2; exit 2 ;;
esac

# configuration -> the invariant Oubliette's spec/check.sh checks (EXPECT);
# checked against that file below
declare -A INV=(
  [design_core]=safety
  [design_fork]=childNoInheritedUse
  [design_secretmem]=childNoInheritedUse
  [design_fallback]=childNoInheritedUse
  [m_wipe_on_destroy]=noWipeUnderHolder
  [m_epoch_reuse]=tokenReachesOwn
  [m_plain_fresh_release]=filledNotZero
  [m_no_atfork]=lockOwnerLive
  [m_blocking_exit_lock]=lockOwnerLive
  [m_no_child_check]=childNoInheritedUse
  [m_export_after_destroy]=noExportAfterDestroy
  [m_bytes_generator]=confinement
  [m_unlocked_headers]=safetyButLock
  [m_double_release]=noReleaseUnderflow
)
ORDER="design_core design_fork design_secretmem design_fallback
  m_wipe_on_destroy m_epoch_reuse m_plain_fresh_release m_no_atfork
  m_blocking_exit_lock m_no_child_check m_export_after_destroy
  m_bytes_generator m_unlocked_headers m_double_release"

die() { echo "export-corpus: $*" >&2; exit 1; }

for c in $ORDER; do
  grep -q "^  \[$c\]=\"${INV[$c]} " "$OUBLIETTE/spec/check.sh" ||
    die "$c: Oubliette's spec/check.sh does not check ${INV[$c]} (EXPECT changed?)"
done
[ -f "$APALACHE_JAR" ] || die "no $APALACHE_JAR (run quint verify once)"
[ "$("${QUINT[@]}" --version)" = 0.35.0 ] || die "Quint is not 0.35.0 (npm ci)"
if ss -ltn | grep -q ":$PORT\b"; then die "port $PORT is in use"; fi

mkdir -p _runs
# One Apalache server for the whole export, stopped on exit.
"$APALACHE_HOME/bin/apalache-mc" server --port=$PORT >_runs/apalache-server.log 2>&1 &
server=$!
# the launcher may leave its JVM behind: stop whatever serves this port
trap 'kill $server 2>/dev/null; pkill -f -- "server --port=$PORT" 2>/dev/null;
  wait $server 2>/dev/null || true' EXIT
for _ in $(seq 120); do ss -ltn | grep -q ":$PORT\b" && break; sleep 0.5; done
ss -ltn | grep -q ":$PORT\b" || die "Apalache server did not start (_runs/apalache-server.log)"

rm -rf "$OUT"
for c in $ORDER; do
  d=$OUT/$c
  mkdir -p "$d"
  "${QUINT[@]}" compile --server-endpoint=localhost:$PORT --target tlaplus \
    --main="$c" --invariant="${INV[$c]}" "$SPEC" >"$d/$c.tla" 2>_runs/compile.log ||
    { cat _runs/compile.log >&2; die "$c: quint compile failed"; }
  head -1 "$d/$c.tla" | grep -q "MODULE $c " || die "$c: output is not module $c"
  printf 'INIT q_init\nNEXT q_step\nINVARIANT q_inv\nCHECK_DEADLOCK FALSE\n' >"$d/$c.cfg"
  for m in Apalache Variants; do
    unzip -p "$APALACHE_JAR" "tla2sany/StandardModules/$m.tla" >"$d/$m.tla"
  done
  echo "exported $c (${INV[$c]})"
done

# The Quint sources too, for the checkers that read Quint (Quint's Veil
# backend), with each configuration's invariant
rm -rf "$CORPUS/quint"
mkdir -p "$CORPUS/quint"
cp "$OUBLIETTE"/spec/oubliette.qnt "$OUBLIETTE"/spec/oubliette_types.qnt \
  "$OUBLIETTE"/spec/oubliette_mc.qnt "$CORPUS/quint/"
for c in $ORDER; do echo "$c ${INV[$c]}"; done >"$CORPUS/quint/INVARIANTS"

cp "$APALACHE_HOME/LICENSE" "$CORPUS/LICENSE-apalache"
{
  echo "Oubliette: spec/oubliette_mc.qnt and the modules it imports"
  (cd "$OUBLIETTE" && sha256sum spec/oubliette.qnt spec/oubliette_types.qnt spec/oubliette_mc.qnt)
  echo "Quint: $("${QUINT[@]}" --version)"
  echo "Apalache: $APALACHE_VERSION, apalache.jar $(sha256sum <"$APALACHE_JAR" | cut -d' ' -f1)"
  echo "Apalache.tla, Variants.tla: from apalache.jar, Apache License 2.0 (LICENSE-apalache)"
} >"$CORPUS/SOURCE"
(cd "$CORPUS" && find . -type f ! -name SHA256SUMS -print0 | LC_ALL=C sort -z |
  xargs -0 sha256sum >SHA256SUMS)
echo "wrote $CORPUS/SOURCE and $CORPUS/SHA256SUMS"

$check || exit 0

# --check: what quint verify --backend tlc hands to TLC
shim=$(mktemp -d "$PWD/_runs/shim.XXXXXX")
cat >"$shim/java" <<'EOF'
#!/usr/bin/env bash
# Keep the module and .cfg that Quint hands to TLC, then stop; anything else
# goes to the real java.
for a in "$@"; do
  if [ "$a" = tlc2.TLC ]; then
    tla=${!#}
    cp "$tla" "${tla%.tla}.cfg" "$CAPTURE_DIR"/
    exit 0
  fi
done
exec "$REAL_JAVA" "$@"
EOF
chmod +x "$shim/java"
failed=0
for c in $ORDER; do
  cap=$shim/$c; mkdir -p "$cap"
  CAPTURE_DIR=$cap REAL_JAVA=$(command -v java) PATH="$shim:$PATH" \
    "${QUINT[@]}" verify --server-endpoint=localhost:$PORT --backend tlc \
      --main="$c" --invariant="${INV[$c]}" "$SPEC" >_runs/verify.log 2>&1 || true
  d=$OUT/$c
  if [ ! -f "$cap/$c.tla" ]; then
    echo "MISMATCH $c: quint verify handed nothing to TLC (_runs/verify.log)"; failed=1
  elif ! cmp -s "$cap/$c.tla" "$d/$c.tla"; then
    echo "MISMATCH $c: the module differs from quint verify's"; failed=1
  elif ! diff -q <(grep -v '^CHECK_DEADLOCK' "$d/$c.cfg") "$cap/$c.cfg" >/dev/null; then
    echo "MISMATCH $c: the .cfg differs from quint verify's"; failed=1
  else
    echo "MATCH    $c: same module and .cfg as quint verify --backend tlc"
  fi
done
[ "$failed" -eq 0 ] && rm -rf "$shim"
exit "$failed"
