---
name: feature-backlog
description: >
  Manage a GitHub Issues backlog for software projects. Use when the user wants
  to add features, view the backlog, implement the next feature, or update
  priorities. Integrates with discord-to-spec and specify-workflow for full
  iterative development. Backlog items use priority labels: high, medium, low.
metadata:
  openclaw:
    emoji: 📌
    requires:
      bins: [gh, claude, uv]
---

# Feature Backlog (GitHub Issues)

Manages a prioritized feature backlog using GitHub Issues. Each backlog item
is a GitHub Issue with a priority label. The agent can add, list, prioritize,
and implement features from the backlog.

## Priority Labels

Three labels are used across all projects (created automatically if missing):

| Label         | Color   | Meaning                              |
|---------------|---------|--------------------------------------|
| `priority:high`   | #e11d48 | Implement next, blocking or critical |
| `priority:medium` | #f59e0b | Important but not urgent             |
| `priority:low`    | #6b7280 | Nice to have, implement when free    |

---

## Trigger phrases

From Discord project channel or Telegram:

- `@bot add this to the backlog` — capture current discussion as a new issue
- `@bot add feature: <description> [high/medium/low]` — quick add
- `@bot show the backlog` — list open issues by priority
- `@bot implement the next feature` — pick top priority:high issue and run pipeline
- `@bot implement <issue number or title>` — target a specific issue
- `@bot mark #<issue> done` — close issue after implementation
- `@bot reprioritize #<issue> to high/medium/low`

---

## Step 1 — Identify the GitHub repo

The repo is required for all operations. Resolve it by:
1. If triggered from a Discord channel with a known project mapping, use that repo
2. If the user is in a project directory, run `git remote get-url origin` to get the repo
3. Otherwise ask: "Which GitHub repo? (e.g. username/my-project)"

---

## Step 2 — Ensure priority labels exist

Before creating any issue, check labels exist and create if missing:

```bash
# Create labels (safe to run even if they exist — gh handles duplicates)
gh label create "priority:high"   --color "e11d48" --description "Implement next" --repo <owner/repo> --force
gh label create "priority:medium" --color "f59e0b" --description "Important, not urgent" --repo <owner/repo> --force
gh label create "priority:low"    --color "6b7280" --description "Nice to have" --repo <owner/repo> --force
```

---

## Step 3 — Operations

### Add a feature to the backlog

```bash
gh issue create \
  --repo <owner/repo> \
  --title "<feature title>" \
  --body "<description from discussion>" \
  --label "priority:<high|medium|low>"
```

**When triggered from Discord with `@bot add this to the backlog`:**
1. Read the last 50 messages from the current channel
2. Extract the feature being discussed — title, description, any constraints
3. Ask the user: "Priority: high, medium, or low?"
4. Create the GitHub issue
5. Reply in Discord with the issue URL

**When triggered with a quick add:**
- Parse priority from the message (default: medium if not specified)
- Create issue immediately, reply with URL

---

### View the backlog

```bash
# All open issues by priority
gh issue list --repo <owner/repo> --state open --label "priority:high" --json number,title,url
gh issue list --repo <owner/repo> --state open --label "priority:medium" --json number,title,url
gh issue list --repo <owner/repo> --state open --label "priority:low" --json number,title,url
```

Format the response as a clean list grouped by priority. Post back to Discord/Telegram.

---

### Implement the next feature

Pick the top `priority:high` issue (lowest issue number = oldest = implement first):

```bash
gh issue list --repo <owner/repo> --state open --label "priority:high" \
  --json number,title,body --limit 1
```

Then:
1. Show the user which issue will be implemented — ask for confirmation
2. Read the issue body for context
3. Check if the project already has a `.specify/` directory:
   - **Yes** — run spec-kit workflow on the existing project (skip `specify init`)
   - **No** — run full `specify init` + workflow
4. Run the **specify-workflow** skill with the issue title + body as the feature description
5. After implementation, close the issue and comment with a summary:

```bash
gh issue close <number> --repo <owner/repo> \
  --comment "Implemented in commit <sha>. <brief summary>"
```

6. Notify user in Discord/Telegram with issue URL and what was built

---

### Implement a specific issue

```bash
gh issue view <number> --repo <owner/repo> --json number,title,body
```

Then follow the same flow as above.

---

### Reprioritize an issue

```bash
# Remove old priority label, add new one
gh issue edit <number> --repo <owner/repo> \
  --remove-label "priority:<old>" \
  --add-label "priority:<new>"
```

---

## Full iterative loop

```
Discord #proj-myapp
────────────────────
1. Brainstorm new feature idea in channel
2. @bot add this to the backlog [high]
   → GitHub Issue #12 created with priority:high

3. [Later] @bot implement the next feature
   → Picks Issue #12
   → Runs spec-kit specify → plan → tasks
   → Claude Code implements
   → Issue #12 closed with commit reference
   → "Done: implemented <feature>" posted in Discord

4. Repeat
```

---

## Tips

- **Multiple features at once**: spawn parallel subagents for multiple
  `priority:high` issues using git worktrees:
  ```bash
  git worktree add /tmp/feature-<issue> -b feature/issue-<number>
  ```
- **Linking spec to issue**: have the subagent add the issue URL to the
  spec.md front matter for traceability
- **PR per feature**: after implementation, create a PR that references
  the issue:
  ```bash
  gh pr create --repo <owner/repo> \
    --title "<feature title>" \
    --body "Closes #<issue-number>\n\n<summary>" \
    --label "priority:<level>"
  ```
