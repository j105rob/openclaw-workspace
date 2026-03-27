#!/bin/bash
# AI Moat Stock Research Brief
# Runs daily at 06:00 to identify companies with strong competitive moats in AI
# Posts results to Discord #research-briefs
# Uses subagent to keep Agent Smith responsive

# Delegate to subagent version (non-blocking)
exec "$HOME/.openclaw/workspace/scripts/discord-daily-brief-subagent.sh"
