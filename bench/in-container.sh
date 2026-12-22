#!/usr/bin/env bash
# Run bench/run.sh inside the checkers' container (checkers/Containerfile),
# without network: the project read-only, _runs/ writable.
#
#   bench/in-container.sh [run.sh options] <checker> <config> <workers>
#
# Rootless podman: the container's root is the user, so _runs/ stays theirs.
# tla-mc's build cache lives in _runs/cache, so that a spec is compiled once.
# MEM (default 8g) caps the container's memory, swap included, so that a
# checker that keeps every state in memory cannot take the laptop down; past
# it the checker is killed and the run recorded as "killed" (bench/record.py).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
IMAGE=${IMAGE:-localhost/tla-checkers-bench-checkers}
mkdir -p "$ROOT/_runs/cache"
exec podman run --rm --network=none \
  --memory="${MEM:-8g}" --memory-swap="${MEM:-8g}" \
  -v "$ROOT":/bench:ro -v "$ROOT/_runs":/bench/_runs:rw \
  -e TLAMC_CACHE=/bench/_runs/cache/tla-mc \
  -w /bench "$IMAGE" bench/run.sh "$@"
