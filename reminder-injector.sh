#!/bin/bash
# UserPromptSubmit hook: inject the user's reminder markdown ONCE per consumed-token step.
# File: <project>/.claude/reminder.md if present, else ~/.claude/reminder.md.
# Step: REMINDER_STEP_BYTES of session-transcript growth (default 262144 bytes ≈ 64k tokens
# at ~4 bytes/token). A marker per session stores the last step index; the reminder fires
# only when floor(transcript_size / step) increases. Between steps: no output, zero tokens.
INPUT=$(cat)
CWD=$(printf '%s' "$INPUT" | jq -r '.cwd // empty' 2>/dev/null); [ -z "$CWD" ] && CWD="$PWD"
# Global reminder + the project's own, COMBINED (global first, project appended).
GLOBAL="$HOME/.claude/reminder.md"
PROJECT="$CWD/.claude/reminder.md"
BODY=""
[ -f "$GLOBAL" ] && BODY=$(cat "$GLOBAL")
if [ -f "$PROJECT" ]; then
    [ -n "$BODY" ] && BODY="$BODY
"
    BODY="$BODY$(cat "$PROJECT")"
fi
[ -n "$BODY" ] || exit 0
SESSION=$(printf '%s' "$INPUT" | jq -r '.session_id // empty' 2>/dev/null)
TRANSCRIPT=$(printf '%s' "$INPUT" | jq -r '.transcript_path // empty' 2>/dev/null)
[ -n "$SESSION" ] && [ -n "$TRANSCRIPT" ] && [ -f "$TRANSCRIPT" ] || exit 0
STEP="${REMINDER_STEP_BYTES:-262144}"
SIZE=$(stat -c%s "$TRANSCRIPT" 2>/dev/null || stat -f%z "$TRANSCRIPT" 2>/dev/null || echo 0)
IDX=$((SIZE / STEP))
DIR="$HOME/.claude/modes/state"; mkdir -p "$DIR"
MARKER="$DIR/reminder-$SESSION.idx"
LAST=$(cat "$MARKER" 2>/dev/null || echo -1)
[ "$IDX" -le "$LAST" ] && exit 0
printf '%s' "$IDX" > "$MARKER"
find "$DIR" -name 'reminder-*.idx' -mtime +7 -delete 2>/dev/null
jq -n --arg body "$BODY" '{hookSpecificOutput:{hookEventName:"UserPromptSubmit",additionalContext:$body}}'
