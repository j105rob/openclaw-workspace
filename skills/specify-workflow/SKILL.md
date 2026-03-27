---
name: specify-workflow
description: >
  Spec-Driven Development using GitHub spec-kit + Claude Code. Use when the user
  wants to build a new feature, app, or significant change. Runs the full
  specify → plan → tasks → implement pipeline. NOT for quick fixes or edits —
  use the coding-agent skill directly for those.
metadata:
  openclaw:
    emoji: 📋
    requires:
      bins: [uv, claude]
---

# Specify Workflow (Spec-Driven Development)

Use this workflow when the user wants to build something non-trivial. It runs
spec-kit to generate a spec, plan, and tasks before handing off to Claude Code.

## When to use

- "Build me a X"
- "Add a feature that does Y"
- "Create a new app / service / module"
- Any work that involves more than a handful of files

**NOT for**: single-file edits, bug fixes, quick questions — use coding-agent directly.

---

## The Workflow

### Step 0 — Identify the project directory

Ask the user which directory to work in if not clear from context.
If the project doesn't exist yet, create it:

```bash
mkdir -p ~/Projects/<project-name>
cd ~/Projects/<project-name>
git init
```

### Step 1 — Initialize spec-kit (once per project)

Check if `.specify/` already exists. If not, initialize:

```bash
cd <project-dir> && uvx --from git+https://github.com/github/spec-kit.git specify init . --ai claude --ai-skills --here --force --no-git --offline
```

This creates:
- `.specify/` — templates, scripts, config
- `.claude/skills/speckit-*/` — spec-kit slash command skills for Claude Code

### Step 2 — Run the full pipeline via Claude Code subagent

Spawn a Claude Code subagent to run the full specify → plan → tasks → implement pipeline:

```bash
bash workdir:<project-dir> background:true command:"claude --permission-mode bypassPermissions --print 'Run the full spec-kit workflow for this feature:

Feature description: <user request>

Steps to follow:
1. Run /speckit.specify \"<feature description>\" to generate the spec
2. Review any [NEEDS CLARIFICATION] items — make informed decisions, document assumptions
3. Run /speckit.plan to generate the technical implementation plan
4. Run /speckit.tasks to break the plan into actionable tasks
5. Run /speckit.implement to execute each task

Work through all steps autonomously. Document assumptions clearly in the spec.
When completely finished, run:
openclaw system event --text \"Done: spec-kit workflow complete for <feature>\" --mode now'"
```

### Step 3 — Monitor and report

- Send user a message when the subagent starts: what feature, which directory
- Poll progress with `process action:log sessionId:XXX`
- Report back key milestones: spec created, plan ready, implementation done
- If the agent asks a clarification question, relay it to the user on Telegram

---

## For Existing Projects

If the project already has `.specify/`, skip Step 1 and go straight to Step 2.
The subagent will pick up the existing structure.

---

## Tips

- **New project with no git history**: run `git init` first — spec-kit creates feature branches
- **Spec already exists**: user can say "update the spec for X" and skip straight to `/speckit.plan`
- **Parallel features**: spawn separate subagents per feature, each in its own git worktree:
  ```bash
  git worktree add /tmp/<feature-branch> -b feature/<name>
  ```
- The `openclaw system event` at the end triggers an immediate Telegram notification

---

## Example trigger phrases

- "Build a REST API for managing todos"
- "Add OAuth login to my app"
- "Create a new Discord bot that tracks standups"
- "I want to build a web scraper for X"
