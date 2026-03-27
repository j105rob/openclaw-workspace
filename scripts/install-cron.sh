#!/bin/bash
# Install AI research cron job

SCRIPT_PATH="$HOME/.openclaw/workspace/scripts/ai-moat-research.sh"
RUNNER_PATH="$HOME/.openclaw/workspace/scripts/run-with-workspace-env.sh"
LOG_PATH="$HOME/.openclaw/workspace/logs/ai-research-cron.log"

# Create logs directory
mkdir -p "$HOME/.openclaw/workspace/logs"

# Cron has no login shell — use runner so ~/.openclaw/workspace/.env is loaded first.
# For other scheduled scripts that need DISCORD_BOT_TOKEN from .env, use the same pattern:
#   run-with-workspace-env.sh /path/to/script.sh
# Add cron job (runs daily at 06:00)
(crontab -l 2>/dev/null | grep -v "ai-moat-research.sh"; echo "0 6 * * * $RUNNER_PATH $SCRIPT_PATH >> $LOG_PATH 2>&1") | crontab -

echo "✅ Cron job installed successfully!"
echo "The AI moat research brief will run daily at 06:00 AM"
echo "Logs will be saved to: $LOG_PATH"
