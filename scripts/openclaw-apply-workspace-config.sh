#!/usr/bin/env bash
# Apply workspace + secret wiring to ~/.openclaw/openclaw.json and ~/.openclaw/.env
# Run from the machine where OpenClaw is installed (requires `openclaw` CLI).
#
# Sets:
#   agents.defaults.workspace → this repo (absolute path)
#   env.vars.OPENCLAW_WORKSPACE → same (for child processes / tools)
#   channels.discord.token → SecretRef env DISCORD_BOT_TOKEN (see OpenClaw Discord docs)
#   env.shellEnv → import login-shell env for missing keys (optional)
# Appends OPENCLAW_WORKSPACE to ~/.openclaw/.env if missing (OpenClaw loads this file globally).

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OPENCLAW_BIN="${OPENCLAW_BIN:-openclaw}"
if ! command -v "$OPENCLAW_BIN" &>/dev/null && [[ -x "/opt/homebrew/bin/openclaw" ]]; then
  OPENCLAW_BIN="/opt/homebrew/bin/openclaw"
fi

if ! command -v "$OPENCLAW_BIN" &>/dev/null; then
  echo "openclaw CLI not found. Install OpenClaw or set OPENCLAW_BIN to the full path." >&2
  exit 1
fi

echo "Using repo root: $REPO_ROOT"
echo "Using CLI: $OPENCLAW_BIN"

"$OPENCLAW_BIN" config set agents.defaults.workspace "$REPO_ROOT"

if "$OPENCLAW_BIN" config set env.vars.OPENCLAW_WORKSPACE "$REPO_ROOT" 2>/dev/null; then
  echo "Set env.vars.OPENCLAW_WORKSPACE"
else
  echo "Note: Could not set env.vars.OPENCLAW_WORKSPACE via CLI — add under env.vars in ~/.openclaw/openclaw.json (see openclaw-workspace.config.json5)." >&2
fi

# Discord: token from DISCORD_BOT_TOKEN (same as workspace .env); see https://docs.openclaw.ai/channels/discord
"$OPENCLAW_BIN" config set channels.discord.token \
  --ref-provider default \
  --ref-source env \
  --ref-id DISCORD_BOT_TOKEN
echo "Set channels.discord.token → env DISCORD_BOT_TOKEN"

# Optional: login-shell import so missing keys match your shell profile
if "$OPENCLAW_BIN" config set env.shellEnv.enabled true --strict-json 2>/dev/null; then
  "$OPENCLAW_BIN" config set env.shellEnv.timeoutMs 15000 --strict-json 2>/dev/null || true
  echo "Enabled env.shellEnv (login shell import)"
else
  echo "Note: env.shellEnv not set — enable manually in Control UI or JSON if you want shell profile import." >&2
fi

mkdir -p "${HOME}/.openclaw"
ENV_FILE="${HOME}/.openclaw/.env"
if [[ -f "$ENV_FILE" ]] && grep -q '^OPENCLAW_WORKSPACE=' "$ENV_FILE" 2>/dev/null; then
  echo "~/.openclaw/.env already defines OPENCLAW_WORKSPACE"
else
  {
    echo ""
    echo "# Added by openclaw-apply-workspace-config.sh ($(date -u +%Y-%m-%d))"
    echo "OPENCLAW_WORKSPACE=$REPO_ROOT"
  } >> "$ENV_FILE"
  echo "Appended OPENCLAW_WORKSPACE to $ENV_FILE"
fi

echo ""
echo "Ensure DISCORD_BOT_TOKEN is available to OpenClaw (e.g. in $ENV_FILE or this repo's .env)."
echo "Restart gateway if needed: openclaw gateway restart"
