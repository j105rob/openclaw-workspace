#!/bin/bash
# Post daily AI trends brief to Discord #research-briefs
# Uses subagent for research (non-blocking)

set -e

DATE=$(date '+%Y-%m-%d')
BRIEF_FILE="briefs/ai-trends-brief-$DATE.md"
POST_HELPER="$HOME/.openclaw/workspace/scripts/discord-post.sh"

# Log to automation-logs
log_message() {
  "$POST_HELPER" "automation-logs" "$1" 2>&1 || true
}

log_message "🔥 Spawning AI trends brief subagent for $DATE..."

# Check if brief already exists
if [ -f "$HOME/.openclaw/workspace/$BRIEF_FILE" ]; then
  log_message "✅ Brief already exists for $DATE, posting to Discord..."
  "$POST_HELPER" "research-briefs" "$(cat "$HOME/.openclaw/workspace/$BRIEF_FILE")"
  log_message "✅ Posted existing brief to #research-briefs"
  exit 0
fi

# Spawn subagent to generate trends brief (non-blocking)
RESEARCH_TASK="Generate today's AI Trends Brief ($DATE).

Research what's trending in AI RIGHT NOW - hot tools, frameworks, research, community buzz.

Apply Heilmeier Catechism (RESEARCH-FRAMEWORK.md) to trending topics:
1. What is it? (clear explanation, no jargon)
2. How is it done today? (status quo it's replacing)
3. What's new? (innovation, why it matters)
4. Who cares? (who's adopting, what problem solved)
5. Risks? (hype vs reality, adoption barriers)
6. Cost? (accessibility, pricing, ROI)
7. Timeline? (maturity, when mainstream)
8. Success metrics? (GitHub stars, adoption rate, revenue)

Use agent-browser to research:
- GitHub trending AI projects
- Hacker News (AI section)
- Tech news sites (TechCrunch, The Verge, etc.)
- AI community discussions (Reddit, Twitter/X)

Focus on:
- 🔥 Trending Now (2-3 hot topics)
- 🛠️ Hot Tools (top 5 GitHub projects with descriptions)
- 📚 Research Highlights (breakthrough papers/techniques)
- 💭 Community Buzz (what devs are talking about)

Save to: $HOME/.openclaw/workspace/$BRIEF_FILE

Be engaging and current - what are the cool kids building?

When complete, post CONCISE summary to Discord #research-briefs using this EXACT format:

**Title:** AI Trends Brief - $DATE

**Synopsis:** [2-3 sentence summary of hottest trends/tools this week]

**Full Research:** \`briefs/ai-trends-brief-$DATE.md\`

CRITICAL: You MUST post this summary to #research-briefs before completing. Do not exit without posting."

/opt/homebrew/bin/openclaw sessions spawn \
  --task "$RESEARCH_TASK" \
  --runtime subagent \
  --mode run \
  --model "anthropic/claude-sonnet-4-6" \
  --timeout-seconds 600 \
  --label "athena-trends-brief-$DATE"

log_message "✅ Agent Athena (Trends) spawned for $DATE

Subagent will:
1. Research trending AI topics (2-5 min)
2. Apply Heilmeier framework
3. Save to $BRIEF_FILE
4. Post to #research-briefs

Agent Smith remains available for other tasks."

echo "✅ Subagent dispatched for AI trends brief"
