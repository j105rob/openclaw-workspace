---
description: Stage all repo changes safely, commit with a clear multi-line message, and push (no secrets, respects .gitignore)
---

## User input (optional)

```text
$ARGUMENTS
```

If the user provided extra context (e.g. ticket id, scope), fold it into the commit subject/body when relevant.

## Goal

Commit and push the current workspace repository: stage everything that Git should track, **never** stage or commit secrets, write a **verbose, readable** commit message that explains what changed, then push.

## Rules

1. **Working directory**: Repository root (`git rev-parse --show-toplevel`).
2. **Staging**: Run `bash scripts/git-safe-add-all.sh` from the repo root. This runs `git add -A` (honors `.gitignore` and exclude files; does **not** use `git add -f`). If it exits non-zero, **stop**—it has unstaged paths that look like secrets or keys. Report which paths were blocked; do not bypass with `-f`.
3. **If nothing is staged** after the script (`git diff --cached --quiet`): report that there is nothing to commit and do not create an empty commit.
4. **Secrets**:
   - Do not stage or commit `.env`, private keys, PEM/P12/PFX keystores, `~/.aws/credentials`-style paths, or files under `.ssh/` (the script blocks common cases).
   - Do not suggest `git add -f` for ignored files unless the user explicitly asks to track something that was intentionally ignored—then warn about risk first.
5. **Commit message** (standard, informative):
   - **Subject**: imperative mood, under ~72 characters; optional Conventional Commits prefix (`feat:`, `fix:`, `docs:`, `refactor:`, `chore:`, etc.) when it fits.
   - **Body** (required for non-trivial changes): blank line after subject, then:
     - Short summary of **why** or **impact** if useful.
     - Bullet list of **areas or files touched** (from `git diff --cached --name-status` or `--stat`).
     - Notable behavior or config changes.
   - Derive wording from **`git diff --cached`** (and `git status`); do not invent changes not in the diff.
6. **Commit**: `git commit -m "subject" -m "body"` or a single here-doc/`git commit -F` if the body is long. Preserve meaningful line breaks in the body.
7. **Push**: `git push`. If the branch has no upstream (first push), use `git push -u origin "$(git branch --show-current)"`. If there is no remote or push fails, report the error and the exact commands to fix (e.g. add `origin`), without guessing credentials.

## Steps (execute in order)

1. `cd` to repo root; confirm `git status`.
2. Run `bash scripts/git-safe-add-all.sh`.
3. If staged changes exist, review `git diff --cached --stat` and enough of `git diff --cached` to describe work accurately.
4. Compose the subject and body as above; commit.
5. Push; capture and summarize success or failure.

## Completion

Reply with: short summary of what was committed, the final commit subject line, and push result (or why push was skipped).
