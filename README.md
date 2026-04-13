# ClaudeTalk

A GNOME Shell top-bar message system for AI-assisted focus tracking.

Displays the current task, next step, or status in the GNOME top panel so you stay oriented during deep work sessions with Claude Code or Cowork.

## Dependencies

- GNOME Shell 45+
- [Simple Message](https://extensions.gnome.org/extension/5018/simple-message/) extension by freddez
- `dconf` (standard on GNOME systems)

## Install

```sh
git clone https://github.com/mrmountainlove/claudetalk.git
cd claudetalk
./install.sh
```

Then add the Claude Code hook and permissions to `~/.claude/settings.json` (the installer prints the exact JSON).

## Usage

### From the command line

```sh
panel-msg current "Building business capability framework"   # >>> Building business capability framework
panel-msg next    "Update SRS with BCF changes"              # Next >>> Update SRS with BCF changes
panel-msg wait    "Review proposed architecture"             # ??? Review proposed architecture
panel-msg done    "BCF complete"                             # --- BCF complete
panel-msg clear                                              # (clears the bar)
```

### Automatic (Claude Code hook)

When the Claude Code `PostToolUse` hook is configured for `TodoWrite`, the bar auto-updates:

- When a task is marked `in_progress`, the bar shows `>>> [activeForm]`
- When tasks transition (current completes, next is pending), the bar shows `Next >>> [content]`
- When all tasks are complete, the bar shows `--- All tasks complete`

### Message modes

| Mode | Prefix | Purpose |
|------|--------|---------|
| `current` / `now` / `c` | `>>>` | Task actively being worked on |
| `next` / `n` | `Next >>>` | What's coming up between steps |
| `wait` / `ask` / `w` | `???` | Waiting on user input |
| `done` / `d` | `---` | Milestone or task complete |
| `clear` | *(empty)* | Clear the bar |
| `raw` / `r` | *(none)* | Custom text, no prefix |

## Files

| File | Destination | Purpose |
|------|-------------|---------|
| `panel-msg` | `~/.local/bin/panel-msg` | Main script |
| `panel-msg-sync.sh` | `~/.claude/scripts/panel-msg-sync.sh` | Claude Code TodoWrite hook |
| `install.sh` | *(run from repo)* | Installer |

## How it works

The Simple Message GNOME Shell extension watches a dconf key. `panel-msg` writes to that key. Claude Code's hook system calls `panel-msg-sync.sh` after every `TodoWrite` tool call, which parses the task list JSON and updates the bar to match.

## License

GPL-3.0 (matching gnome-shell-simple-message)
