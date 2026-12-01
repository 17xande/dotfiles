#!/usr/bin/env bash
# Clone the repos that the symlinks in skill-packs/ point into. Safe to re-run.
set -euo pipefail

clone() { # <url> <dir> [--depth 1]
  local url=$1 dir=$2; shift 2
  if [[ -d $dir ]]; then echo "have $dir"; return; fi
  mkdir -p "$(dirname "$dir")"
  git clone -q "$@" "$url" "$dir" && echo "cloned $dir"
}

clone https://github.com/cloudflare/skills ~/dev/tools/cloudflare-skills
clone https://github.com/basecamp/basecamp-cli ~/dev/tools/basecamp-cli --depth 1
clone https://github.com/swamp-club/swamp ~/dev/tools/swamp --depth 1
# Private: the go-lens skills and stagecraft. Needs GitHub SSH access.
clone git@github.com:17xande/swamp-web-factory.git ~/.swamp/workspaces/claude-skills

mkdir -p ~/.local/share/agent-skills
ln -sfn ~/dev/tools/basecamp-cli/skills/basecamp ~/.local/share/agent-skills/basecamp
ln -sfn ~/dev/tools/swamp/.claude/skills/swamp ~/.local/share/agent-skills/swamp
ln -sfn ~/dev/tools/swamp/.claude/skills/swamp-getting-started ~/.local/share/agent-skills/swamp-getting-started
