#!/usr/bin/env bash
# Load workspace .env so cron and scripts get secrets without a login shell.
# Search order: OPENCLAW_WORKSPACE, directory above scripts/, ~/.openclaw/workspace
# Sets WORKSPACE_ROOT to the directory containing the .env that was loaded.

_ws_scripts_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_ws_roots=()
[[ -n "${OPENCLAW_WORKSPACE:-}" ]] && _ws_roots+=("${OPENCLAW_WORKSPACE}")
_ws_roots+=("$(cd "$_ws_scripts_dir/.." && pwd)")
[[ -n "${HOME:-}" ]] && _ws_roots+=("$HOME/.openclaw/workspace")

WORKSPACE_ROOT=""
for _ws_root in "${_ws_roots[@]}"; do
  [[ -z "$_ws_root" ]] && continue
  _ws_env="${_ws_root}/.env"
  if [[ -f "$_ws_env" ]]; then
    WORKSPACE_ROOT="$(cd "$_ws_root" && pwd)"
    export WORKSPACE_ROOT
    set -a
    # shellcheck source=/dev/null
    . "$_ws_env"
    set +a
    break
  fi
done
unset _ws_env _ws_root _ws_roots _ws_scripts_dir
