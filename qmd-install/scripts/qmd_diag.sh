#!/usr/bin/env bash
set -euo pipefail

QMD_BIN="${1:-${QMD_BIN:-$HOME/.bun/bin/qmd}}"
AGENT_ID="${AGENT_ID:-main}"
STATE_ROOT="${STATE_ROOT:-$HOME/.openclaw/agents/$AGENT_ID/qmd}"
LOG_FILE="${LOG_FILE:-$HOME/.openclaw/logs/gateway.err.log}"

if [[ ! -x "$QMD_BIN" ]]; then
  echo "[FAIL] qmd binary not executable: $QMD_BIN"
  exit 1
fi

echo "[OK] qmd binary: $QMD_BIN"

export XDG_CONFIG_HOME="$STATE_ROOT/xdg-config"
export XDG_CACHE_HOME="$STATE_ROOT/xdg-cache"

echo "[INFO] warmup query with gateway XDG context"
"$QMD_BIN" query "openclaw qmd warmup" --json -n 1 >/tmp/qmd_warmup.json || {
  echo "[FAIL] warmup query failed"
  exit 2
}

echo "[OK] warmup query succeeded"

if [[ -f "$LOG_FILE" ]]; then
  echo "[INFO] scanning recent memory fallback signals"
  tail -n 300 "$LOG_FILE" | grep -E "qmd memory failed; switching to builtin index|spawn qmd ENOENT|No API key found for provider" || true
else
  echo "[WARN] log file not found: $LOG_FILE"
fi

echo "[DONE] run acceptance now: openclaw memory status --json and memory_search"
