#!/bin/bash
# Monitor Discord #ideas-inbox and process new ideas

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=discord-env.sh
source "$SCRIPT_DIR/discord-env.sh"

CHANNEL_ID="1486068493202751498"  # ideas-inbox
STATE_FILE="$HOME/.openclaw/workspace/discord/ideas-inbox-state.json"
POST_HELPER="$HOME/.openclaw/workspace/scripts/discord-post.sh"

# Initialize state file if it doesn't exist
if [ ! -f "$STATE_FILE" ]; then
  echo '{"last_message_id": null}' > "$STATE_FILE"
fi

# Get the last processed message ID
LAST_MESSAGE_ID=$(node -e "console.log(require('$STATE_FILE').last_message_id || '')")

# Fetch recent messages from Discord
RESPONSE=$(curl -s -H "Authorization: Bot ${DISCORD_BOT_TOKEN}" \
  "https://discord.com/api/v10/channels/$CHANNEL_ID/messages?limit=10")

# Parse messages and find new ones
NEW_MESSAGES=$(echo "$RESPONSE" | node -e "
const messages = JSON.parse(require('fs').readFileSync(0, 'utf-8'));
const lastId = '$LAST_MESSAGE_ID';
const newMsgs = messages.filter(m => !m.author.bot && (lastId === '' || m.id > lastId));
console.log(JSON.stringify(newMsgs));
")

# Process each new message
if [ "$NEW_MESSAGES" != "[]" ]; then
  echo "$NEW_MESSAGES" | node -e "
    const messages = JSON.parse(require('fs').readFileSync(0, 'utf-8'));
    messages.reverse().forEach(msg => {
      console.log('📥 New idea from ' + msg.author.username + ':');
      console.log('   ' + msg.content);
      console.log('   Message ID: ' + msg.id);
      console.log('');
    });
  "
  
  # Get the latest message ID
  LATEST_ID=$(echo "$NEW_MESSAGES" | node -e "
    const messages = JSON.parse(require('fs').readFileSync(0, 'utf-8'));
    console.log(messages[0].id);
  ")
  
  # Update state file
  echo "{\"last_message_id\": \"$LATEST_ID\"}" > "$STATE_FILE"
  
  # Trigger OpenClaw agent to process ideas
  /opt/homebrew/bin/openclaw agent send \
    "New ideas have been posted in Discord #ideas-inbox. Read the recent messages from channel ID $CHANNEL_ID and research each idea. Post findings to the appropriate channel (#deep-dives for research, #ideas-inbox for quick responses). Use agent-browser for research. Be thorough but concise." \
    --label "main" \
    > /dev/null 2>&1
  
  echo "✅ Triggered research for new ideas"
else
  echo "No new ideas in #ideas-inbox"
fi
