#!/usr/bin/env bash
# Example: run the inventory scanners that are installed and save their reports.
# Offline scanners run by default. Snyk Agent Scan sends component data to
# Snyk's API, so it only runs with --with-snyk and a SNYK_TOKEN.
#
# This script never passes --dangerously-run-mcp-servers. Interactive runs of
# Snyk Agent Scan will still ask before contacting each MCP server.
set -euo pipefail

WITH_SNYK=0
SKILLS_DIR="${SKILLS_DIR:-$HOME/.claude/skills}"
OUT_DIR="${OUT_DIR:-./inventory-reports}"

for arg in "$@"; do
  case "$arg" in
    --with-snyk) WITH_SNYK=1 ;;
    -h|--help)
      echo "usage: $0 [--with-snyk]   (env: SKILLS_DIR, OUT_DIR, SNYK_TOKEN)"; exit 0 ;;
    *) echo "unknown argument: $arg" >&2; exit 2 ;;
  esac
done

stamp="$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$OUT_DIR"
ran=0

if command -v mcp-scanner >/dev/null 2>&1; then
  echo "[inventory] Cisco MCP Scanner (YARA, offline)"
  mcp-scanner --scan-known-configs --analyzers yara --format summary \
    | tee "$OUT_DIR/mcp-scanner-$stamp.txt" || true
  ran=1
else
  echo "[inventory] skip: mcp-scanner not installed (uv tool install --python 3.13 cisco-ai-mcp-scanner)"
fi

if command -v skill-scanner >/dev/null 2>&1; then
  if [ -d "$SKILLS_DIR" ]; then
    for skill in "$SKILLS_DIR"/*/; do
      [ -d "$skill" ] || continue
      name="$(basename "$skill")"
      echo "[inventory] Cisco Skill Scanner: $name"
      skill-scanner scan "$skill" | tee "$OUT_DIR/skill-scanner-$name-$stamp.txt" || true
    done
    ran=1
  else
    echo "[inventory] skip: no skills directory at $SKILLS_DIR"
  fi
else
  echo "[inventory] skip: skill-scanner not installed (uv tool install cisco-ai-skill-scanner)"
fi

if [ "$WITH_SNYK" -eq 1 ]; then
  if [ -z "${SNYK_TOKEN:-}" ]; then
    echo "[inventory] --with-snyk needs SNYK_TOKEN" >&2; exit 2
  fi
  echo "[inventory] Snyk Agent Scan (cloud analysis)"
  uvx snyk-agent-scan@latest --json > "$OUT_DIR/snyk-agent-scan-$stamp.json" || true
  ran=1
fi

if [ "$ran" -eq 0 ]; then
  echo "[inventory] no scanner ran; install at least one" >&2
  exit 1
fi
echo "[inventory] reports in $OUT_DIR"
