#!/bin/bash
# Helper script to post messages to Discord channels

CHANNEL_CONFIG="$HOME/.openclaw/workspace/discord/channel-ids.json"

if [ ! -f "$CHANNEL_CONFIG" ]; then
  echo "Error: Channel config not found at $CHANNEL_CONFIG"
  exit 1
fi

# Parse arguments
CHANNEL_NAME="$1"
MESSAGE="$2"

if [ -z "$CHANNEL_NAME" ] || [ -z "$MESSAGE" ]; then
  echo "Usage: $0 <channel-name> <message>"
  echo ""
  echo "Available channels:"
  echo "  research-briefs"
  echo "  deep-dives"
  echo "  command-center"
  echo "  market-watch"
  echo "  automation-logs"
  echo "  ideas-inbox"
  echo "  knowledge-base"
  exit 1
fi

# Get channel ID from config
CHANNEL_ID=$(node -e "
  const config = require('$CHANNEL_CONFIG');
  console.log(config['$CHANNEL_NAME'] || '');
")

if [ -z "$CHANNEL_ID" ]; then
  echo "Error: Unknown channel '$CHANNEL_NAME'"
  exit 1
fi

# Send message via OpenClaw
/opt/homebrew/bin/openclaw message send \
  --channel discord \
  --target "$CHANNEL_ID" \
  --message "$MESSAGE"

echo "✅ Posted to #$CHANNEL_NAME"
