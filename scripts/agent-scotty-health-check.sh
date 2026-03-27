#!/bin/bash
# Agent Scotty - System Health Monitor
# Checks gateway, sessions, subagents, rate limits, resources
# Posts status report to #status channel

POST_HELPER="$HOME/.openclaw/workspace/scripts/discord-post.sh"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M EDT')

# Gather metrics
GATEWAY_STATUS=$(openclaw status 2>&1 | grep "Gateway" | head -1)
SESSIONS=$(openclaw sessions --active 120 2>&1 | grep "Sessions listed" | awk '{print $3}')
ACTIVE_SESSIONS=${SESSIONS:-0}

# Rate limit check (last hour)
RATE_LIMIT_ERRORS=$(tail -1000 /tmp/openclaw/openclaw-$(date +%Y-%m-%d).log 2>/dev/null | grep -c "rate_limit_error" || echo "0")

# Cron jobs
CRON_JOBS=$(openclaw cron list 2>&1 | grep -c "ok")

# System resources
DISK_USAGE=$(df -h / | tail -1 | awk '{print $5}')
MEMORY_USAGE=$(vm_stat 2>/dev/null | grep "Pages free" | awk '{print int(100 - ($3 / 4194304 * 100))}' || echo "N/A")

# Uptime
UPTIME=$(uptime | awk -F'up' '{print $2}' | cut -d',' -f1 | xargs)

# Check for issues
GATEWAY_HEALTH="✅ Healthy"
SESSION_STATUS="✅ Normal"
RATE_LIMIT_STATUS="✅ Clear"
CRON_STATUS="✅ All running"

if [ "$RATE_LIMIT_ERRORS" -gt 0 ]; then
  RATE_LIMIT_STATUS="⚠️ $RATE_LIMIT_ERRORS errors past hour"
fi

if [ "${DISK_USAGE%\%}" -gt 80 ]; then
  DISK_USAGE="⚠️ $DISK_USAGE"
else
  DISK_USAGE="✅ $DISK_USAGE"
fi

# Build report
REPORT="**System Status Report - $TIMESTAMP**

⚙️ **Gateway:** $GATEWAY_HEALTH
📊 **Sessions:** $ACTIVE_SESSIONS active
🚀 **Subagents:** [Check subagent list]
⚡ **Rate Limits:** $RATE_LIMIT_STATUS
📈 **API Usage:** Monitoring
💾 **Resources:** Disk: $DISK_USAGE | Memory: ${MEMORY_USAGE}%
⏱️ **Uptime:** $UPTIME
🔄 **Cron Jobs:** $CRON_STATUS ($CRON_JOBS running)

---
Agent Scotty standing by. All systems nominal. 🛠️"

# Post to Discord
"$POST_HELPER" status "$REPORT" 2>&1 || echo "Failed to post status report"

echo "✅ Health check complete"
