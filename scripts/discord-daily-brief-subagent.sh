#!/bin/bash
# Post daily AI moat research brief to Discord #research-briefs
# Uses subagent for research (non-blocking)

set -e

DATE=$(date '+%Y-%m-%d')
BRIEF_FILE="briefs/ai-moat-brief-$DATE.md"
POST_HELPER="$HOME/.openclaw/workspace/scripts/discord-post.sh"

# Log to automation-logs
log_message() {
  "$POST_HELPER" "automation-logs" "$1" 2>&1 || true
}

log_message "📊 Spawning AI moat brief subagent for $DATE..."

# Check if brief already exists
if [ -f "$HOME/.openclaw/workspace/$BRIEF_FILE" ]; then
  log_message "✅ Brief already exists for $DATE, posting to Discord..."
  "$POST_HELPER" "research-briefs" "$(cat "$HOME/.openclaw/workspace/$BRIEF_FILE")"
  log_message "✅ Posted existing brief to #research-briefs"
  exit 0
fi

# Spawn subagent to generate brief (non-blocking)
RESEARCH_TASK="Generate today's AI Moat Stock Brief ($DATE). 

Research companies with strongest competitive moats benefiting from AI expansion.

Apply Heilmeier Catechism (RESEARCH-FRAMEWORK.md) to each company:
1. What are they trying to do? (business model, no jargon)
2. How is it done today? (competitive landscape)
3. What's new? (moat type: CUDA ecosystem, manufacturing monopoly, etc.)
4. Who cares? (market size, impact if successful)
5. Risks? (threats to moat, disruption scenarios)
6. Cost? (valuation, capex, investment needed)
7. Timeline? (how long until moat pays off)
8. Success metrics? (revenue, margins, market share)

Focus on:
- Top 10 companies by moat strength
- Recent developments this week
- Investment implications
- Rank by moat durability (not just market cap)

Save to: $HOME/.openclaw/workspace/$BRIEF_FILE

Format as markdown. Use previous briefs as template for structure.

When complete, post CONCISE summary to Discord #research-briefs using this EXACT format:

**Title:** AI Moat Stock Brief - $DATE

**Synopsis:** [2-3 sentence summary of top findings - which companies/moats stood out this week]

**Full Research:** \`briefs/ai-moat-brief-$DATE.md\`

CRITICAL: You MUST post this summary to #research-briefs before completing. Do not exit without posting.

Be thorough but concise."

/opt/homebrew/bin/openclaw sessions spawn \
  --task "$RESEARCH_TASK" \
  --runtime subagent \
  --mode run \
  --model "anthropic/claude-sonnet-4-6" \
  --timeout-seconds 600 \
  --label "athena-moat-brief-$DATE"

log_message "✅ Agent Athena (Moat) spawned for $DATE

Subagent will:
1. Research AI moat companies (2-5 min)
2. Apply Heilmeier framework
3. Save to $BRIEF_FILE
4. Post to #research-briefs

Agent Smith remains available for other tasks."

echo "✅ Subagent dispatched for AI moat brief"
