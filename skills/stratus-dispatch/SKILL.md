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
1. Use the user's text after "dispatch" as the prompt, **verbatim**. Don't
   rephrase it, expand it, add goals, constraints, commands or a definition of
   done, and don't investigate anything before dispatching. Trust the remote
   Claude to work out what the task needs.
   - Only exception: if the text points at something from this conversation
     ("these PRs", "that file", "the bug above"), replace or append just enough
     to make it a complete request (for example the actual PR URLs or file
     paths). Add nothing beyond that.
   - Quote it so the shell passes it through unchanged (use a quoted heredoc,
     `"$(cat <<'EOF' ... EOF)"`, if it has quotes, `$` or backticks).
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
- **Branches:** the `dispatch` script itself appends a note: if a branch makes
  sense, name it `olex/<slug>`, from main unless the task says otherwise.
  Don't add branch guidance to the prompt.
