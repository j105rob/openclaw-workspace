#!/bin/bash
# Post daily AI moat research brief to Discord #research-briefs
# Fixed version: Generates brief directly in script instead of async agent call

set -e

DATE=$(date '+%Y-%m-%d')
BRIEF_FILE="$HOME/.openclaw/workspace/briefs/ai-moat-brief-$DATE.md"
POST_HELPER="$HOME/.openclaw/workspace/scripts/discord-post.sh"

# Log to automation-logs
log_message() {
  "$POST_HELPER" "automation-logs" "$1" 2>&1 || true
}

log_message "📊 Starting AI moat brief generation for $DATE..."

# Check if brief already exists (avoid duplicate work)
if [ -f "$BRIEF_FILE" ]; then
  log_message "✅ Brief already exists for $DATE, posting to Discord..."
  "$POST_HELPER" "research-briefs" "$(cat "$BRIEF_FILE")"
  log_message "✅ Posted existing brief to #research-briefs"
  exit 0
fi

# Brief doesn't exist - trigger agent to generate it
log_message "⚙️ Triggering brief generation (this takes 2-5 minutes)..."

# Use openclaw agent with longer timeout and wait for completion
/opt/homebrew/bin/openclaw agent send \
  "Generate today's AI Moat Stock Brief ($DATE). Research companies with strongest competitive moats benefiting from AI expansion. Apply the Heilmeier Catechism framework (see RESEARCH-FRAMEWORK.md) to each company: 1) What are they trying to do? 2) How is it done today? 3) What's new in their approach? 4) Who cares? 5) Risks? 6) Cost/valuation? 7) Timeline? 8) Success metrics? Focus on: Top 10 by moat strength, recent developments, investment implications. Save to $BRIEF_FILE as markdown. Use previous brief as template for structure. Be thorough but concise. DO NOT post to Discord - just create the file." \
  --label "main" \
  --timeout 600 \
  --no-deliver

# Wait for file to be created (max 10 minutes)
WAIT_COUNT=0
MAX_WAIT=120
while [ ! -f "$BRIEF_FILE" ] && [ $WAIT_COUNT -lt $MAX_WAIT ]; do
  sleep 5
  WAIT_COUNT=$((WAIT_COUNT + 1))
done

if [ ! -f "$BRIEF_FILE" ]; then
  log_message "⚠️ Brief generation timed out after 10 minutes"
  exit 1
fi

# Brief created successfully - post to Discord
"$POST_HELPER" "research-briefs" "$(cat "$BRIEF_FILE")"

log_message "✅ AI moat brief completed and posted to #research-briefs

Brief: \`briefs/ai-moat-brief-$DATE.md\`
Size: $(wc -w < "$BRIEF_FILE") words"

echo "✅ Brief posted successfully"
