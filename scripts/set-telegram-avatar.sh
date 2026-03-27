#!/bin/bash
# Set Telegram bot avatar

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=workspace-env.sh
source "$SCRIPT_DIR/workspace-env.sh"

AVATAR_PATH="$HOME/.openclaw/workspace/discord/agent-smith-avatar.jpg"

# Prefer .env (TELEGRAM_BOT_TOKEN), then OpenClaw config
BOT_TOKEN="${TELEGRAM_BOT_TOKEN:-}"
if [ -z "$BOT_TOKEN" ] || [ "$BOT_TOKEN" = "null" ]; then
  BOT_TOKEN=$(openclaw config get channels.telegram.botToken 2>&1 | grep -v "Config path" | tr -d '"')
fi

if [ -z "$BOT_TOKEN" ] || [ "$BOT_TOKEN" = "null" ]; then
  echo "❌ Set TELEGRAM_BOT_TOKEN in .env or configure channels.telegram.botToken in OpenClaw"
  exit 1
fi

echo "🎨 Setting Telegram bot profile photo..."

# Upload photo using Telegram Bot API
RESPONSE=$(curl -s -X POST "https://api.telegram.org/bot${BOT_TOKEN}/setUserProfilePhoto" \
  -F "photo=@${AVATAR_PATH}")

if echo "$RESPONSE" | grep -q '"ok":true'; then
  echo "✅ Telegram avatar updated successfully!"
  echo "$RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$RESPONSE"
else
  echo "❌ Failed to update Telegram avatar"
  echo "$RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$RESPONSE"
  exit 1
fi
