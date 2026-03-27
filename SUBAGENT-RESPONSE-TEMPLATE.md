# Subagent Response Templates

When Rob requests research, use these standardized responses:

## For Ideas Inbox (Discord)
Simple acknowledgment only:
```
🤖 Research task received. Subagent processing...
```

## For Research Results (Discord #research-briefs)
Concise summary format:
```
**Title:** [Clear 1-line title]

**Synopsis:** [2-3 sentence summary of key findings]

**Full Research:** `[path to Obsidian file]`
```

## For Direct Requests (Telegram)
Acknowledge and explain:
```
✅ Research subagent dispatched with Opus!

**Task:** [Topic]
**Deliverables:** 
- Comprehensive guide in Obsidian
- Summary posted to #research-briefs when complete

I'm free to help with other tasks while research runs. Expected completion: [X] minutes.
```

## Subagent Task Instructions

ALL subagents MUST include these deliverables:

1. Save comprehensive research to Obsidian (`/Volumes/share/ObsidianVault/KnowledgeBase/Ideas/[topic].md`)

2. Post summary to Discord #research-briefs with EXACT format:
   ```
   **Title:** [topic]
   **Synopsis:** [2-3 sentences]
   **Full Research:** `[file path]`
   ```

3. CRITICAL: Do not exit without posting. Even if research takes longer than expected, you MUST post the summary.

---

*This ensures consistent, concise communication and prevents lost results.*
