# My Dotfiles

Two stow packages, plus personal plugins. Preview with `stow -nvt ~ claude agents`;
drop the `-n` to apply. See [Setting up a new machine](#setting-up-a-new-machine).

## claude

`~/.claude` pieces worth carrying between machines: `settings.json`, `hooks/plan-file-allow.sh`,
`CLAUDE.md`. `CLAUDE.md` is a symlink into the `agents` package: Claude Code reads only
`CLAUDE.md`, so that name has to exist, but nothing is maintained here. Skills live in
`skill-packs/` (below).

Deliberately not tracked: `.credentials.json` (OAuth token), `history.jsonl` and `projects/`
(prompts and conversation transcripts). `settings.json` must stay free of secrets (this repo is
public): no `env` block with tokens. A secret belongs to the project that uses it, in that
project's git-ignored `.env` or `mise.local.toml`.

Not portable: the `alex-local` marketplace path in `settings.json` is absolute
(`/home/alex/dev/dotfiles/claude-plugins`), so clone this repo to `~/dev/dotfiles`.
Plugins themselves are reinstalled from `enabledPlugins` and `extraKnownMarketplaces`.
Hooks installed by other tools (herdr) and skills symlinked in by omarchy or swamp are not
tracked.

## agents

The single source for instructions shared by every agent CLI:

- `.agents/AGENTS.md`: global instructions. `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` and
  `~/.config/opencode/AGENTS.md` are symlinks to `~/.agents/AGENTS.md` (`install.sh` makes the
  last two; they are outside the stow packages).

## skill-packs

Skills are not global. Each pack is a folder of skills (my own, or symlinks to where a tool keeps
its skills) that an `opencode.json` turns on for one directory tree with
`"skills": ["~/dev/dotfiles/skill-packs/<pack>"]`. Config is merged from `/` down to the working
directory, so a pack listed in `~/dev/opencode.json` applies to every repo below it.

| Pack | Turned on by |
|---|---|
| dev | `~/dev/opencode.json` (every repo below it) |
| go | `~/dev/riverschurch`, `~/dev/17xande.dev`, `~/dev/tools`, `~/dev/libraries`, `~/dev/forks`, `~/dev/worktrees` (the folders holding Go repos) |
| cloudflare, basecamp | `~/dev/riverschurch/opencode.json` |
| ipad | `~/dev/17xande.dev/opencode.json` |
| swamp | `~/dev/tools/opencode.json` |
| desktop (omarchy, omarchy-contribute, omarchy-diagnose-crash, superwhisper) | `~/.config/opencode/opencode.json` (the global config; `~/.config/opencode.json` is not read) |
| desktop-make (omarchy-make-*, omarchy-plugin-dev) | `~/dev/dotfiles/opencode.json` |

The `opencode.json` files are tracked in `opencode-configs/` (`global.json`, `dev.json`, `riverschurch.json`);
`install.sh` symlinks them into place. The pack folders link into repos that `skill-sources.sh` clones
(`~/dev/tools/{cloudflare-skills,basecamp-cli,swamp}` and the private `~/.swamp/workspaces/claude-skills`, which is
`17xande/swamp-web-factory`). Basecamp and swamp skills are linked via `~/.local/share/agent-skills/`.
Tool-installed skill folders (basecamp, swamp) were moved to `~/.local/share/agent-skills/`, and so were
two stale copies of the Claude app's synced skills that sat in `~/.agents/skills/synced`
(`~/.local/share/agent-skills/synced/`; they made `pi` print collision warnings). OpenCode also reads the app's
live sync, `~/.claude/skills/synced/`, which provides docx, pdf, pptx, xlsx, skill-creator, deep-research and
others globally. The global config denies the ones that need Claude's own connectors or browser tools
(`built-in-browser`, `chrome-browser`, `computer-use`, `google-workspace`, `docs`, `morning`, `import-memory`) so
they stay out of the prompt (about 1.4k tokens). The only global skills are herdr, the `desktop` pack and what the
app syncs.
`~/.agents/skills/omarchy*` and `~/.claude/skills/omarchy*` are empty placeholder folders: they
stop Omarchy migrations (`omarchy-agent-skills-link`) from linking its skills back in globally.
Claude Code does not read the `skills` config key, so it sees only the global skills.

## Machine-local OpenCode config

`~/.config/opencode/opencode.json` is a symlink to `opencode-configs/global.json`, so anything written
to it lands in this repo. Settings that only make sense on one machine (local model servers such as
the llama.cpp providers, hardware-specific limits, per-machine paths) go in a second, untracked file
next to it instead: `~/.config/opencode/opencode.jsonc`. OpenCode loads both and merges them
(checked on 2.4.4: a provider defined only in the `.jsonc` shows up in `opencode models` while
`global.json` is clean). The OpenCode docs describe `opencode.json(c)` discovery and merging but not
this exact pairing, so re-check it after a major upgrade.

- Never symlink or commit `opencode.jsonc`. `opencode-configs/local.example.jsonc` shows the shape.
- Which file wins when both define the same key is untested, so don't duplicate keys.
- Secrets stay out of the file too: use `{file:...}` or `{env:...}`.
- Not machine-local, so they stay in `global.json`: shared providers, `skills`, `permissions`, `mcp`, `lsp`.

## Setting up a new machine

1. Clone to `~/dev/dotfiles` (the `alex-local` marketplace path is absolute) and install `stow`, `mise`, `gh`.
2. `./install.sh`: stows `claude` and `agents`, links the Codex/OpenCode instructions, the OpenCode plugin and the
   `opencode-configs/*.json` files. It refuses to overwrite a real file: move the old one aside and re-run.
   Stow also stops on files from the previous layout (for example an old `~/.claude/hooks/plan-file-allow.sh`
   symlink): delete those and re-run. Machine-local OpenCode settings go in an untracked
   `~/.config/opencode/opencode.jsonc` (see [Machine-local OpenCode config](#machine-local-opencode-config));
   `install.sh` never creates it.
3. `./skill-sources.sh`: clones the skill sources the packs link into (the last one is private and needs GitHub SSH).
4. Placeholder folders so Omarchy migrations do not link its skills back in globally:
   `mkdir -p ~/.agents/skills/{omarchy,omarchy-contribute,omarchy-diagnose-crash,omarchy-make-app,omarchy-make-game,omarchy-make-plugin,omarchy-make-theme,omarchy-plugin-dev}`
   and the same under `~/.claude/skills/`.
5. Cloudflare: `mise use -g npm:cf`, then one auth profile per account, bound to a directory tree:

   ```sh
   cf auth create riverschurch && cf auth activate riverschurch ~/dev/riverschurch
   cf auth create 17xande      && cf auth activate 17xande ~/dev
   cf auth whoami   # run it in each tree to check
   ```

   The nearest bound parent wins. Never set `CLOUDFLARE_API_TOKEN` globally: it overrides every profile.
   There are no Cloudflare MCP servers; agents use `cf` (and the `cloudflare` skill pack).
6. Secrets stay out of this repo: put a project's tokens in its git-ignored `.env`.

## claude-plugins

A personal Claude Code plugin marketplace (`alex-local`), not a stow package. Add it with
`claude plugin marketplace add ~/dev/dotfiles/claude-plugins`, then
`claude plugin install deno-lsp@alex-local`. `deno-lsp` is a language-server plugin; `deno lsp`
is force-enabled (`initializationOptions.enable`) so it also covers Node projects.

## opencode-plugins

Personal OpenCode plugins, not a stow package. `./install.sh` links
`opencode-plugins/restart-claude-agent` to
`~/.config/opencode/plugins/restart-claude-agent`; existing directories must be moved
aside first. OpenCode discovers the server and TUI parts from that directory.

`restart-claude-agent` adds two token-free Ctrl+P actions:

- **Restart Claude agent (this session)**: refuses busy sessions and stops only the
  current session's Claude process.
- **Restart Claude agents (ALL sessions on this server)**: asks for confirmation and
  includes busy sessions and subagents.

Replacement processes use Omarchy's active Claude account. Other running processes
keep their account until replaced. Neither action restarts the OpenCode service.
This plugin requires Linux `/proc`, Omarchy's account commands, and OpenCode 2.3.0's
plugin API. It does not contain credentials or account state.

Run the non-destructive tests with a recent Node.js supporting TypeScript stripping
and `node:module.registerHooks` (verified with Node.js 26):

```sh
node --test opencode-plugins/restart-claude-agent/test/*.test.ts
```
