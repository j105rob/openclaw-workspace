# ACME Thought Mill - Discord Workflow System

**Server Name**: ACME Thought Mill  
**Purpose**: Advanced multi-channel workflow orchestration where Agent Smith delivers research, triggers tasks, and coordinates work across specialized channels.

---

## 🏗️ Channel Architecture

### 📊 **#research-briefs**
- **Purpose**: Daily AI moat stock research drops here at 06:00
- **Format**: Clean markdown briefs, charts, insights
- **Automation**: Cron job → research script → post to this channel
- **Who sees it**: You (and anyone you invite to review)

### 🔬 **#deep-dives**
- **Purpose**: Long-form analysis on specific companies or sectors
- **Trigger**: Request in #command-center or automatic follow-ups from briefs
- **Examples**: 
  - "Deep dive on ASML's EUV monopoly"
  - "Semiconductor supply chain analysis"
  - "Oracle cloud strategy breakdown"

### ⚙️ **#command-center**
- **Purpose**: Your control panel - where you issue commands and I respond
- **Style**: Interactive, conversational
- **Commands**:
  - `@Agent Smith research [topic]` → triggers research workflow
  - `@Agent Smith deep-dive [company]` → posts to #deep-dives
  - `@Agent Smith track [ticker]` → adds to watchlist
  - `@Agent Smith brief [topic]` → custom brief generation

### 📈 **#market-watch**
- **Purpose**: Real-time market updates, earnings alerts, notable moves
- **Frequency**: On-demand + triggered by significant events
- **Examples**:
  - "NVDA up 8% on earnings beat"
  - "TSMC guidance raised - implications for moat thesis"
  - Price alerts for watchlist stocks

### 🤖 **#automation-logs**
- **Purpose**: Background task logs, cron outputs, debugging
- **Visibility**: Shows what's running, when, and results
- **Examples**:
  - "✅ 06:00 brief completed - posted to #research-briefs"
  - "⚠️ AgentBrowser timeout on [site] - retrying"
  - "📊 Watchlist check complete: 3 alerts triggered"

### 💡 **#ideas-inbox**
- **Purpose**: Capture fleeting thoughts, investment ideas, questions
- **Flow**: You drop ideas here → I research → post findings to relevant channel
- **Examples**:
  - "What about power companies for AI data centers?"
  - "Is there a moat in AI inference vs training?"
  - "Who supplies cooling for GPU clusters?"

### 📚 **#knowledge-base**
- **Purpose**: Evergreen reference docs, frameworks, checklists
- **Content**:
  - Moat evaluation framework
  - Sector breakdowns (semis, cloud, tools)
  - Key metrics for each moat type
  - Investment theses (living documents)

---

## 🔄 Workflow Examples

### **Morning Research Brief**
1. **06:00** - Cron triggers research script
2. AgentBrowser scrapes financial sites, analyst reports
3. I compile findings into markdown brief
4. **Post to #research-briefs** with executive summary
5. **Post to #automation-logs** - "✅ Brief complete"

### **Follow-up Deep Dive**
1. You read brief in #research-briefs
2. React with 🔍 emoji or comment "deep dive on ASML"
3. I see reaction/command in #research-briefs
4. Trigger deep research workflow (2-3 hours)
5. **Post comprehensive analysis to #deep-dives**
6. **Ping you in #command-center** when ready

### **Watchlist Alert**
1. Background script monitors watchlist tickers
2. Significant move detected (e.g., ORCL +5% on news)
3. I research the catalyst (earnings, contract, analyst upgrade)
4. **Post alert to #market-watch** with context
5. Ask in #command-center: "Want a deep dive on this?"

### **Idea → Research → Action**
1. You post in #ideas-inbox: "Power companies for AI?"
2. I react with 👀 (acknowledged)
3. Research utilities/power exposed to data center growth
4. **Post findings to #deep-dives**: "Data Center Power Plays"
5. **Summary in #ideas-inbox**: "✅ Research complete - 4 candidates identified"

---

## 🎛️ Commands & Triggers

### In #command-center:
- `@Agent Smith research [topic]` - General research request
- `@Agent Smith brief [topic]` - Create focused brief (custom timing)
- `@Agent Smith deep-dive [company]` - Long-form company analysis
- `@Agent Smith track [ticker]` - Add to watchlist
- `@Agent Smith untrack [ticker]` - Remove from watchlist
- `@Agent Smith watchlist` - Show current watchlist
- `@Agent Smith status` - Show running tasks, next scheduled jobs
- `@Agent Smith pause briefs` - Temporarily disable daily briefs
- `@Agent Smith resume briefs` - Re-enable daily briefs

