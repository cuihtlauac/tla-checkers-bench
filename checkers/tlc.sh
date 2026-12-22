# TLC: the oracle and the baseline. Sourced by bench/run.sh.
#
# Modes:
#   tuned   TLC 1.8.0 (tla2tools.jar, _tools/tlc-1.8.0), with the parallel
#           garbage collector TLC asks for; the oracle is this mode on one
#           worker.
#   quint   the TLC inside Apalache 0.62.4's jar, with Quint's flags
#           (node_modules/@informalsystems/quint/dist/src/tlc.js): -Xmx8G
#           -Xss515m, -deadlock; Quint's own -workers is auto.
#
# Environment: TLC_JAR, APALACHE_JAR, TLC_HEAP (tuned mode's heap, default 8G,
# as Quint's).

MODES="tuned quint"

# On several workers TLC's reported depth "might differ across runs" (TLC's
# current-tools.md): design_core gave 41 and 42 on 8 workers, with the same
# distinct states. Compare distinct states only there.
tool_compare() { if [ "$2" -gt 1 ]; then echo distinct; else echo all; fi; }
TLC_JAR=${TLC_JAR:-$ROOT/_tools/tlc-1.8.0/tla2tools.jar}
APALACHE_JAR=${APALACHE_JAR:-$HOME/.quint/apalache-dist-0.62.4/apalache/lib/apalache.jar}
TLC_HEAP=${TLC_HEAP:-8G}

tool_version() {
  local java
  java=$(java -version 2>&1 | head -1 | tr -d '"')
  case $1 in
    tuned) echo "tla2tools.jar 1.8.0 ($(sha256sum <"$TLC_JAR" | cut -c1-12)), $java" ;;
    quint) echo "apalache.jar 0.62.4 ($(sha256sum <"$APALACHE_JAR" | cut -c1-12)), $java" ;;
  esac
}

tool_command() { # spec_dir config workers mode
  local dir=$1 c=$2 w=$3 tmp=$1/../tmp
  mkdir -p "$tmp"
  case $4 in
    tuned)
      FLAGS="-XX:+UseParallelGC -Xmx$TLC_HEAP -Xss515m -workers $w"
      CMD=(java -XX:+UseParallelGC "-Xmx$TLC_HEAP" -Xss515m "-Djava.io.tmpdir=$tmp"
        -cp "$TLC_JAR" tlc2.TLC -workers "$w" -metadir "$tmp/meta"
        -config "$c.cfg" "$c.tla") ;;
    quint)
      FLAGS="-Xmx8G -Xss515m -deadlock -workers $w"
      CMD=(java -Xmx8G -Xss515m "-Djava.io.tmpdir=$tmp"
        -cp "$APALACHE_JAR" tlc2.TLC -deadlock -workers "$w" -metadir "$tmp/meta"
        "$c.tla") ;;
  esac
}
