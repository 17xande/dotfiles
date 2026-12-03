#!/usr/bin/env bash
# Link the packages into $HOME. Preview first: stow -nvt ~ claude agents
set -euo pipefail
cd "$(dirname "$0")"

stow -vt ~ claude agents

# Codex and OpenCode read the same global instructions; their config
# directories are not stow packages, so link the one file each needs.
mkdir -p ~/.codex ~/.config/opencode
ln -sfn ~/.agents/AGENTS.md ~/.codex/AGENTS.md
ln -sfn ~/.agents/AGENTS.md ~/.config/opencode/AGENTS.md

# Personal OpenCode plugins are linked individually, not the whole config.
plugin="$HOME/.config/opencode/plugins/restart-claude-agent"
mkdir -p "$(dirname "$plugin")"
if [[ -e "$plugin" && ! -L "$plugin" ]]; then
  echo "Move $plugin aside before installing its dotfiles symlink." >&2
  exit 1
fi
ln -sfn "$PWD/opencode-plugins/restart-claude-agent" "$plugin"

# OpenCode skill packs are turned on per directory tree by these configs (see README).
# Existing real files are never overwritten; move them aside first.
link_config() { # <repo file> <target>
  mkdir -p "$(dirname "$2")"
  if [[ -e $2 && ! -L $2 ]]; then
    echo "Move $2 aside before installing its dotfiles symlink." >&2
    return 1
  fi
  ln -sfn "$PWD/opencode-configs/$1" "$2"
}
# global.json is tracked, so it must stay machine-independent. Machine-local settings (local
# model servers etc.) belong in an untracked ~/.config/opencode/opencode.jsonc, which OpenCode
# merges with it; see opencode-configs/local.example.jsonc and the README.
link_config global.json ~/.config/opencode/opencode.json
link_config dev.json ~/dev/opencode.json
link_config riverschurch.json ~/dev/riverschurch/opencode.json