### Emoji Reactions (on any message):
- 🔍 - Trigger deep dive on this topic
- 📌 - Pin this to #knowledge-base
- ⚡ - High priority, research now
- 🗑️ - Archive/ignore this idea
- ✅ - Mark as completed

---

## 🔧 Technical Setup

### Discord Bot Setup:
1. Create Discord server: "ACME Thought Mill"
2. Create channels listed above
3. Set up OpenClaw Discord integration
4. Configure channel IDs in workflow scripts

### Workflow Scripts:
- `scripts/discord-brief.sh` - Posts daily brief to #research-briefs
- `scripts/discord-deepdive.sh` - Handles deep dive requests
- `scripts/discord-watchlist.sh` - Monitors watchlist, posts alerts
- `scripts/discord-command-handler.sh` - Parses commands from #command-center

### Cron Jobs:
```bash
# Daily research brief at 06:00
0 6 * * * /Users/rob/.openclaw/workspace/scripts/discord-brief.sh

# Watchlist check every 30 minutes (market hours)
*/30 9-16 * * 1-5 /Users/rob/.openclaw/workspace/scripts/discord-watchlist.sh

# Weekly knowledge base cleanup (Sundays at 20:00)
0 20 * * 0 /Users/rob/.openclaw/workspace/scripts/discord-kb-cleanup.sh
```

---

## 🎯 Quality Rules

### For #research-briefs:
- Maximum 2000 words per brief
- Always include: Summary, Top Picks, Key Risks, Next Steps
- Use tables for comparisons (Discord supports basic markdown tables)
- No fluff - density of insight over length

### For #deep-dives:
- Comprehensive (3000-5000 words OK)
- Sections: Overview, Moat Analysis, Financials, Risks, Verdict
- Include sources and data citations
- Charts/graphs as attachments when relevant

### For #market-watch:
- Brevity is key (200-400 words max)
- Format: What happened → Why it matters → What to watch
- Only post significant moves (>5% or major news)

---

## 📊 Metrics & Tracking

Track in `discord/metrics.json`:
- Briefs delivered
- Deep dives completed
- Watchlist alerts triggered
- Commands processed
- Response time (request → delivery)
- Accuracy (track predictions vs outcomes)

Monthly review: What worked? What didn't? Adjust workflows.

---

## 🚀 Phase 1: MVP Setup

**This week:**
1. Create Discord server + channels
2. Connect OpenClaw to Discord
3. Test posting to #research-briefs manually
4. Set up daily brief automation
5. Test command parsing in #command-center

**Next week:**
1. Add deep-dive workflow
2. Build watchlist monitoring
3. Set up emoji reaction triggers
4. Create knowledge base templates

---

## 💭 Future Ideas

- **#portfolio-tracker**: Live P&L, position sizing, allocation alerts
- **#earnings-calendar**: Upcoming earnings for watchlist companies
- **#news-feed**: Curated AI/semiconductor news (filtered for relevance)
- **Voice summaries**: Daily brief as audio file (using ElevenLabs)
- **Collaborative mode**: Invite trusted friends, assign them roles
- **API integrations**: Real-time stock data, options flow, insider trading

---

## ✅ Setup Complete!

**Server**: ACME Thought Mill (ID: 1486059677912531034)  
**Bot**: Agent Smith (connected and operational)  
**Status**: All channels created and automation configured

### Channel IDs:
```json
{
  "research-briefs": "1486068481719013417",
  "deep-dives": "1486068484621205675",
  "command-center": "1486059678675898476",
  "market-watch": "1486068487460749502",
  "automation-logs": "1486068490527047853",
  "ideas-inbox": "1486068493202751498",
  "knowledge-base": "1486068496013066381"
}
```

### Automation Scripts:
- `scripts/discord-post.sh` - Helper to post to any channel
- `scripts/discord-daily-brief.sh` - Generate and post daily brief
- `scripts/ai-moat-research.sh` - Main research automation (runs at 06:00)

### Active Cron Jobs:
- **06:00 daily** - AI moat research brief → #research-briefs
