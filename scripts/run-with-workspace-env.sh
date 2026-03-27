#!/usr/bin/env bash
# Usage: run-with-workspace-env.sh <command> [args...]
# Loads workspace .env (same rules as workspace-env.sh) then execs the command.
# Use from cron so DISCORD_BOT_TOKEN and other vars are set.

if [[ $# -lt 1 ]]; then
  echo "usage: $0 <command> [args...]" >&2
  exit 1
fi
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=workspace-env.sh
source "$SCRIPT_DIR/workspace-env.sh"
exec "$@"
