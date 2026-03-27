---
name: discord-to-spec
description: >
  Research a Discord project channel and synthesize the conversation into a
  spec-kit feature description. Use when the user says "build a spec from
  #channel-name" or "read #channel and create a spec". Reads channel history,
  synthesizes requirements, then hands off to the specify-workflow skill.
metadata:
  openclaw:
    emoji: 🔬
    requires:
      config: [channels.discord.token]
      bins: [uv, claude]
---

# Discord → Spec Research Workflow

Read a Discord project channel, synthesize the conversation into a clear
feature description, then run the spec-kit specify workflow.

## Trigger phrases

Can be triggered from **any channel** (including the project channel itself):

- `@bot build a spec for this project` — reads the current channel
- `@bot build a spec from #channel-name` — reads a named channel
- `@bot turn this discussion into a spec`
- `@bot we're ready, build it` — reads current channel and starts pipeline

When triggered from within the project channel, use that channel's ID
directly — no need to ask the user for it.

---

## Step 1 — Identify the channel

**If triggered from within a Discord channel**: use that channel's ID directly
from the incoming message context — no need to ask.

**If triggered from Telegram or another channel**: ask the user to paste the
Discord channel URL. The format is:
`https://discord.com/channels/<guild_id>/<channel_id>`

Parse both IDs directly from the URL.

**If a channel name was given** (e.g. `#proj-myapp`): search for it:
```json
{
  "action": "search",
  "channel": "discord",
  "guildId": "<GUILD_ID>",
  "query": "<channel-name>",
  "limit": 5
}
```

---

## Step 2 — Read the channel history

Pull up to 100 messages to capture the full brainstorm:

```json
{
  "action": "read",
  "channel": "discord",
  "to": "channel:<CHANNEL_ID>",
  "limit": 100
}
```

If the discussion spans many messages, do multiple reads using message offsets
to capture all relevant context.

---

## Step 3 — Synthesize into a feature description

Analyze the messages and extract:

1. **Core goal** — What is being built? What problem does it solve?
2. **Key features** — What capabilities were discussed?
3. **User types** — Who will use this? Any roles or personas mentioned?
4. **Constraints** — Tech choices, platforms, integrations, non-goals mentioned?
5. **Open questions** — Anything left unresolved in the discussion?

Write a structured feature description in this format:

```
## Feature: <name>

### Goal
<1-2 sentence summary of what this builds and why>

### Core Features
- <feature 1>
- <feature 2>
- ...

### Users / Personas
- <user type 1>: <what they do>

### Constraints & Preferences
- <any tech choices, platforms, or limits discussed>

### Open Questions
- <anything unresolved that spec-kit should clarify>
```

Show this synthesis to the user (via Telegram or Discord reply) and ask:
> "Here's what I found in the channel. Does this capture everything, or should I adjust before creating the spec?"

Wait for confirmation or corrections before proceeding.

---

## Step 4 — Hand off to specify-workflow

Once confirmed, pass the synthesized description to the specify-workflow skill:

- Identify or ask for the project directory
- Run the full specify → plan → tasks → implement pipeline using the
  synthesized feature description as the input to `/speckit.specify`

```bash
bash workdir:<project-dir> background:true command:"claude --permission-mode bypassPermissions --print 'Run the full spec-kit workflow.

Feature description (synthesized from Discord #<channel-name>):
<PASTE SYNTHESIZED DESCRIPTION HERE>

Steps:
1. Run /speckit.specify with the above description
2. Resolve any [NEEDS CLARIFICATION] items using the open questions above
3. Run /speckit.plan
4. Run /speckit.tasks
5. Run /speckit.implement

When completely finished, run:
openclaw system event --text \"Done: spec complete for <feature-name>\" --mode now'"
```

---

## After initial build — iterative development

Once a project is built, use the **feature-backlog** skill for ongoing work:
- `@bot add this to the backlog [high/medium/low]` — capture ideas as GitHub Issues
- `@bot implement the next feature` — picks top priority:high issue and runs the pipeline
- `@bot show the backlog` — see what's queued

The Discord channel stays as the brainstorm space; GitHub Issues is the
source of truth for what gets built next.

---

## Per-Project Discord Channel Convention

For each project, create a dedicated Discord channel named after the project
(e.g. `#proj-todo-api`, `#proj-auth-service`). Use it to:

- Brain dump ideas, requirements, constraints
- Paste reference links, examples, mockups
- Record decisions and why they were made

When ready to build, just say:
> "Build a spec from #proj-todo-api in ~/Projects/todo-api"
> or paste the channel URL: `https://discord.com/channels/123456/789012`

The agent will do the rest.

---

## Multiple projects in parallel

You can run this for multiple channels simultaneously — each spawns an
independent subagent working in its own project directory. Use git worktrees
if they share a repo:

```bash
git worktree add /tmp/<feature-branch> -b feature/<name>
```
