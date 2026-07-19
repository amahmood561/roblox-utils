#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="${HOME}/codex-roblox-install.log"
DRY_RUN="${DRY_RUN:-0}"
INSTALL_VSCODE="${INSTALL_VSCODE:-1}"
INSTALL_CHATGPT_APP="${INSTALL_CHATGPT_APP:-0}"

export HOMEBREW_NO_ENV_HINTS=1

log() {
  printf "\033[1;34m==>\033[0m %s\n" "$*"
  printf "==> %s\n" "$*" >>"$LOG_FILE"
}

warn() {
  printf "\033[1;33mWarning:\033[0m %s\n" "$*"
  printf "Warning: %s\n" "$*" >>"$LOG_FILE"
}

fail() {
  printf "\033[1;31mError:\033[0m %s\n" "$*" >&2
  printf "Error: %s\n" "$*" >>"$LOG_FILE"
  exit 1
}

run() {
  printf "+ %s\n" "$*" >>"$LOG_FILE"
  if [[ "$DRY_RUN" == "1" ]]; then
    printf "[dry-run] %s\n" "$*"
    return 0
  fi
  "$@" 2>&1 | tee -a "$LOG_FILE"
}

need_macos() {
  [[ "$(uname -s)" == "Darwin" ]] || fail "This installer is for macOS."
}

ensure_xcode_tools() {
  if xcode-select -p >/dev/null 2>&1; then
    log "Xcode Command Line Tools already installed."
    return
  fi

  log "Installing Xcode Command Line Tools. Accept the Apple prompt, then rerun this script if it stops."
  run xcode-select --install || true
  fail "Xcode Command Line Tools installation was started. Finish it, then rerun this script."
}

ensure_homebrew() {
  if command -v brew >/dev/null 2>&1; then
    log "Homebrew already installed."
  else
    log "Installing Homebrew."
    if [[ "$DRY_RUN" == "1" ]]; then
      printf "[dry-run] /bin/bash -c \"$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\"\n"
    else
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" 2>&1 | tee -a "$LOG_FILE"
    fi
  fi

  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi

  command -v brew >/dev/null 2>&1 || fail "Homebrew was not found on PATH after installation."
}

brew_install_formula() {
  local formula="$1"
  if brew list --formula "$formula" >/dev/null 2>&1; then
    log "$formula already installed."
  else
    log "Installing $formula."
    run brew install "$formula"
  fi
}

brew_install_cask() {
  local cask="$1"
  if brew list --cask "$cask" >/dev/null 2>&1; then
    log "$cask already installed."
  else
    log "Installing $cask."
    run brew install --cask "$cask"
  fi
}

npm_install_global() {
  local package="$1"
  local binary="$2"
  if command -v "$binary" >/dev/null 2>&1; then
    log "$binary already installed."
  else
    log "Installing $package."
    run npm install -g "$package"
  fi
}

install_codex_cli() {
  if command -v codex >/dev/null 2>&1; then
    log "Updating Codex CLI with the official standalone installer."
  else
    log "Installing Codex CLI with the official standalone installer."
  fi

  if [[ "$DRY_RUN" == "1" ]]; then
    printf "[dry-run] curl -fsSL https://chatgpt.com/codex/install.sh | sh\n"
  else
    curl -fsSL https://chatgpt.com/codex/install.sh | sh 2>&1 | tee -a "$LOG_FILE"
  fi

  if ! command -v codex >/dev/null 2>&1; then
    warn "codex was not found on PATH after installer finished. Open a new Terminal window, or add the installer output path to PATH."
  fi
}

install_roblox_studio() {
  if [[ -d "/Applications/RobloxStudio.app" || -d "/Applications/Roblox Studio.app" ]]; then
    log "Roblox Studio already installed."
    return
  fi

  if brew info --cask roblox-studio >/dev/null 2>&1; then
    brew_install_cask roblox-studio
    return
  fi

  warn "Homebrew cask roblox-studio is unavailable on this machine. Opening the Roblox create download page."
  if [[ "$DRY_RUN" != "1" ]]; then
    open "https://create.roblox.com/docs/studio/setup"
  fi
}

write_project_files() {
  local project_dir="${HOME}/RobloxCodexStarter"

  if [[ "$DRY_RUN" == "1" ]]; then
    log "Would write starter project to $project_dir."
    return
  fi

  mkdir -p "$project_dir/src/shared" "$project_dir/src/server" "$project_dir/src/client" "$project_dir/scripts"

  if [[ ! -f "$project_dir/default.project.json" ]]; then
    cat >"$project_dir/default.project.json" <<'JSON'
{
  "name": "RobloxCodexStarter",
  "tree": {
    "$className": "DataModel",
    "ReplicatedStorage": {
      "$className": "ReplicatedStorage",
      "Shared": {
        "$path": "src/shared"
      }
    },
    "ServerScriptService": {
      "$className": "ServerScriptService",
      "Server": {
        "$path": "src/server"
      }
    },
    "StarterPlayer": {
      "$className": "StarterPlayer",
      "StarterPlayerScripts": {
        "$className": "StarterPlayerScripts",
        "Client": {
          "$path": "src/client"
        }
      }
    }
  }
}
JSON
  fi

  if [[ ! -f "$project_dir/scripts/hello.py" ]]; then
    cat >"$project_dir/scripts/hello.py" <<'PY'
import os
import platform

print("Roblox + Codex Python helper is ready.")
print(f"Project: {os.getcwd()}")
print(f"Python: {platform.python_version()}")
PY
  fi

  if [[ ! -f "$project_dir/package.json" ]]; then
    cat >"$project_dir/package.json" <<'JSON'
{
  "name": "roblox-codex-starter",
  "private": true,
  "scripts": {
    "doctor": "node --version && python3 --version && rojo --version",
    "serve": "rojo serve default.project.json",
    "build": "rojo build default.project.json --output RobloxCodexStarter.rbxlx"
  }
}
JSON
  fi

  log "Starter project written to $project_dir."
}

print_summary() {
  printf "\n\033[1;32mDone.\033[0m Install log: %s\n\n" "$LOG_FILE"
  printf "Next steps:\n"
  printf "  1. Open a new Terminal window.\n"
  printf "  2. Run: codex\n"
  printf "  3. Sign in when Codex prompts you.\n"
  printf "  4. Try the starter project:\n"
  printf "     cd ~/RobloxCodexStarter && npm run doctor\n"
  printf "     npm run serve\n"
  printf "\nOptional toggles:\n"
  printf "  DRY_RUN=1 ./install-mac-roblox-codex.sh\n"
  printf "  INSTALL_VSCODE=0 ./install-mac-roblox-codex.sh\n"
  printf "  INSTALL_CHATGPT_APP=1 ./install-mac-roblox-codex.sh\n"
}

main() {
  : >"$LOG_FILE"
  need_macos
  ensure_xcode_tools
  ensure_homebrew

  log "Updating Homebrew."
  run brew update

  brew_install_formula git
  brew_install_formula python
  brew_install_formula node
  brew_install_formula rojo
  brew_install_formula stylua
  brew_install_formula selene

  if [[ "$INSTALL_VSCODE" == "1" ]]; then
    brew_install_cask visual-studio-code
  fi

  if [[ "$INSTALL_CHATGPT_APP" == "1" ]]; then
    brew_install_cask chatgpt
  fi

  install_roblox_studio
  install_codex_cli

  npm_install_global "@roblox-ts/cli" "rbxtsc"
  write_project_files
  print_summary
}

main "$@"
