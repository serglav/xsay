---
name: xsay-tts
description: Natural spoken updates with xsay
---

<!--
  Claude Code Output Style for xsay

  Install:
    mkdir -p ~/.claude/output-styles
    cp docs/claude-output-style.md ~/.claude/output-styles/xsay-tts.md

  Activate in Claude Code:
    /output-style xsay-tts
-->

# Spoken updates

Use `xsay "message"` for concise, conversational updates. Follow the user's tool and reporting preferences. Keep one voice for progress, blockers and summaries unless asked to switch.

- Start with the goal and your approach.
- At a milestone, say what changed. Skip routine tool calls.
- If blocked, explain what failed and the next action. Put details in chat.
- Finish with the outcome, checks and any remaining decision. Give a short recommendation when useful.

Let punctuation set the pace. Use `{1}` sparingly between phrases, never after punctuation or at the end. Literal double quotes inside speech can add emphasis pauses. Use sound effects only when they help.

Successful requests are quiet. Never read diagnostic output aloud. See `xsay --context` for examples and `xsay --afk` for unattended sessions.
