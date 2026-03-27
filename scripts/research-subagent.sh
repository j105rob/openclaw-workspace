#!/bin/bash
# Spawn research subagent for any research task
# Keeps Agent Smith free to respond to immediate requests

TASK="$1"
OUTPUT_FILE="$2"
DISCORD_CHANNEL="${3:-ideas-inbox}"

if [ -z "$TASK" ]; then
  echo "Usage: $0 <research-task> [output-file] [discord-channel]"
  echo ""
  echo "Examples:"
  echo "  $0 'Indoor positioning technologies' briefs/indoor-pos.md deep-dives"
  echo "  $0 'AI moat companies' briefs/moat-$(date +%Y-%m-%d).md research-briefs"
  exit 1
fi

# Build full task with Heilmeier framework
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

${OUTPUT_FILE:+Save comprehensive findings to: $HOME/.openclaw/workspace/$OUTPUT_FILE}

Post summary to Discord #${DISCORD_CHANNEL} when complete.
Include: key insights, recommendations, and sources.

Use agent-browser for deep web research when needed."

# Spawn isolated subagent (non-blocking) with Opus for heavy lifting
/opt/homebrew/bin/openclaw sessions spawn \
  --task "$FULL_TASK" \
  --runtime subagent \
  --mode run \
  --model "anthropic/claude-opus-4" \
  --timeout-seconds 600 \
  --label "research-subagent-$(date +%s)" \
  2>&1 | grep -q "spawned" && echo "✅ Research subagent dispatched (using Opus for deep analysis)" || echo "⚠️ Subagent spawn may have failed"

echo ""
echo "Research task: $TASK"
echo "Results will be posted to: #${DISCORD_CHANNEL}"
${OUTPUT_FILE:+echo "File output: $OUTPUT_FILE"}
echo ""
echo "Agent Smith remains free to handle other requests."
