#!/usr/bin/env bash
# SimpleLedger Chemical Reactivity Check API: curl examples.
# Unofficial. Not affiliated with NOAA or EPA. Not a substitute for SDS, professional judgment, or testing.
set -euo pipefail
BASE="https://cameo-reactivity-api.simulatornfl.workers.dev"

echo "== health"
curl -sS "$BASE/health"

echo "== free key (100 calls/month)"
KEY="${SIMPLELEDGER_API_KEY:-$(curl -sS -X POST "$BASE/v1/keys/free" | sed -n 's/.*"api_key"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')}"

echo "== search"
curl -sS -H "Authorization: Bearer $KEY" "$BASE/v1/chemicals?q=ammonia&limit=5"

echo "== reactivity: bleach + ammonia"
curl -sS -X POST "$BASE/v1/reactivity" \
  -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
  -d '{"chemicals": ["bleach", "ammonia"]}'

echo "== MCP tools/list (open)"
curl -sS -X POST "$BASE/mcp" -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'

echo "== MCP tools/call check_reactivity"
curl -sS -X POST "$BASE/mcp" -H "Content-Type: application/json" -H "Authorization: Bearer $KEY" \
  -d '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"check_reactivity","arguments":{"chemicals":["bleach","ammonia"]}}}'
