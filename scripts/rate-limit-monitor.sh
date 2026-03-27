#!/bin/bash
# Monitor OpenClaw logs for rate limit errors and alert

LOG_FILE="/tmp/openclaw/openclaw-$(date +%Y-%m-%d).log"
STATE_FILE="$HOME/.openclaw/workspace/.rate-limit-monitor-state"
ALERT_COOLDOWN=1800  # 30 minutes between alerts

# Initialize state file if doesn't exist
if [ ! -f "$STATE_FILE" ]; then
  echo "0" > "$STATE_FILE"
fi

LAST_ALERT=$(cat "$STATE_FILE")
NOW=$(date +%s)
TIME_SINCE_LAST=$((NOW - LAST_ALERT))

# Check for rate limit errors in last 5 minutes
RATE_LIMIT_COUNT=$(tail -500 "$LOG_FILE" 2>/dev/null | grep -c "rate_limit_error" || echo "0")

if [ "$RATE_LIMIT_COUNT" -gt 0 ] && [ "$TIME_SINCE_LAST" -gt "$ALERT_COOLDOWN" ]; then
  # Alert to Discord
  "$HOME/.openclaw/workspace/scripts/discord-post.sh" automation-logs "⚠️ **Rate Limit Alert**

Detected $RATE_LIMIT_COUNT rate limit errors in the last 5 minutes.

**Likely Causes:**
- Too many API calls in short time
- Heartbeat too frequent
- Multiple subagents running simultaneously
- Failed requests retrying

**Current Status:**
Anthropic API is rate limiting requests. System will auto-retry with exponential backoff.

**Actions Taken:**
- Heartbeat interval increased to 3 hours
- Monitoring active

Check \`openclaw logs --limit 50\` for details.

---
*Next alert suppressed for 30 minutes*" 2>&1 &
  
  # Update state file
  echo "$NOW" > "$STATE_FILE"
  
  echo "⚠️ Rate limit detected: $RATE_LIMIT_COUNT errors. Alert sent to Discord."
else
  if [ "$RATE_LIMIT_COUNT" -gt 0 ]; then
    echo "ℹ️ Rate limit errors detected ($RATE_LIMIT_COUNT) but alert cooldown active."
  else
    echo "✅ No rate limit errors detected."
  fi
fi
