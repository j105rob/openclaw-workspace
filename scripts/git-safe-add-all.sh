#!/usr/bin/env bash
# Stage all changes from repo root; respect .gitignore (no -f).
# Abort and unstage if any staged path looks like a secret or private key.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

# Never force-add ignored files.
git add -A

looks_like_secret_path() {
  local f="$1" base
  base=$(basename "$f")
  case "$base" in
    .env.example | .env.sample | .env.template | .env.dist) return 1 ;;
    .env) return 0 ;;
    .env.*) return 0 ;;
  esac
  case "$f" in
    */.env) return 0 ;;
  esac
  case "$f" in
    */id_rsa | */id_ed25519 | */id_ecdsa | */id_dsa | id_rsa | id_ed25519 | id_ecdsa | id_dsa) return 0 ;;
  esac
  case "$f" in
    *.pem | *.p12 | *.pfx | *.jks | *.keystore) return 0 ;;
  esac
  case "$f" in
    */.aws/credentials | */.ssh/* | .aws/credentials) return 0 ;;
  esac
  return 1
}

blocked=()
while IFS= read -r f; do
  [[ -z "$f" ]] && continue
  if looks_like_secret_path "$f"; then
    blocked+=("$f")
  fi
done < <(git diff --cached --name-only)

if ((${#blocked[@]})); then
  echo "Refusing to leave these paths staged (possible secrets or key material):" >&2
  printf '  %s\n' "${blocked[@]}" >&2
  git reset HEAD -- "${blocked[@]}"
  exit 1
fi

count=$(git diff --cached --name-only | wc -l | tr -d ' ')
echo "Staged ${count} path(s); .gitignore was respected (no forced adds)."
