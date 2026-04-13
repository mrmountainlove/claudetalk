#!/usr/bin/env bash
# panel-msg-sync.sh — Hook script for TodoWrite PostToolUse
# Reads the TodoWrite tool input from stdin, extracts the in_progress task,
# and updates the GNOME top bar via panel-msg.

PANEL_MSG="$HOME/.local/bin/panel-msg"
DCONF_KEY="/org/gnome/shell/extensions/simple-message/message"

# Read the tool input JSON from stdin
input=$(cat)

# Extract the in_progress task's activeForm
in_progress=$(echo "$input" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    todos = data.get('todos', [])
    active = [t for t in todos if t.get('status') == 'in_progress']
    pending = [t for t in todos if t.get('status') == 'pending']
    if active:
        print('CURRENT:' + active[0].get('activeForm', active[0].get('content', '')))
        if pending:
            print('NEXT:' + pending[0].get('content', ''))
    elif pending:
        print('NEXT:' + pending[0].get('content', ''))
    else:
        print('DONE:')
except Exception:
    pass
" 2>/dev/null)

if [ -z "$in_progress" ]; then
    exit 0
fi

# Parse the output
current_line=$(echo "$in_progress" | grep "^CURRENT:" | head -1)
next_line=$(echo "$in_progress" | grep "^NEXT:" | head -1)
done_line=$(echo "$in_progress" | grep "^DONE:" | head -1)

if [ -n "$current_line" ]; then
    task="${current_line#CURRENT:}"
    "$PANEL_MSG" current "$task"
elif [ -n "$next_line" ]; then
    task="${next_line#NEXT:}"
    "$PANEL_MSG" next "$task"
elif [ -n "$done_line" ]; then
    "$PANEL_MSG" done "All tasks complete"
fi
