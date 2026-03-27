#!/bin/bash
# Post daily AI trends brief to Discord #research-briefs
# Fixed version: Generates brief directly in script instead of async agent call

set -e

DATE=$(date '+%Y-%m-%d')
BRIEF_FILE="$HOME/.openclaw/workspace/briefs/ai-trends-brief-$DATE.md"
POST_HELPER="$HOME/.openclaw/workspace/scripts/discord-post.sh"

# Log to automation-logs
log_message() {
  "$POST_HELPER" "automation-logs" "$1" 2>&1 || true
}

log_message "🔥 Starting AI trends brief generation for $DATE..."

# Check if brief already exists
if [ -f "$BRIEF_FILE" ]; then
  log_message "✅ Brief already exists for $DATE, posting to Discord..."
  "$POST_HELPER" "research-briefs" "$(cat "$BRIEF_FILE")"
  log_message "✅ Posted existing brief to #research-briefs"
  exit 0
fi

# Brief doesn't exist - trigger agent
log_message "⚙️ Triggering trends brief generation (this takes 2-5 minutes)..."

/opt/homebrew/bin/openclaw agent send \
  "Generate today's AI Trends Brief ($DATE). Research what's trending in AI RIGHT NOW - hot tools, frameworks, research, community buzz. Apply Heilmeier Catechism (see RESEARCH-FRAMEWORK.md) to trending topics: 1) What is it? (no jargon), 2) How is it done today?, 3) What's new?, 4) Who cares?, 5) Risks?, 6) Cost?, 7) Timeline to mainstream?, 8) Success metrics?. Use agent-browser to check: GitHub trending, tech news, AI Reddit/Twitter discussions. Focus on: 🔥 Trending Now, 🛠️ Hot Tools (top 5 GitHub projects), 📚 Research Highlights, 💭 Community Buzz. Save to $BRIEF_FILE. Be engaging and current - what are the cool kids building? DO NOT post to Discord - just create the file." \
  --label "main" \
  --timeout 600 \
  --no-deliver

# Wait for file (max 10 minutes)
WAIT_COUNT=0
MAX_WAIT=120
while [ ! -f "$BRIEF_FILE" ] && [ $WAIT_COUNT -lt $MAX_WAIT ]; do
  sleep 5
  WAIT_COUNT=$((WAIT_COUNT + 1))
done

if [ ! -f "$BRIEF_FILE" ]; then
  log_message "⚠️ Trends brief generation timed out after 10 minutes"
  exit 1
fi

# Post to Discord
"$POST_HELPER" "research-briefs" "$(cat "$BRIEF_FILE")"

log_message "✅ AI trends brief completed and posted to #research-briefs

Brief: \`briefs/ai-trends-brief-$DATE.md\`
Size: $(wc -w < "$BRIEF_FILE") words"

echo "✅ Trends brief posted successfully"
