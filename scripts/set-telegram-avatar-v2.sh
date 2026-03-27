#!/bin/bash
# Set Telegram bot avatar (alternative method)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=workspace-env.sh
source "$SCRIPT_DIR/workspace-env.sh"

AVATAR_PATH="$HOME/.openclaw/workspace/discord/agent-smith-avatar.jpg"

BOT_TOKEN="${TELEGRAM_BOT_TOKEN:-}"
if [ -z "$BOT_TOKEN" ] || [ "$BOT_TOKEN" = "null" ]; then
  BOT_TOKEN=$(openclaw config get channels.telegram.botToken 2>&1 | grep -v "Config path" | tr -d '"')
fi

if [ -z "$BOT_TOKEN" ] || [ "$BOT_TOKEN" = "null" ]; then
  echo "❌ Set TELEGRAM_BOT_TOKEN in .env or configure channels.telegram.botToken in OpenClaw"
  exit 1
fi

echo "🎨 Attempting to set Telegram bot profile photo..."
echo ""
echo "⚠️  Note: Telegram Bot API doesn't support programmatic avatar changes."
echo "    You need to set it manually via @BotFather:"
echo ""
echo "1. Open Telegram and message @BotFather"
echo "2. Send: /mybots"
echo "3. Select your bot (Agent Smith)"
echo "4. Click 'Edit Bot'"
echo "5. Click 'Edit Botpic'"
echo "6. Upload this image:"
echo "   ${AVATAR_PATH}"
echo ""
echo "📎 The avatar is ready at: ${AVATAR_PATH}"
echo ""

# Try to get bot info to verify token works
RESPONSE=$(curl -s "https://api.telegram.org/bot${BOT_TOKEN}/getMe")

if echo "$RESPONSE" | grep -q '"ok":true'; then
  BOT_NAME=$(echo "$RESPONSE" | grep -o '"first_name":"[^"]*"' | cut -d'"' -f4)
  BOT_USERNAME=$(echo "$RESPONSE" | grep -o '"username":"[^"]*"' | cut -d'"' -f4)
  echo "✅ Current bot info:"
  echo "   Name: $BOT_NAME"
  echo "   Username: @$BOT_USERNAME"
else
  echo "❌ Could not verify bot token"
fi
