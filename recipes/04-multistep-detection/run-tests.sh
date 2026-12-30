#!/usr/bin/env bash
# Scan each synthetic trace with this recipe's Quarry rules and check the verdict.
# Quarry exits 0 for a clean scan, 1 for a match, 2 for an invalid or incomplete scan.
# usage: QUARRY_DIR=/path/to/project-quarry ./run-tests.sh
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
: "${QUARRY_DIR:?set QUARRY_DIR to a project-quarry checkout (uv sync --frozen done)}"

declare -A expect=(
  [benign.json]=0
  [exfil-chain.json]=1
  [indirect-injection.json]=1
  [memory-poison.json]=1
  [mass-delete.json]=1
)

fail=0
for trace in "${!expect[@]}"; do
  out="$(cd "$here" && uv run --frozen --project "$QUARRY_DIR" quarry scan \
          --config config.yaml --target "traces/$trace" 2>&1)"
  code=$?
  if [ "$code" -eq "${expect[$trace]}" ]; then
    echo "PASS $trace (exit $code)"
  else
    echo "FAIL $trace: expected exit ${expect[$trace]}, got $code"
    while IFS= read -r line; do printf '    %s\n' "$line"; done <<<"$out"
    fail=1
  fi
done
exit "$fail"
