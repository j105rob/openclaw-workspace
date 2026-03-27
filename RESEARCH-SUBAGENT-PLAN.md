# Research Subagent Architecture

## Problem
Agent Smith gets tied up doing long research tasks (2-5 minutes), making him unavailable for immediate requests from Rob.

## Solution
Dedicated research subagents that run independently, allowing Agent Smith to stay responsive.

---

## Architecture

### Option 1: Isolated Subagent Sessions (Recommended)

**How it works:**
- Create research subagent using `sessions_spawn`
- Runs in isolated session with own context
- Agent Smith delegates research, stays free to respond
- Subagent posts results when complete

**Advantages:**
- ✅ Agent Smith always responsive
- ✅ Multiple research tasks can run in parallel
- ✅ Subagent has full tool access (agent-browser, web_search, etc.)
- ✅ Automatic result delivery

**Setup:**
```bash
# No setup needed - use sessions_spawn on-demand
```

---

### Option 2: Dedicated Research Agent (More Complex)

**How it works:**
- Create separate agent identity for research
- Configure with research-specific context
- Route research requests to that agent

**Advantages:**
- ✅ Specialized research configuration
- ✅ Can have different model (e.g., reasoning model for deep analysis)
- ✅ Separate workspace/memory

**Setup:**
```bash
openclaw agents create research-agent --workspace ~/.openclaw/agents/research
```

---

## Recommended Approach: Isolated Subagents

Use `sessions_spawn` for each research task. Agent Smith delegates, subagent delivers.

### Example Flow:

1. **Rob:** "Research indoor positioning technologies"
2. **Agent Smith:** Spawns subagent with research task
3. **Subagent:** Runs research (uses agent-browser, web_search, etc.)
4. **Subagent:** Posts findings to Discord + saves to knowledge base
5. **Agent Smith:** Immediately free to handle next request

---

## Implementation

### Update Brief Generation Scripts

Replace direct agent calls with subagent spawning:

**Old (blocks Agent Smith):**
```bash
/opt/homebrew/bin/openclaw agent send "Research..." --label "main"
```

**New (non-blocking):**
```bash
/opt/homebrew/bin/openclaw sessions spawn \
  --task "Research AI moat companies. Apply Heilmeier Catechism. Save to $BRIEF_FILE. Post to Discord #research-briefs when done." \
  --runtime subagent \
  --mode run \
  --timeout-seconds 600
```

---

### Create Research Subagent Wrapper Script

**File:** `scripts/research-subagent.sh`

```bash
#!/bin/bash
# Spawn research subagent for any research task

TASK="$1"
OUTPUT_FILE="$2"
DISCORD_CHANNEL="${3:-ideas-inbox}"

if [ -z "$TASK" ]; then
  echo "Usage: $0 <research-task> [output-file] [discord-channel]"
  exit 1
fi

# Spawn isolated subagent
openclaw sessions spawn \
  --task "Research task: $TASK
  
Apply Heilmeier Catechism framework (RESEARCH-FRAMEWORK.md):
1. What are you trying to do? (no jargon)
2. How is it done today?
3. What's new?
4. Who cares?
5. Risks?
6. Cost?
7. Timeline?
8. Success metrics?

${OUTPUT_FILE:+Save findings to: $OUTPUT_FILE}
Post summary to Discord #${DISCORD_CHANNEL} when complete.
Include key insights, recommendations, and sources." \
  --runtime subagent \
  --mode run \
  --timeout-seconds 600 \
  --stream-to parent

echo "✅ Research subagent spawned"
```

---

## Usage Examples

### From Command Line:
```bash
# One-off research
~/scripts/research-subagent.sh "BLE vs UWB for indoor positioning" \
  ~/workspace/briefs/indoor-positioning-comparison.md \
  deep-dives

# Daily brief (non-blocking)
openclaw sessions spawn \
  --task "Generate AI Moat Brief for $(date +%Y-%m-%d). Apply Heilmeier Catechism..." \
  --runtime subagent \
  --mode run
```

### From Agent Smith:

When Rob asks for research, Agent Smith calls:
```
sessions_spawn(
  task="Research [topic]. Apply Heilmeier Catechism. Save to knowledge base. Post to Discord.",
  runtime="subagent",
  mode="run",
  timeout_seconds=600
)
```

Then immediately responds: "✅ Research subagent dispatched. I'll notify you when complete."

---

## Subagent Configuration

### Context Inheritance
Subagents automatically inherit:
- ✅ Workspace directory
- ✅ Tool access (agent-browser, web_search, etc.)
- ✅ Discord posting capability
- ✅ Obsidian MCP access

### What to pass explicitly:
- Research task description
- Output file path (if saving)
- Discord channel to post results
- Heilmeier framework reference

---

## Monitoring Subagents

### Check running subagents:
```bash
openclaw subagents list
```

### Kill if stuck:
```bash
openclaw subagents kill <session-id>
```

### Steer mid-research:
```bash
openclaw subagents steer <session-id> "Focus more on enterprise solutions"
```

---

## Integration Points

### 1. Daily Briefs (Automated)
**Current:** Cron triggers Agent Smith directly (blocks him)
**New:** Cron spawns subagent, Agent Smith stays free

### 2. Ideas Inbox (Automated)
**Current:** Ideas monitor triggers Agent Smith
**New:** Spawn subagent for each idea, post results when done

### 3. Ad-hoc Research (Interactive)
**Current:** Rob asks, Agent Smith researches (Rob waits)
**New:** Rob asks, Agent Smith spawns subagent, immediately responds "Working on it"

---

## Next Steps

1. ✅ Create research subagent wrapper script
2. ✅ Update daily brief automation to use subagents
3. ✅ Update ideas inbox monitor to use subagents
4. Test with sample research task
5. Monitor for issues (timeouts, errors)

---

*Created: 2026-03-25*  
*Purpose: Keep Agent Smith responsive while research runs in background*  
*Status: Ready to implement*
