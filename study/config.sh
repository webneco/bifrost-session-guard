#!/usr/bin/env bash
# Writes a Bifrost config.json that sends requests to a real provider, with the session guard on.
#
#   study/config.sh <app-dir> <on|dry-run> <plugin.so> [status-addr]
#
# The provider key is read by Bifrost from the environment; it is never written to disk.
# STUDY_PROVIDER=anthropic (default) or openai.
set -euo pipefail
APP_DIR="${1:?app dir}"
MODE="${2:?on or dry-run}"
PLUGIN_SO="${3:?path to session-guard.so}"
STATUS_ADDR="${4:-127.0.0.1:9797}"
case "$MODE" in
  on) DRY=false ;;
  dry-run) DRY=true ;;
  *) echo "mode must be on or dry-run" >&2; exit 2 ;;
esac
PROVIDER="${STUDY_PROVIDER:-anthropic}"
case "$PROVIDER" in
  anthropic) KEY_ENV=ANTHROPIC_API_KEY ;;
  openai) KEY_ENV=OPENAI_API_KEY ;;
  *) echo "STUDY_PROVIDER must be anthropic or openai" >&2; exit 2 ;;
esac
mkdir -p "$APP_DIR"
cat > "$APP_DIR/config.json" <<JSON
{
  "\$schema": "https://www.getbifrost.ai/schema",
  "client": { "enable_logging": true, "drop_excess_requests": false },
  "providers": {
    "$PROVIDER": {
      "network_config": { "max_retries": 1 },
      "keys": [ { "id": "$PROVIDER-study", "name": "$PROVIDER-study", "value": "env.$KEY_ENV", "models": ["*"], "weight": 1.0 } ]
    }
  },
  "governance": {
    "virtual_keys": [
      {
        "id": "vk-study",
        "name": "study",
        "value": "sk-bf-study",
        "is_active": true,
        "provider_configs": [ { "provider": "$PROVIDER", "allowed_models": ["*"], "key_ids": ["*"], "weight": 1 } ]
      }
    ]
  },
  "plugins": [
    {
      "name": "session-guard",
      "enabled": true,
      "path": "$PLUGIN_SO",
      "config": { "dry_run": $DRY, "status": { "listen": "$STATUS_ADDR" } }
    }
  ]
}
JSON
echo "wrote $APP_DIR/config.json (guard: $MODE)"
