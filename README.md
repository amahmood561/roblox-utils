# Roblox Utils

macOS setup for a Roblox Studio development environment with Codex, Python, Node.js, Rojo, StyLua, Selene, and roblox-ts.

## Install

From this folder, run:

```bash
chmod +x install-mac-roblox-codex.sh
./install-mac-roblox-codex.sh
```

You can also double-click the launcher:

```text
Install Roblox Codex.command
```

macOS may ask you to allow the launcher in Privacy & Security the first time it runs.

## Included Tools

- Xcode Command Line Tools, if missing
- Homebrew, if missing
- Git
- Python 3
- Node.js and npm
- Codex CLI
- Roblox Studio, or the official setup page if no Homebrew cask is available
- Rojo
- StyLua
- Selene
- roblox-ts CLI
- Visual Studio Code, by default
- ChatGPT desktop app, when enabled with `INSTALL_CHATGPT_APP=1`

The installer also creates a starter Roblox project at:

```text
~/RobloxCodexStarter
```

## Options

Preview the install without changing anything:

```bash
DRY_RUN=1 ./install-mac-roblox-codex.sh
```

Skip VS Code:

```bash
INSTALL_VSCODE=0 ./install-mac-roblox-codex.sh
```

Also install the ChatGPT desktop app:

```bash
INSTALL_CHATGPT_APP=1 ./install-mac-roblox-codex.sh
```

## After Install

Open a new Terminal window, then run:

```bash
codex
```

Sign in when prompted. To test the Roblox starter project:

```bash
cd ~/RobloxCodexStarter
npm run doctor
npm run serve
```

Open Roblox Studio and connect to Rojo from the Studio plugin when you are ready to sync the project.
