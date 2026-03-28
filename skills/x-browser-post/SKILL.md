---
name: x-browser-post
description: >
  Post to X (Twitter) using OpenClaw's dedicated browser and the `openclaw
  browser` CLI — snapshot-driven typing and clicks, no X API keys. Use when the
  user asks to post or tweet via the OpenClaw browser, web UI, or "without the
  API"; or when xurl/API is unavailable. NOT for: programmatic X API usage (use
  the xurl skill), bulk automation, or posting without explicit user approval of
  the final text.
metadata:
  openclaw:
    emoji: 🐦
    requires:
      bins: [openclaw]
---

# Post to X.com via OpenClaw browser

Drive the **OpenClaw browser** (Chrome/Chromium) from the shell to compose and
publish a post on X. Element refs come from **`openclaw browser snapshot`**
and change when the page changes — always **snapshot → act** in order.

**Related:** OpenClaw also ships the **xurl** skill for the X API v2. Prefer
**xurl** when API credentials exist and you want stable, scriptable posts. Use
**this skill** when the user wants session-based posting through the web UI.

---

## Preconditions

1. **Gateway reachable** — browser commands use the Gateway WebSocket (see
   `openclaw browser --help` for `--url` / `--token` if non-default).
2. **Browser running** — `openclaw browser start` if `status` shows it is not.
3. **Logged-in X session** — the active browser profile must already be signed
   into X. If the snapshot shows a login wall, **stop** and tell the user to
   sign in manually in that browser, then retry.

---

## Red lines (AGENTS / safety)

- **Confirm destructive or public text** — do not post surprise content. If
  the user did not provide exact final copy, echo it back and wait for approval.
- **One post per approved request** unless the user explicitly asks for a
  thread or multiple posts.
- **No credential harvesting** — never ask the user to paste passwords into
  chat; login happens only in the browser window.

---

## CLI reference (minimal)

Run from the host where OpenClaw is installed:

| Step | Command |
|------|---------|
| Check browser | `openclaw browser status` |
| Start if needed | `openclaw browser start` |
| Open compose | `openclaw browser open "https://x.com/compose/post"` |
| Or navigate current tab | `openclaw browser navigate "https://x.com/compose/post"` |
| Wait for UI | `openclaw browser wait --load networkidle` (increase `--timeout-ms` if needed) |
| Get refs | `openclaw browser snapshot` (default AI snapshot includes refs) |
| Type | `openclaw browser type <ref> "<text>"` — add `--submit` only if Enter submits |
| Click | `openclaw browser click <ref>` |
| Screenshot proof | `openclaw browser screenshot` (optional) |
| List tabs / ids | `openclaw browser tabs` |
| Close tab | `openclaw browser close <target-id>` |

Useful flags: `--json` on parent commands when parsing output in scripts;
`--target-id` when multiple tabs are open; `--timeout` for long loads.

Docs: `https://docs.openclaw.ai/cli/browser`

---

## Workflow — text post

1. **Start / verify** — `openclaw browser status`; `openclaw browser start` if needed.
2. **Open composer** — navigate to `https://x.com/compose/post` (or home and open compose if that matches the user's habit). If you use **`openclaw browser open "<url>"`**, note the compose tab's **target id** from the output or from `openclaw browser tabs` (you will close this tab at the end).
3. **Wait** — `openclaw browser wait --load networkidle` (or `--text` for a stable string you expect on the page).
4. **Snapshot** — `openclaw browser snapshot` (use `--efficient` if the page is huge).
5. **Find the draft field** — in the snapshot, locate the multiline text field for the post (accessibility name often mentions "Post" or "What is happening"). Note its **ref** number.
6. **Type** — `openclaw browser type <ref> "<exact approved text>"`  
   - If the UI does not focus correctly, `openclaw browser click <ref>` first, then type.
7. **Snapshot again** — refs for buttons may shift after typing.
8. **Post** — find the **Post** (or **Reply**) button ref; `openclaw browser click <ref>`.
9. **Verify** — optional: `openclaw browser wait --text "Your post was sent"` or screenshot; report success or show the error text from the page/snapshot.
10. **Close** — If the composer was opened in a **new** tab via `openclaw browser open`, run `openclaw browser close <target-id>` on that tab so the extra tab does not linger. If you only used `navigate` on the tab that was already active, **skip** closing so you do not close unrelated work.

If any step fails (timeout, missing ref, unexpected page), snapshot again and
adjust — **do not guess refs** from an earlier snapshot.

---

## Threads, replies, media (short)

- **Reply / quote** — navigate to the target post URL, snapshot, find reply or
  quote controls by ref, then follow the same type → click pattern.
- **Thread** — after posting, snapshot for "Add post" / thread composer if
  present; repeat with user-approved text for each segment.
- **Image/video** — `openclaw browser upload <path>` arms the file chooser;
  click the media ref from a fresh snapshot, then complete the flow. Prefer
  asking the user for a **local file path** the sandbox/host can read.

---

## Troubleshooting

| Symptom | What to do |
|---------|------------|
| `snapshot` empty or huge | Try `openclaw browser snapshot --efficient` or scope with `--selector` / `--interactive` (see `openclaw browser snapshot --help`). |
| Ref click no-ops | Element may be off-screen — `openclaw browser scrollintoview <ref>` then click. |
| Wrong tab | `openclaw browser tabs` / `openclaw browser focus <target-id>`. |
| Extra compose tab left open | After success, `openclaw browser close <target-id>` for the tab you opened with `open` (see workflow step 10). |
| Rate limits / captcha | Stop automation; tell the user to complete challenges in the browser. |

---

## TOOLS.md

Store **per-machine** notes in workspace `TOOLS.md` (e.g. preferred compose
URL, default browser profile name via `--browser-profile`, typical ref patterns
after UI updates). This skill stays generic; TOOLS.md holds local quirks.
