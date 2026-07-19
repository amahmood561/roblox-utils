#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALLER="${SCRIPT_DIR}/install-mac-roblox-codex.sh"

if [[ ! -f "$INSTALLER" ]]; then
  osascript -e 'display dialog "install-mac-roblox-codex.sh was not found next to this launcher." buttons {"OK"} with icon stop'
  exit 1
fi

osascript -e 'display dialog "This will install or update Codex CLI, Homebrew tools, Roblox Studio, Python, Node.js, Rojo, StyLua, Selene, roblox-ts, and VS Code. You may be asked for your Mac password by Apple/Homebrew." buttons {"Cancel", "Install"} default button "Install" cancel button "Cancel" with icon note'

chmod +x "$INSTALLER"
"$INSTALLER"

osascript -e 'display notification "Roblox + Codex setup finished. Check the Terminal window for next steps." with title "Installer complete"'
