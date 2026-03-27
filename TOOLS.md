# TOOLS.md - Local Notes

Skills define _how_ tools work. This file is for _your_ specifics — the stuff that's unique to your setup.

## What Goes Here

Things like:

- Camera names and locations
- SSH hosts and aliases
- Preferred voices for TTS
- Speaker/room names
- Device nicknames
- Anything environment-specific

## Examples

```markdown
### Cameras

- living-room → Main area, 180° wide angle
- front-door → Entrance, motion-triggered

### SSH

- home-server → 192.168.1.100, user: admin

### TTS

- Preferred voice: "Nova" (warm, slightly British)
- Default speaker: Kitchen HomePod
```

## Why Separate?

Skills are shared. Your setup is yours. Keeping them apart means you can update skills without losing your notes, and share skills without leaking your infrastructure.

---

### X (OpenClaw browser)

Used by the **x-browser-post** skill. Adjust these to match your machine; the agent reads this file for local quirks.

| Setting | Value |
|--------|--------|
| **Compose URL** | `https://x.com/compose/post` (new tab: `openclaw browser open "<url>"`) |
| **Browser profile** | `openclaw` — always pass `--browser-profile openclaw` on browser commands so you use the same session where X is logged in |
| **Account** | `@acmethoughtmill` — https://x.com/acmethoughtmill |

**Quick command prefix** (after filling `profile` if needed):

```bash
# If you use a named profile, prepend every browser subcommand, e.g.:
openclaw browser --browser-profile YOUR_PROFILE_NAME status
```

List profiles when the gateway is up: `openclaw browser profiles`.

---

Add whatever helps you do your job. This is your cheat sheet.
