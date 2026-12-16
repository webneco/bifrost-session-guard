#!/usr/bin/env bash
# Real Codex CLI through the actual pinned gateway, backed only by a deterministic local model fixture.
# Requires: make all, Codex CLI, Node 22+, curl, timeout, jq.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GATEWAY="${GATEWAY:-$ROOT/.work/bin/bifrost-http}"
PLUGIN_SO="${PLUGIN_SO:-$ROOT/build/session-guard.so}"
CODEX_BIN="$(command -v codex)"
MOCK_PORT=17301
GW_PORT=18081
STATUS_PORT=19798
DIR="$(mktemp -d "$ROOT/.codex-smoke.XXXXXX")"
pids=()
cleanup() {
  for p in "${pids[@]}"; do kill "$p" 2>/dev/null || true; done
  rm -rf "$DIR"
}
trap cleanup EXIT
trap 'for f in "$DIR"/*.log; do if [ -f "$f" ]; then echo ":: $f"; tail -n 60 "$f"; fi; done' ERR
[ -x "$GATEWAY" ] && [ -f "$PLUGIN_SO" ] || { echo "Run make all first" >&2; exit 1; }
mkdir -p "$DIR/home" "$DIR/codex" "$DIR/project" "$DIR/gateway"
echo "Testing $("$CODEX_BIN" --version)"
MOCK_PORT="$MOCK_PORT" node "$ROOT/test/codex-mock-provider.mjs" >"$DIR/mock.log" 2>&1 & pids+=($!)
export MOCK_URL="http://127.0.0.1:$MOCK_PORT" STATUS_ADDR="127.0.0.1:$STATUS_PORT" BUDGET_USD=50
export GUARD_CONFIG='{"limits":{"max_requests":1},"status":{"listen":"127.0.0.1:19798"}}'
"$ROOT/demo/make-config.sh" "$DIR/gateway" on "$PLUGIN_SO"
"$GATEWAY" -host 127.0.0.1 -port "$GW_PORT" -app-dir "$DIR/gateway" >"$DIR/gateway.log" 2>&1 & pids+=($!)
wait_for() {
  for _ in $(seq 1 120); do
    if curl -fsS "$1" >/dev/null 2>&1; then return; fi
    sleep .5
  done
  echo "Failed to start $1" >&2; return 1
}
wait_for "$MOCK_URL/healthz"
wait_for "http://127.0.0.1:$GW_PORT/health"
wait_for "http://$STATUS_ADDR/healthz"

run_cli() {
  local session="$1" name="$2"
  cat >"$DIR/codex/config.toml" <<TOML
model = "openai/gpt-4o-mini"
model_provider = "fixture_gateway"
approval_policy = "never"
web_search = "disabled"
[model_providers.fixture_gateway]
name = "Local Bifrost fixture"
base_url = "http://127.0.0.1:$GW_PORT/v1"
wire_api = "responses"
supports_websockets = false
requires_openai_auth = false
request_max_retries = 0
stream_max_retries = 0
stream_idle_timeout_ms = 15000
http_headers = { "x-bf-session-id" = "$session", "x-bf-vk" = "sk-bf-demo-team" }
TOML
  # Empty auth/home, no inherited API keys, mock-only provider, no real user repo or tools.
  env -i PATH="$PATH" HOME="$DIR/home" CODEX_HOME="$DIR/codex" NO_PROXY="127.0.0.1,localhost" \
    timeout 90 "$CODEX_BIN" exec --skip-git-repo-check --sandbox read-only --ephemeral \
    --cd "$DIR/project" --json --output-last-message "$DIR/$name.txt" \
    "Respond with BIFROST_CODEX_SMOKE_OK." </dev/null >"$DIR/$name.log" 2>&1
}
calls() { curl -fsS "$MOCK_URL/healthz" | jq -er '.calls'; }
run_cli codex-smoke-first first
grep -Fxq BIFROST_CODEX_SMOKE_OK "$DIR/first.txt"
test "$(calls)" -eq 1
# A second completely fresh CLI process deliberately reuses the explicit session id.
# The guard must block it at the gateway, without invoking the mock provider.
if run_cli codex-smoke-first blocked; then
  echo "Blocked CLI request unexpectedly completed successfully" >&2
  exit 1
fi
test "$(calls)" -eq 1
curl -fsS "http://$STATUS_ADDR/api/sessions" | jq -e 'any(.[]; .id == "codex-smoke-first" and .state == "blocked" and .requests == 1 and .blocked >= 1)' >/dev/null
# A different session on the same virtual key still works.
run_cli codex-smoke-second second
grep -Fxq BIFROST_CODEX_SMOKE_OK "$DIR/second.txt"
test "$(calls)" -eq 2
curl -fsS "http://$STATUS_ADDR/api/sessions" | jq -e 'any(.[]; .id == "codex-smoke-second" and .state == "ok" and .requests == 1)' >/dev/null
echo "PASS: real Codex CLI, pinned Bifrost, Responses SSE fixture; one session blocked, separate session allowed; 2 mock model calls, 0 real model calls"
