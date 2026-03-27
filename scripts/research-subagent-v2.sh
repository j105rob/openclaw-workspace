#!/bin/bash
# Spawn research subagent with robust completion handling
# Version 2: Simple acknowledgment in ideas-inbox, full results to research-briefs

TASK="$1"
OUTPUT_FILE="$2"

if [ -z "$TASK" ]; then
  echo "Usage: $0 <research-task> [output-file]"
  exit 1
fi

# Immediately acknowledge in ideas-inbox
"$HOME/.openclaw/workspace/scripts/discord-post.sh" ideas-inbox "🤖 Research task received. Subagent processing..." 2>&1 &

# Build full task with clear deliverables
FULL_TASK="Research task: $TASK

Apply Heilmeier Catechism framework (see RESEARCH-FRAMEWORK.md):
1. What are you trying to do? (no jargon)
2. How is it done today? (current practice limits)
3. What's new in your approach?
4. Who cares? If successful, what difference?
5. What are the risks?
6. How much will it cost?
7. How long will it take?
8. What are the success metrics?

DELIVERABLES (MANDATORY - DO NOT SKIP):

1. Save comprehensive research to:
   ${OUTPUT_FILE:+$HOME/.openclaw/workspace/$OUTPUT_FILE}
   ${OUTPUT_FILE:-/Volumes/share/ObsidianVault/KnowledgeBase/Ideas/$(echo "$TASK" | sed 's/[^a-zA-Z0-9 ]//g' | sed 's/ /-/g' | cut -c1-50).md}

2. MUST post summary to Discord #research-briefs with this EXACT format:

   **Title:** [Clear 1-line title]
   
   **Synopsis:** [2-3 sentence summary of key findings]
   
   **Full Research:** \`[path to Obsidian file]\`

3. Use agent-browser for deep web research when needed.

CRITICAL: Even if research takes longer than expected, YOU MUST post the summary to Discord before completing. Do not exit without posting."

# Spawn subagent with Opus for heavy lifting
/opt/homebrew/bin/openclaw sessions spawn \
  --task "$FULL_TASK" \
  --runtime subagent \
  --mode run \
  --model "anthropic/claude-opus-4" \
  --timeout-seconds 900 \
  --label "archy-$(date +%s)" \
  2>&1 | grep -q "accepted" && echo "✅ Agent Archy dispatched with Opus" || echo "⚠️ Subagent spawn failed"

echo ""
echo "Research task: $TASK"
echo "Acknowledgment posted to #ideas-inbox"
echo "Results will be posted to #research-briefs when complete"
echo ""
