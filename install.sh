#!/usr/bin/env bash
# install.sh — Install panel-msg for GNOME Shell + Claude Code
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing panel-msg..."

# 1. Install the script
mkdir -p ~/.local/bin
cp "$SCRIPT_DIR/panel-msg" ~/.local/bin/panel-msg
chmod +x ~/.local/bin/panel-msg
echo "  Installed ~/.local/bin/panel-msg"

# 2. Install the Claude Code hook
mkdir -p ~/.claude/scripts
cp "$SCRIPT_DIR/panel-msg-sync.sh" ~/.claude/scripts/panel-msg-sync.sh
chmod +x ~/.claude/scripts/panel-msg-sync.sh
echo "  Installed ~/.claude/scripts/panel-msg-sync.sh"

# 3. Check GNOME Shell extension
if gnome-extensions show simple-message@freddez &>/dev/null; then
    echo "  GNOME Simple Message extension: installed"
    # Set to center panel
    dconf write /org/gnome/shell/extensions/simple-message/panel-alignment 1
    dconf write /org/gnome/shell/extensions/simple-message/panel-position 0
    echo "  Positioned message in center panel"
else
    echo "  WARNING: gnome-shell-simple-message extension not found."
    echo "  Install from: https://extensions.gnome.org/extension/5018/simple-message/"
fi

# 4. Remind about Claude Code hook config
echo ""
echo "Add this to your ~/.claude/settings.json hooks.PostToolUse array:"
echo ""
cat <<'HOOK'
      {
        "matcher": "TodoWrite",
        "hooks": [
          {
            "type": "command",
            "command": "bash /home/mountain/.claude/scripts/panel-msg-sync.sh"
          }
        ]
      }
HOOK
echo ""
echo "Also add to permissions.allow:"
echo '      "Bash(panel-msg:*)",'
echo '      "Bash(dconf:*)",'
echo '      "Bash(/home/mountain/.local/bin/panel-msg:*)",'
echo ""

# 5. Test
panel-msg current "panel-msg installed successfully"
echo "Done. Check your top bar."
