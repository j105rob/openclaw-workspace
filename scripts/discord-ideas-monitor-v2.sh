#!/bin/bash
# Monitor Discord #ideas-inbox and spawn subagents for new ideas
# Version 2: Simple acknowledgment, full results to research-briefs

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=discord-env.sh
source "$SCRIPT_DIR/discord-env.sh"

CHANNEL_ID="1486068493202751498"  # ideas-inbox
STATE_FILE="$HOME/.openclaw/workspace/discord/ideas-inbox-state.json"
POST_HELPER="$HOME/.openclaw/workspace/scripts/discord-post.sh"
SUBAGENT_SCRIPT="$HOME/.openclaw/workspace/scripts/research-subagent-v2.sh"

# Initialize state file if doesn't exist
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
  echo "📥 New ideas detected in #ideas-inbox"
  
  # Get the latest message ID first
  LATEST_ID=$(echo "$NEW_MESSAGES" | node -e "
    const messages = JSON.parse(require('fs').readFileSync(0, 'utf-8'));
    console.log(messages[0].id);
  ")
  
  # Update state file immediately (prevent duplicate processing)
  echo "{\"last_message_id\": \"$LATEST_ID\"}" > "$STATE_FILE"
  
  # Process each message (in reverse chronological order)
  echo "$NEW_MESSAGES" | node -e "
    const messages = JSON.parse(require('fs').readFileSync(0, 'utf-8'));
    messages.reverse().forEach(msg => {
      console.log('IDEA_TEXT::' + msg.content);
      console.log('IDEA_AUTHOR::' + msg.author.username);
      console.log('---');
    });
  " | while IFS= read -r line; do
    if [[ "$line" == IDEA_TEXT::* ]]; then
      IDEA_TEXT="${line#IDEA_TEXT::}"
    elif [[ "$line" == IDEA_AUTHOR::* ]]; then
      IDEA_AUTHOR="${line#IDEA_AUTHOR::}"
    elif [[ "$line" == "---" ]]; then
      # Spawn subagent for this idea
      echo "🚀 Spawning subagent for idea from $IDEA_AUTHOR: ${IDEA_TEXT:0:80}..."
      
      # Subagent will handle acknowledgment and delivery
      "$SUBAGENT_SCRIPT" "$IDEA_TEXT" &
      
      sleep 2  # Brief delay between spawns
    fi
  done
  
  echo "✅ Processed new ideas from #ideas-inbox"
else
  echo "No new ideas in #ideas-inbox"
fi
