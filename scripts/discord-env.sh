#!/usr/bin/env bash
# Require DISCORD_BOT_TOKEN (from environment or workspace .env via workspace-env.sh).
# shellcheck disable=SC1090
_de_script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=workspace-env.sh
source "$_de_script_dir/workspace-env.sh"
unset _de_script_dir
if [[ -z "${DISCORD_BOT_TOKEN:-}" ]]; then
  echo "Missing DISCORD_BOT_TOKEN. Export it or add it to .env (see OPENCLAW_WORKSPACE, repo root, or ~/.openclaw/workspace/.env)." >&2
  exit 1
fi
