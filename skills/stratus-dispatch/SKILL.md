---
name: stratus-dispatch
description: Hand a task off to a free Stratus environment, where an interactive Claude works on it in its own Rex session. Use when the user says "dispatch", "dispatch this", "send this to Stratus", "kick this off in an env", "hand this off", or asks to run a task in the background in another environment.
---

# Stratus dispatch

`dispatch` (in `~/.local/bin`) picks a Stratus environment that isn't busy and
starts `claude --permission-mode=auto` there with the task. The remote Claude
runs inside tmux, so it survives a dropped connection. The work shows up as a
Rex session named `🌐 <slug>`, with its tab labeled `agent`.

## Steps
1. Write the task as a self-contained prompt. The remote Claude knows nothing
   of this conversation, so include:
   - the goal
   - relevant file paths, PR numbers, Jira keys and branch names
   - what "done" means (for example: open a draft PR)
2. Choose a short slug (2 to 5 words, kebab-case) that says what the task is.
3. Run it:
   ```sh
   dispatch "<prompt>" --slug <slug>
   ```
   One task per call. For several tasks, call it once per task.
4. Report the session name it prints, and stop. This is fire and forget: don't
   watch the session or poll it unless the user asks.

## Notes
- `dispatch --dry-run "<prompt>"` shows which environment would be used and changes nothing.
- `dispatch attach <slug>` reopens a Rex session on a dispatched task's tmux,
  for example after its session was closed. If the tmux session is gone, it
  resumes the remote Claude session instead.
- **Log:** every dispatch is appended to this ISO week's note,
  `~/olex_vault/dispatches/<year>W<week>.md` (for example `2026W52.md`), under
  a `## <date>` header for the day. Each entry has the time, environment,
  prompt and dispatch ID. The dispatch ID is also the remote Claude session ID
  (`claude --resume <id>` on that environment). Prompts over 300 words get
  their own note in `~/olex_vault/dispatches/prompts/`, linked from the entry. When asked where some dispatched work went or
  how to resume it, read the log.
- **Where it runs:** dispatch reuses an idle environment (renaming it to the
  slug), or creates one. It refuses when 8 environments are already running.
  If it does, tell the user which environments it listed as busy.
- **Branches:** the prompt already tells the remote Claude to make its own
  branch from origin/main. If the task continues an existing branch or PR,
  say so in the prompt.
